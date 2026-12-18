//! The shared-file library: random ids, idempotent sharing per path.

use std::collections::HashMap;
use std::fmt;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU32, Ordering};
use std::sync::RwLock;

use anyhow::{bail, Context};
use percent_encoding::{utf8_percent_encode, AsciiSet, NON_ALPHANUMERIC};

use crate::mime::{mime_for_path, MediaKind};

/// Characters kept as-is in a URL path segment; everything else is percent-encoded.
const SEGMENT: &AsciiSet = &NON_ALPHANUMERIC
    .remove(b'-')
    .remove(b'.')
    .remove(b'_')
    .remove(b'~');

/// Percent-encode one URL path segment.
pub(crate) fn encode_segment(s: &str) -> String {
    utf8_percent_encode(s, SEGMENT).to_string()
}

/// Random, unguessable id of a shared file (16 hex characters).
#[derive(Clone, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct ItemId(pub(crate) String);

impl ItemId {
    pub fn as_str(&self) -> &str {
        &self.0
    }
}

impl fmt::Display for ItemId {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

impl From<String> for ItemId {
    fn from(s: String) -> Self {
        ItemId(s)
    }
}

impl From<&str> for ItemId {
    fn from(s: &str) -> Self {
        ItemId(s.to_string())
    }
}

/// A file that TVs, phones and browsers on the LAN can play.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SharedItem {
    pub id: ItemId,
    pub title: String,
    pub path: PathBuf,
    pub mime: String,
    pub size: u64,
    /// First home URL + `media/<id>/<urlencoded file name>`.
    pub url: String,
}

/// Internal record of a shared file.
#[derive(Clone, Debug)]
pub(crate) struct Entry {
    pub id: ItemId,
    pub title: String,
    pub path: PathBuf,
    pub file_name: String,
    pub mime: String,
    pub size: u64,
    seq: u64,
}

impl Entry {
    pub fn kind(&self) -> MediaKind {
        MediaKind::from_mime(&self.mime)
    }

    /// Absolute path part of the media URL, for example `/media/ab12.../My%20Film.mp4`.
    pub fn media_path(&self) -> String {
        format!("/media/{}/{}", self.id, encode_segment(&self.file_name))
    }

    /// Path of the browser player page.
    pub fn page_path(&self) -> String {
        format!("/play/{}", self.id)
    }

    /// Upper-case extension for labels, for example "MP4".
    pub fn ext_label(&self) -> String {
        Path::new(&self.file_name)
            .extension()
            .and_then(|e| e.to_str())
            .map(|e| e.to_ascii_uppercase())
            .unwrap_or_else(|| "FILE".to_string())
    }

    /// Public view; `base` is `http://ip:port` without a trailing slash.
    pub fn to_shared(&self, base: &str) -> SharedItem {
        SharedItem {
            id: self.id.clone(),
            title: self.title.clone(),
            path: self.path.clone(),
            mime: self.mime.clone(),
            size: self.size,
            url: format!("{base}{}", self.media_path()),
        }
    }
}

#[derive(Default)]
struct LibInner {
    by_id: HashMap<ItemId, Entry>,
    by_path: HashMap<PathBuf, ItemId>,
    next_seq: u64,
}

/// Thread-safe registry of shared files.
pub(crate) struct Library {
    inner: RwLock<LibInner>,
    /// UPnP SystemUpdateID: bumped on every change so TVs refresh their lists.
    update_id: AtomicU32,
}

fn new_id() -> ItemId {
    let full = uuid::Uuid::new_v4().simple().to_string();
    ItemId(full[..16].to_string())
}

/// Canonical absolute path without the Windows `\\?\` prefix.
fn normalize(path: &Path) -> anyhow::Result<PathBuf> {
    let canon = std::fs::canonicalize(path)
        .with_context(|| format!("cannot share {}: file not found", path.display()))?;
    let s = canon.to_string_lossy();
    let cleaned = if let Some(rest) = s.strip_prefix(r"\\?\UNC\") {
        PathBuf::from(format!(r"\\{rest}"))
    } else if let Some(rest) = s.strip_prefix(r"\\?\") {
        PathBuf::from(rest)
    } else {
        canon.clone()
    };
    Ok(cleaned)
}

