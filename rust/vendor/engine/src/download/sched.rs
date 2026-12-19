//! Who fetches which bytes. Pure (no I/O, time passed in) so the rules are unit-testable.
//!
//! The file is first cut into one segment ("slot") per connection, IDM-style, and each slot is
//! one HTTP request. Many small fixed blocks would mean a request every megabyte or so, and real
//! servers answer that with 429 Too Many Requests (Hetzner did, in testing). Connections pull
//! the lowest waiting slot; once nothing is waiting, an idle connection is given:
//! - split: the back part of the slot that will take longest, cut so both finish together given
//!   their speeds (IDM-style dynamic segmentation); the holder stops where the cut begins.
//! - steal: when what is left is too small to split but its holder crawls or has gone quiet, the
//!   rest of it, re-issued on the faster connection; the holder is told to stop.
//!
//! Completed bytes are a RangeSet, so a byte written twice by a race is counted once.

use super::ranges::RangeSet;
use std::time::{Duration, Instant};
use tokio_util::sync::CancellationToken;

/// No segment is planned smaller than this.
pub(crate) const MIN_SEGMENT: u64 = 1 << 20;
/// Neither part of a split is smaller than this: each part costs a request.
pub(crate) const MIN_SPLIT: u64 = 256 << 10;
/// What a new request costs before its first byte, in seconds.
const STARTUP_SECS: f64 = 0.5;
/// A holder is only judged once it has had this long to show its speed.
const STEAL_AFTER: Duration = Duration::from_secs(3);
/// A holder is only split once it has held its slot this long. Until then its speed is not
/// known (or still read low), so it looks slow; cutting it costs a new request and throws away
/// what the server already sent past the cut, which on a fast server is most of the slot.
const SPLIT_AFTER: Duration = Duration::from_secs(1);
/// A holder that delivered nothing for this long counts as speed 0.
const QUIET_AFTER: Duration = Duration::from_secs(2);
/// A holder that delivered nothing for this long is stuck: a free connection takes over all
/// it has left.
pub(crate) const STUCK_AFTER: Duration = Duration::from_secs(3);
const MAX_STEALS: u8 = 2;
/// A connection reaching the end of its slot reads on through bytes already done, up to this
/// much, to take over the waiting piece after them: cheaper than a new request (on a far
/// server one costs a second or more, and some servers refuse the new one at first). More
/// than this would cost as much as the request it saves.
const CARRY_THROUGH: u64 = 256 << 10;
/// Stands for "no end known" (a server that sends no length).
pub(crate) const OPEN_END: u64 = u64::MAX;

/// Segment size for a file fetched over `conns` connections: one segment each, at least 1 MiB.
pub(crate) fn segment_size(total: u64, conns: usize) -> u64 {
    total.div_ceil(conns.max(1) as u64).max(MIN_SEGMENT)
}

#[derive(Debug)]
struct Owner {
    worker: u64,
    /// The end of the range its request asked for: its stream carries bytes up to here, even
    /// after its slot was cut shorter by a split.
    req_end: u64,
    since: Instant,
    last_data: Instant,
    speed: u64,
    abort: CancellationToken,
}

#[derive(Debug)]
struct Slot {
    id: u64,
    /// Next byte to receive.
    pos: u64,
    /// Exclusive end; may shrink when the slot is split or stolen.
    end: u64,
    owner: Option<Owner>,
    steals: u8,
}

/// Work handed to one connection: fetch `[start, end)` of the file.
#[derive(Debug, Clone)]
pub(crate) struct Assignment {
    pub slot: u64,
    pub start: u64,
    pub end: u64,
    /// Cancelled when the rest of this slot was re-issued elsewhere.
    pub abort: CancellationToken,
}

#[derive(Debug)]
pub(crate) struct Sched {
    total: Option<u64>,
    splittable: bool,
    done: RangeSet,
    slots: Vec<Slot>,
    next_id: u64,
    segment: u64,
}

