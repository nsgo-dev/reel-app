<h1 align="center">Reel</h1>

<p align="center">
  <a href="../../README.md">English</a> |
  <strong>简体中文</strong>
</p>

<p align="center">
  <a href="https://github.com/nsgo-dev/reel-app/releases/latest"><img alt="版本" src="https://img.shields.io/github/v/release/nsgo-dev/reel-app"></a>
  <a href="../../LICENSE"><img alt="许可证" src="https://img.shields.io/badge/license-Apache--2.0-blue"></a>
</p>

<p align="center">
  <a href="https://nsgo.dev"><img alt="官网" src="https://img.shields.io/badge/%E5%AE%98%E7%BD%91-nsgo.dev-0969da"></a>
  <a href="https://nsgo.dev/sponsors/"><img alt="赞助" src="https://img.shields.io/badge/%E8%B5%9E%E5%8A%A9-nsgo.dev-ea4aaa?logo=githubsponsors&logoColor=white"></a>
</p>

<p align="center">
  用 <a href="https://github.com/nsgo-dev/nsgo">NSGo</a> 写的轻量录屏工具：选一块区域、一个窗口或整个屏幕，录制、裁剪，存成 MP4 或 GIF。官网：<a href="https://reel.nsgo.dev/zh/">reel.nsgo.dev</a>。
</p>

<p align="center">
  <img src="../../apps/website/public/shots/tray-panel-default.png" alt="Reel 菜单栏面板" width="260">
  <img src="../../apps/website/public/shots/hud-bar-bottom.png" alt="Reel 录制控制条" width="520">
</p>

<p align="center">
  <img src="../../apps/website/public/shots/editor-default.png" alt="Reel 裁剪和导出面板" width="720">
</p>

## 功能

- 录制一块区域、整块显示器或单个窗口，存成 MP4（H.264，支持时也可选 HEVC），30 或 60 fps。
- 从菜单栏或全局快捷键开始录制，最近三次录制随手可取。
- 录制时用浮动控制条停止、重新开始或丢弃，丢弃可以撤销。
- 裁剪录制结果，再存成 MP4，或者按你选的帧率和尺寸存成 GIF。
- 在点击的地方自动放大，录制时用快捷键标记放大，并在缩放轨道上调整。
- 支持 16 种语言，默认跟随系统，也可以在设置里选择。
- 用 Reel for Chrome 在 Chrome 里录制当前标签页、一个窗口或整个屏幕，存成 WebM、MP4 或 GIF。

## 安装

从[最新发布](https://github.com/nsgo-dev/reel-app/releases/latest)下载 Reel。安装后会自动更新。

| 平台 | 安装包 | 要求 |
| --- | --- | --- |
| macOS | 磁盘映像 | macOS 15 或更新版本，Apple 芯片 |
| Windows | 安装程序 | Windows 10 2004 或更新版本，x64 |
| Linux | `.deb`、Arch 软件包或 AppImage | x64；预览需要 GStreamer 的 H.264 解码器（`gst-libav`） |

- Linux 上 Reel 自己的窗口会被录进去，所以录制时不显示控制条，请从托盘图标或快捷键停止。Wayland 下由系统的选择器选择屏幕或窗口。
- 点击和放大标记在 macOS 和 Windows 上录制。Linux 上可以手动添加放大。
- 从 [Chrome 应用商店](https://chromewebstore.google.com/detail/reel-screen-recorder/lmdomjmfmkecgolgeiolpohelcffkaam)安装 Reel for Chrome（Chrome 116 或更新版本）。它的[隐私政策](https://reel.nsgo.dev/zh/privacy/)写明了它保存什么：没有任何数据离开你的电脑。

## 快速开始

1. 打开 Reel。macOS 上第一次启动会引导你开启屏幕录制权限，并重启 Reel 让权限生效。
2. 按 ⌥⇧R（Windows 和 Linux 上是 Alt+Shift+R），或者点菜单栏图标，选择屏幕、窗口或区域。
3. 拖出一块区域、点一个窗口，或者按空格选整块显示器，然后按 Return 开始录制。
4. 再按 ⌥⇧R 或点浮动控制条上的停止。录制时按 ⌥⇧Z 在指针处标记一次放大。
5. 在处理面板里裁剪，按 Return 存到 `~/Movies/Reel`（Windows 和 Linux 上是视频文件夹里的 Reel）。

两个快捷键都可以在设置里修改。

## 开发

桌面版需要 Go 1.27.5 或更新版本，命令都在 `apps/reel` 里运行。

```sh
cd apps/reel
go tool nsgo build .   # dist/Reel-<version>-macos_arm64/Reel.app
go tool nsgo test ./...
```

- 要录制就打开构建出来的 `Reel.app`：ScreenCaptureKit 只列出从应用包启动的应用，所以 `go tool nsgo dev .` 能运行界面，但录不了屏。
- macOS 按应用的签名记屏幕录制权限。开发录制功能时，请在 `nsgo.yaml` 里把 `sign.identity` 设成 Apple Development 证书，否则每次构建都要重新授权。
- 录制真实屏幕的测试需要显示器，终端也要有屏幕录制权限：`go test -tags integration ./recorder/ ./media/`。

Reel for Chrome 和官网需要 [Bun](https://bun.sh)：

```sh
cd apps/chrome
bun install
bun run build   # dist/extension, loadable at chrome://extensions in Developer mode

cd ../website
bun install
bun run dev     # http://localhost:3000
```

修改代码前请先读 [ARCHITECTURE.md](../../ARCHITECTURE.md)，改动如何验证和写文档见 [AGENTS.md](../../AGENTS.md)。

## 赞助

<a href="https://blacksmith.sh"><img src="../../.github/sponsors/blacksmith-powered-wob.png" alt="CI powered by Blacksmith" width="300"></a>

## 许可证

Reel 以 [Apache-2.0](../../LICENSE) 许可证发布。Windows 和 Linux 版附带 LGPL 2.1 授权的 FFmpeg 库；[THIRD_PARTY_NOTICES](../../THIRD_PARTY_NOTICES) 列出了它们及其源码位置。