impl Library {
    pub fn new() -> Self {
        Self {
            inner: RwLock::new(LibInner::default()),
            update_id: AtomicU32::new(1),
        }
    }

    pub fn update_id(&self) -> u32 {
        self.update_id.load(Ordering::Relaxed)
    }

    fn bump(&self) {
        self.update_id.fetch_add(1, Ordering::Relaxed);
    }

    /// Share a file. Sharing the same path again returns the same item (with a refreshed size
    /// and, if given, the new title).
    pub fn share(&self, path: PathBuf, title: Option<String>) -> anyhow::Result<Entry> {
        let path = normalize(&path)?;
        let meta = std::fs::metadata(&path)
            .with_context(|| format!("cannot read {}", path.display()))?;
        if !meta.is_file() {
            bail!("cannot share {}: not a file", path.display());
        }
        let title = title.map(|t| t.trim().to_string()).filter(|t| !t.is_empty());
        let mut g = self.inner.write().unwrap_or_else(|e| e.into_inner());
        if let Some(id) = g.by_path.get(&path).cloned() {
            if let Some(entry) = g.by_id.get_mut(&id) {
                if let Some(t) = title {
                    entry.title = t;
                }
                entry.size = meta.len();
                let out = entry.clone();
                drop(g);
                self.bump();
                return Ok(out);
            }
        }
        let file_name = path
            .file_name()
            .map(|n| n.to_string_lossy().into_owned())
            .unwrap_or_else(|| "file".to_string());
        let default_title = path
            .file_stem()
            .map(|s| s.to_string_lossy().into_owned())
            .filter(|s| !s.is_empty())
            .unwrap_or_else(|| file_name.clone());
        let seq = g.next_seq;
        g.next_seq += 1;
        let entry = Entry {
            id: new_id(),
            title: title.unwrap_or(default_title),
            mime: mime_for_path(&path),
            size: meta.len(),
            file_name,
            path: path.clone(),
            seq,
        };
        g.by_path.insert(path, entry.id.clone());
        g.by_id.insert(entry.id.clone(), entry.clone());
        drop(g);
        self.bump();
        Ok(entry)
    }

    /// Remove an item. Returns false if it was not shared.
    pub fn unshare(&self, id: &ItemId) -> bool {
        let mut g = self.inner.write().unwrap_or_else(|e| e.into_inner());
        let Some(entry) = g.by_id.remove(id) else {
            return false;
        };
        g.by_path.remove(&entry.path);
        drop(g);
        self.bump();
        true
    }

    pub fn get(&self, id: &str) -> Option<Entry> {
        let g = self.inner.read().unwrap_or_else(|e| e.into_inner());
        g.by_id.get(&ItemId(id.to_string())).cloned()
    }

    /// All items, newest share first.
    pub fn list(&self) -> Vec<Entry> {
        let g = self.inner.read().unwrap_or_else(|e| e.into_inner());
        let mut v: Vec<Entry> = g.by_id.values().cloned().collect();
        v.sort_by(|a, b| b.seq.cmp(&a.seq));
        v
    }
}

/// Human readable size with binary units, for example "1.4 GB".
pub(crate) fn human_size(bytes: u64) -> String {
    const UNITS: [&str; 5] = ["bytes", "KB", "MB", "GB", "TB"];
    if bytes < 1024 {
        return format!("{bytes} bytes");
    }
    let mut v = bytes as f64;
    let mut unit = 0;
    while v >= 1024.0 && unit < UNITS.len() - 1 {
        v /= 1024.0;
        unit += 1;
    }
    if v >= 100.0 {
        format!("{v:.0} {}", UNITS[unit])
    } else {
        format!("{v:.1} {}", UNITS[unit])
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sizes() {
        assert_eq!(human_size(10), "10 bytes");
        assert_eq!(human_size(1536), "1.5 KB");
        assert_eq!(human_size(1_500_000_000), "1.4 GB");
    }

    #[test]
    fn segment_encoding() {
        assert_eq!(encode_segment("My Film (2024).mp4"), "My%20Film%20%282024%29.mp4");
        assert_eq!(encode_segment("../x"), "..%2Fx");
    }
}
