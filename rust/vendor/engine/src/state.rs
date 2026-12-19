//! The download list and everything that changes it: queue, controls, runner bookkeeping.

use crate::config::EngineConfig;
use crate::download::naming::{self, FALLBACK_NAME};
use crate::download::probe::Probe;
use crate::download::runner::{self, Outcome};
use crate::download::Live;
use crate::limit::{Limiter, Tuning};
use crate::lock;
use crate::net::{NetHandle, NetworkTable};
use crate::speed::unix_now;
use crate::torrent::entries::{cleanup as torrent_cleanup, RemovedTorrent};
use crate::torrent::{self, TorrentLive};
use crate::types::{ConnectionFlow, DownloadId, DownloadState, FileKind, NetworkShare, PeerFlow, Source};
use anyhow::{anyhow, bail};
use std::net::SocketAddr;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, AtomicU64};
use std::sync::{Arc, Mutex};
use tokio::sync::{Notify, OnceCell};
use tokio::task::JoinHandle;
use tokio_util::sync::CancellationToken;
use url::Url;

pub(crate) struct Run {
    pub cancel: CancellationToken,
    pub join: JoinHandle<()>,
}

pub(crate) struct Entry {
    pub id: DownloadId,
    pub url: String,
    pub final_url: Option<String>,
    pub file_name: String,
    pub path: PathBuf,
    /// The final name has been chosen (after the first probe) and its working files may exist.
    pub name_decided: bool,
    pub kind: FileKind,
    pub total: Option<u64>,
    pub downloaded: u64,
    pub resumable: bool,
    pub state: DownloadState,
    pub added_at: u64,
    pub etag: Option<String>,
    pub last_modified: Option<String>,
    /// Per-network totals of the last run, kept after it ends.
    pub shares: Vec<NetworkShare>,
    /// Bumped on every start; a runner only updates the entry while it is current.
    pub gen: u64,
    pub run: Option<Run>,
    /// A paused run still finishing; the next run waits for it.
    pub last_join: Option<JoinHandle<()>>,
    pub live: Option<Arc<Live>>,
    pub source: Source,
    /// Torrents: v1 info hash (hex), to refuse duplicates and find it in the session.
    pub info_hash: Option<String>,
    /// Torrents: metainfo saved under data_dir, once known.
    pub metainfo: Option<PathBuf>,
    /// Torrents: live stats while running.
    pub tlive: Option<Arc<Mutex<TorrentLive>>>,
    /// Speed limits and connection count the user set for this download.
    pub tuning: Arc<Tuning>,
    /// Started with Force start: it neither waits for nor counts towards the queue limit.
    pub forced: bool,
    /// Torrents: the next run takes the torrent out of the session and adds it again, which
    /// re-checks the data on disk, announces again and applies new limits.
    pub readd: bool,
    /// Torrents: peers that were connected recently, tried first on the next start.
    pub peers: Vec<SocketAddr>,
    /// The last run's traffic flow, kept (at rest) once it ends: its connections, or its peers.
    pub flow_conns: Vec<ConnectionFlow>,
    pub flow_peers: Vec<PeerFlow>,
}

impl Entry {
    pub(crate) fn new(id: DownloadId, url: String, file_name: String, path: PathBuf) -> Self {
        Self {
            id,
            url,
            final_url: None,
            kind: naming::file_kind(&file_name),
            file_name,
            path,
            name_decided: false,
            total: None,
            downloaded: 0,
            resumable: false,
            state: DownloadState::Queued,
            added_at: unix_now(),
            etag: None,
            last_modified: None,
            shares: Vec::new(),
            gen: 0,
            run: None,
            last_join: None,
            live: None,
            source: Source::Http,
            info_hash: None,
            metainfo: None,
            tlive: None,
            tuning: Arc::new(Tuning::new(0, 0, 0)),
            forced: false,
            readd: false,
            peers: Vec::new(),
            flow_conns: Vec::new(),
            flow_peers: Vec::new(),
        }
    }

    /// Torrents: the peers to remember, from the running torrent if there is one.
    pub(crate) fn current_peers(&self) -> Vec<SocketAddr> {
        match &self.tlive {
            Some(t) if !lock(t).known.is_empty() => lock(t).known.clone(),
            _ => self.peers.clone(),
        }
    }

    pub(crate) fn current_downloaded(&self) -> u64 {
        if let Some(t) = &self.tlive {
            return lock(t).downloaded;
        }
        self.live.as_ref().map(|l| lock(&l.state).downloaded()).unwrap_or(self.downloaded)
    }
}

