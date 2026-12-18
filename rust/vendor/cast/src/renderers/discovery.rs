//! Renderer discovery: periodic M-SEARCH for MediaRenderer:1, description fetch and parse.

use std::collections::HashSet;
use std::net::{IpAddr, SocketAddr};
use std::sync::Arc;
use std::time::{Duration, Instant};

use tokio::net::UdpSocket;
use tokio::sync::{mpsc, watch};
use tokio::task::JoinSet;

use super::{Renderer, RendererEntry, RendererId};
use crate::dlna::ssdp::{parse, search_request, SsdpKind, SsdpMessage, MULTICAST_ADDR, SSDP_PORT};
use crate::dlna::ssdp_net::send_socket;
use crate::httpc::{self, parse_url, resolve_url};
use crate::state::State;
use crate::xml;

pub(crate) const RENDERER_ST: &str = "urn:schemas-upnp-org:device:MediaRenderer:1";
const SEARCH_INTERVAL: Duration = Duration::from_secs(60);
const SEARCH_WINDOW: Duration = Duration::from_secs(3);

/// What we need from a renderer's device description.
#[derive(Debug, PartialEq, Eq)]
pub(crate) struct RendererInfo {
    pub udn: Option<String>,
    pub name: String,
    pub model: Option<String>,
    pub control_url: String,
    pub service_type: String,
}

/// Find the MediaRenderer device (root or embedded) and its AVTransport control URL.
pub(crate) fn parse_description(body: &str, location: &str) -> Option<RendererInfo> {
    let root = xml::parse(body).ok()?;
    let base = root.child_text("URLBase").unwrap_or(location).to_string();
    let mut devices = Vec::new();
    root.find_all("device", &mut devices);
    for dev in devices {
        if !dev.child_text("deviceType").unwrap_or("").contains(":MediaRenderer:") {
            continue;
        }
        let Some(list) = dev.child("serviceList") else {
            continue;
        };
        for svc in list.children.iter().filter(|c| c.name == "service") {
            let st = svc.child_text("serviceType").unwrap_or("");
            if !st.contains(":AVTransport:") {
                continue;
            }
            let Some(ctrl) = svc.child_text("controlURL") else {
                continue;
            };
            return Some(RendererInfo {
                udn: dev.child_text("UDN").map(str::to_string),
                name: dev.child_text("friendlyName").unwrap_or("TV").to_string(),
                model: dev.child_text("modelName").map(str::to_string),
                control_url: resolve_url(&base, ctrl),
                service_type: st.to_string(),
            });
        }
    }
    None
}

/// Fetch a description and add the renderer it describes.
pub(crate) async fn fetch_and_add(state: &State, location: &str, from: IpAddr) {
    if !state.renderers.begin_fetch(location) {
        return;
    }
    let r = httpc::request("GET", location, &[], String::new(), Duration::from_secs(3)).await;
    state.renderers.end_fetch(location);
    let body = match r {
        Ok((200, body)) => body,
        Ok((status, _)) => {
            log::debug!("renderer description {location} returned HTTP {status}");
            return;
        }
        Err(e) => {
            log::debug!("renderer description {location} failed: {e}");
            return;
        }
    };
    let Some(info) = parse_description(&body, location) else {
        return;
    };
    let ip = parse_url(location)
        .and_then(|u| u.host.trim_matches(['[', ']']).parse::<IpAddr>().ok())
        .unwrap_or(from);
    let id = RendererId(info.udn.unwrap_or_else(|| location.to_string()));
    state.renderers.upsert(RendererEntry {
        renderer: Renderer {
            id,
            name: info.name,
            model: info.model,
            ip,
        },
        location: location.to_string(),
        control_url: info.control_url,
        service_type: info.service_type,
        last_seen: Instant::now(),
    });
}

/// Handle a NOTIFY heard on the SSDP sockets: renderers announcing or leaving.
pub(crate) fn on_notify(state: &Arc<State>, msg: &SsdpMessage, from: SocketAddr) {
    if !msg.header("nt").unwrap_or("").contains(":MediaRenderer:") {
        return;
    }
    match msg.header("nts") {
        Some("ssdp:alive") => {
            let Some(loc) = msg.header("location") else {
                return;
            };
            if !state.renderers.touch_location(loc) {
                let state = state.clone();
                let loc = loc.to_string();
                tokio::spawn(async move { fetch_and_add(&state, &loc, from.ip()).await });
            }
        }
        Some("ssdp:byebye") => {
            if let Some(udn) = msg.header("usn").and_then(|u| u.split("::").next()) {
                state.renderers.remove(&RendererId(udn.to_string()));
            }
        }
        _ => {}
    }
}

