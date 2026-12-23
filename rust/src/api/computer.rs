//! The computer link: send a link from the phone to Rustium Downloader on a computer on the
//! same Wi-Fi, and watch that computer's downloads.
//!
//! Protocol (version 1, plain HTTP on the home network, JSON bodies):
//! - Pairing: the computer shows a QR code holding
//!   `rustium://pair?v=1&host=192.168.1.24:8201&key=<secret>&name=<computer name>`. `v` is the
//!   link's version (missing: 1). A higher one needs a newer phone app (v=2 will be encrypted).
//! - Every request carries the header `X-Rustium-Key: <secret>`; a wrong key gets 401.
//! - `GET  /remote/v1/status` returns
//!   `{"name": str, "down": int, "up": int, "items": [{"id": int, "name": str, "state": str,
//!   "total": int|null, "done": int, "speed": int, "eta": int|null}]}` (bytes, bytes/s, seconds;
//!   `state` as in [`crate::api::engine::Item::state`]).
//! - `POST /remote/v1/add` with `{"url": str}` returns `{"id": int}`.
//! - `POST /remote/v1/pause` and `/remote/v1/resume` with `{"id": int}` return `{}`.

use serde::Deserialize;
use std::io::{Read, Write};
use std::net::{TcpStream, ToSocketAddrs};
use std::time::Duration;

const TIMEOUT: Duration = Duration::from_secs(5);
/// Most bytes a reply may have (a long download list is still far below this).
const MAX_REPLY: usize = 4 * 1024 * 1024;

/// A paired computer.
#[derive(Debug, Clone)]
pub struct Computer {
    /// host:port on the home network.
    pub host: String,
    pub key: String,
    pub name: String,
}

#[derive(Debug, Clone)]
pub struct RemoteItem {
    pub id: i64,
    pub name: String,
    pub state: String,
    pub total: Option<i64>,
    pub done: i64,
    pub speed: i64,
    pub eta: Option<i64>,
}

#[derive(Debug, Clone)]
pub struct RemoteStatus {
    pub name: String,
    pub down: i64,
    pub up: i64,
    pub items: Vec<RemoteItem>,
}

#[derive(Deserialize)]
struct StatusWire {
    #[serde(default)]
    name: String,
    #[serde(default)]
    down: i64,
    #[serde(default)]
    up: i64,
    #[serde(default)]
    items: Vec<ItemWire>,
}

#[derive(Deserialize)]
struct ItemWire {
    id: i64,
    #[serde(default)]
    name: String,
    #[serde(default)]
    state: String,
    total: Option<i64>,
    #[serde(default)]
    done: i64,
    #[serde(default)]
    speed: i64,
    eta: Option<i64>,
}

#[derive(Deserialize)]
struct AddWire {
    id: i64,
}

/// Who this phone is, sent with every request so the computer can list paired phones by name
/// (with Remove). Set once at start: the maker and model, and a random id made once per install.
static PHONE: std::sync::Mutex<(String, String)> = std::sync::Mutex::new((String::new(), String::new()));

#[flutter_rust_bridge::frb(sync)]
pub fn computer_set_phone(name: String, id: String) {
    let clean = |s: &str, max: usize| s.chars().filter(|c| c.is_ascii_graphic() || *c == ' ').take(max).collect::<String>();
    let id = clean(&id, 64).chars().filter(|c| c.is_ascii_alphanumeric() || *c == '-').collect::<String>();
    if let Ok(mut p) = PHONE.lock() {
        *p = (clean(name.trim(), 60), id);
    }
}

fn phone_headers() -> String {
    let (name, id) = PHONE.lock().map(|p| p.clone()).unwrap_or_default();
    let mut out = String::new();
    if !name.is_empty() {
        out.push_str(&format!("X-Rustium-Phone: {name}\r\n"));
    }
    if id.len() >= 16 {
        out.push_str(&format!("X-Rustium-Phone-Id: {id}\r\n"));
    }
    out
}

