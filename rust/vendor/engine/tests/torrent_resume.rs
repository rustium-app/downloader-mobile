//! Resuming torrents and the controls around it: remembered peers, re-check, limits.
//! All local: DHT off, a seeder on 127.0.0.1 and a local tracker.

mod common;

use common::seeder::seed;
use common::*;
use std::time::{Duration, Instant};
use rustium_engine::{DownloadState, Engine, SpeedLimits};

fn engine(dirs: &TestDirs) -> Engine {
    let engine = Engine::with_networks(dirs.config(4), vec![network("lo", "127.0.0.1")]).unwrap();
    engine.set_torrent_dht(false);
    engine
}

/// A torrent whose trackers stop handing out peers after it started (dead trackers, an
/// empty swarm list) must still pick up again after a pause, and after a restart of the
/// app: it dials the peers it was connected to.
#[test]
fn resume_dials_remembered_peers_when_trackers_go_quiet() {
    let dirs = TestDirs::new("tremember");
    let data = seeded_data(8 * MB, 11);
    let seeder = seed(&dirs.root.join("seed"), "film.mkv", &[("film.mkv", data.clone())], Some(MB as u32));
    let torrent = dirs.root.join("film.torrent");
    std::fs::write(&torrent, &seeder.torrent).unwrap();

    let id = {
        let engine = engine(&dirs);
        let id = engine.add_torrent_file(&torrent).unwrap();
        wait_for(&engine, id, 60, |s| s.state == DownloadState::Downloading && s.downloaded >= MB as u64 && s.peers >= 1);
        // Long enough for the engine to note who it is connected to.
        std::thread::sleep(Duration::from_millis(2500));

        // From here on the tracker knows nobody.
        seeder.set_tracker_serving(false);
        engine.pause(id);
        let paused = wait_for(&engine, id, 10, |s| s.state == DownloadState::Paused);
        engine.resume(id);
        let before = paused.downloaded;
        let s = wait_for(&engine, id, 60, |s| {
            s.state == DownloadState::Downloading && s.peers >= 1 && s.downloaded > before + MB as u64 / 2
        });
        assert!(!s.checking);
        id
        // Engine dropped mid-download: the remembered peers are saved with the list.
    };

    seeder.set_upload_bps(None);
    let engine = engine(&dirs);
    assert_eq!(find(&engine, id).state, DownloadState::Paused);
    engine.resume(id);
    let done = wait_for(&engine, id, 60, completed);
    assert_eq!(sha256_file(&done.path), sha256(&data));
}

/// Re-checking a running torrent verifies what is on disk and carries on to the end.
#[test]
fn recheck_keeps_the_data_and_finishes() {
    let dirs = TestDirs::new("trecheck");
    let data = seeded_data(6 * MB, 12);
    let seeder = seed(&dirs.root.join("seed"), "song.mp3", &[("song.mp3", data.clone())], Some(MB as u32));
    let engine = engine(&dirs);
    let id = engine.add(&seeder.magnet("song.mp3")).unwrap();
    let s = wait_for(&engine, id, 60, |s| s.state == DownloadState::Downloading && s.downloaded >= 2 * MB as u64);
    engine.recheck(id);
    // It comes back downloading with (nearly) what it had: nothing is thrown away.
    let after = wait_for(&engine, id, 60, |n| {
        n.state == DownloadState::Downloading && !n.checking && n.peers >= 1 && n.downloaded > s.downloaded
    });
    assert!(after.downloaded >= s.downloaded);
    seeder.set_upload_bps(None);
    let done = wait_for(&engine, id, 60, completed);
    assert_eq!(sha256_file(&done.path), sha256(&data));
}

/// A torrent's own download limit holds it back; lifting it lets it finish.
#[test]
fn torrent_speed_limit_applies_and_lifts() {
    let dirs = TestDirs::new("tlimit");
    let data = seeded_data(8 * MB, 13);
    let seeder = seed(&dirs.root.join("seed"), "clip.mp4", &[("clip.mp4", data.clone())], None);
    let engine = engine(&dirs);
    let id = engine.add(&seeder.magnet("clip.mp4")).unwrap();
    engine.set_limits(id, SpeedLimits { down_bps: 512 * 1024, up_bps: 0 });
    assert_eq!(find(&engine, id).down_limit_bps, 512 * 1024);

    wait_for(&engine, id, 60, |s| s.state == DownloadState::Downloading && s.downloaded > 0);
    let start = Instant::now();
    let from = find(&engine, id).downloaded;
    std::thread::sleep(Duration::from_secs(4));
    let s = find(&engine, id);
    let rate = (s.downloaded - from) as f64 / start.elapsed().as_secs_f64();
    assert!(rate < 900.0 * 1024.0, "limited to 512 KB/s but ran at {:.0} KB/s", rate / 1024.0);
    assert_ne!(s.state, DownloadState::Completed);

    engine.set_limits(id, SpeedLimits::default());
    let done = wait_for(&engine, id, 60, completed);
    assert_eq!(sha256_file(&done.path), sha256(&data));
}
