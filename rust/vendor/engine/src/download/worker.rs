//! One connection of one download, pinned to one network: claims work, fetches it, writes it.

use super::file::write_all_at;
use super::http::{content_length, error_chain, get, header, parse_content_range, status_error, FetchError};
use super::sched::{Assignment, OPEN_END};
use super::Live;
use crate::lock;
use crate::net::NetHandle;
use crate::speed::{jitter, Meter};
use http::{Response, StatusCode};
use http_body_util::BodyExt;
use hyper::body::Incoming;
use std::fs::File;
use std::sync::Arc;
use std::time::{Duration, Instant};
use tokio_util::sync::CancellationToken;

/// A connection that receives nothing for this long is dropped and retried. Long enough for a
/// server or network that pauses for a while and then carries on (a free connection takes
/// over a stuck one's bytes much sooner; see sched.rs).
const STALL_TIMEOUT: Duration = Duration::from_secs(20);
/// How often an idle connection looks for work it could take over.
const IDLE_POLL: Duration = Duration::from_millis(300);
/// Received bytes are written in batches of up to this much...
const WRITE_CHUNK: usize = 512 * 1024;
/// ...or after this long, so a slow connection's bytes still reach the disk promptly.
const MAX_BUFFER_AGE: Duration = Duration::from_millis(500);
// Failed requests in a row before a connection gives up (its network then rests a while):
// 8 on phones (the desktop lets the user choose).
pub(crate) const MAX_FAILURES: u32 = 8;
const BACKOFF_BASE: Duration = Duration::from_secs(1);
const BACKOFF_MAX: Duration = Duration::from_secs(15);

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum Exit {
    /// The download is complete.
    Done,
    Cancelled,
    /// Too many failures in a row, or the disk failed.
    Exhausted,
    /// The server said "too many" (429/503) while serving this download's other connections:
    /// it wants fewer connections from us, so this one closes.
    Refused,
}

/// Other connections received data this recently: the server is serving, just not this one.
const OTHERS_SERVED_WITHIN: Duration = Duration::from_secs(3);
/// This connection received data this recently itself: a "too many" answer is most likely about
/// its own stream that just ended (servers free a slot only when they notice the close), so it
/// waits once and asks again instead of closing.
const OWN_STREAM_GRACE: Duration = Duration::from_secs(3);
/// How long it waits then: long enough for the server to notice the close.
const OWN_STREAM_WAIT: Duration = Duration::from_millis(400);
/// Longest wait between retries when a busy server asks for longer.
const MAX_BUSY_WAIT: Duration = Duration::from_secs(60);

enum Fail {
    Cancelled,
    Net(FetchError),
    Disk(String),
}

/// Doubling from 1 s up to 15 s.
pub(crate) fn backoff(failures: u32) -> Duration {
    let exp = failures.saturating_sub(1).min(5);
    (BACKOFF_BASE * 2u32.pow(exp)).min(BACKOFF_MAX)
}

/// Counts an open request in the download's `connections` for as long as it lives.
struct ConnGuard<'a>(&'a Live);

impl<'a> ConnGuard<'a> {
    fn new(live: &'a Live) -> Self {
        lock(&live.state).connections += 1;
        Self(live)
    }
}

impl Drop for ConnGuard<'_> {
    fn drop(&mut self) {
        let mut st = lock(&self.0.state);
        st.connections = st.connections.saturating_sub(1);
    }
}

/// Lists this connection in the download's flow for as long as it runs.
struct FlowRecord<'a>(&'a Live, u64);

impl<'a> FlowRecord<'a> {
    fn new(live: &'a Live, worker: u64, net: &NetHandle) -> Self {
        lock(&live.state).open_conn(worker, &net.id);
        Self(live, worker)
    }
}

impl Drop for FlowRecord<'_> {
    fn drop(&mut self) {
        lock(&self.0.state).close_conn(self.1);
    }
}

