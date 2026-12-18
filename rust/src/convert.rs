//! Engine types to the plain records the screens get.

use crate::api::engine::*;
use rustium_engine::{DownloadSnapshot, DownloadState, Engine, FileKind, NetworkKind, Source};

pub(crate) fn kind(k: FileKind) -> &'static str {
    match k {
        FileKind::Video => "video",
        FileKind::Music => "music",
        FileKind::Document => "document",
        FileKind::Archive => "archive",
        FileKind::Program => "program",
        FileKind::Image => "image",
        FileKind::Other => "other",
    }
}

pub(crate) fn state(s: &DownloadSnapshot) -> (&'static str, Option<String>) {
    match &s.state {
        DownloadState::Queued => ("queued", None),
        DownloadState::Connecting => ("connecting", None),
        DownloadState::Downloading if s.checking => ("checking", None),
        DownloadState::Downloading => ("downloading", None),
        DownloadState::Paused => ("paused", None),
        DownloadState::Completed => ("done", None),
        DownloadState::Failed(why) => ("failed", Some(why.clone())),
    }
}

pub(crate) fn item(s: DownloadSnapshot) -> Item {
    let (state, error) = state(&s);
    Item {
        id: s.id.0 as i64,
        url: s.url.clone(),
        name: s.file_name.clone(),
        path: s.path.to_string_lossy().into_owned(),
        kind: kind(s.kind).into(),
        source: match s.source {
            Source::Http => "web".into(),
            Source::Torrent => "torrent".into(),
        },
        state: state.into(),
        error,
        total: s.total.map(|t| t as i64),
        done: s.downloaded as i64,
        speed: s.speed_bps as i64,
        upload: s.upload_bps as i64,
        eta: s.eta_secs.map(|t| t as i64),
        connections: s.connections,
        peers: s.peers,
        resumable: s.resumable,
        added_at: s.added_at as i64,
        forced: s.forced,
        connections_limit: s.connections_limit.map(u32::from),
        down_limit: s.down_limit_bps as i64,
        up_limit: s.up_limit_bps as i64,
        shares: s
            .per_network
            .iter()
            .map(|n| Share { network: n.network.0.clone(), bytes: n.bytes as i64, speed: n.speed_bps as i64 })
            .collect(),
    }
}

pub(crate) fn net(n: rustium_engine::NetworkInfo) -> Net {
    Net {
        id: n.id.0,
        name: n.name,
        kind: match n.kind {
            NetworkKind::WiFi => "wifi",
            NetworkKind::Ethernet => "ethernet",
            NetworkKind::Phone => "phone",
            NetworkKind::Other => "other",
        }
        .into(),
        enabled: n.enabled,
        speed: n.speed_bps as i64,
    }
}

pub(crate) fn totals(e: &Engine) -> Totals {
    let list = e.snapshot();
    let mut t = Totals {
        down: e.total_speed_bps() as i64,
        up: e.total_upload_bps() as i64,
        active: 0,
        queued: 0,
        paused: 0,
        done: 0,
        failed: 0,
        left: 0,
        progress: 0.0,
    };
    let (mut have, mut all) = (0u64, 0u64);
    for s in &list {
        match s.state {
            DownloadState::Queued => t.queued += 1,
            DownloadState::Connecting | DownloadState::Downloading => t.active += 1,
            DownloadState::Paused => t.paused += 1,
            DownloadState::Completed => t.done += 1,
            DownloadState::Failed(_) => t.failed += 1,
        }
        if s.state != DownloadState::Completed {
            if let Some(total) = s.total {
                have += s.downloaded.min(total);
                all += total;
            }
        }
    }
    t.left = all.saturating_sub(have) as i64;
    t.progress = if all == 0 { 0.0 } else { have as f64 / all as f64 };
    t
}

pub(crate) fn details(d: rustium_engine::DownloadDetails) -> Details {
    Details {
        cells: d.map.iter().map(|c| Cell { done: c.done, active: c.active, stalled: c.stalled }).collect(),
        host: d.host,
        uploaded: d.uploaded as i64,
        seeds: d.seeds,
        peers: d.peers,
        known_peers: d.known_peers,
        pieces: d.pieces,
        piece_size: d.piece_size.map(|p| p as i64),
        trackers: d.trackers,
        files: d
            .files
            .into_iter()
            .map(|f| TorrentFile { name: f.name, size: f.size as i64, done: f.done as i64 })
            .collect(),
        info_hash: d.info_hash,
        magnet: d.magnet,
        connections: d
            .connections
            .into_iter()
            .map(|c| Conn {
                number: c.number,
                network: c.network.0,
                bytes: c.bytes as i64,
                speed: c.speed_bps as i64,
                open: c.open,
            })
            .collect(),
        peer_flow: d
            .peer_flow
            .into_iter()
            .map(|p| Peer { addr: p.addr, client: p.client, down: p.down_bps as i64, up: p.up_bps as i64 })
            .collect(),
    }
}
