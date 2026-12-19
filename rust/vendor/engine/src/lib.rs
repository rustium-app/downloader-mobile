//! Rustium Downloader engine: segmented downloads spread across every network.
//!
//! Each download is cut into blocks fetched over several connections, and every connection is
//! pinned to one network adapter (Wi-Fi, Ethernet, a tethered phone), so one file can use all of
//! them at once. See README.md for the design.

mod config;
mod control;
mod details;
mod download;
mod engine;
mod limit;
pub mod log;
mod net;
mod snapshot;
mod speed;
mod state;
mod store;
mod torrent;
pub mod types;

pub use config::EngineConfig;
pub use engine::Engine;
pub use types::*;

/// Whether `RUSTIUM_DEBUG` is set: connection and error events then go to stderr.
pub(crate) fn debug_enabled() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| std::env::var_os("RUSTIUM_DEBUG").is_some())
}

macro_rules! debug {
    ($($arg:tt)*) => {
        if $crate::debug_enabled() {
            eprintln!("[rustium {:>7}ms] {}", $crate::speed::now_ms(), format!($($arg)*));
        }
    };
}
pub(crate) use debug;

macro_rules! note {
    ($($arg:tt)*) => {{
        let text = format!($($arg)*);
        $crate::debug!("{text}");
        $crate::log::line(&text);
    }};
}
pub(crate) use note;

/// Locks a mutex, recovering the data if a panicking thread poisoned it.
pub(crate) fn lock<T>(m: &std::sync::Mutex<T>) -> std::sync::MutexGuard<'_, T> {
    m.lock().unwrap_or_else(|p| p.into_inner())
}
