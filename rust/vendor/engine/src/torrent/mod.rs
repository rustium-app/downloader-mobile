//! BitTorrent downloads (magnet links and .torrent files) through librqbit, running on the
//! engine's own tokio runtime.
//!
//! Policy: no listening port and no UPnP (no router changes), DHT on, local service discovery
//! off, and a torrent is removed from the session the moment it completes, so it never seeds.
//! While downloading, peers on our outgoing connections may still download from us.

pub(crate) mod entries;
pub(crate) mod flow;
pub(crate) mod runner;

use crate::state::Shared;
use anyhow::{anyhow, Context};
use librqbit::dht::DhtPersistenceConfig;
use librqbit::{DhtSessionConfig, Session, SessionOptions};
use std::path::{Path, PathBuf};
use std::sync::atomic::Ordering;
use std::sync::Arc;

/// Folder under data_dir holding saved metainfo (`<id>.torrent`) and DHT state.
pub(crate) const DIR: &str = "torrents";

/// What a torrent download shows while it runs, refreshed from librqbit's stats.
#[derive(Debug, Clone, Default)]
pub(crate) struct TorrentLive {
    pub downloaded: u64,
    pub total: u64,
    pub down_bps: u64,
    pub up_bps: u64,
    pub peers: u32,
    /// Connected peers that have the whole torrent.
    pub seeds: u32,
    /// Peers heard of so far.
    pub known_peers: u32,
    pub uploaded: u64,
    /// Chunk map from the piece bitfield, refreshed on every poll and kept after a pause.
    pub map: Vec<crate::types::ChunkCell>,
    /// Bytes done per file, in metainfo order.
    pub file_progress: Vec<u64>,
    /// Content facts, set when the run starts.
    pub meta: Option<TorrentMeta>,
    /// The data on disk is being verified; downloading has not started (again) yet.
    pub checking: bool,
    /// Peers connected recently, newest first: remembered for the next start.
    pub known: Vec<std::net::SocketAddr>,
    /// Connected peers with what each sent and received, for the flow picture.
    pub peer_flow: Vec<crate::types::PeerFlow>,
}

/// Facts about a torrent's content, from its metainfo.
#[derive(Debug, Clone, Default)]
pub(crate) struct TorrentMeta {
    pub info_hash: String,
    pub name: String,
    pub total: u64,
    /// More than one file: downloaded as a folder named `name`.
    pub multi: bool,
    /// Name of the largest file, for FileKind.
    pub largest: String,
    /// Every file: path inside the torrent (folders joined with `/`) and size.
    pub files: Vec<(String, u64)>,
    /// Tracker addresses from `announce` and `announce-list`, without repeats.
    pub trackers: Vec<String>,
    pub pieces: u32,
    pub piece_size: u64,
}

/// Validates a magnet link; returns its v1 info hash (hex) and display name, if any.
pub(crate) fn parse_magnet(link: &str) -> anyhow::Result<(String, Option<String>)> {
    let magnet = librqbit::Magnet::parse(link).map_err(|e| anyhow!("Invalid magnet link: {e}"))?;
    let id = magnet
        .as_id20()
        .context("Invalid magnet link: it has no BitTorrent v1 info hash (urn:btih)")?;
    Ok((id.as_string(), magnet.name))
}

/// Reads a .torrent file's metainfo.
pub(crate) fn parse_torrent(bytes: &[u8]) -> anyhow::Result<TorrentMeta> {
    let parsed = librqbit::torrent_from_bytes(bytes).map_err(|e| anyhow!("Not a valid .torrent file: {e}"))?;
    let info_hash = parsed.info_hash.as_string();
    let info = parsed.info.data.validate().map_err(|e| anyhow!("Not a valid .torrent file: {e}"))?;
    let files: Vec<(PathBuf, u64)> =
        info.iter_file_details().map(|f| (f.filename.to_pathbuf(), f.len)).collect();
    let mut trackers: Vec<String> = Vec::new();
    let announces = parsed.announce.iter().chain(parsed.announce_list.iter().flatten());
    for t in announces.map(|b| String::from_utf8_lossy(b.as_ref()).trim().to_string()) {
        if !t.is_empty() && !trackers.contains(&t) {
            trackers.push(t);
        }
    }
    let lengths = info.lengths();
    let largest = files
        .iter()
        .max_by_key(|(_, len)| *len)
        .and_then(|(p, _)| p.file_name())
        .map(|n| n.to_string_lossy().into_owned())
        .unwrap_or_default();
    let name = info
        .name()
        .map(|n| n.into_owned())
        .filter(|n| !n.trim().is_empty())
        .unwrap_or_else(|| largest.clone());
    Ok(TorrentMeta {
        info_hash,
        name,
        total: files.iter().map(|(_, len)| len).sum(),
        multi: files.len() > 1,
        largest,
        files: files
            .iter()
            .map(|(p, len)| {
                let parts: Vec<String> =
                    p.components().map(|c| c.as_os_str().to_string_lossy().into_owned()).collect();
                (parts.join("/"), *len)
            })
            .collect(),
        trackers,
        pieces: lengths.total_pieces(),
        piece_size: u64::from(lengths.default_piece_length()),
    })
}

