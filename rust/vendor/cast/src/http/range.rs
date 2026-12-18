//! HTTP Range header parsing (single byte ranges, as TVs and browsers send them).

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum RangeSpec {
    /// No usable Range: send the whole file with 200.
    Full,
    /// Inclusive byte range, send 206.
    Partial { start: u64, end: u64 },
    /// Malformed or outside the file: send 416.
    Unsatisfiable,
}

/// Parse a Range header against a file size.
///
/// Units other than bytes and multi-range requests are ignored (whole file with 200), which
/// RFC 9110 allows. Malformed byte ranges and ranges past the end give 416.
pub(crate) fn parse_range(header: Option<&str>, size: u64) -> RangeSpec {
    let Some(h) = header else {
        return RangeSpec::Full;
    };
    let h = h.trim();
    let Some((unit, spec)) = h.split_once('=') else {
        return RangeSpec::Unsatisfiable;
    };
    if !unit.trim().eq_ignore_ascii_case("bytes") {
        return RangeSpec::Full;
    }
    if spec.contains(',') {
        return RangeSpec::Full;
    }
    let Some((a, b)) = spec.split_once('-') else {
        return RangeSpec::Unsatisfiable;
    };
    let (a, b) = (a.trim(), b.trim());
    let digits = |s: &str| !s.is_empty() && s.bytes().all(|c| c.is_ascii_digit());
    if a.is_empty() {
        // Suffix range: the last N bytes.
        if !digits(b) {
            return RangeSpec::Unsatisfiable;
        }
        let Ok(n) = b.parse::<u64>() else {
            return RangeSpec::Unsatisfiable;
        };
        if n == 0 || size == 0 {
            return RangeSpec::Unsatisfiable;
        }
        return RangeSpec::Partial {
            start: size.saturating_sub(n),
            end: size - 1,
        };
    }
    if !digits(a) || !(b.is_empty() || digits(b)) {
        return RangeSpec::Unsatisfiable;
    }
    let Ok(start) = a.parse::<u64>() else {
        return RangeSpec::Unsatisfiable;
    };
    if start >= size {
        return RangeSpec::Unsatisfiable;
    }
    let end = if b.is_empty() {
        size - 1
    } else {
        match b.parse::<u64>() {
            Ok(e) if e >= start => e.min(size - 1),
            _ => return RangeSpec::Unsatisfiable,
        }
    };
    RangeSpec::Partial { start, end }
}

#[cfg(test)]
mod tests {
    use super::RangeSpec::*;
    use super::*;

    #[test]
    fn ranges() {
        assert_eq!(parse_range(None, 1000), Full);
        assert_eq!(parse_range(Some("bytes=0-99"), 1000), Partial { start: 0, end: 99 });
        assert_eq!(parse_range(Some("bytes=900-"), 1000), Partial { start: 900, end: 999 });
        assert_eq!(parse_range(Some("bytes=-100"), 1000), Partial { start: 900, end: 999 });
        assert_eq!(parse_range(Some("bytes=-5000"), 1000), Partial { start: 0, end: 999 });
        assert_eq!(parse_range(Some("bytes=0-5000"), 1000), Partial { start: 0, end: 999 });
        assert_eq!(parse_range(Some("bytes=0-"), 1000), Partial { start: 0, end: 999 });
        assert_eq!(parse_range(Some("bytes=1000-"), 1000), Unsatisfiable);
        assert_eq!(parse_range(Some("bytes=50-10"), 1000), Unsatisfiable);
        assert_eq!(parse_range(Some("bytes=abc"), 1000), Unsatisfiable);
        assert_eq!(parse_range(Some("bytes=-"), 1000), Unsatisfiable);
        assert_eq!(parse_range(Some("bytes=-0"), 1000), Unsatisfiable);
        assert_eq!(parse_range(Some("bytes=+1-5"), 1000), Unsatisfiable);
        assert_eq!(parse_range(Some("bytes=0-"), 0), Unsatisfiable);
        assert_eq!(parse_range(Some("items=0-5"), 1000), Full);
        assert_eq!(parse_range(Some("bytes=0-1,5-9"), 1000), Full);
    }
}
