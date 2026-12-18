//! Deeper facts about one download for a details panel: the chunk map, peers and trackers.
//! Built on request for one download at a time, so the per-tick snapshot stays cheap.

use crate::download::{naming, sidecar};
use crate::lock;
use crate::state::Shared;
use crate::torrent::{self, TorrentMeta};
use crate::types::{
    chunk_map, ChunkCell, DownloadDetails, DownloadId, DownloadState, Source, TorrentFile,
};
use std::path::PathBuf;
use std::time::{Duration, Instant};
use url::Url;

/// A connection that has received nothing for this long shows its slice as stalled.
const STALLED_AFTER: Duration = Duration::from_secs(5);

/// What has to be read from disk once the list lock is released.
enum Pending {
    None,
    /// A paused web download: its completed ranges are in the sidecar file.
    Sidecar { path: PathBuf, total: u64 },
    /// A torrent with no live stats yet: its content facts are in the saved metainfo.
    Metainfo(PathBuf),
}

impl Shared {
    pub(crate) fn details(&self, id: DownloadId) -> Option<DownloadDetails> {
        let mut d = DownloadDetails::default();
        let mut meta: Option<TorrentMeta> = None;
        let mut file_progress: Vec<u64> = Vec::new();
        let mut pending = Pending::None;
        let (state, source, url, total, name) = {
            let list = lock(&self.list);
            let e = list.entries.iter().find(|e| e.id == id)?;
            let running = matches!(e.state, DownloadState::Connecting | DownloadState::Downloading);
            match e.source {
                Source::Http => {
                    d.host = Url::parse(e.final_url.as_deref().unwrap_or(&e.url))
                        .ok()
                        .and_then(|u| u.host_str().map(str::to_string));
                    if let Some(live) = &e.live {
                        let mut st = lock(&live.state);
                        if let Some(t) = st.sched.total() {
                            let (writing, stuck) = if running {
                                (st.sched.cursors(), st.sched.stuck_cursors(Instant::now(), STALLED_AFTER))
                            } else {
                                (Vec::new(), Vec::new())
                            };
                            d.map = chunk_map(t, &st.sched.done_ranges(), &writing, &stuck);
                        }
                        d.connections = st.conn_flows();
                        if !running {
                            // Paused: the run is winding down; show its connections at rest.
                            d.connections.iter_mut().for_each(|c| (c.speed_bps, c.open) = (0, false));
                        }
                    } else {
                        d.connections = e.flow_conns.clone();
                        if e.resumable && e.name_decided && e.state != DownloadState::Completed {
                            if let Some(t) = e.total {
                                pending = Pending::Sidecar { path: naming::sidecar_path(&e.path), total: t };
                            }
                        }
                    }
                }
                Source::Torrent => {
                    d.info_hash = e.info_hash.clone();
                    if let Some(t) = &e.tlive {
                        let l = lock(t);
                        d.uploaded = l.uploaded;
                        if running {
                            (d.peers, d.seeds, d.known_peers) = (l.peers, l.seeds, l.known_peers);
                        }
                        d.map = l.map.clone();
                        meta = l.meta.clone();
                        file_progress = l.file_progress.clone();
                        d.peer_flow = l.peer_flow.clone();
                    } else {
                        d.peer_flow = e.flow_peers.clone();
                    }
                    if !running {
                        d.peer_flow.iter_mut().for_each(|p| (p.down_bps, p.up_bps) = (0, 0));
                    }
                    if meta.is_none() {
                        if let Some(p) = &e.metainfo {
                            pending = Pending::Metainfo(p.clone());
                        }
                    }
                    if !running {
                        d.map.iter_mut().for_each(|c| c.active = false);
                    }
                }
            }
            (e.state.clone(), e.source, e.url.clone(), e.total, e.file_name.clone())
        };

        match pending {
            Pending::Sidecar { path, total } => {
                if let Some(sc) = sidecar::load(&path) {
                    d.map = chunk_map(total, &sc.done, &[], &[]);
                }
            }
            Pending::Metainfo(path) => {
                meta = std::fs::read(&path).ok().and_then(|b| torrent::parse_torrent(&b).ok());
            }
            Pending::None => {}
        }

        let completed = state == DownloadState::Completed;
        if source == Source::Torrent {
            let mut trackers = meta.as_ref().map(|m| m.trackers.clone()).unwrap_or_default();
            if url.starts_with("magnet:") {
                for t in torrent::magnet_trackers(&url) {
                    if !trackers.contains(&t) {
                        trackers.push(t);
                    }
                }
            }
            d.trackers = trackers;
            d.magnet = match (&d.info_hash, url.starts_with("magnet:")) {
                (_, true) => Some(url.clone()),
                (Some(hash), false) => Some(torrent::magnet_link(hash, &name, &d.trackers)),
                (None, false) => None,
            };
            if let Some(m) = &meta {
                d.pieces = Some(m.pieces);
                d.piece_size = Some(m.piece_size);
                d.files = m
                    .files
                    .iter()
                    .enumerate()
                    .map(|(i, (name, size))| TorrentFile {
                        name: name.clone(),
                        size: *size,
                        done: if completed { *size } else { file_progress.get(i).copied().unwrap_or(0) },
                    })
                    .collect();
                if completed {
                    let cell = ChunkCell { done: 1.0, ..Default::default() };
                    d.map = vec![cell; m.pieces.clamp(1, crate::types::MAP_CELLS as u32) as usize];
                }
            }
        } else if completed {
            if let Some(t) = total.filter(|t| *t > 0) {
                d.map = chunk_map(t, &[(0, t)], &[], &[]);
            }
        }
        Some(d)
    }
}
