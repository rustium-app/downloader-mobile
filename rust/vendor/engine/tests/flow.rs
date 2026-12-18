//! The traffic flow in a download's details: bytes per connection for web downloads, bytes
//! per peer for torrents. All local: a throttled HTTP server and a seeder on 127.0.0.1.

mod common;

use common::seeder::seed;
use common::*;
use std::cell::RefCell;
use rustium_engine::{DownloadState, Engine, NetworkId, PeerFlow};

#[test]
fn web_download_counts_bytes_per_connection() {
    let server = start(test_data(16 * MB));
    server.set_rate(MB as u64);
    let dirs = TestDirs::new("flowweb");
    let engine = Engine::with_networks(dirs.config(4), vec![network("lo", "127.0.0.1")]).unwrap();

    let id = engine.add(&server.url("/files/flow.bin")).unwrap();
    wait_for(&engine, id, 60, |s| s.downloaded >= 3 * MB as u64 && s.connections >= 4);
    let d = engine.details(id).unwrap();
    let open: Vec<_> = d.connections.iter().filter(|c| c.open).collect();
    assert_eq!(open.len(), 4, "one entry per open connection: {:?}", d.connections);
    assert!(open.iter().all(|c| c.network == NetworkId("lo".into())));
    let numbers: Vec<u32> = d.connections.iter().map(|c| c.number).collect();
    assert_eq!(numbers, (1..=d.connections.len() as u32).collect::<Vec<_>>(), "numbered in order");
    assert!(open.iter().all(|c| c.bytes > 0), "every connection brought data: {:?}", d.connections);
    assert!(open.iter().any(|c| c.speed_bps > 0));
    assert!(d.peer_flow.is_empty(), "no peers for a web download");

    // The bytes per connection add up to what arrived (within what is still in flight).
    let s = find(&engine, id);
    let sum: u64 = d.connections.iter().map(|c| c.bytes).sum();
    assert!(sum <= s.downloaded + 2 * MB as u64 && sum + 2 * MB as u64 >= s.downloaded, "sum {sum} vs {}", s.downloaded);

    // Paused, the last run's flow stays, at rest.
    engine.pause(id);
    wait_for(&engine, id, 10, |s| s.state == DownloadState::Paused);
    let at_rest = engine.details(id).unwrap().connections;
    assert!(!at_rest.is_empty());
    assert!(at_rest.iter().all(|c| !c.open && c.speed_bps == 0));
    assert!(at_rest.iter().map(|c| c.bytes).sum::<u64>() >= sum);
    engine.remove(id, true);
}

#[test]
fn torrent_counts_bytes_per_peer() {
    let dirs = TestDirs::new("flowtorrent");
    let data = seeded_data(6 * MB, 21);
    let seeder = seed(&dirs.root.join("seed"), "film.mkv", &[("film.mkv", data)], Some(MB as u32));
    let engine = Engine::with_networks(dirs.config(4), vec![network("lo", "127.0.0.1")]).unwrap();
    engine.set_torrent_dht(false);

    let id = engine.add(&seeder.magnet("film.mkv")).unwrap();
    let seen: RefCell<Vec<PeerFlow>> = RefCell::new(Vec::new());
    wait_for(&engine, id, 60, |s| {
        if let Some(d) = engine.details(id) {
            if d.peer_flow.iter().any(|p| p.down_bps > 0) {
                *seen.borrow_mut() = d.peer_flow.clone();
            }
        }
        !seen.borrow().is_empty() || s.state == DownloadState::Completed
    });
    let peers = seen.into_inner();
    assert!(!peers.is_empty(), "a peer with a speed while downloading");
    let seeder_peer = &peers[0];
    assert!(seeder_peer.addr.starts_with("127.0.0.1:"), "{seeder_peer:?}");
    assert!(seeder_peer.down_bytes > 0);
    assert!(engine.details(id).unwrap().connections.is_empty(), "no web connections for a torrent");

    // Paused, the peers stay listed with their bytes, at rest.
    engine.pause(id);
    wait_for(&engine, id, 10, |s| s.state == DownloadState::Paused);
    let at_rest = engine.details(id).unwrap().peer_flow;
    assert!(!at_rest.is_empty());
    assert!(at_rest.iter().all(|p| p.down_bps == 0 && p.up_bps == 0));
    assert!(at_rest.iter().any(|p| p.down_bytes > 0));
    engine.remove(id, true);
}
