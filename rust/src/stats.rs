//! Copied from the desktop app (integration crates/app/src/stats.rs) so the phone's dashboard
//! shows the same numbers. Only `is_active` is local here.
//!
//! The numbers behind the dashboard. The app's poll feeds every snapshot of
//! the download list in here; out come a second-by-second speed history and
//! hourly totals, which are kept in a small text file so that "today" still
//! means today after a restart. Pure logic: time is always passed in.

use std::collections::{BTreeMap, HashMap, HashSet, VecDeque};
use std::path::PathBuf;
use std::time::{Duration, Instant};

use rustium_engine::{DownloadId, DownloadSnapshot, DownloadState, Source};

/// Seconds of speed history kept for the live charts.
pub const HISTORY: usize = 600;
/// Hourly totals older than this are dropped.
const KEEP_HOURS: i64 = 24 * 31;
/// A running download that received nothing for this long counts as stalled.
const STALL: Duration = Duration::from_secs(15);
/// Between samples further apart than this (the laptop slept), the gap is not counted.
const LONGEST_STEP: Duration = Duration::from_secs(2);
const SAVE_EVERY: Duration = Duration::from_secs(30);

/// What happened during one hour, or any longer stretch when added up.
#[derive(Clone, Copy, Default, Debug, PartialEq)]
pub struct Totals {
    pub down: u64,
    pub up: u64,
    /// The part of `down` that came from torrents.
    pub torrent_down: u64,
    pub peak_bps: u64,
    /// Time during which data was arriving.
    pub moving_ms: u64,
    /// Upper bound on the time splitting saved; see [`Stats::sample`].
    pub saved_ms: u64,
}

impl Totals {
    fn add(&mut self, o: &Totals) {
        self.down += o.down;
        self.up += o.up;
        self.torrent_down += o.torrent_down;
        self.peak_bps = self.peak_bps.max(o.peak_bps);
        self.moving_ms += o.moving_ms;
        self.saved_ms += o.saved_ms;
    }

    /// Average speed while data was arriving.
    pub fn average_bps(&self) -> u64 {
        if self.moving_ms < 1000 { 0 } else { (self.down as f64 * 1000.0 / self.moving_ms as f64) as u64 }
    }

    /// Torrent bytes given back for each one received.
    pub fn ratio(&self) -> Option<f64> {
        (self.torrent_down > 0).then(|| self.up as f64 / self.torrent_down as f64)
    }
}

/// Progress of everything in the current batch of downloads.
#[derive(Clone, Copy, Default, Debug, PartialEq)]
pub struct Overall {
    pub done: u64,
    pub total: u64,
    /// Running and waiting downloads together.
    pub active: usize,
    pub waiting: usize,
    pub finished: usize,
    pub speed_bps: u64,
}

impl Overall {
    pub fn fraction(&self) -> f32 {
        if self.total == 0 { 0.0 } else { (self.done as f64 / self.total as f64).min(1.0) as f32 }
    }

    pub fn eta_secs(&self) -> Option<u64> {
        let left = self.total.saturating_sub(self.done);
        (self.speed_bps > 0 && left > 0).then(|| left / self.speed_bps)
    }
}

/// What was last seen of one download.
struct Track {
    downloaded: u64,
    checking: bool,
    moved_at: Instant,
}

pub struct Stats {
    start: Instant,
    start_unix: u64,
    /// Seconds between local time and UTC.
    offset: i64,
    /// Keyed by local hours since 1970, so days start at the user's midnight
    /// even where the clock is half an hour off.
    hours: BTreeMap<i64, Totals>,
    /// Average download and upload speed of each past second, oldest first.
    history: VecDeque<[f32; 2]>,
    /// The second being averaged now, its sums and number of samples.
    second: u64,
    sums: ([f64; 2], u32),
    tracks: HashMap<DownloadId, Track>,
    /// Downloads since everything was last idle. Finished ones stay in, so
    /// overall progress doesn't fall back when one of several completes.
    batch: HashSet<DownloadId>,
    was_active: bool,
    last: Option<Instant>,
    file: Option<PathBuf>,
    unsaved: bool,
    saved_at: Instant,
}

impl Stats {
    /// `file`: where the hourly totals are kept. None: this session only.
    pub fn new(now: Instant, unix: u64, offset: i64, file: Option<PathBuf>) -> Self {
        let hours = file.as_ref().and_then(|f| std::fs::read_to_string(f).ok()).map(|t| parse(&t)).unwrap_or_default();
        Self {
            start: now,
            start_unix: unix,
            offset,
            hours,
            history: VecDeque::with_capacity(HISTORY),
            second: 0,
            sums: Default::default(),
            tracks: HashMap::new(),
            batch: HashSet::new(),
            was_active: false,
            last: None,
            file,
            unsaved: false,
            saved_at: now,
        }
    }

