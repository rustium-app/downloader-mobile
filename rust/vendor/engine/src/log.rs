//! A small log kept on this computer: what downloads and networks did, so a user whose app
//! misbehaved can copy a report and choose to send it. It keeps a few MB at most (rustium.log
//! and two older parts of 1 MB each), and it is never sent anywhere by the app.
//!
//! What goes in: sites (the host name only, never the rest of a link), sizes, speeds,
//! connection counts, errors, and networks as short tags (never their names or addresses).
//! Every line passes through `scrub`, which keeps only the host of any link and blanks out
//! anything that looks like a folder or file path (they hold the user's name).

use crate::types::NetworkId;
use std::fs::{File, OpenOptions};
use std::io::{Read, Seek, SeekFrom, Write};
use std::path::{Path, PathBuf};
use std::sync::mpsc::{sync_channel, Receiver, SyncSender, TrySendError};
use std::sync::{Mutex, OnceLock};
use url::Url;

/// One part of the log grows to this, then becomes the older part.
const PART_BYTES: u64 = 1024 * 1024;
/// Older parts kept: rustium.1.log and rustium.2.log.
const OLD_PARTS: u32 = 2;
/// Lines waiting for the writer; more are dropped rather than make anyone wait.
const QUEUE: usize = 2048;
const FILE: &str = "rustium.log";

struct Sink {
    tx: SyncSender<String>,
    dir: PathBuf,
}

static SINK: OnceLock<Sink> = OnceLock::new();
/// Lines dropped because the writer fell behind.
static DROPPED: Mutex<u64> = Mutex::new(0);

/// Starts the log in `dir` (made if missing). Later calls do nothing. Lines written before
/// this are not kept.
pub fn open(dir: &Path) {
    if SINK.get().is_some() {
        return;
    }
    let (tx, rx) = sync_channel::<String>(QUEUE);
    if SINK.set(Sink { tx, dir: dir.to_path_buf() }).is_ok() {
        let dir = dir.to_path_buf();
        let _ = std::thread::Builder::new().name("rustium-log".into()).spawn(move || writer(dir, rx));
    }
}

/// Where the log lives, once opened.
pub fn folder() -> Option<PathBuf> {
    SINK.get().map(|s| s.dir.clone())
}

/// Adds a line (time stamped, scrubbed). Never blocks: when the writer falls behind the line
/// is dropped and counted.
pub fn line(text: &str) {
    let Some(sink) = SINK.get() else { return };
    let entry = format!("{} {}\n", stamp(std::time::SystemTime::now()), scrub(text));
    match sink.tx.try_send(entry) {
        Ok(()) => {}
        Err(TrySendError::Full(_)) | Err(TrySendError::Disconnected(_)) => {
            *crate::lock(&DROPPED) += 1;
        }
    }
}

fn part(dir: &Path, n: u32) -> PathBuf {
    if n == 0 {
        dir.join(FILE)
    } else {
        dir.join(format!("rustium.{n}.log"))
    }
}

fn writer(dir: PathBuf, rx: Receiver<String>) {
    let _ = std::fs::create_dir_all(&dir);
    let open = |dir: &Path| OpenOptions::new().create(true).append(true).open(part(dir, 0)).ok();
    let mut file: Option<File> = open(&dir);
    let mut size = file.as_ref().and_then(|f| f.metadata().ok()).map_or(0, |m| m.len());
    while let Ok(first) = rx.recv() {
        // Take whatever else is waiting, so a burst becomes one write.
        let mut batch = first;
        while let Ok(more) = rx.try_recv() {
            batch.push_str(&more);
            if batch.len() > 64 * 1024 {
                break;
            }
        }
        let dropped = std::mem::take(&mut *crate::lock(&DROPPED));
        if dropped > 0 {
            batch.push_str(&format!("{} ({dropped} lines left out: too many at once)\n", stamp(std::time::SystemTime::now())));
        }
        if size + batch.len() as u64 > PART_BYTES {
            drop(file.take());
            for n in (0..OLD_PARTS).rev() {
                let _ = std::fs::rename(part(&dir, n), part(&dir, n + 1));
            }
            file = open(&dir);
            size = 0;
        }
        if file.is_none() {
            file = open(&dir);
        }
        if let Some(f) = file.as_mut() {
            if f.write_all(batch.as_bytes()).is_ok() {
                size += batch.len() as u64;
            }
        }
    }
}

/// The newest `max_bytes` of the log, oldest line first. Reads the disk: call it off the
/// app's window thread.
pub fn recent(max_bytes: usize) -> String {
    let Some(dir) = folder() else { return String::new() };
    let mut out = String::new();
    let mut partial = false;
    for n in (0..=OLD_PARTS).rev() {
        if let Ok(mut f) = File::open(part(&dir, n)) {
            let len = f.metadata().map_or(0, |m| m.len());
            let from = len.saturating_sub(max_bytes as u64);
            let mut buf = Vec::new();
            if f.seek(SeekFrom::Start(from)).is_ok() && f.read_to_end(&mut buf).is_ok() {
                partial |= from > 0;
                out.push_str(&String::from_utf8_lossy(&buf));
            }
        }
    }
    if out.len() > max_bytes {
        let mut cut = out.len() - max_bytes;
        while !out.is_char_boundary(cut) {
            cut += 1;
        }
        out.drain(..cut);
        partial = true;
    }
    // Start at a whole line.
    if partial {
        if let Some(i) = out.find('\n') {
            out.drain(..=i);
        }
    }
    out
}