impl Sched {
    /// `splittable`: the server serves ranges and the size is known. `conns`: connections the
    /// download starts with, which sets the segment size.
    pub(crate) fn new(total: Option<u64>, splittable: bool, done: RangeSet, conns: usize) -> Self {
        let segment = segment_size(total.unwrap_or(0), conns);
        let splittable = splittable && total.is_some();
        let mut s = Self { total, splittable, done, slots: Vec::new(), next_id: 1, segment };
        s.plan();
        s
    }

    fn push(&mut self, pos: u64, end: u64, steals: u8) -> usize {
        self.slots.push(Slot { id: self.next_id, pos, end, owner: None, steals });
        self.next_id += 1;
        self.slots.len() - 1
    }

    fn plan(&mut self) {
        self.slots.clear();
        match self.total {
            Some(total) if self.splittable => {
                let bs = self.segment;
                for (a, b) in self.done.gaps(total) {
                    let mut at = a;
                    while at < b {
                        let mut end = (at + bs).min(b);
                        // No tiny last segment: fold it into this one.
                        if b - end < bs / 4 {
                            end = b;
                        }
                        self.push(at, end, 0);
                        at = end;
                    }
                }
            }
            Some(total) => {
                self.done.clear();
                if total > 0 {
                    self.push(0, total, 0);
                }
            }
            None => {
                self.done.clear();
                self.push(0, OPEN_END, 0);
            }
        }
    }

    pub(crate) fn total(&self) -> Option<u64> {
        self.total
    }

    pub(crate) fn is_complete(&self) -> bool {
        self.total.is_some_and(|t| self.done.covers(t))
    }

    /// Bytes written to disk (each counted once).
    pub(crate) fn downloaded(&self) -> u64 {
        self.done.len()
    }

    pub(crate) fn done_ranges(&self) -> Vec<(u64, u64)> {
        self.done.ranges().to_vec()
    }

    /// Where each connection is writing now: the next byte of every slot someone holds.
    pub(crate) fn cursors(&self) -> Vec<u64> {
        self.slots
            .iter()
            .filter(|s| s.owner.is_some() && s.pos < s.end)
            .map(|s| s.pos)
            .collect()
    }

    /// Where connections are stuck: the next byte of every held slot whose holder has
    /// received nothing for `after`.
    pub(crate) fn stuck_cursors(&self, now: Instant, after: Duration) -> Vec<u64> {
        self.slots
            .iter()
            .filter(|s| s.pos < s.end)
            .filter(|s| s.owner.as_ref().is_some_and(|o| now.saturating_duration_since(o.last_data) >= after))
            .map(|s| s.pos)
            .collect()
    }

    pub(crate) fn record_written(&mut self, start: u64, end: u64) {
        self.done.insert(start, end);
    }

    fn index(&self, slot: u64) -> Option<usize> {
        self.slots.iter().position(|s| s.id == slot)
    }

    fn assign(&mut self, i: usize, worker: u64, now: Instant) -> Assignment {
        let abort = CancellationToken::new();
        let s = &mut self.slots[i];
        s.owner = Some(Owner { worker, req_end: s.end, since: now, last_data: now, speed: 0, abort: abort.clone() });
        Assignment { slot: s.id, start: s.pos, end: s.end, abort }
    }

    /// Work for `worker`, whose recent speed is `my_speed` bytes/s (0 if unknown).
    pub(crate) fn claim(&mut self, worker: u64, my_speed: u64, now: Instant) -> Option<Assignment> {
        if self.is_complete() {
            return None;
        }
        let waiting = self
            .slots
            .iter()
            .enumerate()
            .filter(|(_, s)| s.owner.is_none() && s.pos < s.end)
            .min_by_key(|(_, s)| s.pos)
            .map(|(i, _)| i);
        if let Some(i) = waiting {
            return Some(self.assign(i, worker, now));
        }
        if !self.splittable {
            return None;
        }
        self.rescue(worker, my_speed, now)
            .or_else(|| self.split(worker, my_speed, now))
            .or_else(|| self.steal(worker, my_speed, now))
    }

