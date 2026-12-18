//! Network discovery and per-network HTTP clients.

pub(crate) mod adapters;
pub(crate) mod classify;
pub(crate) mod connector;

use crate::lock;
use crate::speed::Meter;
use crate::types::{NetworkId, NetworkInfo, NetworkKind};
use classify::{classify, display_name, kind_rank, Class};
use connector::{build_client, Binding, HttpClient};
use std::collections::HashSet;
use std::net::{IpAddr, Ipv4Addr};
use std::sync::{Arc, Mutex};

/// Id of the pseudo network used when no adapter is detected or every one is disabled:
/// connections then follow the OS default route.
pub(crate) const SYSTEM_ID: &str = "system";

/// What a download worker needs to use one network.
#[derive(Clone)]
pub(crate) struct NetHandle {
    pub id: NetworkId,
    /// Changes when the adapter's address or index changes, so workers on the old binding retire.
    pub epoch: u64,
    pub client: HttpClient,
    pub meter: Arc<Mutex<Meter>>,
}

/// One usable adapter found by a scan.
#[derive(Debug, Clone)]
pub(crate) struct Found {
    pub id: NetworkId,
    pub name: String,
    pub kind: NetworkKind,
    pub ip: Ipv4Addr,
    pub if_index: u32,
    pub metric: u32,
    /// Also reaches the internet over IPv6.
    pub v6: bool,
    /// Android network handle (see `Binding::net_handle`); 0 elsewhere.
    pub net_handle: u64,
}

struct Net {
    id: NetworkId,
    name: String,
    kind: NetworkKind,
    ip: IpAddr,
    binding: Option<Binding>,
    epoch: u64,
    client: HttpClient,
    meter: Arc<Mutex<Meter>>,
}

impl Net {
    fn handle(&self) -> NetHandle {
        NetHandle {
            id: self.id.clone(),
            epoch: self.epoch,
            client: self.client.clone(),
            meter: self.meter.clone(),
        }
    }
}

pub(crate) struct NetworkTable {
    /// Ordered best first (lowest metric, then Ethernet, Wi-Fi, Phone, Other).
    nets: Vec<Net>,
    disabled: HashSet<NetworkId>,
    /// Injected networks (tests): never rescanned.
    pub fixed: bool,
    system: Net,
    next_epoch: u64,
}

impl NetworkTable {
    pub(crate) fn new(disabled: HashSet<NetworkId>) -> Self {
        let system = Net {
            id: NetworkId(SYSTEM_ID.into()),
            name: "System default".into(),
            kind: NetworkKind::Other,
            ip: IpAddr::V4(Ipv4Addr::UNSPECIFIED),
            binding: None,
            epoch: 0,
            client: build_client(None),
            meter: Arc::new(Mutex::new(Meter::new())),
        };
        Self { nets: Vec::new(), disabled, fixed: false, system, next_epoch: 1 }
    }

    /// A table of fixed networks, each bound to its `local_ip` without interface pinning.
    pub(crate) fn fixed(infos: Vec<NetworkInfo>) -> Self {
        let disabled = infos.iter().filter(|i| !i.enabled).map(|i| i.id.clone()).collect();
        let mut table = Self::new(disabled);
        table.fixed = true;
        for info in infos {
            let binding = match info.local_ip {
                IpAddr::V4(ip) => Some(Binding { local: ip, if_index: 0, v6: false, net_handle: 0 }),
                IpAddr::V6(_) => None,
            };
            let epoch = table.bump();
            table.nets.push(Net {
                id: info.id,
                name: info.name,
                kind: info.kind,
                ip: info.local_ip,
                binding,
                epoch,
                client: build_client(binding),
                meter: Arc::new(Mutex::new(Meter::new())),
            });
        }
        table
    }

    fn bump(&mut self) -> u64 {
        self.next_epoch += 1;
        self.next_epoch
    }

    /// Applies a fresh scan: keeps meters and clients of unchanged networks, rebuilds clients
    /// whose address or index changed, drops vanished ones.
    pub(crate) fn update(&mut self, found: Vec<Found>) {
        let mut next = Vec::with_capacity(found.len());
        for f in found {
            let binding = Some(Binding { local: f.ip, if_index: f.if_index, v6: f.v6, net_handle: f.net_handle });
            let existing = self.nets.iter().position(|n| n.id == f.id);
            let net = match existing.map(|i| self.nets.swap_remove(i)) {
                Some(mut n) => {
                    if n.binding != binding {
                        n.binding = binding;
                        n.ip = IpAddr::V4(f.ip);
                        n.client = build_client(binding);
                        n.epoch = self.bump();
                    }
                    n.name = f.name;
                    n.kind = f.kind;
                    n
                }
                None => Net {
                    id: f.id,
                    name: f.name,
                    kind: f.kind,
                    ip: IpAddr::V4(f.ip),
                    binding,
                    epoch: self.bump(),
                    client: build_client(binding),
                    meter: Arc::new(Mutex::new(Meter::new())),
                },
            };
            next.push(net);
        }
        self.nets = next;
    }