/// `retire`: finish the piece in hand, then close instead of taking more.
pub(crate) async fn run(
    live: Arc<Live>,
    file: Arc<File>,
    net: NetHandle,
    worker: u64,
    cancel: CancellationToken,
    retire: CancellationToken,
) -> Exit {
    let _flow = FlowRecord::new(&live, worker, &net);
    let mut meter = Meter::new();
    let mut failures = 0u32;
    // When this connection last received data, and whether it already waited out a refusal
    // since then.
    let mut served_at: Option<Instant> = None;
    let mut waited_busy = false;
    loop {
        if cancel.is_cancelled() || retire.is_cancelled() {
            return Exit::Cancelled;
        }
        let claim = {
            let mut st = lock(&live.state);
            if st.sched.is_complete() {
                return Exit::Done;
            }
            st.sched.claim(worker, meter.rate(), Instant::now())
        };
        let Some(a) = claim else {
            tokio::select! {
                _ = cancel.cancelled() => return Exit::Cancelled,
                _ = retire.cancelled() => return Exit::Cancelled,
                _ = live.notify.notified() => {}
                _ = tokio::time::sleep(IDLE_POLL) => {}
            }
            continue;
        };

        let mut got = 0u64;
        let result = fetch(&live, &file, &net, worker, &a, &cancel, &mut meter, &mut got).await;
        {
            let mut st = lock(&live.state);
            st.sched.release(a.slot, worker);
            match &result {
                Err(Fail::Net(e)) => st.note_error(e.is_fatal(), e.message()),
                Err(Fail::Disk(m)) => st.fatal = Some(m.clone()),
                _ => {}
            }
        }
        live.notify.notify_waiters();

        if got > 0 {
            failures = 0;
            served_at = Some(Instant::now());
            waited_busy = false;
        }
        match &result {
            Ok(()) => crate::debug!("w{worker} {} block {}..{} done, {got} bytes", net.id.0, a.start, a.end),
            // The first error in a row, and every fourth after it, go to the local log.
            Err(Fail::Net(e)) if failures.is_multiple_of(4) => crate::note!(
                "connection {worker} on {}: {} after {}",
                crate::log::net(&net.id),
                e.message(),
                crate::log::size(got)
            ),
            Err(Fail::Net(e)) => crate::debug!("w{worker} {} error after {got} bytes: {}", net.id.0, e.message()),
            Err(Fail::Disk(m)) => crate::note!("connection {worker}: disk error: {m}"),
            Err(Fail::Cancelled) => {}
        }
        match result {
            Ok(()) => failures = 0,
            Err(Fail::Cancelled) => return Exit::Cancelled,
            Err(Fail::Disk(_)) => return Exit::Exhausted,
            Err(Fail::Net(e)) => {
                let mut wait = jitter(backoff(failures + 1));
                if let FetchError::Busy(_, after) = e {
                    let others_served = {
                        let st = lock(&live.state);
                        st.connections > 0
                            && st.last_data.is_some_and(|t| t.elapsed() < OTHERS_SERVED_WITHIN)
                    };
                    let own_stream = !waited_busy && served_at.is_some_and(|t| t.elapsed() < OWN_STREAM_GRACE);
                    if own_stream {
                        waited_busy = true;
                        wait = OWN_STREAM_WAIT;
                    } else if others_served {
                        return Exit::Refused;
                    } else {
                        wait = wait.max(after.unwrap_or_default()).min(MAX_BUSY_WAIT);
                    }
                }
                failures += 1;
                if failures >= MAX_FAILURES {
                    return Exit::Exhausted;
                }
                tokio::select! {
                    _ = cancel.cancelled() => return Exit::Cancelled,
                    _ = tokio::time::sleep(wait) => {}
                }
            }
        }
    }
}

/// A write running on a blocking thread; it hands its buffer back for reuse.
type WriteTask = tokio::task::JoinHandle<std::io::Result<Vec<u8>>>;