/// Reads a pairing link from the computer's QR code.
pub fn computer_from_link(link: String) -> anyhow::Result<Computer> {
    let link = link.trim();
    let query = link
        .strip_prefix("rustium://pair?")
        .ok_or_else(|| anyhow::anyhow!("This is not a Rustium pairing code"))?;
    let (mut host, mut key, mut name, mut version) = (None, None, None, None);
    for pair in query.split('&') {
        let (k, v) = pair.split_once('=').unwrap_or((pair, ""));
        let v = unescape(v);
        match k {
            "host" => host = Some(v),
            "key" => key = Some(v),
            "name" => name = Some(v),
            "v" => version = Some(v),
            _ => {}
        }
    }
    // A newer link than this app speaks: ask for an update instead of trying plain HTTP.
    if version.map_or(1, |v| v.trim().parse::<u32>().unwrap_or(u32::MAX)) > 1 {
        anyhow::bail!("Update Rustium Downloader on this phone to pair with this computer");
    }
    let host = host.filter(|h| valid_host(h)).ok_or_else(|| anyhow::anyhow!("The code has no computer address"))?;
    let key = key.filter(|k| !k.is_empty() && k.len() <= 128).ok_or_else(|| anyhow::anyhow!("The code has no key"))?;
    Ok(Computer { host, key, name: name.filter(|n| !n.is_empty()).unwrap_or_else(|| "Computer".into()) })
}

pub fn computer_status(computer: Computer) -> anyhow::Result<RemoteStatus> {
    let body = request(&computer, "GET", "/remote/v1/status", None)?;
    let wire: StatusWire = serde_json::from_slice(&body)?;
    Ok(RemoteStatus {
        name: if wire.name.is_empty() { computer.name } else { wire.name },
        down: wire.down,
        up: wire.up,
        items: wire
            .items
            .into_iter()
            .map(|i| RemoteItem { id: i.id, name: i.name, state: i.state, total: i.total, done: i.done, speed: i.speed, eta: i.eta })
            .collect(),
    })
}

/// Sends a link to the computer, which starts downloading it. Returns its id there.
pub fn computer_send(computer: Computer, url: String) -> anyhow::Result<i64> {
    let payload = serde_json::json!({ "url": url.trim() }).to_string();
    let body = request(&computer, "POST", "/remote/v1/add", Some(payload))?;
    Ok(serde_json::from_slice::<AddWire>(&body)?.id)
}

pub fn computer_pause(computer: Computer, id: i64) -> anyhow::Result<()> {
    request(&computer, "POST", "/remote/v1/pause", Some(serde_json::json!({ "id": id }).to_string()))?;
    Ok(())
}

pub fn computer_resume(computer: Computer, id: i64) -> anyhow::Result<()> {
    request(&computer, "POST", "/remote/v1/resume", Some(serde_json::json!({ "id": id }).to_string()))?;
    Ok(())
}

/// Only host:port made of address characters, so a scanned code cannot smuggle a request line.
fn valid_host(h: &str) -> bool {
    !h.is_empty()
        && h.len() < 128
        && h.bytes().all(|c| c.is_ascii_alphanumeric() || b".:-[]".contains(&c))
}

fn unescape(v: &str) -> String {
    let bytes = v.as_bytes();
    let mut out = Vec::with_capacity(bytes.len());
    let mut i = 0;
    while i < bytes.len() {
        match bytes[i] {
            b'%' if i + 2 < bytes.len() => {
                let hex = std::str::from_utf8(&bytes[i + 1..i + 3]).ok().and_then(|h| u8::from_str_radix(h, 16).ok());
                match hex {
                    Some(b) => {
                        out.push(b);
                        i += 3;
                    }
                    None => {
                        out.push(b'%');
                        i += 1;
                    }
                }
            }
            b'+' => {
                out.push(b' ');
                i += 1;
            }
            b => {
                out.push(b);
                i += 1;
            }
        }
    }
    String::from_utf8_lossy(&out).into_owned()
}

fn request(computer: &Computer, method: &str, path: &str, body: Option<String>) -> anyhow::Result<Vec<u8>> {
    if !valid_host(&computer.host) || computer.key.contains(['\r', '\n']) {
        anyhow::bail!("The computer's address is not valid");
    }
    let addr = computer
        .host
        .to_socket_addrs()?
        .next()
        .ok_or_else(|| anyhow::anyhow!("Cannot find {}", computer.host))?;
    let mut stream = TcpStream::connect_timeout(&addr, TIMEOUT)
        .map_err(|_| anyhow::anyhow!("The computer did not answer. Is it on the same Wi-Fi with Rustium Downloader open?"))?;
    stream.set_read_timeout(Some(TIMEOUT))?;
    stream.set_write_timeout(Some(TIMEOUT))?;
    let body = body.unwrap_or_default();
    let head = format!(
        "{method} {path} HTTP/1.1\r\nHost: {host}\r\nX-Rustium-Key: {key}\r\n{phone}User-Agent: RustiumDownloader-Phone/0.1\r\nAccept: application/json\r\nContent-Type: application/json\r\nContent-Length: {len}\r\nConnection: close\r\n\r\n",
        host = computer.host,
        key = computer.key,
        phone = phone_headers(),
        len = body.len()
    );
    stream.write_all(head.as_bytes())?;
    stream.write_all(body.as_bytes())?;
    let mut reply = Vec::new();
    stream.take(MAX_REPLY as u64).read_to_end(&mut reply)?;
    parse_reply(&reply)
}

