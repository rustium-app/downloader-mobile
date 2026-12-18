//! SSDP message formatting and parsing (no sockets here, so it is easy to test).

use std::net::Ipv4Addr;

use super::{CONNECTION_MANAGER, CONTENT_DIRECTORY, MEDIA_SERVER};
use crate::http::SERVER_STR;

pub(crate) const MULTICAST_ADDR: Ipv4Addr = Ipv4Addr::new(239, 255, 255, 250);
pub(crate) const SSDP_PORT: u16 = 1900;
pub(crate) const MAX_AGE: u32 = 1800;

/// (NT or ST, USN) pairs this server announces and answers for.
pub(crate) fn targets(uuid: &str) -> Vec<(String, String)> {
    let udn = format!("uuid:{uuid}");
    vec![
        ("upnp:rootdevice".to_string(), format!("{udn}::upnp:rootdevice")),
        (udn.clone(), udn.clone()),
        (MEDIA_SERVER.to_string(), format!("{udn}::{MEDIA_SERVER}")),
        (CONTENT_DIRECTORY.to_string(), format!("{udn}::{CONTENT_DIRECTORY}")),
        (CONNECTION_MANAGER.to_string(), format!("{udn}::{CONNECTION_MANAGER}")),
    ]
}

/// Which (ST, USN) responses an M-SEARCH with this ST should get. Empty means stay silent.
pub(crate) fn search_matches(st: &str, uuid: &str) -> Vec<(String, String)> {
    let st = st.trim();
    let all = targets(uuid);
    if st == "ssdp:all" {
        return all;
    }
    all.into_iter()
        .filter(|(nt, _)| nt.eq_ignore_ascii_case(st))
        .collect()
}

pub(crate) fn notify_alive(nt: &str, usn: &str, location: &str) -> String {
    format!(
        "NOTIFY * HTTP/1.1\r\nHOST: {MULTICAST_ADDR}:{SSDP_PORT}\r\nCACHE-CONTROL: max-age={MAX_AGE}\r\n\
LOCATION: {location}\r\nNT: {nt}\r\nNTS: ssdp:alive\r\nSERVER: {SERVER_STR}\r\nUSN: {usn}\r\n\r\n"
    )
}

pub(crate) fn notify_byebye(nt: &str, usn: &str) -> String {
    format!(
        "NOTIFY * HTTP/1.1\r\nHOST: {MULTICAST_ADDR}:{SSDP_PORT}\r\nNT: {nt}\r\nNTS: ssdp:byebye\r\nUSN: {usn}\r\n\r\n"
    )
}

/// Unicast answer to an M-SEARCH. `date` is an RFC 1123 date.
pub(crate) fn search_response(st: &str, usn: &str, location: &str, date: &str) -> String {
    format!(
        "HTTP/1.1 200 OK\r\nCACHE-CONTROL: max-age={MAX_AGE}\r\nDATE: {date}\r\nEXT:\r\n\
LOCATION: {location}\r\nSERVER: {SERVER_STR}\r\nST: {st}\r\nUSN: {usn}\r\nContent-Length: 0\r\n\r\n"
    )
}

