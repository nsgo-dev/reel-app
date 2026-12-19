# Chrome platform findings

Before Reel for Chrome was built, the spike of #41 checked the Chrome behaviors it depends on. Code comments cite these findings by number. Each one keeps the reason a design choice in [Chrome extension](chrome-extension.md) cannot simply be changed.

## Method

- `apps/chrome/tests/spike` loads the spike extension into Playwright's Chrome for Testing (159.0.8154.6) with fake media devices and a fake audio sink. It clicks the toolbar action through CDP's `Extensions.triggerAction`.
- `chrome.yml`, run by hand with "spike", runs it headless and then headed on macOS (arm64), Windows and Linux. It uploads each platform's findings and screenshots as `spike-results-<os>`.
- `bun run spike` runs the headless part locally. Fake devices stand in for real capture; where a real screen, microphone or speaker differs, the finding says so.

## 1. Tab capture

The worker creates the offscreen document (reasons `USER_MEDIA` and `DISPLAY_MEDIA`), gets a `tabCapture.getMediaStreamId`, and the offscreen document opens it with `getUserMedia`.

- Without size constraints Chrome records a tab at the screen's size and letterboxes it. Bounds of one aspect letterbox a page of any other aspect.
- A minimum and maximum of different aspects (`tabVideoBounds`) select `ANY_WITHIN_LIMIT`: each frame is the page as drawn, in its own aspect, following resizes.
- The tab's size from `tabs.get` is the view's size, which can be larger than the page the capture takes. A MacBook tab of 1512×828 recorded with about 4% black on each side.
- The maximum cannot be far larger than the page: Chrome renders a captured page at up to twice its scale to fill it. `applyConstraints` cannot lower it later.
- Chrome lowers a tab capture's resolution under load, so frames change size either way. WebM keeps each frame's size; MP4 and GIF fit later frames inside the first.
- Capture works from `action.onClicked` and from the popup's Start, as opening the popup invokes the extension on that tab. `tabCapture` refuses a tab the extension was not invoked on.
- The offscreen AudioContext runs without a user gesture and carries the tab's sound.
- Overlapping triggers must share one in-flight `createDocument`, or the second throws "Only a single offscreen document may be created".
- The shortcut starts the same capture when pressed through the operating system. CDP's synthetic keys never reach Chrome's accelerators.

## 2. Window or screen

`getDisplayMedia` in the offscreen document, called without a user gesture, puts up Chrome's own picker over the active tab on all three platforms.

- `desktopCapture.chooseDesktopMedia` adds nothing and its install warning ("Capture content of your screen") would show, so it is not requested.
- The picker opens on the tab pane. A `displaySurface` hint of `monitor` or `window` opens it on the pane the user asked for.
- On macOS a real screen or window also needs Chrome's Screen Recording permission, which the fake picker does not exercise.

## 3. Microphone

The offscreen document cannot ask for the microphone: `getUserMedia({audio: true})` fails at once with "Permission dismissed".

- Once the extension's origin holds the permission, which the permission page's prompt stores, the offscreen document gets the microphone without asking.
- After a block it fails with "Permission denied", which only `chrome://settings/content` undoes. The popup reads `navigator.permissions` to tell the two apart.
- CDP's `Browser.grantPermissions` refuses `chrome-extension://` origins, so tests write the content setting into the profile.

## 4. OPFS

- A `FileSystemWritableFileStream` writes into a swap file that becomes the file only on `close()`. After a crash the file is empty.
- A `FileSystemSyncAccessHandle` in a dedicated worker, flushing each 1-second chunk in place, leaves a readable file with every chunk after a crash. Recording uses it.
- The chain of writes must never reject: one failure would skip every later chunk while the recording appears to go on. The first error is kept for `stop()`.
- Without `unlimitedStorage`, `navigator.storage.estimate()` reports usage plus 10 GiB whatever the disk, and storage may be evicted. With it, the quota is the real free space and never evicted.
- `unlimitedStorage` has no install warning.

## 5. Encoders

MediaRecorder writes `video/webm;codecs=vp9,opus` everywhere, and Mediabunny reads, trims and converts it in one pass. What WebCodecs offers for 1080p30 and 48 kHz stereo in Chrome for Testing:

| | macOS | Windows | Linux |
| --- | --- | --- | --- |
| H.264 (avc) | yes, hardware | yes, software | yes, software |
| HEVC | yes, hardware | no | no |
| VP9, VP8, AV1 | yes, software | yes, software | yes, software |
| AAC | yes | yes | no |
| Opus | yes | yes | yes |
| MP4 export picks | avc + aac | avc + aac | avc + opus |

A fragmented MP4 recording would gain nothing over WebM, since every export re-muxes anyway.

GIF timing and memory for 15 s of a screen-like source, in a worker:

| Source → GIF | macOS (M-series laptop) | Windows runner | Linux runner | Size |
| --- | --- | --- | --- | --- |
| 1280×720 → 15 fps, 50% | 1.7 s, 127 MB | 1.5 s, 77 MB | 3.0 s, 65 MB | 0.6–0.9 MB |
| 1920×1080 → 15 fps, 50% | 2.6 s, 123 MB | 3.4 s, 115 MB | 4.9 s, 84 MB | 1.2–1.7 MB |
| 1920×1080 → 24 fps, 100% | 9.1 s, 198 MB | 9.9 s, 296 MB | 15.5 s, 417 MB | 5.2–6.8 MB |

- gifenc's `writeFrame` has no frame offset, so unchanged pixels become transparent over the previous frame (dispose 1).
- GIF delays are whole centiseconds, so each delay comes from rounded cumulative timestamps; otherwise 15 s at 15 fps plays as 15.75 s.
- Memory grows linearly with length, so the size estimate before export matters more than the time.

## 6. Shortcut and install warnings

- `Alt+Shift+E` as `suggested_key` is bound on install on all three platforms, and clashes with none of Chrome's own accelerators.
- `Alt+Shift+R` is out twice: desktop Reel's global shortcut, and Chrome's reading mode on Windows and Linux.
- On a US layout ⌥⇧E types "´" in macOS text fields, which the shortcut takes over while it is bound.
- The install dialog for the permissions lists exactly two warnings: "Read and change all your data on all websites" (from `tabCapture`) and "Manage your downloads".
