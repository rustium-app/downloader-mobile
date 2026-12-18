//! HTTP media serving: Range, HEAD, MIME, DLNA headers, 404s, traversal, pages.

mod common;

use common::{get, path_of, pattern, request, Fixture};
use rustium_cast::ItemId;

const LEN: usize = 1000;

#[test]
fn server_handle_is_send_sync_clone() {
    fn check<T: Send + Sync + Clone + 'static>() {}
    check::<rustium_cast::CastServer>();
}

fn shared(fx: &Fixture, name: &str) -> (rustium_cast::SharedItem, String) {
    let item = fx.server.share(fx.file(name, LEN), None).unwrap();
    let path = path_of(&item.url);
    (item, path)
}

#[test]
fn full_get_streams_whole_file_with_dlna_headers() {
    let fx = Fixture::new();
    let (_, path) = shared(&fx, "clip.mp4");
    let r = get(fx.addr, &path);
    assert_eq!(r.status, 200);
    assert_eq!(r.body, pattern(LEN));
    assert_eq!(r.header("content-length"), Some("1000"));
    assert_eq!(r.header("content-type"), Some("video/mp4"));
    assert_eq!(r.header("accept-ranges"), Some("bytes"));
    assert_eq!(r.header("transferMode.dlna.org"), Some("Streaming"));
    let cf = r.header("contentFeatures.dlna.org").unwrap();
    assert!(cf.contains("DLNA.ORG_OP=01"), "{cf}");
    assert!(cf.contains("DLNA.ORG_FLAGS=0170"), "{cf}");
}

#[test]
fn range_first_hundred_bytes() {
    let fx = Fixture::new();
    let (_, path) = shared(&fx, "clip.mp4");
    let r = request(fx.addr, "GET", &path, &[("Range", "bytes=0-99")], "");
    assert_eq!(r.status, 206);
    assert_eq!(r.header("content-range"), Some("bytes 0-99/1000"));
    assert_eq!(r.header("content-length"), Some("100"));
    assert_eq!(r.body, pattern(LEN)[..100].to_vec());
}

#[test]
fn range_open_ended_and_suffix() {
    let fx = Fixture::new();
    let (_, path) = shared(&fx, "clip.mp4");
    let full = pattern(LEN);

    let r = request(fx.addr, "GET", &path, &[("Range", "bytes=900-")], "");
    assert_eq!(r.status, 206);
    assert_eq!(r.header("content-range"), Some("bytes 900-999/1000"));
    assert_eq!(r.body, full[900..].to_vec());

    let r = request(fx.addr, "GET", &path, &[("Range", "bytes=-100")], "");
    assert_eq!(r.status, 206);
    assert_eq!(r.header("content-range"), Some("bytes 900-999/1000"));
    assert_eq!(r.body, full[900..].to_vec());

    let r = request(fx.addr, "GET", &path, &[("Range", "bytes=250-499")], "");
    assert_eq!(r.status, 206);
    assert_eq!(r.body, full[250..500].to_vec());

    // End past the file is clamped.
    let r = request(fx.addr, "GET", &path, &[("Range", "bytes=990-5000")], "");
    assert_eq!(r.status, 206);
    assert_eq!(r.header("content-range"), Some("bytes 990-999/1000"));
    assert_eq!(r.body.len(), 10);
}

#[test]
fn invalid_ranges_give_416() {
    let fx = Fixture::new();
    let (_, path) = shared(&fx, "clip.mp4");
    for bad in ["bytes=5000-", "bytes=1000-", "bytes=50-10", "bytes=abc", "bytes=-0"] {
        let r = request(fx.addr, "GET", &path, &[("Range", bad)], "");
        assert_eq!(r.status, 416, "{bad}");
        assert_eq!(r.header("content-range"), Some("bytes */1000"), "{bad}");
        assert!(r.body.is_empty(), "{bad}");
    }
}

#[test]
fn head_matches_get_without_body() {
    let fx = Fixture::new();
    let (_, path) = shared(&fx, "clip.mp4");
    let r = request(fx.addr, "HEAD", &path, &[], "");
    assert_eq!(r.status, 200);
    assert_eq!(r.header("content-length"), Some("1000"));
    assert_eq!(r.header("content-type"), Some("video/mp4"));
    assert_eq!(r.header("accept-ranges"), Some("bytes"));
    assert!(r.header("contentFeatures.dlna.org").is_some());
    assert!(r.body.is_empty());

    let r = request(fx.addr, "HEAD", &path, &[("Range", "bytes=0-99")], "");
    assert_eq!(r.status, 206);
    assert_eq!(r.header("content-length"), Some("100"));
    assert!(r.body.is_empty());
}

