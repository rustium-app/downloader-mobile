//! Per-peer traffic for the flow picture. librqbit keeps a running total of the bytes each
//! connected peer sent us and we sent it; this turns those totals into speeds.

use crate::types::PeerFlow;
use librqbit::ManagedTorrent;
use std::collections::HashMap;
use std::time::Instant;

/// Peers listed at most, the busiest first.
const MAX_PEERS: usize = 200;
/// Speeds settle over about this many seconds, so one busy poll does not read as a spike.
const SMOOTHING_SECS: f64 = 1.5;

/// One peer's running totals, as librqbit reports them.
#[derive(Debug, Clone)]
pub(crate) struct PeerSample {
    pub addr: String,
    pub client: Option<String>,
    pub down: u64,
    pub up: u64,
}

#[derive(Debug, Clone, Copy)]
struct Seen {
    down: u64,
    up: u64,
    down_bps: f64,
    up_bps: f64,
}

/// Speeds per peer, from one sample of running totals to the next.
#[derive(Debug, Default)]
pub(crate) struct PeerRates {
    at: Option<Instant>,
    seen: HashMap<String, Seen>,
}

impl PeerRates {
    /// Takes the peers connected now with their totals; returns them with speeds, most bytes
    /// received first. A peer seen for the first time starts at speed 0; one that left is
    /// forgotten.
    pub(crate) fn update(&mut self, now: Instant, samples: Vec<PeerSample>) -> Vec<PeerFlow> {
        let dt = self.at.map(|t| now.saturating_duration_since(t).as_secs_f64()).filter(|dt| *dt > 0.0);
        self.at = Some(now);
        let mut seen = HashMap::with_capacity(samples.len());
        let mut out = Vec::with_capacity(samples.len());
        for s in samples {
            let (down_bps, up_bps) = match (self.seen.get(&s.addr), dt) {
                (Some(p), Some(dt)) => {
                    let a = 1.0 - (-dt / SMOOTHING_SECS).exp();
                    let down = s.down.saturating_sub(p.down) as f64 / dt;
                    let up = s.up.saturating_sub(p.up) as f64 / dt;
                    (p.down_bps + a * (down - p.down_bps), p.up_bps + a * (up - p.up_bps))
                }
                (Some(p), None) => (p.down_bps, p.up_bps),
                (None, _) => (0.0, 0.0),
            };
            seen.insert(s.addr.clone(), Seen { down: s.down, up: s.up, down_bps, up_bps });
            out.push(PeerFlow {
                addr: s.addr,
                client: s.client,
                down_bytes: s.down,
                up_bytes: s.up,
                down_bps: down_bps.round() as u64,
                up_bps: up_bps.round() as u64,
            });
        }
        self.seen = seen;
        out.sort_by(|a, b| {
            b.down_bytes.cmp(&a.down_bytes).then(b.up_bytes.cmp(&a.up_bytes)).then_with(|| a.addr.cmp(&b.addr))
        });
        out.truncate(MAX_PEERS);
        out
    }
}

/// The peers a running torrent is connected to, with their totals. None while it is not live
/// (checking its files, or paused).
pub(crate) fn live_peers(handle: &ManagedTorrent) -> Option<Vec<PeerSample>> {
    let live = handle.live()?;
    let snapshot = live.per_peer_stats_snapshot(Default::default());
    Some(
        snapshot
            .peers
            .into_iter()
            .map(|(addr, p)| PeerSample {
                addr,
                client: p.client_name.filter(|c| !c.trim().is_empty()),
                down: p.counters.fetched_bytes,
                up: p.counters.uploaded_bytes,
            })
            .collect(),
    )
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::time::Duration;

    fn sample(addr: &str, down: u64, up: u64) -> PeerSample {
        PeerSample { addr: addr.into(), client: None, down, up }
    }

    #[test]
    fn speeds_follow_the_totals() {
        let mut r = PeerRates::default();
        let t0 = Instant::now();
        let first = r.update(t0, vec![sample("a:1", 0, 0)]);
        assert_eq!((first[0].down_bps, first[0].up_bps), (0, 0), "no speed before a second sample");
        // 1 MB down and 100 KB up every second, for a while.
        let mut last = Vec::new();
        for i in 1..=20u64 {
            last = r.update(t0 + Duration::from_secs(i), vec![sample("a:1", i * 1_000_000, i * 100_000)]);
        }
        let p = &last[0];
        assert!((950_000..=1_050_000).contains(&p.down_bps), "down {}", p.down_bps);
        assert!((95_000..=105_000).contains(&p.up_bps), "up {}", p.up_bps);
        assert_eq!((p.down_bytes, p.up_bytes), (20_000_000, 2_000_000));
    }

    #[test]
    fn speeds_are_smoothed_and_fall_when_a_peer_goes_quiet() {
        let mut r = PeerRates::default();
        let t0 = Instant::now();
        r.update(t0, vec![sample("a:1", 0, 0)]);
        let burst = r.update(t0 + Duration::from_millis(500), vec![sample("a:1", 1_000_000, 0)]);
        // 2 MB/s for half a second does not read as 2 MB/s at once.
        assert!(burst[0].down_bps > 0 && burst[0].down_bps < 2_000_000);
        let mut quiet = burst;
        for i in 2..=20u64 {
            quiet = r.update(t0 + Duration::from_millis(500 * i), vec![sample("a:1", 1_000_000, 0)]);
        }
        assert!(quiet[0].down_bps < 10_000, "quiet peer slows to near 0: {}", quiet[0].down_bps);
    }

    #[test]
    fn busiest_first_and_departed_peers_forgotten() {
        let mut r = PeerRates::default();
        let t0 = Instant::now();
        let list = r.update(t0, vec![sample("b:2", 10, 0), sample("a:1", 500, 0), sample("c:3", 10, 7)]);
        let order: Vec<&str> = list.iter().map(|p| p.addr.as_str()).collect();
        assert_eq!(order, vec!["a:1", "c:3", "b:2"]);
        // "a:1" leaves and comes back: it starts again from speed 0.
        r.update(t0 + Duration::from_secs(1), vec![sample("b:2", 10, 0)]);
        let back = r.update(t0 + Duration::from_secs(2), vec![sample("a:1", 900, 0)]);
        assert_eq!(back[0].down_bps, 0);
    }

    #[test]
    fn long_lists_are_capped() {
        let mut r = PeerRates::default();
        let many = (0..500u64).map(|i| sample(&format!("10.0.0.{i}:1"), i, 0)).collect();
        let list = r.update(Instant::now(), many);
        assert_eq!(list.len(), MAX_PEERS);
        assert_eq!(list[0].down_bytes, 499);
    }
}
