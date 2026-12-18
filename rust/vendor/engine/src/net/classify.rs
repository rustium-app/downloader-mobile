//! Decides which adapters are usable networks and what kind each one is.
//! Pure functions over adapter metadata, so every rule is unit-testable.

use crate::types::NetworkKind;

// IANA ifType values Windows reports in IP_ADAPTER_ADDRESSES.IfType.
pub(crate) const IF_TYPE_ETHERNET: u32 = 6;
pub(crate) const IF_TYPE_PPP: u32 = 23;
pub(crate) const IF_TYPE_LOOPBACK: u32 = 24;
pub(crate) const IF_TYPE_PROP_VIRTUAL: u32 = 53;
pub(crate) const IF_TYPE_WIFI: u32 = 71;
pub(crate) const IF_TYPE_TUNNEL: u32 = 131;

/// What an adapter is, for the purpose of downloading over it.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum Class {
    /// Never used: loopback, Hyper-V/WSL switches, VM host adapters, Wi-Fi Direct.
    Skip,
    /// VPN or tunnel: only used when it is the only way out.
    Vpn,
    Net(NetworkKind),
}

const SKIP: &[&str] = &[
    "hyper-v",
    "vethernet",
    "vswitch",
    "wsl",
    "virtualbox",
    "vmware",
    "docker",
    "wi-fi direct",
    "virtual adapter",
    "virtual ethernet",
    "npcap",
    "loopback",
    "kernel debug",
    "teredo",
    "isatap",
    "6to4",
    "ip-https",
    "wan miniport",
];

const VPN: &[&str] = &[
    "tap-windows",
    "tap adapter",
    "wintun",
    "wireguard",
    "openvpn",
    "vpn",
    "tunnel",
    "fortinet",
    "anyconnect",
    "zerotier",
    "tailscale",
    "nordlynx",
    "pangp",
    "juniper",
    "globalprotect",
];

const PHONE: &[&str] = &[
    "remote ndis",
    "rndis",
    "apple mobile device",
    "iphone",
    "ipad",
    "android",
    "personal area network",
    "bluetooth pan",
    "tether",
    "samsung mobile",
    "mobile usb",
];

const WIFI: &[&str] = &["wi-fi", "wifi", "wireless", "wlan", "802.11"];
const ETHERNET: &[&str] = &["ethernet", "gbe", "lan", "realtek pcie", "network connection"];

fn has_any(text: &str, needles: &[&str]) -> bool {
    needles.iter().any(|n| text.contains(n))
}

/// Classifies one adapter from its IANA type, friendly name ("Wi-Fi", "Ethernet 3") and
/// driver description ("Remote NDIS based Internet Sharing Device").
pub(crate) fn classify(if_type: u32, friendly: &str, description: &str) -> Class {
    let text = format!("{} | {}", friendly.to_lowercase(), description.to_lowercase());
    if if_type == IF_TYPE_LOOPBACK || has_any(&text, SKIP) {
        return Class::Skip;
    }
    if matches!(if_type, IF_TYPE_TUNNEL | IF_TYPE_PROP_VIRTUAL | IF_TYPE_PPP) || has_any(&text, VPN)
    {
        return Class::Vpn;
    }
    if has_any(&text, PHONE) {
        return Class::Net(NetworkKind::Phone);
    }
    if if_type == IF_TYPE_WIFI || has_any(&text, WIFI) {
        return Class::Net(NetworkKind::WiFi);
    }
    if if_type == IF_TYPE_ETHERNET || has_any(&text, ETHERNET) {
        return Class::Net(NetworkKind::Ethernet);
    }
    Class::Net(NetworkKind::Other)
}

