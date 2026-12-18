//! Rustium "stream to TV": share downloaded files with TVs and phones on the home network.
//!
//! - Browser playback: any device opens `http://<lan-ip>:<port>/` and plays files in an HTML5
//!   player (see [`CastServer::home_urls`] and [`CastServer::page_url`]).
//! - DLNA/UPnP MediaServer: TV media apps find the server name and browse shared files.
//! - Play on TV: push a file to a DLNA renderer found with SSDP ([`CastServer::play_on`]).
//!
//! The server owns its own tokio runtime. Every method is sync and quick, except
//! [`CastServer::play_on`] and [`CastServer::stop_on`], which may block for up to about 5 s.

mod config;
mod dlna;
mod html;
mod http;
mod httpc;
mod items;
mod mime;
mod net;
mod renderers;
mod state;
mod xml;

use std::future::Future;
use std::net::{IpAddr, SocketAddr, TcpListener};
use std::path::PathBuf;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex};
use std::time::Duration;

use anyhow::{anyhow, bail, Context};
use tokio::runtime::{Handle, Runtime};
use tokio::sync::watch;

pub use config::CastConfig;
pub use items::{ItemId, SharedItem};
pub use renderers::{Renderer, RendererId};

use state::State;

/// Handle to a running cast server. Cheap to clone; all clones share one server.
#[derive(Clone)]
pub struct CastServer {
    inner: Arc<Inner>,
}

struct Inner {
    state: Arc<State>,
    handle: Handle,
    runtime: Mutex<Option<Runtime>>,
    shutdown_tx: watch::Sender<bool>,
    stopped: AtomicBool,
    /// SSDP announcements were started, so a byebye is due on shutdown.
    announced: bool,
}

/// Bind the HTTP listener: preferred port, then the next 9 ports, then any free port.
fn bind_http(ip: IpAddr, port: u16) -> anyhow::Result<TcpListener> {
    let mut candidates: Vec<u16> = Vec::new();
    if port != 0 {
        candidates.push(port);
        candidates.extend((1..10u16).filter_map(|d| port.checked_add(d)));
    }
    candidates.push(0);
    let mut last_err = None;
    for p in candidates {
        match TcpListener::bind(SocketAddr::new(ip, p)) {
            Ok(l) => return Ok(l),
            Err(e) => last_err = Some(e),
        }
    }
    Err(anyhow!(
        "could not open the TV server port: {}",
        last_err.map(|e| e.to_string()).unwrap_or_default()
    ))
}

impl CastServer {
    /// Start the HTTP server, announce Rustium as a DLNA MediaServer and start looking for TVs.
    pub fn start(config: CastConfig) -> anyhow::Result<CastServer> {
        let runtime = tokio::runtime::Builder::new_multi_thread()
            .worker_threads(2)
            .thread_name("rustium-cast")
            .enable_all()
            .build()
            .context("could not start the TV server runtime")?;
        let listener = bind_http(config.bind_ip, config.port)?;
        listener.set_nonblocking(true)?;
        let port = listener.local_addr()?.port();
        let uuid = dlna::device::load_or_create_uuid(config.uuid_file.as_deref());
        let state = Arc::new(State {
            server_name: config.server_name.clone(),
            port,
            bind_ip: config.bind_ip,
            uuid,
            library: items::Library::new(),
            renderers: renderers::RendererCache::new(),
            lan: net::LanCache::new(),
        });
        let (shutdown_tx, shutdown_rx) = watch::channel(false);
        // A loopback-only server cannot be reached by TVs, so it is never announced.
        let announce = config.network_discovery && !config.bind_ip.is_loopback();
        {
            let _guard = runtime.enter();
            let listener = tokio::net::TcpListener::from_std(listener)?;
            runtime.spawn(http::serve(listener, state.clone(), shutdown_rx.clone()));
            if announce {
                runtime.spawn(dlna::ssdp_net::run(state.clone(), shutdown_rx.clone()));
            }
            if config.network_discovery {
                runtime.spawn(renderers::discovery::run(state.clone(), shutdown_rx));
            }
        }
        log::info!("rustium-cast listening on port {port}");
        Ok(CastServer {
            inner: Arc::new(Inner {
                state,
                handle: runtime.handle().clone(),
                runtime: Mutex::new(Some(runtime)),
                shutdown_tx,
                stopped: AtomicBool::new(false),
                announced: announce,
            }),
        })
    }