pub(crate) fn search_request(st: &str, mx: u8) -> String {
    format!(
        "M-SEARCH * HTTP/1.1\r\nHOST: {MULTICAST_ADDR}:{SSDP_PORT}\r\nMAN: \"ssdp:discover\"\r\n\
MX: {mx}\r\nST: {st}\r\nUSER-AGENT: {SERVER_STR}\r\n\r\n"
    )
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum SsdpKind {
    Search,
    Notify,
    Response,
}

#[derive(Debug)]
pub(crate) struct SsdpMessage {
    pub kind: SsdpKind,
    /// Header names lowercased, values trimmed.
    headers: Vec<(String, String)>,
}

impl SsdpMessage {
    pub fn header(&self, name: &str) -> Option<&str> {
        self.headers
            .iter()
            .find(|(k, _)| k == name)
            .map(|(_, v)| v.as_str())
    }
}

pub(crate) fn parse(text: &str) -> Option<SsdpMessage> {
    let mut lines = text.lines();
    let first = lines.next()?.trim();
    let kind = if first.starts_with("M-SEARCH ") {
        SsdpKind::Search
    } else if first.starts_with("NOTIFY ") {
        SsdpKind::Notify
    } else if first.starts_with("HTTP/1.") && first.contains(" 200") {
        SsdpKind::Response
    } else {
        return None;
    };
    let mut headers = Vec::new();
    for line in lines {
        if line.trim().is_empty() {
            break;
        }
        if let Some((k, v)) = line.split_once(':') {
            headers.push((k.trim().to_ascii_lowercase(), v.trim().to_string()));
        }
    }
    Some(SsdpMessage { kind, headers })
}

#[cfg(test)]
mod tests {
    use super::*;

    const UUID: &str = "4d696e69-444c-164e-9d41-b827eb0f3a1c";

    #[test]
    fn search_response_format() {
        let loc = "http://192.168.1.57:8200/dlna/device.xml";
        let usn = format!("uuid:{UUID}::{MEDIA_SERVER}");
        let date = "Wed, 09 Dec 2026 10:00:00 GMT";
        let r = search_response(MEDIA_SERVER, &usn, loc, date);
        assert!(r.starts_with("HTTP/1.1 200 OK\r\n"));
        assert!(r.ends_with("\r\n\r\n"));
        assert!(r.contains("\r\nCACHE-CONTROL: max-age=1800\r\n"));
        assert!(r.contains("\r\nDATE: Wed, 09 Dec 2026 10:00:00 GMT\r\n"));
        assert!(r.contains("\r\nEXT:\r\n"));
        assert!(r.contains(&format!("\r\nLOCATION: {loc}\r\n")));
        assert!(r.contains(&format!("\r\nST: {MEDIA_SERVER}\r\n")));
        assert!(r.contains(&format!("\r\nUSN: {usn}\r\n")));
        assert!(r.contains("\r\nSERVER: Windows/10.0 UPnP/1.0 DLNADOC/1.50 Rustium/"));
        // Every header line is "NAME: value" and there is no body.
        let head = r.trim_end_matches("\r\n\r\n");
        for line in head.lines().skip(1) {
            assert!(line.contains(':'), "bad header line {line:?}");
        }
        let parsed = parse(&r).unwrap();
        assert_eq!(parsed.kind, SsdpKind::Response);
        assert_eq!(parsed.header("location"), Some(loc));
    }

    #[test]
    fn search_targets() {
        assert_eq!(search_matches("ssdp:all", UUID).len(), 5);
        let root = search_matches("upnp:rootdevice", UUID);
        assert_eq!(root, vec![("upnp:rootdevice".to_string(), format!("uuid:{UUID}::upnp:rootdevice"))]);
        assert_eq!(search_matches(MEDIA_SERVER, UUID).len(), 1);
        assert_eq!(search_matches(CONTENT_DIRECTORY, UUID).len(), 1);
        assert_eq!(search_matches(&format!("uuid:{UUID}"), UUID).len(), 1);
        assert!(search_matches("urn:schemas-upnp-org:device:MediaRenderer:1", UUID).is_empty());
    }

    #[test]
    fn parse_msearch_and_notify() {
        let m = parse("M-SEARCH * HTTP/1.1\r\nHOST: 239.255.255.250:1900\r\nMAN: \"ssdp:discover\"\r\nMX: 2\r\nST: ssdp:all\r\n\r\n").unwrap();
        assert_eq!(m.kind, SsdpKind::Search);
        assert_eq!(m.header("st"), Some("ssdp:all"));
        assert_eq!(m.header("man"), Some("\"ssdp:discover\""));
        let n = notify_alive("upnp:rootdevice", "uuid:x::upnp:rootdevice", "http://h/d.xml");
        let p = parse(&n).unwrap();
        assert_eq!(p.kind, SsdpKind::Notify);
        assert_eq!(p.header("nts"), Some("ssdp:alive"));
        assert!(parse(&notify_byebye("a", "b")).is_some());
        assert!(parse("GET / HTTP/1.1\r\n\r\n").is_none());
        let s = search_request("urn:schemas-upnp-org:device:MediaRenderer:1", 2);
        assert!(s.contains("MAN: \"ssdp:discover\"\r\nMX: 2\r\n"));
    }
}
