//! The public handle. Every method is synchronous and non-blocking: it changes shared state or
//! hands work to the engine's own tokio runtime.

use crate::config::EngineConfig;
use crate::limit::Limiter;
use crate::lock;
use crate::net::{self, NetworkTable};
use crate::state::Shared;
use crate::store;
use crate::types::{
    DownloadDetails, DownloadId, DownloadSnapshot, ExternalNetwork, NetworkId, NetworkInfo, SpeedLimits,
};
use anyhow::Context;
use std::path::Path;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::runtime::Runtime;
use tokio::sync::Notify;
use tokio::task::JoinHandle;
use tokio_util::sync::CancellationToken;

const RESCAN_EVERY: Duration = Duration::from_secs(5);
const SAVE_DEBOUNCE: Duration = Duration::from_millis(300);
/// How long dropping the engine waits for downloads to save their progress.
const SHUTDOWN_WAIT: Duration = Duration::from_secs(5);

/// The download engine. Cheap to clone; all clones share one engine, which shuts down (saving
/// every download's progress) when the last clone is dropped.
#[derive(Clone)]
pub struct Engine {
    inner: Arc<Inner>,
}

struct Inner {
    rt: Option<Runtime>,
    shared: Arc<Shared>,
}

impl Engine {
    /// Starts the engine: its own multi-thread runtime, network detection, and the saved list
    /// (unfinished downloads come back Paused).
    pub fn new(config: EngineConfig) -> anyhow::Result<Engine> {
        Self::build(config, None)
    }

    /// Test hook: uses exactly `networks` (each bound to its `local_ip`, no adapter pinning)
    /// instead of detecting adapters, and never rescans.
    #[doc(hidden)]
    pub fn with_networks(config: EngineConfig, networks: Vec<NetworkInfo>) -> anyhow::Result<Engine> {
        Self::build(config, Some(networks))
    }

    fn build(config: EngineConfig, fixed: Option<Vec<NetworkInfo>>) -> anyhow::Result<Engine> {
        let config = config.normalized();
        std::fs::create_dir_all(&config.data_dir)
            .with_context(|| format!("Cannot create {}", config.data_dir.display()))?;
        std::fs::create_dir_all(&config.download_dir)
            .with_context(|| format!("Cannot create {}", config.download_dir.display()))?;
        let rt = tokio::runtime::Builder::new_multi_thread()
            .worker_threads(4)
            .thread_name("rustium-engine")
            .enable_all()
            .build()
            .context("Cannot start the engine runtime")?;
        let _guard = rt.enter();

        let mut stored = store::load(&config.data_dir.join(store::FILE_NAME));
        // Saved torrent details are recorded by full path. If the data folder
        // moved (a portable copy taken elsewhere, say), find them in the new place.
        for d in &mut stored.downloads {
            if d.metainfo.as_ref().is_some_and(|p| !p.exists()) {
                let here = crate::torrent::metainfo_path(&config.data_dir, d.id);
                if here.exists() {
                    d.metainfo = Some(here);
                }
            }
        }
        // Phones: the host app reports networks (`set_external_networks`); a rescan here would
        // find none and drop them.
        let rescan = fixed.is_none() && !cfg!(any(target_os = "android", target_os = "ios"));
        let table = match fixed {
            Some(nets) => NetworkTable::fixed(nets),
            None => {
                let disabled = stored.disabled_networks.iter().cloned().map(NetworkId).collect();
                let mut table = NetworkTable::new(disabled);
                if let Ok(found) = net::scan() {
                    table.update(found);
                }
                table
            }
        };
        let (max_active, conns) = (config.max_active, config.connections_per_network);
        let shared = Arc::new(Shared {
            config,
            list: Mutex::new(store::restore(&stored)),
            nets: Mutex::new(table),
            save_notify: Notify::new(),
            shutdown: CancellationToken::new(),
            rt: rt.handle().clone(),
            cleanups: Mutex::new(Vec::new()),
            torrent_session: tokio::sync::OnceCell::new(),
            torrent_dht: AtomicBool::new(true),
            global_down: AtomicU64::new(stored.down_limit),
            global_up: AtomicU64::new(stored.up_limit),
            web_limit: Arc::new(Limiter::new(stored.down_limit)),
            max_active: std::sync::atomic::AtomicUsize::new(max_active),
            conns_per_network: std::sync::atomic::AtomicUsize::new(conns),
        });
        rt.spawn(saver(shared.clone()));
        if rescan {
            rt.spawn(monitor(shared.clone()));
        }
        shared.request_save();
        Ok(Engine { inner: Arc::new(Inner { rt: Some(rt), shared }) })
    }

