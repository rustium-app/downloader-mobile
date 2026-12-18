//! End-to-end tests against a local HTTP server, checking the SHA-256 of every result.

mod common;

use common::*;
use std::cell::Cell;
use std::net::IpAddr;
use std::time::Duration;
use rustium_engine::{DownloadState, Engine, NetworkId};

const SIZE: usize = 20 * MB;

#[test]
fn multi_connection_download() {
    let server = start(test_data(SIZE));
    server.set_rate(10 * MB as u64);
    let dirs = TestDirs::new("multi");
    let engine = Engine::with_networks(dirs.config(4), vec![network("lo", "127.0.0.1")]).unwrap();

    let id = engine.add(&server.url("/files/test.bin")).unwrap();
    let done = wait_for(&engine, id, 60, completed);

    assert_eq!(done.file_name, "test.bin");
    assert_eq!(done.total, Some(SIZE as u64));
    assert_eq!(done.downloaded, SIZE as u64);
    assert!(done.resumable);
    assert_eq!(sha256_file(&done.path), server.sha());
    assert!(server.stats.max_concurrent() >= 3, "connections at once: {}", server.stats.max_concurrent());
    let part = format!("{}.part", done.path.display());
    assert!(!std::path::Path::new(&part).exists());
    assert!(!std::path::Path::new(&format!("{part}.rustium")).exists());
}

#[test]
fn pause_then_resume() {
    let server = start(test_data(SIZE));
    server.set_rate(MB as u64);
    let dirs = TestDirs::new("pause");
    let engine = Engine::with_networks(dirs.config(4), vec![network("lo", "127.0.0.1")]).unwrap();

    let id = engine.add(&server.url("/files/pause.bin")).unwrap();
    wait_for(&engine, id, 60, |s| s.downloaded >= 4 * MB as u64);
    // The chunk map shows where connections are writing.
    let running = engine.details(id).unwrap();
    assert_eq!(running.map.len(), rustium_engine::MAP_CELLS);
    assert!(running.map.iter().any(|c| c.active), "active chunks while downloading");
    assert_eq!(running.host.as_deref(), Some("127.0.0.1"));
    engine.pause(id);
    let paused = wait_for(&engine, id, 10, |s| s.state == DownloadState::Paused);
    let map = engine.details(id).unwrap().map;
    assert!(map.iter().all(|c| !c.active), "nothing active once paused");
    assert!(map.iter().any(|c| c.done > 0.0) && map.iter().any(|c| c.done < 1.0));
    assert_eq!(paused.connections, 0);
    std::thread::sleep(Duration::from_millis(800));
    let sidecar = format!("{}.part.rustium", paused.path.display());
    assert!(std::path::Path::new(&sidecar).exists(), "sidecar written on pause");

    // Nothing more is fetched while paused.
    let served = server.stats.served();
    std::thread::sleep(Duration::from_millis(500));
    assert_eq!(server.stats.served(), served);
    let kept = find(&engine, id).downloaded;
    assert!(kept >= 4 * MB as u64, "kept {kept}");

    server.set_rate(0);
    engine.resume(id);
    let done = wait_for(&engine, id, 60, completed);
    assert_eq!(sha256_file(&done.path), server.sha());
    let map = engine.details(id).unwrap().map;
    assert!(map.iter().all(|c| c.done == 1.0 && !c.active), "all chunks done");
    // Resumed, not restarted: the server sent little more than one copy.
    let total_served = server.stats.served();
    assert!(total_served < (SIZE as u64) * 5 / 4, "served {total_served}");
}

