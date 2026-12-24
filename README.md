# Rustium Downloader for Android and iPhone

The Android app is coming very soon. The iPhone app is planned.

The phone app of [Rustium Downloader](https://github.com/rustium-app/downloader): web downloads and torrents in one list, over Wi-Fi and mobile data at once, with a speed test for each network.

- Each download can come in over Wi-Fi and mobile data together, every connection pinned to its own network (Android).
- Magnet links and torrent files sit in the same list as web downloads (Android).
- Finished videos and songs play on a TV or another screen on the same Wi-Fi.
- Speed test for each network, then for all of them together, with a picture to share.
- No accounts and no ads.

## Download from anywhere

The Android app from [rustium.app](https://rustium.app/downloader/), coming very soon, is a video downloader too: paste a link from any of these sites to save its video.

<table>
<tr><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/youtube.svg"><img src=".github/assets/sites/light/youtube.svg" width="28" height="28" alt=""></picture><br><sub>YouTube</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/instagram.svg"><img src=".github/assets/sites/light/instagram.svg" width="28" height="28" alt=""></picture><br><sub>Instagram</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/facebook.svg"><img src=".github/assets/sites/light/facebook.svg" width="28" height="28" alt=""></picture><br><sub>Facebook</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/tiktok.svg"><img src=".github/assets/sites/light/tiktok.svg" width="28" height="28" alt=""></picture><br><sub>TikTok</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/x.svg"><img src=".github/assets/sites/light/x.svg" width="28" height="28" alt=""></picture><br><sub>X</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/reddit.svg"><img src=".github/assets/sites/light/reddit.svg" width="28" height="28" alt=""></picture><br><sub>Reddit</sub></td></tr>
<tr><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/vimeo.svg"><img src=".github/assets/sites/light/vimeo.svg" width="28" height="28" alt=""></picture><br><sub>Vimeo</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/pinterest.svg"><img src=".github/assets/sites/light/pinterest.svg" width="28" height="28" alt=""></picture><br><sub>Pinterest</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/twitch.svg"><img src=".github/assets/sites/light/twitch.svg" width="28" height="28" alt=""></picture><br><sub>Twitch</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/soundcloud.svg"><img src=".github/assets/sites/light/soundcloud.svg" width="28" height="28" alt=""></picture><br><sub>SoundCloud</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/bluesky.svg"><img src=".github/assets/sites/light/bluesky.svg" width="28" height="28" alt=""></picture><br><sub>Bluesky</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/dailymotion.svg"><img src=".github/assets/sites/light/dailymotion.svg" width="28" height="28" alt=""></picture><br><sub>Dailymotion</sub></td></tr>
<tr><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/bilibili.svg"><img src=".github/assets/sites/light/bilibili.svg" width="28" height="28" alt=""></picture><br><sub>Bilibili</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/linkedin.svg"><img src=".github/assets/sites/light/linkedin.svg" width="28" height="28" alt=""></picture><br><sub>LinkedIn</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/rumble.svg"><img src=".github/assets/sites/light/rumble.svg" width="28" height="28" alt=""></picture><br><sub>Rumble</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/imgur.svg"><img src=".github/assets/sites/light/imgur.svg" width="28" height="28" alt=""></picture><br><sub>Imgur</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/9gag.svg"><img src=".github/assets/sites/light/9gag.svg" width="28" height="28" alt=""></picture><br><sub>9GAG</sub></td><td align="center" width="16%"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/sites/dark/internetarchive.svg"><img src=".github/assets/sites/light/internetarchive.svg" width="28" height="28" alt=""></picture><br><sub>Internet Archive</sub></td></tr>
</table>

- Public posts and videos. Some posts on Reddit, Vimeo and Facebook need you signed in to the site, and the phone app cannot sign in to sites yet, so it cannot save those.
- Threads, Tumblr and Flickr are not supported yet.
- Video links work in the Android app from rustium.app (the `full` edition), and in the Windows and Mac apps. The Google Play edition and the iPhone app do not include them.
- Rustium is not connected with these companies. Download only what you have the right to.

## Editions

| Edition | Where | What it has |
|---|---|---|
| `full` | rustium.app and GitHub releases, coming very soon | Web downloads, torrents, video links (through yt-dlp), Wi-Fi plus mobile data, TV |
| `play` | Google Play, later | The same without video links |
| iPhone | Planned | Web downloads through iOS background transfers, AirPlay playback |

Android 7.0 or later. The iPhone app, when it comes, needs iOS 13 or later.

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

The code in this repository is under the Apache License 2.0 (see [LICENSE](LICENSE) and [NOTICE](NOTICE)). The full Android download includes youtubedl-android, which is under GPL-3.0, so when it comes out that download as a whole is shared under GPL-3.0, with the GPL-3.0 text and the source of every part beside it. The Rustium name and logos are not part of either licence: see [TRADEMARKS.md](TRADEMARKS.md).

Rust is a trademark of the Rust Foundation. Rustium is an independent project and is not affiliated with or endorsed by the Rust Foundation.