    fn shared(&self) -> &Arc<Shared> {
        &self.inner.shared
    }

    /// Detected networks with their current speed.
    pub fn networks(&self) -> Vec<NetworkInfo> {
        lock(&self.shared().nets).infos()
    }

    /// Replaces the networks with those the host app found (Android: Wi-Fi, mobile data,
    /// Ethernet, each with its network handle). An empty list means the system default route.
    pub fn set_external_networks(&self, networks: Vec<ExternalNetwork>) {
        lock(&self.shared().nets).update(net::from_external(networks));
    }

    /// Turns a network on or off for every download; running downloads adjust within a second.
    pub fn set_network_enabled(&self, id: &NetworkId, enabled: bool) {
        lock(&self.shared().nets).set_enabled(id, enabled);
        self.shared().request_save();
    }

    /// Adds an http(s) download or a `magnet:?` link; it starts now or waits as Queued.
    pub fn add(&self, url: &str) -> anyhow::Result<DownloadId> {
        self.shared().add(url)
    }

    /// Adds a .torrent file (its content is copied, so the file may be deleted afterwards).
    pub fn add_torrent_file(&self, path: &Path) -> anyhow::Result<DownloadId> {
        self.shared().add_torrent_file(path)
    }

    /// Test hook: turns the BitTorrent DHT off, so tests stay on the local machine. Only
    /// takes effect before the first torrent starts.
    #[doc(hidden)]
    pub fn set_torrent_dht(&self, enabled: bool) {
        self.shared().torrent_dht.store(enabled, Ordering::Relaxed);
    }

    pub fn pause(&self, id: DownloadId) {
        self.shared().pause(id);
    }

    /// Resumes a paused download, or retries a failed one.
    pub fn resume(&self, id: DownloadId) {
        self.shared().resume(id);
    }

    /// Removes a download from the list. Unfinished working files are always deleted; a finished
    /// file only when `delete_file` is true.
    pub fn remove(&self, id: DownloadId, delete_file: bool) {
        self.shared().remove(id, delete_file);
    }

    pub fn pause_all(&self) {
        self.shared().pause_all();
    }

    /// Resumes every paused or failed download (queued behind `max_active`).
    pub fn resume_all(&self) {
        self.shared().resume_all();
    }

    /// Every download, newest first.
    pub fn snapshot(&self) -> Vec<DownloadSnapshot> {
        self.shared().snapshot()
    }

    /// Chunk map, peers, trackers and files of one download, for a details panel. `None` when
    /// the download is gone.
    pub fn details(&self, id: DownloadId) -> Option<DownloadDetails> {
        self.shared().details(id)
    }

    /// Combined speed of all networks, bytes per second.
    pub fn total_speed_bps(&self) -> u64 {
        let http = lock(&self.shared().nets).total_speed();
        http + self.shared().torrent_speed()
    }

    /// Combined upload speed (torrents share what they have while they download).
    pub fn total_upload_bps(&self) -> u64 {
        self.shared().torrent_upload_speed()
    }

    /// Starts a download now, whatever the queue limit says. One that is already running
    /// keeps running and stops counting towards the limit.
    pub fn force_start(&self, id: DownloadId) {
        self.shared().force_start(id);
    }

    /// Torrents: announces again and dials the peers it knew (the data on disk is checked
    /// on the way). For a torrent that sits with nobody connected.
    pub fn reconnect(&self, id: DownloadId) {
        self.shared().reconnect(id);
    }

    /// Torrents: verifies the data on disk again and carries on from what is really there.
    pub fn recheck(&self, id: DownloadId) {
        self.shared().recheck(id);
    }