pub(crate) struct List {
    pub next_id: u64,
    /// Oldest first.
    pub entries: Vec<Entry>,
}

pub(crate) struct Shared {
    pub config: EngineConfig,
    pub list: Mutex<List>,
    pub nets: Mutex<NetworkTable>,
    pub save_notify: Notify,
    pub shutdown: CancellationToken,
    pub rt: tokio::runtime::Handle,
    /// File cleanups of removed downloads, awaited on shutdown.
    pub cleanups: Mutex<Vec<JoinHandle<()>>>,
    /// The BitTorrent session, started with the first torrent.
    pub torrent_session: OnceCell<Arc<librqbit::Session>>,
    /// DHT for torrents (tests turn it off to stay local).
    pub torrent_dht: AtomicBool,
    /// The overall speed limits the user set, bytes per second (0: none).
    pub global_down: AtomicU64,
    pub global_up: AtomicU64,
    /// The web downloads' share of the overall download limit.
    pub web_limit: Arc<Limiter>,
    /// Downloads that run at once and connections per network, changeable while running
    /// (they start from `config`).
    pub max_active: std::sync::atomic::AtomicUsize,
    pub conns_per_network: std::sync::atomic::AtomicUsize,
}

fn same_path(a: &Path, b: &Path) -> bool {
    a.to_string_lossy().eq_ignore_ascii_case(&b.to_string_lossy())
}

impl Shared {
    pub(crate) fn request_save(&self) {
        self.save_notify.notify_one();
    }

    pub(crate) fn usable_networks(&self) -> Vec<NetHandle> {
        lock(&self.nets).usable()
    }

    pub(crate) fn add(self: &Arc<Self>, raw: &str) -> anyhow::Result<DownloadId> {
        if raw.trim_start().get(..7).is_some_and(|s| s.eq_ignore_ascii_case("magnet:")) {
            return self.add_magnet(raw);
        }
        let url = Url::parse(raw.trim())
            .map_err(|_| anyhow!("Links start with http://, https:// or magnet:?"))?;
        if !matches!(url.scheme(), "http" | "https") {
            bail!("Only web (http, https) and magnet links are supported");
        }
        if url.host_str().is_none_or(str::is_empty) {
            bail!("The link has no host");
        }
        let name = naming::from_url(&url)
            .map(|n| naming::sanitize(&n))
            .unwrap_or_else(|| FALLBACK_NAME.to_string());
        let id = {
            let mut list = lock(&self.list);
            let id = DownloadId(list.next_id);
            list.next_id += 1;
            let path = self.config.download_dir.join(&name);
            list.entries.push(Entry::new(id, url.to_string(), name, path));
            id
        };
        self.pump();
        self.request_save();
        Ok(id)
    }

    /// Starts queued downloads, oldest first, while fewer than `max_active` run. Force-started
    /// ones start at once and are not counted.
    pub(crate) fn pump(self: &Arc<Self>) {
        if self.shutdown.is_cancelled() {
            return;
        }
        self.start_queued();
        self.rebalance_limits();
    }

    fn start_queued(self: &Arc<Self>) {
        let mut list = lock(&self.list);
        let mut running = list.entries.iter().filter(|e| e.run.is_some() && !e.forced).count();
        for e in list.entries.iter_mut() {
            if e.state != DownloadState::Queued || e.run.is_some() {
                continue;
            }
            if !e.forced && running >= self.max_active.load(std::sync::atomic::Ordering::Relaxed).max(1) {
                continue;
            }
            e.gen += 1;
            e.state = DownloadState::Connecting;
            let cancel = self.shutdown.child_token();
            let prev = e.last_join.take();
            let (shared, id, gen, c) = (self.clone(), e.id, e.gen, cancel.clone());
            let join = match e.source {
                Source::Http => self.rt.spawn(runner::run(shared, id, gen, c, prev)),
                Source::Torrent => self.rt.spawn(torrent::runner::run(shared, id, gen, c, prev)),
            };
            e.run = Some(Run { cancel, join });
            if !e.forced {
                running += 1;
            }
        }
    }

    pub(crate) fn pause(self: &Arc<Self>, id: DownloadId) {
        {
            let mut list = lock(&self.list);
            if let Some(e) = list.entries.iter_mut().find(|e| e.id == id) {
                pause_entry(e);
            }
        }
        self.pump();
        self.request_save();
    }

    pub(crate) fn pause_all(self: &Arc<Self>) {
        {
            let mut list = lock(&self.list);
            list.entries.iter_mut().for_each(pause_entry);
        }
        self.rebalance_limits();
        self.request_save();
    }

