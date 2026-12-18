//! HTTP clients whose every TCP connection leaves through one chosen adapter.
//!
//! Binding the source address alone is not enough on Windows: the route lookup can still pick
//! the adapter with the best metric, so traffic for "the phone" goes out over Wi-Fi. Like Plexo's
//! deviceBinding.ts, each socket also gets IP_UNICAST_IF / IPV6_UNICAST_IF (the adapter's
//! interface index; network byte order for IPv4) before it binds and connects, which makes
//! Windows send it out that adapter whatever the routing table prefers. Like Plexo's routes.ts,
//! DNS is resolved here and the addresses are raced (RFC 8305), over IPv4 and, where the adapter
//! has it, IPv6. reqwest has no hook for that socket option on Windows, so connections are made
//! here and handed to hyper, with rustls on top.

use bytes::Bytes;
use http::Uri;
use http_body_util::Empty;
use hyper_rustls::{HttpsConnector, HttpsConnectorBuilder};
use hyper_util::client::legacy::Client;
use hyper_util::rt::{TokioExecutor, TokioIo, TokioTimer};
use std::future::Future;
use std::io;
use std::net::{IpAddr, Ipv4Addr, SocketAddr};
use std::pin::Pin;
use std::sync::{Arc, OnceLock};
use std::task::{Context, Poll};
use std::time::Duration;
use tokio::net::{TcpSocket, TcpStream};

pub(crate) type HttpClient = Client<HttpsConnector<PinnedConnector>, Empty<Bytes>>;

const CONNECT_TIMEOUT: Duration = Duration::from_secs(15);
/// Addresses tried per connection before giving up.
const MAX_ADDRESSES: usize = 4;
/// RFC 8305 (Happy Eyeballs): each next address starts this long after the one before; the
/// first to connect wins. An address that never answers then costs 250 ms, not a timeout.
const ATTEMPT_DELAY: Duration = Duration::from_millis(250);

/// Where a connection must come from.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) struct Binding {
    /// IPv4 source address.
    pub local: Ipv4Addr,
    /// Interface index for IP[V6]_UNICAST_IF; 0 binds the IPv4 source address only.
    pub if_index: u32,
    /// The adapter has a global IPv6 address and an IPv6 gateway. IPv6 connections are pinned
    /// by interface index alone, so Windows picks the source among that adapter's addresses
    /// (temporary privacy addresses rotate; binding one would go stale).
    pub v6: bool,
    /// Android: the `Network.getNetworkHandle()` of the network every socket is bound to with
    /// `android_setsocknetwork`, and whose DNS resolves the host. 0: not used (mobile copy).
    pub net_handle: u64,
}

impl Binding {
    fn can_reach(&self, addr: &SocketAddr) -> bool {
        addr.is_ipv4()
            || addr.ip().is_loopback()
            || (self.v6 && (self.if_index != 0 || self.net_handle != 0))
    }
}

/// Destination order per RFC 8305: the resolver's first family, then alternating families.
fn interleave(addrs: Vec<SocketAddr>) -> Vec<SocketAddr> {
    let first_v6 = addrs.first().is_some_and(SocketAddr::is_ipv6);
    let (mut a, mut b): (Vec<_>, Vec<_>) = addrs.into_iter().partition(|x| x.is_ipv6() == first_v6);
    a.reverse();
    b.reverse();
    let mut out = Vec::new();
    while let Some(x) = a.pop() {
        out.push(x);
        if let Some(y) = b.pop() {
            out.push(y);
        }
    }
    out.extend(b.into_iter().rev());
    out
}

/// A hyper connector that opens TCP connections pinned to one adapter, or unpinned when
/// `bind` is None (the system default route).
#[derive(Debug, Clone)]
pub(crate) struct PinnedConnector {
    bind: Option<Binding>,
}

impl tower_service::Service<Uri> for PinnedConnector {
    type Response = TokioIo<TcpStream>;
    type Error = io::Error;
    type Future = Pin<Box<dyn Future<Output = io::Result<Self::Response>> + Send>>;

    fn poll_ready(&mut self, _: &mut Context<'_>) -> Poll<io::Result<()>> {
        Poll::Ready(Ok(()))
    }