    /// Sets one download's own speed limits (0: none). Torrents cannot go below 16 KB/s.
    pub fn set_limits(&self, id: DownloadId, limits: SpeedLimits) {
        self.shared().set_limits(id, limits);
    }

    /// Sets how many connections one web download uses: 2, 4, 6 or 8, or None for the default.
    pub fn set_connections(&self, id: DownloadId, connections: Option<u8>) {
        self.shared().set_connections(id, connections);
    }

    /// Connections a web download uses on each network when the user chose none.
    pub fn default_connections(&self) -> u8 {
        self.shared().conns_per_network.load(Ordering::Relaxed) as u8
    }

    /// Changes how many downloads run at once (1 or more); queued ones start at once if there
    /// is room now.
    pub fn set_max_active(&self, n: usize) {
        self.shared().max_active.store(n.max(1), Ordering::Relaxed);
        self.shared().pump();
    }

    /// Changes the connections each network opens for downloads with no count of their own
    /// (1 to 16; 16 in all at most). Running downloads use it when they next reconnect.
    pub fn set_default_connections(&self, n: usize) {
        self.shared().conns_per_network.store(n.clamp(1, crate::config::MAX_TOTAL_CONNECTIONS), Ordering::Relaxed);
    }

    /// Speed limits for all downloads together.
    pub fn global_limits(&self) -> SpeedLimits {
        self.shared().global_limits()
    }

    pub fn set_global_limits(&self, limits: SpeedLimits) {
        self.shared().set_global_limits(limits);
    }
}

fn serialize(shared: &Shared) -> Vec<u8> {
    let disabled = lock(&shared.nets).disabled_ids();
    let file = {
        let list = lock(&shared.list);
        store::to_file(&list, disabled, shared.global_limits())
    };
    serde_json::to_vec_pretty(&file).unwrap_or_default()
}

/// Writes the list shortly after each change (changes in a burst are written once).
async fn saver(shared: Arc<Shared>) {
    loop {
        tokio::select! {
            _ = shared.shutdown.cancelled() => return,
            _ = shared.save_notify.notified() => {}
        }
        tokio::select! {
            _ = shared.shutdown.cancelled() => return,
            _ = tokio::time::sleep(SAVE_DEBOUNCE) => {}
        }
        let bytes = serialize(&shared);
        let path = shared.config.data_dir.join(store::FILE_NAME);
        let _ = tokio::task::spawn_blocking(move || store::write_atomic(&path, &bytes)).await;
    }
}

/// Rescans adapters so a phone plugged in mid-download joins it.
async fn monitor(shared: Arc<Shared>) {
    let mut tick = tokio::time::interval(RESCAN_EVERY);
    tick.tick().await;
    loop {
        tokio::select! {
            _ = shared.shutdown.cancelled() => return,
            _ = tick.tick() => {}
        }
        if let Ok(Ok(found)) = tokio::task::spawn_blocking(net::scan).await {
            lock(&shared.nets).update(found);
        }
    }
}

impl Drop for Inner {
    fn drop(&mut self) {
        let shared = self.shared.clone();
        shared.shutdown.cancel();
        let mut joins: Vec<JoinHandle<()>> = {
            let mut list = lock(&shared.list);
            list.entries
                .iter_mut()
                .flat_map(|e| e.run.take().map(|r| r.join).into_iter().chain(e.last_join.take()))
                .collect()
        };
        joins.append(&mut lock(&shared.cleanups));
        if let Some(rt) = self.rt.take() {
            if tokio::runtime::Handle::try_current().is_err() {
                // Let every download stop its connections and write its sidecar.
                rt.block_on(async {
                    let _ = tokio::time::timeout(SHUTDOWN_WAIT, async {
                        for j in joins {
                            let _ = j.await;
                        }
                        if let Some(session) = shared.torrent_session.get() {
                            session.stop().await;
                        }
                    })
                    .await;
                });
                rt.shutdown_timeout(Duration::from_secs(2));
            } else {
                rt.shutdown_background();
            }
        }
        let bytes = serialize(&shared);
        let _ = store::write_atomic(&shared.config.data_dir.join(store::FILE_NAME), &bytes);
    }
}
