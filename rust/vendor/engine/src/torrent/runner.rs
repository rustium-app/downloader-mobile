//! Drives one torrent: metadata (state Connecting), download into `<name>.part` (Downloading),
//! then leaves the swarm and moves the file or folder into place (Completed). It remembers
//! the peers it was connected to and dials them first when the torrent starts again.

use super::flow::{self, PeerRates};
use super::{metainfo_path, parse_torrent, session, TorrentLive, TorrentMeta};
use crate::download::naming;
use crate::download::runner::Outcome;
use crate::limit::torrent_bps;
use crate::lock;
use crate::state::Shared;
use crate::store::write_atomic;
use crate::types::{DownloadId, DownloadState};
use bytes::Bytes;
use librqbit::api::TorrentIdOrHash;
use librqbit::limits::LimitsConfig;
use librqbit::{AddTorrent, AddTorrentOptions, AddTorrentResponse, ManagedTorrent, Session, TorrentStatsState};
use librqbit_core::hash_id::Id20;
use std::net::SocketAddr;
use std::path::{Path, PathBuf};
use std::str::FromStr;
use std::sync::{Arc, Mutex};
use std::time::{Duration, Instant};
use tokio::task::JoinHandle;
use tokio_util::sync::CancellationToken;

const POLL: Duration = Duration::from_millis(500);
const MIB: f64 = 1024.0 * 1024.0;
/// How long a previous run still stopping is waited for before the new one goes ahead.
const PREV_WAIT: Duration = Duration::from_secs(15);
/// Peers remembered per torrent.
const KNOWN_PEERS: usize = 60;
/// Polls between looks at who is connected.
const PEERS_EVERY: u32 = 4;
/// Resumed with nobody connected for this long: dial the peers from last time.
const REDIAL_AFTER: Duration = Duration::from_secs(8);
/// Nobody connected for this long: announce again from scratch.
const REANNOUNCE_AFTER: Duration = Duration::from_secs(120);
/// Reconnects one run makes by itself; after that, finding peers is left to BitTorrent.
const MAX_RECONNECTS: usize = 3;

pub(crate) async fn run(
    shared: Arc<Shared>,
    id: DownloadId,
    gen: u64,
    cancel: CancellationToken,
    prev: Option<JoinHandle<()>>,
) {
    // The previous run pauses the torrent as it stops. If that hangs, go ahead anyway.
    if let Some(prev) = prev {
        let _ = tokio::time::timeout(PREV_WAIT, prev).await;
    }
    let outcome = drive(&shared, id, gen, &cancel).await;
    shared.finish_run(id, gen, &cancel, outcome);
}

/// Fetches a magnet link's metainfo from peers (DHT, trackers in the link).
async fn resolve(
    session: &Arc<Session>,
    link: &str,
    cancel: &CancellationToken,
) -> Result<(Bytes, Vec<SocketAddr>), Outcome> {
    let opts = AddTorrentOptions { list_only: true, ..Default::default() };
    let res = tokio::select! {
        _ = cancel.cancelled() => return Err(Outcome::Cancelled),
        r = session.add_torrent(AddTorrent::from_url(link.to_string()), Some(opts)) => r,
    };
    match res {
        Ok(AddTorrentResponse::ListOnly(l)) => Ok((l.torrent_bytes, l.seen_peers)),
        Ok(_) => Err(Outcome::Failed("BitTorrent returned no metadata".into())),
        Err(e) => Err(Outcome::Failed(format!("Cannot get the torrent's metadata: {e:#}"))),
    }
}

/// What following a running torrent ended with.
enum Follow {
    Finished,
    Cancelled,
    Failed(String),
    /// Nobody has been connected for a while: add the torrent again, which announces afresh
    /// and dials the remembered peers.
    Reconnect,
}

