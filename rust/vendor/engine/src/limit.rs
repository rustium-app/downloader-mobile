//! Speed limits and the per-download settings a user can change while it runs.

use crate::lock;
use std::sync::atomic::{AtomicU64, AtomicU8, Ordering};
use std::sync::Mutex;
use std::time::{Duration, Instant};

/// How far behind "now" a limiter's clock may lag: the burst it lets through after a quiet
/// moment.
const BURST: Duration = Duration::from_millis(250);
/// Longest single wait handed out, so a raised limit takes effect quickly.
const MAX_WAIT: Duration = Duration::from_secs(2);
/// Torrents are requested in 16 KiB chunks, so a torrent limit cannot go below one chunk a
/// second.
pub(crate) const TORRENT_MIN_BPS: u64 = 16 * 1024;

/// A byte-rate limit shared by every connection it is given to. 0 means unlimited.
#[derive(Debug)]
pub(crate) struct Limiter {
    bps: AtomicU64,
    /// When the bytes booked so far will have "arrived" at the limit's pace.
    next: Mutex<Instant>,
}

impl Limiter {
    pub(crate) fn new(bps: u64) -> Self {
        Self { bps: AtomicU64::new(bps), next: Mutex::new(Self::fresh()) }
    }

    /// A clock with the full burst available.
    fn fresh() -> Instant {
        let now = Instant::now();
        now.checked_sub(BURST).unwrap_or(now)
    }

    pub(crate) fn get(&self) -> u64 {
        self.bps.load(Ordering::Relaxed)
    }

    pub(crate) fn set(&self, bps: u64) {
        self.bps.store(bps, Ordering::Relaxed);
        // Waits booked at the old pace no longer apply.
        *lock(&self.next) = Self::fresh();
    }

    /// Books `bytes` that just arrived and returns how long the caller should wait before it
    /// reads more, so the average stays at the limit.
    pub(crate) fn reserve(&self, bytes: u64) -> Duration {
        let bps = self.get();
        if bps == 0 || bytes == 0 {
            return Duration::ZERO;
        }
        let cost = Duration::from_secs_f64(bytes as f64 / bps as f64);
        let now = Instant::now();
        let mut next = lock(&self.next);
        let floor = now.checked_sub(BURST).unwrap_or(now);
        *next = (*next).max(floor) + cost;
        next.saturating_duration_since(now).min(MAX_WAIT)
    }
}

/// What the user can tune on one download while it runs.
#[derive(Debug)]
pub(crate) struct Tuning {
    /// Download limit. Enforced here for web downloads; handed to BitTorrent for torrents.
    pub down: Limiter,
    /// Upload limit, bytes per second (torrents only). 0: unlimited.
    pub up_bps: AtomicU64,
    /// Connections for a web download: 2, 4, 6 or 8. 0: the engine's default.
    pub conns: AtomicU8,
}

impl Tuning {
    pub(crate) fn new(down_bps: u64, up_bps: u64, conns: u8) -> Self {
        Self { down: Limiter::new(down_bps), up_bps: AtomicU64::new(up_bps), conns: AtomicU8::new(conns) }
    }

    pub(crate) fn up(&self) -> u64 {
        self.up_bps.load(Ordering::Relaxed)
    }

    pub(crate) fn connections(&self) -> Option<u8> {
        match self.conns.load(Ordering::Relaxed) {
            0 => None,
            n => Some(n),
        }
    }
}

/// A limit as BitTorrent takes it: none, or at least one chunk a second.
pub(crate) fn torrent_bps(bps: u64) -> Option<std::num::NonZeroU32> {
    if bps == 0 {
        return None;
    }
    std::num::NonZeroU32::new(bps.clamp(TORRENT_MIN_BPS, u64::from(u32::MAX)) as u32)
}

/// Splits one overall download limit between web downloads and torrents by how many of each
/// are running. Returns (web, torrent); 0 is unlimited.
pub(crate) fn split(limit: u64, web: usize, torrents: usize) -> (u64, u64) {
    if limit == 0 {
        return (0, 0);
    }
    if web == 0 || torrents == 0 {
        return (limit, limit);
    }
    let web_share = (limit * web as u64 / (web + torrents) as u64).max(1);
    (web_share, limit.saturating_sub(web_share).max(1))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn unlimited_never_waits() {
        let l = Limiter::new(0);
        assert_eq!(l.reserve(10_000_000), Duration::ZERO);
    }

    #[test]
    fn waits_grow_with_bytes_over_the_limit() {
        let l = Limiter::new(100_000);
        // The first quarter second's worth passes as burst.
        assert!(l.reserve(25_000) <= Duration::from_millis(5));
        let wait = l.reserve(100_000);
        assert!(wait >= Duration::from_millis(900) && wait <= Duration::from_millis(1100), "{wait:?}");
        // A huge backlog is still capped, so changes apply soon.
        assert_eq!(l.reserve(10_000_000), MAX_WAIT);
        l.set(0);
        assert_eq!(l.reserve(1_000_000), Duration::ZERO);
    }

    #[test]
    fn torrent_limits_have_a_floor() {
        assert_eq!(torrent_bps(0), None);
        assert_eq!(torrent_bps(1000).unwrap().get() as u64, TORRENT_MIN_BPS);
        assert_eq!(torrent_bps(500_000).unwrap().get(), 500_000);
    }

    #[test]
    fn the_overall_limit_is_shared_by_count() {
        assert_eq!(split(0, 2, 2), (0, 0));
        assert_eq!(split(900, 3, 0), (900, 900));
        assert_eq!(split(900, 0, 1), (900, 900));
        assert_eq!(split(900, 2, 1), (600, 300));
    }
}
