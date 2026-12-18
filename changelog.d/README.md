# Changelog fragments

Each pull request with a user-visible change adds a kebab-case Markdown file here, such as `keep-caret-after-paste.md`, instead of editing `CHANGELOG.md`. A release rewrites `CHANGELOG.md` from these fragments and deletes them; `release.yml` refuses a tag while any remain.

```markdown
### Fixed

- Keep the caret after a paste on Linux. (#12 by @alice)
```

- Use only the Keep a Changelog headings `### Added`, `### Changed`, `### Deprecated`, `### Removed`, `### Fixed` and `### Security`.
- Write one sentence per bullet, starting with a verb, of at most 120 characters before the references, about what a user notices.
- End each bullet with its issue and pull request numbers and their authors.
- Prefix Reel for Chrome changes with `Reel for Chrome:`. The notes also reach the desktop app's update prompt, so the release's first line must make sense to a desktop user.