/// One search round on every LAN interface. Returns how many renderer locations answered.
pub(crate) async fn search(state: &Arc<State>) -> usize {
    let (tx, mut rx) = mpsc::unbounded_channel::<(String, IpAddr)>();
    for lan in state.lan.get() {
        let sock = send_socket(lan.ip).and_then(|s| {
            s.set_nonblocking(true)?;
            UdpSocket::from_std(s)
        });
        let sock = match sock {
            Ok(s) => s,
            Err(e) => {
                log::debug!("renderer search on {} unavailable: {e}", lan.ip);
                continue;
            }
        };
        let tx = tx.clone();
        tokio::spawn(async move {
            let msg = search_request(RENDERER_ST, 2);
            for _ in 0..2 {
                let _ = sock.send_to(msg.as_bytes(), (MULTICAST_ADDR, SSDP_PORT)).await;
                tokio::time::sleep(Duration::from_millis(150)).await;
            }
            let deadline = tokio::time::Instant::now() + SEARCH_WINDOW;
            let mut buf = vec![0u8; 8192];
            while let Ok(r) = tokio::time::timeout_at(deadline, sock.recv_from(&mut buf)).await {
                let Ok((n, from)) = r else {
                    tokio::time::sleep(Duration::from_millis(20)).await;
                    continue;
                };
                let Some(msg) = std::str::from_utf8(&buf[..n]).ok().and_then(parse) else {
                    continue;
                };
                let is_renderer = msg.header("st").unwrap_or("").contains(":MediaRenderer:");
                if msg.kind == SsdpKind::Response && is_renderer {
                    if let Some(loc) = msg.header("location") {
                        let _ = tx.send((loc.to_string(), from.ip()));
                    }
                }
            }
        });
    }
    drop(tx);
    let mut seen = HashSet::new();
    let mut fetches = JoinSet::new();
    while let Some((loc, ip)) = rx.recv().await {
        if !seen.insert(loc.clone()) || state.renderers.touch_location(&loc) {
            continue;
        }
        let state = state.clone();
        fetches.spawn(async move { fetch_and_add(&state, &loc, ip).await });
    }
    while fetches.join_next().await.is_some() {}
    seen.len()
}

/// Search now, then every minute or when woken by `refresh_renderers`.
pub(crate) async fn run(state: Arc<State>, mut shutdown: watch::Receiver<bool>) {
    loop {
        let found = search(&state).await;
        log::debug!("renderer search: {found} answered, {} known", state.renderers.list().len());
        state.renderers.prune();
        tokio::select! {
            _ = tokio::time::sleep(SEARCH_INTERVAL) => {}
            _ = state.renderers.wake.notified() => {}
            _ = shutdown.changed() => break,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn embedded_renderer_description() {
        let xml = r#"<?xml version="1.0"?>
<root xmlns="urn:schemas-upnp-org:device-1-0"><specVersion><major>1</major><minor>0</minor></specVersion>
<device><deviceType>urn:schemas-upnp-org:device:Basic:1</deviceType><friendlyName>Box</friendlyName>
<deviceList><device><deviceType>urn:schemas-upnp-org:device:MediaRenderer:1</deviceType>
<friendlyName>[TV] Living Room</friendlyName><modelName>UE55AU7100</modelName><UDN>uuid:abc-123</UDN>
<serviceList><service><serviceType>urn:schemas-upnp-org:service:RenderingControl:1</serviceType><controlURL>/rc</controlURL></service>
<service><serviceType>urn:schemas-upnp-org:service:AVTransport:1</serviceType><controlURL>upnp/control/AVTransport1</controlURL></service>
</serviceList></device></deviceList></device></root>"#;
        let info = parse_description(xml, "http://192.168.1.20:9197/dmr/desc.xml").unwrap();
        assert_eq!(info.udn.as_deref(), Some("uuid:abc-123"));
        assert_eq!(info.name, "[TV] Living Room");
        assert_eq!(info.model.as_deref(), Some("UE55AU7100"));
        assert_eq!(info.control_url, "http://192.168.1.20:9197/dmr/upnp/control/AVTransport1");
        assert_eq!(info.service_type, "urn:schemas-upnp-org:service:AVTransport:1");
        let server_only = xml.replace("MediaRenderer", "MediaServer");
        assert!(parse_description(&server_only, "http://x/").is_none());
    }
}
