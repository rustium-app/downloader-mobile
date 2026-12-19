//! Drives one download from probe to finished file: opens connections on every usable network,
//! adds them as networks appear, saves progress, decides success or failure.

use super::http::FetchError;
use super::probe::{probe, Probe};
use super::ramp::{self, NetNow, Ramp, Tick};
use super::ranges::RangeSet;
use super::sched::{segment_size, Sched, STUCK_AFTER};
use super::sidecar::{self, Sidecar};
use super::{file, naming, worker, Live};
use crate::config::MAX_TOTAL_CONNECTIONS;
use crate::limit::Tuning;
use crate::lock;
use crate::net::NetHandle;
use crate::speed::jitter;
use crate::state::Shared;
use crate::types::{DownloadId, DownloadState, NetworkId};
use std::fs::File;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::Arc;
use std::time::{Duration, Instant};
use tokio::task::JoinHandle;
use tokio_util::sync::CancellationToken;
use url::Url;

const TICK: Duration = Duration::from_millis(250);
const SIDECAR_EVERY: Duration = Duration::from_secs(2);
/// Errors and no new byte for this long fail the download.
const NO_PROGRESS_LIMIT: Duration = Duration::from_secs(120);
/// Fatal answers (404, 403...) in a row that fail the download.
const FATAL_STREAK_LIMIT: u32 = 3;
const PROBE_ATTEMPTS: u32 = 5;
/// The first question goes to the best network; each next network joins in this much later,
/// so a network that leads nowhere costs this long, not a timeout.
const PROBE_STAGGER: Duration = Duration::from_millis(700);
const STOP_TIMEOUT: Duration = Duration::from_secs(10);
/// Most connections each network may run: the configured count, within 16 in total. A count
/// the user chose is for the whole download, shared out between the networks. How many run is
/// the ramp's decision (see ramp.rs): one to start, more while they make it faster.
fn per_network(shared: &Shared, tuning: &Tuning, networks: usize) -> usize {
    let networks = networks.max(1);
    match tuning.connections() {
        Some(n) => usize::from(n).div_ceil(networks).max(1),
        None => shared
            .conns_per_network
            .load(std::sync::atomic::Ordering::Relaxed)
            .clamp(1, MAX_TOTAL_CONNECTIONS)
            .min((MAX_TOTAL_CONNECTIONS / networks).max(1)),
    }
}

pub(crate) enum Outcome {
    Completed(PathBuf),
    Cancelled,
    Failed(String),
}

enum End {
    Complete,
    Cancelled,
    Failed(String),
}

struct Conn {
    net: NetworkId,
    epoch: u64,
    worker: u64,
    cancel: CancellationToken,
    /// Set: it finishes the piece in hand, then closes.
    retire: CancellationToken,
    join: JoinHandle<worker::Exit>,
}

impl Conn {
    /// Counts toward its network's connections (not closing, not on its way out).
    fn counts(&self) -> bool {
        !self.cancel.is_cancelled() && !self.retire.is_cancelled()
    }
}

pub(crate) async fn run(
    shared: Arc<Shared>,
    id: DownloadId,
    gen: u64,
    cancel: CancellationToken,
    prev: Option<JoinHandle<()>>,
) {
    // A paused run may still be writing out its last bytes: let it finish first.
    if let Some(prev) = prev {
        let _ = prev.await;
    }
    let started = Instant::now();
    let outcome = drive(&shared, id, gen, &cancel).await;
    let secs = started.elapsed().as_secs_f64();
    match &outcome {
        Outcome::Completed(_) => {
            let size = shared.received(id).unwrap_or(0);
            crate::note!(
                "download {} finished: {} in {secs:.1} s ({}/s)",
                id.0,
                crate::log::size(size),
                crate::log::size((size as f64 / secs.max(0.001)) as u64)
            );
        }
        Outcome::Failed(m) => crate::note!("download {} failed after {secs:.1} s: {m}", id.0),
        Outcome::Cancelled => crate::note!("download {} stopped after {secs:.1} s", id.0),
    }
    shared.finish_run(id, gen, &cancel, outcome);
}

