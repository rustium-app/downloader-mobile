//! How many connections each network runs for one download. Pure (time passed in) so the rules
//! are unit-testable.
//!
//! The rule: never slower than one plain connection. A download starts on one connection, on
//! the network that answered first. More are added in steps (1, 2, 4... on each network; a new
//! network joins with one), and a step is kept only when that network's speed rose by GAIN
//! without the total falling. A step that did not help is undone and not tried again for
//! NO_GAIN_HOLD. When the server pushes back (429, 503) a network keeps the connections it has
//! left and may try one more after REFUSAL_RECOVER. A network whose connections fail, that
//! carries nothing, or that is far slower than the best one is dropped for a while.

use crate::types::NetworkId;
use std::collections::VecDeque;
use std::time::{Duration, Instant};

/// Data the first connection must have delivered for before anything is added.
const WARMUP: Duration = Duration::from_millis(1000);
/// Speeds are compared over windows this long.
const WINDOW: Duration = Duration::from_millis(1000);
/// A step must raise its network's speed by this share to be kept...
const GAIN: f64 = 0.10;
/// ...and is kept after half a window already when it raised it by this much (a server that
/// caps each connection shows it at once).
const CLEAR_GAIN: f64 = 0.30;
/// ...and must not lower the total by more than this share (measuring noise).
const NOISE: f64 = 0.05;
/// A step that lowered its network's speed or the total by more than this share made things
/// slower (a server that punishes extra connections): its connections close at once. A smaller
/// dip is the new connection's start on a full line: it finishes its piece first, since closing
/// one mid-piece leaves the other to regain its speed from a dip.
const HURT: f64 = 0.25;
/// New connections that deliver nothing within this long fail their step.
const FIRST_BYTE_LIMIT: Duration = Duration::from_secs(4);
/// A network whose connections each carry under this share of what the best network's
/// connections carry is dropped (compared per connection, so a network that just joined with
/// one is not held against one running several).
const FAR_SLOWER: f64 = 0.1;
/// Networks are compared over this long, once each has run that long.
const COMPARE_OVER: Duration = Duration::from_secs(3);
/// A network in use that delivers nothing for this long, while another delivers, is dropped.
const DEAD_AFTER: Duration = Duration::from_secs(5);
/// After a step that did not help, how long before one more connection is tried.
const NO_GAIN_HOLD: Duration = Duration::from_secs(30);
/// After a server refused a network's extra connection, how long before it may try one more.
pub(crate) const REFUSAL_RECOVER: Duration = Duration::from_secs(60);
/// A dropped network rests this long, twice as long each time, up to OUT_MAX.
const OUT_BASE: Duration = Duration::from_secs(20);
const OUT_MAX: Duration = Duration::from_secs(300);
/// No step starts when the download should end sooner than this.
const ENDGAME: Duration = Duration::from_secs(2);
/// Speed history kept.
const KEEP: Duration = Duration::from_secs(20);
/// At most one helper for stuck connections this often: when helpers get stuck too, the
/// server or the network is pausing everyone, and more helpers only start more waits.
const RESCUE_EVERY: Duration = Duration::from_secs(10);
/// A network now carrying under this share of its best over the last KEEP has sagged (a
/// connection that came out of a loss burst slow can stay slow for many seconds): one more
/// connection is tried even while "more did not help" holds, at most every RESCUE_EVERY.
const SAG: f64 = 0.5;

/// One usable network as the supervisor sees it this tick.
#[derive(Debug, Clone)]
pub(crate) struct NetNow {
    pub id: NetworkId,
    /// Bytes this download has received over it.
    pub bytes: u64,
    /// Its open connections that have not received a byte yet.
    pub fresh: usize,
}

