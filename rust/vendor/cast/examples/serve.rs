//! Manual test: share files, print the browser URLs and any TVs found on the network.
//!
//! ```text
//! cargo +1.100.1 run -p rustium-cast --example serve -- [options] <file>...
//!   --local         listen on 127.0.0.1 only (no firewall prompt, not announced to TVs)
//!   --port=N        preferred port (default 8200)
//!   --seconds=N     stop after N seconds (default: run until Ctrl+C)
//!   --no-discovery  skip SSDP and renderer discovery
//! ```

use std::path::PathBuf;
use std::time::{Duration, Instant};

use rustium_cast::{CastConfig, CastServer};

fn main() -> anyhow::Result<()> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let flag = |name: &str| args.iter().any(|a| a == name);
    let value = |name: &str| {
        args.iter()
            .find_map(|a| a.strip_prefix(name))
            .and_then(|v| v.parse::<u64>().ok())
    };
    let files: Vec<PathBuf> = args
        .iter()
        .filter(|a| !a.starts_with("--"))
        .map(PathBuf::from)
        .collect();

    let mut config = if flag("--local") {
        CastConfig {
            port: 8200,
            network_discovery: true,
            ..CastConfig::loopback()
        }
    } else {
        CastConfig::default()
    };
    if let Some(p) = value("--port=").and_then(|p| u16::try_from(p).ok()) {
        config.port = p;
    }
    if flag("--no-discovery") {
        config.network_discovery = false;
    }
    let seconds = value("--seconds=");

    println!("Starting \"{}\" ...", config.server_name);
    let server = CastServer::start(config)?;
    for f in files {
        match server.share(f.clone(), None) {
            Ok(item) => {
                println!("Shared  {} ({}, {} bytes)", item.title, item.mime, item.size);
                println!("        file:   {}", item.url);
                if let Some(page) = server.page_url(&item.id) {
                    println!("        player: {page}");
                }
            }
            Err(e) => eprintln!("Could not share {}: {e:#}", f.display()),
        }
    }
    println!("\nOpen this on a phone, TV browser or laptop on the same Wi-Fi:");
    for url in server.home_urls() {
        println!("  {url}");
    }
    println!("\nLooking for TVs (DLNA renderers)...");

    let started = Instant::now();
    let mut last: Vec<String> = Vec::new();
    loop {
        std::thread::sleep(Duration::from_secs(1));
        let now: Vec<String> = server
            .renderers()
            .iter()
            .map(|r| {
                let model = r.model.as_deref().unwrap_or("unknown model");
                format!("{} [{model}] at {} (id {})", r.name, r.ip, r.id)
            })
            .collect();
        if now != last {
            println!("Renderers found: {}", now.len());
            for r in &now {
                println!("  {r}");
            }
            last = now;
        }
        if seconds.is_some_and(|s| started.elapsed() >= Duration::from_secs(s)) {
            break;
        }
    }
    if last.is_empty() {
        println!("No renderers answered.");
    }
    server.shutdown();
    println!("Stopped.");
    Ok(())
}