#[test]
fn mime_types_served() {
    let fx = Fixture::new();
    let cases = [
        ("film.mkv", "video/x-matroska", "Streaming"),
        ("song.mp3", "audio/mpeg", "Streaming"),
        ("song.flac", "audio/flac", "Streaming"),
        ("pic.jpg", "image/jpeg", "Interactive"),
        ("pic.webp", "image/webp", "Interactive"),
        ("old.avi", "video/x-msvideo", "Streaming"),
    ];
    for (name, mime, mode) in cases {
        let (item, path) = shared(&fx, name);
        assert_eq!(item.mime, mime);
        let r = get(fx.addr, &path);
        assert_eq!(r.status, 200, "{name}");
        assert_eq!(r.header("content-type"), Some(mime), "{name}");
        assert_eq!(r.header("transferMode.dlna.org"), Some(mode), "{name}");
    }
    let (_, path) = shared(&fx, "song2.mp3");
    let r = get(fx.addr, &path);
    assert!(r.header("contentFeatures.dlna.org").unwrap().starts_with("DLNA.ORG_PN=MP3;"));
}

#[test]
fn unknown_id_and_unshared_give_404() {
    let fx = Fixture::new();
    let (item, path) = shared(&fx, "clip.mp4");
    assert_eq!(get(fx.addr, "/media/0123456789abcdef/clip.mp4").status, 404);
    assert_eq!(get(fx.addr, "/play/0123456789abcdef").status, 404);
    assert_eq!(get(fx.addr, "/nothing-here").status, 404);
    fx.server.unshare(&item.id);
    assert_eq!(get(fx.addr, &path).status, 404);
    assert_eq!(get(fx.addr, &format!("/play/{}", item.id)).status, 404);
}

#[test]
fn traversal_attempts_are_rejected() {
    let fx = Fixture::new();
    let secret = fx.file("secret.txt", 64);
    let (item, _) = shared(&fx, "clip.mp4");
    let secret_name = secret.file_name().unwrap().to_string_lossy().into_owned();
    let attempts = [
        "/media/../secret.txt".to_string(),
        "/media/..%2fsecret.txt".to_string(),
        "/media/%2e%2e/%2e%2e/secret.txt".to_string(),
        format!("/media/..%5c..%5c{secret_name}"),
        "/../secret.txt".to_string(),
        "/%2e%2e/secret.txt".to_string(),
        format!("/{}", secret.display().to_string().replace('\\', "/")),
        format!("/media/{}", &item.id.as_str()[..8]),
        format!("/media/{}%00/x", item.id),
        "/dlna/../secret.txt".to_string(),
    ];
    for target in &attempts {
        let r = get(fx.addr, target);
        assert!(r.status == 404 || r.status == 400, "{target} gave {}", r.status);
        assert_ne!(r.body, pattern(64), "{target} leaked the secret");
    }
    // Request targets without a leading slash never reach a file.
    for target in ["secret.txt", "../secret.txt", "media/../secret.txt"] {
        let r = get(fx.addr, target);
        assert!(r.status == 404 || r.status == 400, "{target} gave {}", r.status);
        assert_ne!(r.body, pattern(64), "{target} leaked the secret");
    }
    // The file-name part is cosmetic: tricks there still only serve the shared file.
    let r = get(fx.addr, &format!("/media/{}/..%2F..%2F{secret_name}", item.id));
    assert_eq!(r.status, 200);
    assert_eq!(r.body, pattern(LEN));
}

#[test]
fn share_is_idempotent_and_urls_are_encoded() {
    let fx = Fixture::new();
    let path = fx.file("My Film (2024).mp4", LEN);
    let a = fx.server.share(path.clone(), None).unwrap();
    let b = fx.server.share(path.clone(), Some("Better title".into())).unwrap();
    assert_eq!(a.id, b.id);
    assert_eq!(a.title, "My Film (2024)");
    assert_eq!(b.title, "Better title");
    assert_eq!(fx.server.items().len(), 1);
    let want = format!("http://127.0.0.1:{}/media/{}/My%20Film%20%282024%29.mp4", fx.addr.port(), a.id);
    assert_eq!(a.url, want);
    assert_eq!(a.size, LEN as u64);
    assert_eq!(get(fx.addr, &path_of(&a.url)).body, pattern(LEN));
    assert!(fx.server.share(fx.dir.join("missing.mp4"), None).is_err());
    assert!(fx.server.share(fx.dir.clone(), None).is_err());
    assert_eq!(fx.server.home_urls(), vec![format!("http://127.0.0.1:{}/", fx.addr.port())]);
    assert_eq!(
        fx.server.page_url(&a.id),
        Some(format!("http://127.0.0.1:{}/play/{}", fx.addr.port(), a.id))
    );
    assert_eq!(fx.server.page_url(&ItemId::from("nope")), None);
}

