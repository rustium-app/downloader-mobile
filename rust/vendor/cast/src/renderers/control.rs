//! AVTransport control: SetAVTransportURI with DIDL-Lite metadata, Play and Stop.

use std::time::Duration;

use anyhow::{anyhow, bail};

use super::{RendererEntry, RendererId};
use crate::dlna::content_directory::{didl_item, didl_wrap};
use crate::dlna::soap;
use crate::httpc;
use crate::items::ItemId;
use crate::state::State;

const CALL_TIMEOUT: Duration = Duration::from_millis(2500);
const TOTAL_TIMEOUT: Duration = Duration::from_secs(5);

async fn call(r: &RendererEntry, action: &str, args: &[(&str, &str)]) -> anyhow::Result<()> {
    let body = soap::request(&r.service_type, action, args);
    let headers = [
        ("Content-Type", "text/xml; charset=\"utf-8\"".to_string()),
        ("SOAPAction", format!("\"{}#{action}\"", r.service_type)),
    ];
    let (status, resp) = httpc::request("POST", &r.control_url, &headers, body, CALL_TIMEOUT).await?;
    if status == 200 {
        return Ok(());
    }
    let why = soap::fault_summary(&resp).unwrap_or_else(|| format!("HTTP {status}"));
    bail!("{} refused {action}: {why}", r.renderer.name)
}

fn renderer(state: &State, id: &RendererId) -> anyhow::Result<RendererEntry> {
    state
        .renderers
        .get(id)
        .ok_or_else(|| anyhow!("That TV is no longer available. Refresh the list and try again."))
}

pub(crate) async fn play(state: &State, id: &RendererId, item: &ItemId) -> anyhow::Result<()> {
    let r = renderer(state, id)?;
    let e = state
        .library
        .get(item.as_str())
        .ok_or_else(|| anyhow!("That file is no longer shared."))?;
    let base = state.base_toward(r.renderer.ip);
    let url = format!("{base}{}", e.media_path());
    let meta = didl_wrap(&didl_item(&e, &base));
    let set_args = [
        ("InstanceID", "0"),
        ("CurrentURI", url.as_str()),
        ("CurrentURIMetaData", meta.as_str()),
    ];
    let work = async {
        if let Err(first) = call(&r, "SetAVTransportURI", &set_args).await {
            // Some TVs refuse a new URI while something is playing: stop, then retry once.
            log::debug!("SetAVTransportURI failed, retrying after Stop: {first}");
            let _ = call(&r, "Stop", &[("InstanceID", "0")]).await;
            call(&r, "SetAVTransportURI", &set_args).await?;
        }
        call(&r, "Play", &[("InstanceID", "0"), ("Speed", "1")]).await
    };
    tokio::time::timeout(TOTAL_TIMEOUT, work)
        .await
        .map_err(|_| anyhow!("{} did not answer in time.", r.renderer.name))?
}

pub(crate) async fn stop(state: &State, id: &RendererId) -> anyhow::Result<()> {
    let r = renderer(state, id)?;
    tokio::time::timeout(TOTAL_TIMEOUT, call(&r, "Stop", &[("InstanceID", "0")]))
        .await
        .map_err(|_| anyhow!("{} did not answer in time.", r.renderer.name))?
}
