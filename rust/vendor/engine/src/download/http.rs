//! HTTP requests over one network's client: redirects, timeouts, error classes, headers.

use crate::net::connector::HttpClient;
use bytes::Bytes;
use http::header::{ACCEPT, ACCEPT_ENCODING, LOCATION, RANGE, USER_AGENT};
use http::{HeaderMap, Request, Response, StatusCode, Uri};
use http_body_util::Empty;
use hyper::body::Incoming;
use std::time::Duration;
use url::Url;

const AGENT: &str = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) RustiumDownloader/0.1";
/// How long a request may take to get its response headers, connecting included.
const HEADER_TIMEOUT: Duration = Duration::from_secs(30);
const MAX_REDIRECTS: usize = 10;

/// Why a request did not produce usable bytes.
#[derive(Debug, Clone, PartialEq, Eq)]
pub(crate) enum FetchError {
    /// Worth retrying: network trouble, timeouts, 5xx.
    Transient(String),
    /// The server is limiting us (429, 503): fewer connections, and wait as long as it asks.
    Busy(String, Option<Duration>),
    /// Retrying will not help: 404, 403, a server that ignores ranges mid-file.
    Fatal(String),
}

impl FetchError {
    pub(crate) fn message(&self) -> &str {
        match self {
            FetchError::Transient(m) | FetchError::Busy(m, _) | FetchError::Fatal(m) => m,
        }
    }

    pub(crate) fn is_fatal(&self) -> bool {
        matches!(self, FetchError::Fatal(_))
    }
}

/// A response and the URL that finally served it.
pub(crate) struct Fetched {
    pub url: Url,
    pub resp: Response<Incoming>,
}

/// Formats an error with its whole source chain ("client error (Connect): connect timed out").
pub(crate) fn error_chain(e: &(dyn std::error::Error + 'static)) -> String {
    let mut msg = e.to_string();
    let mut cur = e.source();
    while let Some(s) = cur {
        let part = s.to_string();
        if !msg.contains(&part) {
            msg.push_str(": ");
            msg.push_str(&part);
        }
        cur = s.source();
    }
    msg
}

/// A readable message for a failed request ("Cannot connect to the server: connect timed out").
fn client_error(e: &hyper_util::client::legacy::Error) -> String {
    use std::error::Error;
    let detail = e.source().map(error_chain);
    match (e.is_connect(), detail) {
        (true, Some(d)) => format!("Cannot connect to the server: {d}"),
        (true, None) => "Cannot connect to the server".into(),
        (false, Some(d)) => format!("Connection failed: {d}"),
        (false, None) => error_chain(e),
    }
}

/// Longest Retry-After honoured.
const MAX_RETRY_AFTER: Duration = Duration::from_secs(120);

pub(crate) fn status_error(status: StatusCode, headers: &HeaderMap) -> FetchError {
    let msg = format!(
        "Server answered HTTP {} {}",
        status.as_u16(),
        status.canonical_reason().unwrap_or("")
    )
    .trim_end()
    .to_string();
    match status.as_u16() {
        429 | 503 => {
            let after = header(headers, "retry-after")
                .and_then(|v| v.trim().parse::<u64>().ok())
                .map(|s| Duration::from_secs(s).min(MAX_RETRY_AFTER));
            FetchError::Busy(msg, after)
        }
        408 | 425 => FetchError::Transient(msg),
        _ if status.is_server_error() => FetchError::Transient(msg),
        _ => FetchError::Fatal(msg),
    }
}

/// GET `url`, following redirects, optionally with `Range: bytes=start-[end]` (end inclusive).
pub(crate) async fn get(
    client: &HttpClient,
    url: &Url,
    range: Option<(u64, Option<u64>)>,
) -> Result<Fetched, FetchError> {
    let mut current = url.clone();
    for _ in 0..=MAX_REDIRECTS {
        let uri: Uri = current
            .as_str()
            .parse()
            .map_err(|e| FetchError::Fatal(format!("Invalid URL: {e}")))?;
        let mut builder = Request::get(uri)
            .header(USER_AGENT, AGENT)
            .header(ACCEPT, "*/*")
            .header(ACCEPT_ENCODING, "identity");
        if let Some((start, end)) = range {
            let value = match end {
                Some(end) => format!("bytes={start}-{end}"),
                None => format!("bytes={start}-"),
            };
            builder = builder.header(RANGE, value);
        }
        let req = builder
            .body(Empty::<Bytes>::new())
            .map_err(|e| FetchError::Fatal(format!("Invalid request: {e}")))?;
        let resp = tokio::time::timeout(HEADER_TIMEOUT, client.request(req))
            .await
            .map_err(|_| FetchError::Transient("No response from server".into()))?
            .map_err(|e| FetchError::Transient(client_error(&e)))?;

        if resp.status().is_redirection() {
            if let Some(next) = header(resp.headers(), LOCATION.as_str()).and_then(|l| current.join(&l).ok())
            {
                if !matches!(next.scheme(), "http" | "https") {
                    return Err(FetchError::Fatal(format!("Redirected to unsupported URL {next}")));
                }
                current = next;
                continue;
            }
        }
        return Ok(Fetched { url: current, resp });
    }
    Err(FetchError::Fatal("Too many redirects".into()))
}

/// A header as text. Bytes that are not visible ASCII are read as UTF-8, else Latin-1, since
/// servers put raw non-ASCII file names in Content-Disposition.
pub(crate) fn header(headers: &HeaderMap, name: &str) -> Option<String> {
    let raw = headers.get(name)?.as_bytes();
    Some(match std::str::from_utf8(raw) {
        Ok(s) => s.to_string(),
        Err(_) => raw.iter().map(|&b| b as char).collect(),
    })
}

pub(crate) fn content_length(headers: &HeaderMap) -> Option<u64> {
    header(headers, "content-length")?.trim().parse().ok()
}

/// `Content-Range: bytes <start>-<end>/<total|*>`.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) struct ContentRange {
    pub start: u64,
    pub end: u64,
    pub total: Option<u64>,
}

