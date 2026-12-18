//! A local HTTP file server for the integration tests: Range support, a no-Range endpoint,
//! per-connection rate limits (optionally slower for one client IP), and counters.

#![allow(dead_code)]

pub mod seeder;

use axum::body::Body;
use axum::extract::{ConnectInfo, Path, Query, State};
use axum::http::{header, HeaderMap, StatusCode};
use axum::response::Response;
use axum::routing::get;
use axum::Router;
use bytes::Bytes;
use sha2::{Digest, Sha256};
use std::collections::HashMap;
use std::convert::Infallible;
use std::net::{IpAddr, SocketAddr};
use std::path::PathBuf;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Arc, Mutex};
use std::time::{Duration, Instant};
use rustium_engine::{DownloadId, DownloadSnapshot, DownloadState, Engine, EngineConfig, NetworkId, NetworkInfo, NetworkKind};

pub const MB: usize = 1 << 20;
const CHUNK: usize = 64 * 1024;

#[derive(Default)]
pub struct Stats {
    pub refused: AtomicU64,
    pub served: AtomicU64,
    pub requests: AtomicU64,
    pub current: AtomicU64,
    pub max_concurrent: AtomicU64,
    pub by_ip: Mutex<HashMap<IpAddr, u64>>,
}

impl Stats {
    pub fn served(&self) -> u64 {
        self.served.load(Ordering::SeqCst)
    }
    pub fn max_concurrent(&self) -> u64 {
        self.max_concurrent.load(Ordering::SeqCst)
    }
    pub fn ips(&self) -> HashMap<IpAddr, u64> {
        self.by_ip.lock().unwrap().clone()
    }
}

/// Server behaviour the tests can change while it runs.
#[derive(Default)]
pub struct Knobs {
    /// Bytes per second per connection; 0 = unlimited.
    pub rate: AtomicU64,
    /// A slower rate for connections from one client IP.
    pub slow_ip: Mutex<Option<(IpAddr, u64)>>,
    /// Answer range requests with 429 while this many are already streaming; 0 = no limit.
    pub max_streams: AtomicU64,
}

#[derive(Clone)]
struct App {
    data: Arc<Vec<u8>>,
    stats: Arc<Stats>,
    knobs: Arc<Knobs>,
}

pub struct Server {
    pub addr: SocketAddr,
    pub data: Arc<Vec<u8>>,
    pub stats: Arc<Stats>,
    pub knobs: Arc<Knobs>,
}

impl Server {
    pub fn url(&self, path: &str) -> String {
        format!("http://{}{}", self.addr, path)
    }
    pub fn sha(&self) -> String {
        sha256(&self.data)
    }
    pub fn set_rate(&self, bytes_per_sec: u64) {
        self.knobs.rate.store(bytes_per_sec, Ordering::SeqCst);
    }
}

pub fn sha256(data: &[u8]) -> String {
    let mut h = Sha256::new();
    h.update(data);
    h.finalize().iter().map(|b| format!("{b:02x}")).collect()
}

pub fn sha256_file(path: &std::path::Path) -> String {
    sha256(&std::fs::read(path).expect("read downloaded file"))
}

/// Deterministic pseudo-random bytes (xorshift64*).
pub fn test_data(len: usize) -> Vec<u8> {
    seeded_data(len, 0)
}

/// Like `test_data`, different content for each `seed`.
pub fn seeded_data(len: usize, seed: u64) -> Vec<u8> {
    let mut x: u64 = 0x9E37_79B9_7F4A_7C15 ^ seed.wrapping_mul(0xA24B_AED4_963E_E407);
    let mut out = Vec::with_capacity(len + 8);
    while out.len() < len {
        x ^= x >> 12;
        x ^= x << 25;
        x ^= x >> 27;
        out.extend_from_slice(&x.wrapping_mul(0x2545_F491_4F6C_DD1D).to_le_bytes());
    }
    out.truncate(len);
    out
}

struct Busy(Arc<Stats>);

