//! SSDP sockets: one per LAN interface on 0.0.0.0:1900 joined to 239.255.255.250 on that
//! interface. Announces the MediaServer, answers M-SEARCH and forwards renderer NOTIFYs.

use std::collections::HashMap;
use std::io;
use std::net::{Ipv4Addr, SocketAddr};
use std::sync::Arc;
use std::time::{Duration, SystemTime};

use socket2::{Domain, Protocol, Socket, Type};
use tokio::net::UdpSocket;
use tokio::sync::watch;
use tokio::task::JoinHandle;

use super::ssdp::{
    notify_alive, notify_byebye, parse, search_matches, search_response, targets, SsdpKind,
    SsdpMessage, MULTICAST_ADDR, SSDP_PORT,
};
use crate::net::LanIf;
use crate::state::State;

const NOTIFY_INTERVAL: Duration = Duration::from_secs(60);
const MULTICAST_TTL: u32 = 4;

fn listen_socket(iface: Ipv4Addr) -> io::Result<UdpSocket> {
    let s = Socket::new(Domain::IPV4, Type::DGRAM, Some(Protocol::UDP))?;
    s.set_reuse_address(true)?;
    s.bind(&SocketAddr::from((Ipv4Addr::UNSPECIFIED, SSDP_PORT)).into())?;
    s.join_multicast_v4(&MULTICAST_ADDR, &iface)?;
    s.set_multicast_if_v4(&iface)?;
    s.set_multicast_ttl_v4(MULTICAST_TTL)?;
    s.set_multicast_loop_v4(true)?;
    s.set_nonblocking(true)?;
    UdpSocket::from_std(s.into())
}

/// Ephemeral-port socket that sends multicast out of one interface.
pub(crate) fn send_socket(iface: Ipv4Addr) -> io::Result<std::net::UdpSocket> {
    let s = Socket::new(Domain::IPV4, Type::DGRAM, Some(Protocol::UDP))?;
    s.bind(&SocketAddr::from((iface, 0)).into())?;
    s.set_multicast_if_v4(&iface)?;
    s.set_multicast_ttl_v4(MULTICAST_TTL)?;
    Ok(s.into())
}

fn location(ip: Ipv4Addr, port: u16) -> String {
    format!("http://{ip}:{port}/dlna/device.xml")
}

async fn send_alive(sock: &UdpSocket, lan: &LanIf, state: &State) {
    let loc = location(lan.ip, state.port);
    for (nt, usn) in targets(&state.uuid) {
        let msg = notify_alive(&nt, &usn, &loc);
        if let Err(e) = sock.send_to(msg.as_bytes(), (MULTICAST_ADDR, SSDP_PORT)).await {
            log::debug!("SSDP alive on {} failed: {e}", lan.ip);
        }
    }
}

async fn send_byebye(sock: &UdpSocket, state: &State) {
    for (nt, usn) in targets(&state.uuid) {
        let _ = sock
            .send_to(notify_byebye(&nt, &usn).as_bytes(), (MULTICAST_ADDR, SSDP_PORT))
            .await;
    }
}

