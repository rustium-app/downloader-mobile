//! The work behind api/dash.rs, kept outside `api` so the bridge generator does not touch it.
use crate::api::dash::*;
use crate::stats::{Stats, Totals};
use std::sync::Mutex;
use std::time::{Instant, SystemTime, UNIX_EPOCH};
use crate::snap::{DownloadSnapshot, DownloadState, FileKind, Source};

static STATS: Mutex<Option<Stats>> = Mutex::new(None);
/// Downloads the engine does not run: the iPhone's own, and video sites on Android.
/// Each with the app's key for it.
static OTHERS: Mutex<Vec<(String, DownloadSnapshot)>> = Mutex::new(Vec::new());

pub fn set_jobs(jobs: Vec<DashJob>) {
    if let Ok(mut o) = OTHERS.lock() {
        *o = jobs.iter().map(|j| (j.key.clone(), crate::snap::from_job(j))).collect();
    }
}

/// Every download with the app's key for it ("e12" for the engine's twelfth): the engine's,
/// then the others.
pub fn keyed() -> Vec<(String, DownloadSnapshot)> {
    #[cfg(not(target_os = "ios"))]
    let mut v: Vec<(String, DownloadSnapshot)> =
        crate::backend::try_engine().map(|e| e.snapshot()).unwrap_or_default().into_iter().map(|d| (format!("e{}", d.id.0), d)).collect();
    #[cfg(target_os = "ios")]
    let mut v = Vec::new();
    if let Ok(o) = OTHERS.lock() {
        v.extend(o.iter().cloned());
    }
    v
}

fn list() -> Vec<DownloadSnapshot> {
    keyed().into_iter().map(|(_, d)| d).collect()
}

/// Network ids and names, to name each network's share.
fn network_names() -> Vec<(String, String)> {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        return e.networks().into_iter().map(|n| (n.id.0, n.name)).collect();
    }
    Vec::new()
}

fn unix() -> u64 {
    SystemTime::now().duration_since(UNIX_EPOCH).map(|d| d.as_secs()).unwrap_or(0)
}

pub fn start(data_dir: String, offset_secs: i64) {
    let file = std::path::Path::new(&data_dir).join("dash-hours.txt");
    if let Ok(mut s) = STATS.lock() {
        if s.is_none() {
            *s = Some(Stats::new(Instant::now(), unix(), offset_secs, Some(file)));
        }
    }
}

pub fn sample() {
    let list = list();
    let (down, up) = list.iter().fold((0u64, 0u64), |(d, u), x| (d + x.speed_bps, u + x.upload_bps));
    if let Ok(mut s) = STATS.lock() {
        if let Some(s) = s.as_mut() {
            s.sample(Instant::now(), unix(), &list, down, up);
            s.save();
        }
    }
}

fn totals(t: &Totals) -> DashTotals {
    DashTotals {
        down: t.down as i64,
        up: t.up as i64,
        torrent_down: t.torrent_down as i64,
        peak_bps: t.peak_bps as i64,
        moving_ms: t.moving_ms as i64,
        saved_ms: t.saved_ms as i64,
        average_bps: t.average_bps() as i64,
        ratio: t.ratio(),
    }
}

fn host(url: &str) -> Option<String> {
    let rest = url.split_once("://")?.1;
    let host = rest.split(['/', '?', '#']).next()?.rsplit('@').next()?;
    let host = host.split(':').next()?.trim_start_matches("www.");
    (!host.is_empty()).then(|| host.to_string())
}

