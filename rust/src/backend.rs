//! The one engine and the one TV server of the process.
//!
//! Both live in statics, so they outlive any screen: on Android the foreground service keeps
//! the process (and so every download) running after the app is swiped away.

use anyhow::{anyhow, Context};
use std::path::PathBuf;
use std::sync::{Mutex, OnceLock};
use rustium_cast::{CastConfig, CastServer};
use rustium_engine::{Engine, EngineConfig};

static ENGINE: OnceLock<Engine> = OnceLock::new();
static CAST: Mutex<Option<CastServer>> = Mutex::new(None);
/// Where the TV server keeps its device id.
static DATA_DIR: OnceLock<PathBuf> = OnceLock::new();
/// Whether this build may add torrents (false on the iPhone, which never links the engine).
static TORRENTS: OnceLock<bool> = OnceLock::new();

pub(crate) fn start(data_dir: &str, download_dir: &str, max_active: u32, connections: u32, torrents: bool) -> anyhow::Result<()> {
    if ENGINE.get().is_some() {
        return Ok(());
    }
    let data = PathBuf::from(data_dir);
    let config = EngineConfig {
        data_dir: data.clone(),
        download_dir: PathBuf::from(download_dir),
        max_active: max_active.max(1) as usize,
        connections_per_network: connections.clamp(1, 16) as usize,
    };
    let engine = Engine::new(config).context("Cannot start the download engine")?;
    let _ = DATA_DIR.set(data);
    let _ = TORRENTS.set(torrents);
    // Two screens racing to start: keep the first engine, drop this one.
    let _ = ENGINE.set(engine);
    Ok(())
}

/// The engine's data folder, once it has started.
pub(crate) fn data_dir() -> Option<PathBuf> {
    DATA_DIR.get().cloned()
}

pub(crate) fn engine() -> anyhow::Result<&'static Engine> {
    ENGINE.get().ok_or_else(|| anyhow!("The download engine has not started yet"))
}

pub(crate) fn try_engine() -> Option<&'static Engine> {
    ENGINE.get()
}

pub(crate) fn torrents_allowed() -> bool {
    TORRENTS.get().copied().unwrap_or(false)
}

/// The TV server, started on first use and kept while the app runs.
pub(crate) fn cast(device_name: &str) -> anyhow::Result<CastServer> {
    let mut slot = CAST.lock().unwrap_or_else(|p| p.into_inner());
    if let Some(server) = slot.as_ref() {
        return Ok(server.clone());
    }
    let uuid_file = DATA_DIR.get().map(|d| d.join("cast-uuid.txt"));
    let config = CastConfig {
        server_name: format!("Rustium on {device_name}"),
        uuid_file,
        ..Default::default()
    };
    let server = CastServer::start(config).context("Cannot start sharing to TVs")?;
    *slot = Some(server.clone());
    Ok(server)
}

pub(crate) fn cast_running() -> Option<CastServer> {
    CAST.lock().unwrap_or_else(|p| p.into_inner()).clone()
}

pub(crate) fn stop_cast() {
    if let Some(server) = CAST.lock().unwrap_or_else(|p| p.into_inner()).take() {
        server.shutdown();
    }
}