    /// A connection that has shown its speed takes over all that is left of a slot whose
    /// holder has received nothing for STUCK_AFTER: splitting it would leave half of it with a
    /// connection that is not moving. A brand-new connection splits instead (if the server
    /// pauses every new request, handing it everything would only start the wait again).
    fn rescue(&mut self, worker: u64, my_speed: u64, now: Instant) -> Option<Assignment> {
        if my_speed == 0 {
            return None;
        }
        let i = self
            .slots
            .iter()
            .enumerate()
            .filter(|(_, s)| s.pos < s.end && s.steals < MAX_STEALS)
            .filter(|(_, s)| {
                s.owner.as_ref().is_some_and(|o| {
                    o.worker != worker
                        && now.saturating_duration_since(o.since) >= STEAL_AFTER
                        && now.saturating_duration_since(o.last_data) >= STUCK_AFTER
                })
            })
            .max_by_key(|(_, s)| s.end - s.pos)
            .map(|(i, _)| i)?;
        Some(self.reissue(i, worker, now))
    }

    /// Gives the rest of slot `i` to `worker`; its holder is told to stop.
    fn reissue(&mut self, i: usize, worker: u64, now: Instant) -> Assignment {
        let s = &mut self.slots[i];
        let (pos, old_end, steals) = (s.pos, s.end, s.steals);
        s.end = pos;
        if let Some(o) = &s.owner {
            o.abort.cancel();
        }
        let j = self.push(pos, old_end, steals + 1);
        self.assign(j, worker, now)
    }

    /// Whether `worker` holds a slot it has received nothing of for `after`.
    pub(crate) fn stuck(&self, worker: u64, now: Instant, after: Duration) -> bool {
        self.slots.iter().any(|s| {
            s.pos < s.end
                && s.owner
                    .as_ref()
                    .is_some_and(|o| o.worker == worker && now.saturating_duration_since(o.last_data) >= after)
        })
    }

    /// Whether `worker` holds a slot (a connection without one is free to be closed).
    pub(crate) fn holding(&self, worker: u64) -> bool {
        self.slots.iter().any(|s| s.pos < s.end && s.owner.as_ref().is_some_and(|o| o.worker == worker))
    }

    fn holder_speed(o: &Owner, now: Instant) -> u64 {
        if now.duration_since(o.last_data) > QUIET_AFTER { 0 } else { o.speed }
    }

    fn split(&mut self, worker: u64, my_speed: u64, now: Instant) -> Option<Assignment> {
        let mut best: Option<(usize, f64)> = None;
        for (i, s) in self.slots.iter().enumerate() {
            let Some(o) = &s.owner else { continue };
            let remaining = s.end - s.pos;
            if o.worker == worker || remaining < 2 * MIN_SPLIT || now.saturating_duration_since(o.since) < SPLIT_AFTER {
                continue;
            }
            let hs = Self::holder_speed(o, now);
            let eta = remaining as f64 / hs.max(1) as f64;
            if hs > 0 && eta < 2.0 * STARTUP_SECS {
                continue;
            }
            if best.is_none_or(|(_, e)| eta > e) {
                best = Some((i, eta));
            }
        }
        let (i, _) = best?;
        let s = &self.slots[i];
        let remaining = s.end - s.pos;
        let hs = s.owner.as_ref().map(|o| Self::holder_speed(o, now)).unwrap_or(0) as f64;
        let rs = my_speed as f64;
        // Holder keeps `keep` bytes so both parts finish together:
        // keep / hs = STARTUP + (remaining - keep) / rs.
        let keep = if hs > 0.0 && rs > 0.0 {
            ((STARTUP_SECS * hs * rs + remaining as f64 * hs) / (hs + rs)) as u64
        } else {
            remaining / 2
        };
        if keep > remaining - MIN_SPLIT {
            return None;
        }
        let keep = keep.max(MIN_SPLIT);
        let (pos, old_end) = (s.pos, s.end);
        let mid = pos + keep;
        self.slots[i].end = mid;
        let j = self.push(mid, old_end, 0);
        Some(self.assign(j, worker, now))
    }

