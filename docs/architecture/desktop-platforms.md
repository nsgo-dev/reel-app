# Desktop platforms

Reel's desktop app records on macOS, Windows and Linux. Each platform has its own capture backend behind the `recorder` interfaces, and the views adapt to what that backend can do rather than to the operating system.

## Backends

| Platform | Capture | Encoding and media | Pointer monitor |
| --- | --- | --- | --- |
| macOS 15+ (arm64) | ScreenCaptureKit's `SCRecordingOutput` | AVFoundation | NSEvent global monitor |
| Windows 10 2004+ (x64) | Windows.Graphics.Capture | FFmpeg (`internal/ffsink`) | Low-level mouse hook |
| Linux (x64) | ScreenCast portal and PipeWire, or MIT-SHM and XComposite on X11 without the portal | FFmpeg (`internal/ffsink`) | XInput 2 on X11, none under Wayland |

- macOS 15 is the floor because `SCRecordingOutput` needs it. The recording's t=0 comes from `recordingOutputDidStartRecording:` so the pointer sidecar lines up with the movie.
- Windows and Linux hand frames to the registered `recorder.Encoder`. `Codecs` lists what FFmpeg can encode there and is empty when no encoder opens, which the UI tells the user before a selection starts.
- The Linux recorder writes no pointer sidecar yet (`Caps.Input` is false), so clicks and zoom marks are recorded only on macOS and Windows.
- NSGo Media has no arm64 FFmpeg for Windows or Linux, so those targets are x64 only.

## Capabilities in the views

The views read `Controller.Caps` and NSGo's window properties, never `GOOS`:

| Signal | Effect |
| --- | --- |
| `Caps.PickDisplay`, `Caps.PickWindow` | The system's picker chooses the target; recording starts at once without the overlay or a countdown, and `ErrPickerCancelled` returns to idle silently |
| `Caps.Still` | A region is dragged on a frozen frame (`recorder.StillGrabber`) shown full screen |
| `Caps.ExcludesSelf` false | The HUD and toasts stay away while recording, and a whole display gets no frame |
| `Caps.ShowClicks` false | Highlight clicks is greyed out |
| No window listing or picking | No window target (`Controller.CanChoose`) |
| Overlay panel not `desktop.Transparent` | The overlay outlines the choice without dimming the screen, as on X11 without a compositor |

- Every window and panel opens with `ExcludeFromCapture`, and shortcuts are written by `core.KeyLabel` for the platform.
- The onboarding leaves out the Screen Recording step where the permission is `core.PermissionNotGated`.
- The tray takes Reel's view on macOS and Windows and a PNG on Linux, whose StatusNotifierItem shows no view. Outside macOS its tooltip carries what the title would.
- NSGo answers `desktop.CanPlaceWindows` only in a window's scope, never the app's. The views therefore cannot know in advance that overlay panels will fail, and rely on `Caps.Still` instead.

## Wayland and the portal

Under Wayland the portal's picker may cast another display than the one Reel asked for. `Still` names the display its frame shows, matched by the stream's position and size (`portalmsg.MatchDisplay`), and the region picker opens over that one. A grant that restored the wrong display is forgotten, and a region recording whose stream is another display fails with a message instead of recording the wrong screen.

## Threads

- The Controller and the views run on NSGo's graph goroutine. Starting and stopping a recording, trimming, encoding and saving run on goroutines that report back with `core.Scope.Post`, which any goroutine may call.
- ScreenCaptureKit and AVFoundation call back on their own dispatch queues. Those callbacks only signal Go channels or `Post`.
- Objective-C calls made off the main thread are wrapped in `apple.WithAutoreleasePool`, and blocks come from `apple.NewBlock`, never purego's `objc.NewBlock`.
- `Scope.Post` does not run on the main thread, even on macOS, so Reel's own AppKit calls go through `apple.OnMain`.

## Failures while recording

A recording that ends by itself because something failed (an unplugged display, a closed window, a full disk, an encoder error) is finished and opened in the processing panel with a notice. It is deleted only when no frame reached it or the file does not play. An encoder error ends the recording at once rather than dropping every later frame while the timer runs on.

## Updates

Installed copies update through NSGo's built-in updater, which reads the signed `nsgo-update.yaml` of the latest release.

- `release.yml` builds each platform on its own runner, so its `manifest` job merges the rows' manifests with `nsgo sign updates` and checks the release with `nsgo publish preflight updates`.
- Releases keep writing the Sparkle appcasts (`updates.legacy_appcasts`) that copies of Reel 0.2.1 and earlier update through.
- On macOS, `updates_darwin.go` hands the updater Go's HTTP client, as NSGo v0.7.0 installs no transport for reading the manifest in an app without images or audio ([nsgo#4971](https://github.com/nsgo-dev/nsgo/issues/4971)). Go's client follows the proxy environment variables, not the system's proxy settings.

## Windows and Linux releases

Those builds ship FFmpeg's libraries from nsgo-media, which `nsgo build` puts beside the executable with their notices, shown in Settings › About › Acknowledgements.

- The LGPL 2.1 asks for their source where the app is downloaded, so every release with a Windows or Linux build attaches the source files of the nsgo-media FFmpeg release it used. A link to nsgo-media is not enough.
- `tools/ffmpeg.sh` finds that release in the pinned nsgo-media's `nsgo-natives.yaml`. CI's FFmpeg tests download the libraries from the same release, so no workflow names a version of its own.
- [THIRD_PARTY_NOTICES](../../THIRD_PARTY_NOTICES) says what ships under which license. Reel's license allows replacing the libraries and reverse engineering to debug that, and Reel uses no FFmpeg trademark.
- Codec patents are Reel's own to settle, including OpenH264's, which nsgo-media builds from source and so outside Cisco's binary license.
