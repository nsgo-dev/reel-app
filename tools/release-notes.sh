#!/bin/bash
# Prints the section of CHANGELOG.md for version, such as 0.1.0, without its heading: the release's notes. The section's heading is "## [<version>]" or "## <version>", optionally followed by " - <date>". Fails when the section is missing or empty, so a release never goes out without notes.
set -euo pipefail

version=${1:?usage: tools/release-notes.sh <version>}
root=$(cd "$(dirname "$0")/.." && pwd)
changelog=${CHANGELOG:-$root/CHANGELOG.md}
notes=$(awk -v plain="## $version" -v bracketed="## [$version]" '
	$0 == plain || $0 == bracketed || index($0, plain " ") == 1 || index($0, bracketed " ") == 1 { found = 1; next }
	found && /^## / { exit }
	found { print }
' "$changelog" | sed -e '/./,$!d')
if ! grep -q '[^[:space:]]' <<<"$notes"; then
	echo "CHANGELOG.md has no notes for $version under \"## [$version]\"" >&2
	exit 1
fi
printf '%s\n' "$notes"
