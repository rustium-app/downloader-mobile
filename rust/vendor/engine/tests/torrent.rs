//! BitTorrent tests. All local: DHT off, a seeder on 127.0.0.1 and a local tracker.

mod common;

use common::seeder::seed;
use common::*;
use std::cell::Cell;
use std::time::Duration;
use rustium_engine::{DownloadState, Engine, FileKind, Source};

/// An engine for torrent tests: DHT off so nothing reaches the internet.
fn engine(dirs: &TestDirs) -> Engine {
    let engine = Engine::with_networks(dirs.config(4), vec![network("lo", "127.0.0.1")]).unwrap();
    engine.set_torrent_dht(false);
    engine
}

/// A magnet whose only tracker is a closed local port: it can never resolve.
const UNREACHABLE: &str = "magnet:?xt=urn:btih:c9e15763f722f23e98a29decdfae341b98d53056\
     &dn=Some%20Name&tr=http%3A%2F%2F127.0.0.1%3A9%2Fannounce";

#[test]
fn magnet_is_accepted_and_waits_for_metadata() {
    let dirs = TestDirs::new("magnet");
    let engine = engine(&dirs);
    let id = engine.add(UNREACHABLE).unwrap();
    let s = find(&engine, id);
    assert_eq!(s.source, Source::Torrent);
    assert_eq!(s.state, DownloadState::Connecting);
    assert_eq!(s.file_name, "Some Name");
    assert_eq!(s.url, UNREACHABLE);
    std::thread::sleep(Duration::from_millis(1500));
    let s = find(&engine, id);
    assert_eq!(s.state, DownloadState::Connecting, "still waiting for metadata");
    assert_eq!((s.peers, s.upload_bps), (0, 0));
    engine.remove(id, true);
    assert!(engine.snapshot().is_empty());
}

#[test]
fn bad_magnets_and_torrent_files_are_rejected() {
    let dirs = TestDirs::new("badmagnet");
    let engine = engine(&dirs);
    for bad in [
        "magnet:?dn=no-hash",
        "magnet:?xt=urn:btih:not-a-hash",
        "magnet:?xt=urn:sha1:c9e15763f722f23e98a29decdfae341b98d53056",
        "magnet:",
    ] {
        assert!(engine.add(bad).is_err(), "{bad} should be rejected");
    }
    let junk = dirs.root.join("junk.torrent");
    std::fs::write(&junk, b"this is not bencode").unwrap();
    assert!(engine.add_torrent_file(&junk).is_err());
    assert!(engine.add_torrent_file(&dirs.root.join("missing.torrent")).is_err());
    // The same torrent twice is refused.
    engine.add(UNREACHABLE).unwrap();
    assert!(engine.add(UNREACHABLE).is_err());
    assert_eq!(engine.snapshot().len(), 1);
}

#[test]
fn torrent_entry_survives_restart() {
    let dirs = TestDirs::new("tpersist");
    let id = {
        let engine = engine(&dirs);
        engine.add(UNREACHABLE).unwrap()
    };
    let engine = engine(&dirs);
    let s = find(&engine, id);
    assert_eq!(s.source, Source::Torrent);
    assert_eq!(s.state, DownloadState::Paused);
    assert_eq!(s.url, UNREACHABLE);
    assert_eq!(s.file_name, "Some Name");
    // A restored torrent cannot be added a second time either.
    assert!(engine.add(UNREACHABLE).is_err());
}

