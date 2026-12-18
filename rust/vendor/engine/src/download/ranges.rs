//! A set of byte ranges, kept sorted and merged.

/// Half-open ranges `[start, end)`, sorted, non-overlapping and non-adjacent.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub(crate) struct RangeSet {
    ranges: Vec<(u64, u64)>,
}

impl RangeSet {
    pub(crate) fn new() -> Self {
        Self::default()
    }

    /// Builds a set from untrusted ranges (a sidecar file), clipping them to `[0, limit)`.
    pub(crate) fn from_ranges(ranges: &[(u64, u64)], limit: u64) -> Self {
        let mut set = Self::new();
        for &(a, b) in ranges {
            set.insert(a.min(limit), b.min(limit));
        }
        set
    }

    pub(crate) fn ranges(&self) -> &[(u64, u64)] {
        &self.ranges
    }

    pub(crate) fn insert(&mut self, start: u64, end: u64) {
        if start >= end {
            return;
        }
        // First range whose end reaches `start` (touching ranges merge).
        let i = self.ranges.partition_point(|&(_, e)| e < start);
        let mut j = i;
        let mut new_start = start;
        let mut new_end = end;
        while j < self.ranges.len() && self.ranges[j].0 <= end {
            new_start = new_start.min(self.ranges[j].0);
            new_end = new_end.max(self.ranges[j].1);
            j += 1;
        }
        self.ranges.splice(i..j, std::iter::once((new_start, new_end)));
    }

    pub(crate) fn clear(&mut self) {
        self.ranges.clear();
    }

    /// Total bytes covered.
    pub(crate) fn len(&self) -> u64 {
        self.ranges.iter().map(|(a, b)| b - a).sum()
    }

    /// Whether `[0, total)` is fully covered.
    pub(crate) fn covers(&self, total: u64) -> bool {
        total == 0 || self.ranges.first().is_some_and(|&(a, b)| a == 0 && b >= total)
    }

    /// Ranges of `[0, total)` not covered, in order.
    pub(crate) fn gaps(&self, total: u64) -> Vec<(u64, u64)> {
        let mut out = Vec::new();
        let mut at = 0;
        for &(a, b) in &self.ranges {
            if a >= total {
                break;
            }
            if a > at {
                out.push((at, a));
            }
            at = at.max(b);
        }
        if at < total {
            out.push((at, total));
        }
        out
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn merges_and_counts() {
        let mut s = RangeSet::new();
        s.insert(10, 20);
        s.insert(30, 40);
        s.insert(20, 30);
        assert_eq!(s.ranges(), &[(10, 40)]);
        s.insert(0, 5);
        s.insert(3, 12);
        assert_eq!(s.ranges(), &[(0, 40)]);
        assert_eq!(s.len(), 40);
        assert!(s.covers(40));
        assert!(!s.covers(41));
    }

    #[test]
    fn overlapping_duplicates_count_once() {
        let mut s = RangeSet::new();
        s.insert(0, 100);
        s.insert(50, 150);
        s.insert(60, 70);
        assert_eq!(s.len(), 150);
    }

    #[test]
    fn gaps_are_found() {
        let mut s = RangeSet::new();
        s.insert(10, 20);
        s.insert(30, 40);
        assert_eq!(s.gaps(50), vec![(0, 10), (20, 30), (40, 50)]);
        assert_eq!(RangeSet::new().gaps(5), vec![(0, 5)]);
        assert!(RangeSet::from_ranges(&[(0, 99)], 10).covers(10));
    }

    #[test]
    fn untrusted_ranges_are_clipped() {
        let s = RangeSet::from_ranges(&[(5, 2), (8, 1000)], 10);
        assert_eq!(s.ranges(), &[(8, 10)]);
    }
}