pub(crate) fn parse_content_range(value: &str) -> Option<ContentRange> {
    let rest = value.trim().strip_prefix("bytes")?.trim_start();
    let (span, total) = rest.split_once('/')?;
    let (start, end) = span.trim().split_once('-')?;
    let start: u64 = start.trim().parse().ok()?;
    let end: u64 = end.trim().parse().ok()?;
    if end < start {
        return None;
    }
    let total = match total.trim() {
        "*" => None,
        t => Some(t.parse().ok()?),
    };
    Some(ContentRange { start, end, total })
}

/// `Content-Range: bytes */0`: what a server answers a range request for an empty file.
pub(crate) fn is_empty_file_range(value: &str) -> bool {
    value.split_whitespace().collect::<String>().eq_ignore_ascii_case("bytes*/0")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn content_range() {
        assert_eq!(
            parse_content_range("bytes 0-1023/20971520"),
            Some(ContentRange { start: 0, end: 1023, total: Some(20_971_520) })
        );
        assert_eq!(
            parse_content_range("bytes 5-9/*"),
            Some(ContentRange { start: 5, end: 9, total: None })
        );
        assert_eq!(parse_content_range("bytes */100"), None);
        assert_eq!(parse_content_range("bytes 9-5/100"), None);
        assert!(is_empty_file_range("bytes */0"));
        assert!(!is_empty_file_range("bytes */10"));
    }

    #[test]
    fn statuses() {
        let none = HeaderMap::new();
        let mut after = HeaderMap::new();
        after.insert("retry-after", "7".parse().unwrap());
        assert!(matches!(status_error(StatusCode::SERVICE_UNAVAILABLE, &none), FetchError::Busy(_, None)));
        assert_eq!(
            status_error(StatusCode::TOO_MANY_REQUESTS, &after),
            FetchError::Busy("Server answered HTTP 429 Too Many Requests".into(), Some(Duration::from_secs(7)))
        );
        assert!(!status_error(StatusCode::BAD_GATEWAY, &none).is_fatal());
        assert!(status_error(StatusCode::NOT_FOUND, &none).is_fatal());
        assert_eq!(status_error(StatusCode::NOT_FOUND, &none).message(), "Server answered HTTP 404 Not Found");
    }
}
