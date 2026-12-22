<h1 align="center">Reel</h1>

<p align="center">
  <strong>English</strong> |
  <a href="docs/readme/README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  <a href="https://github.com/nsgo-dev/reel-app/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/nsgo-dev/reel-app"></a>
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/badge/license-Apache--2.0-blue"></a>
</p>

<p align="center">
  <a href="https://nsgo.dev"><img alt="Website" src="https://img.shields.io/badge/Website-nsgo.dev-0969da"></a>
  <a href="https://nsgo.dev/sponsors/"><img alt="Sponsors" src="https://img.shields.io/badge/Sponsors-nsgo.dev-ea4aaa?logo=githubsponsors&logoColor=white"></a>
</p>

<p align="center">
  A lightweight screen recorder built with <a href="https://github.com/nsgo-dev/nsgo">NSGo</a>: pick a region, a window or a whole screen, record, trim, and save as MP4 or GIF. Website: <a href="https://reel.nsgo.dev">reel.nsgo.dev</a>.
</p>

<p align="center">
  <img src="apps/website/public/shots/tray-panel-default.png" alt="Reel menu bar panel" width="260">
  <img src="apps/website/public/shots/hud-bar-bottom.png" alt="Reel recording controls" width="520">
</p>

<p align="center">
  <img src="apps/website/public/shots/editor-default.png" alt="Reel trim and export panel" width="720">
</p>

## Features

- Record a region, a whole display or a single window to MP4 (H.264, or HEVC where available) at 30 or 60 fps.
- Start from the menu bar or a global shortcut, and keep your last three recordings one click away.
- Stop, restart or discard from a floating bar while recording, with Undo for a discard.
- Trim the result, then save it as MP4 or as a GIF at the frame rate and size you choose.
- Zoom in automatically where you clicked, mark zooms with a shortcut while recording, and adjust them on a zoom track.
- Use Reel in 16 languages, following the system's or the one you choose in Settings.
- Record in Chrome with Reel for Chrome: the current tab, a window or the screen, saved as WebM, MP4 or GIF.

## Install

Download Reel from the [latest release](https://github.com/nsgo-dev/reel-app/releases/latest). Installed copies update themselves.

| Platform | Package | Requires |
| --- | --- | --- |
| macOS | Disk image | macOS 15 or later on Apple silicon |
| Windows | Installer | Windows 10 version 2004 or later, x64 |
| Linux | `.deb`, Arch package or AppImage | x64; the preview needs GStreamer's H.264 decoder (`gst-libav`) |

- On Linux, Reel's own windows can be recorded, so it shows no control bar while recording; stop from the tray icon or the shortcut. Under Wayland the system's picker chooses the screen or window.
- Clicks and zoom marks are recorded on macOS and Windows. On Linux, add zooms by hand.
- Install Reel for Chrome (Chrome 116 or later) from the [Chrome Web Store](https://chromewebstore.google.com/detail/reel-screen-recorder/lmdomjmfmkecgolgeiolpohelcffkaam). Its [privacy policy](https://reel.nsgo.dev/privacy/) says what it keeps: nothing leaves your computer.

## Getting started

1. Open Reel. On macOS the first launch walks you through the Screen Recording permission and restarts Reel to apply it.
2. Press ⌥⇧R (Alt+Shift+R on Windows and Linux), or click the menu bar icon and choose Screen, Window or Region.
3. Drag a region, click a window, or press Space for the whole display, then press Return to record.
4. Press ⌥⇧R again or Stop on the floating bar. Press ⌥⇧Z while recording to mark a zoom on the pointer.
5. Trim in the processing panel, then press Return to save to `~/Movies/Reel` (Reel in your videos folder on Windows and Linux).

Change both shortcuts in Settings.

## Development

The desktop app needs Go 1.27.5 or later; run its commands from `apps/reel`.

```sh
cd apps/reel
go tool nsgo build .   # dist/Reel-<version>-macos_arm64/Reel.app
go tool nsgo test ./...
```

- Open the built `Reel.app` to record: ScreenCaptureKit lists only apps started from their bundle, so `go tool nsgo dev .` runs the interface but cannot record.
- macOS ties the Screen Recording permission to the app's signature. Set `sign.identity` in `nsgo.yaml` to an Apple Development certificate when you work on recording, or each build asks again.
- The tests that record the real screen need a display and the Screen Recording permission for your terminal: `go test -tags integration ./recorder/ ./media/`.

Reel for Chrome and the website need [Bun](https://bun.sh):

```sh
cd apps/chrome
bun install
bun run build   # dist/extension, loadable at chrome://extensions in Developer mode

cd ../website
bun install
bun run dev     # http://localhost:3000
```

Read [ARCHITECTURE.md](ARCHITECTURE.md) before changing code, and [AGENTS.md](AGENTS.md) for how changes are verified and documented.

## Sponsors

<a href="https://blacksmith.sh"><img src=".github/sponsors/blacksmith-powered-wob.png" alt="CI powered by Blacksmith" width="300"></a>

## License

Reel is licensed under [Apache-2.0](LICENSE). The Windows and Linux builds ship FFmpeg libraries under the LGPL 2.1; [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES) lists them and where their source is.
