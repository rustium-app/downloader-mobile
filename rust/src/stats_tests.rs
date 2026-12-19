//! Tests for the sampling behind the dashboard.

use super::*;
use rustium_engine::FileKind;

/// 17 December 2026, 10:00 UTC.
const T0: u64 = 1_797_501_600;
/// UTC+05:30, a zone half an hour off the whole hours.
const IST: i64 = 19_800;

pub(crate) fn snapshot(id: u64, state: DownloadState) -> DownloadSnapshot {
    DownloadSnapshot {
        id: DownloadId(id),
        url: "https://example.com/file.bin".into(),
        file_name: "file.bin".into(),
        path: "file.bin".into(),
        kind: FileKind::Other,
        total: None,
        downloaded: 0,
        speed_bps: 0,
        eta_secs: None,
        state,
        resumable: true,
        connections: 0,
        per_network: Vec::new(),
        added_at: 0,
        source: Source::Http,
        preview: None,
        peers: 0,
        upload_bps: 0,
        checking: false,
        forced: false,
        down_limit_bps: 0,
        up_limit_bps: 0,
        connections_limit: None,
    }
}

/// Feeds samples at 4 per second, as the app does.
struct Feed {
    stats: Stats,
    start: Instant,
    ticks: u32,
}

impl Feed {
    fn new() -> Self {
        let start = Instant::now();
        Self { stats: Stats::new(start, T0, IST, None), start, ticks: 0 }
    }

    fn now(&self) -> Instant {
        self.start + Duration::from_millis(250) * self.ticks
    }

    fn unix(&self) -> u64 {
        T0 + self.ticks as u64 / 4
    }

    fn tick(&mut self, downloads: &[DownloadSnapshot], down: u64, up: u64) {
        self.stats.sample(self.now(), self.unix(), downloads, down, up);
        self.ticks += 1;
    }

    fn today(&self) -> Totals {
        self.stats.day(self.stats.local_day(self.unix()))
    }
}

fn with(id: u64, state: DownloadState, downloaded: u64, total: u64) -> DownloadSnapshot {
    DownloadSnapshot { downloaded, total: Some(total), ..snapshot(id, state) }
}

#[test]
fn only_new_bytes_count() {
    let mut f = Feed::new();
    // Restored from an earlier session with 500 bytes on disk.
    f.tick(&[with(1, DownloadState::Paused, 500, 1000)], 0, 0);
    f.tick(&[with(1, DownloadState::Downloading, 500, 1000)], 0, 0);
    f.tick(&[with(1, DownloadState::Downloading, 620, 1000)], 100, 0);
    // Added during this session: everything it has is new.
    let fresh = DownloadSnapshot { added_at: T0 + 1, ..with(2, DownloadState::Completed, 80, 80) };
    f.tick(&[with(1, DownloadState::Downloading, 620, 1000), fresh], 100, 0);
    assert_eq!(f.today().down, 200);
}

#[test]
fn data_found_by_a_check_does_not_count() {
    let mut f = Feed::new();
    let torrent = |downloaded, checking| DownloadSnapshot {
        source: Source::Torrent,
        checking,
        ..with(1, DownloadState::Downloading, downloaded, 10_000)
    };
    f.tick(&[torrent(0, false)], 0, 0);
    f.tick(&[torrent(0, true)], 0, 0);
    f.tick(&[torrent(7000, false)], 0, 0);
    f.tick(&[torrent(7050, false)], 50, 0);
    assert_eq!((f.today().down, f.today().torrent_down), (50, 50));
}

#[test]
fn averages_peaks_uploads_and_ratio_add_up() {
    let mut f = Feed::new();
    let torrent = |downloaded| DownloadSnapshot {
        source: Source::Torrent,
        ..with(1, DownloadState::Downloading, downloaded, 1_000_000)
    };
    for i in 0..=40u64 {
        f.tick(&[torrent(i * 1000)], if i == 20 { 9000 } else { 4000 }, 2000);
    }
    let t = f.today();
    assert_eq!(t.down, 40_000);
    assert_eq!(t.moving_ms, 10_000);
    assert_eq!(t.average_bps(), 4000);
    assert_eq!(t.peak_bps, 9000);
    assert_eq!(t.up, 20_000);
    assert_eq!(t.ratio(), Some(0.5));
    assert_eq!(Totals::default().ratio(), None);
    assert_eq!(Totals::default().average_bps(), 0);
}

#[test]
fn splitting_saves_the_other_connections_time() {
    let mut f = Feed::new();
    let split = |n, speed| DownloadSnapshot {
        connections: n,
        speed_bps: speed,
        ..with(1, DownloadState::Downloading, 0, 1000)
    };
    for _ in 0..=4 {
        f.tick(&[split(4, 100)], 100, 0);
    }
    assert_eq!(f.today().saved_ms, 3000);
    // One connection, or nothing arriving, saves nothing.
    f.tick(&[split(1, 100)], 100, 0);
    f.tick(&[split(4, 0)], 0, 0);
    assert_eq!(f.today().saved_ms, 3000);
}

#[test]
fn speed_history_holds_one_average_per_second() {
    let mut f = Feed::new();
    for i in 0..8 {
        f.tick(&[], if i < 4 { 100 } else { (i - 3) * 100 }, 10);
    }
    f.tick(&[], 0, 0);
    let s = f.stats.speeds(3);
    assert_eq!(s, vec![(-1, [0.0, 0.0]), (0, [100.0, 10.0]), (1, [250.0, 10.0])]);
    // A long sleep leaves quiet seconds, not a stretched-out history.
    f.ticks += 40;
    f.tick(&[], 100, 0);
    assert_eq!(f.stats.speeds(2).iter().map(|(_, v)| v[0]).sum::<f32>(), 0.0);
    for _ in 0..HISTORY * 4 + 40 {
        f.tick(&[], 1, 0);
    }
    assert_eq!(f.stats.speeds(HISTORY).len(), HISTORY);
    assert!(f.stats.speeds(HISTORY).iter().all(|(_, v)| v[0] == 1.0));
}