/// What the supervisor knows this tick.
#[derive(Debug)]
pub(crate) struct Tick<'a> {
    pub now: Instant,
    /// Usable networks, best first.
    pub nets: &'a [NetNow],
    /// Most connections one network may run (the user's setting).
    pub max_per_net: usize,
    /// Most connections in all.
    pub max_total: usize,
    /// Bytes still to fetch, when known.
    pub left: Option<u64>,
    /// A connection holds bytes it has received nothing of for a while, and no other is free
    /// to take them over.
    pub stuck: bool,
}

/// Why a network may not grow for now.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Cap {
    NoGain,
    Refused,
}

#[derive(Debug, Clone, Copy)]
struct Ceiling {
    most: usize,
    until: Instant,
    why: Cap,
}

/// A change being tried: `from` to `to` connections since `at`.
#[derive(Debug, Clone, Copy)]
struct Step {
    from: usize,
    to: usize,
    at: Instant,
    /// The network's speed, and the total, before the step.
    base: f64,
    base_total: f64,
    /// When every new connection had delivered (the judging window starts then).
    data_at: Option<Instant>,
}

#[derive(Debug)]
struct Net {
    id: NetworkId,
    target: usize,
    ceiling: Option<Ceiling>,
    out_until: Option<Instant>,
    outs: u32,
    step: Option<Step>,
    /// Grow one at a time (after a step that did not help).
    fine: bool,
    /// When `target` last changed.
    changed: Instant,
    /// When it started its current run of connections (target went above 0).
    since: Option<Instant>,
    /// When it last received data.
    last_data: Option<Instant>,
    /// Speeds measured by the step just kept, for the next step's base.
    kept: Option<(f64, f64, Instant)>,
    /// When it last got a connection because its speed sagged.
    sagged: Option<Instant>,
}

impl Net {
    fn new(id: NetworkId, now: Instant) -> Self {
        Self {
            id,
            target: 0,
            ceiling: None,
            out_until: None,
            outs: 0,
            step: None,
            fine: false,
            changed: now,
            since: None,
            last_data: None,
            kept: None,
            sagged: None,
        }
    }

    fn set_target(&mut self, n: usize, now: Instant) {
        if n != self.target {
            if self.target == 0 {
                self.since = Some(now);
                self.last_data = None;
            }
            if n == 0 {
                self.since = None;
            }
            self.target = n;
            self.changed = now;
        }
    }
}

struct Sample {
    at: Instant,
    total: u64,
    nets: Vec<(NetworkId, u64)>,
}

/// One running download's connection plan.
pub(crate) struct Ramp {
    nets: Vec<Net>,
    samples: VecDeque<Sample>,
    /// Bytes carried by networks that have since left the usable list.
    gone: u64,
    /// The network that answered the probe: the first connection goes there.
    first: NetworkId,
    first_data: Option<Instant>,
    /// When the last helper for a stuck connection was added.
    rescued: Option<Instant>,
}

/// What changed this tick, for the log.
#[derive(Debug, Clone, PartialEq)]
pub(crate) enum Event {
    Step { net: NetworkId, from: usize, to: usize },
    Kept { net: NetworkId, conns: usize, speed: u64 },
    /// `hurt`: the step made things slower, so the extra connections close at once; otherwise
    /// they finish the piece they are on first (closing one mid-piece costs a new request).
    Undone { net: NetworkId, conns: usize, hurt: bool },
    Dropped { net: NetworkId, why: &'static str, rest: Duration },
}

impl Ramp {
    pub(crate) fn new(first: NetworkId) -> Self {
        Self { nets: Vec::new(), samples: VecDeque::new(), gone: 0, first, first_data: None, rescued: None }
    }

    /// Connections `id` should run now.
    pub(crate) fn target(&self, id: &NetworkId) -> usize {
        self.nets.iter().find(|n| &n.id == id).map_or(0, |n| n.target)
    }

    fn index(&self, id: &NetworkId) -> Option<usize> {
        self.nets.iter().position(|n| &n.id == id)
    }