impl Busy {
    fn new(stats: &Arc<Stats>) -> Self {
        let now = stats.current.fetch_add(1, Ordering::SeqCst) + 1;
        stats.max_concurrent.fetch_max(now, Ordering::SeqCst);
        stats.requests.fetch_add(1, Ordering::SeqCst);
        Busy(stats.clone())
    }
}

impl Drop for Busy {
    fn drop(&mut self) {
        self.0.current.fetch_sub(1, Ordering::SeqCst);
    }
}

fn rate_for(app: &App, ip: IpAddr) -> u64 {
    match *app.knobs.slow_ip.lock().unwrap() {
        Some((slow, rate)) if slow == ip => rate,
        _ => app.knobs.rate.load(Ordering::SeqCst),
    }
}

struct Feed {
    app: App,
    ip: IpAddr,
    pos: usize,
    end: usize,
    sent: u64,
    began: Instant,
    _busy: Busy,
}

/// Streams `data[start..end]`, paced by the (live) rate limit.
fn body(app: App, ip: IpAddr, start: usize, end: usize) -> Body {
    let busy = Busy::new(&app.stats);
    let feed = Feed { app, ip, pos: start, end, sent: 0, began: Instant::now(), _busy: busy };
    let stream = futures_util::stream::unfold(feed, |mut f| async move {
        if f.pos >= f.end {
            return None;
        }
        let rate = rate_for(&f.app, f.ip);
        if rate > 0 {
            let due = Duration::from_secs_f64(f.sent as f64 / rate as f64);
            let elapsed = f.began.elapsed();
            if due > elapsed + Duration::from_millis(15) {
                tokio::time::sleep(due - elapsed).await;
            }
        } else {
            // Unlimited from now on: restart the pacing clock.
            f.began = Instant::now();
            f.sent = 0;
        }
        let n = CHUNK.min(f.end - f.pos);
        let chunk = Bytes::copy_from_slice(&f.app.data[f.pos..f.pos + n]);
        f.pos += n;
        f.sent += n as u64;
        f.app.stats.served.fetch_add(n as u64, Ordering::SeqCst);
        *f.app.stats.by_ip.lock().unwrap().entry(f.ip).or_default() += n as u64;
        Some((Ok::<_, Infallible>(chunk), f))
    });
    Body::from_stream(stream)
}

fn parse_range(value: &str, total: usize) -> Option<(usize, usize)> {
    let spec = value.trim().strip_prefix("bytes=")?;
    let (a, b) = spec.split_once('-')?;
    let start: usize = a.trim().parse().ok()?;
    let end: usize = if b.trim().is_empty() { total - 1 } else { b.trim().parse::<usize>().ok()?.min(total - 1) };
    (start <= end && start < total).then_some((start, end))
}

async fn ranged(
    State(app): State<App>,
    ConnectInfo(peer): ConnectInfo<SocketAddr>,
    Path(_name): Path<String>,
    headers: HeaderMap,
) -> Response {
    let total = app.data.len();
    let limit = app.knobs.max_streams.load(Ordering::SeqCst);
    if limit > 0 && headers.contains_key(header::RANGE) && app.stats.current.load(Ordering::SeqCst) >= limit {
        app.stats.refused.fetch_add(1, Ordering::SeqCst);
        return Response::builder()
            .status(StatusCode::TOO_MANY_REQUESTS)
            .header(header::RETRY_AFTER, "1")
            .body(Body::empty())
            .unwrap();
    }
    let builder = Response::builder()
        .header(header::ACCEPT_RANGES, "bytes")
        .header(header::ETAG, "\"v1\"");
    match headers.get(header::RANGE).and_then(|v| v.to_str().ok()) {
        Some(value) => match parse_range(value, total) {
            Some((start, end)) => builder
                .status(StatusCode::PARTIAL_CONTENT)
                .header(header::CONTENT_RANGE, format!("bytes {start}-{end}/{total}"))
                .header(header::CONTENT_LENGTH, end - start + 1)
                .body(body(app, peer.ip(), start, end + 1))
                .unwrap(),
            None => builder
                .status(StatusCode::RANGE_NOT_SATISFIABLE)
                .header(header::CONTENT_RANGE, format!("bytes */{total}"))
                .body(Body::empty())
                .unwrap(),
        },
        None => builder
            .status(StatusCode::OK)
            .header(header::CONTENT_LENGTH, total)
            .body(body(app, peer.ip(), 0, total))
            .unwrap(),
    }
}

