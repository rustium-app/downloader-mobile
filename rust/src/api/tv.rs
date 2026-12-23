//! Send a finished file to a TV: TVs on the Wi-Fi (DLNA) play it directly, and any TV or phone
//! browser can open the page link. The iPhone uses AirPlay instead, so this is Android only.

use flutter_rust_bridge::frb;

/// A TV (DLNA media renderer) found on the network.
#[derive(Debug, Clone)]
pub struct Screen {
    pub id: String,
    pub name: String,
    pub model: Option<String>,
    pub ip: String,
}

/// A file shared for TVs and browsers.
#[derive(Debug, Clone)]
pub struct SharedFile {
    pub id: String,
    pub title: String,
    /// Page with a player, for a TV or phone browser.
    pub page: String,
    /// The file itself.
    pub media: String,
}

/// Starts sharing (once) and asks the network for TVs. `device_name` is shown on the TV, for
/// example "Pixel 9" becomes "Rustium on Pixel 9".
pub fn tv_start(device_name: String) -> anyhow::Result<()> {
    #[cfg(not(target_os = "ios"))]
    {
        let server = crate::backend::cast(&device_name)?;
        server.refresh_renderers();
        Ok(())
    }
    #[cfg(target_os = "ios")]
    {
        let _ = device_name;
        anyhow::bail!("Use AirPlay on iPhone")
    }
}

/// TVs found so far.
#[frb(sync)]
pub fn tv_screens() -> Vec<Screen> {
    #[cfg(not(target_os = "ios"))]
    if let Some(server) = crate::backend::cast_running() {
        return server
            .renderers()
            .into_iter()
            .map(|r| Screen { id: r.id.to_string(), name: r.name, model: r.model, ip: r.ip.to_string() })
            .collect();
    }
    Vec::new()
}

#[frb(sync)]
pub fn tv_refresh() {
    #[cfg(not(target_os = "ios"))]
    if let Some(server) = crate::backend::cast_running() {
        server.refresh_renderers();
    }
}

/// Shares one file and returns its links.
pub fn tv_share(path: String, title: Option<String>) -> anyhow::Result<SharedFile> {
    #[cfg(not(target_os = "ios"))]
    {
        let server = crate::backend::cast_running()
            .ok_or_else(|| anyhow::anyhow!("Sharing has not started"))?;
        let item = server.share(std::path::PathBuf::from(path), title)?;
        let page = server.page_url(&item.id).unwrap_or_else(|| item.url.clone());
        Ok(SharedFile { id: item.id.as_str().to_string(), title: item.title, page, media: item.url })
    }
    #[cfg(target_os = "ios")]
    {
        let _ = (path, title);
        anyhow::bail!("Use AirPlay on iPhone")
    }
}

/// Plays a shared file on a TV.
pub fn tv_play(screen_id: String, file_id: String) -> anyhow::Result<()> {
    #[cfg(not(target_os = "ios"))]
    {
        let server = crate::backend::cast_running()
            .ok_or_else(|| anyhow::anyhow!("Sharing has not started"))?;
        let item = server
            .items()
            .into_iter()
            .find(|i| i.id.as_str() == file_id)
            .ok_or_else(|| anyhow::anyhow!("That file is no longer shared"))?;
        server.play_on(&rustium_cast::RendererId::from(screen_id), &item.id)
    }
    #[cfg(target_os = "ios")]
    {
        let _ = (screen_id, file_id);
        anyhow::bail!("Use AirPlay on iPhone")
    }
}

pub fn tv_stop(screen_id: String) -> anyhow::Result<()> {
    #[cfg(not(target_os = "ios"))]
    {
        let server = crate::backend::cast_running()
            .ok_or_else(|| anyhow::anyhow!("Sharing has not started"))?;
        server.stop_on(&rustium_cast::RendererId::from(screen_id))
    }
    #[cfg(target_os = "ios")]
    {
        let _ = screen_id;
        anyhow::bail!("Use AirPlay on iPhone")
    }
}

/// Stops sharing every file shared so far, so a new pick plays alone and in its own order.
#[frb(sync)]
pub fn tv_unshare_all() {
    #[cfg(not(target_os = "ios"))]
    if let Some(server) = crate::backend::cast_running() {
        for item in server.items() {
            server.unshare(&item.id);
        }
    }
}

/// The home page of the share, for the QR code: every shared file is listed there.
#[frb(sync)]
pub fn tv_home() -> Vec<String> {
    #[cfg(not(target_os = "ios"))]
    if let Some(server) = crate::backend::cast_running() {
        return server.home_urls();
    }
    Vec::new()
}

/// Stops sharing: TVs no longer see the phone.
#[frb(sync)]
pub fn tv_end() {
    #[cfg(not(target_os = "ios"))]
    crate::backend::stop_cast();
}