/// Asks every usable network what the URL serves, the best one first and each next one
/// PROBE_STAGGER later; the first answer wins, and the download starts on that network.
async fn probe_with_retries(
    shared: &Shared,
    url: &Url,
    cancel: &CancellationToken,
) -> Result<(Probe, NetworkId), Outcome> {
    let mut last = String::from("Could not reach the server");
    for attempt in 0..PROBE_ATTEMPTS {
        let mut nets = shared.usable_networks();
        if nets.is_empty() {
            break;
        }
        // Each round starts on another network: one that cannot reach the server should not decide.
        let first = attempt as usize % nets.len();
        nets.rotate_left(first);
        let mut asks = tokio::task::JoinSet::new();
        for (i, net) in nets.into_iter().enumerate() {
            let url = url.clone();
            asks.spawn(async move {
                tokio::time::sleep(PROBE_STAGGER * i as u32).await;
                (net.id, probe(&net.client, &url).await)
            });
        }
        let mut wait = jitter(worker::backoff(attempt + 1));
        loop {
            let next = tokio::select! {
                _ = cancel.cancelled() => return Err(Outcome::Cancelled),
                n = asks.join_next() => n,
            };
            match next {
                // Dropping `asks` stops the questions still out.
                Some(Ok((net, Ok(p)))) => return Ok((p, net)),
                Some(Ok((_, Err(FetchError::Fatal(m))))) => return Err(Outcome::Failed(m)),
                Some(Ok((_, Err(FetchError::Busy(m, after))))) => {
                    wait = wait.max(after.unwrap_or_default());
                    last = m;
                }
                Some(Ok((_, Err(FetchError::Transient(m))))) => last = m,
                Some(Err(_)) => {}
                None => break,
            }
        }
        tokio::select! {
            _ = cancel.cancelled() => return Err(Outcome::Cancelled),
            _ = tokio::time::sleep(wait) => {}
        }
    }
    Err(Outcome::Failed(last))
}

/// Progress saved for this file, if it still matches what the server serves.
fn restore(side: &Path, part: &Path, meta: &Sidecar) -> Option<RangeSet> {
    let saved = sidecar::load(side)?;
    let fits = saved.matches(meta.total, meta.etag.as_deref(), meta.last_modified.as_deref())
        && file::existing_len(part) == Some(meta.total);
    fits.then(|| RangeSet::from_ranges(&saved.done, meta.total))
}

async fn write_sidecar(live: &Live, side: &Path, meta: &mut Sidecar) {
    meta.done = lock(&live.state).sched.done_ranges();
    let (side, data) = (side.to_path_buf(), meta.clone());
    let _ = tokio::task::spawn_blocking(move || sidecar::save(&side, &data)).await;
}

