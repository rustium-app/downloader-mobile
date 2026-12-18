//! State shared by the HTTP server, SSDP tasks and renderer discovery.

use std::net::{IpAddr, SocketAddr};

use crate::items::Library;
use crate::net::LanCache;
use crate::renderers::RendererCache;

pub(crate) struct State {
    pub server_name: String,
    /// Port the HTTP server actually bound.
    pub port: u16,
    pub bind_ip: IpAddr,
    /// Device UUID without the `uuid:` prefix.
    pub uuid: String,
    pub library: Library,
    pub renderers: RendererCache,
    pub lan: LanCache,
}

impl State {
    /// `http://<ip>:<port>/` for each address a LAN device can use.
    pub fn home_urls(&self) -> Vec<String> {
        let port = self.port;
        if self.bind_ip.is_unspecified() {
            let urls: Vec<String> = self
                .lan
                .get()
                .iter()
                .map(|l| format!("http://{}:{port}/", l.ip))
                .collect();
            if urls.is_empty() {
                vec![format!("http://127.0.0.1:{port}/")]
            } else {
                urls
            }
        } else {
            vec![format!("http://{}/", SocketAddr::new(self.bind_ip, port))]
        }
    }

    /// First home URL without the trailing slash, for building item URLs.
    pub fn primary_base(&self) -> String {
        self.home_urls()
            .into_iter()
            .next()
            .map(|u| u.trim_end_matches('/').to_string())
            .unwrap_or_else(|| format!("http://127.0.0.1:{}", self.port))
    }

    /// Base URL for a connection, from the local address the client reached us on.
    pub fn base_for(local: SocketAddr) -> String {
        format!("http://{local}")
    }

    /// Base URL a device at `peer` can reach: the local address routed toward it.
    pub fn base_toward(&self, peer: IpAddr) -> String {
        if !self.bind_ip.is_unspecified() {
            return Self::base_for(SocketAddr::new(self.bind_ip, self.port));
        }
        match crate::net::local_ip_toward(peer) {
            Some(ip) if !ip.is_unspecified() => Self::base_for(SocketAddr::new(ip, self.port)),
            _ => self.primary_base(),
        }
    }
}
