//! File names: from Content-Disposition or the URL, made safe for Windows, made unique.

use crate::types::FileKind;
use percent_encoding::percent_decode_str;
use std::path::{Path, PathBuf};
use url::Url;

pub(crate) const FALLBACK_NAME: &str = "download";
/// Longest name kept (characters), leaving room for " (n)" and ".part.rustium".
const MAX_NAME_CHARS: usize = 180;
const MAX_EXT_CHARS: usize = 16;

/// Splits `content-disposition` parameters on `;`, honouring quoted strings.
fn parameters(value: &str) -> Vec<(String, String, bool)> {
    let mut out = Vec::new();
    let mut parts = Vec::new();
    let mut cur = String::new();
    let mut quoted = false;
    let mut escaped = false;
    for c in value.chars() {
        if escaped {
            cur.push(c);
            escaped = false;
            continue;
        }
        match c {
            '\\' if quoted => {
                cur.push(c);
                escaped = true;
            }
            '"' => {
                quoted = !quoted;
                cur.push(c);
            }
            ';' if !quoted => parts.push(std::mem::take(&mut cur)),
            _ => cur.push(c),
        }
    }
    parts.push(cur);
    for part in parts {
        let Some((k, v)) = part.split_once('=') else { continue };
        let key = k.trim().to_ascii_lowercase();
        let v = v.trim();
        if v.len() >= 2 && v.starts_with('"') && v.ends_with('"') {
            let mut s = String::new();
            let mut esc = false;
            for c in v[1..v.len() - 1].chars() {
                if esc || c != '\\' {
                    s.push(c);
                    esc = false;
                } else {
                    esc = true;
                }
            }
            out.push((key, s, true));
        } else {
            out.push((key, v.to_string(), false));
        }
    }
    out
}

/// RFC 5987 `charset'lang'percent-encoded` value.
fn decode_ext_value(value: &str) -> Option<String> {
    let mut it = value.splitn(3, '\'');
    let charset = it.next()?.trim().to_ascii_lowercase();
    let _lang = it.next()?;
    let encoded = it.next()?;
    let bytes: Vec<u8> = percent_decode_str(encoded).collect();
    match charset.as_str() {
        "utf-8" | "utf8" | "" => String::from_utf8(bytes).ok(),
        "iso-8859-1" | "latin1" | "us-ascii" => Some(bytes.iter().map(|&b| b as char).collect()),
        _ => None,
    }
}

/// Plain `filename=` values are sometimes percent-encoded UTF-8; decode only when that is valid.
fn maybe_percent_decoded(value: &str) -> String {
    if value.contains('%') {
        if let Ok(s) = percent_decode_str(value).decode_utf8() {
            return s.into_owned();
        }
    }
    value.to_string()
}

/// The last path component of a name a server suggested ("../x/y.zip" gives "y.zip").
fn base_name(name: &str) -> String {
    name.rsplit(['/', '\\']).next().unwrap_or("").to_string()
}

/// File name from a Content-Disposition header (filename* wins over filename).
pub(crate) fn from_disposition(value: &str) -> Option<String> {
    let params = parameters(value);
    let ext = params
        .iter()
        .find(|(k, _, _)| k == "filename*")
        .and_then(|(_, v, _)| decode_ext_value(v));
    let plain = || {
        params
            .iter()
            .find(|(k, v, _)| k == "filename" && !v.trim().is_empty())
            .map(|(_, v, _)| maybe_percent_decoded(v))
    };
    let name = base_name(&ext.or_else(plain)?);
    let name = name.trim();
    (!name.is_empty()).then(|| name.to_string())
}

/// The last non-empty path segment of a URL, percent-decoded.
pub(crate) fn from_url(url: &Url) -> Option<String> {
    let seg = url.path_segments()?.rfind(|s| !s.is_empty())?;
    let decoded = percent_decode_str(seg).decode_utf8_lossy().into_owned();
    let name = base_name(&decoded);
    let name = name.trim();
    (!name.is_empty()).then(|| name.to_string())
}

fn is_reserved(stem: &str) -> bool {
    let upper = stem.trim_end().to_uppercase();
    if matches!(upper.as_str(), "CON" | "PRN" | "AUX" | "NUL" | "CONIN$" | "CONOUT$") {
        return true;
    }
    for prefix in ["COM", "LPT"] {
        if let Some(rest) = upper.strip_prefix(prefix) {
            let mut chars = rest.chars();
            if let (Some(c), None) = (chars.next(), chars.next()) {
                if c.is_ascii_digit() || matches!(c, '\u{b9}' | '\u{b2}' | '\u{b3}') {
                    return true;
                }
            }
        }
    }
    false
}