#[test]
fn engine_restart_resumes_from_sidecar() {
    let server = start(test_data(SIZE));
    server.set_rate(MB as u64);
    let dirs = TestDirs::new("restart");

    let (id, path) = {
        let engine = Engine::with_networks(dirs.config(4), vec![network("lo", "127.0.0.1")]).unwrap();
        let id = engine.add(&server.url("/files/restart.bin")).unwrap();
        let s = wait_for(&engine, id, 60, |s| s.downloaded >= 5 * MB as u64);
        (id, s.path)
        // Dropped mid-download.
    };
    let sidecar = format!("{}.part.rustium", path.display());
    assert!(std::path::Path::new(&sidecar).exists(), "sidecar survives the engine");
    assert!(dirs.root.join("data").join("downloads.json").exists());

    let engine = Engine::with_networks(dirs.config(4), vec![network("lo", "127.0.0.1")]).unwrap();
    let restored = find(&engine, id);
    assert_eq!(restored.state, DownloadState::Paused);
    assert!(restored.downloaded >= 4 * MB as u64, "restored progress {}", restored.downloaded);
    assert_eq!(restored.path, path);

    server.set_rate(0);
    engine.resume(id);
    let done = wait_for(&engine, id, 60, completed);
    assert_eq!(sha256_file(&done.path), server.sha());
    let total_served = server.stats.served();
    assert!(total_served < (SIZE as u64) * 5 / 4, "served {total_served}");
}

#[test]
fn no_range_fallback() {
    let server = start(test_data(SIZE));
    let dirs = TestDirs::new("norange");
    let engine = Engine::with_networks(
        dirs.config(4),
        vec![network("a", "127.0.0.1"), network("b", "127.0.0.1")],
    )
    .unwrap();

    let id = engine.add(&server.url("/norange/plain.bin")).unwrap();
    let most = Cell::new(0);
    let done = wait_for(&engine, id, 60, |s| {
        most.set(most.get().max(s.connections));
        completed(s)
    });
    assert!(!done.resumable);
    assert_eq!(done.total, Some(SIZE as u64));
    assert_eq!(sha256_file(&done.path), server.sha());
    assert!(most.get() <= 1, "one connection only, saw {}", most.get());

    // Without a length either: streamed to the end.
    let id = engine.add(&server.url("/norange/stream.bin?chunked=1")).unwrap();
    let done = wait_for(&engine, id, 60, completed);
    assert_eq!(done.file_name, "stream.bin");
    assert_eq!(done.total, Some(SIZE as u64));
    assert_eq!(sha256_file(&done.path), server.sha());
}

#[test]
fn two_networks_share_one_download() {
    let server = start(test_data(SIZE));
    let fast: IpAddr = "127.0.0.1".parse().unwrap();
    let slow: IpAddr = "127.0.0.2".parse().unwrap();
    server.set_rate(4 * MB as u64);
    *server.knobs.slow_ip.lock().unwrap() = Some((slow, MB as u64 / 2));
    let dirs = TestDirs::new("twonet");
    let engine = Engine::with_networks(
        dirs.config(3),
        vec![network("fast", "127.0.0.1"), network("slow", "127.0.0.2")],
    )
    .unwrap();

    let id = engine.add(&server.url("/files/both.bin")).unwrap();
    let most = Cell::new(0);
    let done = wait_for(&engine, id, 90, |s| {
        most.set(most.get().max(s.connections));
        completed(s)
    });
    assert_eq!(sha256_file(&done.path), server.sha());
    assert!((4..=6).contains(&most.get()), "3 connections per network, saw {}", most.get());

    let bytes = |id: &str| {
        done.per_network
            .iter()
            .find(|s| s.network == NetworkId(id.into()))
            .map(|s| s.bytes)
            .unwrap_or(0)
    };
    let (f, s) = (bytes("fast"), bytes("slow"));
    assert!(f > 0 && s > 0, "both networks carried bytes: fast {f}, slow {s}");
    assert!(f > s, "the faster network took more blocks: fast {f}, slow {s}");
    let ips = server.stats.ips();
    assert!(ips.get(&fast).copied().unwrap_or(0) > 0 && ips.get(&slow).copied().unwrap_or(0) > 0, "{ips:?}");
    // Slow connections' tails were split or re-issued instead of crawling at 0.5 MB/s each.
    assert!(server.stats.served() < (SIZE as u64) * 5 / 4);
}

