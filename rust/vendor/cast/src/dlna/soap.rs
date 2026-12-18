//! SOAP envelopes for UPnP control: parse calls, build responses, faults and requests.

use crate::xml::{self, escape};

const ENVELOPE_OPEN: &str = r#"<?xml version="1.0" encoding="utf-8"?>
<s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" s:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/"><s:Body>"#;
const ENVELOPE_CLOSE: &str = "</s:Body></s:Envelope>";

/// A parsed control call: action name and its arguments in order.
#[derive(Debug)]
pub(crate) struct SoapCall {
    pub action: String,
    pub args: Vec<(String, String)>,
}

impl SoapCall {
    pub fn arg(&self, name: &str) -> Option<&str> {
        self.args
            .iter()
            .find(|(k, _)| k == name)
            .map(|(_, v)| v.as_str())
    }
}

/// Parse a SOAP request body. The action is the first element inside `Body`.
pub(crate) fn parse_call(body: &str) -> Option<SoapCall> {
    let root = xml::parse(body).ok()?;
    let action = root.child("Body")?.children.first()?;
    Some(SoapCall {
        action: action.name.clone(),
        args: action
            .children
            .iter()
            .map(|c| (c.name.clone(), c.text.clone()))
            .collect(),
    })
}

fn envelope(service_type: &str, element: &str, args: &[(&str, &str)]) -> String {
    let mut out = String::from(ENVELOPE_OPEN);
    out.push_str(&format!("<u:{element} xmlns:u=\"{service_type}\">"));
    for (k, v) in args {
        out.push_str(&format!("<{k}>{}</{k}>", escape(v)));
    }
    out.push_str(&format!("</u:{element}>"));
    out.push_str(ENVELOPE_CLOSE);
    out
}

/// Successful action response. Argument values are XML-escaped here.
pub(crate) fn response(service_type: &str, action: &str, args: &[(&str, &str)]) -> String {
    envelope(service_type, &format!("{action}Response"), args)
}

/// Action request (for controlling renderers). Argument values are XML-escaped here.
pub(crate) fn request(service_type: &str, action: &str, args: &[(&str, &str)]) -> String {
    envelope(service_type, action, args)
}

/// UPnP error codes used by this server.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum Fault {
    InvalidAction,
    InvalidArgs,
    NoSuchObject,
}

impl Fault {
    fn code_desc(self) -> (u16, &'static str) {
        match self {
            Fault::InvalidAction => (401, "Invalid Action"),
            Fault::InvalidArgs => (402, "Invalid Args"),
            Fault::NoSuchObject => (701, "No such object"),
        }
    }

    /// SOAP fault body, sent with HTTP 500.
    pub fn to_xml(self) -> String {
        let (code, desc) = self.code_desc();
        format!(
            "{ENVELOPE_OPEN}<s:Fault><faultcode>s:Client</faultcode><faultstring>UPnPError</faultstring>\
<detail><UPnPError xmlns=\"urn:schemas-upnp-org:control-1-0\"><errorCode>{code}</errorCode>\
<errorDescription>{desc}</errorDescription></UPnPError></detail></s:Fault>{ENVELOPE_CLOSE}"
        )
    }
}

/// Extract `errorCode errorDescription` from a fault returned by a device, if any.
pub(crate) fn fault_summary(body: &str) -> Option<String> {
    let root = xml::parse(body).ok()?;
    let mut found = Vec::new();
    root.find_all("UPnPError", &mut found);
    let err = found.first()?;
    let code = err.child_text("errorCode").unwrap_or("?");
    let desc = err.child_text("errorDescription").unwrap_or("");
    Some(format!("UPnP error {code} {desc}").trim().to_string())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn roundtrip() {
        let req = request("urn:x:1", "Browse", &[("ObjectID", "0"), ("Filter", "a&b")]);
        let call = parse_call(&req).unwrap();
        assert_eq!(call.action, "Browse");
        assert_eq!(call.arg("Filter"), Some("a&b"));
        let fault = Fault::NoSuchObject.to_xml();
        assert_eq!(fault_summary(&fault).as_deref(), Some("UPnP error 701 No such object"));
    }
}