/// "2026-12-19 17:22:03Z" (UTC).
pub fn stamp(t: std::time::SystemTime) -> String {
    let secs = t.duration_since(std::time::UNIX_EPOCH).map_or(0, |d| d.as_secs());
    let (days, rem) = (secs / 86_400, secs % 86_400);
    // Civil date from days since 1970-01-01 (Howard Hinnant's algorithm).
    let z = days as i64 + 719_468;
    let era = z.div_euclid(146_097);
    let doe = z.rem_euclid(146_097);
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    let y = yoe + era * 400 + i64::from(m <= 2);
    format!("{y:04}-{m:02}-{d:02} {:02}:{:02}:{:02}Z", rem / 3600, rem % 3600 / 60, rem % 60)
}

/// The site of a link, without the rest of it.
pub(crate) fn host(url: &Url) -> String {
    url.host_str().unwrap_or("?").to_string()
}

/// "148.0 MB".
pub fn size(bytes: u64) -> String {
    let b = bytes as f64;
    if b >= 1e9 {
        format!("{:.2} GB", b / 1e9)
    } else if b >= 1e6 {
        format!("{:.1} MB", b / 1e6)
    } else if b >= 1e3 {
        format!("{:.0} KB", b / 1e3)
    } else {
        format!("{bytes} B")
    }
}

/// A short tag for a network ("net-3fa2"): the same every run, but not its name or address.
pub fn net(id: &NetworkId) -> String {
    if id.0 == crate::net::SYSTEM_ID {
        return "system".into();
    }
    let mut h: u32 = 0x811c_9dc5;
    for b in id.0.bytes() {
        h = (h ^ u32::from(b)).wrapping_mul(0x0100_0193);
    }
    format!("net-{:04x}", (h ^ (h >> 16)) & 0xffff)
}

fn path_start(w: &str) -> bool {
    let b = w.as_bytes();
    let drive = b.len() >= 3 && b[0].is_ascii_alphabetic() && b[1] == b':' && (b[2] == b'\\' || b[2] == b'/');
    drive
        || w.starts_with("\\\\")
        || w.starts_with("~/")
        || (w.starts_with('/') && w.len() > 1 && w[1..].contains('/'))
        || w.contains('\\')
}

/// Keeps only the host of every link and blanks out paths ("<path>"), which hold user names
/// and file names.
pub fn scrub(text: &str) -> String {
    let mut out: Vec<String> = Vec::new();
    let mut in_path = false;
    for w in text.split(' ') {
        if in_path {
            // A path with spaces runs on to the word that ends it ("...file.part:").
            if w.ends_with(':') || w.ends_with(',') {
                in_path = false;
                if let Some(last) = out.last_mut() {
                    last.push(w.chars().last().unwrap_or(':'));
                }
            }
            continue;
        }
        if let Some(i) = w.find("://") {
            let rest = &w[i + 3..];
            let end = rest.find(['/', '?', '#']).unwrap_or(rest.len());
            let host = rest[..end].rsplit('@').next().unwrap_or("");
            let host = host.trim_end_matches(['.', ',', ':', ';', ')', '"', '\'']);
            out.push(format!("<link to {host}>"));
        } else if path_start(w) {
            let ends = w.ends_with(':') || w.ends_with(',');
            out.push(if ends { format!("<path>{}", w.chars().last().unwrap_or(':')) } else { "<path>".into() });
            in_path = !ends;
        } else {
            out.push(w.to_string());
        }
    }
    out.join(" ")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn links_keep_their_site_only() {
        assert_eq!(
            scrub("Redirected to unsupported URL ftp://user:pw@files.example.com/a/b?token=1"),
            "Redirected to unsupported URL <link to files.example.com>"
        );
        assert_eq!(scrub("got https://cdn.kernel.org/pub/x.tar.xz?sig=abc."), "got <link to cdn.kernel.org>");
    }

    #[test]
    fn paths_are_blanked() {
        assert_eq!(
            scrub(r"Cannot create C:\Users\John Doe\Downloads\salary.xlsx.part: Access is denied."),
            "Cannot create <path>: Access is denied."
        );
        assert_eq!(scrub("Cannot create /Users/jane/Downloads/x.bin.part: denied"), "Cannot create <path>: denied");
        assert_eq!(scrub(r"share \\nas\home\me"), "share <path>");
        // Speeds and plain words stay.
        assert_eq!(scrub("2 connections kept, 2.0 MB/s"), "2 connections kept, 2.0 MB/s");
    }

    #[test]
    fn stamps_are_calendar_dates() {
        let t = std::time::UNIX_EPOCH + std::time::Duration::from_secs(1_797_700_923);
        assert_eq!(stamp(t), "2026-12-19 17:22:03Z");
        assert_eq!(stamp(std::time::UNIX_EPOCH), "1970-01-01 00:00:00Z");
    }

    #[test]
    fn network_tags_are_stable_and_opaque() {
        let id = NetworkId("{4D36E972-E325-11CE-BFC1-08002BE10318}".into());
        assert_eq!(net(&id), net(&id.clone()));
        assert!(net(&id).starts_with("net-") && !net(&id).contains("4D36"));
    }
}