/// Received bytes waiting to be written at `off`, and the batch before them being written.
/// At most one write is in flight, so reading the next batch overlaps writing this one (a
/// connection no longer waits for the disk between reads) while the disk still holds the pace.
struct Pending {
    buf: Vec<u8>,
    off: u64,
    since: Instant,
    /// The write under way: its task, offset and length.
    writing: Option<(WriteTask, u64, u64)>,
    /// An empty buffer to fill next (the one the last write gave back).
    spare: Vec<u8>,
}

impl Pending {
    fn new(off: u64) -> Self {
        Self { buf: Vec::with_capacity(64 * 1024), off, since: Instant::now(), writing: None, spare: Vec::new() }
    }

    /// Starts writing what is buffered (after the write before it has finished).
    async fn start(&mut self, live: &Live, file: &Arc<File>) -> Result<(), Fail> {
        self.finish(live).await?;
        self.since = Instant::now();
        if self.buf.is_empty() {
            return Ok(());
        }
        let data = std::mem::replace(&mut self.buf, std::mem::take(&mut self.spare));
        let (len, off, f) = (data.len() as u64, self.off, file.clone());
        self.off += len;
        let task = tokio::task::spawn_blocking(move || write_all_at(&f, &data, off).map(|()| data));
        self.writing = Some((task, off, len));
        Ok(())
    }

    /// Waits for the write under way, if any, and books its bytes as done.
    async fn finish(&mut self, live: &Live) -> Result<(), Fail> {
        let Some((task, off, len)) = self.writing.take() else { return Ok(()) };
        let res = task.await;
        let mut st = lock(&live.state);
        st.inflight = st.inflight.saturating_sub(len);
        match res {
            Ok(Ok(mut data)) => {
                st.sched.record_written(off, off + len);
                data.clear();
                self.spare = data;
                Ok(())
            }
            Ok(Err(e)) => Err(Fail::Disk(format!("Cannot write the file: {e}"))),
            Err(e) => Err(Fail::Disk(format!("Write failed: {e}"))),
        }
    }

    /// Writes everything and waits for it. Always called before a connection lets go of its
    /// work: a write must never outlive its connection.
    async fn flush(&mut self, live: &Live, file: &Arc<File>) -> Result<(), Fail> {
        self.start(live, file).await?;
        self.finish(live).await
    }
}

fn transient(msg: &str) -> Fail {
    Fail::Net(FetchError::Transient(msg.to_string()))
}

fn fatal(msg: &str) -> Fail {
    Fail::Net(FetchError::Fatal(msg.to_string()))
}

/// Checks that a response really carries the bytes asked for, before any is written.
fn check_response(live: &Live, a: &Assignment, resp: &Response<Incoming>) -> Result<(), Fail> {
    let status = resp.status();
    if !live.ranges {
        return match status {
            StatusCode::OK => match (live.total, content_length(resp.headers())) {
                (Some(t), Some(len)) if t != len => {
                    Err(fatal("The file on the server changed; restart the download"))
                }
                _ => Ok(()),
            },
            s => Err(Fail::Net(status_error(s, resp.headers()))),
        };
    }
    match status {
        StatusCode::PARTIAL_CONTENT => {
            match header(resp.headers(), "content-range").and_then(|v| parse_content_range(&v)) {
                Some(cr) if cr.total.is_some() && cr.total != live.total => {
                    Err(fatal("The file on the server changed size; restart the download"))
                }
                Some(cr) if cr.start == a.start => Ok(()),
                _ => Err(transient("Server sent a different range than asked")),
            }
        }
        // The whole file from byte 0 serves a slot that starts there; the rest is left unread.
        StatusCode::OK if a.start == 0 => Ok(()),
        StatusCode::OK => Err(fatal("Server stopped honouring range requests")),
        StatusCode::RANGE_NOT_SATISFIABLE => {
            Err(fatal("Server refused the byte range; the file may have changed"))
        }
        s => Err(Fail::Net(status_error(s, resp.headers()))),
    }
}