    /// Takes in one look at the download list and the combined speeds.
    pub fn sample(&mut self, now: Instant, unix: u64, downloads: &[DownloadSnapshot], down_bps: u64, up_bps: u64) {
        let dt = self.last.map(|l| now.duration_since(l)).filter(|dt| *dt <= LONGEST_STEP).unwrap_or_default();
        self.last = Some(now);
        self.record_speed(now.duration_since(self.start).as_secs(), down_bps, up_bps);

        let ms = dt.as_millis() as u64;
        let mut step = Totals {
            up: (up_bps as f64 * dt.as_secs_f64()) as u64,
            peak_bps: down_bps,
            moving_ms: if down_bps > 0 { ms } else { 0 },
            ..Default::default()
        };
        for d in downloads {
            let bytes = self.track(now, d);
            step.down += bytes;
            if d.source == Source::Torrent {
                step.torrent_down += bytes;
            } else if d.speed_bps > 0 && d.connections > 1 {
                // Against a single connection as fast as each of these: while
                // n of them run for a second, it would need n seconds. One
                // alone is often a little faster, so this is the most that
                // splitting can have saved.
                step.saved_ms += ms * (d.connections as u64 - 1);
            }
        }
        self.tracks.retain(|id, _| downloads.iter().any(|d| d.id == *id));
        self.follow_batch(downloads);

        if step != Totals::default() {
            let hour = self.local_hour(unix);
            self.hours.entry(hour).or_default().add(&step);
            self.hours.retain(|h, _| *h > hour - KEEP_HOURS);
            self.unsaved = true;
        }
        if self.unsaved && now.duration_since(self.saved_at) >= SAVE_EVERY {
            self.save();
            self.saved_at = now;
        }
    }

    /// New bytes of one download since the last look.
    fn track(&mut self, now: Instant, d: &DownloadSnapshot) -> u64 {
        let fresh = d.added_at >= self.start_unix;
        let t = self.tracks.entry(d.id).or_insert_with(|| Track {
            // What was there before this session isn't new data.
            downloaded: if fresh && !d.checking { 0 } else { d.downloaded },
            checking: d.checking,
            moved_at: now,
        });
        // Data found on disk by a check was not downloaded now either.
        let found_by_check = d.checking || t.checking;
        let bytes = if found_by_check { 0 } else { d.downloaded.saturating_sub(t.downloaded) };
        if d.downloaded != t.downloaded || found_by_check || d.state != DownloadState::Downloading {
            t.moved_at = now;
        }
        (t.downloaded, t.checking) = (d.downloaded, d.checking);
        bytes
    }

    fn follow_batch(&mut self, downloads: &[DownloadSnapshot]) {
        let active = downloads.iter().any(|d| is_active(&d.state));
        if active && !self.was_active {
            self.batch.clear();
        }
        self.was_active = active;
        self.batch.extend(downloads.iter().filter(|d| is_active(&d.state)).map(|d| d.id));
        self.batch.retain(|id| downloads.iter().any(|d| d.id == *id));
    }

    fn record_speed(&mut self, second: u64, down: u64, up: u64) {
        if second != self.second {
            let (sum, n) = std::mem::take(&mut self.sums);
            let n = n.max(1) as f64;
            self.push([(sum[0] / n) as f32, (sum[1] / n) as f32]);
            // Seconds nobody looked at (the laptop slept) count as quiet.
            for _ in 0..(second - self.second - 1).min(HISTORY as u64) {
                self.push([0.0, 0.0]);
            }
            self.second = second;
        }
        self.sums.0[0] += down as f64;
        self.sums.0[1] += up as f64;
        self.sums.1 += 1;
    }

    fn push(&mut self, speeds: [f32; 2]) {
        if self.history.len() == HISTORY {
            self.history.pop_front();
        }
        self.history.push_back(speeds);
    }

    /// The last `n` whole seconds as (second number, [down, up]), oldest
    /// first. Seconds before the app started read as zero.
    pub fn speeds(&self, n: usize) -> Vec<(i64, [f32; 2])> {
        let end = self.second as i64;
        let first = end - self.history.len() as i64;
        (end - n as i64..end)
            .map(|s| (s, if s < first { [0.0, 0.0] } else { self.history[(s - first) as usize] }))
            .collect()
    }