    /// The server answered "too many" (429, 503) on `id`, which has `left` other connections
    /// still open: it keeps those, and may try one more after REFUSAL_RECOVER.
    pub(crate) fn refused(&mut self, id: &NetworkId, left: usize, now: Instant) {
        let Some(i) = self.index(id) else { return };
        let n = &mut self.nets[i];
        let keep = left.max(1);
        n.step = None;
        n.kept = None;
        n.fine = true;
        n.ceiling = Some(Ceiling { most: keep, until: now + REFUSAL_RECOVER, why: Cap::Refused });
        let target = n.target.min(keep);
        n.set_target(target, now);
    }

    /// A connection on `id` gave up after failing again and again. If the network still
    /// delivers on its other connections, that one was one too many; otherwise the network
    /// rests (with no other network, nothing runs while it rests, then it tries again).
    pub(crate) fn failed(&mut self, id: &NetworkId, now: Instant) -> Option<Event> {
        let i = self.index(id)?;
        let n = &mut self.nets[i];
        let delivering = n.last_data.is_some_and(|d| now.saturating_duration_since(d) < DEAD_AFTER);
        if delivering && n.target > 1 {
            let keep = n.target - 1;
            n.step = None;
            n.kept = None;
            n.fine = true;
            n.ceiling = Some(Ceiling { most: keep, until: now + NO_GAIN_HOLD, why: Cap::NoGain });
            n.set_target(keep, now);
            return Some(Event::Undone { net: n.id.clone(), conns: keep, hurt: false });
        }
        if delivering {
            // Its only connection failed while data still came: try again at once.
            return None;
        }
        Some(self.drop_net(i, now, "its connections kept failing"))
    }

    fn drop_net(&mut self, i: usize, now: Instant, why: &'static str) -> Event {
        let n = &mut self.nets[i];
        n.outs = n.outs.saturating_add(1);
        let rest = OUT_BASE.saturating_mul(1 << (n.outs - 1).min(8)).min(OUT_MAX);
        n.out_until = Some(now + rest);
        n.step = None;
        n.kept = None;
        n.ceiling = None;
        n.fine = false;
        n.set_target(0, now);
        Event::Dropped { net: n.id.clone(), why, rest }
    }

    fn bytes_at(&self, id: Option<&NetworkId>, at: Instant) -> u64 {
        let s = self.samples.iter().rev().find(|s| s.at <= at).or(self.samples.front());
        match (s, id) {
            (None, _) => 0,
            (Some(s), None) => s.total,
            (Some(s), Some(id)) => s.nets.iter().find(|(n, _)| n == id).map_or(0, |(_, b)| *b),
        }
    }

    /// Bytes per second over [from, to]; `id` None: all networks together.
    fn speed(&self, id: Option<&NetworkId>, from: Instant, to: Instant) -> f64 {
        let secs = to.saturating_duration_since(from).as_secs_f64();
        if secs <= 0.0 {
            return 0.0;
        }
        self.bytes_at(id, to).saturating_sub(self.bytes_at(id, from)) as f64 / secs
    }

    fn record(&mut self, t: &Tick) {
        let nets: Vec<(NetworkId, u64)> = t.nets.iter().map(|n| (n.id.clone(), n.bytes)).collect();
        // Bytes of networks that left keep counting in the total.
        if let Some(last) = self.samples.back() {
            self.gone += last.nets.iter().filter(|(id, _)| !nets.iter().any(|(n, _)| n == id)).map(|(_, b)| *b).sum::<u64>();
        }
        let total = nets.iter().map(|(_, b)| *b).sum::<u64>() + self.gone;
        let total = total.max(self.samples.back().map_or(0, |s| s.total));
        self.samples.push_back(Sample { at: t.now, total, nets });
        while self.samples.front().is_some_and(|s| t.now.saturating_duration_since(s.at) > KEEP) {
            self.samples.pop_front();
        }
    }

