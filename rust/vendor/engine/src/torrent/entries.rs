//! Torrent entries in the download list: adding them, naming them, removing their files.

use super::{metainfo_path, parse_magnet, parse_torrent, TorrentLive, TorrentMeta};
use crate::download::naming;
use crate::limit::Tuning;
use crate::lock;
use crate::state::{Entry, Shared};
use crate::store::write_atomic;
use crate::types::{DownloadId, DownloadState, Source};
use anyhow::{bail, Context};
use std::net::SocketAddr;
use std::path::{Path, PathBuf};
use std::str::FromStr;
use std::sync::{Arc, Mutex};

/// What a torrent run needs from its entry.
pub(crate) struct TorrentJob {
    /// The magnet link, or the path the .torrent file was added from.
    pub url: String,
    /// Saved metainfo, once known.
    pub metainfo: Option<PathBuf>,
    /// Take the torrent out of the session and add it again (re-check, new limits).
    pub readd: bool,
    /// Peers that were connected last time, to dial first.
    pub peers: Vec<SocketAddr>,
    /// Bytes known to be done before this run.
    pub downloaded: u64,
    /// This torrent's own limits and connection settings.
    pub tuning: Arc<Tuning>,
}

impl Shared {
    /// Adds a magnet link (validated here, resolved when the download starts).
    pub(crate) fn add_magnet(self: &Arc<Self>, link: &str) -> anyhow::Result<DownloadId> {
        let link = link.trim();
        let (hash, name) = parse_magnet(link)?;
        let name = naming::sanitize(&name.unwrap_or_else(|| format!("Torrent {}", &hash[..8])));
        self.add_torrent_entry(link.to_string(), hash, name, None)
    }

    /// Adds a .torrent file; its metainfo is copied under data_dir so the original may go.
    pub(crate) fn add_torrent_file(self: &Arc<Self>, path: &Path) -> anyhow::Result<DownloadId> {
        let bytes = std::fs::read(path).with_context(|| format!("Cannot read {}", path.display()))?;
        let meta = parse_torrent(&bytes)?;
        let name = naming::sanitize(&meta.name);
        let shown = path.to_string_lossy().into_owned();
        self.add_torrent_entry(shown, meta.info_hash.clone(), name, Some((bytes, meta)))
    }

    fn add_torrent_entry(
        self: &Arc<Self>,
        url: String,
        hash: String,
        name: String,
        file: Option<(Vec<u8>, TorrentMeta)>,
    ) -> anyhow::Result<DownloadId> {
        let id = {
            let mut list = lock(&self.list);
            if list.entries.iter().any(|e| e.info_hash.as_deref() == Some(hash.as_str())) {
                bail!("This torrent is already in the download list");
            }
            let id = DownloadId(list.next_id);
            let path = self.config.download_dir.join(&name);
            let mut entry = Entry::new(id, url, name, path);
            entry.source = Source::Torrent;
            entry.info_hash = Some(hash);
            entry.resumable = true;
            if let Some((bytes, meta)) = file {
                let saved = metainfo_path(&self.config.data_dir, id.0);
                write_atomic(&saved, &bytes).context("Cannot save the torrent")?;
                entry.metainfo = Some(saved);
                entry.total = Some(meta.total);
                entry.kind = naming::file_kind(&meta.largest);
            }
            list.next_id += 1;
            list.entries.push(entry);
            id
        };
        self.pump();
        self.request_save();
        Ok(id)
    }

    /// What this run needs. Taking it uses up the entry's "add again" request.
    pub(crate) fn torrent_job(&self, id: DownloadId, gen: u64) -> Option<TorrentJob> {
        let mut list = lock(&self.list);
        let e = list.entries.iter_mut().find(|e| e.id == id && e.gen == gen)?;
        if e.state == DownloadState::Completed {
            return None;
        }
        // A run that was paused and resumed at once may still have its live stats attached:
        // take the peers and the progress from there, or they would be lost in the hand-over.
        let (peers, downloaded) = (e.current_peers(), e.current_downloaded());
        e.peers = peers.clone();
        Some(TorrentJob {
            url: e.url.clone(),
            metainfo: e.metainfo.clone(),
            readd: std::mem::take(&mut e.readd),
            peers,
            downloaded,
            tuning: e.tuning.clone(),
        })
    }

