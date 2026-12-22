//! Just ask on the phone: what a typed or spoken command means, worked out by the same
//! plain-word rules as the computer (`crate::ask`). The screens run the command through the
//! same code as its button, and word the reply.

use crate::ask::intent::{self, Ctx, Intent, Net, Understood};
use crate::snap::DownloadId;
use flutter_rust_bridge::frb;

/// A command to run.
#[derive(Debug, Clone)]
pub struct AskCommand {
    /// pause_all, resume_all, pause, resume, cancel, finish, left, copied, stream,
    /// pick_stream, folder, limit, only_wifi, every_network or help.
    pub action: String,
    /// The download it is about, by the app's key ("e12"); None for all of them.
    pub job: Option<String>,
    /// That download's name, short enough for a reply.
    pub name: Option<String>,
    /// "limit": bytes per second, or None for no limit.
    pub bps: Option<i64>,
}

/// What was understood: a command, or (in English, as on the computer) what is missing.
#[derive(Debug, Clone)]
pub struct AskReply {
    pub command: Option<AskCommand>,
    pub unsure: Option<String>,
}

fn with_ctx<R>(selected: Option<String>, limit_bps: i64, f: impl FnOnce(&Ctx, &[(String, crate::snap::DownloadSnapshot)]) -> R) -> R {
    let keyed = crate::dash_imp::keyed();
    let downloads: Vec<_> = keyed.iter().map(|(_, d)| d.clone()).collect();
    let selected = selected.and_then(|k| keyed.iter().find(|(key, _)| *key == k).map(|(_, d)| d.id));
    let networks = networks();
    let ctx = Ctx { downloads: &downloads, selected, networks: &networks, limit_bps: limit_bps.max(0) as u64 };
    f(&ctx, &keyed)
}

fn networks() -> Vec<Net> {
    #[cfg(not(target_os = "ios"))]
    if let Some(e) = crate::backend::try_engine() {
        return e.networks().into_iter().map(|n| Net { wifi: n.kind == rustium_engine::NetworkKind::WiFi, enabled: n.enabled }).collect();
    }
    Vec::new()
}

fn command(i: Intent, keyed: &[(String, crate::snap::DownloadSnapshot)]) -> AskCommand {
    let about = |id: DownloadId| keyed.iter().find(|(_, d)| d.id == id).map(|(k, d)| (k.clone(), intent::short_name(&d.file_name)));
    let (action, id, bps) = match i {
        Intent::PauseAll => ("pause_all", None, None),
        Intent::ResumeAll => ("resume_all", None, None),
        Intent::Pause(id) => ("pause", Some(id), None),
        Intent::Resume(id) => ("resume", Some(id), None),
        Intent::Cancel(id) => ("cancel", Some(id), None),
        Intent::Finish(id) => ("finish", id, None),
        Intent::Left => ("left", None, None),
        Intent::DownloadCopied => ("copied", None, None),
        Intent::Stream(id) => ("stream", Some(id), None),
        Intent::PickStream => ("pick_stream", None, None),
        Intent::OpenFolder(id) => ("folder", id, None),
        Intent::Limit(bps) => ("limit", None, bps.map(|b| b as i64)),
        Intent::OnlyWifi => ("only_wifi", None, None),
        Intent::EveryNetwork => ("every_network", None, None),
        Intent::Help => ("help", None, None),
    };
    let found = id.and_then(about);
    AskCommand { action: action.into(), job: found.as_ref().map(|f| f.0.clone()), name: found.map(|f| f.1), bps }
}

/// What `text` asks for; None while it says nothing yet. `selected`: the download open on
/// screen ("it", "this"). `limit_bps`: the speed limit now, 0 for none.
#[frb(sync)]
pub fn ask_understand(text: String, selected: Option<String>, limit_bps: i64) -> Option<AskReply> {
    with_ctx(selected, limit_bps, |ctx, keyed| {
        intent::understand(&text, ctx).map(|u| match u {
            Understood::Command(c) => AskReply { command: Some(command(c.intent, keyed)), unsure: None },
            Understood::Unsure(why) => AskReply { command: None, unsure: Some(why) },
        })
    })
}

/// Up to `max` commands for what is typed so far; with nothing typed, the ones that make
/// sense right now.
#[frb(sync)]
pub fn ask_suggest(text: String, selected: Option<String>, limit_bps: i64, max: u32) -> Vec<AskCommand> {
    with_ctx(selected, limit_bps, |ctx, keyed| {
        intent::suggest(&text, ctx, max as usize).into_iter().map(|c| command(c.intent, keyed)).collect()
    })
}
