//! `<name>.part.rustium`: which byte ranges of `<name>.part` are written, so a pause, restart or
//! crash resumes where it left off.

use crate::store::write_atomic;
use serde::{Deserialize, Serialize};
use std::path::Path;

const VERSION: u32 = 1;

#[derive(Debug, Clone, Serialize, Deserialize)]
pub(crate) struct Sidecar {
    pub version: u32,
    pub url: String,
    pub total: u64,
    pub etag: Option<String>,
    pub last_modified: Option<String>,
    pub block_size: u64,
    /// Completed ranges, `[start, end)`.
    pub done: Vec<(u64, u64)>,
}

impl Sidecar {
    pub(crate) fn new(
        url: String,
        total: u64,
        etag: Option<String>,
        last_modified: Option<String>,
        block_size: u64,
    ) -> Self {
        Self { version: VERSION, url, total, etag, last_modified, block_size, done: Vec::new() }
    }

    /// Whether saved progress belongs to the file the server serves now.
    pub(crate) fn matches(&self, total: u64, etag: Option<&str>, last_modified: Option<&str>) -> bool {
        if self.version != VERSION || self.total != total {
            return false;
        }
        match (self.etag.as_deref(), etag) {
            (Some(a), Some(b)) => a == b,
            _ => match (self.last_modified.as_deref(), last_modified) {
                (Some(a), Some(b)) => a == b,
                _ => true,
            },
        }
    }
}

pub(crate) fn load(path: &Path) -> Option<Sidecar> {
    let bytes = std::fs::read(path).ok()?;
    serde_json::from_slice(&bytes).ok()
}

pub(crate) fn save(path: &Path, sidecar: &Sidecar) -> std::io::Result<()> {
    let bytes = serde_json::to_vec(sidecar).map_err(std::io::Error::other)?;
    write_atomic(path, &bytes)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn validation() {
        let s = Sidecar::new("u".into(), 10, Some("\"e1\"".into()), None, 1);
        assert!(s.matches(10, Some("\"e1\""), None));
        assert!(!s.matches(10, Some("\"e2\""), None));
        assert!(!s.matches(11, Some("\"e1\""), None));
        assert!(s.matches(10, None, Some("x")));
        let s = Sidecar::new("u".into(), 10, None, Some("Mon".into()), 1);
        assert!(!s.matches(10, None, Some("Tue")));
    }
}