/// Splits "name.ext" into ("name", ".ext"), keeping double extensions like ".tar.gz" whole.
pub(crate) fn split_ext(name: &str) -> (&str, &str) {
    let lower = name.to_ascii_lowercase();
    for double in [".tar.gz", ".tar.xz", ".tar.bz2", ".tar.zst"] {
        if lower.ends_with(double) && name.len() > double.len() {
            let cut = name.len() - double.len();
            return (&name[..cut], &name[cut..]);
        }
    }
    match name.rfind('.') {
        Some(i) if i > 0 && name.len() - i <= MAX_EXT_CHARS + 1 => (&name[..i], &name[i..]),
        _ => (name, ""),
    }
}

/// Makes a server-supplied name safe as one Windows path component.
pub(crate) fn sanitize(name: &str) -> String {
    let mut s: String = name
        .chars()
        .map(|c| match c {
            '<' | '>' | ':' | '"' | '/' | '\\' | '|' | '?' | '*' => '_',
            c if c.is_control() => '_',
            c => c,
        })
        .collect();
    s = s.trim().trim_end_matches(['.', ' ']).trim_start().to_string();
    if s.is_empty() || s.chars().all(|c| c == '.') {
        return FALLBACK_NAME.to_string();
    }
    let stem = s.split('.').next().unwrap_or("");
    if is_reserved(stem) {
        s.insert(0, '_');
    }
    if s.chars().count() > MAX_NAME_CHARS {
        let (stem, ext) = split_ext(&s);
        let keep = MAX_NAME_CHARS.saturating_sub(ext.chars().count());
        s = stem.chars().take(keep).collect::<String>() + ext;
    }
    s
}

/// The download's working file: "name.ext.part".
pub(crate) fn part_path(target: &Path) -> PathBuf {
    let mut s = target.as_os_str().to_owned();
    s.push(".part");
    PathBuf::from(s)
}

/// The completed-block map next to it: "name.ext.part.rustium".
pub(crate) fn sidecar_path(target: &Path) -> PathBuf {
    let mut s = target.as_os_str().to_owned();
    s.push(".part.rustium");
    PathBuf::from(s)
}

/// The first of "name.ext", "name (1).ext", "name (2).ext"... in `dir` for which `free` holds.
pub(crate) fn unique_path(dir: &Path, name: &str, free: impl Fn(&Path) -> bool) -> PathBuf {
    let (stem, ext) = split_ext(name);
    for n in 0..10_000u32 {
        let candidate = if n == 0 {
            dir.join(name)
        } else {
            dir.join(format!("{stem} ({n}){ext}"))
        };
        if free(&candidate) {
            return candidate;
        }
    }
    dir.join(format!("{stem} ({}){ext}", crate::speed::unix_now()))
}

/// Like `unique_path` for a folder: "Name", "Name (1)"... (dots in a folder name are not an
/// extension).
pub(crate) fn unique_folder(dir: &Path, name: &str, free: impl Fn(&Path) -> bool) -> PathBuf {
    for n in 0..10_000u32 {
        let candidate = if n == 0 { dir.join(name) } else { dir.join(format!("{name} ({n})")) };
        if free(&candidate) {
            return candidate;
        }
    }
    dir.join(format!("{name} ({})", crate::speed::unix_now()))
}

/// Whether nothing on disk occupies `path` or its working files.
pub(crate) fn free_on_disk(path: &Path) -> bool {
    !path.exists() && !part_path(path).exists() && !sidecar_path(path).exists()
}