/// Peers to dial first: `first`, then any of `more` not already there.
fn merge_peers(mut first: Vec<SocketAddr>, more: &[SocketAddr]) -> Vec<SocketAddr> {
    for p in more {
        if !first.contains(p) {
            first.push(*p);
        }
    }
    first
}

/// Puts the peers connected now at the front of the remembered ones.
fn remember(known: &mut Vec<SocketAddr>, connected: Vec<SocketAddr>) {
    let old = std::mem::take(known);
    *known = merge_peers(connected, &old);
    known.truncate(KNOWN_PEERS);
}


async fn drive(shared: &Arc<Shared>, id: DownloadId, gen: u64, cancel: &CancellationToken) -> Outcome {
    let Some(job) = shared.torrent_job(id, gen) else { return Outcome::Cancelled };
    let session = match session(shared).await {
        Ok(s) => s,
        Err(e) => return Outcome::Failed(format!("{e:#}")),
    };
    // The session may have just been created: hand it the overall speed limits.
    shared.rebalance_limits();

    // 1. Metainfo: saved earlier, or fetched from peers for a magnet link.
    let saved_bytes = match &job.metainfo {
        Some(p) => tokio::fs::read(p).await.ok().map(Bytes::from),
        None => None,
    };
    let (bytes, peers) = match saved_bytes {
        Some(b) => (b, Vec::new()),
        None => match resolve(&session, &job.url, cancel).await {
            Ok(x) => x,
            Err(o) => return o,
        },
    };
    let meta = match parse_torrent(&bytes) {
        Ok(m) => m,
        Err(e) => return Outcome::Failed(e.to_string()),
    };
    let saved = metainfo_path(&shared.config.data_dir, id.0);
    if job.metainfo.is_none() {
        let (path, data) = (saved.clone(), bytes.clone());
        match tokio::task::spawn_blocking(move || write_atomic(&path, &data)).await {
            Ok(Ok(())) => {}
            Ok(Err(e)) => return Outcome::Failed(format!("Cannot save the torrent: {e}")),
            Err(e) => return Outcome::Failed(format!("Cannot save the torrent: {e}")),
        }
    }
    let Some(target) = shared.settle_torrent(id, gen, &meta, &saved) else { return Outcome::Cancelled };
    let staging = naming::part_path(&target);
    let hash = Id20::from_str(&meta.info_hash).ok();

    let live = Arc::new(Mutex::new(TorrentLive {
        total: meta.total,
        downloaded: job.downloaded,
        known: job.peers.clone(),
        meta: Some(meta.clone()),
        ..Default::default()
    }));
    shared.attach_torrent(id, gen, live.clone());

    // 2. Start it, or pick it up again from the session after a pause, then follow it.
    //    Existing data in the staging folder is checked and kept, so restarts resume from
    //    what is on disk. The peers connected last time are dialed first, so a torrent with
    //    few seeds does not have to find them all over again.
    let mut readd = job.readd;
    let mut dial = merge_peers(peers, &job.peers);
    let mut reconnects = 0usize;
    loop {
        if readd {
            if let Some(hash) = hash {
                let _ = session.delete(TorrentIdOrHash::Hash(hash), false).await;
            }
        }
        let opts = AddTorrentOptions {
            overwrite: true,
            output_folder: Some(staging.to_string_lossy().into_owned()),
            initial_peers: (!dial.is_empty()).then(|| dial.clone()),
            ratelimits: LimitsConfig {
                download_bps: torrent_bps(job.tuning.down.get()),
                upload_bps: torrent_bps(job.tuning.up()),
            },
            ..Default::default()
        };
        let added = tokio::select! {
            _ = cancel.cancelled() => return Outcome::Cancelled,
            r = session.add_torrent(AddTorrent::from_bytes(bytes.clone()), Some(opts)) => r,
        };
        // Only a torrent added just now dialed `dial`; one found in the session did not.
        let dialed = matches!(added, Ok(AddTorrentResponse::Added(..))) && !dial.is_empty();
        let handle = match added.map(AddTorrentResponse::into_handle) {
            Ok(Some(h)) => h,
            Ok(None) => return Outcome::Failed("BitTorrent did not start the torrent".into()),
            Err(e) => return Outcome::Failed(format!("Cannot start the torrent: {e:#}")),
        };
        if handle.is_paused() {
            if let Err(e) = session.unpause(&handle).await {
                return Outcome::Failed(format!("Cannot resume the torrent: {e:#}"));
            }
        }
        shared.set_state(id, gen, cancel, DownloadState::Downloading);
        match follow(&session, &handle, &live, &meta, cancel, dialed, reconnects).await {
            Follow::Finished => {
                // 3. Complete: leave the swarm (no seeding).
                let _ = session.delete(TorrentIdOrHash::Id(handle.id()), false).await;
                break;
            }
            Follow::Cancelled => return Outcome::Cancelled,
            Follow::Failed(msg) => return Outcome::Failed(msg),
            Follow::Reconnect => {
                reconnects += 1;
                readd = true;
                dial = lock(&live).known.clone();
                crate::debug!("torrent {}: nobody connected, reconnecting with {} known peers", id.0, dial.len());
            }
        }
    }
    {
        let mut l = lock(&live);
        (l.down_bps, l.up_bps, l.peers, l.checking) = (0, 0, 0, false);
    }

    // 4. Move the data into place.
    let multi = meta.multi;
    match tokio::task::spawn_blocking(move || finish(&staging, &target, multi)).await {
        Ok(Ok(path)) => Outcome::Completed(path),
        Ok(Err(e)) => Outcome::Failed(format!("Cannot move the finished files: {e}")),
        Err(e) => Outcome::Failed(format!("Cannot move the finished files: {e}")),
    }
}

