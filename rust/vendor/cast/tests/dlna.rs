//! UPnP MediaServer: device description, ContentDirectory Browse, ConnectionManager, events.

mod common;

use common::{get, request, unescape, well_formed, Fixture};
use rustium_cast::{CastConfig, CastServer};

const CD: &str = "urn:schemas-upnp-org:service:ContentDirectory:1";
const CM: &str = "urn:schemas-upnp-org:service:ConnectionManager:1";

fn soap(service_type: &str, action: &str, args: &[(&str, &str)]) -> String {
    let mut inner = String::new();
    for (k, v) in args {
        inner.push_str(&format!("<{k}>{v}</{k}>"));
    }
    format!(
        "<?xml version=\"1.0\" encoding=\"utf-8\"?>\
<s:Envelope xmlns:s=\"http://schemas.xmlsoap.org/soap/envelope/\" s:encodingStyle=\"http://schemas.xmlsoap.org/soap/encoding/\">\
<s:Body><u:{action} xmlns:u=\"{service_type}\">{inner}</u:{action}></s:Body></s:Envelope>"
    )
}

fn call(fx: &Fixture, service: &str, service_type: &str, action: &str, args: &[(&str, &str)]) -> common::Resp {
    let body = soap(service_type, action, args);
    let soap_action = format!("\"{service_type}#{action}\"");
    request(
        fx.addr,
        "POST",
        &format!("/dlna/control/{service}"),
        &[("Content-Type", "text/xml; charset=\"utf-8\""), ("SOAPACTION", &soap_action)],
        &body,
    )
}

fn between<'a>(s: &'a str, open: &str, close: &str) -> &'a str {
    let start = s.find(open).map(|i| i + open.len()).expect(open);
    let end = s[start..].find(close).map(|i| start + i).expect(close);
    &s[start..end]
}

fn browse(fx: &Fixture, object_id: &str, flag: &str) -> common::Resp {
    call(
        fx,
        "ContentDirectory",
        CD,
        "Browse",
        &[
            ("ObjectID", object_id),
            ("BrowseFlag", flag),
            ("Filter", "*"),
            ("StartingIndex", "0"),
            ("RequestedCount", "0"),
            ("SortCriteria", ""),
        ],
    )
}

#[test]
fn browse_root_lists_items_with_url_and_protocol_info() {
    let fx = Fixture::new();
    let item = fx.server.share(fx.file("Holiday & Beach.mp4", 500), None).unwrap();
    let song = fx.server.share(fx.file("song.mp3", 300), None).unwrap();

    let r = browse(&fx, "0", "BrowseDirectChildren");
    assert_eq!(r.status, 200, "{}", r.text());
    let body = r.text();
    assert!(well_formed(&body), "SOAP response is not well formed");
    assert!(body.contains("BrowseResponse"));
    assert!(body.contains("&lt;DIDL-Lite"), "Result must carry escaped DIDL-Lite");
    assert_eq!(between(&body, "<NumberReturned>", "</NumberReturned>"), "2");
    assert_eq!(between(&body, "<TotalMatches>", "</TotalMatches>"), "2");

    let didl = unescape(between(&body, "<Result>", "</Result>"));
    assert!(well_formed(&didl), "DIDL-Lite is not well formed: {didl}");
    let url = format!(
        "http://127.0.0.1:{}/media/{}/Holiday%20%26%20Beach.mp4",
        fx.addr.port(),
        item.id
    );
    assert!(didl.contains(&format!("<item id=\"{}\" parentID=\"0\" restricted=\"1\">", item.id)));
    assert!(didl.contains("<dc:title>Holiday &amp; Beach</dc:title>"));
    assert!(didl.contains("<upnp:class>object.item.videoItem</upnp:class>"));
    assert!(didl.contains(&format!(">{url}</res>")), "{didl}");
    assert!(didl.contains(
        "protocolInfo=\"http-get:*:video/mp4:DLNA.ORG_OP=01;DLNA.ORG_CI=0;DLNA.ORG_FLAGS=01700000000000000000000000000000\""
    ));
    assert!(didl.contains("size=\"500\""));
    assert!(didl.contains("protocolInfo=\"http-get:*:audio/mpeg:DLNA.ORG_PN=MP3;"));
    assert!(didl.contains("object.item.audioItem.musicTrack"));

    // The URL in the DIDL actually serves the file.
    let media = get(fx.addr, &common::path_of(&url));
    assert_eq!(media.status, 200);
    assert_eq!(media.body.len(), 500);

    // Paging.
    let r = call(
        &fx,
        "ContentDirectory",
        CD,
        "Browse",
        &[("ObjectID", "0"), ("BrowseFlag", "BrowseDirectChildren"), ("StartingIndex", "1"), ("RequestedCount", "1")],
    );
    let body = r.text();
    assert_eq!(between(&body, "<NumberReturned>", "</NumberReturned>"), "1");
    assert_eq!(between(&body, "<TotalMatches>", "</TotalMatches>"), "2");
    let _ = song;
}