    pub(crate) fn resume(self: &Arc<Self>, id: DownloadId) {
        {
            let mut list = lock(&self.list);
            if let Some(e) = list.entries.iter_mut().find(|e| e.id == id) {
                if matches!(e.state, DownloadState::Paused | DownloadState::Failed(_)) {
                    e.state = DownloadState::Queued;
                }
            }
        }
        self.pump();
        self.request_save();
    }

    pub(crate) fn resume_all(self: &Arc<Self>) {
        {
            let mut list = lock(&self.list);
            for e in list.entries.iter_mut() {
                if matches!(e.state, DownloadState::Paused | DownloadState::Failed(_)) {
                    e.state = DownloadState::Queued;
                }
            }
        }
        self.pump();
        self.request_save();
    }

    /// Removes a download. Its working files (.part, .part.rustium) always go; the finished
    /// file only with `delete_file`.
    pub(crate) fn remove(self: &Arc<Self>, id: DownloadId, delete_file: bool) {
        let removed = {
            let mut list = lock(&self.list);
            let Some(i) = list.entries.iter().position(|e| e.id == id) else { return };
            list.entries.remove(i)
        };
        let mut joins = Vec::new();
        if let Some(run) = removed.run {
            run.cancel.cancel();
            joins.push(run.join);
        }
        joins.extend(removed.last_join);
        let completed = removed.state == DownloadState::Completed;
        let (path, decided) = (removed.path, removed.name_decided);
        let torrent = (removed.source == Source::Torrent).then(|| RemovedTorrent {
            info_hash: removed.info_hash,
            path: path.clone(),
            metainfo: removed.metainfo,
            decided,
            completed,
        });
        let shared = self.clone();
        let cleanup = self.rt.spawn(async move {
            for j in joins {
                let _ = j.await;
            }
            if let Some(t) = torrent {
                return torrent_cleanup(shared, t, delete_file).await;
            }
            let _ = tokio::task::spawn_blocking(move || {
                if decided && !completed {
                    let _ = std::fs::remove_file(naming::part_path(&path));
                    let _ = std::fs::remove_file(naming::sidecar_path(&path));
                }
                if delete_file && completed {
                    let _ = std::fs::remove_file(&path);
                }
            })
            .await;
        });
        {
            let mut cleanups = lock(&self.cleanups);
            cleanups.retain(|c| !c.is_finished());
            cleanups.push(cleanup);
        }
        self.pump();
        self.request_save();
    }

    // ---- runner side ----

    /// The URL to fetch and the download's settings, if this run is still current and the
    /// download is not already done.
    pub(crate) fn received(&self, id: DownloadId) -> Option<u64> {
        let list = lock(&self.list);
        let e = list.entries.iter().find(|e| e.id == id)?;
        e.live.as_ref().map(|l| lock(&l.state).downloaded())
    }

    pub(crate) fn job(&self, id: DownloadId, gen: u64) -> Option<(String, Arc<Tuning>)> {
        let list = lock(&self.list);
        let e = list.entries.iter().find(|e| e.id == id && e.gen == gen)?;
        (e.state != DownloadState::Completed).then(|| (e.url.clone(), e.tuning.clone()))
    }

    pub(crate) fn set_state(&self, id: DownloadId, gen: u64, cancel: &CancellationToken, state: DownloadState) {
        let mut list = lock(&self.list);
        if let Some(e) = list.entries.iter_mut().find(|e| e.id == id && e.gen == gen) {
            if !cancel.is_cancelled() {
                e.state = state;
            }
        }
    }

    pub(crate) fn attach_live(&self, id: DownloadId, gen: u64, live: Arc<Live>) {
        let mut list = lock(&self.list);
        if let Some(e) = list.entries.iter_mut().find(|e| e.id == id && e.gen == gen) {
            e.live = Some(live);
        }
    }

