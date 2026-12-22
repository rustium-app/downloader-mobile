//! The dashboard's numbers, worked out by the same code as the desktop app (`crate::stats`) so
//! both show the same thing, on Android and on the iPhone. Hourly totals are kept in
//! `<data>/dash-hours.txt`, on the phone only.

use flutter_rust_bridge::frb;

/// What happened in an hour, a day or a week.
#[derive(Debug, Clone, Default)]
pub struct DashTotals {
    pub down: i64,
    pub up: i64,
    pub torrent_down: i64,
    pub peak_bps: i64,
    pub moving_ms: i64,
    pub saved_ms: i64,
    pub average_bps: i64,
    /// Torrent bytes sent per byte received; None before any torrent.
    pub ratio: Option<f64>,
}

/// One bar of a chart: its label number (hour of the day 0 to 23, or days since 1970) and totals.
#[derive(Debug, Clone)]
pub struct DashBar {
    pub at: i64,
    pub totals: DashTotals,
}

/// Downloads added on one day, by kind.
#[derive(Debug, Clone)]
pub struct DashAdded {
    /// Days since 1970, local time.
    pub day: i64,
    pub video: u32,
    pub music: u32,
    pub document: u32,
    pub archive: u32,
    pub program: u32,
    pub image: u32,
    pub rest: u32,
    pub torrent: u32,
}

/// Bytes from one site or one network.
#[derive(Debug, Clone)]
pub struct DashShare {
    pub name: String,
    pub bytes: i64,
}

#[derive(Debug, Clone, Default)]
pub struct Dash {
    // Progress of the current batch.
    pub done: i64,
    pub total: i64,
    pub active: u32,
    pub waiting: u32,
    pub finished: u32,
    pub speed_bps: i64,
    pub fraction: f32,
    pub eta_secs: Option<i64>,
    pub stalled: u32,
    /// Download and upload speed of each of the last 600 seconds, oldest first.
    pub down_history: Vec<f32>,
    pub up_history: Vec<f32>,
    pub today: DashTotals,
    pub week: DashTotals,
    /// Days of the last 7 that moved data.
    pub week_days_used: u32,
    pub last_24_hours: Vec<DashBar>,
    pub last_7_days: Vec<DashBar>,
    /// Bytes in each hour (0 to 23) of each of the last 7 days, oldest day first.
    pub heat: Vec<Vec<i64>>,
    pub added: Vec<DashAdded>,
    pub added_today: u32,
    pub connections: u32,
    pub peers: u32,
    pub torrents_running: u32,
    pub finished_all: u32,
    pub failed: u32,
    pub downloaded_all: i64,
    pub left_all: i64,
    pub sites: Vec<DashShare>,
    pub networks: Vec<DashShare>,
    pub biggest: Vec<DashShare>,
}

/// A download the engine does not run, for the dashboard: on the iPhone every download (iOS
/// runs them), on Android the video-site ones.
#[derive(Debug, Clone)]
pub struct DashJob {
    /// The app's own key for it; stays the same while the download lasts.
    pub key: String,
    pub name: String,
    pub url: String,
    /// video, music, document, archive, program, image or other.
    pub kind: String,
    /// queued, connecting, downloading, paused, done or failed.
    pub state: String,
    pub total: Option<i64>,
    pub done: i64,
    pub speed: i64,
    /// Unix seconds.
    pub added_at: i64,
}

/// Starts keeping the dashboard's history. `offset_secs`: the phone's time zone offset.
#[frb(sync)]
pub fn dash_start(data_dir: String, offset_secs: i64) {
    crate::dash_imp::start(data_dir, offset_secs);
}

/// The downloads the engine does not run, as they are now; call before `dash_sample`.
#[frb(sync)]
pub fn dash_jobs(jobs: Vec<DashJob>) {
    crate::dash_imp::set_jobs(jobs);
}

/// Takes in one look at the downloads; call about once a second.
#[frb(sync)]
pub fn dash_sample() {
    crate::dash_imp::sample();
}

/// Everything the dashboard shows.
#[frb(sync)]
pub fn dash() -> Dash {
    crate::dash_imp::dash()
}
