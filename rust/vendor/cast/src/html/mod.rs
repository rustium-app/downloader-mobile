//! Browser pages: the home list and a player page per item. Black, in Rustium's
//! colours and icons, large and easy to use with a TV remote.

mod assets;

use crate::items::{human_size, Entry};
use crate::mime::{browser_support, BrowserSupport, MediaKind};
use crate::state::State;
use crate::xml::escape as esc;

use assets::{app_icon, favicon, icon, icon_with_class, kind_icon, wordmark, CSS, HOME_JS, NAV_JS, PLAYER_JS};

fn page(title: &str, body: &str, script: &str) -> String {
    format!(
        "<!DOCTYPE html><html lang=\"en\"><head><meta charset=\"utf-8\">\
<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\
<meta name=\"color-scheme\" content=\"dark\"><title>{title}</title>\
<link rel=\"icon\" href=\"{icon}\"><style>{CSS}</style></head>\
<body><div class=\"wrap\">{body}</div><script>{NAV_JS}{script}</script></body></html>",
        icon = favicon(),
    )
}

/// Escaped text in which the word "Rustium" is the brand's wordmark.
fn branded(text: &str) -> String {
    let text = esc(text);
    let mark = format!("<span class=\"wm\" role=\"img\" aria-label=\"Rustium\">{}</span>", wordmark());
    text.replace("Rustium", &mark)
}

fn meta_line(e: &Entry) -> String {
    format!(
        "{} \u{b7} {} \u{b7} {}",
        e.kind().label(),
        e.ext_label(),
        human_size(e.size)
    )
}

/// The home page listing every shared item.
pub(crate) fn home_page(state: &State) -> String {
    let items = state.library.list();
    let name = esc(&state.server_name);
    let heading = branded(&state.server_name);
    let count = |k: MediaKind| items.iter().filter(|e| e.kind() == k).count();
    let kinds = [
        (MediaKind::Video, "Videos"),
        (MediaKind::Audio, "Music"),
        (MediaKind::Image, "Photos"),
        (MediaKind::Other, "Other"),
    ];
    let present: Vec<_> = kinds.iter().filter(|(k, _)| count(*k) > 0).collect();

    let mut tabs = String::new();
    if present.len() > 1 {
        tabs.push_str(&format!(
            "<button class=\"btn\" type=\"button\" data-filter=\"all\" aria-pressed=\"true\">All <span class=\"count\">{}</span></button>",
            items.len()
        ));
        for (k, label) in &present {
            tabs.push_str(&format!(
                "<button class=\"btn\" type=\"button\" data-filter=\"{}\" aria-pressed=\"false\">{}{label} <span class=\"count\">{}</span></button>",
                k.key(),
                kind_icon(k.key()),
                count(*k)
            ));
        }
    }

    let mut cards = String::new();
    for e in &items {
        let kind = e.kind();
        let thumb = if kind == MediaKind::Image {
            format!("<img src=\"{}\" alt=\"\" loading=\"lazy\">", esc(&e.media_path()))
        } else {
            kind_icon(kind.key())
        };
        cards.push_str(&format!(
            "<li data-kind=\"{k}\"><a class=\"card k-{k}\" href=\"{href}\"><span class=\"thumb\">{thumb}</span>\
<span class=\"info\"><span class=\"title\">{title}</span><span class=\"meta\">{meta}</span></span></a></li>",
            k = kind.key(),
            href = esc(&e.page_path()),
            title = esc(&e.title),
            meta = esc(&meta_line(e)),
        ));
    }

    let summary = match items.len() {
        0 => "Nothing shared yet".to_string(),
        1 => "1 file to play".to_string(),
        n => format!("{n} files to play"),
    };
    let list = if items.is_empty() {
        format!(
            "<div class=\"empty\"><p class=\"big\">Nothing shared yet</p>\
<p>{}</p><p><a class=\"btn primary\" href=\"/\">Refresh</a></p></div>",
            branded("Files you share from Rustium on this computer will appear here.")
        )
    } else {
        format!("<ul class=\"grid\">{cards}</ul>")
    };
    let body = format!(
        "<header class=\"top\"><div class=\"brand\">{logo}\
<div><h1>{heading}</h1><p class=\"sub\">{summary}. Open this page on any phone, tablet or TV on your Wi-Fi.</p></div></div>\
<a class=\"btn\" href=\"/\">Refresh</a></header>\
<nav class=\"tabs\" aria-label=\"Filter\">{tabs}</nav><main>{list}</main>",
        logo = app_icon(),
    );
    page(&name, &body, HOME_JS)
}