/// Polls a running torrent until it finishes, fails, is cancelled or needs reconnecting.
async fn follow(
    session: &Arc<Session>,
    handle: &Arc<ManagedTorrent>,
    live: &Mutex<TorrentLive>,
    meta: &TorrentMeta,
    cancel: &CancellationToken,
    dialed_known: bool,
    reconnects: usize,
) -> Follow {
    // Read-only access to the piece bitfield for the chunk map.
    let api = librqbit::Api::new(session.clone(), None);
    let mut last_have: Vec<bool> = Vec::new();
    let mut rates = PeerRates::default();
    let mut alone_since: Option<Instant> = None;
    let mut tick = 0u32;
    loop {
        tokio::select! {
            _ = cancel.cancelled() => {
                // A torrent that will not pause cleanly leaves the session, so the next start
                // adds it afresh instead of finding it half stopped.
                if session.pause(handle).await.is_err() {
                    let _ = session.delete(TorrentIdOrHash::Id(handle.id()), false).await;
                }
                return Follow::Cancelled;
            }
            _ = tokio::time::sleep(POLL) => {}
        }
        tick += 1;
        let stats = handle.stats();
        let checking = matches!(stats.state, TorrentStatsState::Initializing { .. });
        let have: Option<Vec<bool>> = api
            .api_dump_haves(TorrentIdOrHash::Id(handle.id()))
            .ok()
            .map(|(bits, len)| bits.iter().take(len as usize).map(|b| *b).collect());
        let samples = flow::live_peers(handle);
        let connected: Option<Vec<SocketAddr>> = samples
            .as_ref()
            .filter(|_| tick % PEERS_EVERY == 1)
            .map(|list| list.iter().filter_map(|p| p.addr.parse().ok()).collect());
        let peer_flow = rates.update(Instant::now(), samples.unwrap_or_default());
        let peers_now = {
            let mut l = lock(live);
            l.checking = checking;
            // While the data on disk is verified, the count is "checked so far", not progress.
            if !checking {
                l.downloaded = stats.progress_bytes;
            }
            l.total = stats.total_bytes.max(meta.total);
            l.uploaded = stats.uploaded_bytes;
            l.file_progress = stats.file_progress.clone();
            let (down, up, peers, seeds, known) = stats
                .live
                .as_ref()
                .map(|s| {
                    let p = &s.snapshot.peer_stats;
                    (
                        (s.download_speed.mbps * MIB) as u64,
                        (s.upload_speed.mbps * MIB) as u64,
                        p.live,
                        p.live_seeders,
                        p.seen,
                    )
                })
                .unwrap_or((0, 0, 0, 0, 0));
            l.down_bps = down;
            l.up_bps = up;
            l.peers = peers;
            l.seeds = seeds;
            l.known_peers = known;
            if let Some(connected) = connected.filter(|c| !c.is_empty()) {
                remember(&mut l.known, connected);
            }
            l.peer_flow = peer_flow;
            if let Some(have) = have {
                // Pieces that arrived since the last poll show as active.
                let fresh: Vec<bool> = if last_have.len() == have.len() {
                    have.iter().zip(&last_have).map(|(now, before)| *now && !*before).collect()
                } else {
                    Vec::new()
                };
                l.map = crate::types::piece_map(&have, &fresh);
                last_have = have;
            }
            peers
        };
        if stats.finished {
            return Follow::Finished;
        }
        if matches!(stats.state, TorrentStatsState::Error) {
            let msg = stats.error.unwrap_or_else(|| "BitTorrent error".into());
            let _ = session.delete(TorrentIdOrHash::Id(handle.id()), false).await;
            return Follow::Failed(msg);
        }
        // Nobody connected for a while: reconnect. Soon, if the peers from last time were
        // not dialed yet (a torrent resumed inside the session); otherwise after a long wait.
        if checking || peers_now > 0 {
            alone_since = None;
            continue;
        }
        let alone = alone_since.get_or_insert_with(Instant::now).elapsed();
        let has_known = !lock(live).known.is_empty();
        let wait = if !dialed_known && has_known && reconnects == 0 { REDIAL_AFTER } else { REANNOUNCE_AFTER };
        if alone >= wait && reconnects < MAX_RECONNECTS {
            return Follow::Reconnect;
        }
    }
}

