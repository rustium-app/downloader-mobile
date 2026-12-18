//! Settings for starting a [`crate::CastServer`].

use std::net::{IpAddr, Ipv4Addr};
use std::path::PathBuf;

/// Settings for [`crate::CastServer::start`].
///
/// Build it with struct update syntax so new fields never break callers:
/// `CastConfig { server_name: "Rustium on PC".into(), ..Default::default() }`.
#[derive(Clone, Debug)]
pub struct CastConfig {
    /// Name shown on TVs and at the top of the browser page, for example "Rustium on LIVING-ROOM-PC".
    pub server_name: String,
    /// Preferred HTTP port (default 8200). If it is taken, the next few ports are tried, then any
    /// free port. 0 means any free port.
    pub port: u16,
    /// Address the HTTP server listens on. Default 0.0.0.0 (every interface, needed for TVs and
    /// phones). Use 127.0.0.1 for tests and previews: loopback never triggers a firewall prompt.
    pub bind_ip: IpAddr,
    /// Run SSDP (announce Rustium to TVs, answer their searches) and renderer discovery.
    /// Default true. Tests turn this off so nothing touches the real network. A server bound to
    /// loopback is never announced (TVs could not reach it) but can still discover renderers.
    pub network_discovery: bool,
    /// Where the stable UPnP device UUID is kept. None means `%APPDATA%\Rustium\cast-uuid.txt`.
    pub uuid_file: Option<PathBuf>,
}

impl Default for CastConfig {
    fn default() -> Self {
        let host = std::env::var("COMPUTERNAME")
            .or_else(|_| std::env::var("HOSTNAME"))
            .ok()
            .map(|h| h.trim().to_string())
            .filter(|h| !h.is_empty());
        let server_name = match host {
            Some(h) => format!("Rustium on {h}"),
            None => "Rustium".to_string(),
        };
        Self {
            server_name,
            port: 8200,
            bind_ip: IpAddr::V4(Ipv4Addr::UNSPECIFIED),
            network_discovery: true,
            uuid_file: None,
        }
    }
}

impl CastConfig {
    /// Loopback-only settings: binds 127.0.0.1 on any free port with no SSDP and no renderer
    /// discovery. Meant for tests and local previews.
    pub fn loopback() -> Self {
        Self {
            port: 0,
            bind_ip: IpAddr::V4(Ipv4Addr::LOCALHOST),
            network_discovery: false,
            ..Self::default()
        }
    }
}
