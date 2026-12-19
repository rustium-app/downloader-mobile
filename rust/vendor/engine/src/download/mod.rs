//! Segmented downloading: probe, plan, connections, resume state.

pub(crate) mod file;
pub(crate) mod http;
pub(crate) mod naming;
pub(crate) mod probe;
pub(crate) mod ramp;
pub(crate) mod ranges;
pub(crate) mod runner;
pub(crate) mod sched;
pub(crate) mod sidecar;
pub(crate) mod worker;

use crate::limit::{Limiter, Tuning};
use crate::speed::Meter;
use crate::types::{ConnectionFlow, NetworkId, NetworkShare};
use sched::Sched;
use std::sync::Arc;
use std::time::Instant;
use tokio::sync::Notify;
use url::Url;

/// Bytes and speed one network carried for one download.
#[derive(Debug)]
pub(crate) struct NetStat {
    pub id: NetworkId,
    pub bytes: u64,
    pub meter: Meter,
}

/// Closed connections kept one by one; beyond this, a closing one joins an earlier record.
const KEEP_CLOSED: usize = 16;

/// Bytes and speed one connection (one worker) carried for one download, for the flow picture.
#[derive(Debug)]
pub(crate) struct ConnStat {
    pub worker: u64,
    pub number: u32,
    pub net: NetworkId,
    pub bytes: u64,
    pub meter: Meter,
    pub open: bool,
}

/// State one running download shares between its runner, its connections and the UI snapshot.
pub(crate) struct Live {
    pub state: std::sync::Mutex<LiveState>,
    /// Wakes idle connections when work frees up.
    pub notify: Notify,
    /// URL blocks are fetched from (the probe's final URL).
    pub url: Url,
    pub total: Option<u64>,
    /// The server serves byte ranges and the size is known.
    pub ranges: bool,
    /// This download's own speed limit and connection count; the user may change them as it runs.
    pub tuning: Arc<Tuning>,
    /// The web downloads' share of the overall speed limit.
    pub web_limit: Arc<Limiter>,
}

pub(crate) struct LiveState {
    pub sched: Sched,
    /// Received bytes not yet written to disk.
    pub inflight: u64,
    pub meter: Meter,
    pub per_net: Vec<NetStat>,
    /// Every connection this run opened, in order.
    pub per_conn: Vec<ConnStat>,
    pub connections: u32,
    /// When any connection last received data (None: nothing yet).
    pub last_data: Option<Instant>,
    /// Start of the run, or the last data received: the clock for "no progress" failures.
    pub last_progress: Instant,
    pub errors_since_progress: u32,
    /// Fatal answers (404, 403...) in a row with no progress in between.
    pub fatal_streak: u32,
    pub last_error: Option<String>,
    /// Fails the download at once (disk errors).
    pub fatal: Option<String>,
}

impl LiveState {
    pub(crate) fn new(sched: Sched) -> Self {
        Self {
            sched,
            inflight: 0,
            meter: Meter::new(),
            per_net: Vec::new(),
            per_conn: Vec::new(),
            connections: 0,
            last_data: None,
            last_progress: Instant::now(),
            errors_since_progress: 0,
            fatal_streak: 0,
            last_error: None,
            fatal: None,
        }
    }

    /// Connection `worker` opened on `net`.
    pub(crate) fn open_conn(&mut self, worker: u64, net: &NetworkId) {
        let number = self.per_conn.iter().map(|c| c.number).max().unwrap_or(0) + 1;
        self.per_conn.push(ConnStat { worker, number, net: net.clone(), bytes: 0, meter: Meter::new(), open: true });
    }

    /// Connection `worker` closed. It stays listed for the bytes it brought; past
    /// `KEEP_CLOSED` closed ones, its bytes join the oldest closed record on the same network.
    pub(crate) fn close_conn(&mut self, worker: u64) {
        let Some(i) = self.per_conn.iter().position(|c| c.worker == worker && c.open) else { return };
        self.per_conn[i].open = false;
        if self.per_conn.iter().filter(|c| !c.open).count() <= KEEP_CLOSED {
            return;
        }
        let net = self.per_conn[i].net.clone();
        let earlier = self.per_conn.iter().enumerate().position(|(k, c)| k != i && !c.open && c.net == net);
        if let Some(j) = earlier {
            let gone = self.per_conn.remove(i);
            let j = if j > i { j - 1 } else { j };
            self.per_conn[j].bytes += gone.bytes;
        }
    }

    /// The connections of this run with their bytes and speeds.
    pub(crate) fn conn_flows(&mut self) -> Vec<ConnectionFlow> {
        self.per_conn
            .iter_mut()
            .map(|c| ConnectionFlow {
                number: c.number,
                network: c.net.clone(),
                bytes: c.bytes,
                speed_bps: if c.open { c.meter.rate() } else { 0 },
                open: c.open,
            })
            .collect()
    }

