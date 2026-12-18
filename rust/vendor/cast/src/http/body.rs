//! Response body: in-memory bytes or a file streamed in chunks (never read whole).

use std::io;
use std::pin::Pin;
use std::task::{Context, Poll};

use bytes::Bytes;
use hyper::body::{Body, Frame, SizeHint};
use tokio::io::{AsyncRead, ReadBuf};

const CHUNK: usize = 256 * 1024;

pub(crate) enum CastBody {
    Empty,
    Full(Option<Bytes>),
    File(FileBody),
}

pub(crate) struct FileBody {
    file: tokio::fs::File,
    remaining: u64,
}

impl CastBody {
    pub fn text(s: impl Into<String>) -> Self {
        CastBody::Full(Some(Bytes::from(s.into())))
    }

    /// Stream `len` bytes from the file's current position.
    pub fn file(file: tokio::fs::File, len: u64) -> Self {
        CastBody::File(FileBody {
            file,
            remaining: len,
        })
    }
}

impl Body for CastBody {
    type Data = Bytes;
    type Error = io::Error;

    fn poll_frame(
        self: Pin<&mut Self>,
        cx: &mut Context<'_>,
    ) -> Poll<Option<Result<Frame<Bytes>, io::Error>>> {
        match self.get_mut() {
            CastBody::Empty => Poll::Ready(None),
            CastBody::Full(b) => Poll::Ready(b.take().map(|b| Ok(Frame::data(b)))),
            CastBody::File(f) => {
                if f.remaining == 0 {
                    return Poll::Ready(None);
                }
                let want = usize::try_from(f.remaining).unwrap_or(CHUNK).min(CHUNK);
                let mut chunk = vec![0u8; want];
                let mut buf = ReadBuf::new(&mut chunk);
                match Pin::new(&mut f.file).poll_read(cx, &mut buf) {
                    Poll::Pending => Poll::Pending,
                    Poll::Ready(Err(e)) => Poll::Ready(Some(Err(e))),
                    Poll::Ready(Ok(())) => {
                        let n = buf.filled().len();
                        if n == 0 {
                            f.remaining = 0;
                            return Poll::Ready(Some(Err(io::Error::new(
                                io::ErrorKind::UnexpectedEof,
                                "file became shorter while streaming",
                            ))));
                        }
                        f.remaining -= n as u64;
                        chunk.truncate(n);
                        Poll::Ready(Some(Ok(Frame::data(Bytes::from(chunk)))))
                    }
                }
            }
        }
    }

    fn is_end_stream(&self) -> bool {
        match self {
            CastBody::Empty => true,
            CastBody::Full(b) => b.is_none(),
            CastBody::File(f) => f.remaining == 0,
        }
    }

    fn size_hint(&self) -> SizeHint {
        match self {
            CastBody::Empty => SizeHint::with_exact(0),
            CastBody::Full(b) => SizeHint::with_exact(b.as_ref().map_or(0, |b| b.len() as u64)),
            CastBody::File(f) => SizeHint::with_exact(f.remaining),
        }
    }
}
