//! Finds out what a URL serves: size, range support, suggested name, version labels.

use super::http::{
    content_length, get, header, is_empty_file_range, parse_content_range, status_error, FetchError,
};
use super::naming;
use crate::net::connector::HttpClient;
use http::StatusCode;
use http_body_util::BodyExt;
use std::time::Duration;
use url::Url;

/// The last byte the probe asks for. Not 0: some hosts answer a range ending at byte 0 or 1
/// with the whole file while serving real chunks as asked (a lesson from Plexo).
const PROBE_END: u64 = 1023;

#[derive(Debug, Clone)]
pub(crate) struct Probe {
    pub final_url: Url,
    pub total: Option<u64>,
    /// The server answered a range request with exactly that range.
    pub ranges: bool,
    /// Name from Content-Disposition, unsanitized.
    pub name: Option<String>,
    pub etag: Option<String>,
    pub last_modified: Option<String>,
}

pub(crate) async fn probe(client: &HttpClient, url: &Url) -> Result<Probe, FetchError> {
    let mut fetched = get(client, url, Some((0, Some(PROBE_END)))).await?;
    let status = fetched.resp.status();
    let empty_416 = status == StatusCode::RANGE_NOT_SATISFIABLE
        && header(fetched.resp.headers(), "content-range").is_some_and(|v| is_empty_file_range(&v));
    // Some servers refuse any Range with 403/416 yet serve the URL whole: ask once without one.
    if status == StatusCode::FORBIDDEN || (status == StatusCode::RANGE_NOT_SATISFIABLE && !empty_416) {
        fetched = get(client, url, None).await?;
    }

    let status = fetched.resp.status();
    let headers = fetched.resp.headers().clone();
    let name = header(&headers, "content-disposition").and_then(|v| naming::from_disposition(&v));
    let etag = header(&headers, "etag");
    let last_modified = header(&headers, "last-modified");
    let mut out = Probe {
        final_url: fetched.url.clone(),
        total: None,
        ranges: false,
        name,
        etag,
        last_modified,
    };

    if empty_416 {
        out.total = Some(0);
        return Ok(out);
    }
    if status == StatusCode::PARTIAL_CONTENT {
        let served = header(&headers, "content-range").and_then(|v| parse_content_range(&v));
        let length = content_length(&headers);
        if let Some(cr) = served {
            out.total = cr.total;
            // A 206 is only a promise if it sends what was asked. Some hosts put the end of the
            // file in Content-Range while sending exactly the range; Content-Length tells.
            out.ranges = cr.start == 0
                && cr.total.is_some()
                && (cr.end <= PROBE_END || length == Some(PROBE_END + 1));
        }
        // Read the small body so the kept-alive connection can serve the first block.
        if length.is_some_and(|l| l <= 64 * 1024) {
            let body = fetched.resp.into_body();
            let _ = tokio::time::timeout(Duration::from_secs(5), body.collect()).await;
        }
        if out.total.is_none() {
            out.ranges = false;
        }
        return Ok(out);
    }
    if status == StatusCode::OK {
        out.total = content_length(&headers);
        return Ok(out);
    }
    Err(status_error(status, &headers))
}
