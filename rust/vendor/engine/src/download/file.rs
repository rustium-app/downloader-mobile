//! The `.part` file: sparse preallocation and positional writes.

use std::fs::{File, OpenOptions};
use std::io;
use std::path::{Path, PathBuf};
use std::time::Duration;

/// Opens the working file. `fresh` truncates it; `len` (when known) sizes it up front, sparse on
/// NTFS so writes far into the file do not first zero-fill everything before them.
pub(crate) fn open_part(path: &Path, fresh: bool, len: Option<u64>) -> io::Result<File> {
    if let Some(dir) = path.parent() {
        std::fs::create_dir_all(dir)?;
    }
    let file = OpenOptions::new().read(true).write(true).create(true).truncate(fresh).open(path)?;
    if fresh {
        set_sparse(&file);
        if let Some(len) = len {
            file.set_len(len)?;
        }
    }
    Ok(file)
}

/// Length of an existing working file, if any.
pub(crate) fn existing_len(path: &Path) -> Option<u64> {
    std::fs::metadata(path).ok().map(|m| m.len())
}

#[cfg(windows)]
fn set_sparse(file: &File) -> bool {
    use std::os::windows::io::AsRawHandle;
    use windows_sys::Win32::System::IO::DeviceIoControl;
    use windows_sys::Win32::System::Ioctl::FSCTL_SET_SPARSE;
    let mut returned = 0u32;
    // SAFETY: valid open handle; FSCTL_SET_SPARSE takes no buffers. Failure (FAT32, exFAT) is fine.
    unsafe {
        DeviceIoControl(
            file.as_raw_handle(),
            FSCTL_SET_SPARSE,
            std::ptr::null(),
            0,
            std::ptr::null_mut(),
            0,
            &mut returned,
            std::ptr::null_mut(),
        ) != 0
    }
}

#[cfg(not(windows))]
fn set_sparse(_file: &File) -> bool {
    false
}

/// Writes all of `buf` at byte `offset` without moving any shared cursor.
pub(crate) fn write_all_at(file: &File, mut buf: &[u8], mut offset: u64) -> io::Result<()> {
    while !buf.is_empty() {
        #[cfg(windows)]
        let n = std::os::windows::fs::FileExt::seek_write(file, buf, offset)?;
        #[cfg(unix)]
        let n = std::os::unix::fs::FileExt::write_at(file, buf, offset)?;
        if n == 0 {
            return Err(io::Error::new(io::ErrorKind::WriteZero, "disk accepted no bytes"));
        }
        buf = &buf[n..];
        offset += n as u64;
    }
    Ok(())
}

/// Moves the finished `.part` to `target`, or to "name (n).ext" if `target` appeared meanwhile.
/// Retries briefly: antivirus scanners hold new files open for a moment on Windows.
pub(crate) fn finish(part: &Path, target: &Path) -> io::Result<PathBuf> {
    let dir = target.parent().map(Path::to_path_buf).unwrap_or_default();
    let name = target.file_name().map(|n| n.to_string_lossy().into_owned()).unwrap_or_default();
    let mut last = None;
    for attempt in 0..10 {
        // Our own .part sits next to `target`; other candidates must not be another download's.
        let dest = super::naming::unique_path(&dir, &name, |p| {
            !p.exists() && (p == target || !super::naming::part_path(p).exists())
        });
        match std::fs::rename(part, &dest) {
            Ok(()) => return Ok(dest),
            Err(e) => {
                last = Some(e);
                std::thread::sleep(Duration::from_millis(100 * (attempt + 1)));
            }
        }
    }
    Err(last.unwrap_or_else(|| io::Error::other("rename failed")))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn positional_writes_and_finish() {
        let dir = std::env::temp_dir().join(format!("rustium-file-test-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        let target = dir.join("x.bin");
        let part = super::super::naming::part_path(&target);
        let f = open_part(&part, true, Some(10)).unwrap();
        write_all_at(&f, b"world", 5).unwrap();
        write_all_at(&f, b"hello", 0).unwrap();
        drop(f);
        std::fs::write(&target, b"taken").unwrap();
        let done = finish(&part, &target).unwrap();
        assert_eq!(done, dir.join("x (1).bin"));
        assert_eq!(std::fs::read(&done).unwrap(), b"helloworld");
        let _ = std::fs::remove_dir_all(&dir);
    }
}
