//! DLNA renderers (TVs, speakers) found with SSDP, and the cache that holds them.

pub(crate) mod control;
pub(crate) mod discovery;

use std::collections::{HashMap, HashSet};
use std::fmt;
use std::net::IpAddr;
use std::sync::Mutex;
use std::time::{Duration, Instant};

use tokio::sync::Notify;

/// Stable id of a renderer: its UPnP UDN (for example `uuid:...`).
#[derive(Clone, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct RendererId(pub(crate) String);

impl RendererId {
    pub fn as_str(&self) -> &str {
        &self.0
    }
}

impl fmt::Display for RendererId {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

impl From<String> for RendererId {
    fn from(s: String) -> Self {
        RendererId(s)
    }
}

impl From<&str> for RendererId {
    fn from(s: &str) -> Self {
        RendererId(s.to_string())
    }
}

/// A device that can play media pushed to it ("Play on TV").
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Renderer {
    pub id: RendererId,
    /// Friendly name from the device description, for example "[TV] Samsung 7 Series".
    pub name: String,
    pub model: Option<String>,
    pub ip: IpAddr,
}

#[derive(Clone, Debug)]
pub(crate) struct RendererEntry {
    pub renderer: Renderer,
    pub location: String,
    pub control_url: String,
    /// AVTransport service type as advertised, for example `...:AVTransport:1`.
    pub service_type: String,
    pub last_seen: Instant,
}

/// Renderers not seen for this long are dropped.
pub(crate) const STALE_AFTER: Duration = Duration::from_secs(5 * 60);

pub(crate) struct RendererCache {
    map: Mutex<HashMap<RendererId, RendererEntry>>,
    fetching: Mutex<HashSet<String>>,
    /// Wakes the discovery loop for an immediate search.
    pub wake: Notify,
}

impl RendererCache {
    pub fn new() -> Self {
        Self {
            map: Mutex::new(HashMap::new()),
            fetching: Mutex::new(HashSet::new()),
            wake: Notify::new(),
        }
    }

    fn map(&self) -> std::sync::MutexGuard<'_, HashMap<RendererId, RendererEntry>> {
        self.map.lock().unwrap_or_else(|e| e.into_inner())
    }

    /// Fresh renderers sorted by name.
    pub fn list(&self) -> Vec<Renderer> {
        let mut v: Vec<Renderer> = self
            .map()
            .values()
            .filter(|e| e.last_seen.elapsed() < STALE_AFTER)
            .map(|e| e.renderer.clone())
            .collect();
        v.sort_by(|a, b| a.name.to_lowercase().cmp(&b.name.to_lowercase()));
        v
    }

    pub fn get(&self, id: &RendererId) -> Option<RendererEntry> {
        self.map().get(id).cloned()
    }

    /// Mark renderers at this description URL as seen. False if none is known.
    pub fn touch_location(&self, location: &str) -> bool {
        let mut found = false;
        for e in self.map().values_mut().filter(|e| e.location == location) {
            e.last_seen = Instant::now();
            found = true;
        }
        found
    }

    pub fn upsert(&self, entry: RendererEntry) {
        self.map().insert(entry.renderer.id.clone(), entry);
    }

    pub fn remove(&self, id: &RendererId) {
        self.map().remove(id);
    }

    pub fn prune(&self) {
        self.map().retain(|_, e| e.last_seen.elapsed() < STALE_AFTER);
    }

    /// Claim a description fetch so concurrent NOTIFYs do not fetch the same URL twice.
    pub fn begin_fetch(&self, location: &str) -> bool {
        self.fetching
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .insert(location.to_string())
    }

    pub fn end_fetch(&self, location: &str) {
        self.fetching
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .remove(location);
    }
}
