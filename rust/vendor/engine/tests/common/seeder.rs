//! A local BitTorrent seeder for tests: a librqbit session listening on 127.0.0.1 and a
//! minimal HTTP tracker that hands out that one peer. Nothing leaves the machine.

use axum::routing::get;
use axum::Router;
use librqbit::limits::LimitsConfig;
use librqbit::{CreateTorrentOptions, ListenerMode, ListenerOptions, Session, SessionOptions};
use std::net::SocketAddr;
use std::num::NonZeroU32;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::Arc;
use std::time::{Duration, Instant};

pub struct Seeder {
    /// The .torrent file's bytes.
    pub torrent: Vec<u8>,
    pub info_hash: String,
    pub tracker: String,
    pub session: Arc<Session>,
    /// Whether the tracker still hands out the seeder's address.
    tracker_serving: Arc<AtomicBool>,
    /// Keeps the seeder's tasks running for as long as the test holds the Seeder.
    _rt: tokio::runtime::Runtime,
}

impl Seeder {
    pub fn magnet(&self, name: &str) -> String {
        let tr: String = url::form_urlencoded::byte_serialize(self.tracker.as_bytes()).collect();
        format!("magnet:?xt=urn:btih:{}&dn={name}&tr={tr}", self.info_hash)
    }

    /// Makes the tracker answer with no peers at all (false), as a dead or empty tracker
    /// would: the seeder itself keeps seeding.
    pub fn set_tracker_serving(&self, serving: bool) {
        self.tracker_serving.store(serving, Ordering::Relaxed);
    }

    /// Changes the seeder's upload limit (None: unlimited).
    pub fn set_upload_bps(&self, bps: Option<u32>) {
        self.session.ratelimits.set_upload_bps(bps.and_then(NonZeroU32::new));
    }
}

/// A tracker answering every announce with `peer`, compact form (BEP 23), or with no peers
/// while `serving` is off.
async fn tracker(peer: SocketAddr, serving: Arc<AtomicBool>) -> String {
    let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
    let addr = listener.local_addr().unwrap();
    let mut compact = Vec::new();
    if let SocketAddr::V4(v4) = peer {
        compact.extend_from_slice(&v4.ip().octets());
        compact.extend_from_slice(&v4.port().to_be_bytes());
    }
    let answer = |compact: &[u8]| {
        let mut body = b"d8:completei1e10:incompletei0e8:intervali60e5:peers".to_vec();
        body.extend_from_slice(format!("{}:", compact.len()).as_bytes());
        body.extend_from_slice(compact);
        body.push(b'e');
        body
    };
    let (with_peer, empty) = (answer(&compact), answer(&[]));
    let router = Router::new().route(
        "/announce",
        get(move || async move {
            if serving.load(Ordering::Relaxed) { with_peer.clone() } else { empty.clone() }
        }),
    );
    tokio::spawn(async move {
        let _ = axum::serve(listener, router).await;
    });
    format!("http://{addr}/announce")
}

/// Writes `files` under `dir/name` (a folder when there are several, else one file) and
/// seeds them. `upload_bps` limits the seeder so tests can pause mid-download.
pub fn seed(dir: &Path, name: &str, files: &[(&str, Vec<u8>)], upload_bps: Option<u32>) -> Seeder {
    let content: PathBuf = dir.join(name);
    if files.len() == 1 {
        std::fs::create_dir_all(dir).unwrap();
        std::fs::write(&content, &files[0].1).unwrap();
    } else {
        std::fs::create_dir_all(&content).unwrap();
        for (file, data) in files {
            std::fs::write(content.join(file), data).unwrap();
        }
    }
    // The seeder's session builds an HTTP client, which needs a TLS provider installed; the
    // engine installs the same one when its first torrent starts. Already installed is fine.
    #[allow(deprecated)]
    let _ = rustls::crypto::ring::default_provider().install_default();
    let rt = tokio::runtime::Builder::new_multi_thread().worker_threads(2).enable_all().build().unwrap();
    let tracker_serving = Arc::new(AtomicBool::new(true));
    let serving = tracker_serving.clone();
    let (session, torrent, info_hash, tracker_url) = rt.block_on(async {
        let opts = SessionOptions {
            dht: None,
            listen: Some(ListenerOptions {
                mode: ListenerMode::TcpOnly,
                listen_addr: "127.0.0.1:0".parse().unwrap(),
                ipv4_only: true,
                ..Default::default()
            }),
            disable_local_service_discovery: true,
            ratelimits: LimitsConfig { upload_bps: upload_bps.and_then(NonZeroU32::new), download_bps: None },
            ..Default::default()
        };
        let session = Session::new_with_opts(dir.to_path_buf(), opts).await.unwrap();
        let peer = session.listen_addr().expect("seeder listens");
        let tracker_url = tracker(peer, serving).await;
        let (created, handle) = session
            .create_and_serve_torrent(
                &content,
                CreateTorrentOptions { name: Some(name), trackers: vec![tracker_url.clone()], piece_length: Some(64 * 1024) },
            )
            .await
            .unwrap();
        let deadline = Instant::now() + Duration::from_secs(30);
        while !handle.stats().finished {
            assert!(Instant::now() < deadline, "seeder never finished checking its files");
            tokio::time::sleep(Duration::from_millis(50)).await;
        }
        let bytes = created.as_bytes().unwrap().to_vec();
        (session, bytes, created.info_hash().as_string(), tracker_url)
    });
    Seeder { torrent, info_hash, tracker: tracker_url, session, tracker_serving, _rt: rt }
}
