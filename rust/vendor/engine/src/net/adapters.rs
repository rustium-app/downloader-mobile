//! Lists the machine's network adapters (Windows: GetAdaptersAddresses).

use std::net::{Ipv4Addr, Ipv6Addr};

/// One adapter as the OS reports it, before any filtering.
#[derive(Debug, Clone)]
pub(crate) struct RawAdapter {
    /// Adapter GUID, for example "{8D2B...}". Stable across reboots and replugs of the same device.
    pub guid: String,
    pub friendly: String,
    pub description: String,
    pub if_type: u32,
    pub if_index: u32,
    pub up: bool,
    pub ipv4: Vec<Ipv4Addr>,
    pub has_ipv4_gateway: bool,
    pub ipv6: Vec<Ipv6Addr>,
    pub has_ipv6_gateway: bool,
    pub metric: u32,
}

/// A global unicast IPv6 address (2000::/3), the kind that reaches the internet.
pub(crate) fn is_global_v6(ip: &Ipv6Addr) -> bool {
    (ip.segments()[0] & 0xe000) == 0x2000
}

#[cfg(windows)]
pub(crate) fn list() -> std::io::Result<Vec<RawAdapter>> {
    windows::list()
}

#[cfg(not(windows))]
pub(crate) fn list() -> std::io::Result<Vec<RawAdapter>> {
    // Other platforms use the system default route only (see NetworkTable).
    Ok(Vec::new())
}

#[cfg(windows)]
mod windows {
    use super::RawAdapter;
    use std::io;
    use std::net::{IpAddr, Ipv4Addr, Ipv6Addr};
    use windows_sys::Win32::Foundation::{ERROR_BUFFER_OVERFLOW, ERROR_SUCCESS};
    use windows_sys::Win32::NetworkManagement::IpHelper::{
        GetAdaptersAddresses, GAA_FLAG_INCLUDE_GATEWAYS, GAA_FLAG_SKIP_ANYCAST,
        GAA_FLAG_SKIP_DNS_SERVER, GAA_FLAG_SKIP_MULTICAST, IP_ADAPTER_ADDRESSES_LH,
    };
    use windows_sys::Win32::NetworkManagement::Ndis::IfOperStatusUp;
    use windows_sys::Win32::Networking::WinSock::{
        AF_INET, AF_INET6, AF_UNSPEC, SOCKADDR_IN, SOCKADDR_IN6, SOCKET_ADDRESS,
    };

    pub(super) fn list() -> io::Result<Vec<RawAdapter>> {
        let flags = GAA_FLAG_INCLUDE_GATEWAYS
            | GAA_FLAG_SKIP_ANYCAST
            | GAA_FLAG_SKIP_MULTICAST
            | GAA_FLAG_SKIP_DNS_SERVER;
        // u64 storage keeps the buffer 8-byte aligned, as IP_ADAPTER_ADDRESSES_LH needs.
        let mut size: u32 = 32 * 1024;
        let mut buf: Vec<u64>;
        let mut tries = 0;
        loop {
            buf = vec![0u64; (size as usize).div_ceil(8)];
            // SAFETY: buf is writable, aligned and `size` bytes long.
            let rc = unsafe {
                GetAdaptersAddresses(
                    AF_UNSPEC as u32,
                    flags,
                    std::ptr::null(),
                    buf.as_mut_ptr() as *mut IP_ADAPTER_ADDRESSES_LH,
                    &mut size,
                )
            };
            if rc == ERROR_SUCCESS {
                break;
            }
            tries += 1;
            if rc != ERROR_BUFFER_OVERFLOW || tries > 4 {
                return Err(io::Error::from_raw_os_error(rc as i32));
            }
        }

        let mut out = Vec::new();
        let mut cur = buf.as_ptr() as *const IP_ADAPTER_ADDRESSES_LH;
        while !cur.is_null() {
            // SAFETY: GetAdaptersAddresses filled a linked list inside `buf`, which outlives this loop.
            let a = unsafe { &*cur };
            let (mut ipv4, mut ipv6) = (Vec::new(), Vec::new());
            let mut ua = a.FirstUnicastAddress;
            while !ua.is_null() {
                // SAFETY: node of the unicast list inside `buf`.
                let u = unsafe { &*ua };
                match sockaddr_ip(&u.Address) {
                    Some(IpAddr::V4(ip)) => ipv4.push(ip),
                    Some(IpAddr::V6(ip)) => ipv6.push(ip),
                    None => {}
                }
                ua = u.Next;
            }
            let (mut gw4, mut gw6) = (false, false);
            let mut ga = a.FirstGatewayAddress;
            while !ga.is_null() {
                // SAFETY: node of the gateway list inside `buf`.
                let g = unsafe { &*ga };
                match sockaddr_ip(&g.Address) {
                    Some(IpAddr::V4(ip)) if !ip.is_unspecified() => gw4 = true,
                    Some(IpAddr::V6(ip)) if !ip.is_unspecified() => gw6 = true,
                    _ => {}
                }
                ga = g.Next;
            }
            out.push(RawAdapter {
                // SAFETY: AdapterName is a NUL-terminated ANSI string, the others NUL-terminated UTF-16.
                guid: unsafe { ansi(a.AdapterName) },
                friendly: unsafe { wide(a.FriendlyName) },
                description: unsafe { wide(a.Description) },
                if_type: a.IfType,
                // SAFETY: both union views are plain integers; IfIndex is the documented field.
                if_index: unsafe { a.Anonymous1.Anonymous.IfIndex },
                up: a.OperStatus == IfOperStatusUp,
                ipv4,
                has_ipv4_gateway: gw4,
                ipv6,
                has_ipv6_gateway: gw6,
                metric: a.Ipv4Metric,
            });
            cur = a.Next;
        }
        Ok(out)
    }

    fn sockaddr_ip(addr: &SOCKET_ADDRESS) -> Option<IpAddr> {
        let len = addr.iSockaddrLength as usize;
        if addr.lpSockaddr.is_null() || len < size_of::<SOCKADDR_IN>() {
            return None;
        }
        // SAFETY: non-null; each cast is used only after its family and length are checked.
        unsafe {
            match (*addr.lpSockaddr).sa_family {
                AF_INET => {
                    let sin = addr.lpSockaddr as *const SOCKADDR_IN;
                    Some(IpAddr::V4(Ipv4Addr::from(u32::from_be((*sin).sin_addr.S_un.S_addr))))
                }
                AF_INET6 if len >= size_of::<SOCKADDR_IN6>() => {
                    let sin6 = addr.lpSockaddr as *const SOCKADDR_IN6;
                    Some(IpAddr::V6(Ipv6Addr::from((*sin6).sin6_addr.u.Byte)))
                }
                _ => None,
            }
        }
    }

    unsafe fn wide(p: *const u16) -> String {
        if p.is_null() {
            return String::new();
        }
        let mut len = 0;
        // SAFETY: caller guarantees a NUL-terminated UTF-16 string.
        while unsafe { *p.add(len) } != 0 {
            len += 1;
        }
        String::from_utf16_lossy(unsafe { std::slice::from_raw_parts(p, len) })
    }

    unsafe fn ansi(p: *const u8) -> String {
        if p.is_null() {
            return String::new();
        }
        // SAFETY: caller guarantees a NUL-terminated string.
        unsafe { std::ffi::CStr::from_ptr(p as *const std::ffi::c_char) }
            .to_string_lossy()
            .into_owned()
    }
}
