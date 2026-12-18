//! MIME types, media kinds, browser support hints and DLNA protocol info.

use std::path::Path;

/// Broad kind of a shared file, used for icons, UPnP classes and player choice.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub(crate) enum MediaKind {
    Video,
    Audio,
    Image,
    Other,
}

impl MediaKind {
    pub fn from_mime(mime: &str) -> Self {
        if mime.starts_with("video/") {
            MediaKind::Video
        } else if mime.starts_with("audio/") {
            MediaKind::Audio
        } else if mime.starts_with("image/") {
            MediaKind::Image
        } else {
            MediaKind::Other
        }
    }

    /// Short CSS/filter key.
    pub fn key(self) -> &'static str {
        match self {
            MediaKind::Video => "video",
            MediaKind::Audio => "audio",
            MediaKind::Image => "image",
            MediaKind::Other => "other",
        }
    }

    pub fn label(self) -> &'static str {
        match self {
            MediaKind::Video => "Video",
            MediaKind::Audio => "Music",
            MediaKind::Image => "Photo",
            MediaKind::Other => "File",
        }
    }

    pub fn upnp_class(self) -> &'static str {
        match self {
            MediaKind::Video => "object.item.videoItem",
            MediaKind::Audio => "object.item.audioItem.musicTrack",
            MediaKind::Image => "object.item.imageItem.photo",
            MediaKind::Other => "object.item",
        }
    }
}

/// MIME type for a file path. The common media types are fixed here so TVs get the names they
/// expect; anything else falls back to `mime_guess`.
pub(crate) fn mime_for_path(path: &Path) -> String {
    let ext = path
        .extension()
        .and_then(|e| e.to_str())
        .map(|e| e.to_ascii_lowercase())
        .unwrap_or_default();
    let known = match ext.as_str() {
        "mp4" | "m4v" => "video/mp4",
        "mkv" => "video/x-matroska",
        "webm" => "video/webm",
        "avi" => "video/x-msvideo",
        "mov" => "video/quicktime",
        "ts" | "m2ts" | "mts" => "video/mp2t",
        "mpg" | "mpeg" => "video/mpeg",
        "wmv" => "video/x-ms-wmv",
        "flv" => "video/x-flv",
        "3gp" => "video/3gpp",
        "mp3" => "audio/mpeg",
        "m4a" => "audio/mp4",
        "flac" => "audio/flac",
        "wav" => "audio/wav",
        "aac" => "audio/aac",
        "ogg" | "oga" | "opus" => "audio/ogg",
        "wma" => "audio/x-ms-wma",
        "jpg" | "jpeg" => "image/jpeg",
        "png" => "image/png",
        "webp" => "image/webp",
        "gif" => "image/gif",
        "bmp" => "image/bmp",
        _ => "",
    };
    if known.is_empty() {
        mime_guess::from_path(path).first_or_octet_stream().to_string()
    } else {
        known.to_string()
    }
}

/// How likely a typical browser (Chrome, Safari, a TV browser) can play a type.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum BrowserSupport {
    /// Plays almost everywhere.
    Good,
    /// Plays in some browsers or only with some codecs (mkv, mov): try, with a hint.
    Partial,
    /// Usually fails (avi, wmv, ts): show advice first, offer "try anyway".
    Poor,
}

pub(crate) fn browser_support(mime: &str) -> BrowserSupport {
    match mime {
        "video/mp4" | "video/webm" | "audio/mpeg" | "audio/mp4" | "audio/aac" | "audio/flac"
        | "audio/wav" | "audio/ogg" | "image/jpeg" | "image/png" | "image/webp" | "image/gif"
        | "image/bmp" => BrowserSupport::Good,
        "video/x-matroska" | "video/quicktime" | "video/3gpp" => BrowserSupport::Partial,
        m if m.starts_with("image/") => BrowserSupport::Partial,
        _ => BrowserSupport::Poor,
    }
}

/// DLNA flags: streaming transfer, background transfer, connection stall, DLNA 1.5.
const FLAGS_AV: &str = "01700000000000000000000000000000";
/// DLNA flags: interactive transfer, background transfer, connection stall, DLNA 1.5.
const FLAGS_IMAGE: &str = "00F00000000000000000000000000000";