    /// Updates the plan for this tick; returns what changed.
    pub(crate) fn tick(&mut self, t: &Tick) -> Vec<Event> {
        let now = t.now;
        let prev: Vec<(NetworkId, u64)> = self.samples.back().map(|s| s.nets.clone()).unwrap_or_default();
        self.record(t);
        let mut events = Vec::new();

        // Follow the usable list, best first: new networks join idle, gone ones leave.
        self.nets.retain(|n| t.nets.iter().any(|x| x.id == n.id));
        for x in t.nets {
            if self.index(&x.id).is_none() {
                self.nets.push(Net::new(x.id.clone(), now));
            }
        }
        self.nets.sort_by_key(|n| t.nets.iter().position(|x| x.id == n.id));
        for (n, x) in self.nets.iter_mut().zip(t.nets) {
            if n.out_until.is_some_and(|u| u <= now) {
                n.out_until = None;
            }
            if n.ceiling.is_some_and(|c| c.until <= now) {
                n.ceiling = None;
                n.fine = true;
            }
            let before = prev.iter().find(|(id, _)| id == &x.id).map_or(0, |(_, b)| *b);
            if x.bytes > before {
                n.last_data = Some(now);
            }
            // The user lowered the connection count.
            if n.target > t.max_per_net {
                n.step = None;
                n.set_target(t.max_per_net, now);
            }
        }
        // ...or the total.
        let mut over = self.nets.iter().map(|n| n.target).sum::<usize>().saturating_sub(t.max_total.max(1));
        for n in self.nets.iter_mut().rev() {
            let cut = over.min(n.target);
            if cut > 0 {
                n.step = None;
                n.set_target(n.target - cut, now);
                over -= cut;
            }
        }

        // Someone must run: the network that answered first, else the best one not resting.
        if self.nets.iter().all(|n| n.target == 0) {
            let pick = self
                .nets
                .iter()
                .position(|n| n.id == self.first && n.out_until.is_none())
                .or_else(|| self.nets.iter().position(|n| n.out_until.is_none()));
            if let Some(i) = pick {
                self.nets[i].set_target(1, now);
            }
        }

        let total = self.samples.back().map_or(0, |s| s.total);
        if self.first_data.is_none() && total > 0 {
            self.first_data = Some(now);
        }
        let Some(first_data) = self.first_data else { return events };
        if now.saturating_duration_since(first_data) < WARMUP {
            return events;
        }
        self.judge(t, &mut events);
        self.drop_slow(t, &mut events);
        self.start_steps(t, &mut events);
        events
    }

    /// The most one connection carries on any running network over [from, to], leaving out
    /// `except`.
    fn best_per_conn(&self, from: Instant, to: Instant, except: Option<&NetworkId>) -> f64 {
        self.nets
            .iter()
            .filter(|n| n.target > 0 && Some(&n.id) != except)
            .map(|n| self.speed(Some(&n.id), from, to) / n.target as f64)
            .fold(0.0, f64::max)
    }

    fn judge(&mut self, t: &Tick, events: &mut Vec<Event>) {
        let now = t.now;
        for i in 0..self.nets.len() {
            let Some(mut s) = self.nets[i].step else { continue };
            let id = self.nets[i].id.clone();
            let Some(data_at) = s.data_at else {
                let fresh = t.nets.iter().find(|x| x.id == id).map_or(0, |x| x.fresh);
                let flowing = s.from > 0 || self.bytes_at(Some(&id), now) > self.bytes_at(Some(&id), s.at);
                if fresh == 0 && flowing {
                    s.data_at = Some(now);
                    self.nets[i].step = Some(s);
                } else if now.saturating_duration_since(s.at) >= FIRST_BYTE_LIMIT {
                    // New connections that deliver nothing hold pieces they do not fetch.
                    events.push(self.fail_step(i, now, true));
                }
                continue;
            };
            let waited = now.saturating_duration_since(data_at);
            if waited < WINDOW / 2 {
                continue;
            }
            let net = self.speed(Some(&id), data_at, now);
            let total = self.speed(None, data_at, now);
            let held = total >= s.base_total * (1.0 - NOISE);
            let clear = s.from > 0 && net >= s.base * (1.0 + CLEAR_GAIN) && held;
            let hurt = s.from > 0 && (net < s.base * (1.0 - HURT) || total < s.base_total * (1.0 - HURT));
            // A clear gain is kept, and a clear loss undone, after half a window already.
            if waited < WINDOW && !clear && !hurt {
                continue;
            }
            let ok = if s.from == 0 {
                let per = net / s.to.max(1) as f64;
                net > 0.0 && per >= self.best_per_conn(data_at, now, Some(&id)) * FAR_SLOWER && held
            } else {
                net >= s.base * (1.0 + GAIN) && held
            };
            if ok {
                let n = &mut self.nets[i];
                n.step = None;
                n.kept = Some((net, total, now));
                events.push(Event::Kept { net: id, conns: n.target, speed: net as u64 });
            } else {
                events.push(self.fail_step(i, now, hurt));
            }
        }
    }