fn parse_reply(reply: &[u8]) -> anyhow::Result<Vec<u8>> {
    let split = reply
        .windows(4)
        .position(|w| w == b"\r\n\r\n")
        .ok_or_else(|| anyhow::anyhow!("The computer sent a broken reply"))?;
    let head = String::from_utf8_lossy(&reply[..split]).to_string();
    let body = &reply[split + 4..];
    let status: u16 = head
        .split_whitespace()
        .nth(1)
        .and_then(|s| s.parse().ok())
        .ok_or_else(|| anyhow::anyhow!("The computer sent a broken reply"))?;
    match status {
        200..=299 => {}
        400 => {
            // The computer explains a bad link in plain words: show those.
            let said = serde_json::from_slice::<serde_json::Value>(body)
                .ok()
                .and_then(|v| v.get("error").and_then(|e| e.as_str()).map(|e| e.chars().take(200).collect::<String>()))
                .filter(|e| !e.trim().is_empty());
            anyhow::bail!("{}", said.unwrap_or_else(|| "The computer could not use that link".into()))
        }
        401 | 403 => anyhow::bail!("The computer no longer knows this phone. Pair again."),
        404 => anyhow::bail!("Update Rustium Downloader on the computer to use this"),
        s => anyhow::bail!("The computer said {s}"),
    }
    let chunked = head
        .lines()
        .any(|l| l.to_ascii_lowercase().starts_with("transfer-encoding:") && l.to_ascii_lowercase().contains("chunked"));
    if !chunked {
        return Ok(body.to_vec());
    }
    let mut out = Vec::new();
    let mut rest = body;
    loop {
        let line_end = rest.windows(2).position(|w| w == b"\r\n").ok_or_else(|| anyhow::anyhow!("Broken reply"))?;
        let size_text = String::from_utf8_lossy(&rest[..line_end]);
        let size = usize::from_str_radix(size_text.split(';').next().unwrap_or("").trim(), 16)?;
        rest = &rest[line_end + 2..];
        if size == 0 || rest.len() < size {
            break;
        }
        out.extend_from_slice(&rest[..size]);
        rest = rest.get(size + 2..).unwrap_or(&[]);
    }
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_a_pairing_link() {
        let c = computer_from_link("rustium://pair?host=192.168.1.24:8201&key=abc123&name=Living%20room%20PC".into()).unwrap();
        assert_eq!(c.host, "192.168.1.24:8201");
        assert_eq!(c.key, "abc123");
        assert_eq!(c.name, "Living room PC");
        assert!(computer_from_link("https://example.com".into()).is_err());
        assert!(computer_from_link("rustium://pair?host=a b&key=k".into()).is_err());
    }

    #[test]
    fn newer_links_ask_for_an_update() {
        let one = computer_from_link("rustium://pair?v=1&host=192.168.1.24:8201&key=k&name=PC".into()).unwrap();
        assert_eq!(one.host, "192.168.1.24:8201");
        let two = computer_from_link("rustium://pair?v=2&host=192.168.1.24:8201&key=k".into()).unwrap_err();
        assert_eq!(two.to_string(), "Update Rustium Downloader on this phone to pair with this computer");
        assert!(computer_from_link("rustium://pair?v=x&host=192.168.1.24:8201&key=k".into()).is_err());
    }

    #[test]
    fn parses_plain_and_chunked_replies() {
        let plain = b"HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\n{}";
        assert_eq!(parse_reply(plain).unwrap(), b"{}");
        let chunked = b"HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n2\r\n{\"\r\n3\r\nid\"\r\n0\r\n\r\n";
        assert_eq!(parse_reply(chunked).unwrap(), b"{\"id\"");
        assert!(parse_reply(b"HTTP/1.1 401 Unauthorized\r\n\r\n").is_err());
        let bad = parse_reply(b"HTTP/1.1 400 Bad Request\r\n\r\n{\"error\": \"That is not a web or magnet link\"}").unwrap_err();
        assert_eq!(bad.to_string(), "That is not a web or magnet link");
    }
}
