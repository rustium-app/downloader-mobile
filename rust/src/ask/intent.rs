//! What a typed or spoken command means. Plain rules over plain words, no
//! model: the words are matched against a few verbs ("pause", "when",
//! "stream"...) and the download is found by its name, its kind ("the
//! movie") or its place ("the last one"). Pure, so every phrase is tested.
//!
//! Copied from the computer app (rustium crates/app/src/ask/intent.rs, feat/ask 9e24901) so the
//! phone follows the same rules; only the engine types and the network list differ.

use crate::snap::{DownloadId, DownloadSnapshot, DownloadState, FileKind, Source};

use super::words::{self, best_likeness, has_any, has_run, is_filler, likeness, name_words, normalize};

/// Something Just ask can do.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Intent {
    PauseAll,
    ResumeAll,
    Pause(DownloadId),
    Resume(DownloadId),
    Cancel(DownloadId),
    /// When one download, or everything, will be done.
    Finish(Option<DownloadId>),
    /// How much is left to download.
    Left,
    /// Download the links on the clipboard.
    DownloadCopied,
    Stream(DownloadId),
    /// Choose what to watch: the stream picker.
    PickStream,
    /// The downloads folder, or one download's file in its folder.
    OpenFolder(Option<DownloadId>),
    /// A speed limit for everything, bytes per second. None: no limit.
    Limit(Option<u64>),
    OnlyWifi,
    EveryNetwork,
    Help,
}

/// A command ready to run, with the words the bar shows for it.
#[derive(Clone, Debug, PartialEq)]
pub struct Command {
    pub intent: Intent,
    pub label: String,
}

/// What was understood: a command, or a short reply saying what is missing.
#[derive(Clone, Debug, PartialEq)]
pub enum Understood {
    Command(Command),
    Unsure(String),
}

/// A network as the commands see it. (The phone's copy of these rules has no engine on the
/// iPhone, so it keeps only what the suggestions need.)
pub struct Net {
    pub wifi: bool,
    pub enabled: bool,
}

/// What the commands can refer to.
pub struct Ctx<'a> {
    pub downloads: &'a [DownloadSnapshot],
    /// The download open in the details panel: "it" and "this".
    pub selected: Option<DownloadId>,
    pub networks: &'a [Net],
    /// The speed limit for everything now, bytes per second (0: none).
    pub limit_bps: u64,
}

const PAUSE: &[&str] = &["pause", "paws", "pose", "pours", "hold", "stop", "halt", "freeze", "suspend"];
const RESUME: &[&str] = &["resume", "continue", "unpause", "restart", "start", "go", "carry", "retry", "resumed"];
const CANCEL: &[&str] = &["cancel", "remove", "delete", "abort", "drop", "discard", "scrap"];
const WHEN: &[&str] = &["when", "finish", "finished", "finishing", "done", "ready", "complete", "eta", "long", "longer"];
const LEFT: &[&str] = &["left", "remaining", "remain", "remains", "pending", "status", "progress", "queue"];
const COPIED: &[&str] = &["copied", "clipboard", "paste", "pasted"];
const STREAM: &[&str] = &["stream", "play", "watch", "cast", "tv", "television", "telly"];
const FOLDER: &[&str] = &["folder", "folders", "directory", "explorer", "finder", "reveal", "location", "where"];
const LIMIT: &[&str] = &["limit", "cap", "throttle", "slow", "slower", "maximum", "max"];
const UNLIMIT: &[&str] = &["unlimited", "unlimit", "remove", "no", "clear", "lift", "without", "unthrottle"];
const WIFI: &[&str] = &["wifi", "wireless", "wlan"];
const ONLY: &[&str] = &["only", "just", "solely"];
const NETWORKS: &[&str] = &["network", "networks", "connections", "connection"];
const EVERY: &[&str] = &["every", "all", "both", "each", "everything", "everyone"];
const HELP: &[&str] = &["help", "commands", "options"];
const KINDS: &[(&str, Kind)] = &[
    ("video", Kind::File(FileKind::Video)),
    ("videos", Kind::File(FileKind::Video)),
    ("movie", Kind::File(FileKind::Video)),
    ("movies", Kind::File(FileKind::Video)),
    ("film", Kind::File(FileKind::Video)),
    ("clip", Kind::File(FileKind::Video)),
    ("episode", Kind::File(FileKind::Video)),
    ("song", Kind::File(FileKind::Music)),
    ("songs", Kind::File(FileKind::Music)),
    ("music", Kind::File(FileKind::Music)),
    ("audio", Kind::File(FileKind::Music)),
    ("track", Kind::File(FileKind::Music)),
    ("album", Kind::File(FileKind::Music)),
    ("podcast", Kind::File(FileKind::Music)),
    ("photo", Kind::File(FileKind::Image)),
    ("photos", Kind::File(FileKind::Image)),
    ("picture", Kind::File(FileKind::Image)),
    ("pictures", Kind::File(FileKind::Image)),
    ("image", Kind::File(FileKind::Image)),
    ("document", Kind::File(FileKind::Document)),
    ("pdf", Kind::File(FileKind::Document)),
    ("archive", Kind::File(FileKind::Archive)),
    ("zip", Kind::File(FileKind::Archive)),
    ("program", Kind::File(FileKind::Program)),
    ("installer", Kind::File(FileKind::Program)),
    ("app", Kind::File(FileKind::Program)),
    ("torrent", Kind::Torrent),
];
const NEWEST: &[&str] = &["last", "latest", "newest", "recent", "new"];
const OLDEST: &[&str] = &["first", "oldest"];
const POINTING: &[&str] = &["it", "this", "that"];

