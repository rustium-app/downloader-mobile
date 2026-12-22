//! The engine's download types, as the dashboard reads them. The iPhone build has no engine, so
//! it gets a copy of the few types the dashboard needs, with the same names and fields, and the
//! same dashboard code (`stats`, `dash_imp`) runs on both phones.

#[cfg(not(target_os = "ios"))]
pub use rustium_engine::{DownloadId, DownloadSnapshot, DownloadState, FileKind, Source};

#[cfg(target_os = "ios")]
pub use copy::*;

#[cfg(target_os = "ios")]
mod copy {
    use std::path::PathBuf;

    #[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
    pub struct DownloadId(pub u64);

    #[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
    pub struct NetworkId(pub String);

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

    #[derive(Debug, Clone, Copy, PartialEq, Eq)]
    pub enum Source {
        Http,
        Torrent,
    }

    #[derive(Debug, Clone)]
    pub struct NetworkShare {
        pub network: NetworkId,
        pub bytes: u64,
        pub speed_bps: u64,
    }

    #[derive(Debug, Clone)]
    pub struct DownloadSnapshot {
        pub id: DownloadId,
        pub url: String,
        pub file_name: String,
        pub path: PathBuf,
        pub kind: FileKind,
        pub total: Option<u64>,
        pub downloaded: u64,
        pub speed_bps: u64,
        pub eta_secs: Option<u64>,
        pub state: DownloadState,
        pub resumable: bool,
        pub connections: u32,
        pub per_network: Vec<NetworkShare>,
        pub added_at: u64,
        pub source: Source,
        pub peers: u32,
        pub upload_bps: u64,
        pub checking: bool,
        pub forced: bool,
        pub down_limit_bps: u64,
        pub up_limit_bps: u64,
        pub connections_limit: Option<u8>,
    }
}

/// A download the engine does not run (the iPhone's own downloads, video sites on Android),
/// in the engine's shape, so the dashboard counts it like any other.
pub fn from_job(j: &crate::api::dash::DashJob) -> DownloadSnapshot {
    use std::hash::{Hash, Hasher};
    let mut h = std::collections::hash_map::DefaultHasher::new();
    j.key.hash(&mut h);
    // The top bit keeps these ids apart from the engine's, which count up from 1.
    let id = DownloadId(h.finish() | 1 << 63);
    let state = match j.state.as_str() {
        "done" => DownloadState::Completed,
        "failed" => DownloadState::Failed(String::new()),
        "paused" => DownloadState::Paused,
        "queued" => DownloadState::Queued,
        "connecting" => DownloadState::Connecting,
        _ => DownloadState::Downloading,
    };
    let kind = match j.kind.as_str() {
        "video" => FileKind::Video,
        "music" => FileKind::Music,
        "document" => FileKind::Document,
        "archive" => FileKind::Archive,
        "program" => FileKind::Program,
        "image" => FileKind::Image,
        _ => FileKind::Other,
    };
    let running = matches!(state, DownloadState::Downloading | DownloadState::Connecting);
    DownloadSnapshot {
        id,
        url: j.url.clone(),
        file_name: j.name.clone(),
        path: Default::default(),
        kind,
        total: j.total.map(|t| t.max(0) as u64),
        downloaded: j.done.max(0) as u64,
        speed_bps: if running { j.speed.max(0) as u64 } else { 0 },
        eta_secs: None,
        state,
        resumable: true,
        connections: u32::from(running),
        per_network: Vec::new(),
        added_at: j.added_at.max(0) as u64,
        source: Source::Http,
        peers: 0,
        upload_bps: 0,
        checking: false,
        forced: false,
        down_limit_bps: 0,
        up_limit_bps: 0,
        connections_limit: None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::api::dash::DashJob;

    fn job(key: &str, state: &str) -> DashJob {
        DashJob {
            key: key.into(),
            name: "clip.mp4".into(),
            url: "https://example.com/clip.mp4".into(),
            kind: "video".into(),
            state: state.into(),
            total: Some(100),
            done: 40,
            speed: 5,
            added_at: 1_700_000_000,
        }
    }

    #[test]
    fn app_downloads_read_like_the_engines() {
        let a = from_job(&job("nA", "downloading"));
        assert_eq!(a.state, DownloadState::Downloading);
        assert_eq!((a.kind, a.downloaded, a.total, a.speed_bps, a.connections), (FileKind::Video, 40, Some(100), 5, 1));
        // Same key, same id; never one of the engine's small ids.
        assert_eq!(a.id, from_job(&job("nA", "paused")).id);
        assert!(a.id.0 >= 1 << 63);
        let p = from_job(&job("nB", "paused"));
        assert_ne!(a.id, p.id);
        assert_eq!((p.state, p.speed_bps, p.connections), (DownloadState::Paused, 0, 0));
        assert_eq!(from_job(&job("nC", "done")).state, DownloadState::Completed);
    }
}