    /// Records what the probe found and, the first time, picks the final file name and a path
    /// no other file or download uses. Returns the target path.
    ///
    /// The disk is checked with the download list unlocked: the window reads the list four
    /// times a second, and a slow, sleeping or network drive must never hold it up.
    pub(crate) async fn settle(self: &Arc<Self>, id: DownloadId, gen: u64, probe: &Probe, resumable: bool) -> Option<PathBuf> {
        for attempt in 0..3 {
            let wanted = {
                let list = lock(&self.list);
                let e = list.entries.iter().find(|e| e.id == id && e.gen == gen)?;
                if e.name_decided {
                    None
                } else {
                    let original = Url::parse(&e.url).ok();
                    let raw = probe
                        .name
                        .clone()
                        .or_else(|| naming::from_url(&probe.final_url))
                        .or_else(|| original.as_ref().and_then(naming::from_url))
                        .unwrap_or_else(|| FALLBACK_NAME.to_string());
                    let reserved: Vec<PathBuf> = list
                        .entries
                        .iter()
                        .filter(|e| e.id != id && e.name_decided && e.state != DownloadState::Completed)
                        .map(|e| e.path.clone())
                        .collect();
                    Some((naming::sanitize(&raw), reserved))
                }
            };
            let Some((name, reserved)) = wanted else { break };
            let me = self.clone();
            let path = tokio::task::spawn_blocking(move || {
                naming::unique_path(&me.config.download_dir, &name, |p| {
                    naming::free_on_disk(p) && !reserved.iter().any(|r| same_path(r, p))
                })
            })
            .await
            .ok()?;
            let mut list = lock(&self.list);
            // Another download may have taken the same name meanwhile: look again (the last
            // try keeps what it found; the disk check still holds).
            let taken = list.entries.iter().any(|e| {
                e.id != id && e.name_decided && e.state != DownloadState::Completed && same_path(&e.path, &path)
            });
            if taken && attempt < 2 {
                continue;
            }
            let e = list.entries.iter_mut().find(|e| e.id == id && e.gen == gen)?;
            if !e.name_decided {
                e.file_name = path.file_name().map(|n| n.to_string_lossy().into_owned()).unwrap_or_default();
                e.kind = naming::file_kind(&e.file_name);
                e.path = path;
                e.name_decided = true;
            }
            break;
        }
        let path = {
            let mut list = lock(&self.list);
            let e = list.entries.iter_mut().find(|e| e.id == id && e.gen == gen)?;
            e.total = probe.total;
            e.resumable = resumable;
            e.final_url = Some(probe.final_url.to_string());
            e.etag = probe.etag.clone();
            e.last_modified = probe.last_modified.clone();
            e.path.clone()
        };
        self.request_save();
        Some(path)
    }

    pub(crate) fn finish_run(self: &Arc<Self>, id: DownloadId, gen: u64, cancel: &CancellationToken, outcome: Outcome) {
        {
            let mut list = lock(&self.list);
            if let Some(e) = list.entries.iter_mut().find(|e| e.id == id) {
                let mine = e.gen == gen;
                if mine {
                    if let Some(t) = e.tlive.take() {
                        let t = lock(&t);
                        if !t.known.is_empty() {
                            e.peers = t.known.clone();
                        }
                        e.downloaded = t.downloaded;
                        if t.total > 0 {
                            e.total = Some(t.total);
                        }
                        e.flow_peers = t
                            .peer_flow
                            .iter()
                            .map(|p| PeerFlow { down_bps: 0, up_bps: 0, ..p.clone() })
                            .collect();
                    }
                    if let Some(live) = e.live.take() {
                        let mut st = lock(&live.state);
                        e.downloaded = st.downloaded();
                        e.shares = st
                            .shares()
                            .into_iter()
                            .map(|s| NetworkShare { speed_bps: 0, ..s })
                            .collect();
                        if e.total.is_none() {
                            e.total = st.sched.total();
                        }
                        e.flow_conns = st
                            .conn_flows()
                            .into_iter()
                            .map(|c| ConnectionFlow { speed_bps: 0, open: false, ..c })
                            .collect();
                    }
                    e.run = None;
                }
                match outcome {
                    // A finished file is finished, even if a pause raced with the last bytes.
                    Outcome::Completed(path) => {
                        e.state = DownloadState::Completed;
                        if let Some(name) = path.file_name() {
                            e.file_name = name.to_string_lossy().into_owned();
                        }
                        e.path = path;
                        match e.total {
                            Some(t) => e.downloaded = t,
                            None => e.total = Some(e.downloaded),
                        }
                    }
                    Outcome::Failed(msg) if mine && !cancel.is_cancelled() => {
                        e.state = DownloadState::Failed(msg);
                    }
                    _ => {}
                }
            }
        }
        self.pump();
        self.request_save();
    }
}

pub(crate) fn pause_entry(e: &mut Entry) {
    if matches!(e.state, DownloadState::Queued | DownloadState::Connecting | DownloadState::Downloading) {
        e.state = DownloadState::Paused;
        e.forced = false;
        if let Some(run) = e.run.take() {
            run.cancel.cancel();
            e.last_join = Some(run.join);
        }
    }
}
