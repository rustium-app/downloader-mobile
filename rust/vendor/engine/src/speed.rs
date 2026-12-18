//! Rolling-window speed meter and small time helpers.

use std::collections::hash_map::RandomState;
use std::hash::{BuildHasher, Hasher};
use std::sync::OnceLock;
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

const BUCKET_MS: u64 = 250;
/// 12 buckets of 250 ms: a 3 second window.
const BUCKETS: usize = 12;
/// Shortest window a rate is averaged over, so the first packet does not read as a huge speed.
const MIN_WINDOW_MS: u64 = 500;

fn epoch() -> Instant {
    static EPOCH: OnceLock<Instant> = OnceLock::new();
    *EPOCH.get_or_init(Instant::now)
}

/// Milliseconds since the process-wide epoch (monotonic).
pub(crate) fn now_ms() -> u64 {
    epoch().elapsed().as_millis() as u64
}

/// Current wall-clock time as Unix seconds.
pub(crate) fn unix_now() -> u64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_secs())
        .unwrap_or(0)
}

/// A random factor in [0.8, 1.2) so retries from many connections do not line up.
pub(crate) fn jitter(base: Duration) -> Duration {
    let mut h = RandomState::new().build_hasher();
    h.write_u64(now_ms());
    let unit = (h.finish() % 10_000) as f64 / 10_000.0;
    base.mul_f64(0.8 + 0.4 * unit)
}

/// Bytes per second over the last ~3 seconds, kept in fixed time buckets.
#[derive(Debug, Clone)]
pub(crate) struct Meter {
    buckets: [u64; BUCKETS],
    last_tick: u64,
    first_ms: Option<u64>,
}

impl Default for Meter {
    fn default() -> Self {
        Self::new()
    }
}

impl Meter {
    pub(crate) fn new() -> Self {
        Self { buckets: [0; BUCKETS], last_tick: now_ms() / BUCKET_MS, first_ms: None }
    }

    pub(crate) fn add(&mut self, bytes: u64) {
        self.add_at(bytes, now_ms());
    }

    pub(crate) fn rate(&mut self) -> u64 {
        self.rate_at(now_ms())
    }

    fn roll(&mut self, tick: u64) {
        if tick <= self.last_tick {
            return;
        }
        let steps = (tick - self.last_tick).min(BUCKETS as u64);
        for i in 1..=steps {
            self.buckets[((self.last_tick + i) % BUCKETS as u64) as usize] = 0;
        }
        self.last_tick = tick;
    }

    fn add_at(&mut self, bytes: u64, now: u64) {
        let tick = now / BUCKET_MS;
        self.roll(tick);
        self.buckets[(tick % BUCKETS as u64) as usize] += bytes;
        self.first_ms.get_or_insert(now);
    }

    fn rate_at(&mut self, now: u64) -> u64 {
        let Some(first) = self.first_ms else { return 0 };
        self.roll(now / BUCKET_MS);
        let sum: u64 = self.buckets.iter().sum();
        if sum == 0 {
            return 0;
        }
        let full = (BUCKETS as u64 - 1) * BUCKET_MS + now % BUCKET_MS;
        let since_first = now.saturating_sub(first).max(MIN_WINDOW_MS);
        let window = full.min(since_first).max(1);
        sum.saturating_mul(1000) / window
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn steady_rate_is_measured() {
        let mut m = Meter { buckets: [0; BUCKETS], last_tick: 0, first_ms: None };
        // 100 KB every 100 ms for 5 s = 1 MB/s.
        for i in 0..50u64 {
            m.add_at(100_000, i * 100);
        }
        let r = m.rate_at(5_000);
        assert!((900_000..=1_100_000).contains(&r), "rate {r}");
    }

    #[test]
    fn rate_decays_to_zero() {
        let mut m = Meter { buckets: [0; BUCKETS], last_tick: 0, first_ms: None };
        m.add_at(1_000_000, 0);
        assert_eq!(m.rate_at(10_000), 0);
    }

    #[test]
    fn jitter_stays_in_band() {
        for _ in 0..100 {
            let j = jitter(Duration::from_secs(1));
            assert!(j >= Duration::from_millis(800) && j < Duration::from_millis(1200));
        }
    }
}