    /// Records the metainfo and, the first time, picks a final file or folder name no other
    /// file or download uses. Returns the target path.
    pub(crate) fn settle_torrent(
        &self,
        id: DownloadId,
        gen: u64,
        meta: &TorrentMeta,
        metainfo: &Path,
    ) -> Option<PathBuf> {
        let path = {
            let mut list = lock(&self.list);
            let idx = list.entries.iter().position(|e| e.id == id && e.gen == gen)?;
            if !list.entries[idx].name_decided {
                let name = naming::sanitize(&meta.name);
                let reserved: Vec<PathBuf> = list
                    .entries
                    .iter()
                    .filter(|e| e.id != id && e.name_decided && e.state != DownloadState::Completed)
                    .map(|e| e.path.clone())
                    .collect();
                let free = |p: &Path| naming::free_on_disk(p) && !reserved.iter().any(|r| r == p);
                let dir = &self.config.download_dir;
                let path = if meta.multi {
                    naming::unique_folder(dir, &name, free)
                } else {
                    naming::unique_path(dir, &name, free)
                };
                let e = &mut list.entries[idx];
                e.file_name = path.file_name().map(|n| n.to_string_lossy().into_owned()).unwrap_or(name);
                e.path = path;
                e.name_decided = true;
            }
            let e = &mut list.entries[idx];
            e.kind = naming::file_kind(&meta.largest);
            e.total = Some(meta.total);
            e.metainfo = Some(metainfo.to_path_buf());
            e.path.clone()
        };
        self.request_save();
        Some(path)
    }

    pub(crate) fn attach_torrent(&self, id: DownloadId, gen: u64, live: Arc<Mutex<TorrentLive>>) {
        let mut list = lock(&self.list);
        if let Some(e) = list.entries.iter_mut().find(|e| e.id == id && e.gen == gen) {
            e.tlive = Some(live);
        }
    }

    /// Combined download speed of running torrents.
    pub(crate) fn torrent_speed(&self) -> u64 {
        let list = lock(&self.list);
        list.entries
            .iter()
            .filter(|e| matches!(e.state, DownloadState::Downloading))
            .filter_map(|e| e.tlive.as_ref().map(|t| lock(t).down_bps))
            .sum()
    }
}

/// After a torrent entry was removed and its run has stopped: drops it from the session and
/// deletes its working folder (always) or its finished file or folder (`delete_file`).
pub(crate) async fn cleanup(shared: Arc<Shared>, removed: RemovedTorrent, delete_file: bool) {
    if let (Some(session), Some(hash)) = (shared.torrent_session.get(), removed.info_hash.as_deref()) {
        if let Ok(id) = librqbit_core::hash_id::Id20::from_str(hash) {
            let _ = session.delete(librqbit::api::TorrentIdOrHash::Hash(id), false).await;
        }
    }
    let _ = tokio::task::spawn_blocking(move || {
        if removed.decided && !removed.completed {
            let _ = std::fs::remove_dir_all(naming::part_path(&removed.path));
        }
        if delete_file && removed.completed {
            let _ = if removed.path.is_dir() {
                std::fs::remove_dir_all(&removed.path)
            } else {
                std::fs::remove_file(&removed.path)
            };
        }
        if let Some(m) = removed.metainfo {
            let _ = std::fs::remove_file(m);
        }
    })
    .await;
}

/// What cleanup needs from a removed torrent entry.
pub(crate) struct RemovedTorrent {
    pub info_hash: Option<String>,
    pub path: PathBuf,
    pub metainfo: Option<PathBuf>,
    pub decided: bool,
    pub completed: bool,
}