    /// Seconds since the app started, on the same scale as [`Self::speeds`].
    pub fn clock(&self, now: Instant) -> f64 {
        now.duration_since(self.start).as_secs_f64()
    }

    fn local_hour(&self, unix: u64) -> i64 {
        (unix as i64 + self.offset).div_euclid(3600)
    }

    /// Days since 1970 in local time.
    pub fn local_day(&self, unix: u64) -> i64 {
        (unix as i64 + self.offset).div_euclid(86_400)
    }

    /// The last `n` hours up to the running one, oldest first, each with its
    /// hour on the user's clock (0 to 23).
    pub fn last_hours(&self, unix: u64, n: i64) -> Vec<(i64, Totals)> {
        let now = self.local_hour(unix);
        (now - n + 1..=now).map(|h| (h.rem_euclid(24), self.hours.get(&h).copied().unwrap_or_default())).collect()
    }

    /// The last `n` local days up to today, oldest first.
    pub fn last_days(&self, unix: u64, n: i64) -> Vec<(i64, Totals)> {
        let today = self.local_day(unix);
        (today - n + 1..=today).map(|d| (d, self.day(d))).collect()
    }

    /// Bytes downloaded in each hour of one local day.
    pub fn hours_of(&self, day: i64) -> [u64; 24] {
        std::array::from_fn(|h| self.hours.get(&(day * 24 + h as i64)).map_or(0, |t| t.down))
    }

    /// Everything that happened on one local day.
    pub fn day(&self, day: i64) -> Totals {
        let mut sum = Totals::default();
        self.hours.range(day * 24..(day + 1) * 24).for_each(|(_, h)| sum.add(h));
        sum
    }

    pub fn overall(&self, downloads: &[DownloadSnapshot]) -> Overall {
        let mut o = Overall::default();
        for d in downloads.iter().filter(|d| self.batch.contains(&d.id)) {
            let finished = d.state == DownloadState::Completed;
            if !finished && !is_active(&d.state) {
                continue;
            }
            if finished {
                o.finished += 1;
            } else {
                o.active += 1;
                o.waiting += usize::from(d.state == DownloadState::Queued);
                o.speed_bps += d.speed_bps;
            }
            // Until its size is known, a download can't count towards progress.
            if let Some(total) = d.total.or(finished.then_some(d.downloaded)) {
                o.done += if finished { total } else { d.downloaded.min(total) };
                o.total += total;
            }
        }
        o
    }

    /// Running downloads that stopped receiving anything.
    pub fn stalled(&self, now: Instant) -> usize {
        self.tracks.values().filter(|t| now.duration_since(t.moved_at) >= STALL).count()
    }

    pub fn save(&mut self) {
        let Some(file) = &self.file else { return };
        if !self.unsaved {
            return;
        }
        // Written beside the old file and swapped in, so a crash can't leave half of it.
        let part = file.with_extension("part");
        if std::fs::write(&part, print(&self.hours)).and_then(|()| std::fs::rename(&part, file)).is_ok() {
            self.unsaved = false;
        }
    }
}

impl Drop for Stats {
    fn drop(&mut self) {
        self.save();
    }
}

/// Queued, connecting or downloading (the desktop's `app::is_active`).
pub fn is_active(state: &DownloadState) -> bool {
    matches!(state, DownloadState::Queued | DownloadState::Connecting | DownloadState::Downloading)
}

/// One line per hour: the hour, then each total.
fn print(hours: &BTreeMap<i64, Totals>) -> String {
    hours
        .iter()
        .map(|(h, t)| {
            format!("{h} {} {} {} {} {} {}\n", t.down, t.up, t.torrent_down, t.peak_bps, t.moving_ms, t.saved_ms)
        })
        .collect()
}

/// Lines that don't read as an hour are skipped.
fn parse(text: &str) -> BTreeMap<i64, Totals> {
    text.lines()
        .filter_map(|line| {
            let mut n = line.split_whitespace();
            let hour = n.next()?.parse().ok()?;
            let mut next = || n.next()?.parse::<u64>().ok();
            Some((
                hour,
                Totals {
                    down: next()?,
                    up: next()?,
                    torrent_down: next()?,
                    peak_bps: next()?,
                    moving_ms: next()?,
                    saved_ms: next()?,
                },
            ))
        })
        .collect()
}

#[cfg(test)]
#[path = "stats_tests.rs"]
pub(crate) mod tests;