pub(crate) fn file_kind(name: &str) -> FileKind {
    let ext = match name.rfind('.') {
        Some(i) => name[i + 1..].to_ascii_lowercase(),
        None => String::new(),
    };
    match ext.as_str() {
        "mp4" | "mkv" | "avi" | "mov" | "wmv" | "flv" | "webm" | "m4v" | "mpg" | "mpeg" | "3gp"
        | "ts" | "m2ts" | "vob" => FileKind::Video,
        "mp3" | "flac" | "wav" | "aac" | "ogg" | "m4a" | "wma" | "opus" | "alac" | "aiff" => {
            FileKind::Music
        }
        "pdf" | "doc" | "docx" | "xls" | "xlsx" | "ppt" | "pptx" | "txt" | "rtf" | "odt" | "ods"
        | "odp" | "epub" | "csv" | "md" | "mobi" => FileKind::Document,
        "zip" | "rar" | "7z" | "tar" | "gz" | "bz2" | "xz" | "tgz" | "zst" | "iso" | "cab"
        | "lz" | "lzma" => FileKind::Archive,
        "exe" | "msi" | "msix" | "msixbundle" | "appx" | "apk" | "dmg" | "pkg" | "deb" | "rpm"
        | "appimage" | "bat" | "cmd" => FileKind::Program,
        "jpg" | "jpeg" | "png" | "gif" | "bmp" | "webp" | "svg" | "tif" | "tiff" | "ico"
        | "heic" | "avif" => FileKind::Image,
        _ => FileKind::Other,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn disposition_plain_and_quoted() {
        assert_eq!(from_disposition("attachment; filename=report.pdf").as_deref(), Some("report.pdf"));
        assert_eq!(
            from_disposition(r#"attachment; filename="report; final.pdf""#).as_deref(),
            Some("report; final.pdf")
        );
        assert_eq!(
            from_disposition(r#"attachment; filename="a \"b\".txt""#).as_deref(),
            Some(r#"a "b".txt"#)
        );
        assert_eq!(from_disposition("inline").as_deref(), None);
        assert_eq!(from_disposition(r#"attachment; filename="../../evil.exe""#).as_deref(), Some("evil.exe"));
    }

    #[test]
    fn disposition_rfc5987_wins() {
        assert_eq!(
            from_disposition(
                "attachment; filename=\"fallback.txt\"; filename*=UTF-8''%E2%82%AC%20rates.txt"
            )
            .as_deref(),
            Some("\u{20ac} rates.txt")
        );
        assert_eq!(
            from_disposition("attachment; filename*=iso-8859-1'en'%A3%20rates.txt").as_deref(),
            Some("\u{a3} rates.txt")
        );
        assert_eq!(
            from_disposition("attachment; filename=%E6%96%87%E4%BB%B6.zip").as_deref(),
            Some("\u{6587}\u{4ef6}.zip")
        );
    }

    #[test]
    fn url_names() {
        let u = Url::parse("https://proof.ovh.net/files/100Mb.dat").unwrap();
        assert_eq!(from_url(&u).as_deref(), Some("100Mb.dat"));
        let u = Url::parse("https://x.test/a/My%20File%20(1).zip?x=1").unwrap();
        assert_eq!(from_url(&u).as_deref(), Some("My File (1).zip"));
        let u = Url::parse("https://x.test/").unwrap();
        assert_eq!(from_url(&u), None);
        let u = Url::parse("https://x.test/dir/").unwrap();
        assert_eq!(from_url(&u).as_deref(), Some("dir"));
    }

    #[test]
    fn windows_sanitizing() {
        assert_eq!(sanitize("a<b>c:d\"e|f?g*h.txt"), "a_b_c_d_e_f_g_h.txt");
        assert_eq!(sanitize("CON"), "_CON");
        assert_eq!(sanitize("con.txt"), "_con.txt");
        assert_eq!(sanitize("LPT1.log"), "_LPT1.log");
        assert_eq!(sanitize("COM10.log"), "COM10.log");
        assert_eq!(sanitize("name. . "), "name");
        assert_eq!(sanitize("..."), FALLBACK_NAME);
        assert_eq!(sanitize("  "), FALLBACK_NAME);
        assert_eq!(sanitize("tab\there"), "tab_here");
        let long = format!("{}.zip", "x".repeat(400));
        let s = sanitize(&long);
        assert!(s.ends_with(".zip") && s.chars().count() <= MAX_NAME_CHARS);
    }

    #[test]
    fn unique_names() {
        let dir = Path::new("C:/dl");
        let taken = [dir.join("a.zip"), dir.join("a (1).zip")];
        let p = unique_path(dir, "a.zip", |c| !taken.iter().any(|t| t == c));
        assert_eq!(p, dir.join("a (2).zip"));
        let p = unique_path(dir, "x.tar.gz", |c| c != dir.join("x.tar.gz"));
        assert_eq!(p, dir.join("x (1).tar.gz"));
        let p = unique_path(dir, "noext", |c| c != dir.join("noext"));
        assert_eq!(p, dir.join("noext (1)"));
    }

    #[test]
    fn kinds() {
        assert_eq!(file_kind("movie.MKV"), FileKind::Video);
        assert_eq!(file_kind("setup.exe"), FileKind::Program);
        assert_eq!(file_kind("100Mb.dat"), FileKind::Other);
        assert_eq!(file_kind("noext"), FileKind::Other);
    }
}
