# Reel architecture

Reel is three apps in one repository: the desktop recorder in `apps/reel` (Go and NSGo), Reel for Chrome in `apps/chrome` (a Manifest V3 extension) and the website in `apps/website` (TanStack Start). They share a version, a release tag, the 16 languages and the design tokens, but no code or dependency graph.

## Code map

| Path | Responsibility |
| --- | --- |
| `apps/reel` | The desktop app, a Go module with its `nsgo.yaml`; the NSGo command line is its `tool`, run as `go tool nsgo` |
| `apps/reel/ui` | The `Controller` state machine (`state.go`), the design (`theme.go`, `kit.go`, `brand.go`) and one file per view |
| `apps/reel/locales` | The message catalog: `en.yaml` plus one translation per language, compiled by `nsgo i18n` into `catalog_gen.go` |
| `apps/reel/recorder` | Capture interfaces, the `Caps` each platform reports, and one backend per platform behind build tags |
| `apps/reel/input` | The pointer sidecar (`rec-<ns>.input.json`) and the system-wide pointer monitor per platform |
| `apps/reel/zoom` | Auto-zoom as pure functions: planning segments from clicks and marks, and the `Camera` the preview and exports share |
| `apps/reel/media` | Probe, trim, render and frame decoding: AVFoundation on macOS, FFmpeg on Windows and Linux |
| `apps/reel/gif` | Pure Go GIF export (`gif/export`) and a parallel streaming GIF writer forked from `image/gif` (`gif/enc`) |
| `apps/reel/output`, `settings` | File naming, save folder and clipboard; preferences stored under the key `settings.v1` |
| `apps/reel/internal` | Platform plumbing: `objcx` (macOS), `ffsink` (FFmpeg encoder), and pure Go parts of the Linux capture (`spa`, `portalmsg`, `x11`) |
| `apps/reel/fakes` | Deterministic recorder, media and output implementations for tests |
| `apps/chrome` | Reel for Chrome; see [Chrome extension](docs/architecture/chrome-extension.md) |
| `apps/website` | The site at reel.nsgo.dev, prerendered to static HTML, one typed dictionary per language in `src/i18n/` |
| `tools` | Release scripts (`release-notes.sh`, `publish-release.sh`, `assert-latest.sh`, `ffmpeg.sh`) and their tests (`test.sh`) |
| `.github/workflows` | `ci.yml`, `chrome.yml`, `website.yml` and `release.yml`, which calls the first two on the tagged commit |

## Boundaries

- The UI depends only on interfaces. `app.go` passes the platform's implementations in `ui.Deps`, and tests pass `fakes`.
- Views choose their flow by what the recorder reports (`recorder.Caps`) and what NSGo says of their window, never by `GOOS`.
- Views never call each other. `app.go` fills `Controller.Views` with the functions that open and close each view, so every view compiles and tests alone.
- Platform code sits behind build tags. Every package vets and tests on every `GOOS`; platforms without a backend return `errors.ErrUnsupported`.
- Every user-visible word comes from `locales`. `ui/strings_test.go` fails on a literal written in a view.
- Reel for Chrome's colors are `apps/reel/ui/theme.go`'s under the same names, and its shared words come from `apps/reel/locales`; tests check both.
- Each app owns its own module or package, so apps never share a dependency graph.

## Core flows

**Recording.** The tray, the shortcut or the quick panel starts a selection. The `Controller` moves from idle through selecting, countdown, starting and recording to stopping. The recorder writes an MP4 into the app's cache, and where `Caps.Input` holds, a pointer sidecar beside it.

**Editing and export.** Stopping opens the processing panel on the recording. An export without a zoom in range is a passthrough trim. With one, the Controller builds a `zoom.Camera` over the sidecar and re-encodes through `Media.Render`, or hands the camera to the GIF encoder as its view.

**Threads.** The Controller and the views run on NSGo's graph goroutine. Blocking work runs on goroutines that hand results back with `core.Scope.Post`. Capture callbacks arrive on their own queues and only signal channels or `Post`; the few AppKit calls Reel makes itself go through `apple.OnMain`. See [Desktop platforms](docs/architecture/desktop-platforms.md#threads).

**Release.** A `v<version>` tag must match `apps/reel/nsgo.yaml` and `apps/chrome/package.json`. `release.yml` runs CI and the extension's checks on the tagged commit, builds and signs the installers, and publishes them with Reel for Chrome's zip only when every job passes. Installed copies update themselves from the latest release: NSGo's built-in updater reads its signed `nsgo-update.yaml`, which the `manifest` job merges from the build rows, and copies of Reel 0.2.1 and earlier read the legacy Sparkle appcasts beside it.

## Data and state

| Data | Where | Written by |
| --- | --- | --- |
| Recordings in progress and unsaved | The app's cache; files older than 24 hours (`output.StaleAge`) are deleted at launch | `recorder`, `output` |
| Saved recordings | `Reel` in the user's movies or videos folder (`output.DefaultDir`), or a folder the user chooses | `output` |
| Preferences | NSGo storage under `settings.v1`; missing fields keep their defaults | `settings` |
| Portal restore tokens (Linux) | `Reel/portal.json` in the user config directory | `internal/portalmsg` |
| Release notes | `CHANGELOG.md`'s section for the version, which also goes into the update manifest and appcasts | Maintainers, from `changelog.d/` |

## Verification

- `app_test.go` drives the whole app headless over `fakes` and the real GIF exporter; view tests run on nsgotest's fake displays and skip under `-target`.
- `ui/layout_test.go` (macOS) lays out every view in every language and fails on clipped text; `REEL_LAYOUT_LANGS=en-XA` runs the pseudo locale.
- The screenshot tests (`Test*Shot`) show the language `REEL_TEST_LANG` names under `nsgo test -target macos`.
- Tests tagged `integration` record the real screen and need a display and the Screen Recording permission; `recorder/pipeline_integration_test.go` runs region recording through trim to GIF.
- CI records a second of an Xvfb screen through the real FFmpeg encoder and runs the FFmpeg tests on Windows and Linux.
- Native behavior, such as the overlay over real displays, still needs review in a real window.

## Subjects

| Document | When to read |
| --- | --- |
| [Desktop platforms](docs/architecture/desktop-platforms.md) | Changing capture, encoding, platform flows, threads, updates or the Windows and Linux releases |
| [Chrome extension](docs/architecture/chrome-extension.md) | Changing Reel for Chrome's recording, editor, settings, permissions or release |
| [Chrome platform findings](docs/architecture/chrome-findings.md) | Relying on a Chrome behavior the extension's design depends on |