pub fn dash() -> Dash {
    let list = list();
    let nets = network_names();
    let guard = STATS.lock();
    let Ok(guard) = guard else { return Dash::default() };
    let Some(s) = guard.as_ref() else { return Dash::default() };
    let now = unix();
    let o = s.overall(&list);
    let speeds = s.speeds(crate::stats::HISTORY);
    let today_day = s.local_day(now);
    let days = s.last_days(now, 7);
    let mut week = Totals::default();
    let mut used = 0;
    for (_, t) in &days {
        week.down += t.down;
        week.up += t.up;
        week.torrent_down += t.torrent_down;
        week.peak_bps = week.peak_bps.max(t.peak_bps);
        week.moving_ms += t.moving_ms;
        week.saved_ms += t.saved_ms;
        used += u32::from(t.down > 0);
    }
    let mut added: Vec<DashAdded> = (today_day - 6..=today_day)
        .map(|day| DashAdded { day, video: 0, music: 0, document: 0, archive: 0, program: 0, image: 0, rest: 0, torrent: 0 })
        .collect();
    let mut sites: std::collections::HashMap<String, u64> = Default::default();
    let mut by_net: std::collections::HashMap<String, u64> = Default::default();
    let mut d = Dash::default();
    for x in &list {
        let day = s.local_day(x.added_at);
        if let Some(a) = added.iter_mut().find(|a| a.day == day) {
            if x.source == Source::Torrent {
                a.torrent += 1;
            } else {
                match x.kind {
                    FileKind::Video => a.video += 1,
                    FileKind::Music => a.music += 1,
                    FileKind::Document => a.document += 1,
                    FileKind::Archive => a.archive += 1,
                    FileKind::Program => a.program += 1,
                    FileKind::Image => a.image += 1,
                    _ => a.rest += 1,
                }
            }
        }
        d.added_today += u32::from(day == today_day);
        let running = matches!(x.state, DownloadState::Downloading | DownloadState::Connecting);
        if running {
            d.connections += x.connections as u32;
            if x.source == Source::Torrent {
                d.peers += x.peers as u32;
                d.torrents_running += 1;
            }
        }
        match &x.state {
            DownloadState::Completed => d.finished_all += 1,
            DownloadState::Failed(_) => d.failed += 1,
            _ => {}
        }
        d.downloaded_all += x.downloaded as i64;
        if x.state != DownloadState::Completed {
            if let Some(t) = x.total {
                d.left_all += t.saturating_sub(x.downloaded) as i64;
            }
        }
        if x.source != Source::Torrent {
            if let Some(h) = host(&x.url) {
                *sites.entry(h).or_default() += x.downloaded;
            }
        }
        for share in &x.per_network {
            let name = nets.iter().find(|(id, _)| *id == share.network.0).map(|(_, name)| name.clone()).unwrap_or_else(|| "Phone".into());
            *by_net.entry(name).or_default() += share.bytes;
        }
    }
    let top = |m: std::collections::HashMap<String, u64>, n: usize| {
        let mut v: Vec<DashShare> = m.into_iter().filter(|(_, b)| *b > 0).map(|(name, b)| DashShare { name, bytes: b as i64 }).collect();
        v.sort_by(|a, b| b.bytes.cmp(&a.bytes));
        v.truncate(n);
        v
    };
    let mut biggest: Vec<DashShare> = list
        .iter()
        .filter_map(|x| x.total.or(Some(x.downloaded)).map(|b| DashShare { name: x.file_name.clone(), bytes: b as i64 }))
        .collect();
    biggest.sort_by(|a, b| b.bytes.cmp(&a.bytes));
    biggest.truncate(3);
    d.done = o.done as i64;
    d.total = o.total as i64;
    d.active = o.active as u32;
    d.waiting = o.waiting as u32;
    d.finished = o.finished as u32;
    d.speed_bps = o.speed_bps as i64;
    d.fraction = o.fraction();
    d.eta_secs = o.eta_secs().map(|v| v as i64);
    d.stalled = s.stalled(Instant::now()) as u32;
    d.down_history = speeds.iter().map(|(_, v)| v[0]).collect();
    d.up_history = speeds.iter().map(|(_, v)| v[1]).collect();
    d.today = totals(&s.day(today_day));
    d.week = totals(&week);
    d.week_days_used = used;
    d.last_24_hours = s.last_hours(now, 24).iter().map(|(h, t)| DashBar { at: *h, totals: totals(t) }).collect();
    d.last_7_days = days.iter().map(|(day, t)| DashBar { at: *day, totals: totals(t) }).collect();
    d.heat = (today_day - 6..=today_day).map(|day| s.hours_of(day).iter().map(|v| *v as i64).collect()).collect();
    d.added = added;
    d.sites = top(sites, 5);
    d.networks = top(by_net, 4);
    d.biggest = biggest;
    d
}
