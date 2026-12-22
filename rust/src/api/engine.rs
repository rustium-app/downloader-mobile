//! Downloads: what the list, the add sheet and the details sheet call.
//!
//! Every function exists on every phone so the Dart side is one codebase. On the iPhone the
//! engine is not built in (downloads go through iOS itself), so these return nothing or say so.

use flutter_rust_bridge::frb;

/// One download, as a row of the list shows it.
#[derive(Debug, Clone)]
pub struct Item {
    pub id: i64,
    pub url: String,
    pub name: String,
    /// Final path of the file (or the torrent's folder) once complete.
    pub path: String,
    /// video, music, document, archive, program, image or other.
    pub kind: String,
    /// web or torrent.
    pub source: String,
    /// queued, connecting, downloading, checking, paused, done or failed.
    pub state: String,
    pub error: Option<String>,
    pub total: Option<i64>,
    pub done: i64,
    pub speed: i64,
    pub upload: i64,
    pub eta: Option<i64>,
    pub connections: u32,
    pub peers: u32,
    pub resumable: bool,
    /// Unix seconds.
    pub added_at: i64,
    pub forced: bool,
    /// Connections the user picked for this download (1 to 16); None: the default.
    pub connections_limit: Option<u32>,
    pub down_limit: i64,
    pub up_limit: i64,
    pub shares: Vec<Share>,
}

/// Bytes one network carried for one download.
#[derive(Debug, Clone)]
pub struct Share {
    pub network: String,
    pub bytes: i64,
    pub speed: i64,
}

/// One network the engine can use.
#[derive(Debug, Clone)]
pub struct Net {
    pub id: String,
    pub name: String,
    /// wifi, ethernet, phone (mobile data) or other.
    pub kind: String,
    pub enabled: bool,
    pub speed: i64,
}

#[derive(Debug, Clone)]
pub struct Totals {
    pub down: i64,
    pub up: i64,
    pub active: u32,
    pub queued: u32,
    pub paused: u32,
    pub done: u32,
    pub failed: u32,
    /// Bytes still to come across running and paused downloads with a known size.
    pub left: i64,
    /// Share of all known bytes already on disk, 0 to 1.
    pub progress: f64,
}

/// One slice of the file in the chunk map.
#[derive(Debug, Clone)]
pub struct Cell {
    pub done: f32,
    pub active: bool,
    pub stalled: bool,
}

#[derive(Debug, Clone)]
pub struct Conn {
    pub number: u32,
    pub network: String,
    pub bytes: i64,
    pub speed: i64,
    pub open: bool,
}

#[derive(Debug, Clone)]
pub struct Peer {
    pub addr: String,
    pub client: Option<String>,
    pub down: i64,
    pub up: i64,
}

#[derive(Debug, Clone)]
pub struct TorrentFile {
    pub name: String,
    pub size: i64,
    pub done: i64,
}

/// The details sheet of one download.
#[derive(Debug, Clone)]
pub struct Details {
    pub cells: Vec<Cell>,
    pub host: Option<String>,
    pub uploaded: i64,
    pub seeds: u32,
    pub peers: u32,
    pub known_peers: u32,
    pub pieces: Option<u32>,
    pub piece_size: Option<i64>,
    pub trackers: Vec<String>,
    pub files: Vec<TorrentFile>,
    pub info_hash: Option<String>,
    pub magnet: Option<String>,
    pub connections: Vec<Conn>,
    pub peer_flow: Vec<Peer>,
}

#[frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
    // The JNI layer logs every call at verbose level; keep the phone's log readable.
    log::set_max_level(log::LevelFilter::Warn);
}

/// Starts the engine once per process; later calls do nothing. `torrents` is false in builds
/// that must not add torrents.
pub fn start(
    data_dir: String,
    download_dir: String,
    max_active: u32,
    connections: u32,
    torrents: bool,
) -> anyhow::Result<()> {
    #[cfg(not(target_os = "ios"))]
    {
        crate::backend::start(&data_dir, &download_dir, max_active, connections, torrents)
    }
    #[cfg(target_os = "ios")]
    {
        let _ = (data_dir, download_dir, max_active, connections, torrents);
        Ok(())
    }
}

/// Whether this build carries the engine (false on the iPhone).
#[frb(sync)]
pub fn has_engine() -> bool {
    cfg!(not(target_os = "ios"))
}

/// Adds a web link or a magnet link. Returns the new download's id.
pub fn add(url: String) -> anyhow::Result<i64> {
    #[cfg(not(target_os = "ios"))]
    {
        let url = url.trim().to_string();
        if url.starts_with("magnet:") && !crate::backend::torrents_allowed() {
            anyhow::bail!("Torrents are not in this edition");
        }
        Ok(crate::backend::engine()?.add(&url)?.0 as i64)
    }
    #[cfg(target_os = "ios")]
    {
        let _ = url;
        anyhow::bail!("Not on iPhone")
    }
}

