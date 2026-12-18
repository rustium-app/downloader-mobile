//! Public data types shared by the engine and the app.
//! The app only reads these; it never reaches into engine internals.

use std::net::IpAddr;
use std::path::PathBuf;

/// Stable id of one download, unique for the life of the download list.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct DownloadId(pub u64);

/// Stable id of one network adapter (derived from the OS interface index/name).
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct NetworkId(pub String);

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum NetworkKind {
    WiFi,
    Ethernet,
    /// USB or Bluetooth tethered phone, or a phone hotspot.
    Phone,
    Other,
}

#[derive(Debug, Clone)]
pub struct NetworkInfo {
    pub id: NetworkId,
    /// Friendly name, for example "Wi-Fi" or "Ethernet 3 (Remote NDIS)".
    pub name: String,
    pub kind: NetworkKind,
    pub local_ip: IpAddr,
    pub enabled: bool,
    /// Current combined download speed over this network, bytes per second.
    pub speed_bps: u64,
}

/// A network found by the host app rather than by the engine (Android: ConnectivityManager).
/// Each connection on it is bound with its handle, so Wi-Fi and mobile data work together.
#[derive(Debug, Clone)]
pub struct ExternalNetwork {
    /// Stable id, for example "wifi" or "cell".
    pub id: String,
    pub name: String,
    pub kind: NetworkKind,
    /// `android.net.Network.getNetworkHandle()`.
    pub handle: u64,
    pub ipv4: Option<std::net::Ipv4Addr>,
    /// Has a global IPv6 address and an IPv6 default route.
    pub ipv6: bool,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum DownloadState {
    Queued,
    Connecting,
    Downloading,
    Paused,
    Completed,
    Failed(String),
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FileKind {
    Video,
    Music,
    Document,
    Archive,
    Program,
    Image,
    Other,
}

/// Where a download comes from.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Source {
    Http,
    /// A magnet link or a .torrent file.
    Torrent,
}

/// Bytes and speed one network has carried for one download.
#[derive(Debug, Clone)]
pub struct NetworkShare {
    pub network: NetworkId,
    pub bytes: u64,
    pub speed_bps: u64,
}

/// A cheap, owned copy of one download's state for the UI to render.
#[derive(Debug, Clone)]
pub struct DownloadSnapshot {
    pub id: DownloadId,
    pub url: String,
    pub file_name: String,
    /// Final path of the file once complete.
    pub path: PathBuf,
    pub kind: FileKind,
    pub total: Option<u64>,
    pub downloaded: u64,
    pub speed_bps: u64,
    pub eta_secs: Option<u64>,
    pub state: DownloadState,
    /// Server supports byte ranges, so the download can split and resume.
    pub resumable: bool,
    /// Number of connections currently open for this download.
    pub connections: u32,
    pub per_network: Vec<NetworkShare>,
    /// Unix seconds when the download was added.
    pub added_at: u64,
    pub source: Source,
    /// Connected peers (torrents only; 0 for HTTP).
    pub peers: u32,
    /// Current upload speed, bytes per second (torrents only; 0 for HTTP).
    pub upload_bps: u64,
    /// Torrents: the data already on disk is being verified before downloading goes on.
    pub checking: bool,
    /// Started with Force start: it runs whatever the queue limit says.
    pub forced: bool,
    /// This download's own speed limits, bytes per second. 0: none.
    pub down_limit_bps: u64,
    pub up_limit_bps: u64,
    /// Connections the user chose for this web download (2, 4, 6 or 8). None: the default.
    pub connections_limit: Option<u8>,
}

/// Connection counts a user may pick for one web download.
pub const CONNECTION_CHOICES: [u8; 4] = [2, 4, 6, 8];

/// Speed limits for everything together, bytes per second. 0: none.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub struct SpeedLimits {
    pub down_bps: u64,
    /// Applies to torrents; web downloads don't upload.
    pub up_bps: u64,
}

/// Cells in a chunk map: enough to show the file's shape without a cell per piece.
pub const MAP_CELLS: usize = 160;

/// One cell of a chunk map: an equal slice of the file, left to right.
#[derive(Debug, Clone, Copy, PartialEq, Default)]
pub struct ChunkCell {
    /// Share of the slice already on disk, 0.0 to 1.0.
    pub done: f32,
    /// Data is arriving in this slice right now.
    pub active: bool,
    /// A connection holds this slice but has received nothing for a while.
    pub stalled: bool,
}

/// One connection of a web download, for the traffic flow picture.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ConnectionFlow {
    /// 1, 2, 3... in the order this run opened its connections.
    pub number: u32,
    /// The network the connection is pinned to.
    pub network: NetworkId,
    /// Bytes it delivered in this run.
    pub bytes: u64,
    pub speed_bps: u64,
    /// Still open. Closed ones stay listed, so the bytes they brought still count.
    pub open: bool,
}

/// One connected peer of a torrent, for the traffic flow picture.
#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct PeerFlow {
    /// Its address, for example "203.0.113.7:51413".
    pub addr: String,
    /// The program it says it runs, for example "qBittorrent/4.6.2", when it says.
    pub client: Option<String>,
    /// Bytes received from it and sent to it in this run.
    pub down_bytes: u64,
    pub up_bytes: u64,
    pub down_bps: u64,
    pub up_bps: u64,
}

/// One file inside a torrent.
#[derive(Debug, Clone, PartialEq)]
pub struct TorrentFile {
    /// Path inside the torrent, with `/` between folders.
    pub name: String,
    pub size: u64,
    pub done: u64,
}

