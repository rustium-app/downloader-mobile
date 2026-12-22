//! Words for Just ask: what was typed or said, cleaned up into plain lower
//! case words, numbers read from digits or words, speeds read with their
//! units, and a forgiving word match for typos and misheard words.
//!
//! Copied unchanged from the computer app (crates/app/src/ask/words.rs in the desktop repository).

/// Words that carry no meaning for a command. Left out when looking for the
/// name of a download.
const FILLER: &[&str] = &[
    "a", "an", "the", "please", "can", "could", "would", "will", "you", "me", "my", "i", "is", "are", "be", "to",
    "of", "for", "on", "in", "at", "and", "now", "just", "hey", "rustium", "ok", "okay", "so", "do", "does", "with",
    "download", "downloads", "downloading", "file", "files", "one", "ones", "thing", "that", "this", "it", "its",
    "them", "up", "off", "again", "there", "what", "whats", "how", "when", "let", "lets", "want", "like", "some",
    "get", "set", "make", "put", "use", "using", "kindly", "right", "away", "then", "from", "into", "onto",
];

/// The text as plain words: lower case, "wi-fi" as "wifi", contractions
/// opened up, punctuation gone. Dots inside numbers stay ("24.04", "1.5").
pub fn normalize(text: &str) -> Vec<String> {
    let lower = text.to_lowercase().replace(['\u{2019}', '`'], "'");
    let lower = lower.replace("wi-fi", "wifi").replace("wi‑fi", "wifi");
    let mut words = Vec::new();
    for raw in lower.split(|c: char| c.is_whitespace() || c == ',' || c == ';' || c == '!' || c == '?' || c == '"') {
        let raw = raw.trim_matches(|c: char| !c.is_alphanumeric());
        if raw.is_empty() {
            continue;
        }
        let opened = match raw {
            "what's" | "whats" => "what is",
            "it's" => "it is",
            "that's" => "that is",
            "how's" => "how is",
            "when's" => "when is",
            "don't" | "dont" => "do not",
            "i'd" => "i would",
            "let's" => "let us",
            "i'm" => "i am",
            // How the speech model can hear "Wi-Fi".
            "y5" => "wifi",
            other => other,
        };
        for word in opened.split(' ') {
            // Keep "24.04" and "1.5" whole; split names like "ubuntu-24.04" into parts.
            let mut part = String::new();
            let chars: Vec<char> = word.chars().collect();
            for (i, c) in chars.iter().enumerate() {
                let dot_in_number = *c == '.'
                    && i > 0
                    && chars[i - 1].is_ascii_digit()
                    && chars.get(i + 1).is_some_and(|n| n.is_ascii_digit());
                if c.is_alphanumeric() || dot_in_number || *c == '/' {
                    part.push(*c);
                } else if !part.is_empty() {
                    words.push(std::mem::take(&mut part));
                }
            }
            if !part.is_empty() {
                words.push(part);
            }
        }
    }
    // "Wi-Fi" said or heard as two words: "wi fi", "why fi".
    let mut joined: Vec<String> = Vec::with_capacity(words.len());
    for word in words {
        let wifi = matches!(word.as_str(), "fi" | "fy") && joined.last().is_some_and(|w| matches!(w.as_str(), "wi" | "why" | "y"));
        if wifi {
            joined.pop();
            joined.push("wifi".into());
        } else {
            joined.push(word);
        }
    }
    joined
}

/// The parts of a file name to match spoken or typed words against:
/// "Ubuntu-24.04.1_desktop.iso" gives ubuntu, 24, 04, 1, desktop, iso.
pub fn name_words(name: &str) -> Vec<String> {
    name.to_lowercase()
        .split(|c: char| !c.is_alphanumeric())
        .filter(|w| !w.is_empty())
        .map(str::to_string)
        .collect()
}

pub fn is_filler(word: &str) -> bool {
    FILLER.contains(&word)
}