    fn steal(&mut self, worker: u64, my_speed: u64, now: Instant) -> Option<Assignment> {
        let mut best: Option<(usize, f64)> = None;
        for (i, s) in self.slots.iter().enumerate() {
            let Some(o) = &s.owner else { continue };
            let remaining = s.end - s.pos;
            if o.worker == worker
                || remaining == 0
                || s.steals >= MAX_STEALS
                || now.duration_since(o.since) < STEAL_AFTER
            {
                continue;
            }
            let hs = Self::holder_speed(o, now);
            let holder_eta = if hs == 0 { f64::INFINITY } else { remaining as f64 / hs as f64 };
            let worth = if my_speed > 0 {
                holder_eta > 2.0 * (STARTUP_SECS + remaining as f64 / my_speed as f64)
            } else {
                hs == 0
            };
            if worth && best.is_none_or(|(_, e)| holder_eta > e) {
                best = Some((i, holder_eta));
            }
        }
        let (i, _) = best?;
        Some(self.reissue(i, worker, now))
    }

    /// Whether every byte in [a, b) is written.
    fn done_between(&self, a: u64, b: u64) -> bool {
        a >= b || self.done.ranges().iter().any(|&(s, e)| s <= a && e >= b)
    }

    /// Slot `i`'s holder is about to reach its end, and its request asked for more: while the
    /// next piece is waiting for a connection, lies within that request and only written bytes
    /// (CARRY_THROUGH at most) come before it, the holder takes it over and reads on.
    fn carry_on(&mut self, mut i: usize) {
        loop {
            let s = &self.slots[i];
            let Some(req_end) = s.owner.as_ref().filter(|o| !o.abort.is_cancelled()).map(|o| o.req_end) else { return };
            let end = s.end;
            if end >= req_end || end == OPEN_END {
                return;
            }
            let next = self
                .slots
                .iter()
                .enumerate()
                .filter(|(k, n)| *k != i && n.pos < n.end && n.pos >= end)
                .min_by_key(|(_, n)| n.pos)
                .map(|(k, _)| k);
            let Some(j) = next else { return };
            let n = &self.slots[j];
            if n.owner.is_some() || n.end > req_end || n.pos - end > CARRY_THROUGH || !self.done_between(end, n.pos) {
                return;
            }
            self.slots[i].end = n.end;
            self.slots.remove(j);
            if j < i {
                i -= 1;
            }
        }
    }

    /// Accounts `n` received bytes of `slot`; returns how many to keep (0: stop reading).
    pub(crate) fn take(&mut self, slot: u64, worker: u64, n: u64, speed: u64, now: Instant) -> u64 {
        let Some(i) = self.index(slot) else { return 0 };
        let mine = self.slots[i].owner.as_ref().is_some_and(|o| o.worker == worker);
        if mine && self.slots[i].pos.saturating_add(n) >= self.slots[i].end {
            self.carry_on(i);
        }
        let Some(i) = self.index(slot) else { return 0 };
        let s = &mut self.slots[i];
        let Some(o) = s.owner.as_mut().filter(|o| o.worker == worker) else { return 0 };
        let keep = n.min(s.end.saturating_sub(s.pos));
        s.pos += keep;
        o.speed = speed;
        if keep > 0 {
            o.last_data = now;
        }
        keep
    }

    /// Bytes `slot` still wants (0 when it is done or gone).
    pub(crate) fn left(&self, slot: u64) -> u64 {
        self.index(slot).map(|i| self.slots[i].end.saturating_sub(self.slots[i].pos)).unwrap_or(0)
    }