/// Tracker addresses in a magnet link (`tr=`), or none if it doesn't parse.
pub(crate) fn magnet_trackers(link: &str) -> Vec<String> {
    librqbit::Magnet::parse(link).map(|m| m.trackers).unwrap_or_default()
}

/// A magnet link for a torrent added from a .torrent file: its hash, name and trackers.
pub(crate) fn magnet_link(info_hash: &str, name: &str, trackers: &[String]) -> String {
    let enc = |s: &str| url::form_urlencoded::byte_serialize(s.as_bytes()).collect::<String>();
    let mut link = format!("magnet:?xt=urn:btih:{info_hash}&dn={}", enc(name));
    for t in trackers {
        link.push_str("&tr=");
        link.push_str(&enc(t));
    }
    link
}

/// Where a torrent's metainfo is kept once known, so restarts never wait for metadata again.
pub(crate) fn metainfo_path(data_dir: &Path, id: u64) -> PathBuf {
    data_dir.join(DIR).join(format!("{id}.torrent"))
}

/// The shared librqbit session, created on first use.
pub(crate) async fn session(shared: &Shared) -> anyhow::Result<Arc<Session>> {
    let session = shared
        .torrent_session
        .get_or_try_init(|| async {
            // reqwest (trackers over https) uses whichever rustls provider is installed: ring,
            // the same one the HTTP side uses. Already installed is fine.
            #[allow(deprecated)]
            let _ = rustls::crypto::ring::default_provider().install_default();
            let dir = shared.config.data_dir.join(DIR);
            tokio::fs::create_dir_all(&dir).await?;
            let dht = shared.torrent_dht.load(Ordering::Relaxed).then(|| DhtSessionConfig {
                bootstrap_addrs: None,
                port: None,
                persistence: Some(DhtPersistenceConfig {
                    dump_interval: None,
                    config_filename: Some(dir.join("dht.json")),
                }),
            });
            let opts = SessionOptions {
                dht,
                // No listener: no incoming connections and no UPnP port mapping.
                listen: None,
                persistence: None,
                disable_local_service_discovery: true,
                cancellation_token: Some(shared.shutdown.child_token()),
                ..Default::default()
            };
            Session::new_with_opts(shared.config.download_dir.clone(), opts)
                .await
                .context("Cannot start BitTorrent")
        })
        .await?;
    Ok(session.clone())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn magnets() {
        let ok = "magnet:?xt=urn:btih:c9e15763f722f23e98a29decdfae341b98d53056&dn=Some+Name";
        let (hash, name) = parse_magnet(ok).unwrap();
        assert_eq!(hash, "c9e15763f722f23e98a29decdfae341b98d53056");
        assert_eq!(name.as_deref(), Some("Some Name"));
        assert!(parse_magnet("magnet:?dn=nothing").is_err());
        assert!(parse_magnet("magnet:?xt=urn:btih:nothex").is_err());
        assert!(parse_magnet("magnet:?xt=urn:sha1:abc").is_err());
    }

    #[test]
    fn magnet_links_round_trip() {
        let hash = "c9e15763f722f23e98a29decdfae341b98d53056";
        let link = magnet_link(hash, "Some Name.iso", &["udp://tracker.example.org:1337/announce".into()]);
        let (parsed_hash, name) = parse_magnet(&link).unwrap();
        assert_eq!(parsed_hash, hash);
        assert_eq!(name.as_deref(), Some("Some Name.iso"));
        assert_eq!(magnet_trackers(&link), vec!["udp://tracker.example.org:1337/announce".to_string()]);
    }

    #[test]
    fn bad_torrent_files() {
        assert!(parse_torrent(b"not bencode").is_err());
        assert!(parse_torrent(b"d4:infod4:name1:xee").is_err());
    }
}