    fn fail_step(&mut self, i: usize, now: Instant, hurt: bool) -> Event {
        let Some(s) = self.nets[i].step.take() else {
            return Event::Undone { net: self.nets[i].id.clone(), conns: self.nets[i].target, hurt };
        };
        if s.from == 0 {
            return self.drop_net(i, now, "it added no speed");
        }
        let n = &mut self.nets[i];
        n.set_target(s.from, now);
        n.kept = None;
        n.fine = true;
        n.ceiling = Some(Ceiling { most: s.from, until: now + NO_GAIN_HOLD, why: Cap::NoGain });
        Event::Undone { net: n.id.clone(), conns: s.from, hurt }
    }

    /// Drops networks that carry nothing, or far less than the best one.
    fn drop_slow(&mut self, t: &Tick, events: &mut Vec<Event>) {
        let now = t.now;
        let settled = |n: &Net| {
            n.target > 0 && n.step.is_none() && n.since.is_some_and(|s| now.saturating_duration_since(s) >= COMPARE_OVER)
        };
        if self.nets.iter().filter(|n| n.target > 0).count() < 2 {
            return;
        }
        let from = now.checked_sub(COMPARE_OVER).unwrap_or(now);
        // Per connection, over the last COMPARE_OVER.
        let speeds: Vec<f64> =
            self.nets.iter().map(|n| self.speed(Some(&n.id), from, now) / n.target.max(1) as f64).collect();
        let best = self.nets.iter().zip(&speeds).filter(|(n, _)| n.target > 0).map(|(_, s)| *s).fold(0.0, f64::max);
        let others_flow = |i: usize| self.nets.iter().enumerate().any(|(k, n)| {
            k != i && n.target > 0 && n.last_data.is_some_and(|d| now.saturating_duration_since(d) < Duration::from_secs(1))
        });
        let mut drop = Vec::new();
        for (i, n) in self.nets.iter().enumerate() {
            if !settled(n) {
                continue;
            }
            let quiet = n.last_data.or(n.since).is_some_and(|d| now.saturating_duration_since(d) >= DEAD_AFTER);
            if quiet && others_flow(i) {
                drop.push((i, "it carried nothing"));
            } else if best > 0.0 && speeds[i] < best * FAR_SLOWER {
                drop.push((i, "it was far slower than the best network"));
            }
        }
        for (i, why) in drop {
            // Never drop the last one running.
            if self.nets.iter().filter(|n| n.target > 0).count() > 1 {
                events.push(self.drop_net(i, now, why));
            }
        }
    }

    /// Whether `id` now carries under SAG of the most it carried over any WINDOW in the kept
    /// history (measured over the last two windows, so one slow moment does not count).
    fn sagging(&self, id: &NetworkId, now: Instant) -> bool {
        let recent = self.speed(Some(id), now.checked_sub(WINDOW * 2).unwrap_or(now), now);
        let mut best = 0.0f64;
        let mut at = self.samples.front().map_or(now, |s| s.at);
        while at + WINDOW <= now {
            best = best.max(self.speed(Some(id), at, at + WINDOW));
            at += WINDOW / 2;
        }
        best > 0.0 && recent < best * SAG
    }