    fn call(&mut self, uri: Uri) -> Self::Future {
        let bind = self.bind;
        Box::pin(async move { connect(uri, bind).await.map(TokioIo::new) })
    }
}

async fn connect(uri: Uri, bind: Option<Binding>) -> io::Result<TcpStream> {
    let host = uri
        .host()
        .ok_or_else(|| io::Error::new(io::ErrorKind::InvalidInput, "URL has no host"))?
        .trim_start_matches('[')
        .trim_end_matches(']')
        .to_string();
    let https = uri.scheme_str() == Some("https");
    let port = uri.port_u16().unwrap_or(if https { 443 } else { 80 });

    let resolved = tokio::time::timeout(CONNECT_TIMEOUT, resolve(&host, port, bind))
        .await
        .map_err(|_| io::Error::new(io::ErrorKind::TimedOut, "DNS lookup timed out"))??;
    let addrs: Vec<SocketAddr> =
        resolved.into_iter().filter(|a| bind.is_none_or(|b| b.can_reach(a))).collect();
    let addrs: Vec<SocketAddr> = interleave(addrs).into_iter().take(MAX_ADDRESSES).collect();
    if addrs.is_empty() {
        return Err(io::Error::new(
            io::ErrorKind::AddrNotAvailable,
            format!("{host} has no address this network can reach"),
        ));
    }
    race(addrs, bind).await
}

/// Resolves `host`. On Android a bound network asks its own DNS servers, so a CDN hands out
/// addresses that suit that network (mobile data and Wi-Fi often get different ones).
async fn resolve(host: &str, port: u16, bind: Option<Binding>) -> io::Result<Vec<SocketAddr>> {
    #[cfg(target_os = "android")]
    if let Some(handle) = bind.map(|b| b.net_handle).filter(|h| *h != 0) {
        let host = host.to_string();
        return tokio::task::spawn_blocking(move || android::resolve(handle, &host, port))
            .await
            .map_err(io::Error::other)?;
    }
    let _ = bind;
    Ok(tokio::net::lookup_host((host, port)).await?.collect())
}

/// Connects to the first of `addrs` that answers, starting one every ATTEMPT_DELAY.
async fn race(addrs: Vec<SocketAddr>, bind: Option<Binding>) -> io::Result<TcpStream> {
    let mut attempts = tokio::task::JoinSet::new();
    for (i, addr) in addrs.into_iter().enumerate() {
        attempts.spawn(async move {
            tokio::time::sleep(ATTEMPT_DELAY * i as u32).await;
            connect_one(addr, bind).await
        });
    }
    let deadline = tokio::time::sleep(CONNECT_TIMEOUT);
    tokio::pin!(deadline);
    let mut last = None;
    loop {
        tokio::select! {
            _ = &mut deadline => {
                return Err(last.unwrap_or_else(|| io::Error::new(io::ErrorKind::TimedOut, "connect timed out")));
            }
            next = attempts.join_next() => match next {
                // Dropping the set aborts the attempts still running.
                Some(Ok(Ok(stream))) => return Ok(stream),
                Some(Ok(Err(e))) => last = Some(e),
                Some(Err(e)) => last = Some(io::Error::other(e)),
                None => return Err(last.unwrap_or_else(|| io::Error::other("connect failed"))),
            }
        }
    }
}