#[test]
fn download_link_sets_attachment() {
    let fx = Fixture::new();
    let (_, path) = shared(&fx, "clip.mp4");
    let r = get(fx.addr, &format!("{path}?download=1"));
    assert_eq!(r.status, 200);
    let cd = r.header("content-disposition").unwrap();
    assert!(cd.starts_with("attachment;"), "{cd}");
    assert!(cd.contains("filename*=UTF-8''clip.mp4"), "{cd}");
    assert!(get(fx.addr, &path).header("content-disposition").is_none());
}

#[test]
fn home_and_player_pages() {
    let fx = Fixture::new();
    let empty = get(fx.addr, "/");
    assert_eq!(empty.status, 200);
    assert!(empty.text().contains("Nothing shared yet"));

    let (video, _) = shared(&fx, "clip.mp4");
    let (avi, _) = shared(&fx, "old.avi");
    let (song, _) = shared(&fx, "track.mp3");
    let pic = fx
        .server
        .share(fx.file("photo.jpg", LEN), Some("<b>photo</b>".into()))
        .unwrap();
    let home = get(fx.addr, "/");
    assert_eq!(home.status, 200);
    assert!(home.header("content-type").unwrap().starts_with("text/html"));
    assert!(home.header("content-security-policy").is_some());
    let html = home.text();
    assert!(html.contains("<title>Rustium Test &amp; Co</title>"));
    for id in [&video.id, &avi.id, &song.id, &pic.id] {
        assert!(html.contains(&format!("href=\"/play/{id}\"")), "{id}");
    }
    assert!(html.contains("&lt;b&gt;photo&lt;/b&gt;"), "titles are escaped");
    assert!(!html.contains("<b>photo</b>"));
    assert!(html.contains("data-filter=\"video\""));
    assert!(!html.contains('\u{2014}'), "no em dashes");

    let page = get(fx.addr, &format!("/play/{}", video.id)).text();
    assert!(page.contains("<video id=\"m\""));
    assert!(page.contains(" autoplay"));
    assert!(page.contains("Download to this device"));
    assert!(page.contains("?download=1"));
    assert!(page.contains("1000 bytes"));

    let page = get(fx.addr, &format!("/play/{}", avi.id)).text();
    assert!(page.contains("This browser may not play AVI files"));
    assert!(page.contains("VLC"));
    assert!(page.contains(&format!("http://{}/media/{}/old.avi", fx.addr, avi.id)));
    assert!(!page.contains(" autoplay"));

    assert!(get(fx.addr, &format!("/play/{}", song.id)).text().contains("<audio id=\"m\""));
    assert!(get(fx.addr, &format!("/play/{}", pic.id)).text().contains("<img id=\"pic\""));
    let head = request(fx.addr, "HEAD", "/", &[], "");
    assert_eq!(head.status, 200);
    assert!(head.body.is_empty());
}

#[test]
fn file_deleted_after_sharing_gives_404() {
    let fx = Fixture::new();
    let (item, path) = shared(&fx, "gone.mp4");
    std::fs::remove_file(&item.path).unwrap();
    assert_eq!(get(fx.addr, &path).status, 404);
}

#[test]
fn large_file_streams_in_chunks() {
    let fx = Fixture::new();
    let len = 3 * 1024 * 1024 + 17;
    let path = fx.dir.join("big.mp4");
    std::fs::write(&path, pattern(len)).unwrap();
    let item = fx.server.share(path, None).unwrap();
    let r = get(fx.addr, &path_of(&item.url));
    assert_eq!(r.status, 200);
    assert_eq!(r.body.len(), len);
    assert_eq!(r.body, pattern(len));
    let r = request(fx.addr, "GET", &path_of(&item.url), &[("Range", "bytes=2000000-")], "");
    assert_eq!(r.status, 206);
    assert_eq!(r.body, pattern(len)[2_000_000..].to_vec());
}
