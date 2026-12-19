# Chrome extension

Reel for Chrome (`apps/chrome`, Manifest V3, Chrome 116 and later) records the current tab, a window or the screen, and exports WebM, MP4 or GIF to `Downloads/Reel/`. A service worker holds the state machine and no media. An offscreen document is the only place that holds a MediaStream and a MediaRecorder. The Chrome behaviors this design relies on are in [Chrome platform findings](chrome-findings.md).

## Code map

| Path | Responsibility |
| --- | --- |
| `src/background` | The service worker: state machine, badge, offscreen document lifecycle |
| `src/offscreen` | Capture, audio mixing and recording into OPFS through a sync-access worker |
| `src/popup`, `src/options`, `src/editor`, `src/permission` | The toolbar popup, settings page, editor and microphone permission page |
| `src/shared` | Messages, the state mirror, settings, recordings in OPFS, naming and error kinds |
| `src/ui` | Shared controls (`kit.tsx`) and design tokens (`tokens.css`) |
| `tools` | `i18n.ts` (messages), `icons.ts`, `zip.ts` (the release zip) and `store.ts` (store images) |
| `locales`, `shared-keys.txt` | The extension's own words, and the keys it takes from `apps/reel/locales` |
| `store/listing.md` | The Chrome Web Store listing with a justification for each permission |
| `tests/unit`, `tests/e2e` | Unit tests under `bun test`; E2E tests on the packed zip in Chrome for Testing |
| `spike`, `tests/spike` | The throwaway spike of #41 that produced the findings |

## Boundaries

- The manifest asks for `offscreen`, `tabCapture`, `activeTab`, `storage`, `unlimitedStorage` and `downloads`, nothing more. `tests/unit/manifest.test.ts` and `tests/unit/store.test.ts` keep the manifest and the listing to this list.
- `desktopCapture`, host permissions, content scripts, `scripting` and `tabs` stay out: they add install warnings or a deeper store review.
- The offscreen document is the authority on a recording. The worker only mirrors its state, since Chrome stops an idle worker after 30 seconds, even mid-recording.
- The popup never waits for the worker: Start, Stop, Discard and Undo are fire and forget, and the popup reads the mirror when it opens.
- The generated messages (`src/i18n`, `public/_locales`) are not committed. A missing key, a placeholder that differs from English or invalid ICU fails the build.
- Saved file names come from `src/shared/naming.ts`, a port of desktop's `output.FileName` checked against `apps/reel/output/testdata/naming-golden.json`, which CI regenerates and diffs.

## Recording

The worker's states are idle, starting, countdown, recording, finalizing and discarded, the six seconds in which Undo can bring a recording back (`src/shared/state.ts`). It mirrors them in `chrome.storage.session` and on the toolbar badge.

- The offscreen document counts down, records and sends a tick after each chunk. A tick also restarts a stopped worker, which then asks the offscreen document for its state.
- The worker handles one event at a time, so overlapping starts make one recording and a late tick never overwrites Stop.
- The tab's or system's sound and the microphone are mixed into one track with WebAudio, playing a tab's sound back since capturing mutes it.
- MediaRecorder writes WebM one chunk a second into `recordings/<id>.webm` through a `FileSystemSyncAccessHandle` worker, beside `<id>.json`, which records the state.
- A recording whose JSON still says `recording` while none runs was cut off by a crash, and the popup offers to recover it.
- Recording starts only with 256 MiB free. Files older than a day, and discarded recordings past their Undo window, are deleted on worker startup and when the popup opens.
- The microphone is optional: without the permission a recording goes on without it and the popup says so.

## Editing and export

A kept recording opens in the editor (`editor.html?id=<id>`), which previews a blob URL of the OPFS file and reads it with Mediabunny.

- WebM and MP4 go through one Mediabunny `Conversion` with the trim, written by a `StreamTarget` to `recordings/<id>.export.<ext>`, so an export never sits whole in memory.
- WebM copies the recording's codecs. MP4 asks for H.264 and AAC and falls back to VP9 and Opus by what WebCodecs allows, and the editor shows the codecs it will use.
- A recording's frames can change size, so MP4 and GIF exports fit every frame inside the first size whole (`src/editor/fit.ts`).
- GIFs are encoded in a worker with one palette, each later frame writing only the pixels that changed. The size estimate warns past 50 MB.
- Save hands the export to `chrome.downloads.download` as `Reel/<name>`, and Chrome numbers a taken name.

## Settings and languages

`settings.v1` in `chrome.storage.local` (`src/shared/settings.ts`, normalized on every read) holds every setting. Each page listens for `storage.onChanged`, so a change applies at once.

- The pages speak the desktop app's 16 languages, by default Chrome's, matched as the desktop app matches the system's.
- The manifest's name, description and the shortcut's description come from `_locales` in Chrome's language, which no setting changes.
- `src/shared/errors.ts` tells apart a denied screen recording, a page Chrome does not let extensions record, a full disk and a missing encoder.

## Release

Reel for Chrome releases with the desktop app from one `v<version>` tag, matching `apps/chrome/package.json` and `apps/reel/nsgo.yaml`.

- `release.yml` runs `chrome.yml` on the tagged commit and attaches its tested `reel-chrome-<version>.zip` to the release beside the installers.
- The release stays the latest desktop release, whose update manifest and appcasts installed desktop copies read. `tools/assert-latest.sh` fails, and marks the newest desktop release latest again, should `releases/latest` not be a `v*` release.
- The retired `chrome-v<version>` tags stay; `chrome-v0.1.0` was published with `--latest=false`.
- The Chrome Web Store upload is manual, from the zip, `store/listing.md` and the `reel-chrome-store-<version>` images.
- The website's Chrome card links to the listing, `CHROME_STORE_URL` in `apps/website/src/i18n/index.ts`.