async fn connect_one(addr: SocketAddr, bind: Option<Binding>) -> io::Result<TcpStream> {
    let socket = if addr.is_ipv4() { TcpSocket::new_v4()? } else { TcpSocket::new_v6()? };
    #[cfg(target_os = "android")]
    if let Some(b) = bind.filter(|b| b.net_handle != 0) {
        android::bind_socket(&socket, b.net_handle)?;
    }
    if let Some(b) = bind.filter(|b| b.net_handle == 0) {
        // A loopback destination is reached directly (as Plexo does); a loopback source (test
        // networks) is still bound so the server can tell the "networks" apart.
        let dest_loopback = addr.ip().is_loopback();
        if b.if_index != 0 && !dest_loopback {
            pin_interface(&socket, b.if_index, addr.is_ipv6())?;
        }
        if addr.is_ipv4() && (!dest_loopback || b.local.is_loopback()) {
            socket.bind(SocketAddr::new(IpAddr::V4(b.local), 0))?;
        }
    }
    let started = std::time::Instant::now();
    let stream = socket.connect(addr).await;
    crate::debug!(
        "connect {addr} (if {}): {} in {} ms",
        bind.map(|b| b.if_index).unwrap_or(0),
        match &stream {
            Ok(s) => format!("ok from {:?}", s.local_addr().ok()),
            Err(e) => format!("error {e}"),
        },
        started.elapsed().as_millis()
    );
    let stream = stream?;
    stream.set_nodelay(true)?;
    Ok(stream)
}

/// Forces the socket out of adapter `if_index` (IP_UNICAST_IF / IPV6_UNICAST_IF).
#[cfg(windows)]
fn pin_interface(socket: &TcpSocket, if_index: u32, v6: bool) -> io::Result<()> {
    use std::os::windows::io::AsRawSocket;
    use windows_sys::Win32::Networking::WinSock::{
        setsockopt, WSAGetLastError, IPPROTO_IP, IPPROTO_IPV6, IPV6_UNICAST_IF, IP_UNICAST_IF,
        SOCKET_ERROR,
    };
    // IPv4 takes the index in network byte order, IPv6 in host order.
    let (level, option, value) = if v6 {
        (IPPROTO_IPV6, IPV6_UNICAST_IF, if_index)
    } else {
        (IPPROTO_IP, IP_UNICAST_IF, if_index.to_be())
    };
    // SAFETY: valid socket handle owned by `socket`; option value is a 4-byte integer.
    let rc = unsafe {
        setsockopt(
            socket.as_raw_socket() as usize,
            level,
            option,
            &value as *const u32 as *const u8,
            size_of::<u32>() as i32,
        )
    };
    if rc == SOCKET_ERROR {
        // SAFETY: plain FFI call with no arguments.
        return Err(io::Error::from_raw_os_error(unsafe { WSAGetLastError() }));
    }
    Ok(())
}

#[cfg(not(windows))]
fn pin_interface(_socket: &TcpSocket, _if_index: u32, _v6: bool) -> io::Result<()> {
    Ok(())
}

/// Android: sockets and DNS on one chosen network (Wi-Fi, mobile data, Ethernet), so a download
/// can use several at once. Both calls exist from Android 6 (API 23).
#[cfg(target_os = "android")]
mod android {
    use std::ffi::{CStr, CString};
    use std::io;
    use std::net::{Ipv4Addr, Ipv6Addr, SocketAddr, SocketAddrV4, SocketAddrV6};
    use std::os::fd::AsRawFd;
    use std::os::raw::{c_char, c_int};
    use tokio::net::TcpSocket;

    #[link(name = "android")]
    extern "C" {
        fn android_setsocknetwork(network: u64, fd: c_int) -> c_int;
        fn android_getaddrinfofornetwork(
            network: u64,
            node: *const c_char,
            service: *const c_char,
            hints: *const libc::addrinfo,
            res: *mut *mut libc::addrinfo,
        ) -> c_int;
    }

    pub(super) fn bind_socket(socket: &TcpSocket, handle: u64) -> io::Result<()> {
        // SAFETY: the fd is open and owned by `socket` for the duration of the call.
        let rc = unsafe { android_setsocknetwork(handle, socket.as_raw_fd()) };
        if rc != 0 {
            return Err(io::Error::last_os_error());
        }
        Ok(())
    }