    /// `bytes` arrived over `net`, on connection `worker`.
    pub(crate) fn account(&mut self, net: &NetworkId, worker: u64, bytes: u64) {
        if bytes == 0 {
            return;
        }
        if let Some(c) = self.per_conn.iter_mut().find(|c| c.worker == worker && c.open) {
            c.bytes += bytes;
            c.meter.add(bytes);
        }
        self.inflight += bytes;
        self.meter.add(bytes);
        self.last_progress = Instant::now();
        self.last_data = Some(self.last_progress);
        self.errors_since_progress = 0;
        self.fatal_streak = 0;
        match self.per_net.iter_mut().find(|s| &s.id == net) {
            Some(s) => {
                s.bytes += bytes;
                s.meter.add(bytes);
            }
            None => {
                let mut meter = Meter::new();
                meter.add(bytes);
                self.per_net.push(NetStat { id: net.clone(), bytes, meter });
            }
        }
    }

    pub(crate) fn note_error(&mut self, fatal: bool, msg: &str) {
        self.errors_since_progress += 1;
        if fatal {
            self.fatal_streak += 1;
        }
        self.last_error = Some(msg.to_string());
    }

    pub(crate) fn downloaded(&self) -> u64 {
        self.sched.downloaded() + self.inflight
    }

    pub(crate) fn shares(&mut self) -> Vec<NetworkShare> {
        self.per_net
            .iter_mut()
            .map(|s| NetworkShare { network: s.id.clone(), bytes: s.bytes, speed_bps: s.meter.rate() })
            .collect()
    }
}

impl Live {
    pub(crate) fn new(
        url: Url,
        total: Option<u64>,
        ranges: bool,
        sched: Sched,
        tuning: Arc<Tuning>,
        web_limit: Arc<Limiter>,
    ) -> Self {
        let state = std::sync::Mutex::new(LiveState::new(sched));
        Self { state, notify: Notify::new(), url, total, ranges, tuning, web_limit }
    }

    /// Books `bytes` that just arrived against both speed limits; returns how long this
    /// connection should wait before it reads more.
    pub(crate) fn throttle(&self, bytes: u64) -> std::time::Duration {
        self.tuning.down.reserve(bytes).max(self.web_limit.reserve(bytes))
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::download::ranges::RangeSet;

    fn state() -> LiveState {
        LiveState::new(Sched::new(Some(1 << 30), true, RangeSet::default(), 4))
    }

    #[test]
    fn bytes_are_counted_per_connection() {
        let (wifi, phone) = (NetworkId("wifi".into()), NetworkId("phone".into()));
        let mut st = state();
        st.open_conn(7, &wifi);
        st.open_conn(9, &phone);
        st.account(&wifi, 7, 1000);
        st.account(&phone, 9, 300);
        st.account(&wifi, 7, 500);
        let flows = st.conn_flows();
        assert_eq!(flows.len(), 2);
        assert_eq!((flows[0].number, flows[0].bytes, flows[0].open), (1, 1500, true));
        assert_eq!((flows[1].number, flows[1].bytes), (2, 300));
        assert_eq!(flows[1].network, phone);
        assert!(flows[0].speed_bps > 0);
        // The per-network totals still add up.
        assert_eq!(st.shares().iter().map(|s| s.bytes).sum::<u64>(), 1800);
    }

    #[test]
    fn closed_connections_keep_their_bytes() {
        let net = NetworkId("wifi".into());
        let mut st = state();
        st.open_conn(1, &net);
        st.account(&net, 1, 4000);
        st.close_conn(1);
        // Bytes for a closed connection are not booked to it again.
        st.account(&net, 1, 99);
        st.open_conn(2, &net);
        let flows = st.conn_flows();
        assert_eq!(flows.len(), 2);
        assert_eq!((flows[0].bytes, flows[0].open, flows[0].speed_bps), (4000, false, 0));
        assert_eq!((flows[1].number, flows[1].open), (2, true));
    }

    #[test]
    fn many_closed_connections_fold_together() {
        let net = NetworkId("wifi".into());
        let mut st = state();
        for w in 0..40u64 {
            st.open_conn(w, &net);
            st.account(&net, w, 10);
            st.close_conn(w);
        }
        let flows = st.conn_flows();
        assert!(flows.len() <= KEEP_CLOSED + 1, "{} records", flows.len());
        assert_eq!(flows.iter().map(|f| f.bytes).sum::<u64>(), 400, "no bytes lost");
    }
}
