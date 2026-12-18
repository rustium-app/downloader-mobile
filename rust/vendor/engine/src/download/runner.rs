//! Drives one download from probe to finished file: opens connections on every usable network,
//! adds them as networks appear, saves progress, decides success or failure.

use super::http::FetchError;
use super::probe::{probe, Probe};
use super::ranges::RangeSet;
use super::sched::{segment_size, Sched};
use super::sidecar::{self, Sidecar};
use super::{file, naming, worker, Live};
use crate::config::MAX_TOTAL_CONNECTIONS;
use crate::limit::Tuning;
use crate::lock;
use crate::net::NetHandle;
use crate::speed::jitter;
use crate::state::Shared;
use crate::types::{DownloadId, DownloadState, NetworkId};
use std::collections::HashMap;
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
/// A network whose connection gave up gets no new ones for this long.
const NETWORK_COOLDOWN: Duration = Duration::from_secs(20);
/// Errors and no new byte for this long fail the download.
const NO_PROGRESS_LIMIT: Duration = Duration::from_secs(120);
/// Fatal answers (404, 403...) in a row that fail the download.
const FATAL_STREAK_LIMIT: u32 = 3;
const PROBE_ATTEMPTS: u32 = 5;
const STOP_TIMEOUT: Duration = Duration::from_secs(10);
/// After a server refused a network's extra connection, how long before it may try one more.
const REFUSAL_RECOVER: Duration = Duration::from_secs(60);

/// Connections each network runs: the configured count, within 16 in total. A count the
/// user chose is for the whole download, shared out between the networks.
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
    cancel: CancellationToken,
    join: JoinHandle<worker::Exit>,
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
    let outcome = drive(&shared, id, gen, &cancel).await;
    shared.finish_run(id, gen, &cancel, outcome);
}

