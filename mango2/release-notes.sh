#!/bin/sh
# The description of a release: what the two images are, and for a final release the features
# (README), the changes and breaking changes (CHANGELOG.md, "### Breaking changes" also when none
# are known) and every pull request since the final release before, as "#N: title".
#
# Usage: release-notes.sh TAG [TRAVELWRT_VERSION]
# Needs gh and GITHUB_REPOSITORY. With --check TAG it only says whether the changelog is ready.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
check=0; [ "${1:-}" != --check ] || { check=1; shift; }
[ $# -ge 1 ] || { echo "usage: $0 [--check] TAG [TRAVELWRT_VERSION]" >&2; exit 2; }
TAG=$1; VER=${2:-}
FINAL=1; case $TAG in *-rc[0-9]*) FINAL=0 ;; esac
L=$(mktemp); trap 'rm -f "$L"' EXIT
awk -v h="## $TAG" '$0 == h {f = 1; next} /^## / {f = 0} f' "$ROOT/CHANGELOG.md" > "$L"
if [ "$FINAL" = 1 ] && ! grep -q '^### Breaking changes' "$L"; then
	echo "CHANGELOG.md has no \"## $TAG\" with \"### Breaking changes\" (write \"- None known.\" if there are none)" >&2
	exit 1
fi
[ "$check" = 0 ] || exit 0
REPO=${GITHUB_REPOSITORY:?set GITHUB_REPOSITORY to owner/name}
URL=https://github.com/$REPO
full() { sed "s|](\([A-Za-z][A-Za-z0-9_./-]*\.md\)|]($URL/blob/$TAG/\1|g; s|](\(package\|mango2\)/|]($URL/blob/$TAG/\1/|g; s|](#|]($URL/blob/$TAG/README.md#|g"; }

echo "OpenWrt for the GL.iNet GL-MG1300 (Mango 2); see the [README]($URL#readme)."
echo
echo "| File | What it is |"
echo "|---|---|"
echo "| \`mango2-openwrt.bin\` | plain OpenWrt with the device support and nothing else |"
echo "| \`mango2-travelwrt.bin\` | the same with [TravelWrt](https://github.com/AIMutant/travelwrt)${VER:+ $VER}: the travel-router interface, ready to use |"
echo
if [ "$FINAL" = 1 ]; then
	echo "## Features"
	echo
	echo "What the images add to OpenWrt:"
	echo
	awk '/^## What differs from OpenWrt/ {f = 1; next} /^## / {f = 0} f && /^\|/' "$ROOT/README.md" | full
	echo
	echo "The travel-router functions of \`mango2-travelwrt.bin\`: [TravelWrt's features](https://github.com/AIMutant/travelwrt#features)."
	echo
	echo "## Breaking changes"
	awk '/^### / {f = ($0 == "### Breaking changes"); next} f' "$L" | full
	echo
	echo "## Changes in this release"
	awk '/^### / {seen = 1; f = ($0 != "### Breaking changes"); if (f) {sub(/^### /, ""); print "**" $0 "**"}; next} f || !seen' "$L" | full
	echo
	# the pull requests in the commits that were built, since the final release before. END: the
	# built commit (GITHUB_SHA) for a new release, else the tag
	prev=$(gh release list -R "$REPO" --limit 1000 --json tagName,publishedAt,isPrerelease,isDraft | jq -r --arg tag "$TAG" '
		([.[] | select(.tagName == $tag and (.isDraft | not)) | .publishedAt][0] // "9999") as $now
		| [.[] | select(.tagName != $tag and (.isPrerelease | not) and (.isDraft | not) and .publishedAt < $now)] | max_by(.publishedAt) | .tagName // empty')
	if [ -n "$prev" ]; then
		echo "## Pull requests since $prev"
		echo
		gh api "repos/$REPO/compare/$prev...${END:-$TAG}?per_page=100" --paginate \
			--jq '.commits[].commit.message | select(test("^Merge pull request #[0-9]+ from '"${REPO%/*}"'/")) | split("\n") | [(.[0] | capture("#(?<n>[0-9]+)").n), ([.[1:][] | select(. != "")][0] // .[0])] | @tsv' |
			sort -n | while IFS="$(printf '\t')" read -r num title; do
				echo "- [#$num]($URL/pull/$num): $title"
			done
		echo
		echo "[Full diff]($URL/compare/$prev...$TAG)"
		echo
	fi
fi
echo "Check the file before you flash it:"
echo
echo '```'
echo "sha256sum -c sha256sums --ignore-missing"
echo '```'
echo
echo "\`sha256sums.sig\` is signed with the key in \`package/mango2/mango2-release/files/etc/gl-upgrade.d/mango2.pub\`."