    /// Share a file. Idempotent per path: sharing the same file again returns the same item.
    pub fn share(&self, path: PathBuf, title: Option<String>) -> anyhow::Result<SharedItem> {
        let entry = self.inner.state.library.share(path, title)?;
        Ok(entry.to_shared(&self.inner.state.primary_base()))
    }

    pub fn unshare(&self, id: &ItemId) {
        self.inner.state.library.unshare(id);
    }

    /// Shared items, newest first.
    pub fn items(&self) -> Vec<SharedItem> {
        let base = self.inner.state.primary_base();
        self.inner
            .state
            .library
            .list()
            .iter()
            .map(|e| e.to_shared(&base))
            .collect()
    }

    /// `http://<lan-ip>:<port>/` for each private LAN IPv4 address, default-route adapter first.
    /// Falls back to `http://127.0.0.1:<port>/` when no LAN adapter is up.
    pub fn home_urls(&self) -> Vec<String> {
        self.inner.state.home_urls()
    }

    /// Browser player page for an item (first home URL + `play/<id>`), for QR codes.
    pub fn page_url(&self, item: &ItemId) -> Option<String> {
        let entry = self.inner.state.library.get(item.as_str())?;
        Some(format!("{}{}", self.inner.state.primary_base(), entry.page_path()))
    }

    /// Port the HTTP server is listening on (may differ from the preferred port).
    pub fn port(&self) -> u16 {
        self.inner.state.port
    }

    /// DLNA renderers (TVs, speakers) seen in the last 5 minutes, sorted by name.
    pub fn renderers(&self) -> Vec<Renderer> {
        self.inner.state.renderers.list()
    }

    /// Search for renderers now instead of waiting for the next periodic search.
    pub fn refresh_renderers(&self) {
        self.inner.state.renderers.wake.notify_one();
    }

    /// Play an item on a renderer (SetAVTransportURI, then Play). Blocks for up to about 5 s.
    pub fn play_on(&self, renderer: &RendererId, item: &ItemId) -> anyhow::Result<()> {
        let state = self.inner.state.clone();
        let (renderer, item) = (renderer.clone(), item.clone());
        self.run_blocking(async move { renderers::control::play(&state, &renderer, &item).await })
    }

    /// Stop playback on a renderer. Blocks for up to about 5 s.
    pub fn stop_on(&self, renderer: &RendererId) -> anyhow::Result<()> {
        let state = self.inner.state.clone();
        let renderer = renderer.clone();
        self.run_blocking(async move { renderers::control::stop(&state, &renderer).await })
    }

    /// Say goodbye on the network (ssdp:byebye) and stop all server tasks. Idempotent.
    /// Also runs automatically when the last clone is dropped.
    pub fn shutdown(&self) {
        self.inner.shutdown_now();
    }

    fn run_blocking<F, T>(&self, fut: F) -> anyhow::Result<T>
    where
        F: Future<Output = anyhow::Result<T>> + Send + 'static,
        T: Send + 'static,
    {
        if self.inner.stopped.load(Ordering::SeqCst) {
            bail!("the TV server has been shut down");
        }
        let (tx, rx) = std::sync::mpsc::channel();
        self.inner.handle.spawn(async move {
            let _ = tx.send(fut.await);
        });
        rx.recv_timeout(Duration::from_secs(7))
            .map_err(|_| anyhow!("timed out talking to the TV"))?
    }
}

impl Inner {
    fn shutdown_now(&self) {
        if self.stopped.swap(true, Ordering::SeqCst) {
            return;
        }
        if self.announced {
            dlna::ssdp_net::send_byebye_blocking(&self.state);
        }
        let _ = self.shutdown_tx.send(true);
        let runtime = self
            .runtime
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .take();
        if let Some(rt) = runtime {
            rt.shutdown_background();
        }
    }
}

impl Drop for Inner {
    fn drop(&mut self) {
        self.shutdown_now();
    }
}