    fn start_steps(&mut self, t: &Tick, events: &mut Vec<Event>) {
        let now = t.now;
        let from = now.checked_sub(WINDOW).unwrap_or(now);
        let total_now = self.speed(None, from, now);
        // Nearly done: a new connection would only cut what is left into smaller requests.
        if t.left.is_some_and(|l| total_now > 0.0 && (l as f64 / total_now) < ENDGAME.as_secs_f64()) {
            return;
        }
        let mut used: usize = self.nets.iter().map(|n| n.target).sum();
        // A stuck connection gets a helper on the best network running.
        let may_rescue = t.stuck && self.rescued.is_none_or(|at| now.saturating_duration_since(at) >= RESCUE_EVERY);
        let rescue_at =
            if may_rescue { self.nets.iter().position(|n| n.target > 0 && n.out_until.is_none()) } else { None };
        for i in 0..self.nets.len() {
            let room = t.max_total.saturating_sub(used);
            let n = &self.nets[i];
            if room == 0 || n.step.is_some() || n.out_until.is_some() {
                continue;
            }
            let fresh = t.nets.iter().find(|x| x.id == n.id).map_or(0, |x| x.fresh);
            // A stuck connection needs a helper even when more did not help before, and so does
            // a network that sagged; a server's refusal still stands.
            let sag = n.target > 0
                && n.since.is_some_and(|s| now.saturating_duration_since(s) >= COMPARE_OVER)
                && n.sagged.is_none_or(|at| now.saturating_duration_since(at) >= RESCUE_EVERY)
                && self.sagging(&n.id, now);
            let rescue = rescue_at == Some(i) || sag;
            let cap = match n.ceiling {
                Some(c) if c.why == Cap::Refused || !rescue => c.most,
                _ => usize::MAX,
            }
            .min(t.max_per_net);
            if n.target >= cap || fresh > 0 {
                continue;
            }
            // Base speeds: what the last kept step measured, else a quiet second just now.
            let (base, base_total) = match n.kept {
                Some((b, bt, at)) if now.saturating_duration_since(at) <= WINDOW => (b, bt),
                _ if now.saturating_duration_since(n.changed) >= WINDOW => (self.speed(Some(&n.id), from, now), total_now),
                _ if n.target == 0 => (0.0, total_now),
                _ => continue,
            };
            let to = if n.target == 0 || n.fine || rescue { n.target + 1 } else { n.target * 2 };
            let to = to.min(cap).min(n.target + room);
            if rescue_at == Some(i) {
                self.rescued = Some(now);
            }
            let n = &mut self.nets[i];
            if sag {
                n.sagged = Some(now);
            }
            n.step = Some(Step { from: n.target, to, at: now, base, base_total, data_at: None });
            n.kept = None;
            events.push(Event::Step { net: n.id.clone(), from: n.target, to });
            used += to - n.target;
            n.set_target(to, now);
        }
    }

}

#[cfg(test)]
mod tests {
    use super::*;

    const MB: u64 = 1 << 20;

    fn id(s: &str) -> NetworkId {
        NetworkId(s.into())
    }

    /// A fake download: each network delivers bytes per second by a rule of its connections.
    struct Sim {
        ramp: Ramp,
        now: Instant,
        bytes: Vec<(NetworkId, f64)>,
        /// Ticks since each network's connection count last changed (new connections ramp up).
        max_per_net: usize,
        log: Vec<Event>,
    }

    impl Sim {
        fn new(nets: &[&str]) -> Self {
            Self {
                ramp: Ramp::new(id(nets[0])),
                now: Instant::now(),
                bytes: nets.iter().map(|n| (id(n), 0.0)).collect(),
                max_per_net: 4,
                log: Vec::new(),
            }
        }