async fn drive(shared: &Arc<Shared>, id: DownloadId, gen: u64, cancel: &CancellationToken) -> Outcome {
    let Some((job_url, tuning)) = shared.job(id, gen) else { return Outcome::Cancelled };
    let url = match Url::parse(&job_url) {
        Ok(u) => u,
        Err(e) => return Outcome::Failed(format!("Invalid URL: {e}")),
    };
    let (probe, answered) = match probe_with_retries(shared, &url, cancel).await {
        Ok(p) => p,
        Err(o) => return o,
    };
    let resumable = probe.ranges && probe.total.is_some();
    crate::note!(
        "download {} from {}: {}, {}",
        id.0,
        crate::log::host(&url),
        probe.total.map_or_else(|| "size unknown".to_string(), crate::log::size),
        if resumable { "ranges" } else { "no ranges, one connection" }
    );
    let Some(target) = shared.settle(id, gen, &probe, resumable).await else { return Outcome::Cancelled };
    let part = naming::part_path(&target);
    let side = naming::sidecar_path(&target);
    let total = probe.total;
    // The download starts on one connection, so the file starts as one segment; connections
    // that join later split it (IDM-style dynamic segmentation).
    let conns = 1;
    let mut meta = Sidecar::new(
        probe.final_url.to_string(),
        total.unwrap_or(0),
        probe.etag.clone(),
        probe.last_modified.clone(),
        total.map(|t| segment_size(t, conns)).unwrap_or(0),
    );

    let saved = if resumable { restore(&side, &part, &meta) } else { None };
    let fresh = saved.is_none();
    let open = {
        let (part, len) = (part.clone(), if resumable { total } else { None });
        tokio::task::spawn_blocking(move || file::open_part(&part, fresh, len)).await
    };
    let file = match open {
        Ok(Ok(f)) => Arc::new(f),
        Ok(Err(e)) => return Outcome::Failed(format!("Cannot create {}: {e}", part.display())),
        Err(e) => return Outcome::Failed(format!("Cannot create {}: {e}", part.display())),
    };

    let sched = Sched::new(total, resumable, saved.unwrap_or_default(), conns);
    let live =
        Arc::new(Live::new(probe.final_url.clone(), total, resumable, sched, tuning, shared.web_limit.clone()));
    shared.attach_live(id, gen, live.clone());
    shared.set_state(id, gen, cancel, DownloadState::Downloading);
    if resumable && fresh {
        write_sidecar(&live, &side, &mut meta).await;
    }

    let end = supervise(shared, id, &live, &file, cancel, resumable, &side, &mut meta, answered).await;
    match end {
        End::Complete => {
            let total = lock(&live.state).sched.total().unwrap_or(0);
            let writing = Instant::now();
            let done = tokio::task::spawn_blocking(move || -> std::io::Result<PathBuf> {
                file.set_len(total)?;
                file.sync_all()?;
                drop(file);
                let dest = file::finish(&part, &target)?;
                let _ = std::fs::remove_file(&side);
                Ok(dest)
            })
            .await;
            // Antivirus scanners and slow drives show here: the log says how long it took.
            crate::note!("download {}: file written out and named in {} ms", id.0, writing.elapsed().as_millis());
            match done {
                Ok(Ok(path)) => Outcome::Completed(path),
                Ok(Err(e)) => Outcome::Failed(format!("Cannot finish the file: {e}")),
                Err(e) => Outcome::Failed(format!("Cannot finish the file: {e}")),
            }
        }
        End::Cancelled => {
            if resumable {
                write_sidecar(&live, &side, &mut meta).await;
            }
            Outcome::Cancelled
        }
        End::Failed(msg) => {
            if resumable {
                write_sidecar(&live, &side, &mut meta).await;
            }
            Outcome::Failed(msg)
        }
    }
}

/// Whether the download is finished, one way or the other.
fn verdict(live: &Live) -> Option<End> {
    let st = lock(&live.state);
    if st.sched.is_complete() {
        return Some(End::Complete);
    }
    if let Some(f) = &st.fatal {
        return Some(End::Failed(f.clone()));
    }
    let last = || st.last_error.clone().unwrap_or_else(|| "Download failed".into());
    if st.fatal_streak >= FATAL_STREAK_LIMIT {
        return Some(End::Failed(last()));
    }
    if st.errors_since_progress > 0 && st.last_progress.elapsed() >= NO_PROGRESS_LIMIT {
        return Some(End::Failed(last()));
    }
    None
}