/// Deeper facts about one download, for a details panel. Unlike the snapshot, this is asked
/// for one download at a time.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct DownloadDetails {
    /// Chunk map (`MAP_CELLS` cells or fewer). Empty when it isn't known, for example while the
    /// size is unknown or a paused torrent has not run since the app started.
    pub map: Vec<ChunkCell>,
    /// Web downloads: the server's host name.
    pub host: Option<String>,
    /// Torrents: bytes sent to other peers.
    pub uploaded: u64,
    /// Torrents: connected peers that have the whole file.
    pub seeds: u32,
    /// Torrents: connected peers.
    pub peers: u32,
    /// Torrents: peers heard of so far (from DHT and trackers).
    pub known_peers: u32,
    /// Torrents: number of pieces and the size of each.
    pub pieces: Option<u32>,
    pub piece_size: Option<u64>,
    /// Torrents: tracker addresses from the magnet link or .torrent file.
    pub trackers: Vec<String>,
    /// Torrents: the files inside, with how much of each is done.
    pub files: Vec<TorrentFile>,
    /// Torrents: v1 info hash (hex).
    pub info_hash: Option<String>,
    /// Torrents: a magnet link for this torrent, with its name and trackers.
    pub magnet: Option<String>,
    /// Web downloads: every connection of the current run (or the last one), for the traffic
    /// flow picture.
    pub connections: Vec<ConnectionFlow>,
    /// Torrents: connected peers of the current run (or the last one), most bytes received
    /// first.
    pub peer_flow: Vec<PeerFlow>,
}

/// Builds a chunk map for a file of `total` bytes from its completed `[start, end)` ranges, the
/// positions where connections are writing right now and those where they are stuck.
pub(crate) fn chunk_map(total: u64, done: &[(u64, u64)], writing: &[u64], stuck: &[u64]) -> Vec<ChunkCell> {
    if total == 0 {
        return Vec::new();
    }
    let cells = MAP_CELLS.min(total as usize).max(1);
    (0..cells)
        .map(|i| {
            let a = total * i as u64 / cells as u64;
            let b = total * (i as u64 + 1) / cells as u64;
            let covered: u64 = done
                .iter()
                .map(|&(s, e)| e.min(b).saturating_sub(s.max(a)))
                .sum();
            let within = |p: &u64| *p >= a && *p < b;
            let stalled = stuck.iter().any(within);
            ChunkCell {
                done: (covered as f64 / (b - a).max(1) as f64).min(1.0) as f32,
                active: !stalled && writing.iter().any(within),
                stalled,
            }
        })
        .collect()
}

/// Builds a chunk map from a torrent's piece bitfield. `fresh` marks pieces that arrived since
/// the last look, shown as active.
pub(crate) fn piece_map(have: &[bool], fresh: &[bool]) -> Vec<ChunkCell> {
    let pieces = have.len();
    if pieces == 0 {
        return Vec::new();
    }
    let cells = MAP_CELLS.min(pieces);
    (0..cells)
        .map(|i| {
            let (a, b) = (pieces * i / cells, pieces * (i + 1) / cells);
            let got = have[a..b].iter().filter(|h| **h).count();
            ChunkCell {
                done: got as f32 / (b - a).max(1) as f32,
                active: fresh.get(a..b).is_some_and(|f| f.iter().any(|x| *x)),
                stalled: false,
            }
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn chunk_map_marks_done_and_active_cells() {
        // 1600 bytes, so each of the 160 cells is 10 bytes.
        let map = chunk_map(1600, &[(0, 15), (1590, 1600)], &[500], &[]);
        assert_eq!(map.len(), MAP_CELLS);
        assert_eq!(map[0].done, 1.0);
        assert_eq!(map[1].done, 0.5);
        assert_eq!(map[2].done, 0.0);
        assert_eq!(map[159].done, 1.0);
        assert!(map[50].active);
        assert_eq!(map.iter().filter(|c| c.active).count(), 1);
        assert!(map.iter().all(|c| !c.stalled));
    }

    #[test]
    fn chunk_map_marks_stuck_connections_as_stalled() {
        // Two connections writing; the one at byte 900 has gone quiet.
        let map = chunk_map(1600, &[], &[500, 900], &[900]);
        assert!(map[50].active && !map[50].stalled);
        assert!(map[90].stalled && !map[90].active, "a stuck cell is stalled, not active");
        assert_eq!(map.iter().filter(|c| c.stalled).count(), 1);
    }

    #[test]
    fn chunk_map_handles_tiny_and_empty_files() {
        assert!(chunk_map(0, &[], &[], &[]).is_empty());
        let map = chunk_map(3, &[(0, 3)], &[], &[]);
        assert_eq!(map.len(), 3);
        assert!(map.iter().all(|c| c.done == 1.0));
    }

    #[test]
    fn piece_map_groups_pieces_into_cells() {
        let have = vec![true, true, false, false];
        let fresh = vec![false, true, false, false];
        let map = piece_map(&have, &fresh);
        assert_eq!(map.len(), 4);
        assert_eq!(map[1], ChunkCell { done: 1.0, active: true, stalled: false });
        assert_eq!(map[2], ChunkCell { done: 0.0, active: false, stalled: false });
        let many = vec![true; 1000];
        let map = piece_map(&many, &[]);
        assert_eq!(map.len(), MAP_CELLS);
        assert!(map.iter().all(|c| c.done == 1.0 && !c.active));
    }
}