/// How alike two words are, 0 to 1. Exact is 1; a word that starts the
/// other ("ubu" and "ubuntu") is close; otherwise near misses from typing or
/// hearing ("paws" for "pause") score by their spelling. Numbers only match
/// exactly.
pub fn likeness(said: &str, word: &str) -> f32 {
    if said == word {
        return 1.0;
    }
    let digits = |w: &str| w.chars().any(|c| c.is_ascii_digit());
    if digits(said) || digits(word) {
        return if word.trim_start_matches('0') == said.trim_start_matches('0') && !said.is_empty() { 0.95 } else { 0.0 };
    }
    let (short, long) = if said.len() <= word.len() { (said, word) } else { (word, said) };
    if short.len() >= 3 && long.starts_with(short) {
        return 0.72 + 0.25 * short.len() as f32 / long.len() as f32;
    }
    if said.len() < 3 || word.len() < 3 {
        return 0.0;
    }
    let jw = strsim::jaro_winkler(said, word) as f32;
    if jw >= 0.84 { jw * 0.9 } else { 0.0 }
}

/// The best likeness of `said` to any of `words`.
pub fn best_likeness(said: &str, words: &[&str]) -> f32 {
    words.iter().map(|w| likeness(said, w)).fold(0.0, f32::max)
}

/// How alike two words must be to count as the same word: "pasue" is
/// "pause", "paste" is not.
pub const NEAR: f32 = 0.82;

/// Whether any of `said` is close to any of `words` (a typed "pasue" is
/// still "pause").
pub fn has_any(said: &[String], words: &[&str]) -> bool {
    said.iter().any(|s| best_likeness(s, words) >= NEAR)
}

/// Whether the words contain this run of words, in order and side by side.
pub fn has_run(said: &[String], run: &[&str]) -> bool {
    said.windows(run.len()).any(|w| w.iter().zip(run).all(|(a, b)| a == b))
}

/// A number written in digits or words: "3", "2.5", "five", "twenty five",
/// "half". Returns the number and how many words it took.
pub fn number_at(words: &[String], at: usize) -> Option<(f64, usize)> {
    let first = words.get(at)?;
    if let Ok(n) = first.parse::<f64>() {
        return Some((n, 1));
    }
    // "2mb" or "500kb/s" written together.
    let digits: String = first.chars().take_while(|c| c.is_ascii_digit() || *c == '.').collect();
    if !digits.is_empty() {
        return digits.parse().ok().map(|n| (n, 1));
    }
    let small = |w: &str| -> Option<f64> {
        let n = match w {
            "zero" => 0,
            "one" => 1,
            "two" => 2,
            "three" => 3,
            "four" => 4,
            "five" => 5,
            "six" => 6,
            "seven" => 7,
            "eight" => 8,
            "nine" => 9,
            "ten" => 10,
            "eleven" => 11,
            "twelve" => 12,
            "fifteen" => 15,
            "twenty" => 20,
            "thirty" => 30,
            "forty" => 40,
            "fifty" => 50,
            "sixty" => 60,
            "seventy" => 70,
            "eighty" => 80,
            "ninety" => 90,
            _ => return None,
        };
        Some(n as f64)
    };
    if first == "half" {
        return Some((0.5, 1));
    }
    let mut value = small(first)?;
    let mut used = 1;
    if value >= 20.0 {
        if let Some(units) = words.get(at + 1).and_then(|w| small(w)).filter(|u| *u < 10.0) {
            value += units;
            used += 1;
        }
    }
    if words.get(at + used).is_some_and(|w| w == "hundred") {
        value *= 100.0;
        used += 1;
    } else if words.get(at + used).is_some_and(|w| w == "thousand") {
        value *= 1000.0;
        used += 1;
    }
    if words.get(at + used).is_some_and(|w| w == "point") {
        if let Some(tenth) = words.get(at + used + 1).and_then(|w| small(w)).filter(|u| *u < 10.0) {
            value += tenth / 10.0;
            used += 2;
        }
    }
    Some((value, used))
}