        /// Runs `secs` of ticks; `rate(net, conns)` is the network's speed with that many.
        fn run(&mut self, secs: f64, rate: impl Fn(&str, usize) -> f64) {
            let ticks = (secs / 0.25) as usize;
            for _ in 0..ticks {
                self.now += Duration::from_millis(250);
                for (n, b) in self.bytes.iter_mut() {
                    *b += rate(&n.0, self.ramp.target(n)) * 0.25;
                }
                let nets: Vec<NetNow> =
                    self.bytes.iter().map(|(n, b)| NetNow { id: n.clone(), bytes: *b as u64, fresh: 0 }).collect();
                let t = Tick {
                    now: self.now,
                    nets: &nets,
                    max_per_net: self.max_per_net,
                    max_total: 16,
                    left: None,
                    stuck: false,
                };
                self.log.extend(self.ramp.tick(&t));
            }
        }

        fn conns(&self, net: &str) -> usize {
            self.ramp.target(&id(net))
        }
    }

    #[test]
    fn starts_on_one_and_grows_while_speed_rises() {
        let mut s = Sim::new(&["wifi"]);
        // 1 MB/s per connection, no other limit: every step helps.
        s.run(0.5, |_, c| c as f64 * MB as f64);
        assert_eq!(s.conns("wifi"), 1, "one connection to start");
        s.run(8.0, |_, c| c as f64 * MB as f64);
        assert_eq!(s.conns("wifi"), 4, "grew to the most allowed: {:?}", s.log);
    }

    #[test]
    fn stays_on_one_when_more_do_not_help() {
        let mut s = Sim::new(&["wifi"]);
        // The line is full with one connection.
        s.run(20.0, |_, c| if c > 0 { 2.0 * MB as f64 } else { 0.0 });
        assert_eq!(s.conns("wifi"), 1, "{:?}", s.log);
        assert!(s.log.iter().any(|e| matches!(e, Event::Undone { conns: 1, .. })));
        // No new step while the hold lasts.
        let steps = s.log.iter().filter(|e| matches!(e, Event::Step { .. })).count();
        assert_eq!(steps, 1, "{:?}", s.log);
    }

    #[test]
    fn backs_off_when_more_connections_hurt() {
        let mut s = Sim::new(&["wifi"]);
        // A server that slows a client down once it opens more than one connection.
        s.run(10.0, |_, c| match c {
            0 => 0.0,
            1 => 2.0 * MB as f64,
            _ => 0.3 * MB as f64,
        });
        assert_eq!(s.conns("wifi"), 1, "{:?}", s.log);
    }

    #[test]
    fn a_far_slower_network_is_dropped() {
        let mut s = Sim::new(&["wifi", "phone"]);
        s.run(10.0, |n, c| {
            let per = if n == "wifi" { 2.0 * MB as f64 } else { 20_000.0 };
            per * c.min(1) as f64
        });
        assert_eq!(s.conns("phone"), 0, "{:?}", s.log);
        assert!(s.conns("wifi") >= 1);
        assert!(s.log.iter().any(|e| matches!(e, Event::Dropped { net, .. } if net.0 == "phone")), "{:?}", s.log);
    }

    #[test]
    fn a_dead_network_is_dropped_and_rests() {
        let mut s = Sim::new(&["wifi", "dead"]);
        s.run(8.0, |n, c| if n == "wifi" && c > 0 { 2.0 * MB as f64 } else { 0.0 });
        assert_eq!(s.conns("dead"), 0, "{:?}", s.log);
        // It rests for OUT_BASE before it is tried again.
        let tried = s.log.iter().filter(|e| matches!(e, Event::Step { net, .. } if net.0 == "dead")).count();
        s.run(10.0, |n, c| if n == "wifi" && c > 0 { 2.0 * MB as f64 } else { 0.0 });
        let again = s.log.iter().filter(|e| matches!(e, Event::Step { net, .. } if net.0 == "dead")).count();
        assert_eq!(tried, again, "no new try while it rests: {:?}", s.log);
    }

