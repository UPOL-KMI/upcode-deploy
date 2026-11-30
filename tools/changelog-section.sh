#!/usr/bin/env bash
# Prints the body of one version's section of CHANGELOG.md, for release notes.
#
# Usage:  tools/changelog-section.sh 1.2.0      # or `Unreleased`
#
# Exits 1 when the section is missing or empty -- the Release workflow relies on that to refuse a
# tag whose changes were never written down.
set -euo pipefail

VERSION="${1:?usage: $0 <version|Unreleased>}"
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Command substitution drops the trailing blank lines; the awk drops the leading ones.
SECTION="$(awk -v want="[$VERSION]" '
    /^## \[/ { printing = (index($0, "## " want) == 1); started = 0; next }
    printing && !started && /^[[:space:]]*$/ { next }
    printing { started = 1; print }
' CHANGELOG.md)"

if [ -z "$SECTION" ]; then
    echo "CHANGELOG.md has no entries under ## [$VERSION]" >&2
    exit 1
fi
printf '%s\n' "$SECTION"