#[derive(Clone, Copy, Debug, PartialEq)]
enum Kind {
    File(FileKind),
    Torrent,
}

/// What a command would rather act on when several downloads fit.
#[derive(Clone, Copy, PartialEq)]
enum Want {
    Running,
    Stopped,
    Unfinished,
    Watchable,
    Any,
}

enum Target {
    One(DownloadId),
    /// No download named: the command is about everything.
    Nothing,
    /// Named, but nothing on the list fits these words.
    Missing(String),
}

/// What `text` asks for, or None when it says nothing yet.
pub fn understand(text: &str, ctx: &Ctx) -> Option<Understood> {
    let said = normalize(text);
    let command = |intent: Intent| Understood::Command(Command { intent, label: label(intent, ctx) });
    if has_run(&said, &["what", "can"]) || has_any(&said, HELP) {
        return Some(command(Intent::Help));
    }
    if said.iter().all(|w| is_filler(w)) {
        return None;
    }
    let target = |want: Want| find(&said, ctx, want);
    let missing = |words: String| Understood::Unsure(format!("No download called \"{words}\" on the list"));

    if has_any(&said, COPIED) {
        return Some(command(Intent::DownloadCopied));
    }
    let limit_words = has_any(&said, LIMIT) || (has_any(&said, &["speed"]) && words::speed(&said).is_some());
    if limit_words || has_run(&said, &["full", "speed"]) {
        if has_any(&said, UNLIMIT) || has_run(&said, &["full", "speed"]) || has_run(&said, &["any", "speed"]) {
            return Some(command(Intent::Limit(None)));
        }
        return Some(match words::speed(&said) {
            Some(bps) => command(Intent::Limit(Some(bps))),
            None => Understood::Unsure("Say a speed too, like \"limit to 2 MB/s\"".into()),
        });
    }
    // "Wi-Fi and Ethernet", "every network": all of them.
    let several = has_any(&said, &["ethernet", "cable", "mobile", "both"]);
    if has_any(&said, WIFI) && !several && (has_any(&said, ONLY) || !has_any(&said, EVERY)) {
        return Some(command(Intent::OnlyWifi));
    }
    if (has_any(&said, NETWORKS) && has_any(&said, EVERY)) || (has_any(&said, WIFI) && several) {
        return Some(command(Intent::EveryNetwork));
    }
    let when = has_any(&said, WHEN) || has_run(&said, &["how", "long"]) || has_run(&said, &["time", "left"]);
    let asks_time = when || has_any(&said, LEFT);
    let opens = said.iter().any(|w| w == "open" || w == "show") && !has_any(&said, STREAM) && !asks_time;
    if has_any(&said, FOLDER) || opens {
        return Some(match target(Want::Any) {
            Target::One(id) => command(Intent::OpenFolder(Some(id))),
            Target::Nothing => command(Intent::OpenFolder(None)),
            Target::Missing(words) => missing(words),
        });
    }
    if has_any(&said, STREAM) || (said.iter().any(|w| w == "phone") && !has_any(&said, NETWORKS)) {
        return Some(match target(Want::Watchable) {
            Target::One(id) => command(Intent::Stream(id)),
            Target::Nothing => command(Intent::PickStream),
            Target::Missing(words) => missing(words),
        });
    }
    if asks_time {
        return Some(match target(Want::Unfinished) {
            Target::One(id) => command(Intent::Finish(Some(id))),
            Target::Nothing if when && !has_any(&said, LEFT) => command(Intent::Finish(None)),
            Target::Nothing => command(Intent::Left),
            Target::Missing(words) => missing(words),
        });
    }
    if has_any(&said, CANCEL) {
        return Some(match target(Want::Unfinished) {
            Target::One(id) => command(Intent::Cancel(id)),
            Target::Nothing => Understood::Unsure("Say which one to cancel, like \"cancel the movie\"".into()),
            Target::Missing(words) => missing(words),
        });
    }
    // "Unpause" is close to "pause" but means the opposite.
    let unpause = said.iter().any(|w| w == "unpause");
    if has_any(&said, PAUSE) && !unpause {
        return Some(match target(Want::Running) {
            Target::One(id) => command(Intent::Pause(id)),
            Target::Nothing => command(Intent::PauseAll),
            Target::Missing(words) => missing(words),
        });
    }
    if has_any(&said, RESUME) || has_run(&said, &["keep", "going"]) {
        return Some(match target(Want::Stopped) {
            Target::One(id) => command(Intent::Resume(id)),
            Target::Nothing => command(Intent::ResumeAll),
            Target::Missing(words) => missing(words),
        });
    }
    // Only a name: say how far along it is.
    if let Target::One(id) = target(Want::Any) {
        return Some(command(Intent::Finish(Some(id))));
    }
    Some(Understood::Unsure("Not sure what to do. Try \"pause all\" or \"what is left\"".into()))
}

