#!/bin/sh
# The description of a release, the same structure in travelwrt and openwrt-mango2: a short summary,
# Breaking changes, New, Changes, Fixes, Known issues, and links to the installation and the full
# list of changes. An entry starts with its pull request and ends with the issues it fixes. All of it comes from the section "## TAG" of CHANGELOG.md; a release
# candidate without a section of its own takes "## Unreleased".
#
# Usage: release-notes.sh TAG [TRAVELWRT_VERSION]
# Needs gh and GITHUB_REPOSITORY. With --check TAG it only says whether the changelog is ready.
# CHANGELOG: another file to read.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
check=0; [ "${1:-}" != --check ] || { check=1; shift; }
[ $# -ge 1 ] || { echo "usage: $0 [--check] TAG [TRAVELWRT_VERSION]" >&2; exit 2; }
TAG=$1; VER=${2:-}
CHANGELOG=${CHANGELOG:-$ROOT/CHANGELOG.md}
DOCS=https://github.com/AIMutant/travelwrt/blob/main/docs
FINAL=1; case $TAG in *-rc[0-9]*) FINAL=0 ;; esac
L=$(mktemp); C=$(mktemp); trap 'rm -f "$L" "$C"' EXIT
section() { awk -v h="## $1" '$0 == h {f = 1; next} /^## / {f = 0} f' "$CHANGELOG"; }
section "$TAG" > "$L"
[ "$FINAL" = 1 ] || [ -s "$L" ] || section Unreleased > "$L"

# a short summary first, then only these parts, in this order; Breaking changes always
if [ "$FINAL" = 1 ] && ! awk '
	/^### / { h = substr($0, 5); n = index("|Breaking changes|New|Changes|Fixes|Known issues|", "|" h "|"); if (!n || n <= last) bad = 1; last = n; next }
	NF { if (!h) summary += length($0); if (h == "Breaking changes") breaking = 1 }
	END { exit !(summary && summary <= 600 && breaking && !bad) }' "$L"; then
	echo "CHANGELOG.md needs \"## $TAG\" with a summary (at most 600 characters) and the parts Breaking changes, New, Changes, Fixes, Known issues in this order (Breaking changes always, \"- None.\" if there are none; leave out other empty parts)" >&2
	exit 1
fi
if ! grep -q '[^[:space:]]' "$L"; then
	echo "CHANGELOG.md says nothing about $TAG: write what changed under \"## Unreleased\"" >&2
	exit 1
fi
[ "$check" = 0 ] || exit 0
REPO=${GITHUB_REPOSITORY:?set GITHUB_REPOSITORY to owner/name}
URL=https://github.com/$REPO

# the release before: the highest version below this one, for a final release only final ones
if [ "$FINAL" = 1 ]; then
	gh release list -R "$REPO" --limit 1000 --exclude-drafts --exclude-pre-releases --json tagName --jq '.[].tagName' > "$C"
else
	gh release list -R "$REPO" --limit 1000 --exclude-drafts --json tagName --jq '.[].tagName' > "$C"
fi
prev=$(awk -v tag="$TAG" '
	function key(t, a, n) { sub(/^v/, "", t); n = split(t, a, /[-.]/); return sprintf("k%05d%05d%05d%05d%05d", a[1], a[2], a[3], a[5], n > 5 ? substr(a[6], 3) : 99999) }
	BEGIN { new = key(tag) }
	/^v[0-9]+\.[0-9]+\.[0-9]+-[a-z0-9]+\.[0-9]+(-rc[0-9]+)?$/ && $0 != tag { k = key($0); if (k < new && k > best) { best = k; t = $0 } }
	END { print t }' "$C")

[ "$FINAL" = 1 ] || printf '**Release candidate for testing.** For everyday use take a final release.\n\n'
# the relative links of the changelog, made to work from the release page
sed -e '/./,$!d' -e 's/^### /## /' -e "s#](\([A-Za-z][A-Za-z0-9_./-]*\.md\)#]($URL/blob/$TAG/\1#g; s#](\(package\|mango2\)/#]($URL/blob/$TAG/\1/#g; s#](\.\./\.\./#]($URL/#g; s@](\#@]($URL/blob/$TAG/README.md\#@g" "$L"
printf '\n---\n\n**Installation:** [installation guide](%s/03-flash.md) · **Based on:** OpenWrt %s' "$DOCS" "${TAG%%-*}"
[ -z "$VER" ] || printf ' · **TravelWrt package:** %s' "$VER"
[ -z "$prev" ] || printf ' · **All changes:** [%s...%s](%s/compare/%s...%s)' "$prev" "$TAG" "$URL" "$prev" "$TAG"
printf '\n'
