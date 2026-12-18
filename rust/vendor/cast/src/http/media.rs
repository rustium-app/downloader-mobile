//! `/media/<id>/<name>`: stream a shared file with Range, HEAD and DLNA headers.

use std::io::SeekFrom;

use hyper::header::{HeaderMap, RANGE};
use hyper::{Response, StatusCode};
use tokio::io::AsyncSeekExt;

use super::body::CastBody;
use super::range::{parse_range, RangeSpec};
use super::{respond, text_response};
use crate::items::{encode_segment, Entry};
use crate::mime::{content_features, transfer_mode};
use crate::state::State;

fn header<'a>(headers: &'a HeaderMap, name: &str) -> Option<&'a str> {
    headers.get(name).and_then(|v| v.to_str().ok())
}

fn wants_download(query: Option<&str>) -> bool {
    query
        .map(|q| q.split('&').any(|kv| kv == "download=1" || kv == "download"))
        .unwrap_or(false)
}

/// `attachment; filename="ascii"; filename*=UTF-8''encoded`
fn content_disposition(entry: &Entry) -> String {
    let ascii: String = entry
        .file_name
        .chars()
        .map(|c| if c.is_ascii_graphic() && c != '"' && c != '\\' || c == ' ' { c } else { '_' })
        .collect();
    format!(
        "attachment; filename=\"{ascii}\"; filename*=UTF-8''{}",
        encode_segment(&entry.file_name)
    )
}

pub(crate) async fn serve(
    state: &State,
    id: &str,
    head: bool,
    headers: &HeaderMap,
    query: Option<&str>,
) -> Response<CastBody> {
    let Some(entry) = state.library.get(id) else {
        return text_response(StatusCode::NOT_FOUND, "Not found");
    };
    let mut file = match tokio::fs::File::open(&entry.path).await {
        Ok(f) => f,
        Err(e) => {
            log::debug!("shared file {} cannot be opened: {e}", entry.path.display());
            return text_response(StatusCode::NOT_FOUND, "This file is no longer available");
        }
    };
    let size = match file.metadata().await {
        Ok(m) => m.len(),
        Err(_) => return text_response(StatusCode::INTERNAL_SERVER_ERROR, "Cannot read file"),
    };

    let mode = match header(headers, "transfermode.dlna.org") {
        Some(m @ ("Streaming" | "Interactive" | "Background")) => m.to_string(),
        _ => transfer_mode(&entry.mime).to_string(),
    };
    let mut h: Vec<(&'static str, String)> = vec![
        ("content-type", entry.mime.clone()),
        ("accept-ranges", "bytes".into()),
        ("transfermode.dlna.org", mode),
        ("contentfeatures.dlna.org", content_features(&entry.mime)),
        ("cache-control", "no-cache".into()),
    ];
    if wants_download(query) {
        h.push(("content-disposition", content_disposition(&entry)));
    }

    match parse_range(header(headers, RANGE.as_str()), size) {
        RangeSpec::Unsatisfiable => {
            h.push(("content-range", format!("bytes */{size}")));
            h.push(("content-length", "0".into()));
            respond(StatusCode::RANGE_NOT_SATISFIABLE, h, CastBody::Empty)
        }
        RangeSpec::Full => {
            h.push(("content-length", size.to_string()));
            let body = if head {
                CastBody::Empty
            } else {
                CastBody::file(file, size)
            };
            respond(StatusCode::OK, h, body)
        }
        RangeSpec::Partial { start, end } => {
            let len = end - start + 1;
            h.push(("content-range", format!("bytes {start}-{end}/{size}")));
            h.push(("content-length", len.to_string()));
            if head {
                return respond(StatusCode::PARTIAL_CONTENT, h, CastBody::Empty);
            }
            if let Err(e) = file.seek(SeekFrom::Start(start)).await {
                log::debug!("seek failed: {e}");
                return text_response(StatusCode::INTERNAL_SERVER_ERROR, "Cannot read file");
            }
            respond(StatusCode::PARTIAL_CONTENT, h, CastBody::file(file, len))
        }
    }
}