/// Ignores Range entirely, like a server without range support. `?chunked=1` omits the length.
async fn plain(
    State(app): State<App>,
    ConnectInfo(peer): ConnectInfo<SocketAddr>,
    Path(_name): Path<String>,
    Query(q): Query<HashMap<String, String>>,
) -> Response {
    let total = app.data.len();
    let mut builder = Response::builder().status(StatusCode::OK);
    if !q.contains_key("chunked") {
        builder = builder.header(header::CONTENT_LENGTH, total);
    }
    builder.body(body(app, peer.ip(), 0, total)).unwrap()
}

/// Starts a server on 127.0.0.1 in its own thread and runtime.
pub fn start(data: Vec<u8>) -> Server {
    let data = Arc::new(data);
    let stats = Arc::new(Stats::default());
    let knobs = Arc::new(Knobs::default());
    let app = App { data: data.clone(), stats: stats.clone(), knobs: knobs.clone() };
    let listener = std::net::TcpListener::bind("127.0.0.1:0").expect("bind test server");
    listener.set_nonblocking(true).unwrap();
    let addr = listener.local_addr().unwrap();
    std::thread::spawn(move || {
        let rt = tokio::runtime::Builder::new_multi_thread().worker_threads(2).enable_all().build().unwrap();
        rt.block_on(async move {
            let listener = tokio::net::TcpListener::from_std(listener).unwrap();
            let router = Router::new()
                .route("/files/{name}", get(ranged))
                .route("/norange/{name}", get(plain))
                .with_state(app);
            axum::serve(listener, router.into_make_service_with_connect_info::<SocketAddr>())
                .await
                .unwrap();
        });
    });
    Server { addr, data, stats, knobs }
}

pub struct TestDirs {
    pub root: PathBuf,
}

impl TestDirs {
    pub fn new(name: &str) -> Self {
        let nanos = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).unwrap().as_nanos();
        let root = std::env::temp_dir().join(format!("rustium-it-{name}-{}-{nanos}", std::process::id()));
        std::fs::create_dir_all(&root).unwrap();
        Self { root }
    }

    pub fn config(&self, connections_per_network: usize) -> EngineConfig {
        EngineConfig {
            data_dir: self.root.join("data"),
            download_dir: self.root.join("downloads"),
            max_active: 3,
            connections_per_network,
        }
    }
}

impl Drop for TestDirs {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.root);
    }
}

pub fn network(id: &str, ip: &str) -> NetworkInfo {
    NetworkInfo {
        id: NetworkId(id.into()),
        name: id.into(),
        kind: NetworkKind::Other,
        local_ip: ip.parse().unwrap(),
        enabled: true,
        speed_bps: 0,
    }
}

pub fn find(engine: &Engine, id: DownloadId) -> DownloadSnapshot {
    engine.snapshot().into_iter().find(|s| s.id == id).expect("download in snapshot")
}

/// Polls until `pred` holds, panicking with the last snapshot after `secs`.
pub fn wait_for(engine: &Engine, id: DownloadId, secs: u64, pred: impl Fn(&DownloadSnapshot) -> bool) -> DownloadSnapshot {
    let deadline = Instant::now() + Duration::from_secs(secs);
    loop {
        let s = find(engine, id);
        if pred(&s) {
            return s;
        }
        if let DownloadState::Failed(msg) = &s.state {
            panic!("download failed: {msg}");
        }
        if Instant::now() > deadline {
            panic!("timed out waiting; last snapshot: {s:?}");
        }
        std::thread::sleep(Duration::from_millis(50));
    }
}

pub fn completed(s: &DownloadSnapshot) -> bool {
    s.state == DownloadState::Completed
}