    /// A body without a length ended: the file is as long as what was received.
    pub(crate) fn end_open_slot(&mut self, slot: u64) {
        if let Some(i) = self.index(slot) {
            if self.slots[i].end == OPEN_END {
                self.total = Some(self.slots[i].pos);
                self.slots[i].end = self.slots[i].pos;
            }
        }
    }

    /// The worker is done with `slot`: removed when complete, else back in the queue.
    pub(crate) fn release(&mut self, slot: u64, worker: u64) {
        let Some(i) = self.index(slot) else { return };
        if self.slots[i].owner.as_ref().is_none_or(|o| o.worker != worker) {
            return;
        }
        if self.slots[i].pos >= self.slots[i].end {
            self.slots.remove(i);
            return;
        }
        self.slots[i].owner = None;
        if !self.splittable {
            // Without ranges a retry can only start over from byte 0.
            self.slots[i].pos = 0;
            self.done.clear();
            return;
        }
        // Give the rest back to the connection whose stream still carries it (the holder this
        // slot was split from, its request reaching past it): no new request, no cut.
        let (pos, end) = (self.slots[i].pos, self.slots[i].end);
        let back = self.slots.iter().position(|s| {
            s.end == pos
                && s.pos < s.end
                && s.owner.as_ref().is_some_and(|o| o.req_end >= end && !o.abort.is_cancelled())
        });
        if let Some(h) = back {
            self.slots[h].end = end;
            self.slots.remove(i);
        }
    }