async fn probe_with_retries(
    shared: &Shared,
    url: &Url,
    cancel: &CancellationToken,
) -> Result<Probe, Outcome> {
    let mut last = String::from("Could not reach the server");
    for attempt in 0..PROBE_ATTEMPTS {
        // Rotate networks between attempts: one that cannot reach the server should not decide.
        let nets = shared.usable_networks();
        let Some(net) = nets.get(attempt as usize % nets.len().max(1)) else { break };
        let res = tokio::select! {
            _ = cancel.cancelled() => return Err(Outcome::Cancelled),
            r = probe(&net.client, url) => r,
        };
        let mut wait = jitter(worker::backoff(attempt + 1));
        match res {
            Ok(p) => return Ok(p),
            Err(FetchError::Fatal(m)) => return Err(Outcome::Failed(m)),
            Err(FetchError::Busy(m, after)) => {
                wait = wait.max(after.unwrap_or_default());
                last = m;
            }
            Err(FetchError::Transient(m)) => last = m,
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
    let probe = match probe_with_retries(shared, &url, cancel).await {
        Ok(p) => p,
        Err(o) => return o,
    };
    let resumable = probe.ranges && probe.total.is_some();
    let Some(target) = shared.settle(id, gen, &probe, resumable) else { return Outcome::Cancelled };
    let part = naming::part_path(&target);
    let side = naming::sidecar_path(&target);
    let total = probe.total;
    // One segment per connection the download starts with (IDM-style).
    let networks = shared.usable_networks().len();
    let conns = if resumable { per_network(shared, &tuning, networks) * networks } else { 1 };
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

    let end = supervise(shared, &live, &file, cancel, resumable, &side, &mut meta).await;
    match end {
        End::Complete => {
            let total = lock(&live.state).sched.total().unwrap_or(0);
            let done = tokio::task::spawn_blocking(move || -> std::io::Result<PathBuf> {
                file.set_len(total)?;
                file.sync_all()?;
                drop(file);
                let dest = file::finish(&part, &target)?;
                let _ = std::fs::remove_file(&side);
                Ok(dest)
            })
            .await;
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

fn spawn_conn(live: &Arc<Live>, file: &Arc<File>, net: &NetHandle, parent: &CancellationToken) -> Conn {
    static NEXT_WORKER: AtomicU64 = AtomicU64::new(1);
    let id = NEXT_WORKER.fetch_add(1, Ordering::Relaxed);
    let cancel = parent.child_token();
    let join = tokio::spawn(worker::run(live.clone(), file.clone(), net.clone(), id, cancel.clone()));
    Conn { net: net.id.clone(), epoch: net.epoch, cancel, join }
}

async fn supervise(
    shared: &Shared,
    live: &Arc<Live>,
    file: &Arc<File>,
    cancel: &CancellationToken,
    resumable: bool,
    side: &Path,
    meta: &mut Sidecar,
) -> End {
    let mut conns: Vec<Conn> = Vec::new();
    let mut cooldown: HashMap<NetworkId, Instant> = HashMap::new();
    // Networks a server refused extra connections on: the most they may run now, and since when.
    let mut limits: HashMap<NetworkId, (usize, Instant)> = HashMap::new();
    let mut last_flush = Instant::now();
    let mut tick = tokio::time::interval(TICK);
    tick.set_missed_tick_behavior(tokio::time::MissedTickBehavior::Delay);

    let end = loop {
        tokio::select! {
            _ = cancel.cancelled() => break End::Cancelled,
            _ = tick.tick() => {}
        }

        // Reap connections that ended. A network whose connection gave up rests a while; one
        // the server refused a connection on keeps the ones it has left (as Plexo does).
        let mut i = 0;
        while i < conns.len() {
            if conns[i].join.is_finished() {
                let c = conns.swap_remove(i);
                match c.join.await {
                    Ok(worker::Exit::Exhausted) => {
                        cooldown.insert(c.net, Instant::now() + NETWORK_COOLDOWN);
                    }
                    Ok(worker::Exit::Refused) => {
                        let left = conns.iter().filter(|o| o.net == c.net && !o.cancel.is_cancelled()).count();
                        crate::debug!("server refused a connection on {}: keeping {}", c.net.0, left.max(1));
                        limits.insert(c.net, (left.max(1), Instant::now()));
                    }
                    _ => {}
                }
            } else {
                i += 1;
            }
        }
        if let Some(end) = verdict(live) {
            break end;
        }

        // Retire connections on networks that went away, were disabled or changed address.
        let usable = shared.usable_networks();
        for c in &conns {
            if !usable.iter().any(|n| n.id == c.net && n.epoch == c.epoch) {
                c.cancel.cancel();
            }
        }
        let now = Instant::now();
        let ready: Vec<&NetHandle> =
            usable.iter().filter(|n| cooldown.get(&n.id).is_none_or(|t| *t <= now)).collect();

        if live.ranges {
            // Every network gets its share of connections; one plugged in mid-download joins here.
            let per_net = per_network(shared, &live.tuning, usable.len());
            // A refused network may try one more connection each REFUSAL_RECOVER.
            limits.retain(|_, (limit, since)| {
                if now.duration_since(*since) >= REFUSAL_RECOVER {
                    *limit += 1;
                    *since = now;
                }
                *limit < per_net
            });
            for n in ready {
                let target = limits.get(&n.id).map_or(per_net, |(l, _)| (*l).min(per_net));
                let alive = conns.iter().filter(|c| c.net == n.id && !c.cancel.is_cancelled()).count();
                for _ in alive..target {
                    conns.push(spawn_conn(live, file, n, cancel));
                }
                // Fewer wanted than are open (the user lowered the count): close the extra ones.
                let open = conns.iter().filter(|c| c.net == n.id && !c.cancel.is_cancelled());
                open.skip(target).for_each(|c| c.cancel.cancel());
            }
        } else if !conns.iter().any(|c| !c.cancel.is_cancelled()) {
            // No ranges: one connection, on the best network that is ready.
            if let Some(n) = ready.first() {
                conns.push(spawn_conn(live, file, n, cancel));
            }
        }

        if resumable && last_flush.elapsed() >= SIDECAR_EVERY {
            write_sidecar(live, side, meta).await;
            last_flush = Instant::now();
        }
    };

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
