//! Rustium Downloader for phones: the Rust side of the Flutter app.
//!
//! `api` is what the screens call (through flutter_rust_bridge). `backend` holds the engine
//! and the TV server; `android` is the small JNI surface the foreground service and the network
//! watcher use while no screen is open.

pub mod api;
mod ask;
mod frb_generated;

#[cfg(not(target_os = "ios"))]
mod backend;
#[cfg(not(target_os = "ios"))]
mod convert;
mod dash_imp;
#[cfg(not(target_os = "ios"))]
mod kept;
mod snap;
mod stats;

#[cfg(target_os = "android")]
mod android;