    #[test]
    fn two_good_networks_both_run() {
        let mut s = Sim::new(&["wifi", "phone"]);
        s.run(12.0, |_, c| c as f64 * MB as f64);
        assert_eq!((s.conns("wifi"), s.conns("phone")), (4, 4), "{:?}", s.log);
    }

    #[test]
    fn refusal_keeps_what_is_left_and_recovers_later() {
        let mut s = Sim::new(&["wifi"]);
        s.run(8.0, |_, c| c as f64 * MB as f64);
        assert_eq!(s.conns("wifi"), 4);
        let at = s.now;
        s.ramp.refused(&id("wifi"), 2, at);
        assert_eq!(s.conns("wifi"), 2);
        s.run(REFUSAL_RECOVER.as_secs_f64() - 1.0, |_, c| c as f64 * MB as f64);
        assert_eq!(s.conns("wifi"), 2, "no more before REFUSAL_RECOVER");
        s.run(1.5, |_, c| c as f64 * MB as f64);
        assert_eq!(s.conns("wifi"), 3, "one more after it: {:?}", s.log);
    }

    #[test]
    fn a_stuck_connection_gets_a_helper() {
        let mut s = Sim::new(&["wifi"]);
        s.run(20.0, |_, c| if c > 0 { 2.0 * MB as f64 } else { 0.0 });
        assert_eq!(s.conns("wifi"), 1);
        let nets = [NetNow { id: id("wifi"), bytes: s.bytes[0].1 as u64, fresh: 0 }];
        s.now += Duration::from_millis(250);
        let t = Tick { now: s.now, nets: &nets, max_per_net: 4, max_total: 16, left: None, stuck: true };
        s.ramp.tick(&t);
        assert_eq!(s.conns("wifi"), 2, "a helper despite the no-gain hold");
    }

    #[test]
    fn a_network_that_sags_tries_a_fresh_connection() {
        let mut s = Sim::new(&["wifi"]);
        // The line is full with one connection: more did not help.
        s.run(6.0, |_, c| if c > 0 { 4.0 * MB as f64 } else { 0.0 });
        assert_eq!(s.conns("wifi"), 1);
        // Then that connection drops to a quarter: a second one is tried during the hold.
        s.run(3.0, |_, c| match c {
            0 => 0.0,
            1 => MB as f64,
            _ => 4.0 * MB as f64,
        });
        assert_eq!(s.conns("wifi"), 2, "{:?}", s.log);
    }

    #[test]
    fn user_limits_apply_at_once() {
        let mut s = Sim::new(&["wifi"]);
        s.run(8.0, |_, c| c as f64 * MB as f64);
        assert_eq!(s.conns("wifi"), 4);
        s.max_per_net = 2;
        s.run(0.25, |_, c| c as f64 * MB as f64);
        assert_eq!(s.conns("wifi"), 2);
    }

    #[test]
    fn a_failing_network_rests_and_the_next_takes_over() {
        let mut s = Sim::new(&["wifi", "phone"]);
        // Wi-Fi delivers nothing and its connection gives up.
        s.run(0.5, |n, c| if n == "wifi" { 0.0 } else { c as f64 * MB as f64 });
        let now = s.now;
        assert!(matches!(s.ramp.failed(&id("wifi"), now), Some(Event::Dropped { .. })));
        s.run(0.25, |n, c| if n == "wifi" { 0.0 } else { c as f64 * MB as f64 });
        assert_eq!(s.conns("wifi"), 0);
        assert_eq!(s.conns("phone"), 1);
    }

    #[test]
    fn one_failing_connection_on_a_working_network_is_one_too_many() {
        let mut s = Sim::new(&["wifi"]);
        s.run(8.0, |_, c| c as f64 * MB as f64);
        assert_eq!(s.conns("wifi"), 4);
        let now = s.now;
        assert!(matches!(s.ramp.failed(&id("wifi"), now), Some(Event::Undone { conns: 3, .. })));
        assert_eq!(s.conns("wifi"), 3, "the network keeps running");
    }
}