fn dlna_profile(mime: &str) -> Option<&'static str> {
    match mime {
        "audio/mpeg" => Some("MP3"),
        "image/jpeg" => Some("JPEG_LRG"),
        "image/png" => Some("PNG_LRG"),
        _ => None,
    }
}

/// Value of the `contentFeatures.dlna.org` header and the 4th field of protocolInfo.
/// OP=01 means byte seeking (Range) is supported, time seeking is not.
pub(crate) fn content_features(mime: &str) -> String {
    let flags = if MediaKind::from_mime(mime) == MediaKind::Image {
        FLAGS_IMAGE
    } else {
        FLAGS_AV
    };
    let pn = dlna_profile(mime)
        .map(|p| format!("DLNA.ORG_PN={p};"))
        .unwrap_or_default();
    format!("{pn}DLNA.ORG_OP=01;DLNA.ORG_CI=0;DLNA.ORG_FLAGS={flags}")
}

/// UPnP `res@protocolInfo` for a MIME type.
pub(crate) fn protocol_info(mime: &str) -> String {
    format!("http-get:*:{mime}:{}", content_features(mime))
}

/// Value of `transferMode.dlna.org` when the client did not ask for one.
pub(crate) fn transfer_mode(mime: &str) -> &'static str {
    if MediaKind::from_mime(mime) == MediaKind::Image {
        "Interactive"
    } else {
        "Streaming"
    }
}

/// MIME types listed in ConnectionManager GetProtocolInfo (Source).
pub(crate) const SOURCE_MIMES: &[&str] = &[
    "video/mp4",
    "video/x-matroska",
    "video/webm",
    "video/x-msvideo",
    "video/quicktime",
    "video/mp2t",
    "video/mpeg",
    "audio/mpeg",
    "audio/mp4",
    "audio/flac",
    "audio/wav",
    "audio/aac",
    "image/jpeg",
    "image/png",
    "image/webp",
    "image/gif",
];

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn mime_table() {
        let cases = [
            ("a.mp4", "video/mp4"),
            ("a.MKV", "video/x-matroska"),
            ("a.webm", "video/webm"),
            ("a.avi", "video/x-msvideo"),
            ("a.mov", "video/quicktime"),
            ("a.ts", "video/mp2t"),
            ("a.mp3", "audio/mpeg"),
            ("a.m4a", "audio/mp4"),
            ("a.flac", "audio/flac"),
            ("a.wav", "audio/wav"),
            ("a.aac", "audio/aac"),
            ("a.jpg", "image/jpeg"),
            ("a.jpeg", "image/jpeg"),
            ("a.png", "image/png"),
            ("a.webp", "image/webp"),
            ("a.gif", "image/gif"),
        ];
        for (name, want) in cases {
            assert_eq!(mime_for_path(Path::new(name)), want, "{name}");
        }
        assert_eq!(mime_for_path(Path::new("a.unknownext")), "application/octet-stream");
    }

    #[test]
    fn dlna_features() {
        let v = content_features("video/mp4");
        assert!(v.contains("DLNA.ORG_OP=01"));
        assert!(v.ends_with(FLAGS_AV));
        assert!(content_features("audio/mpeg").starts_with("DLNA.ORG_PN=MP3;"));
        assert!(content_features("image/jpeg").ends_with(FLAGS_IMAGE));
        assert_eq!(
            protocol_info("video/x-matroska"),
            format!("http-get:*:video/x-matroska:{}", content_features("video/x-matroska"))
        );
        assert_eq!(transfer_mode("image/png"), "Interactive");
        assert_eq!(transfer_mode("video/mp4"), "Streaming");
    }

    #[test]
    fn support_levels() {
        assert_eq!(browser_support("video/mp4"), BrowserSupport::Good);
        assert_eq!(browser_support("video/x-matroska"), BrowserSupport::Partial);
        assert_eq!(browser_support("video/x-msvideo"), BrowserSupport::Poor);
    }
}