/// The speed in the words, in bytes per second: "2 MB/s", "500 kilobytes",
/// "1.5 megs", "8 megabits". A bare number reads as MB/s when small and
/// KB/s from 20 up, the way people say limits.
pub fn speed(words: &[String]) -> Option<u64> {
    for at in 0..words.len() {
        let Some((n, used)) = number_at(words, at) else { continue };
        if n <= 0.0 {
            continue;
        }
        // The unit may be glued on ("2mb") or the next word.
        let glued: String = words[at].chars().skip_while(|c| c.is_ascii_digit() || *c == '.').collect();
        let next = words.get(at + used).map(String::as_str).unwrap_or("");
        let unit = if glued.is_empty() { next } else { glued.as_str() };
        // "Mbps" is megabits; "MB/s" and "megs" are bytes.
        let unit = match unit {
            "mbps" => "mbit",
            "kbps" => "kbit",
            other => other.trim_end_matches("/s").trim_end_matches('s'),
        };
        let bytes = match unit {
            "kb" | "k" | "kilobyte" | "kilo" | "kbyte" => n * 1e3,
            "mb" | "m" | "meg" | "megabyte" | "mega" | "mbyte" => n * 1e6,
            "gb" | "gig" | "gigabyte" => n * 1e9,
            "kbit" | "kilobit" => n * 1e3 / 8.0,
            "mbit" | "megabit" => n * 1e6 / 8.0,
            _ if n < 20.0 => n * 1e6,
            _ => n * 1e3,
        };
        return Some(bytes.round() as u64);
    }
    None
}

#[cfg(test)]
mod tests {
    use super::{likeness, normalize, number_at, speed};

    fn w(text: &str) -> Vec<String> {
        normalize(text)
    }

    #[test]
    fn cleans_up_what_was_said() {
        assert_eq!(w("Pause ALL downloads."), ["pause", "all", "downloads"]);
        assert_eq!(w("What's left?"), ["what", "is", "left"]);
        assert_eq!(w("Use only Wi-Fi"), ["use", "only", "wifi"]);
        assert_eq!(w("use only why fi"), ["use", "only", "wifi"]);
        assert_eq!(w("Use only y5."), ["use", "only", "wifi"]);
        assert_eq!(w("wi fi only"), ["wifi", "only"]);
        assert_eq!(w("why find it"), ["why", "find", "it"]);
        assert_eq!(w("ubuntu-24.04.1-desktop.iso"), ["ubuntu", "24.04.1", "desktop", "iso"]);
        assert_eq!(w("limit to 2mb/s"), ["limit", "to", "2mb/s"]);
    }

    #[test]
    fn reads_numbers_in_words() {
        assert_eq!(number_at(&w("twenty five"), 0), Some((25.0, 2)));
        assert_eq!(number_at(&w("five hundred"), 0), Some((500.0, 2)));
        assert_eq!(number_at(&w("one point five"), 0), Some((1.5, 3)));
        assert_eq!(number_at(&w("2.5"), 0), Some((2.5, 1)));
    }

    #[test]
    fn reads_speeds_with_their_units() {
        assert_eq!(speed(&w("limit to 2 MB/s")), Some(2_000_000));
        assert_eq!(speed(&w("cap it at 500 kilobytes per second")), Some(500_000));
        assert_eq!(speed(&w("1.5 megs")), Some(1_500_000));
        assert_eq!(speed(&w("8 megabits")), Some(1_000_000));
        assert_eq!(speed(&w("limit 3")), Some(3_000_000));
        assert_eq!(speed(&w("limit 300")), Some(300_000));
        assert_eq!(speed(&w("limit to 2mb")), Some(2_000_000));
        assert_eq!(speed(&w("no limit")), None);
    }

    #[test]
    fn forgives_typos_and_mishearing() {
        assert!(likeness("paws", "pause") < likeness("pause", "pause"));
        assert!(likeness("pasue", "pause") > 0.8);
        assert!(likeness("ubu", "ubuntu") > 0.75);
        assert_eq!(likeness("24", "25"), 0.0);
        assert!(likeness("04", "4") > 0.9);
    }
}