/// Adds a .torrent file (its content is copied, so the file may go afterwards).
pub fn add_torrent_file(path: String) -> anyhow::Result<i64> {
    #[cfg(not(target_os = "ios"))]
    {
        if !crate::backend::torrents_allowed() {
            anyhow::bail!("Torrents are not in this edition");
        }
        Ok(crate::backend::engine()?.add_torrent_file(std::path::Path::new(&path))?.0 as i64)
    }
    #[cfg(target_os = "ios")]
    {
        let _ = path;
        anyhow::bail!("Not on iPhone")
    }
}

#[frb(sync)]
pub fn pause(id: i64) {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.pause(rustium_engine::DownloadId(id as u64));
    }
    let _ = id;
}

#[frb(sync)]
pub fn resume(id: i64) {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.resume(rustium_engine::DownloadId(id as u64));
    }
    let _ = id;
}

#[frb(sync)]
pub fn force_start(id: i64) {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.force_start(rustium_engine::DownloadId(id as u64));
    }
    let _ = id;
}

/// Torrents: ask trackers and known peers again.
#[frb(sync)]
pub fn reconnect(id: i64) {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.reconnect(rustium_engine::DownloadId(id as u64));
    }
    let _ = id;
}

/// Removes a download. Unfinished parts always go; a finished file only with `delete_file`.
#[frb(sync)]
pub fn remove(id: i64, delete_file: bool) {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.remove(rustium_engine::DownloadId(id as u64), delete_file);
        crate::kept::forget(id as u64);
    }
    let _ = (id, delete_file);
}

#[frb(sync)]
pub fn pause_all() {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.pause_all();
    }
}

#[frb(sync)]
pub fn resume_all() {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.resume_all();
    }
}

/// Connections for one web download: 2, 4, 6 or 8; 0 for the default.
#[frb(sync)]
pub fn set_connections(id: i64, connections: u32) {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        let pick = (connections > 0).then_some(connections.min(16) as u8);
        e.set_connections(rustium_engine::DownloadId(id as u64), pick);
    }
    let _ = (id, connections);
}

/// One download's own limits, bytes per second (0: none). Upload applies to torrents, which
/// keep at least 16 KB/s each way.
#[frb(sync)]
pub fn set_download_limits(id: i64, down: i64, up: i64) {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.set_limits(
            rustium_engine::DownloadId(id as u64),
            rustium_engine::SpeedLimits { down_bps: down.max(0) as u64, up_bps: up.max(0) as u64 },
        );
    }
    let _ = (id, down, up);
}

/// How many downloads run at once (1 to 10 in the app). Takes effect straight away.
#[frb(sync)]
pub fn set_max_active(n: u32) {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.set_max_active(n.clamp(1, 10) as usize);
    }
    let _ = n;
}

/// Connections each network opens per download (1 to 16, 16 in all at most).
#[frb(sync)]
pub fn set_default_connections(n: u32) {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.set_default_connections(n.clamp(1, 16) as usize);
    }
    let _ = n;
}

/// Overall download limit in bytes per second (0: none) and upload limit for torrents.
#[frb(sync)]
pub fn set_speed_limit(down: i64, up: i64) {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.set_global_limits(rustium_engine::SpeedLimits {
            down_bps: down.max(0) as u64,
            up_bps: up.max(0) as u64,
        });
    }
    let _ = (down, up);
}

#[frb(sync)]
pub fn speed_limit() -> Vec<i64> {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        let l = e.global_limits();
        return vec![l.down_bps as i64, l.up_bps as i64];
    }
    vec![0, 0]
}

/// Every download, newest first.
#[frb(sync)]
pub fn items() -> Vec<Item> {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        return e.snapshot().into_iter().map(crate::convert::item).collect();
    }
    Vec::new()
}

#[frb(sync)]
pub fn networks() -> Vec<Net> {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        return e.networks().into_iter().map(crate::convert::net).collect();
    }
    Vec::new()
}

#[frb(sync)]
pub fn set_network_enabled(id: String, enabled: bool) {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        e.set_network_enabled(&rustium_engine::NetworkId(id), enabled);
        return;
    }
    let _ = (id, enabled);
}

#[frb(sync)]
pub fn totals() -> Totals {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        return crate::convert::totals(e);
    }
    Totals { down: 0, up: 0, active: 0, queued: 0, paused: 0, done: 0, failed: 0, left: 0, progress: 0.0 }
}

#[frb(sync)]
pub fn details(id: i64) -> Option<Details> {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        let mut d = crate::convert::details(e.details(rustium_engine::DownloadId(id as u64))?);
        let done = e.snapshot().iter().any(|x| x.id.0 == id as u64 && x.state == rustium_engine::DownloadState::Completed);
        if done {
            crate::kept::finished(id as u64, &mut d.connections);
        }
        return Some(d);
    }
    let _ = id;
    None
}
