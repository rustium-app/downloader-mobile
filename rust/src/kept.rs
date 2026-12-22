//! Each finished download's connection list, kept in `<data>/finished-connections.json`. The
//! engine holds the list only while the app runs, so without this a finished download showed
//! no connections after a restart.

use crate::api::engine::Conn;
use std::collections::BTreeMap;
use std::path::PathBuf;
use std::sync::Mutex;

/// One connection at rest: its number, network and the bytes it brought.
type Saved = Vec<(u32, String, i64)>;

struct Kept {
    file: PathBuf,
    map: BTreeMap<u64, Saved>,
}

static KEPT: Mutex<Option<Kept>> = Mutex::new(None);

fn with<R>(f: impl FnOnce(&mut Kept) -> R) -> Option<R> {
    let mut g = KEPT.lock().ok()?;
    if g.is_none() {
        let file = crate::backend::data_dir()?.join("finished-connections.json");
        let map = std::fs::read(&file).ok().and_then(|b| serde_json::from_slice(&b).ok()).unwrap_or_default();
        *g = Some(Kept { file, map });
    }
    g.as_mut().map(f)
}

fn save(k: &Kept) {
    if let Ok(b) = serde_json::to_vec(&k.map) {
        let tmp = k.file.with_extension("json.tmp");
        if std::fs::write(&tmp, b).is_ok() {
            let _ = std::fs::rename(&tmp, &k.file);
        }
    }
}

/// A finished download: keeps the list the engine has, or gives back the kept one when the
/// engine has none (after a restart).
pub fn finished(id: u64, conns: &mut Vec<Conn>) {
    with(|k| {
        if conns.is_empty() {
            if let Some(s) = k.map.get(&id) {
                *conns = s
                    .iter()
                    .map(|(number, network, bytes)| Conn { number: *number, network: network.clone(), bytes: *bytes, speed: 0, open: false })
                    .collect();
            }
            return;
        }
        let now: Saved = conns.iter().map(|c| (c.number, c.network.clone(), c.bytes)).collect();
        if k.map.get(&id) != Some(&now) {
            k.map.insert(id, now);
            save(k);
        }
    });
}

/// The download is gone from the list.
pub fn forget(id: u64) {
    with(|k| {
        if k.map.remove(&id).is_some() {
            save(k);
        }
    });
}