    /// Connections holding a slot.
    #[cfg(test)]
    fn active(&self) -> usize {
        self.slots.iter().filter(|s| s.owner.is_some()).count()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const MB: u64 = 1 << 20;

    fn fresh(total: u64, conns: usize) -> Sched {
        Sched::new(Some(total), true, RangeSet::new(), conns)
    }

    #[test]
    fn plans_segments_over_gaps() {
        let mut done = RangeSet::new();
        done.insert(0, 3 * MB);
        let s = Sched::new(Some(10 * MB), true, done, 10);
        assert_eq!(s.slots.first().map(|x| x.pos), Some(3 * MB));
        assert_eq!(s.slots.last().map(|x| x.end), Some(10 * MB));
        assert_eq!(s.slots.len(), 7);
    }

    #[test]
    fn claims_lowest_first_then_splits() {
        let mut s = fresh(3 * MB, 3);
        let now = Instant::now();
        let a = s.claim(1, 0, now).unwrap();
        let b = s.claim(2, 0, now).unwrap();
        let c = s.claim(3, 0, now).unwrap();
        assert_eq!((a.start, a.end), (0, MB));
        assert_eq!((b.start, b.end), (MB, 2 * MB));
        assert_eq!((c.start, c.end), (2 * MB, 3 * MB));
        // Nothing waiting, and the holders have only just started: nothing to do yet.
        assert!(s.claim(4, 0, now).is_none());
        // Once they have had time to show their speed, worker 4 gets the back half of the
        // first slot.
        let d = s.claim(4, 0, now + SPLIT_AFTER).unwrap();
        assert_eq!((d.start, d.end), (MB / 2, MB));
        assert_eq!(s.left(a.slot), MB / 2);
        assert_eq!(s.active(), 4);
    }

    #[test]
    fn a_holder_that_just_started_is_not_split() {
        let mut s = fresh(8 * MB, 1);
        let t0 = Instant::now();
        let a = s.claim(1, 0, t0).unwrap();
        // A few bytes in, its speed still reads low: no cut in its first second.
        s.take(a.slot, 1, 4096, 8 << 10, t0 + Duration::from_millis(20));
        assert!(s.claim(2, 50 * MB, t0 + Duration::from_millis(30)).is_none());
        assert!(s.claim(2, 50 * MB, t0 + SPLIT_AFTER - Duration::from_millis(1)).is_none());
        assert_eq!(s.left(a.slot), 8 * MB - 4096, "the holder keeps its whole slot");
        // After that it is judged like any other.
        assert!(s.claim(2, 50 * MB, t0 + SPLIT_AFTER).is_some());
    }

    #[test]
    fn split_follows_speeds() {
        let mut s = fresh(MB, 1);
        let t0 = Instant::now();
        let a = s.claim(1, 0, t0).unwrap();
        let t1 = t0 + Duration::from_secs(1);
        // Holder at 100 KB/s; a requester three times faster takes about 70 %.
        s.take(a.slot, 1, 1, 100 << 10, t1);
        let b = s.claim(2, 300 << 10, t1).unwrap();
        let theirs = b.end - b.start;
        let left = MB - 1;
        assert!(theirs > left * 6 / 10 && theirs < left * 8 / 10, "{theirs}");
    }

    #[test]
    fn steals_from_a_quiet_holder() {
        let mut s = fresh(MB / 4 + 1000, 1);
        let t0 = Instant::now();
        let a = s.claim(1, 0, t0).unwrap();
        s.take(a.slot, 1, 1000, 500, t0);
        // Too small to split; holder quiet for 4 s.
        let t1 = t0 + Duration::from_secs(4);
        let b = s.claim(2, 5 * MB, t1).unwrap();
        assert!(a.abort.is_cancelled());
        assert_eq!((b.start, b.end), (1000, MB / 4 + 1000));
        assert_eq!(s.left(a.slot), 0);
        // Holder stops on its next chunk.
        assert_eq!(s.take(a.slot, 1, 10, 500, t1), 0);
    }

    #[test]
    fn stuck_cursors_are_quiet_holders_only() {
        let mut s = fresh(2 * MB, 2);
        let t0 = Instant::now();
        let a = s.claim(1, 0, t0).unwrap();
        let b = s.claim(2, 0, t0).unwrap();
        s.take(a.slot, 1, 1000, 500, t0);
        let t1 = t0 + Duration::from_secs(6);
        // Only the second holder keeps receiving.
        s.take(b.slot, 2, 2000, 500, t1);
        assert_eq!(s.stuck_cursors(t1, Duration::from_secs(5)), vec![1000]);
        assert!(s.stuck_cursors(t1, Duration::from_secs(10)).is_empty());
        assert_eq!(s.cursors().len(), 2);
    }

    #[test]
    fn a_stuck_holder_hands_over_all_it_has_left() {
        let mut s = fresh(8 * MB, 1);
        let t0 = Instant::now();
        let a = s.claim(1, 0, t0).unwrap();
        s.take(a.slot, 1, MB, MB, t0 + Duration::from_millis(500));
        assert!(s.holding(1));
        assert!(!s.holding(2));
        // Quiet for longer than STUCK_AFTER: a connection with a known speed takes all of the
        // rest, not half.
        let t1 = t0 + Duration::from_millis(500) + STUCK_AFTER;
        let b = s.claim(2, MB, t1).unwrap();
        assert_eq!((b.start, b.end), (MB, 8 * MB));
        assert!(a.abort.is_cancelled());
        assert!(!s.holding(1), "the stuck holder has nothing left");
    }

    #[test]
    fn an_undone_split_goes_back_to_the_stream_that_carries_it() {
        let mut s = fresh(8 * MB, 1);
        let t0 = Instant::now();
        let a = s.claim(1, 0, t0).unwrap();
        s.take(a.slot, 1, MB, MB, t0 + Duration::from_millis(500));
        let t1 = t0 + SPLIT_AFTER;
        let b = s.claim(2, 0, t1).unwrap();
        assert!(b.start > MB && b.end == 8 * MB);
        assert_eq!(s.left(a.slot), b.start - MB, "the holder was cut short");
        // The newcomer is closed before it received anything: its part goes back.
        s.release(b.slot, 2);
        assert_eq!(s.left(a.slot), 7 * MB, "the holder's stream carries on to the end");
        assert_eq!(s.slots.len(), 1, "no piece left waiting for a new request");
    }

    #[test]
    fn a_holder_reads_on_through_written_bytes_to_a_waiting_piece() {
        let mut s = fresh(8 * MB, 1);
        let t0 = Instant::now();
        let a = s.claim(1, 0, t0).unwrap();
        let t1 = t0 + SPLIT_AFTER;
        s.take(a.slot, 1, MB, MB, t1);
        s.record_written(0, MB);
        let b = s.claim(2, 0, t1).unwrap();
        let cut = b.start;
        // The newcomer brings 200 KB, then is closed: its rest waits for a connection.
        let got = 200 << 10;
        s.take(b.slot, 2, got, MB, t1);
        s.record_written(cut, cut + got);
        s.release(b.slot, 2);
        // The holder reaches its cut and carries on to the end of the file, re-reading the
        // newcomer's few bytes rather than asking again.
        let before = s.left(a.slot);
        assert_eq!(s.take(a.slot, 1, before + 1000, MB, t1), before + 1000);
        assert_eq!(s.left(a.slot), 8 * MB - cut - 1000);
        assert_eq!(s.slots.len(), 1);
    }

    #[test]
    fn a_holder_stops_where_another_connection_works() {
        let mut s = fresh(8 * MB, 1);
        let t0 = Instant::now();
        let a = s.claim(1, 0, t0).unwrap();
        let t1 = t0 + SPLIT_AFTER;
        let b = s.claim(2, 0, t1).unwrap();
        let left = s.left(a.slot);
        assert_eq!(s.take(a.slot, 1, left + 1000, MB, t1), left, "stops at the cut");
        assert!(s.left(b.slot) > 0);
    }

    #[test]
    fn fast_holder_is_left_alone() {
        let mut s = fresh(MB / 2, 1);
        let t0 = Instant::now();
        let a = s.claim(1, 0, t0).unwrap();
        let t1 = t0 + Duration::from_secs(4);
        s.take(a.slot, 1, 1000, 10 * MB, t1);
        assert!(s.claim(2, MB, t1).is_none());
    }

    #[test]
    fn completion_and_double_writes() {
        let mut s = fresh(MB, 1);
        let now = Instant::now();
        let a = s.claim(1, 0, now).unwrap();
        assert_eq!(s.take(a.slot, 1, MB + 5, 1, now), MB);
        s.record_written(0, MB / 2);
        s.record_written(0, MB);
        s.release(a.slot, 1);
        assert!(s.is_complete());
        assert_eq!(s.downloaded(), MB);
        assert!(s.claim(2, 0, now).is_none());
    }

    #[test]
    fn unsplittable_restarts_from_zero() {
        let mut s = Sched::new(Some(5 * MB), false, RangeSet::new(), 4);
        let now = Instant::now();
        let a = s.claim(1, 0, now).unwrap();
        assert!(s.claim(2, 0, now).is_none());
        s.take(a.slot, 1, MB, 1, now);
        s.record_written(0, MB);
        s.release(a.slot, 1);
        assert_eq!(s.downloaded(), 0);
        let b = s.claim(2, 0, now).unwrap();
        assert_eq!(b.start, 0);
    }

    #[test]
    fn open_ended_body() {
        let mut s = Sched::new(None, true, RangeSet::new(), 4);
        let now = Instant::now();
        let a = s.claim(1, 0, now).unwrap();
        assert_eq!(a.end, OPEN_END);
        s.take(a.slot, 1, 1234, 1, now);
        s.record_written(0, 1234);
        s.end_open_slot(a.slot);
        s.release(a.slot, 1);
        assert_eq!(s.total(), Some(1234));
        assert!(s.is_complete());
    }

    #[test]
    fn segment_sizes() {
        assert_eq!(segment_size(20 * MB, 4), 5 * MB);
        assert_eq!(segment_size(100 * MB, 8), 100 * MB / 8);
        assert_eq!(segment_size(MB / 2, 4), MIN_SEGMENT);
    }
}
