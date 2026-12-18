//! JNI calls for the Kotlin side (`app.rustium.downloader.RustCore`): the network watcher hands
//! over Wi-Fi and mobile data, and the foreground service reads progress for its notification
//! and runs its Pause all / Resume all buttons, also while no Flutter screen exists.

use jni::objects::{JClass, JString};
use jni::sys::{jboolean, jstring, JNI_FALSE, JNI_TRUE};
use jni::JNIEnv;
use serde::Deserialize;
use rustium_engine::{DownloadState, ExternalNetwork, NetworkKind};

#[derive(Deserialize)]
struct NetWire {
    id: String,
    name: String,
    /// wifi, cell or ethernet.
    kind: String,
    handle: u64,
    #[serde(default)]
    ipv4: Option<String>,
    #[serde(default)]
    ipv6: bool,
}

/// `RustCore.setNetworks(json)`: the networks downloads may use, best first.
#[no_mangle]
pub extern "system" fn Java_app_rustium_downloader_RustCore_setNetworks(
    mut env: JNIEnv,
    _class: JClass,
    json: JString,
) {
    let Ok(text) = env.get_string(&json) else { return };
    let text: String = text.into();
    let Ok(list) = serde_json::from_str::<Vec<NetWire>>(&text) else { return };
    let Some(engine) = crate::backend::try_engine() else { return };
    let nets = list
        .into_iter()
        .map(|n| ExternalNetwork {
            id: n.id,
            name: n.name,
            kind: match n.kind.as_str() {
                "wifi" => NetworkKind::WiFi,
                "cell" => NetworkKind::Phone,
                "ethernet" => NetworkKind::Ethernet,
                _ => NetworkKind::Other,
            },
            handle: n.handle,
            ipv4: n.ipv4.and_then(|ip| ip.parse().ok()),
            ipv6: n.ipv6,
        })
        .collect();
    engine.set_external_networks(nets);
}

/// `RustCore.isStarted()`: the engine runs in this process.
#[no_mangle]
pub extern "system" fn Java_app_rustium_downloader_RustCore_isStarted(_env: JNIEnv, _class: JClass) -> jboolean {
    if crate::backend::try_engine().is_some() {
        JNI_TRUE
    } else {
        JNI_FALSE
    }
}

/// `RustCore.summary()`: JSON for the notification, or "" before the engine starts.
#[no_mangle]
pub extern "system" fn Java_app_rustium_downloader_RustCore_summary(env: JNIEnv, _class: JClass) -> jstring {
    let text = crate::backend::try_engine().map(summary).unwrap_or_default();
    env.new_string(text).map(|s| s.into_raw()).unwrap_or(std::ptr::null_mut())
}

#[no_mangle]
pub extern "system" fn Java_app_rustium_downloader_RustCore_pauseAll(_env: JNIEnv, _class: JClass) {
    if let Some(e) = crate::backend::try_engine() {
        e.pause_all();
    }
}

#[no_mangle]
pub extern "system" fn Java_app_rustium_downloader_RustCore_resumeAll(_env: JNIEnv, _class: JClass) {
    if let Some(e) = crate::backend::try_engine() {
        e.resume_all();
    }
}

fn summary(engine: &rustium_engine::Engine) -> String {
    let list = engine.snapshot();
    let running: Vec<_> = list
        .iter()
        .filter(|s| matches!(s.state, DownloadState::Downloading | DownloadState::Connecting))
        .collect();
    let queued = list.iter().filter(|s| s.state == DownloadState::Queued).count();
    let paused = list.iter().filter(|s| s.state == DownloadState::Paused).count();
    let (mut have, mut all) = (0u64, 0u64);
    for s in &running {
        if let Some(t) = s.total {
            have += s.downloaded.min(t);
            all += t;
        }
    }
    let eta = running.iter().filter_map(|s| s.eta_secs).max();
    serde_json::json!({
        "active": running.len(),
        "queued": queued,
        "paused": paused,
        "down": engine.total_speed_bps(),
        "up": engine.total_upload_bps(),
        "have": have,
        "all": all,
        "eta": eta,
        "first": running.first().map(|s| s.file_name.clone()),
    })
    .to_string()
}