/// Previous and next items in list order, whatever their kind. The app shares
/// a pick in reverse, so list order (newest first) is the order it was picked in.
fn neighbours(items: &[Entry], e: &Entry) -> (Option<Entry>, Option<Entry>) {
    let Some(i) = items.iter().position(|x| x.id == e.id) else {
        return (None, None);
    };
    let prev = if i > 0 { items.get(i - 1).cloned() } else { None };
    (prev, items.get(i + 1).cloned())
}

fn note_html(state: &State, e: &Entry, abs_url: &str, playable: bool, hidden: bool) -> String {
    let dl = esc(&format!("{}?download=1", e.media_path()));
    let fname = esc(&e.file_name);
    let hidden_attr = if hidden { " hidden" } else { "" };
    if !playable {
        return format!(
            "<div class=\"note\" id=\"note\"{hidden_attr}><h2>{warn}This file can't be previewed here</h2>\
<p>Download it to open it on this device.</p><div class=\"controls\">\
<a class=\"btn primary\" href=\"{dl}\" download=\"{fname}\">{down}Download to this device</a></div></div>",
            warn = icon("warning"),
            down = icon("download"),
        );
    }
    let what = if e.kind() == MediaKind::Image { "show" } else { "play" };
    format!(
        "<div class=\"note\" id=\"note\"{hidden_attr}><h2>{warn}This browser may not {what} {ext} files</h2>\
<p>Watch it on the TV instead: open the TV's media app (it may be called Media Player, Media Server or DLNA), \
choose <b>{server}</b>, then pick this file.</p>\
<p>Or open VLC on a phone or laptop, choose Open Network Stream and paste this link:</p>\
<input class=\"link-box\" id=\"link\" readonly value=\"{url}\" aria-label=\"Link to this file\">\
<div class=\"controls\"><button class=\"btn primary\" id=\"copy\" type=\"button\">{link}Copy link</button>\
<button class=\"btn\" id=\"try\" type=\"button\">Try playing here anyway</button></div></div>",
        ext = esc(&e.ext_label()),
        server = esc(&state.server_name),
        url = esc(abs_url),
        warn = icon("warning"),
        link = icon("link"),
    )
}

