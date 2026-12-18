//! Device description XML and the persisted device UUID.

use std::path::{Path, PathBuf};

use super::{CONNECTION_MANAGER, CONTENT_DIRECTORY, MEDIA_SERVER};
use crate::state::State;
use crate::xml::escape;

fn default_uuid_path() -> Option<PathBuf> {
    std::env::var_os("APPDATA").map(|a| PathBuf::from(a).join("Rustium").join("cast-uuid.txt"))
}

/// Read the device UUID from `path` (default `%APPDATA%\Rustium\cast-uuid.txt`), creating it on
/// first run. TVs remember servers by UUID, so it must stay stable across restarts.
pub(crate) fn load_or_create_uuid(path: Option<&Path>) -> String {
    let path = path.map(Path::to_path_buf).or_else(default_uuid_path);
    if let Some(p) = &path {
        if let Ok(s) = std::fs::read_to_string(p) {
            if let Ok(u) = uuid::Uuid::parse_str(s.trim()) {
                return u.hyphenated().to_string();
            }
        }
    }
    let u = uuid::Uuid::new_v4().hyphenated().to_string();
    if let Some(p) = &path {
        if let Some(dir) = p.parent() {
            let _ = std::fs::create_dir_all(dir);
        }
        if let Err(e) = std::fs::write(p, &u) {
            log::warn!("could not save cast device UUID to {}: {e}", p.display());
        }
    }
    u
}

/// Device description served at `/dlna/device.xml`. `base` is `http://ip:port`.
pub(crate) fn description(state: &State, base: &str) -> String {
    format!(
        r#"<?xml version="1.0" encoding="utf-8"?>
<root xmlns="urn:schemas-upnp-org:device-1-0" xmlns:dlna="urn:schemas-dlna-org:device-1-0">
<specVersion><major>1</major><minor>0</minor></specVersion>
<URLBase>{base}/</URLBase>
<device>
<deviceType>{MEDIA_SERVER}</deviceType>
<friendlyName>{name}</friendlyName>
<manufacturer>Rustium</manufacturer>
<modelDescription>Rustium media server</modelDescription>
<modelName>Rustium</modelName>
<modelNumber>{version}</modelNumber>
<serialNumber>{uuid}</serialNumber>
<UDN>uuid:{uuid}</UDN>
<dlna:X_DLNADOC>DMS-1.50</dlna:X_DLNADOC>
<presentationURL>{base}/</presentationURL>
<serviceList>
<service>
<serviceType>{CONTENT_DIRECTORY}</serviceType>
<serviceId>urn:upnp-org:serviceId:ContentDirectory</serviceId>
<SCPDURL>/dlna/ContentDirectory.xml</SCPDURL>
<controlURL>/dlna/control/ContentDirectory</controlURL>
<eventSubURL>/dlna/event/ContentDirectory</eventSubURL>
</service>
<service>
<serviceType>{CONNECTION_MANAGER}</serviceType>
<serviceId>urn:upnp-org:serviceId:ConnectionManager</serviceId>
<SCPDURL>/dlna/ConnectionManager.xml</SCPDURL>
<controlURL>/dlna/control/ConnectionManager</controlURL>
<eventSubURL>/dlna/event/ConnectionManager</eventSubURL>
</service>
</serviceList>
</device>
</root>
"#,
        base = escape(base),
        name = escape(&state.server_name),
        version = env!("CARGO_PKG_VERSION"),
        uuid = escape(&state.uuid),
    )
}