/// Writes a ramp decision to the log (network ids are adapter ids, not names or addresses).
fn note_event(id: DownloadId, e: &ramp::Event) {
    match e {
        ramp::Event::Step { net, from, to } => {
            crate::note!("download {}: network {}: trying {from} -> {to} connections", id.0, crate::log::net(net))
        }
        ramp::Event::Kept { net, conns, speed } => crate::note!(
            "download {}: network {}: {conns} connections kept, {}/s",
            id.0,
            crate::log::net(net),
            crate::log::size(*speed)
        ),
        ramp::Event::Undone { net, conns, hurt } => crate::note!(
            "download {}: network {}: more {}, back to {conns}",
            id.0,
            crate::log::net(net),
            if *hurt { "made it slower" } else { "did not help" }
        ),
        ramp::Event::Dropped { net, why, rest } => crate::note!(
            "download {}: network {} left out for {} s: {why}",
            id.0,
            crate::log::net(net),
            rest.as_secs()
        ),
    }
}

fn spawn_conn(live: &Arc<Live>, file: &Arc<File>, net: &NetHandle, parent: &CancellationToken) -> Conn {
    static NEXT_WORKER: AtomicU64 = AtomicU64::new(1);
    let id = NEXT_WORKER.fetch_add(1, Ordering::Relaxed);
    let (cancel, retire) = (parent.child_token(), CancellationToken::new());
    let join =
        tokio::spawn(worker::run(live.clone(), file.clone(), net.clone(), id, cancel.clone(), retire.clone()));
    Conn { net: net.id.clone(), epoch: net.epoch, worker: id, cancel, retire, join }
}

fn alive_on(conns: &[Conn], net: &NetworkId) -> usize {
    conns.iter().filter(|c| &c.net == net && c.counts()).count()
}

/// Closes `n` of `net`'s connections: those holding no work first, then the slowest (the
/// fastest has the most of the line; one left alone would have to win it back). With `lazy`,
/// busy ones finish their piece first instead of closing at once.
fn close_some(conns: &[Conn], live: &Live, net: &NetworkId, n: usize, lazy: bool) {
    let mut st = lock(&live.state);
    let speeds: Vec<(u64, u64)> =
        st.per_conn.iter_mut().filter(|c| c.open).map(|c| (c.worker, c.meter.rate())).collect();
    let speed = |w: u64| speeds.iter().find(|(k, _)| *k == w).map_or(0, |(_, s)| *s);
    let open: Vec<&Conn> = conns.iter().filter(|c| &c.net == net && c.counts()).collect();
    let (free, mut busy): (Vec<&Conn>, Vec<&Conn>) = open.into_iter().partition(|c| !st.sched.holding(c.worker));
    let mut left = n;
    for c in free.iter().rev().take(left) {
        c.cancel.cancel();
        left -= 1;
    }
    if lazy {
        // The slowest finish their piece and close; free faster ones take over what they
        // have left.
        busy.sort_by_key(|c| speed(c.worker));
        for c in busy.iter().take(left) {
            c.retire.cancel();
        }
    } else {
        busy.sort_by_key(|c| speed(c.worker));
        for c in busy.iter().take(left) {
            c.cancel.cancel();
        }
    }
}

/// What the ramp needs from this tick: bytes and fresh connections per usable network, bytes
/// left, and whether a connection is stuck with nobody free to take over.
fn observe(live: &Live, usable: &[NetHandle], conns: &[Conn], now: Instant) -> (Vec<NetNow>, Option<u64>, bool) {
    let st = lock(&live.state);
    let nets = usable
        .iter()
        .map(|n| NetNow {
            id: n.id.clone(),
            bytes: st.per_net.iter().find(|s| s.id == n.id).map_or(0, |s| s.bytes),
            fresh: st.per_conn.iter().filter(|c| c.open && c.net == n.id && c.bytes == 0).count(),
        })
        .collect();
    let left = st.sched.total().map(|t| t.saturating_sub(st.sched.downloaded()));
    let free = conns.iter().any(|c| c.counts() && !st.sched.holding(c.worker));
    let stuck = !free && !st.sched.stuck_cursors(now, STUCK_AFTER).is_empty();
    (nets, left, stuck)
}

