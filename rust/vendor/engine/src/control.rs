//! Controls beyond pause and resume: Force start, re-check, reconnect, speed limits and the
//! number of connections.

use crate::limit::{split, torrent_bps};
use crate::lock;
use crate::state::{Entry, Run, Shared};
use crate::types::{DownloadId, DownloadState, Source, SpeedLimits};
use std::sync::atomic::Ordering;
use std::sync::Arc;

/// Stops an entry's run, if it has one, and queues it to start again at once.
fn restart(e: &mut Entry) {
    if let Some(Run { cancel, join }) = e.run.take() {
        cancel.cancel();
        e.last_join = Some(join);
    }
    e.state = DownloadState::Queued;
}

fn is_running(e: &Entry) -> bool {
    matches!(e.state, DownloadState::Connecting | DownloadState::Downloading)
}

impl Shared {
    fn with_entry(self: &Arc<Self>, id: DownloadId, f: impl FnOnce(&mut Entry)) {
        {
            let mut list = lock(&self.list);
            if let Some(e) = list.entries.iter_mut().find(|e| e.id == id) {
                f(e);
            }
        }
        self.pump();
        self.request_save();
    }

    /// Starts a download now, whatever the queue limit says. One that is already running
    /// keeps running and stops counting towards the limit, so another may start.
    pub(crate) fn force_start(self: &Arc<Self>, id: DownloadId) {
        self.with_entry(id, |e| {
            if e.state == DownloadState::Completed {
                return;
            }
            e.forced = true;
            if !is_running(e) {
                e.state = DownloadState::Queued;
            }
        });
    }

    /// Torrents: announces again and dials the peers it knew, for one that sits with nobody
    /// connected. A paused torrent does so when it next starts.
    pub(crate) fn reconnect(self: &Arc<Self>, id: DownloadId) {
        self.recheck(id);
    }

    /// Torrents: verifies the data on disk again, then carries on from what is really there.
    /// A paused torrent stays paused and re-checks when it next starts. (Adding a torrent to
    /// BitTorrent again does both this and `reconnect`.)
    pub(crate) fn recheck(self: &Arc<Self>, id: DownloadId) {
        self.with_entry(id, |e| {
            if e.source != Source::Torrent || e.state == DownloadState::Completed {
                return;
            }
            e.readd = true;
            if is_running(e) {
                restart(e);
            }
        });
    }

    /// Sets one download's own limits, bytes per second (0: none). A running torrent
    /// reconnects to apply them; a web download follows at once.
    pub(crate) fn set_limits(self: &Arc<Self>, id: DownloadId, limits: SpeedLimits) {
        self.with_entry(id, |e| {
            let changed = e.tuning.down.get() != limits.down_bps || e.tuning.up() != limits.up_bps;
            if !changed {
                return;
            }
            e.tuning.down.set(limits.down_bps);
            e.tuning.up_bps.store(limits.up_bps, Ordering::Relaxed);
            if e.source == Source::Torrent && e.state != DownloadState::Completed {
                e.readd = true;
                if is_running(e) {
                    restart(e);
                }
            }
        });
    }

    /// Sets how many connections one web download uses: 2, 4, 6 or 8, or None for the
    /// default. A running download adjusts within a second.
    pub(crate) fn set_connections(self: &Arc<Self>, id: DownloadId, connections: Option<u8>) {
        // Phones: any count from 1 to 16 (the wheel), 0 for automatic.
        let n = connections.filter(|n| (1..=16).contains(n)).unwrap_or(0);
        self.with_entry(id, |e| e.tuning.conns.store(n, Ordering::Relaxed));
    }

    pub(crate) fn global_limits(&self) -> SpeedLimits {
        SpeedLimits {
            down_bps: self.global_down.load(Ordering::Relaxed),
            up_bps: self.global_up.load(Ordering::Relaxed),
        }
    }

    pub(crate) fn set_global_limits(&self, limits: SpeedLimits) {
        self.global_down.store(limits.down_bps, Ordering::Relaxed);
        self.global_up.store(limits.up_bps, Ordering::Relaxed);
        self.rebalance_limits();
        self.request_save();
    }

    /// Shares the overall download limit between running web downloads and torrents, and
    /// hands the torrents' part and the upload limit to BitTorrent.
    pub(crate) fn rebalance_limits(&self) {
        let limits = self.global_limits();
        let (web, torrents) = {
            let list = lock(&self.list);
            let running = |s: Source| list.entries.iter().filter(|e| e.run.is_some() && e.source == s).count();
            (running(Source::Http), running(Source::Torrent))
        };
        let (web_share, torrent_share) = split(limits.down_bps, web, torrents);
        if self.web_limit.get() != web_share {
            self.web_limit.set(web_share);
        }
        if let Some(session) = self.torrent_session.get() {
            session.ratelimits.set_download_bps(torrent_bps(torrent_share));
            session.ratelimits.set_upload_bps(torrent_bps(limits.up_bps));
        }
    }

    /// Combined upload speed of running torrents.
    pub(crate) fn torrent_upload_speed(&self) -> u64 {
        let list = lock(&self.list);
        list.entries
            .iter()
            .filter(|e| matches!(e.state, DownloadState::Downloading))
            .filter_map(|e| e.tlive.as_ref().map(|t| lock(t).up_bps))
            .sum()
    }
}