#[test]
fn sleep_is_not_counted_as_downloading() {
    let mut f = Feed::new();
    f.tick(&[], 100, 100);
    f.ticks += 4 * 60;
    f.tick(&[], 100, 100);
    assert_eq!((f.today().moving_ms, f.today().up), (0, 0));
}

#[test]
fn overall_progress_keeps_what_finished_in_this_batch() {
    let mut f = Feed::new();
    let old = with(9, DownloadState::Completed, 5000, 5000);
    f.tick(&[old.clone(), with(1, DownloadState::Downloading, 900, 1000), with(2, DownloadState::Queued, 0, 1000)], 0, 0);
    let now = [old.clone(), with(1, DownloadState::Completed, 1000, 1000), with(2, DownloadState::Downloading, 200, 1000)];
    f.tick(&now, 0, 0);
    assert_eq!(f.stats.overall(&now).waiting, 0);
    let o = f.stats.overall(&now);
    assert_eq!((o.done, o.total, o.active, o.finished), (1200, 2000, 1, 1));
    assert_eq!(o.fraction(), 0.6);
    // All done: the batch stays full until something new starts.
    let done = [old.clone(), with(1, DownloadState::Completed, 1000, 1000), with(2, DownloadState::Completed, 1000, 1000)];
    f.tick(&done, 0, 0);
    assert_eq!(f.stats.overall(&done).fraction(), 1.0);
    let next = [old, done[1].clone(), done[2].clone(), with(3, DownloadState::Downloading, 100, 400)];
    f.tick(&next, 0, 0);
    let o = f.stats.overall(&next);
    assert_eq!((o.done, o.total, o.finished), (100, 400, 0));
}

#[test]
fn paused_and_unknown_sizes_stay_out_of_overall_progress() {
    let mut f = Feed::new();
    let mut list = vec![with(1, DownloadState::Downloading, 10, 100), with(2, DownloadState::Downloading, 50, 100)];
    list.push(DownloadSnapshot { downloaded: 70, ..snapshot(3, DownloadState::Downloading) });
    f.tick(&list, 0, 0);
    list[1].state = DownloadState::Paused;
    f.tick(&list, 0, 0);
    let o = f.stats.overall(&list);
    assert_eq!((o.done, o.total, o.active), (10, 100, 2));
    assert_eq!(Overall { speed_bps: 30, ..o }.eta_secs(), Some(3));
    assert_eq!(o.eta_secs(), None);
}

#[test]
fn downloads_that_stop_moving_are_stalled() {
    let mut f = Feed::new();
    let list = [with(1, DownloadState::Downloading, 10, 100), with(2, DownloadState::Paused, 10, 100)];
    for _ in 0..=60 {
        f.tick(&list, 0, 0);
    }
    assert_eq!(f.stats.stalled(f.now()), 1);
    f.tick(&[with(1, DownloadState::Downloading, 11, 100)], 0, 0);
    assert_eq!(f.stats.stalled(f.now()), 0);
}

#[test]
fn hours_follow_the_local_clock() {
    let mut f = Feed::new();
    f.tick(&[], 1000, 0);
    f.tick(&[], 1000, 0);
    // 10:00 UTC is 15:30 at UTC+05:30.
    let hours = f.stats.last_hours(T0, 24);
    assert_eq!((hours.len(), hours[0].0, hours[23].0), (24, 16, 15));
    assert_eq!(hours[23].1.moving_ms, 250);
    // 18:30 UTC is midnight there: the next day.
    let (day, midnight) = (f.stats.local_day(T0), T0 + 8 * 3600 + 1800);
    assert_eq!(f.stats.local_day(midnight - 1), day);
    assert_eq!(f.stats.local_day(midnight), day + 1);
    assert_eq!(f.stats.last_hours(midnight, 1)[0].0, 0);
    assert_eq!((f.stats.day(day).moving_ms, f.stats.day(day + 1).moving_ms), (250, 0));
    let week = f.stats.last_days(midnight, 7);
    assert_eq!((week.len(), week[5].0, week[6].0), (7, day, day + 1));
    assert_eq!(week.iter().map(|(_, t)| t.moving_ms).sum::<u64>(), 250);
}

#[test]
fn totals_survive_a_restart() {
    let dir = std::env::temp_dir().join(format!("rustium-stats-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let file = dir.join("stats.txt");
    let start = Instant::now();
    {
        let mut s = Stats::new(start, T0, 0, Some(file.clone()));
        s.sample(start, T0, &[with(1, DownloadState::Downloading, 0, 900)], 0, 0);
        s.sample(start + Duration::from_millis(500), T0, &[with(1, DownloadState::Downloading, 300, 900)], 600, 0);
    }
    let s = Stats::new(start, T0 + 60, 0, Some(file));
    let today = s.day(s.local_day(T0));
    assert_eq!((today.down, today.peak_bps, today.moving_ms), (300, 600, 500));
    let hours = s.hours_of(s.local_day(T0));
    assert_eq!((hours[10], hours.iter().sum::<u64>()), (300, 300));
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn damaged_lines_are_skipped() {
    let hours = parse("5 1 2 3 4 5 6\nnonsense\n6 1 2\n7 9 0 0 0 0 0\n");
    assert_eq!(hours.keys().copied().collect::<Vec<_>>(), vec![5, 7]);
    assert_eq!(parse(&print(&hours)), hours);
}
