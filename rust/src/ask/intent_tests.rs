use std::path::PathBuf;

use crate::snap::{DownloadId, DownloadSnapshot, DownloadState, FileKind, Source};

use super::{Ctx, Intent, Net, Understood, short_name, suggest, understand};

fn item(id: u64, name: &str, kind: FileKind, state: DownloadState, added: u64) -> DownloadSnapshot {
    DownloadSnapshot {
        id: DownloadId(id),
        url: format!("https://example.com/{name}"),
        file_name: name.into(),
        path: PathBuf::from(name),
        kind,
        total: Some(1_000_000_000),
        downloaded: 400_000_000,
        speed_bps: if state == DownloadState::Downloading { 2_000_000 } else { 0 },
        eta_secs: if state == DownloadState::Downloading { Some(300) } else { None },
        state,
        resumable: true,
        connections: 4,
        per_network: Vec::new(),
        added_at: added,
        source: Source::Http,
        peers: 0,
        upload_bps: 0,
        checking: false,
        forced: false,
        down_limit_bps: 0,
        up_limit_bps: 0,
        connections_limit: None,
    }
}

fn list() -> Vec<DownloadSnapshot> {
    let mut torrent = item(5, "debian-13.8.0-amd64-netinst.iso", FileKind::Archive, DownloadState::Downloading, 50);
    torrent.source = Source::Torrent;
    vec![
        item(1, "ubuntu-24.04.1-desktop-amd64.iso", FileKind::Archive, DownloadState::Downloading, 10),
        item(2, "Big_Buck_Bunny_1080p.mp4", FileKind::Video, DownloadState::Completed, 20),
        item(3, "lofi-beats-vol2.mp3", FileKind::Music, DownloadState::Paused, 30),
        item(4, "Holiday Photos 2026.zip", FileKind::Archive, DownloadState::Failed("timed out".into()), 40),
        torrent,
        item(6, "Sintel.2010.720p.mkv", FileKind::Video, DownloadState::Completed, 60),
    ]
}

fn networks() -> Vec<Net> {
    vec![Net { wifi: true, enabled: true }, Net { wifi: false, enabled: true }]
}

fn intent(text: &str) -> Intent {
    let downloads = list();
    let networks = networks();
    let ctx = Ctx { downloads: &downloads, selected: Some(DownloadId(3)), networks: &networks, limit_bps: 0 };
    match understand(text, &ctx) {
        Some(Understood::Command(c)) => c.intent,
        other => panic!("{text:?} gave {other:?}"),
    }
}

fn unsure(text: &str) -> String {
    let downloads = list();
    let ctx = Ctx { downloads: &downloads, selected: None, networks: &[], limit_bps: 0 };
    match understand(text, &ctx) {
        Some(Understood::Unsure(reply)) => reply,
        other => panic!("{text:?} gave {other:?}"),
    }
}

#[test]
fn everything_at_once() {
    assert_eq!(intent("pause all"), Intent::PauseAll);
    assert_eq!(intent("Stop the downloads."), Intent::PauseAll);
    assert_eq!(intent("pause everything please"), Intent::PauseAll);
    assert_eq!(intent("resume all"), Intent::ResumeAll);
    assert_eq!(intent("Continue the downloads"), Intent::ResumeAll);
    assert_eq!(intent("keep going"), Intent::ResumeAll);
    assert_eq!(intent("unpause everything"), Intent::ResumeAll);
}

#[test]
fn one_download_by_its_name() {
    assert_eq!(intent("pause ubuntu"), Intent::Pause(DownloadId(1)));
    assert_eq!(intent("Pause the Ubuntu download."), Intent::Pause(DownloadId(1)));
    assert_eq!(intent("pasue ubunto"), Intent::Pause(DownloadId(1)));
    assert_eq!(intent("resume lofi beats"), Intent::Resume(DownloadId(3)));
    assert_eq!(intent("cancel debian"), Intent::Cancel(DownloadId(5)));
    assert_eq!(intent("retry the holiday photos"), Intent::Resume(DownloadId(4)));
    assert_eq!(intent("pause 24.04"), Intent::Pause(DownloadId(1)));
}

#[test]
fn one_download_by_kind_or_place() {
    assert_eq!(intent("pause the torrent"), Intent::Pause(DownloadId(5)));
    assert_eq!(intent("stream the movie to the tv"), Intent::Stream(DownloadId(6)));
    assert_eq!(intent("play the first video on the TV"), Intent::Stream(DownloadId(2)));
    // "It" is the download open in the details panel.
    assert_eq!(intent("pause it"), Intent::Pause(DownloadId(3)));
    assert_eq!(intent("when will it finish"), Intent::Finish(Some(DownloadId(3))));
}

