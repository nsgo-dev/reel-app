# Reel

Reel is a lightweight screen recorder built with NSGo, with Reel for Chrome and a website beside it. Read [ARCHITECTURE.md](ARCHITECTURE.md) before changing code, then the subject you touch.

## Principles

- Keep each app under `apps/` and run its commands there: `apps/reel` (Go and NSGo), `apps/chrome` and `apps/website` (Bun).
- Build web front ends with the TanStack stack, never Astro.
- macOS comes first. Keep platform code behind Go interfaces and build tags so platforms are added without touching the UI.
- Use NSGo's `ui` components, and put every user-visible word in `apps/reel/locales/`, Reel for Chrome's `locales/` or the website's `src/i18n/`.
- In Reel for Chrome, list a word the desktop app already has in `shared-keys.txt` instead of copying it, and keep `src/ui/tokens.css` matching `apps/reel/ui/theme.go`.
- Keep the extension's manifest permissions to the list [Chrome extension](docs/architecture/chrome-extension.md#boundaries) settles, and `store/listing.md` in step.
- Keep the website's copy true to what Reel does today, marking planned work as coming soon.
- Report problems in NSGo to [nsgo-dev/nsgo](https://github.com/nsgo-dev/nsgo/issues), and link the issue from any workaround here.

## Working with the user

- Reel for Chrome releases with the desktop app from one `v<version>` tag, so a release bumps `apps/chrome/package.json` with `apps/reel/nsgo.yaml`.
- Never tag a release or upload to the Chrome Web Store from an agent session.

## Verification

- `apps/reel`: `go vet ./...`, `GOOS=windows go vet ./...`, `GOOS=linux go vet ./...` and `go tool nsgo test ./...`. CI runs them on macOS, Windows and Linux, so a test that holds on one platform needs a build tag or skip.
- A green headless run does not prove native behavior. On a Mac whose terminal has Screen Recording permission, run `go test -tags integration ./recorder/ ./media/ ./internal/objcx/`, and review UI changes in a real window.
- `apps/chrome`: `bun run typecheck`, `bun run test`, `bun run build`, `bun run zip` and `bun run e2e` (needs `bunx playwright install chromium`).
- `apps/website`: `bun run typecheck` and `bun run build`; check layout at 1440 and 390 pixels wide.
- A change to the release wiring or `tools/` also runs `tools/test.sh` and `shellcheck tools/*.sh` from the repository root.

## Documentation

- Update a document only when a fact its reader needs changes, and repair what you touch instead of appending to it.
- Write only what code and comments cannot show: purpose, boundaries and reasons, not names, fields, defaults or step-by-step behavior.
- Keep each document within its budget: 16 KiB for READMEs and subjects, 12 KiB for ARCHITECTURE.md, 4 KiB for this file.
- Record user-visible changes as fragments in [changelog.d/](changelog.d/README.md), never directly in `CHANGELOG.md`, which a release rewrites from them.
- Track planned work in GitHub Issues, not roadmap files.
- Keep `README.md` and [docs/readme/README.zh-CN.md](docs/readme/README.zh-CN.md) equivalent; everything else, including code comments, is English.