/// Every word that belongs to a command rather than to a name. Verbs count
/// when they are near ("pasue" is still "pause").
fn command_word(word: &str) -> bool {
    let verbs: [&[&str]; 9] = [PAUSE, RESUME, CANCEL, WHEN, LEFT, COPIED, STREAM, FOLDER, LIMIT];
    let others: [&[&str]; 7] = [UNLIMIT, WIFI, ONLY, NETWORKS, EVERY, HELP, NEWEST];
    is_filler(word)
        || POINTING.contains(&word)
        || OLDEST.contains(&word)
        || KINDS.iter().any(|(k, _)| *k == word)
        || matches!(
            word,
            "open" | "show" | "speed" | "phone" | "keep" | "going" | "time" | "much" | "long" | "per" | "second" | "full"
                | "any" | "ethernet" | "cable" | "mobile"
        )
        || others.iter().any(|list| list.contains(&word))
        || verbs.iter().any(|list| best_likeness(word, list) >= words::NEAR)
}

fn wants(want: Want, d: &DownloadSnapshot) -> bool {
    let running = matches!(d.state, DownloadState::Queued | DownloadState::Connecting | DownloadState::Downloading);
    match want {
        Want::Running => running,
        Want::Stopped => matches!(d.state, DownloadState::Paused | DownloadState::Failed(_)),
        Want::Unfinished => d.state != DownloadState::Completed,
        Want::Watchable => {
            d.state == DownloadState::Completed && matches!(d.kind, FileKind::Video | FileKind::Music | FileKind::Image)
        }
        Want::Any => true,
    }
}

