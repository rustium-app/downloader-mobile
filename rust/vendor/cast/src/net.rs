//! LAN interface discovery: private IPv4 addresses on physical adapters.

use std::net::{IpAddr, Ipv4Addr, SocketAddr, UdpSocket};
use std::sync::Mutex;
use std::time::{Duration, Instant};

/// A usable LAN interface address.
#[derive(Clone, Debug, PartialEq, Eq)]
pub(crate) struct LanIf {
    pub name: String,
    pub ip: Ipv4Addr,
    pub netmask: Ipv4Addr,
}

impl LanIf {
    /// True if `other` is on this interface's subnet.
    pub fn contains(&self, other: Ipv4Addr) -> bool {
        let mask = u32::from(self.netmask);
        (u32::from(self.ip) & mask) == (u32::from(other) & mask)
    }
}

/// Adapters that never reach the home Wi-Fi: WSL, Hyper-V, VM and VPN adapters.
pub(crate) fn is_virtual_adapter(name: &str) -> bool {
    let n = name.to_ascii_lowercase();
    [
        "vethernet",
        "wsl",
        "hyper-v",
        "virtualbox",
        "vboxnet",
        "vmware",
        "docker",
        "loopback",
        "npcap",
        "zerotier",
        "tailscale",
        "bluetooth",
        // Phones: mobile data interfaces (Qualcomm, MediaTek, Unisoc) are never the home network.
        "rmnet",
        "ccmni",
        "seth_",
        "v4-",
        "dummy",
    ]
    .iter()
    .any(|k| n.contains(k))
}

/// Local address the OS would use to reach `target`. No packet is sent: connecting a UDP
/// socket only performs a route lookup.
pub(crate) fn local_ip_toward(target: IpAddr) -> Option<IpAddr> {
    let bind: SocketAddr = match target {
        IpAddr::V4(_) => (Ipv4Addr::UNSPECIFIED, 0).into(),
        IpAddr::V6(_) => (std::net::Ipv6Addr::UNSPECIFIED, 0).into(),
    };
    let sock = UdpSocket::bind(bind).ok()?;
    sock.connect((target, 9)).ok()?;
    Some(sock.local_addr().ok()?.ip())
}

/// Private IPv4 addresses of physical adapters that are up, default-route adapter first.
pub(crate) fn scan_lan_interfaces() -> Vec<LanIf> {
    let mut out: Vec<LanIf> = Vec::new();
    let Ok(ifs) = if_addrs::get_if_addrs() else {
        return out;
    };
    for i in ifs {
        if !i.is_oper_up() || i.is_loopback() || is_virtual_adapter(&i.name) {
            continue;
        }
        if let if_addrs::IfAddr::V4(v4) = &i.addr {
            if !v4.ip.is_private() || v4.ip.is_link_local() {
                continue;
            }
            if out.iter().any(|o| o.ip == v4.ip) {
                continue;
            }
            out.push(LanIf {
                name: i.name.clone(),
                ip: v4.ip,
                netmask: v4.netmask,
            });
        }
    }
    let primary = local_ip_toward(IpAddr::V4(Ipv4Addr::new(8, 8, 8, 8)));
    if let Some(IpAddr::V4(p)) = primary {
        if let Some(pos) = out.iter().position(|o| o.ip == p) {
            let first = out.remove(pos);
            out.insert(0, first);
        }
    }
    out
}

/// Short-lived cache so UI calls such as `items()` stay cheap.
pub(crate) struct LanCache {
    inner: Mutex<Option<(Instant, Vec<LanIf>)>>,
}

const LAN_TTL: Duration = Duration::from_secs(5);

impl LanCache {
    pub fn new() -> Self {
        Self {
            inner: Mutex::new(None),
        }
    }

    pub fn get(&self) -> Vec<LanIf> {
        {
            let g = self.inner.lock().unwrap_or_else(|e| e.into_inner());
            if let Some((at, list)) = g.as_ref() {
                if at.elapsed() < LAN_TTL {
                    return list.clone();
                }
            }
        }
        self.refresh()
    }

    pub fn refresh(&self) -> Vec<LanIf> {
        let list = scan_lan_interfaces();
        let mut g = self.inner.lock().unwrap_or_else(|e| e.into_inner());
        *g = Some((Instant::now(), list.clone()));
        list
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn virtual_names() {
        assert!(is_virtual_adapter("vEthernet (WSL (Hyper-V firewall))"));
        assert!(is_virtual_adapter("VirtualBox Host-Only Network"));
        assert!(!is_virtual_adapter("Wi-Fi"));
        assert!(!is_virtual_adapter("Ethernet 2"));
    }

    #[test]
    fn subnet_match() {
        let lan = LanIf {
            name: "Wi-Fi".into(),
            ip: Ipv4Addr::new(192, 168, 29, 57),
            netmask: Ipv4Addr::new(255, 255, 255, 0),
        };
        assert!(lan.contains(Ipv4Addr::new(192, 168, 29, 3)));
        assert!(!lan.contains(Ipv4Addr::new(192, 168, 1, 3)));
    }
}
