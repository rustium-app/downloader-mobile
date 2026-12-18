//! UPnP/DLNA MediaServer: device description, ContentDirectory, ConnectionManager, SSDP.

pub(crate) mod content_directory;
pub(crate) mod device;
pub(crate) mod events;
pub(crate) mod scpd;
pub(crate) mod soap;
pub(crate) mod ssdp;
pub(crate) mod ssdp_net;

pub(crate) const MEDIA_SERVER: &str = "urn:schemas-upnp-org:device:MediaServer:1";
pub(crate) const CONTENT_DIRECTORY: &str = "urn:schemas-upnp-org:service:ContentDirectory:1";
pub(crate) const CONNECTION_MANAGER: &str = "urn:schemas-upnp-org:service:ConnectionManager:1";
