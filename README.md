# Rustium Downloader for Android and iPhone

The phone app of [Rustium Downloader](https://github.com/rustium-app/downloader): web downloads and torrents in one list, over Wi-Fi and mobile data at once, with a speed test for each network.

- Each download can come in over Wi-Fi and mobile data together, every connection pinned to its own network (Android).
- Magnet links and torrent files sit in the same list as web downloads (Android).
- Finished videos and songs play on a TV or another screen on the same Wi-Fi.
- Speed test for each network, then for all of them together, with a picture to share.
- No accounts and no ads.

## Editions

| Edition | Where | What it has |
|---|---|---|
| `full` | GitHub releases and rustium.app | Web downloads, torrents, video links (through yt-dlp), Wi-Fi plus mobile data, TV |
| `play` | Google Play | The same without video links |
| iPhone | | Web downloads through iOS background transfers, AirPlay playback |

Android 7.0 or later; iPhone with iOS 13 or later.

## How it is made

The screens are Flutter. The download engine, the torrent client and the TV server are the Rust crates of the desktop app (copies in `rust/vendor/`, with Android network binding added), reached through flutter_rust_bridge. The iPhone edition leaves the Rust engine out and downloads through iOS.

## Build it yourself

You need Flutter 3.44.2, Rust 1.100.1 and, for Android, the Android SDK and NDK:

```
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android
flutter build apk --release --flavor full
```

The Rust core is built for each Android ABI by cargokit during the Flutter build. Its tests run on the computer:

```
cd rust
cargo +1.100.1 test --lib
```

Release builds are signed with the key named by `RUSTIUM_KEY_PROPERTIES` (or the Gradle property `rustium.keyProperties`); without one they use the debug key. iPhone builds need a Mac: see `.github/workflows/ios.yml`.

## Contributing and security

Bug reports and ideas are welcome as issues. Please report security problems by email to hello@rustium.app, as [SECURITY.md](SECURITY.md) explains.

## Licence

Apache License 2.0 (see [LICENSE](LICENSE) and [NOTICE](NOTICE)). The Rustium name and logos are not part of that licence: see [TRADEMARKS.md](TRADEMARKS.md).

Rust is a trademark of the Rust Foundation. Rustium is an independent project and is not affiliated with or endorsed by the Rust Foundation.