#[allow(clippy::too_many_arguments)]
async fn supervise(
    shared: &Shared,
    id: DownloadId,
    live: &Arc<Live>,
    file: &Arc<File>,
    cancel: &CancellationToken,
    resumable: bool,
    side: &Path,
    meta: &mut Sidecar,
    first: NetworkId,
) -> End {
    // Spawn order is kept: the newest connections are the first to close.
    let mut conns: Vec<Conn> = Vec::new();
    let mut ramp = Ramp::new(first);
    let mut most = 0usize;
    let mut last_flush = Instant::now();
    let mut tick = tokio::time::interval(TICK);
    tick.set_missed_tick_behavior(tokio::time::MissedTickBehavior::Delay);

    let end = loop {
        tokio::select! {
            _ = cancel.cancelled() => break End::Cancelled,
            _ = tick.tick() => {}
        }
        let now = Instant::now();

        // Reap connections that ended. A network whose connection gave up rests; one the server
        // refused a connection on keeps the ones it has left (as Plexo does).
        let mut i = 0;
        while i < conns.len() {
            if !conns[i].join.is_finished() {
                i += 1;
                continue;
            }
            let c = conns.remove(i);
            match c.join.await {
                Ok(worker::Exit::Exhausted) => {
                    if let Some(e) = ramp.failed(&c.net, now) {
                        note_event(id, &e);
                    }
                }
                Ok(worker::Exit::Refused) => {
                    let left = alive_on(&conns, &c.net);
                    crate::note!("download {}: the server refused a connection: keeping {}", id.0, left.max(1));
                    ramp.refused(&c.net, left, now);
                }
                _ => {}
            }
        }
        if let Some(end) = verdict(live) {
            break end;
        }

        // A connection on its way out that is stuck would hold its piece until it times out:
        // it closes now, and its piece waits for the next free connection.
        {
            let st = lock(&live.state);
            for c in conns.iter().filter(|c| c.retire.is_cancelled() && !c.cancel.is_cancelled()) {
                if st.sched.stuck(c.worker, now, STUCK_AFTER) {
                    c.cancel.cancel();
                }
            }
        }

        // Close connections on networks that went away, were disabled or changed address.
        let usable = shared.usable_networks();
        for c in &conns {
            if !usable.iter().any(|n| n.id == c.net && n.epoch == c.epoch) {
                c.cancel.cancel();
            }
        }

        // How many each network runs: the ramp's call. Without ranges, one in all.
        let (nets, left, stuck) = observe(live, &usable, &conns, now);
        let (per_net, max_total) = if live.ranges {
            (per_network(shared, &live.tuning, usable.len()), MAX_TOTAL_CONNECTIONS)
        } else {
            (1, 1)
        };
        let t = Tick { now, nets: &nets, max_per_net: per_net, max_total, left, stuck };
        // Networks where more connections only did not help: the extra ones finish their piece.
        let mut lazy: Vec<NetworkId> = Vec::new();
        for e in ramp.tick(&t) {
            if let ramp::Event::Undone { net, hurt: false, .. } = &e {
                lazy.push(net.clone());
            }
            note_event(id, &e);
        }
        for n in &usable {
            let target = ramp.target(&n.id);
            let alive = alive_on(&conns, &n.id);
            for _ in alive..target {
                conns.push(spawn_conn(live, file, n, cancel));
            }
            if alive > target {
                close_some(&conns, live, &n.id, alive - target, lazy.contains(&n.id));
            }
        }

        most = most.max(conns.iter().filter(|c| !c.cancel.is_cancelled()).count());

        if resumable && last_flush.elapsed() >= SIDECAR_EVERY {
            write_sidecar(live, side, meta).await;
            last_flush = Instant::now();
        }
    };

    crate::note!("download {}: at most {most} connections at once", id.0);
    // Stop every connection; each writes out what it holds before it exits.
    for c in &conns {
        c.cancel.cancel();
    }
    let _ = tokio::time::timeout(STOP_TIMEOUT, async {
        for c in conns {
            let _ = c.join.await;
        }
    })
    .await;
    end
}
