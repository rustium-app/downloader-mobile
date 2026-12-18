//! HTTP server: browser pages, media streaming and the UPnP endpoints.

mod body;
mod media;
mod range;

use std::convert::Infallible;
use std::net::SocketAddr;
use std::sync::Arc;
use std::time::Duration;

use http_body_util::{BodyExt, Limited};
use hyper::body::Incoming;
use hyper::header::{HeaderName, HeaderValue};
use hyper::server::conn::http1;
use hyper::service::service_fn;
use hyper::{Method, Request, Response, StatusCode};
use hyper_util::rt::{TokioIo, TokioTimer};
use tokio::net::TcpListener;
use tokio::sync::watch;

pub(crate) use body::CastBody;

use crate::state::State;
use crate::{dlna, html};

/// `Server` header for HTTP and SSDP.
pub(crate) const SERVER_STR: &str = concat!(
    "Windows/10.0 UPnP/1.0 DLNADOC/1.50 Rustium/",
    env!("CARGO_PKG_VERSION")
);

const CSP: &str = "default-src 'self'; img-src 'self' data:; media-src 'self'; \
                   style-src 'unsafe-inline'; script-src 'unsafe-inline'";

/// Accept connections until shutdown.
pub(crate) async fn serve(
    listener: TcpListener,
    state: Arc<State>,
    mut shutdown: watch::Receiver<bool>,
) {
    loop {
        let accepted = tokio::select! {
            r = listener.accept() => r,
            _ = shutdown.changed() => break,
        };
        let (stream, peer) = match accepted {
            Ok(v) => v,
            Err(e) => {
                log::debug!("accept failed: {e}");
                tokio::time::sleep(Duration::from_millis(50)).await;
                continue;
            }
        };
        let Ok(local) = stream.local_addr() else {
            continue;
        };
        let _ = stream.set_nodelay(true);
        let state = state.clone();
        tokio::spawn(async move {
            let svc = service_fn(move |req| {
                let state = state.clone();
                async move { Ok::<_, Infallible>(route(state, local, peer, req).await) }
            });
            let conn = http1::Builder::new()
                .timer(TokioTimer::new())
                .keep_alive(true)
                .title_case_headers(true)
                .serve_connection(TokioIo::new(stream), svc);
            if let Err(e) = conn.await {
                // Players drop connections all the time while seeking; not an error for us.
                log::debug!("connection from {peer} ended: {e}");
            }
        });
    }
}

/// Build a response. Header names must be lowercase static strings.
pub(crate) fn respond(
    status: StatusCode,
    headers: Vec<(&'static str, String)>,
    body: CastBody,
) -> Response<CastBody> {
    let mut resp = Response::new(body);
    *resp.status_mut() = status;
    let h = resp.headers_mut();
    h.insert(hyper::header::SERVER, HeaderValue::from_static(SERVER_STR));
    for (k, v) in headers {
        if let Ok(v) = HeaderValue::from_str(&v) {
            h.append(HeaderName::from_static(k), v);
        }
    }
    resp
}

pub(crate) fn text_response(status: StatusCode, text: &str) -> Response<CastBody> {
    respond(
        status,
        vec![("content-type", "text/plain; charset=utf-8".into())],
        CastBody::text(text),
    )
}

fn html_response(status: StatusCode, page: String, head: bool) -> Response<CastBody> {
    let len = page.len();
    let body = if head { CastBody::Empty } else { CastBody::text(page) };
    respond(
        status,
        vec![
            ("content-type", "text/html; charset=utf-8".into()),
            ("cache-control", "no-store".into()),
            ("content-security-policy", CSP.into()),
            ("x-content-type-options", "nosniff".into()),
            ("content-length", len.to_string()),
        ],
        body,
    )
}

pub(crate) fn xml_response(status: StatusCode, xml: String, head: bool) -> Response<CastBody> {
    let len = xml.len();
    let body = if head { CastBody::Empty } else { CastBody::text(xml) };
    respond(
        status,
        vec![
            ("content-type", "text/xml; charset=\"utf-8\"".into()),
            ("ext", String::new()),
            ("content-length", len.to_string()),
        ],
        body,
    )
}

/// Absolute base URL as the client sees us (Host header), else the local socket address.
fn client_base(req: &Request<Incoming>, local: SocketAddr) -> String {
    let host = req
        .headers()
        .get(hyper::header::HOST)
        .and_then(|v| v.to_str().ok())
        .filter(|h| {
            !h.is_empty()
                && h.len() < 256
                && h.bytes()
                    .all(|c| c.is_ascii_alphanumeric() || b".:-[]".contains(&c))
        });
    match host {
        Some(h) => format!("http://{h}"),
        None => State::base_for(local),
    }
}

async fn route(
    state: Arc<State>,
    local: SocketAddr,
    peer: SocketAddr,
    req: Request<Incoming>,
) -> Response<CastBody> {
    let method = req.method().clone();
    let path = req.uri().path().to_string();
    let query = req.uri().query().map(str::to_string);
    let segs: Vec<&str> = path.split('/').skip(1).collect();
    let head = method == Method::HEAD;
    let get = method == Method::GET || head;

    match segs.as_slice() {
        [""] if get => html_response(StatusCode::OK, html::home_page(&state), head),
        ["play", id] if get => match state.library.get(id) {
            Some(entry) => {
                let base = client_base(&req, local);
                html_response(StatusCode::OK, html::player_page(&state, &entry, &base), head)
            }
            None => html_response(StatusCode::NOT_FOUND, html::gone_page(&state), head),
        },
        ["media", id, ..] if get => {
            media::serve(&state, id, head, req.headers(), query.as_deref()).await
        }
        ["dlna", "device.xml"] if get => {
            let xml = dlna::device::description(&state, &State::base_for(local));
            xml_response(StatusCode::OK, xml, head)
        }
        ["dlna", "ContentDirectory.xml"] if get => {
            xml_response(StatusCode::OK, dlna::scpd::CONTENT_DIRECTORY.to_string(), head)
        }
        ["dlna", "ConnectionManager.xml"] if get => {
            xml_response(StatusCode::OK, dlna::scpd::CONNECTION_MANAGER.to_string(), head)
        }
        ["dlna", "control", service] if method == Method::POST => {
            let service = service.to_string();
            control(&state, local, &service, req).await
        }
        ["dlna", "event", service] => {
            dlna::events::handle(&state, service, method.as_str(), req.headers(), peer)
        }
        _ if !get && method != Method::POST => {
            text_response(StatusCode::METHOD_NOT_ALLOWED, "Method not allowed")
        }
        _ => text_response(StatusCode::NOT_FOUND, "Not found"),
    }
}

async fn control(
    state: &State,
    local: SocketAddr,
    service: &str,
    req: Request<Incoming>,
) -> Response<CastBody> {
    let body = match Limited::new(req.into_body(), 256 * 1024).collect().await {
        Ok(c) => c.to_bytes(),
        Err(_) => return text_response(StatusCode::BAD_REQUEST, "Bad request"),
    };
    let text = String::from_utf8_lossy(&body);
    let base = State::base_for(local);
    match dlna::content_directory::control(state, &base, service, &text) {
        Some(Ok(xml)) => xml_response(StatusCode::OK, xml, false),
        Some(Err(fault)) => xml_response(StatusCode::INTERNAL_SERVER_ERROR, fault, false),
        None => text_response(StatusCode::NOT_FOUND, "Not found"),
    }
}