#[test]
fn network_joins_and_leaves_mid_download() {
    let server = start(test_data(SIZE));
    server.set_rate(MB as u64);
    let dirs = TestDirs::new("joinleave");
    let mut phone = network("phone", "127.0.0.2");
    phone.enabled = false;
    let engine = Engine::with_networks(dirs.config(2), vec![network("wifi", "127.0.0.1"), phone]).unwrap();
    let share = |s: &rustium_engine::DownloadSnapshot, id: &str| {
        s.per_network.iter().find(|p| p.network == NetworkId(id.into())).map(|p| p.bytes).unwrap_or(0)
    };

    let id = engine.add(&server.url("/files/join.bin")).unwrap();
    let s = wait_for(&engine, id, 30, |s| s.downloaded >= 2 * MB as u64);
    assert_eq!(share(&s, "phone"), 0);

    // "Plug in the phone": it joins the running download by splitting the segments in flight.
    engine.set_network_enabled(&NetworkId("phone".into()), true);
    wait_for(&engine, id, 30, |s| share(s, "phone") > 0);

    // "Unplug Wi-Fi": its connections retire and the phone carries on alone.
    engine.set_network_enabled(&NetworkId("wifi".into()), false);
    std::thread::sleep(Duration::from_millis(1000));
    let before = share(&find(&engine, id), "wifi");
    std::thread::sleep(Duration::from_millis(1000));
    let s = find(&engine, id);
    assert_eq!(share(&s, "wifi"), before, "Wi-Fi stopped carrying bytes");
    assert!(s.connections <= 2, "only the phone's connections: {}", s.connections);

    server.set_rate(0);
    let done = wait_for(&engine, id, 60, completed);
    assert_eq!(sha256_file(&done.path), server.sha());
    assert!(share(&done, "wifi") > 0 && share(&done, "phone") > 0);
}

#[test]
fn server_that_limits_connections() {
    let server = start(test_data(SIZE));
    server.set_rate(4 * MB as u64);
    server.knobs.max_streams.store(2, std::sync::atomic::Ordering::SeqCst);
    let dirs = TestDirs::new("limit");
    let engine = Engine::with_networks(dirs.config(4), vec![network("lo", "127.0.0.1")]).unwrap();

    let id = engine.add(&server.url("/files/limited.bin")).unwrap();
    let done = wait_for(&engine, id, 60, completed);
    assert_eq!(sha256_file(&done.path), server.sha());
    let refused = server.stats.refused.load(std::sync::atomic::Ordering::SeqCst);
    assert!(refused >= 1, "the server did refuse some requests");
    // Refused connections close instead of retrying in a loop.
    assert!(refused <= 6, "refused {refused} times");
}

#[test]
fn queue_and_remove() {
    let server = start(test_data(2 * MB));
    server.set_rate(MB as u64 / 4);
    let dirs = TestDirs::new("queue");
    let mut config = dirs.config(1);
    config.max_active = 1;
    let engine = Engine::with_networks(config, vec![network("lo", "127.0.0.1")]).unwrap();

    let a = engine.add(&server.url("/files/a.bin")).unwrap();
    let b = engine.add(&server.url("/files/b.bin")).unwrap();
    assert!(engine.add("ftp://example.com/x").is_err());
    assert!(engine.add("not a url").is_err());
    std::thread::sleep(Duration::from_millis(300));
    assert_eq!(find(&engine, b).state, DownloadState::Queued);
    assert_eq!(engine.snapshot()[0].id, b, "newest first");

    let running = wait_for(&engine, a, 30, |s| s.state == DownloadState::Downloading && s.downloaded > 0);
    engine.remove(a, true);
    wait_for(&engine, b, 30, |s| s.state == DownloadState::Downloading);
    std::thread::sleep(Duration::from_millis(500));
    assert!(!std::path::Path::new(&format!("{}.part", running.path.display())).exists());
    assert!(engine.snapshot().iter().all(|s| s.id != a));
    server.set_rate(0);
    let done = wait_for(&engine, b, 30, completed);
    assert_eq!(sha256_file(&done.path), server.sha());
}