/// The download the words point at.
fn find(said: &[String], ctx: &Ctx, want: Want) -> Target {
    let kind = said.iter().find_map(|w| KINDS.iter().find(|(k, _)| *k == w.as_str()).map(|(_, kind)| *kind));
    let fits_kind = |d: &DownloadSnapshot| match kind {
        Some(Kind::File(k)) => d.kind == k,
        Some(Kind::Torrent) => d.source == Source::Torrent,
        None => true,
    };
    // The words of a name, with "24.04" as "24" and "04".
    let named: Vec<String> = said
        .iter()
        .filter(|w| !command_word(w))
        .flat_map(|w| w.split(['.', '/']).filter(|p| !p.is_empty()).map(str::to_string).collect::<Vec<_>>())
        .collect();

    if !named.is_empty() {
        // With a name, the kind only helps: "the holiday photos" may be a zip.
        let mut best: Option<(f32, &DownloadSnapshot)> = None;
        for d in ctx.downloads {
            let parts = name_words(&d.file_name);
            let parts: Vec<&str> = parts.iter().map(String::as_str).collect();
            let sum: f32 = named.iter().map(|w| best_likeness(w, &parts)).sum();
            let bonus = if wants(want, d) { 0.05 } else { 0.0 } + if kind.is_some() && fits_kind(d) { 0.05 } else { 0.0 };
            let score = sum / named.len() as f32 + bonus;
            if best.is_none_or(|(b, _)| score > b) {
                best = Some((score, d));
            }
        }
        return match best {
            Some((score, d)) if score >= 0.62 => Target::One(d.id),
            _ => Target::Missing(named.join(" ")),
        };
    }

    let pointing = said.iter().any(|w| POINTING.contains(&w.as_str()));
    let newest = said.iter().any(|w| NEWEST.contains(&w.as_str()));
    let oldest = said.iter().any(|w| OLDEST.contains(&w.as_str()));
    if kind.is_none() && !newest && !oldest {
        let selected = ctx.selected.filter(|id| ctx.downloads.iter().any(|d| d.id == *id));
        return match selected {
            Some(id) if pointing => Target::One(id),
            _ => Target::Nothing,
        };
    }
    // "The movie", "the last one", "the first torrent": newest first unless asked for the first.
    let mut fitting: Vec<&DownloadSnapshot> = ctx.downloads.iter().filter(|d| fits_kind(d)).collect();
    if fitting.iter().any(|d| wants(want, d)) {
        fitting.retain(|d| wants(want, d));
    }
    let pick = if oldest {
        fitting.iter().min_by_key(|d| (d.added_at, d.id))
    } else {
        fitting.iter().max_by_key(|d| (d.added_at, d.id))
    };
    match pick {
        Some(d) => Target::One(d.id),
        None => Target::Missing(said.iter().find(|w| KINDS.iter().any(|(k, _)| *k == w.as_str())).cloned().unwrap_or_default()),
    }
}

/// A download's name, short enough for a reply: no extension, at most 36 letters.
pub fn short_name(name: &str) -> String {
    let stem = match name.rsplit_once('.') {
        Some((stem, ext)) if !stem.is_empty() && ext.len() <= 5 && !ext.chars().all(|c| c.is_ascii_digit()) => stem,
        _ => name,
    };
    if stem.chars().count() <= 36 {
        stem.to_string()
    } else {
        format!("{}...", stem.chars().take(34).collect::<String>().trim_end())
    }
}

fn name_of(id: DownloadId, ctx: &Ctx) -> String {
    ctx.downloads.iter().find(|d| d.id == id).map(|d| short_name(&d.file_name)).unwrap_or_else(|| "that download".into())
}

/// The words the bar shows for a command.
pub fn label(intent: Intent, ctx: &Ctx) -> String {
    let name = |id| name_of(id, ctx);
    match intent {
        Intent::PauseAll => "Pause all".into(),
        Intent::ResumeAll => "Resume all".into(),
        Intent::Pause(id) => format!("Pause {}", name(id)),
        Intent::Resume(id) => format!("Resume {}", name(id)),
        Intent::Cancel(id) => format!("Cancel {}", name(id)),
        Intent::Finish(Some(id)) => format!("When will {} finish", name(id)),
        Intent::Finish(None) => "When will everything finish".into(),
        Intent::Left => "What is left".into(),
        Intent::DownloadCopied => "Download what I copied".into(),
        Intent::Stream(id) => format!("Stream {} to the TV", name(id)),
        Intent::PickStream => "Choose what to watch on a TV or phone".into(),
        Intent::OpenFolder(Some(id)) => format!("Show {} in its folder", name(id)),
        Intent::OpenFolder(None) => "Open the downloads folder".into(),
        Intent::Limit(Some(bps)) => format!("Limit speed to {}", limit(bps)),
        Intent::Limit(None) => "Remove the speed limit".into(),
        Intent::OnlyWifi => "Use only Wi-Fi".into(),
        Intent::EveryNetwork => "Use every network".into(),
        Intent::Help => "What can I say".into(),
    }
}

/// A speed limit in words, as the computer writes it: "2 MB/s", "500 KB/s".
fn limit(bps: u64) -> String {
    let (value, unit) = if bps >= 1_000_000 { (bps as f64 / 1e6, "MB/s") } else { (bps as f64 / 1e3, "KB/s") };
    let text = format!("{value:.2}");
    let text = if text.contains('.') { text.trim_end_matches('0').trim_end_matches('.') } else { text.as_str() };
    format!("{text} {unit}")
}