/// Moves the staging folder's content to `target`, or to "name (n)" if `target` appeared
/// meanwhile. Retries briefly while handles close (librqbit, antivirus scanners).
fn finish(staging: &Path, target: &Path, multi: bool) -> std::io::Result<PathBuf> {
    let dir = target.parent().map(Path::to_path_buf).unwrap_or_default();
    let name = target.file_name().map(|n| n.to_string_lossy().into_owned()).unwrap_or_default();
    let free = |p: &Path| !p.exists() && (p == target || !naming::part_path(p).exists());
    let mut last = None;
    for attempt in 0..10u64 {
        let result = if multi {
            let dest = naming::unique_folder(&dir, &name, free);
            std::fs::rename(staging, &dest).map(|()| dest)
        } else {
            single_file(staging).and_then(|file| {
                let dest = naming::unique_path(&dir, &name, free);
                std::fs::rename(&file, &dest)?;
                let _ = std::fs::remove_dir_all(staging);
                Ok(dest)
            })
        };
        match result {
            Ok(dest) => return Ok(dest),
            Err(e) => last = Some(e),
        }
        std::thread::sleep(Duration::from_millis(100 * (attempt + 1)));
    }
    Err(last.unwrap_or_else(|| std::io::Error::other("rename failed")))
}

/// The one file a single-file torrent wrote into its staging folder.
fn single_file(staging: &Path) -> std::io::Result<PathBuf> {
    std::fs::read_dir(staging)?
        .filter_map(Result::ok)
        .map(|e| e.path())
        .find(|p| p.is_file())
        .ok_or_else(|| std::io::Error::new(std::io::ErrorKind::NotFound, "no downloaded file"))
}