    pub(super) fn resolve(handle: u64, host: &str, port: u16) -> io::Result<Vec<SocketAddr>> {
        let node = CString::new(host).map_err(|_| io::Error::from(io::ErrorKind::InvalidInput))?;
        // SAFETY: a zeroed addrinfo is a valid "no hints" value; only the fields set are read.
        let mut hints: libc::addrinfo = unsafe { std::mem::zeroed() };
        hints.ai_family = libc::AF_UNSPEC;
        hints.ai_socktype = libc::SOCK_STREAM;
        let mut res: *mut libc::addrinfo = std::ptr::null_mut();
        // SAFETY: valid NUL-terminated host, hints and out pointer.
        let rc = unsafe {
            android_getaddrinfofornetwork(handle, node.as_ptr(), std::ptr::null(), &hints, &mut res)
        };
        if rc != 0 {
            // SAFETY: gai_strerror returns a static string for any code.
            let why = unsafe { CStr::from_ptr(libc::gai_strerror(rc)) }.to_string_lossy().into_owned();
            return Err(io::Error::new(io::ErrorKind::NotFound, format!("{host}: {why}")));
        }
        let mut out = Vec::new();
        let mut cur = res;
        while !cur.is_null() {
            // SAFETY: getaddrinfo built this list; every node lives until freeaddrinfo.
            let ai = unsafe { &*cur };
            if !ai.ai_addr.is_null() {
                match ai.ai_family {
                    libc::AF_INET => {
                        // SAFETY: family says the address is a sockaddr_in.
                        let sin = unsafe { &*(ai.ai_addr as *const libc::sockaddr_in) };
                        let ip = Ipv4Addr::from(u32::from_be(sin.sin_addr.s_addr));
                        out.push(SocketAddr::V4(SocketAddrV4::new(ip, port)));
                    }
                    libc::AF_INET6 => {
                        // SAFETY: family says the address is a sockaddr_in6.
                        let sin6 = unsafe { &*(ai.ai_addr as *const libc::sockaddr_in6) };
                        let ip = Ipv6Addr::from(sin6.sin6_addr.s6_addr);
                        out.push(SocketAddr::V6(SocketAddrV6::new(ip, port, 0, sin6.sin6_scope_id)));
                    }
                    _ => {}
                }
            }
            cur = ai.ai_next;
        }
        // SAFETY: `res` came from getaddrinfo and is freed once.
        unsafe { libc::freeaddrinfo(res) };
        out.dedup();
        Ok(out)
    }
}

fn tls_config() -> rustls::ClientConfig {
    static CONFIG: OnceLock<rustls::ClientConfig> = OnceLock::new();
    CONFIG
        .get_or_init(|| {
            let roots = rustls::RootCertStore { roots: webpki_roots::TLS_SERVER_ROOTS.to_vec() };
            // ring builds with plain MSVC (aws-lc-rs needs extra build tools); rustls 0.23.48
            // deprecates it only for lacking post-quantum key exchange.
            #[allow(deprecated)]
            let provider = Arc::new(rustls::crypto::ring::default_provider());
            rustls::ClientConfig::builder_with_provider(provider)
                .with_safe_default_protocol_versions()
                .expect("the ring provider supports the default TLS versions")
                .with_root_certificates(roots)
                .with_no_client_auth()
        })
        .clone()
}

/// An HTTP/1.1 client (one TCP connection per request stream, never multiplexed) for one network.
pub(crate) fn build_client(bind: Option<Binding>) -> HttpClient {
    let https = HttpsConnectorBuilder::new()
        .with_tls_config(tls_config())
        .https_or_http()
        .enable_http1()
        .wrap_connector(PinnedConnector { bind });
    Client::builder(TokioExecutor::new())
        .pool_timer(TokioTimer::new())
        .pool_idle_timeout(Duration::from_secs(30))
        .pool_max_idle_per_host(32)
        .build(https)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn families_alternate_from_the_first() {
        let v6a: SocketAddr = "[2001:db8::1]:443".parse().unwrap();
        let v6b: SocketAddr = "[2001:db8::2]:443".parse().unwrap();
        let v4a: SocketAddr = "192.0.2.1:443".parse().unwrap();
        let v4b: SocketAddr = "192.0.2.2:443".parse().unwrap();
        assert_eq!(interleave(vec![v6a, v6b, v4a, v4b]), vec![v6a, v4a, v6b, v4b]);
        assert_eq!(interleave(vec![v4a, v6a, v6b]), vec![v4a, v6a, v6b]);
        assert_eq!(interleave(vec![v4a, v4b]), vec![v4a, v4b]);
    }
}