/// Commands that make sense right now, most useful first: the general ones,
/// then a few for each download, newest first.
fn candidates(ctx: &Ctx) -> Vec<Intent> {
    let running = ctx.downloads.iter().any(|d| wants(Want::Running, d));
    let stopped = ctx.downloads.iter().any(|d| wants(Want::Stopped, d));
    let watchable = ctx.downloads.iter().any(|d| wants(Want::Watchable, d));
    let wifi = ctx.networks.iter().any(|n| n.wifi);
    let others_on = ctx.networks.iter().any(|n| !n.wifi && n.enabled);
    let some_off = ctx.networks.iter().any(|n| !n.enabled);
    let mut out = Vec::new();
    let mut add = |on: bool, intent| {
        if on {
            out.push(intent);
        }
    };
    add(running, Intent::PauseAll);
    add(stopped, Intent::ResumeAll);
    add(true, Intent::Left);
    add(running, Intent::Finish(None));
    add(true, Intent::DownloadCopied);
    add(watchable, Intent::PickStream);
    add(true, Intent::OpenFolder(None));
    add(wifi && others_on, Intent::OnlyWifi);
    add(some_off, Intent::EveryNetwork);
    add(ctx.limit_bps > 0, Intent::Limit(None));
    add(true, Intent::Limit(Some(1_000_000)));
    add(true, Intent::Limit(Some(5_000_000)));
    add(true, Intent::Help);

    let mut recent: Vec<&DownloadSnapshot> = ctx.downloads.iter().collect();
    recent.sort_by_key(|d| (std::cmp::Reverse(wants(Want::Running, d)), std::cmp::Reverse(d.added_at)));
    for d in recent.into_iter().take(16) {
        if wants(Want::Running, d) {
            out.extend([Intent::Pause(d.id), Intent::Finish(Some(d.id)), Intent::Cancel(d.id)]);
        } else if wants(Want::Stopped, d) {
            out.extend([Intent::Resume(d.id), Intent::Cancel(d.id)]);
        } else if wants(Want::Watchable, d) {
            out.push(Intent::Stream(d.id));
        }
        if d.state == DownloadState::Completed {
            out.push(Intent::OpenFolder(Some(d.id)));
        }
    }
    out
}

/// How well what was typed so far fits a command's words, 0 to 1.
fn fit(typed: &[String], label: &str) -> f32 {
    let words: Vec<String> = normalize(label).into_iter().flat_map(|w| name_words(&w)).collect();
    let typed: Vec<&String> = typed.iter().filter(|w| !is_filler(w)).collect();
    if typed.is_empty() {
        return 0.0;
    }
    let total: f32 = typed
        .iter()
        .map(|t| {
            words
                .iter()
                .map(|w| if t.len() < 3 && w.starts_with(t.as_str()) { 0.8 } else { likeness(t, w) })
                .fold(0.0, f32::max)
        })
        .sum();
    let mean = total / typed.len() as f32;
    // Typing the start of the first word ("pau") reads as the command itself.
    let opens = words.first().is_some_and(|w| w.starts_with(typed[0].as_str()));
    mean + if opens { 0.1 } else { 0.0 }
}

/// Up to `max` commands for what is in the bar: what the words mean first,
/// then the commands whose words fit them best. With nothing typed, the
/// commands that make sense right now.
pub fn suggest(text: &str, ctx: &Ctx, max: usize) -> Vec<Command> {
    let make = |intent: Intent| Command { intent, label: label(intent, ctx) };
    let all = candidates(ctx);
    let typed = normalize(text);
    if typed.is_empty() {
        return all.into_iter().filter(|i| !matches!(i, Intent::Limit(_))).take(max).map(make).collect();
    }
    let mut out: Vec<Command> = Vec::new();
    if let Some(Understood::Command(command)) = understand(text, ctx) {
        out.push(command);
    }
    let mut scored: Vec<(f32, usize, Command)> = all
        .into_iter()
        .enumerate()
        .map(|(order, intent)| {
            let command = make(intent);
            (fit(&typed, &command.label), order, command)
        })
        .filter(|(score, _, _)| *score >= 0.6)
        .collect();
    scored.sort_by(|a, b| b.0.total_cmp(&a.0).then(a.1.cmp(&b.1)));
    for (_, _, command) in scored {
        if out.len() >= max {
            break;
        }
        if !out.iter().any(|c| c.intent == command.intent) {
            out.push(command);
        }
    }
    out
}

#[cfg(test)]
#[path = "intent_tests.rs"]
mod tests;
