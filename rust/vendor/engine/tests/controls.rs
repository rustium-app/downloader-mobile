//! Controls on web downloads: Force start, speed limits, the number of connections.

mod common;

use common::*;
use std::time::{Duration, Instant};
use rustium_engine::{DownloadState, Engine, EngineConfig, SpeedLimits};

fn engine(dirs: &TestDirs, max_active: usize) -> Engine {
    let config = EngineConfig { max_active, ..dirs.config(4) };
    Engine::with_networks(config, vec![network("lo", "127.0.0.1")]).unwrap()
}

#[test]
fn force_start_ignores_the_queue_limit() {
    let server = start(test_data(12 * MB));
    // Per connection: slow enough that all three are still running while the test looks.
    server.set_rate(256 * 1024);
    let dirs = TestDirs::new("force");
    let engine = engine(&dirs, 1);

    let first = engine.add(&server.url("/files/a.bin")).unwrap();
    let second = engine.add(&server.url("/files/b.bin")).unwrap();
    let third = engine.add(&server.url("/files/c.bin")).unwrap();
    wait_for(&engine, first, 30, |s| s.state == DownloadState::Downloading);
    assert_eq!(find(&engine, second).state, DownloadState::Queued);

    // Forced, it runs beside the first one without taking the queue's only place.
    engine.force_start(second);
    let s = wait_for(&engine, second, 30, |s| s.state == DownloadState::Downloading && s.downloaded > 0);
    assert!(s.forced);
    assert_eq!(find(&engine, first).state, DownloadState::Downloading);
    assert_eq!(find(&engine, third).state, DownloadState::Queued, "the queue limit still holds for the rest");

    // Forcing the one that already runs frees its place in the queue for the third.
    engine.force_start(first);
    wait_for(&engine, third, 30, |s| s.state == DownloadState::Downloading);

    // A paused download force-starts too, and pausing ends the "forced" mark.
    engine.pause(second);
    wait_for(&engine, second, 10, |s| s.state == DownloadState::Paused && !s.forced);
    engine.force_start(second);
    wait_for(&engine, second, 30, |s| s.state == DownloadState::Downloading && s.forced);

    server.set_rate(0);
    for id in [first, second, third] {
        wait_for(&engine, id, 60, completed);
    }
}

/// Average speed over `secs` seconds, bytes per second.
fn measure(engine: &Engine, id: rustium_engine::DownloadId, secs: u64) -> f64 {
    let (start, from) = (Instant::now(), find(engine, id).downloaded);
    std::thread::sleep(Duration::from_secs(secs));
    (find(engine, id).downloaded - from) as f64 / start.elapsed().as_secs_f64()
}

#[test]
fn speed_limits_hold_a_web_download_back() {
    let server = start(test_data(40 * MB));
    let dirs = TestDirs::new("limit");
    let engine = engine(&dirs, 3);
    let id = engine.add(&server.url("/files/big.bin")).unwrap();

    // Its own limit, shared by all its connections.
    engine.set_limits(id, SpeedLimits { down_bps: MB as u64, up_bps: 0 });
    wait_for(&engine, id, 30, |s| s.state == DownloadState::Downloading && s.downloaded > 0);
    let rate = measure(&engine, id, 3);
    assert!(rate < 1.6 * MB as f64, "limited to 1 MB/s but ran at {:.1} MB/s", rate / MB as f64);
    assert!(rate > 0.4 * MB as f64, "limited to 1 MB/s but only ran at {:.1} MB/s", rate / MB as f64);
    assert_eq!(find(&engine, id).down_limit_bps, MB as u64);

    // The overall limit applies on top of it.
    engine.set_limits(id, SpeedLimits::default());
    engine.set_global_limits(SpeedLimits { down_bps: 2 * MB as u64, up_bps: 0 });
    assert_eq!(engine.global_limits().down_bps, 2 * MB as u64);
    std::thread::sleep(Duration::from_millis(500));
    let rate = measure(&engine, id, 3);
    assert!(rate < 3.0 * MB as f64, "limited to 2 MB/s overall but ran at {:.1} MB/s", rate / MB as f64);
    assert!(rate > 1.0 * MB as f64, "limited to 2 MB/s overall but only ran at {:.1} MB/s", rate / MB as f64);

    // No limits: it finishes quickly and intact.
    engine.set_global_limits(SpeedLimits::default());
    let done = wait_for(&engine, id, 60, completed);
    assert_eq!(sha256_file(&done.path), server.sha());
}

#[test]
fn limits_and_connections_survive_a_restart() {
    let server = start(test_data(20 * MB));
    server.set_rate(MB as u64);
    let dirs = TestDirs::new("keep");
    let id = {
        let engine = engine(&dirs, 3);
        let id = engine.add(&server.url("/files/keep.bin")).unwrap();
        engine.set_limits(id, SpeedLimits { down_bps: 300_000, up_bps: 50_000 });
        engine.set_connections(id, Some(6));
        engine.set_connections(id, Some(5)); // not one of the choices: back to the default
        engine.set_connections(id, Some(2));
        engine.set_global_limits(SpeedLimits { down_bps: 900_000, up_bps: 100_000 });
        wait_for(&engine, id, 30, |s| s.downloaded > 0);
        id
    };
    let engine = engine(&dirs, 3);
    let s = find(&engine, id);
    assert_eq!((s.down_limit_bps, s.up_limit_bps, s.connections_limit), (300_000, 50_000, Some(2)));
    assert_eq!(engine.global_limits(), SpeedLimits { down_bps: 900_000, up_bps: 100_000 });
}

#[test]
fn connections_follow_the_users_choice() {
    let server = start(test_data(30 * MB));
    server.set_rate(512 * 1024);
    let dirs = TestDirs::new("conns");
    let engine = engine(&dirs, 3);
    let id = engine.add(&server.url("/files/conns.bin")).unwrap();
    assert_eq!(engine.default_connections(), 4);

    engine.set_connections(id, Some(2));
    wait_for(&engine, id, 30, |s| s.state == DownloadState::Downloading && s.connections == 2);
    std::thread::sleep(Duration::from_millis(1500));
    assert_eq!(find(&engine, id).connections, 2);

    // More while it runs...
    engine.set_connections(id, Some(8));
    wait_for(&engine, id, 30, |s| s.connections == 8);
    // ...and fewer again.
    engine.set_connections(id, Some(4));
    wait_for(&engine, id, 30, |s| s.connections == 4);
    assert_eq!(find(&engine, id).connections_limit, Some(4));

    server.set_rate(0);
    let done = wait_for(&engine, id, 60, completed);
    assert_eq!(sha256_file(&done.path), server.sha());
}
