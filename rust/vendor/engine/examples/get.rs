//! Downloads one URL with live per-network progress.
//!
//!     cargo run -p rustium-engine --example get -- <url> [--dir <folder>]
//!
//! The download list for this tool lives in a temp folder, so it never touches the app's own.

use std::collections::HashMap;
use std::time::{Duration, Instant};
use rustium_engine::{DownloadState, Engine, EngineConfig, NetworkKind};

fn human(bytes: u64) -> String {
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

fn main() -> anyhow::Result<()> {
    let mut args = std::env::args().skip(1);
    let mut url = None;
    let mut dir = None;
    while let Some(a) = args.next() {
        match a.as_str() {
            "--dir" => dir = args.next(),
            _ => url = Some(a),
        }
    }
    let Some(url) = url else {
        eprintln!("usage: get <url> [--dir <folder>]");
        std::process::exit(2);
    };

    let mut config =
        EngineConfig { data_dir: std::env::temp_dir().join("rustium-get"), ..Default::default() };
    if let Some(dir) = dir {
        config.download_dir = dir.into();
    }
    let engine = Engine::new(config.clone())?;

    println!("Networks:");
    let mut names = HashMap::new();
    for n in engine.networks() {
        let kind = match n.kind {
            NetworkKind::WiFi => "Wi-Fi",
            NetworkKind::Ethernet => "Ethernet",
            NetworkKind::Phone => "Phone",
            NetworkKind::Other => "Other",
        };
        println!("  [{}] {} ({kind}, {}) id {}", if n.enabled { "on" } else { "off" }, n.name, n.local_ip, n.id.0);
        names.insert(n.id.clone(), n.name.clone());
    }
    println!("Saving to {}", config.download_dir.display());

    let started = Instant::now();
    // Run again with the same URL after a crash or Ctrl+C, and it resumes from the sidecar.
    let unfinished = engine.snapshot().into_iter().find(|s| {
        s.url == url && matches!(s.state, DownloadState::Paused | DownloadState::Failed(_))
    });
    let id = match unfinished {
        Some(s) => {
            println!("Resuming {} from {}", s.file_name, human(s.downloaded));
            engine.resume(s.id);
            s.id
        }
        None => engine.add(&url)?,
    };
    let mut failed = false;
    loop {
        std::thread::sleep(Duration::from_millis(500));
        let Some(s) = engine.snapshot().into_iter().find(|s| s.id == id) else { break };
        let pct = s.total.filter(|t| *t > 0).map(|t| s.downloaded as f64 * 100.0 / t as f64);
        let nets: Vec<String> = s
            .per_network
            .iter()
            .map(|p| {
                let name = names.get(&p.network).cloned().unwrap_or_else(|| p.network.0.clone());
                format!("{name}: {} @ {}/s", human(p.bytes), human(p.speed_bps))
            })
            .collect();
        println!(
            "{:>6} {:>10} / {:<10} {:>10}/s  eta {:>5}  conns {:>2}  {:?}  | {}",
            pct.map(|p| format!("{p:.1}%")).unwrap_or_else(|| "?".into()),
            human(s.downloaded),
            s.total.map(human).unwrap_or_else(|| "?".into()),
            human(s.speed_bps),
            s.eta_secs.map(|e| format!("{e}s")).unwrap_or_else(|| "-".into()),
            s.connections,
            s.state,
            nets.join("  "),
        );
        match &s.state {
            DownloadState::Completed => {
                let secs = started.elapsed().as_secs_f64();
                println!("\nDone: {} ({}) in {secs:.1} s, average {}/s", s.path.display(), human(s.downloaded), human((s.downloaded as f64 / secs) as u64));
                for p in &s.per_network {
                    let name = names.get(&p.network).cloned().unwrap_or_else(|| p.network.0.clone());
                    println!("  {name}: {}", human(p.bytes));
                }
                engine.remove(id, false);
                break;
            }
            DownloadState::Failed(msg) => {
                println!("\nFailed: {msg} (run again to retry; progress is kept)");
                failed = true;
                break;
            }
            _ => {}
        }
    }
    // Dropping the engine saves every download's progress before the process ends.
    drop(engine);
    if failed {
        std::process::exit(1);
    }
    Ok(())
}