    fn info(net: &Net, enabled: bool) -> NetworkInfo {
        NetworkInfo {
            id: net.id.clone(),
            name: net.name.clone(),
            kind: net.kind,
            local_ip: net.ip,
            enabled,
            speed_bps: lock(&net.meter).rate(),
        }
    }

    /// Networks for the UI. With no adapter detected, the system default route is listed instead.
    pub(crate) fn infos(&self) -> Vec<NetworkInfo> {
        if self.nets.is_empty() {
            return vec![Self::info(&self.system, true)];
        }
        self.nets.iter().map(|n| Self::info(n, !self.disabled.contains(&n.id))).collect()
    }

    pub(crate) fn set_enabled(&mut self, id: &NetworkId, enabled: bool) {
        if enabled {
            self.disabled.remove(id);
        } else {
            self.disabled.insert(id.clone());
        }
    }

    pub(crate) fn disabled_ids(&self) -> Vec<String> {
        let mut ids: Vec<String> = self.disabled.iter().map(|i| i.0.clone()).collect();
        ids.sort();
        ids
    }

    /// Networks downloads may use now, best first. Falls back to the system default route when
    /// no adapter is detected or the user disabled every one.
    pub(crate) fn usable(&self) -> Vec<NetHandle> {
        let list: Vec<NetHandle> = self
            .nets
            .iter()
            .filter(|n| !self.disabled.contains(&n.id))
            .map(Net::handle)
            .collect();
        if list.is_empty() {
            vec![self.system.handle()]
        } else {
            list
        }
    }

    pub(crate) fn total_speed(&self) -> u64 {
        self.nets.iter().chain(std::iter::once(&self.system)).map(|n| lock(&n.meter).rate()).sum()
    }
}

/// Networks the host app reports (Android finds them through ConnectivityManager), best first.
pub(crate) fn from_external(list: Vec<crate::types::ExternalNetwork>) -> Vec<Found> {
    list.into_iter()
        .map(|n| Found {
            id: NetworkId(n.id),
            name: n.name,
            kind: n.kind,
            ip: n.ipv4.unwrap_or(Ipv4Addr::UNSPECIFIED),
            if_index: 0,
            metric: 0,
            v6: n.ipv6,
            net_handle: n.handle,
        })
        .collect()
}

/// Lists usable adapters: up, with a non-link-local IPv4 address and an IPv4 default gateway,
/// not virtual. VPN/tunnel adapters are used only when nothing else can reach the internet.
pub(crate) fn scan() -> std::io::Result<Vec<Found>> {
    let mut nets = Vec::new();
    let mut vpns = Vec::new();
    for a in adapters::list()? {
        if !a.up || !a.has_ipv4_gateway {
            continue;
        }
        let Some(ip) = a
            .ipv4
            .iter()
            .copied()
            .find(|ip| !ip.is_loopback() && !ip.is_link_local() && !ip.is_unspecified())
        else {
            continue;
        };
        let (kind, vpn) = match classify(a.if_type, &a.friendly, &a.description) {
            Class::Skip => continue,
            Class::Vpn => (NetworkKind::Other, true),
            Class::Net(kind) => (kind, false),
        };
        let id = if a.guid.is_empty() { a.friendly.clone() } else { a.guid.clone() };
        let found = Found {
            id: NetworkId(id),
            name: display_name(kind, &a.friendly, &a.description),
            kind,
            ip,
            if_index: a.if_index,
            metric: a.metric,
            v6: a.has_ipv6_gateway && a.ipv6.iter().any(adapters::is_global_v6),
            net_handle: 0,
        };
        if vpn {
            vpns.push(found);
        } else {
            nets.push(found);
        }
    }
    if nets.is_empty() {
        nets = vpns;
    }
    nets.sort_by_key(|f| (f.metric, kind_rank(f.kind)));
    Ok(nets)
}

#[cfg(test)]
mod tests {
    /// Prints what this machine's adapters look like: `cargo test -p rustium-engine -- --ignored --nocapture adapters`.
    #[test]
    #[ignore]
    fn print_adapters() {
        for a in super::adapters::list().unwrap() {
            println!("{a:?}");
        }
        for f in super::scan().unwrap() {
            println!("USABLE {f:?}");
        }
    }
}