/// Friendly name shown in the UI. Tethered phones get their driver name appended so
/// "Ethernet 3" reads as "Ethernet 3 (Remote NDIS based Internet Sharing Device)".
pub(crate) fn display_name(kind: NetworkKind, friendly: &str, description: &str) -> String {
    let friendly = friendly.trim();
    let description = description.trim();
    let base = if friendly.is_empty() { description } else { friendly };
    if kind == NetworkKind::Phone
        && !description.is_empty()
        && !friendly.to_lowercase().contains(&description.to_lowercase())
    {
        let short: String = description.chars().take(48).collect();
        format!("{base} ({short})")
    } else {
        base.to_string()
    }
}

/// Preference order when only one network may be used (servers without range support).
pub(crate) fn kind_rank(kind: NetworkKind) -> u8 {
    match kind {
        NetworkKind::Ethernet => 0,
        NetworkKind::WiFi => 1,
        NetworkKind::Phone => 2,
        NetworkKind::Other => 3,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn wifi_and_ethernet() {
        assert_eq!(
            classify(IF_TYPE_WIFI, "Wi-Fi", "Intel(R) Wi-Fi 6E AX211 160MHz"),
            Class::Net(NetworkKind::WiFi)
        );
        assert_eq!(
            classify(IF_TYPE_ETHERNET, "Ethernet", "Realtek PCIe GbE Family Controller"),
            Class::Net(NetworkKind::Ethernet)
        );
        assert_eq!(
            classify(IF_TYPE_ETHERNET, "Ethernet 2", "Realtek USB GbE Family Controller"),
            Class::Net(NetworkKind::Ethernet)
        );
    }

    #[test]
    fn phones() {
        for (friendly, desc) in [
            ("Ethernet 3", "Remote NDIS based Internet Sharing Device"),
            ("Ethernet 4", "Apple Mobile Device Ethernet"),
            ("Bluetooth Network Connection", "Bluetooth Device (Personal Area Network)"),
            ("Ethernet 5", "SAMSUNG Mobile USB Remote NDIS Network Device"),
            ("iPhone USB", "iPhone USB"),
        ] {
            assert_eq!(classify(IF_TYPE_ETHERNET, friendly, desc), Class::Net(NetworkKind::Phone));
        }
    }

    #[test]
    fn virtual_adapters_are_skipped() {
        for (t, friendly, desc) in [
            (IF_TYPE_ETHERNET, "vEthernet (WSL (Hyper-V firewall))", "Hyper-V Virtual Ethernet Adapter"),
            (IF_TYPE_ETHERNET, "vSwitch (WSL)", "Hyper-V Virtual Switch Extension Adapter"),
            (IF_TYPE_WIFI, "Local Area Connection* 1", "Microsoft Wi-Fi Direct Virtual Adapter"),
            (IF_TYPE_ETHERNET, "VirtualBox Host-Only Network", "VirtualBox Host-Only Ethernet Adapter"),
            (IF_TYPE_LOOPBACK, "Loopback Pseudo-Interface 1", ""),
            (IF_TYPE_ETHERNET, "Local Area Connection* 8", "WAN Miniport (IP)"),
        ] {
            assert_eq!(classify(t, friendly, desc), Class::Skip, "{friendly}");
        }
    }

    #[test]
    fn vpns() {
        assert_eq!(classify(IF_TYPE_ETHERNET, "McAfee VPN", "TAP-Windows Adapter V9"), Class::Vpn);
        assert_eq!(classify(IF_TYPE_PROP_VIRTUAL, "Tailscale", "Tailscale Tunnel"), Class::Vpn);
        assert_eq!(classify(IF_TYPE_PROP_VIRTUAL, "wg0", "WireGuard Tunnel"), Class::Vpn);
    }

    #[test]
    fn names() {
        assert_eq!(
            display_name(NetworkKind::Phone, "Ethernet 3", "Remote NDIS based Internet Sharing Device"),
            "Ethernet 3 (Remote NDIS based Internet Sharing Device)"
        );
        assert_eq!(display_name(NetworkKind::WiFi, "Wi-Fi", "Intel(R) Wi-Fi"), "Wi-Fi");
    }
}