#[allow(clippy::too_many_arguments)]
async fn fetch(
    live: &Live,
    file: &Arc<File>,
    net: &NetHandle,
    worker: u64,
    a: &Assignment,
    cancel: &CancellationToken,
    meter: &mut Meter,
    got: &mut u64,
) -> Result<(), Fail> {
    let _conn = ConnGuard::new(live);
    let open = a.end == OPEN_END;
    let range = live.ranges.then(|| (a.start, Some(a.end - 1)));
    let fetched = tokio::select! {
        biased;
        _ = cancel.cancelled() => return Err(Fail::Cancelled),
        _ = a.abort.cancelled() => return Ok(()),
        r = get(&net.client, &live.url, range) => r.map_err(Fail::Net)?,
    };
    check_response(live, a, &fetched.resp)?;

    let stall = STALL_TIMEOUT;
    let mut body = fetched.resp.into_body();
    let mut pending = Pending::new(a.start);
    loop {
        let frame = tokio::select! {
            biased;
            _ = cancel.cancelled() => {
                pending.flush(live, file).await?;
                return Err(Fail::Cancelled);
            }
            _ = a.abort.cancelled() => {
                pending.flush(live, file).await?;
                return Ok(());
            }
            f = tokio::time::timeout(stall, body.frame()) => f,
        };
        let data = match frame {
            Err(_) => {
                pending.flush(live, file).await?;
                return Err(transient("Connection stalled"));
            }
            Ok(None) => {
                pending.flush(live, file).await?;
                let mut st = lock(&live.state);
                if open {
                    st.sched.end_open_slot(a.slot);
                    return Ok(());
                }
                return if st.sched.left(a.slot) == 0 {
                    Ok(())
                } else {
                    Err(transient("Connection closed before the block finished"))
                };
            }
            Ok(Some(Err(e))) => {
                pending.flush(live, file).await?;
                return Err(Fail::Net(FetchError::Transient(error_chain(&e))));
            }
            Ok(Some(Ok(frame))) => match frame.into_data() {
                Ok(d) => d,
                Err(_) => continue,
            },
        };

        let n = data.len() as u64;
        meter.add(n);
        let now = Instant::now();
        let (keep, left) = {
            let mut st = lock(&live.state);
            let keep = st.sched.take(a.slot, worker, n, meter.rate(), now);
            st.account(&net.id, worker, keep);
            (keep, st.sched.left(a.slot))
        };
        if keep > 0 {
            lock(&net.meter).add(keep);
            *got += keep;
            pending.buf.extend_from_slice(&data[..keep as usize]);
        }
        if left == 0 || keep < n {
            pending.flush(live, file).await?;
            if keep == n {
                // Let hyper see the end of the body so the connection goes back to the pool.
                let _ = tokio::time::timeout(Duration::from_millis(200), body.frame()).await;
            }
            return Ok(());
        }
        if pending.buf.len() >= WRITE_CHUNK || now.duration_since(pending.since) >= MAX_BUFFER_AGE {
            pending.start(live, file).await?;
        }
        // Speed limits: hold off reading, and the server slows down to match.
        let wait = live.throttle(keep);
        if !wait.is_zero() {
            tokio::select! {
                biased;
                _ = cancel.cancelled() => {
                    pending.flush(live, file).await?;
                    return Err(Fail::Cancelled);
                }
                _ = a.abort.cancelled() => {
                    pending.flush(live, file).await?;
                    return Ok(());
                }
                _ = tokio::time::sleep(wait) => {}
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn backoff_doubles_and_caps() {
        assert_eq!(backoff(1), Duration::from_secs(1));
        assert_eq!(backoff(2), Duration::from_secs(2));
        assert_eq!(backoff(4), Duration::from_secs(8));
        assert_eq!(backoff(9), Duration::from_secs(15));
    }
}