#[test]
fn torrent_file_with_several_files_end_to_end() {
    let dirs = TestDirs::new("tfile");
    let files = vec![("track.mp3", seeded_data(3 * MB, 1)), ("cover.jpg", seeded_data(200_000, 2))];
    // Throttled so the download outlasts the engine's 500 ms stats poll and peers are seen.
    let seeder = seed(&dirs.root.join("seed"), "album", &files, Some(MB as u32));
    let torrent = dirs.root.join("album.torrent");
    std::fs::write(&torrent, &seeder.torrent).unwrap();

    let engine = engine(&dirs);
    let id = engine.add_torrent_file(&torrent).unwrap();
    std::fs::remove_file(&torrent).unwrap(); // the engine kept its own copy
    let s = find(&engine, id);
    assert_eq!((s.source, s.kind, s.total), (Source::Torrent, FileKind::Music, Some(3 * MB as u64 + 200_000)));

    let peers = Cell::new(0);
    let seeds = Cell::new(0);
    let mapped = Cell::new(false);
    let done = wait_for(&engine, id, 60, |s| {
        peers.set(peers.get().max(s.peers));
        if let Some(d) = engine.details(id) {
            seeds.set(seeds.get().max(d.seeds));
            mapped.set(mapped.get() || !d.map.is_empty());
        }
        completed(s)
    });
    assert!(peers.get() >= 1, "connected to the seeder");
    assert!(seeds.get() >= 1, "the seeder counts as a seed");
    assert!(mapped.get(), "piece map while downloading");
    let d = engine.details(id).unwrap();
    let names: Vec<_> = d.files.iter().map(|f| (f.name.as_str(), f.size, f.done)).collect();
    // Metainfo order: the seeder's torrent lists files by name.
    assert_eq!(names, vec![("cover.jpg", 200_000, 200_000), ("track.mp3", 3 * MB as u64, 3 * MB as u64)]);
    assert!(d.pieces.unwrap() > 0 && d.piece_size.unwrap() > 0);
    assert!(!d.map.is_empty() && d.map.iter().all(|c| c.done == 1.0));
    assert!(d.info_hash.is_some());
    assert_eq!(done.file_name, "album");
    assert_eq!(done.path, dirs.config(4).download_dir.join("album"));
    assert!(done.path.is_dir());
    for (name, data) in &files {
        assert_eq!(sha256_file(&done.path.join(name)), sha256(data), "{name}");
    }
    assert_eq!(done.downloaded, done.total.unwrap());
    assert!(per_network_empty(&done));
    assert!(!dirs.config(4).download_dir.join("album.part").exists(), "staging folder moved");

    // Remove with the files: the folder goes.
    engine.remove(id, true);
    std::thread::sleep(Duration::from_millis(500));
    assert!(!done.path.exists());
}

fn per_network_empty(s: &rustium_engine::DownloadSnapshot) -> bool {
    s.per_network.is_empty()
}

#[test]
fn magnet_end_to_end_with_pause_and_restart() {
    let dirs = TestDirs::new("tmagnet");
    let data = seeded_data(6 * MB, 3);
    let seeder = seed(&dirs.root.join("seed"), "video.mp4", &[("video.mp4", data.clone())], Some(MB as u32));
    let magnet = seeder.magnet("video.mp4");

    let id = {
        let engine = engine(&dirs);
        let id = engine.add(&magnet).unwrap();
        // Metadata comes from the seeder (BEP 9), then the data.
        let s = wait_for(&engine, id, 60, |s| s.state == DownloadState::Downloading && s.downloaded >= MB as u64);
        assert_eq!((s.file_name.as_str(), s.kind, s.total), ("video.mp4", FileKind::Video, Some(6 * MB as u64)));
        engine.pause(id);
        let paused = wait_for(&engine, id, 10, |s| s.state == DownloadState::Paused);
        assert_eq!((paused.peers, paused.speed_bps), (0, 0));
        engine.resume(id);
        let before = paused.downloaded;
        wait_for(&engine, id, 60, |s| s.state == DownloadState::Downloading && s.downloaded > before + MB as u64 / 2);
        id
        // Engine dropped mid-download.
    };

    // A new engine finds the torrent paused, resumes from what is on disk, and finishes.
    seeder.set_upload_bps(None);
    let engine = engine(&dirs);
    let s = find(&engine, id);
    assert_eq!((s.state.clone(), s.source), (DownloadState::Paused, Source::Torrent));
    assert!(s.downloaded >= MB as u64, "progress kept: {}", s.downloaded);
    engine.resume(id);
    let done = wait_for(&engine, id, 60, completed);
    assert_eq!(done.path, dirs.config(4).download_dir.join("video.mp4"));
    assert_eq!(sha256_file(&done.path), sha256(&data));
    assert!(!dirs.config(4).download_dir.join("video.mp4.part").exists());
}
