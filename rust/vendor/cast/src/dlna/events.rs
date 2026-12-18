//! Minimal GENA eventing: accept SUBSCRIBE and send the initial event, which some clients
//! (Windows Media Player, some TVs) wait for before browsing.

use std::net::SocketAddr;
use std::time::Duration;

use hyper::header::HeaderMap;
use hyper::{Response, StatusCode};

use super::content_directory::source_protocol_info;
use crate::http::{respond, text_response, CastBody};
use crate::state::State;
use crate::xml::escape;

const TIMEOUT: &str = "Second-1800";

fn header<'a>(headers: &'a HeaderMap, name: &str) -> Option<&'a str> {
    headers.get(name).and_then(|v| v.to_str().ok()).map(str::trim)
}

fn property_set(props: &[(&str, String)]) -> String {
    let mut out = String::from(
        "<?xml version=\"1.0\" encoding=\"utf-8\"?><e:propertyset xmlns:e=\"urn:schemas-upnp-org:event-1-0\">",
    );
    for (k, v) in props {
        out.push_str(&format!("<e:property><{k}>{}</{k}></e:property>", escape(v)));
    }
    out.push_str("</e:propertyset>");
    out
}

/// First `<http://...>` URL in a CALLBACK header.
fn first_callback(value: &str) -> Option<String> {
    let start = value.find('<')? + 1;
    let end = start + value[start..].find('>')?;
    let url = value[start..end].trim();
    url.starts_with("http://").then(|| url.to_string())
}

pub(crate) fn handle(
    state: &State,
    service: &str,
    method: &str,
    headers: &HeaderMap,
    peer: SocketAddr,
) -> Response<CastBody> {
    let props: Vec<(&str, String)> = match service {
        "ContentDirectory" => vec![
            ("SystemUpdateID", state.library.update_id().to_string()),
            ("ContainerUpdateIDs", String::new()),
        ],
        "ConnectionManager" => vec![
            ("SourceProtocolInfo", source_protocol_info()),
            ("SinkProtocolInfo", String::new()),
            ("CurrentConnectionIDs", "0".to_string()),
        ],
        _ => return text_response(StatusCode::NOT_FOUND, "Not found"),
    };
    let ok = |sid: String| {
        respond(
            StatusCode::OK,
            vec![
                ("sid", sid),
                ("timeout", TIMEOUT.to_string()),
                ("content-length", "0".to_string()),
            ],
            CastBody::Empty,
        )
    };
    match method {
        "UNSUBSCRIBE" => respond(StatusCode::OK, vec![("content-length", "0".into())], CastBody::Empty),
        "SUBSCRIBE" => {
            if let Some(sid) = header(headers, "sid") {
                return ok(sid.to_string());
            }
            let callback = header(headers, "callback").and_then(first_callback);
            let nt_ok = header(headers, "nt") == Some("upnp:event");
            let Some(callback) = callback.filter(|_| nt_ok) else {
                return text_response(StatusCode::PRECONDITION_FAILED, "Precondition failed");
            };
            // Only notify the device that subscribed, never a third party.
            let same_host = crate::httpc::parse_url(&callback)
                .map(|u| u.host.trim_matches(['[', ']']) == peer.ip().to_string())
                .unwrap_or(false);
            if !same_host {
                return text_response(StatusCode::PRECONDITION_FAILED, "Precondition failed");
            }
            let sid = format!("uuid:{}", uuid::Uuid::new_v4().hyphenated());
            let body = property_set(&props);
            let notify_sid = sid.clone();
            tokio::spawn(async move {
                tokio::time::sleep(Duration::from_millis(200)).await;
                let headers = [
                    ("Content-Type", "text/xml; charset=\"utf-8\"".to_string()),
                    ("NT", "upnp:event".to_string()),
                    ("NTS", "upnp:propchange".to_string()),
                    ("SID", notify_sid),
                    ("SEQ", "0".to_string()),
                ];
                let r = crate::httpc::request("NOTIFY", &callback, &headers, body, Duration::from_secs(3))
                    .await;
                if let Err(e) = r {
                    log::debug!("initial event to {callback} failed: {e}");
                }
            });
            ok(sid)
        }
        _ => text_response(StatusCode::METHOD_NOT_ALLOWED, "Method not allowed"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn callback_parsing() {
        assert_eq!(
            first_callback("<http://192.168.1.5:9000/evt><http://x/>").as_deref(),
            Some("http://192.168.1.5:9000/evt")
        );
        assert_eq!(first_callback("<ftp://x>"), None);
        assert_eq!(first_callback("nothing"), None);
    }
}