/// Player page for one item. `abs_base` is `http://host:port` as the client reached us.
pub(crate) fn player_page(state: &State, e: &Entry, abs_base: &str) -> String {
    let kind = e.kind();
    let support = browser_support(&e.mime);
    let poor = support == BrowserSupport::Poor;
    let src = esc(&e.media_path());
    let dl = esc(&format!("{}?download=1", e.media_path()));
    let title = esc(&e.title);
    let abs_url = format!("{abs_base}{}", e.media_path());
    let stage_hidden = if poor { " hidden" } else { "" };
    let autoplay = if poor { " preload=\"none\"" } else { " autoplay preload=\"metadata\"" };

    let stage = match kind {
        MediaKind::Video => format!(
            "<div class=\"stage\" id=\"stage\"{stage_hidden}><video id=\"m\" src=\"{src}\" controls playsinline{autoplay}></video></div>"
        ),
        MediaKind::Audio => format!(
            "<div class=\"stage audio\" id=\"stage\"{stage_hidden}><div class=\"big-icon\">{}</div>\
<audio id=\"m\" src=\"{src}\" controls{autoplay}></audio></div>",
            icon("music")
        ),
        MediaKind::Image => format!(
            "<div class=\"stage\" id=\"stage\"{stage_hidden}><img id=\"pic\" src=\"{src}\" alt=\"{title}\"></div>"
        ),
        MediaKind::Other => String::new(),
    };
    let media_controls = match kind {
        MediaKind::Video | MediaKind::Audio => {
            let fs = if kind == MediaKind::Video {
                "<button class=\"btn\" id=\"fs\" type=\"button\">Full screen</button>"
            } else {
                ""
            };
            // Play and Pause each have their icon; the page shows the one that fits.
            format!(
                "<div class=\"controls\" id=\"ctl\"{stage_hidden}><button class=\"btn primary\" id=\"pp\" type=\"button\" data-playing=\"0\">\
{play}{pause}<span class=\"lbl\">Play</span></button>\
<button class=\"btn\" id=\"rw\" type=\"button\"><span class=\"arrow\">&lsaquo;</span>Back 10 s</button>\
<button class=\"btn\" id=\"ff\" type=\"button\">Forward 30 s<span class=\"arrow\">&rsaquo;</span></button>{fs}</div>",
                play = icon_with_class("play", "i i-play"),
                pause = icon_with_class("pause", "i i-pause"),
            )
        }
        _ => String::new(),
    };
    let note = note_html(state, e, &abs_url, kind != MediaKind::Other, !poor && kind != MediaKind::Other);
    let hint = if support == BrowserSupport::Partial && kind != MediaKind::Image {
        "<p class=\"hint\" id=\"hint\">If the picture or sound is missing, this browser can't decode the file. \
Use the TV's media app or VLC instead.</p>"
    } else {
        ""
    };

    let items = state.library.list();
    let (prev, next) = neighbours(&items, e);
    let photos = items.iter().all(|x| x.kind() == MediaKind::Image);
    let noun = if photos { " photo" } else { "" };
    let mut nav = String::new();
    // Several files can play one after another, in the order they were picked:
    // the script moves on when a video or song ends, or after a while on a
    // photo. Photos alone are a slideshow, which goes from the last back to
    // the first; anything else stops at the end.
    if prev.is_some() || next.is_some() {
        let (play, stop) = if photos { ("Play slideshow", "Stop slideshow") } else { ("Play all in order", "Stop playing in order") };
        nav.push_str(&format!(
            "<button class=\"btn primary\" id=\"show\" type=\"button\" data-play=\"{play}\" data-stop=\"{stop}\">{}<span class=\"lbl\">{play}</span></button>",
            icon("stream")
        ));
        if photos {
            if let Some(first) = items.iter().find(|x| x.id != e.id) {
                nav.push_str(&format!("<a id=\"first\" hidden href=\"{}\"></a>", esc(&first.page_path())));
            }
        }
    }
    if let Some(p) = prev {
        nav.push_str(&format!(
            "<a class=\"btn\" href=\"{}\"><span class=\"arrow\">&larr;</span>Previous{noun}</a>",
            esc(&p.page_path())
        ));
    }
    if let Some(n) = next {
        nav.push_str(&format!(
            "<a class=\"btn\" id=\"next\" href=\"{}\">Next{noun}<span class=\"arrow\">&rarr;</span></a>",
            esc(&n.page_path())
        ));
    }
    let download = if kind == MediaKind::Other {
        String::new()
    } else {
        format!(
            "<a class=\"btn\" id=\"dl\" href=\"{dl}\" download=\"{}\">{}Download to this device</a>",
            esc(&e.file_name),
            icon("download")
        )
    };

    // Title sits in the top bar so the video and its buttons fit on one TV screen.
    let body = format!(
        "<header class=\"bar\"><a class=\"btn\" href=\"/\">&larr; All files</a>\
<div class=\"head\"><h1 class=\"title\">{title}</h1><p class=\"meta\">{meta}</p></div></header>\
<main class=\"player\">{stage}{note}\
{media_controls}<div class=\"controls\">{download}{nav}</div>{hint}\
<p class=\"status\" id=\"status\" role=\"status\" aria-live=\"polite\"></p></main>",
        meta = esc(&meta_line(e)),
    );
    page(&format!("{title} - {}", esc(&state.server_name)), &body, PLAYER_JS)
}

/// Shown for `/play/<id>` when the item is no longer shared.
pub(crate) fn gone_page(state: &State) -> String {
    let body = format!(
        "<div class=\"empty\"><p class=\"big\">This file is no longer shared</p>\
<p>{}</p><p><a class=\"btn primary\" href=\"/\">See all files</a></p></div>",
        branded("It may have been removed in Rustium.")
    );
    page(&esc(&state.server_name), &body, "")
}
