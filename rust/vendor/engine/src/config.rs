//! Engine configuration.

use std::path::PathBuf;

/// Most connections one download may open across all networks.
pub(crate) const MAX_TOTAL_CONNECTIONS: usize = 16;

#[derive(Debug, Clone)]
pub struct EngineConfig {
    /// Where the engine keeps `downloads.json`.
    pub data_dir: PathBuf,
    /// Where finished files are saved.
    pub download_dir: PathBuf,
    /// Downloads that run at once; the rest wait as Queued.
    pub max_active: usize,
    /// Connections each enabled network opens per download (capped at 16 in total).
    pub connections_per_network: usize,
}

impl Default for EngineConfig {
    fn default() -> Self {
        let data_dir = dirs::config_dir()
            .or_else(|| std::env::var_os("APPDATA").map(PathBuf::from))
            .unwrap_or_else(|| PathBuf::from("."))
            .join("Rustium").join("Downloader");
        let download_dir = dirs::download_dir()
            .or_else(|| dirs::home_dir().map(|h| h.join("Downloads")))
            .unwrap_or_else(|| PathBuf::from("."));
        Self { data_dir, download_dir, max_active: 3, connections_per_network: 4 }
    }
}

impl EngineConfig {
    /// Clamps values that would make the engine misbehave.
    pub(crate) fn normalized(mut self) -> Self {
        self.max_active = self.max_active.max(1);
        self.connections_per_network =
            self.connections_per_network.clamp(1, MAX_TOTAL_CONNECTIONS);
        self
    }
}