#[test]
fn questions() {
    assert_eq!(intent("When will Ubuntu finish?"), Intent::Finish(Some(DownloadId(1))));
    assert_eq!(intent("how long for debian"), Intent::Finish(Some(DownloadId(5))));
    assert_eq!(intent("when will everything be done"), Intent::Finish(None));
    assert_eq!(intent("What's left?"), Intent::Left);
    assert_eq!(intent("what is left"), Intent::Left);
    assert_eq!(intent("how much is remaining"), Intent::Left);
    assert_eq!(intent("what can you do"), Intent::Help);
    assert_eq!(intent("show me what is left"), Intent::Left);
}

#[test]
fn the_rest_of_the_list() {
    assert_eq!(intent("download what I copied"), Intent::DownloadCopied);
    assert_eq!(intent("paste the link"), Intent::DownloadCopied);
    assert_eq!(intent("stream big buck bunny to the TV"), Intent::Stream(DownloadId(2)));
    assert_eq!(intent("watch sintel"), Intent::Stream(DownloadId(6)));
    assert_eq!(intent("stream to the tv"), Intent::PickStream);
    assert_eq!(intent("open the folder"), Intent::OpenFolder(None));
    assert_eq!(intent("show sintel in the folder"), Intent::OpenFolder(Some(DownloadId(6))));
    assert_eq!(intent("where is big buck bunny"), Intent::OpenFolder(Some(DownloadId(2))));
    assert_eq!(intent("set a speed limit of 2 MB/s"), Intent::Limit(Some(2_000_000)));
    assert_eq!(intent("limit speed to five hundred kilobytes"), Intent::Limit(Some(500_000)));
    assert_eq!(intent("cap it at 3"), Intent::Limit(Some(3_000_000)));
    assert_eq!(intent("remove the speed limit"), Intent::Limit(None));
    assert_eq!(intent("full speed"), Intent::Limit(None));
    assert_eq!(intent("use only Wi-Fi"), Intent::OnlyWifi);
    assert_eq!(intent("wifi only"), Intent::OnlyWifi);
    assert_eq!(intent("use every network"), Intent::EveryNetwork);
    assert_eq!(intent("use wifi and ethernet"), Intent::EveryNetwork);
}

#[test]
fn says_what_is_missing() {
    assert!(unsure("pause the spaceship movie").contains("spaceship"));
    assert!(unsure("cancel").contains("which one"));
    assert!(unsure("set a speed limit").contains("speed"));
    assert!(unsure("bake a cake").starts_with("Not sure"));
    let downloads = list();
    let ctx = Ctx { downloads: &downloads, selected: None, networks: &[], limit_bps: 0 };
    assert_eq!(understand("   ", &ctx), None);
    assert_eq!(understand("the", &ctx), None);
}

#[test]
fn suggestions_follow_the_typing() {
    let downloads = list();
    let networks = networks();
    let ctx = Ctx { downloads: &downloads, selected: None, networks: &networks, limit_bps: 0 };
    let empty = suggest("", &ctx, 6);
    assert_eq!(empty.len(), 6);
    assert_eq!(empty[0].intent, Intent::PauseAll);

    let pau = suggest("pau", &ctx, 6);
    assert_eq!(pau[0].intent, Intent::PauseAll);
    assert!(pau.iter().any(|c| c.intent == Intent::Pause(DownloadId(1))));

    let ubu = suggest("ubu", &ctx, 6);
    assert!(ubu.iter().take(3).any(|c| c.intent == Intent::Pause(DownloadId(1))));

    let limit = suggest("limit 2", &ctx, 6);
    assert_eq!(limit[0].intent, Intent::Limit(Some(2_000_000)));
    assert_eq!(limit[0].label, "Limit speed to 2 MB/s");

    let wifi = suggest("wi", &ctx, 6);
    assert!(wifi.iter().any(|c| c.intent == Intent::OnlyWifi));

    // Labels never repeat a command.
    let all = suggest("s", &ctx, 20);
    for (i, a) in all.iter().enumerate() {
        assert!(all[i + 1..].iter().all(|b| b.intent != a.intent));
    }
}

#[test]
fn short_names_for_replies() {
    assert_eq!(short_name("Big_Buck_Bunny_1080p.mp4"), "Big_Buck_Bunny_1080p");
    assert_eq!(short_name("ubuntu-24.04"), "ubuntu-24.04");
    assert_eq!(short_name("a-very-long-file-name-that-goes-on-and-on-forever.iso"), "a-very-long-file-name-that-goes-on...");
}
