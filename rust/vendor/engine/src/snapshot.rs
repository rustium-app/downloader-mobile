//! The cheap per-tick copy of the download list that the UI renders.

use crate::lock;
use crate::state::{Entry, Shared};
use crate::types::{DownloadSnapshot, DownloadState};

impl Entry {
    fn snapshot(&self) -> DownloadSnapshot {
        let running = matches!(self.state, DownloadState::Connecting | DownloadState::Downloading);
        let (mut peers, mut upload_bps, mut checking) = (0, 0, false);
        let mut total = self.total.or_else(|| self.live.as_ref().and_then(|l| l.total));
        let (downloaded, mut speed, mut connections, per_network) = match (&self.tlive, &self.live) {
            (Some(t), _) => {
                let t = lock(t);
                (peers, upload_bps, checking) = (t.peers, t.up_bps, t.checking);
                if t.total > 0 {
                    total = Some(t.total);
                }
                (t.downloaded, t.down_bps, t.peers, Vec::new())
            }
            (None, Some(live)) => {
                let mut st = lock(&live.state);
                (st.downloaded(), st.meter.rate(), st.connections, st.shares())
            }
            (None, None) => (self.downloaded, 0, 0, self.shares.clone()),
        };
        if !running {
            (speed, connections, peers, upload_bps, checking) = (0, 0, 0, 0, false);
        }
        let eta_secs = match total {
            Some(t) if speed > 0 => Some(t.saturating_sub(downloaded) / speed),
            _ => None,
        };
        DownloadSnapshot {
            id: self.id,
            url: self.url.clone(),
            file_name: self.file_name.clone(),
            path: self.path.clone(),
            kind: self.kind,
            total,
            downloaded,
            speed_bps: speed,
            eta_secs,
            state: self.state.clone(),
            resumable: self.resumable,
            connections,
            per_network,
            added_at: self.added_at,
            source: self.source,
            peers,
            upload_bps,
            checking,
            forced: self.forced,
            down_limit_bps: self.tuning.down.get(),
            up_limit_bps: self.tuning.up(),
            connections_limit: self.tuning.connections(),
        }
    }
}

impl Shared {
    /// Newest first.
    pub(crate) fn snapshot(&self) -> Vec<DownloadSnapshot> {
        let list = lock(&self.list);
        list.entries.iter().rev().map(Entry::snapshot).collect()
    }
}
