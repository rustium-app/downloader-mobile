//! Small HTTP/1.1 client on hyper for device descriptions, SOAP control and GENA events.

use std::time::Duration;

use anyhow::{anyhow, bail, Context};
use bytes::Bytes;
use http_body_util::{BodyExt, Full, Limited};
use hyper::{Method, Request};
use hyper_util::rt::TokioIo;
use tokio::net::TcpStream;

const MAX_BODY: usize = 1024 * 1024;

#[derive(Debug, PartialEq, Eq)]
pub(crate) struct HttpUrl {
    /// Host as written, IPv6 kept in brackets.
    pub host: String,
    pub port: u16,
    /// Path and query, always starting with '/'.
    pub path: String,
}

pub(crate) fn parse_url(url: &str) -> Option<HttpUrl> {
    let rest = url
        .get(..7)
        .filter(|p| p.eq_ignore_ascii_case("http://"))
        .map(|_| &url[7..])?;
    let (authority, path) = match rest.find('/') {
        Some(i) => (&rest[..i], &rest[i..]),
        None => (rest, "/"),
    };
    let (host, port) = if authority.starts_with('[') {
        let end = authority.find(']')?;
        let host = &authority[..=end];
        let port = match authority[end + 1..].strip_prefix(':') {
            Some(p) => p.parse().ok()?,
            None => 80,
        };
        (host, port)
    } else {
        match authority.rsplit_once(':') {
            Some((h, p)) => (h, p.parse().ok()?),
            None => (authority, 80),
        }
    };
    if host.is_empty() {
        return None;
    }
    Some(HttpUrl {
        host: host.to_string(),
        port,
        path: path.to_string(),
    })
}

/// Resolve a possibly relative URL (as found in device descriptions) against a base URL.
pub(crate) fn resolve_url(base: &str, rel: &str) -> String {
    let rel = rel.trim();
    if rel.len() >= 7 && rel[..7].eq_ignore_ascii_case("http://") {
        return rel.to_string();
    }
    let Some(scheme_end) = base.find("://").map(|i| i + 3) else {
        return rel.to_string();
    };
    let after = &base[scheme_end..];
    let (origin, path) = match after.find('/') {
        Some(i) => (&base[..scheme_end + i], &after[i..]),
        None => (base, "/"),
    };
    if rel.starts_with('/') {
        format!("{origin}{rel}")
    } else {
        let dir = match path.rfind('/') {
            Some(i) => &path[..=i],
            None => "/",
        };
        format!("{origin}{dir}{rel}")
    }
}

/// Send one request and return (status, body text). The whole exchange is bounded by `timeout`.
pub(crate) async fn request(
    method: &str,
    url: &str,
    headers: &[(&str, String)],
    body: String,
    timeout: Duration,
) -> anyhow::Result<(u16, String)> {
    tokio::time::timeout(timeout, request_inner(method, url, headers, body))
        .await
        .map_err(|_| anyhow!("no answer from {url}"))?
}

async fn request_inner(
    method: &str,
    url: &str,
    headers: &[(&str, String)],
    body: String,
) -> anyhow::Result<(u16, String)> {
    let Some(u) = parse_url(url) else {
        bail!("unsupported URL {url}");
    };
    let connect_host = u.host.trim_matches(['[', ']']).to_string();
    let stream = TcpStream::connect((connect_host.as_str(), u.port))
        .await
        .with_context(|| format!("cannot connect to {}:{}", u.host, u.port))?;
    let _ = stream.set_nodelay(true);
    let (mut sender, conn) = hyper::client::conn::http1::Builder::new()
        .title_case_headers(true)
        .handshake::<_, Full<Bytes>>(TokioIo::new(stream))
        .await?;
    tokio::spawn(async move {
        let _ = conn.await;
    });
    let host_header = if u.port == 80 {
        u.host.clone()
    } else {
        format!("{}:{}", u.host, u.port)
    };
    let method = Method::from_bytes(method.as_bytes())?;
    let mut builder = Request::builder()
        .method(method)
        .uri(u.path.as_str())
        .header("Host", host_header)
        .header("User-Agent", crate::http::SERVER_STR)
        .header("Connection", "close");
    for (k, v) in headers {
        builder = builder.header(*k, v.as_str());
    }
    let req = builder.body(Full::new(Bytes::from(body)))?;
    let resp = sender.send_request(req).await?;
    let status = resp.status().as_u16();
    let bytes = Limited::new(resp.into_body(), MAX_BODY)
        .collect()
        .await
        .map_err(|e| anyhow!("reading response failed: {e}"))?
        .to_bytes();
    Ok((status, String::from_utf8_lossy(&bytes).into_owned()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn urls() {
        assert_eq!(
            parse_url("http://192.168.1.9:9197/dmr").unwrap(),
            HttpUrl { host: "192.168.1.9".into(), port: 9197, path: "/dmr".into() }
        );
        assert_eq!(parse_url("http://tv").unwrap().port, 80);
        assert_eq!(parse_url("http://[fe80::1]:80/x").unwrap().host, "[fe80::1]");
        assert!(parse_url("https://x/").is_none());
        let base = "http://192.168.1.9:9197/dmr/desc.xml";
        assert_eq!(resolve_url(base, "/upnp/control/AVTransport1"), "http://192.168.1.9:9197/upnp/control/AVTransport1");
        assert_eq!(resolve_url(base, "AVTransport/control"), "http://192.168.1.9:9197/dmr/AVTransport/control");
        assert_eq!(resolve_url("http://10.0.0.2:8080", "ctl"), "http://10.0.0.2:8080/ctl");
        assert_eq!(resolve_url(base, "http://10.0.0.3/x"), "http://10.0.0.3/x");
    }
}
