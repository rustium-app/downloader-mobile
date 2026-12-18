//! ContentDirectory:1 (Browse with DIDL-Lite) and ConnectionManager:1 control handlers.

use super::soap::{self, Fault, SoapCall};
use super::{CONNECTION_MANAGER, CONTENT_DIRECTORY};
use crate::items::Entry;
use crate::mime::{protocol_info, SOURCE_MIMES};
use crate::state::State;
use crate::xml::escape;

/// Samsung TVs ask for this before browsing; every media type lives in the root container.
const FEATURE_LIST: &str = r#"<?xml version="1.0" encoding="utf-8"?><Features xmlns="urn:schemas-upnp-org:av:avs" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:schemaLocation="urn:schemas-upnp-org:av:avs http://www.upnp.org/schemas/av/avs.xsd"><Feature name="samsung.com_BASICVIEW" version="1"><container id="0" type="object.item.audioItem"/><container id="0" type="object.item.videoItem"/><container id="0" type="object.item.imageItem"/></Feature></Features>"#;

/// Wrap DIDL-Lite objects in the root element with the usual namespaces.
pub(crate) fn didl_wrap(inner: &str) -> String {
    format!(
        "<DIDL-Lite xmlns=\"urn:schemas-upnp-org:metadata-1-0/DIDL-Lite/\" \
xmlns:dc=\"http://purl.org/dc/elements/1.1/\" xmlns:upnp=\"urn:schemas-upnp-org:metadata-1-0/upnp/\" \
xmlns:dlna=\"urn:schemas-dlna-org:metadata-1-0/\">{inner}</DIDL-Lite>"
    )
}

/// DIDL-Lite `<item>` for a shared file. `base` is `http://ip:port`.
pub(crate) fn didl_item(e: &Entry, base: &str) -> String {
    let url = format!("{base}{}", e.media_path());
    format!(
        "<item id=\"{id}\" parentID=\"0\" restricted=\"1\"><dc:title>{title}</dc:title>\
<upnp:class>{class}</upnp:class><res protocolInfo=\"{pi}\" size=\"{size}\">{url}</res></item>",
        id = escape(e.id.as_str()),
        title = escape(&e.title),
        class = e.kind().upnp_class(),
        pi = escape(&protocol_info(&e.mime)),
        size = e.size,
        url = escape(&url),
    )
}

fn root_container(state: &State, child_count: usize) -> String {
    format!(
        "<container id=\"0\" parentID=\"-1\" restricted=\"1\" searchable=\"0\" childCount=\"{child_count}\">\
<dc:title>{}</dc:title><upnp:class>object.container.storageFolder</upnp:class></container>",
        escape(&state.server_name)
    )
}

fn parse_num(v: Option<&str>) -> Result<usize, Fault> {
    match v.map(str::trim) {
        None | Some("") => Ok(0),
        Some(s) => s.parse::<usize>().map_err(|_| Fault::InvalidArgs),
    }
}

fn browse(state: &State, base: &str, call: &SoapCall) -> Result<String, Fault> {
    let object_id = call.arg("ObjectID").map(str::trim).unwrap_or("0");
    let flag = call.arg("BrowseFlag").map(str::trim).unwrap_or("");
    let start = parse_num(call.arg("StartingIndex"))?;
    let count = parse_num(call.arg("RequestedCount"))?;
    let items = state.library.list();

    let (objects, returned, total) = match flag {
        "BrowseDirectChildren" => {
            if object_id == "0" {
                let take = if count == 0 { usize::MAX } else { count };
                let page: Vec<&Entry> = items.iter().skip(start).take(take).collect();
                let xml: String = page.iter().map(|e| didl_item(e, base)).collect();
                (xml, page.len(), items.len())
            } else if state.library.get(object_id).is_some() {
                (String::new(), 0, 0)
            } else {
                return Err(Fault::NoSuchObject);
            }
        }
        "BrowseMetadata" => {
            if object_id == "0" {
                (root_container(state, items.len()), 1, 1)
            } else if let Some(e) = state.library.get(object_id) {
                (didl_item(&e, base), 1, 1)
            } else {
                return Err(Fault::NoSuchObject);
            }
        }
        _ => return Err(Fault::InvalidArgs),
    };
    Ok(soap::response(
        CONTENT_DIRECTORY,
        "Browse",
        &[
            ("Result", &didl_wrap(&objects)),
            ("NumberReturned", &returned.to_string()),
            ("TotalMatches", &total.to_string()),
            ("UpdateID", &state.library.update_id().to_string()),
        ],
    ))
}

fn content_directory(state: &State, base: &str, call: &SoapCall) -> Result<String, Fault> {
    let cd = CONTENT_DIRECTORY;
    match call.action.as_str() {
        "Browse" => browse(state, base, call),
        "GetSearchCapabilities" => Ok(soap::response(cd, &call.action, &[("SearchCaps", "")])),
        "GetSortCapabilities" => Ok(soap::response(cd, &call.action, &[("SortCaps", "")])),
        "GetSystemUpdateID" => Ok(soap::response(
            cd,
            &call.action,
            &[("Id", &state.library.update_id().to_string())],
        )),
        "X_GetFeatureList" => Ok(soap::response(cd, &call.action, &[("FeatureList", FEATURE_LIST)])),
        "X_SetBookmark" => Ok(soap::response(cd, &call.action, &[])),
        _ => Err(Fault::InvalidAction),
    }
}

/// ConnectionManager GetProtocolInfo Source value.
pub(crate) fn source_protocol_info() -> String {
    SOURCE_MIMES
        .iter()
        .map(|m| protocol_info(m))
        .collect::<Vec<_>>()
        .join(",")
}

fn connection_manager(call: &SoapCall) -> Result<String, Fault> {
    let cm = CONNECTION_MANAGER;
    match call.action.as_str() {
        "GetProtocolInfo" => Ok(soap::response(
            cm,
            &call.action,
            &[("Source", &source_protocol_info()), ("Sink", "")],
        )),
        "GetCurrentConnectionIDs" => Ok(soap::response(cm, &call.action, &[("ConnectionIDs", "0")])),
        "GetCurrentConnectionInfo" => Ok(soap::response(
            cm,
            &call.action,
            &[
                ("RcsID", "-1"),
                ("AVTransportID", "-1"),
                ("ProtocolInfo", ""),
                ("PeerConnectionManager", ""),
                ("PeerConnectionID", "-1"),
                ("Direction", "Output"),
                ("Status", "OK"),
            ],
        )),
        _ => Err(Fault::InvalidAction),
    }
}

/// Handle a POST to `/dlna/control/<service>`. None means unknown service (404);
/// Err carries a SOAP fault body (HTTP 500).
pub(crate) fn control(
    state: &State,
    base: &str,
    service: &str,
    body: &str,
) -> Option<Result<String, String>> {
    let call = soap::parse_call(body);
    let result = match (service, call) {
        ("ContentDirectory", Some(call)) => content_directory(state, base, &call),
        ("ConnectionManager", Some(call)) => connection_manager(&call),
        ("ContentDirectory" | "ConnectionManager", None) => Err(Fault::InvalidAction),
        _ => return None,
    };
    Some(result.map_err(Fault::to_xml))
}