#[test]
fn browse_metadata_and_errors() {
    let fx = Fixture::new();
    let item = fx.server.share(fx.file("a.mkv", 10), None).unwrap();

    let root = browse(&fx, "0", "BrowseMetadata").text();
    let didl = unescape(between(&root, "<Result>", "</Result>"));
    assert!(didl.contains("<container id=\"0\" parentID=\"-1\""));
    assert!(didl.contains("childCount=\"1\""));
    assert!(didl.contains("<dc:title>Rustium Test &amp; Co</dc:title>"));

    let meta = browse(&fx, item.id.as_str(), "BrowseMetadata").text();
    let didl = unescape(between(&meta, "<Result>", "</Result>"));
    assert!(didl.contains("http-get:*:video/x-matroska:"));

    let r = browse(&fx, "does-not-exist", "BrowseDirectChildren");
    assert_eq!(r.status, 500);
    assert!(r.text().contains("<errorCode>701</errorCode>"));
    assert!(well_formed(&r.text()));

    let r = call(&fx, "ContentDirectory", CD, "NoSuchAction", &[]);
    assert_eq!(r.status, 500);
    assert!(r.text().contains("<errorCode>401</errorCode>"));

    let r = call(&fx, "ContentDirectory", CD, "GetSystemUpdateID", &[]);
    assert_eq!(r.status, 200);
    assert!(r.text().contains("<Id>"));

    let r = call(&fx, "ContentDirectory", CD, "X_GetFeatureList", &[]);
    assert_eq!(r.status, 200);
    assert!(r.text().contains("samsung.com_BASICVIEW"));
}

#[test]
fn connection_manager_protocol_info() {
    let fx = Fixture::new();
    let r = call(&fx, "ConnectionManager", CM, "GetProtocolInfo", &[]);
    assert_eq!(r.status, 200);
    let body = r.text();
    assert!(well_formed(&body));
    let source = between(&body, "<Source>", "</Source>");
    assert!(source.contains("http-get:*:video/mp4:DLNA.ORG_OP=01"));
    assert!(source.contains("http-get:*:video/x-matroska:"));
    assert!(source.contains("http-get:*:image/jpeg:DLNA.ORG_PN=JPEG_LRG;"));
    assert!(body.contains("<Sink></Sink>"));
}

#[test]
fn device_description_is_well_formed_with_stable_uuid() {
    let fx = Fixture::new();
    let r = get(fx.addr, "/dlna/device.xml");
    assert_eq!(r.status, 200);
    assert!(r.header("content-type").unwrap().starts_with("text/xml"));
    let xml = r.text();
    assert!(well_formed(&xml), "{xml}");
    let uuid = std::fs::read_to_string(fx.dir.join("cast-uuid.txt")).unwrap();
    let uuid = uuid.trim();
    assert_eq!(uuid.len(), 36);
    assert!(xml.contains(&format!("<UDN>uuid:{uuid}</UDN>")));
    assert!(xml.contains("<friendlyName>Rustium Test &amp; Co</friendlyName>"));
    assert!(xml.contains("<deviceType>urn:schemas-upnp-org:device:MediaServer:1</deviceType>"));
    assert!(xml.contains("<controlURL>/dlna/control/ContentDirectory</controlURL>"));
    assert!(xml.contains("<SCPDURL>/dlna/ConnectionManager.xml</SCPDURL>"));

    for scpd in ["/dlna/ContentDirectory.xml", "/dlna/ConnectionManager.xml"] {
        let r = get(fx.addr, scpd);
        assert_eq!(r.status, 200, "{scpd}");
        assert!(well_formed(&r.text()), "{scpd}");
    }

    // A second server with the same UUID file reuses the UUID.
    let again = CastServer::start(CastConfig {
        uuid_file: Some(fx.dir.join("cast-uuid.txt")),
        ..CastConfig::loopback()
    })
    .unwrap();
    let addr = format!("127.0.0.1:{}", again.port()).parse().unwrap();
    assert!(get(addr, "/dlna/device.xml").text().contains(&format!("uuid:{uuid}")));
    again.shutdown();
}

#[test]
fn subscribe_returns_sid() {
    let fx = Fixture::new();
    let cb = format!("<http://127.0.0.1:{}/never>", fx.addr.port());
    let r = request(
        fx.addr,
        "SUBSCRIBE",
        "/dlna/event/ContentDirectory",
        &[("CALLBACK", &cb), ("NT", "upnp:event"), ("TIMEOUT", "Second-300")],
        "",
    );
    assert_eq!(r.status, 200);
    assert!(r.header("sid").unwrap().starts_with("uuid:"));
    assert_eq!(r.header("timeout"), Some("Second-1800"));
    // Callbacks to another host are refused.
    let r = request(
        fx.addr,
        "SUBSCRIBE",
        "/dlna/event/ContentDirectory",
        &[("CALLBACK", "<http://10.9.9.9/x>"), ("NT", "upnp:event")],
        "",
    );
    assert_eq!(r.status, 412);
}

#[test]
fn shutdown_stops_the_server_and_play_on_reports_errors() {
    let fx = Fixture::new();
    let item = fx.server.share(fx.file("a.mp4", 10), None).unwrap();
    assert!(fx.server.renderers().is_empty());
    let err = fx.server.play_on(&"uuid:unknown".into(), &item.id).unwrap_err();
    assert!(err.to_string().contains("no longer available"), "{err}");
    fx.server.shutdown();
    fx.server.shutdown();
    assert!(fx.server.play_on(&"uuid:unknown".into(), &item.id).is_err());
    std::thread::sleep(std::time::Duration::from_millis(200));
    assert!(std::net::TcpStream::connect(fx.addr).is_err(), "listener should be closed");
}