/// Announce on every LAN interface until shutdown; picks up interface changes each minute.
pub(crate) async fn run(state: Arc<State>, mut shutdown: watch::Receiver<bool>) {
    let mut active: HashMap<Ipv4Addr, (Arc<UdpSocket>, JoinHandle<()>)> = HashMap::new();
    let mut tick = tokio::time::interval(NOTIFY_INTERVAL);
    loop {
        tokio::select! {
            _ = tick.tick() => {}
            _ = shutdown.changed() => break,
        }
        let lans = state.lan.refresh();
        active.retain(|ip, (_, task)| {
            let keep = lans.iter().any(|l| l.ip == *ip);
            if !keep {
                task.abort();
            }
            keep
        });
        for lan in &lans {
            if let Some((sock, _)) = active.get(&lan.ip) {
                send_alive(sock, lan, &state).await;
                continue;
            }
            match listen_socket(lan.ip) {
                Ok(sock) => {
                    let sock = Arc::new(sock);
                    // Clear anything a previous run (maybe on another port) left in TV caches.
                    send_byebye(&sock, &state).await;
                    send_alive(&sock, lan, &state).await;
                    tokio::time::sleep(Duration::from_millis(200)).await;
                    send_alive(&sock, lan, &state).await;
                    let task = tokio::spawn(receive_loop(state.clone(), sock.clone(), lan.clone()));
                    active.insert(lan.ip, (sock, task));
                    log::info!("SSDP active on {} ({})", lan.ip, lan.name);
                }
                Err(e) => log::warn!("SSDP unavailable on {} ({}): {e}", lan.ip, lan.name),
            }
        }
    }
    for (_, (_, task)) in active {
        task.abort();
    }
}

async fn receive_loop(state: Arc<State>, sock: Arc<UdpSocket>, lan: LanIf) {
    let mut buf = vec![0u8; 8192];
    loop {
        let (n, from) = match sock.recv_from(&mut buf).await {
            Ok(v) => v,
            Err(e) => {
                // Windows reports ICMP "port unreachable" from earlier sends as ConnectionReset.
                if e.kind() != io::ErrorKind::ConnectionReset {
                    log::debug!("SSDP receive on {} failed: {e}", lan.ip);
                    tokio::time::sleep(Duration::from_millis(200)).await;
                }
                continue;
            }
        };
        let Ok(text) = std::str::from_utf8(&buf[..n]) else {
            continue;
        };
        let Some(msg) = parse(text) else {
            continue;
        };
        match msg.kind {
            SsdpKind::Search => handle_search(&state, &sock, &lan, &msg, from),
            SsdpKind::Notify => crate::renderers::discovery::on_notify(&state, &msg, from),
            SsdpKind::Response => {}
        }
    }
}

fn handle_search(
    state: &Arc<State>,
    sock: &Arc<UdpSocket>,
    lan: &LanIf,
    msg: &SsdpMessage,
    from: SocketAddr,
) {
    if !msg.header("man").is_some_and(|m| m.contains("ssdp:discover")) {
        return;
    }
    let Some(st) = msg.header("st") else {
        return;
    };
    let matches = search_matches(st, &state.uuid);
    if matches.is_empty() {
        return;
    }
    let SocketAddr::V4(from_v4) = from else {
        return;
    };
    // Answer with the address on the asker's subnet, so the TV can reach it.
    let ip = state
        .lan
        .get()
        .into_iter()
        .find(|l| l.contains(*from_v4.ip()))
        .map(|l| l.ip)
        .unwrap_or(lan.ip);
    let loc = location(ip, state.port);
    let mx: u64 = msg
        .header("mx")
        .and_then(|v| v.parse().ok())
        .unwrap_or(1)
        .clamp(1, 5);
    let window = (mx * 1000).min(1000) as u128;
    let delay = Duration::from_millis((uuid::Uuid::new_v4().as_u128() % window) as u64);
    let sock = sock.clone();
    tokio::spawn(async move {
        tokio::time::sleep(delay).await;
        let date = httpdate::fmt_http_date(SystemTime::now());
        for (st, usn) in matches {
            let reply = search_response(&st, &usn, &loc, &date);
            let _ = sock.send_to(reply.as_bytes(), from).await;
        }
    });
}

/// Send ssdp:byebye on every LAN interface. Sync so it works during shutdown.
pub(crate) fn send_byebye_blocking(state: &State) {
    for lan in state.lan.get() {
        let Ok(sock) = send_socket(lan.ip) else {
            continue;
        };
        for (nt, usn) in targets(&state.uuid) {
            let _ = sock.send_to(notify_byebye(&nt, &usn).as_bytes(), (MULTICAST_ADDR, SSDP_PORT));
        }
    }
}
