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
L=$(mktemp); C=$(mktemp); P=$(mktemp); trap 'rm -f "$L" "$C" "$P"' EXIT
awk -v h="## $TAG" '$0 == h {f = 1; next} /^## / {f = 0} f' "$ROOT/CHANGELOG.md" > "$L"
if [ "$FINAL" = 1 ] && ! awk '/^### / {f = ($0 == "### Breaking changes"); next} f && NF {found = 1} END {exit !found}' "$L"; then
	echo "CHANGELOG.md has no \"## $TAG\" with \"### Breaking changes\" (write \"- None known.\" if there are none)" >&2
	exit 1
fi
[ "$check" = 0 ] || exit 0
REPO=${GITHUB_REPOSITORY:?set GITHUB_REPOSITORY to owner/name}
URL=https://github.com/$REPO
full() { sed "s#](\([A-Za-z][A-Za-z0-9_./-]*\.md\)#]($URL/blob/$TAG/\1#g; s#](\(package\|mango2\)/#]($URL/blob/$TAG/\1/#g; s@](\#@]($URL/blob/$TAG/README.md\#@g"; }

echo "OpenWrt for the GL.iNet GL-MG1300 (Mango 2); see the [README]($URL#readme)."
echo
echo "| File | What it is |"
echo "|---|---|"
echo "| \`mango2-openwrt-$TAG.bin\` | plain OpenWrt with the device support and nothing else |"
echo "| \`mango2-travelwrt-$TAG.bin\` | the same with [TravelWrt](https://github.com/AIMutant/travelwrt)${VER:+ $VER}: the travel-router interface, ready to use |"
echo "| \`mango2-openwrt.bin\`, \`mango2-travelwrt.bin\` | the same two images, for the online upgrade of older images, which asks for these names |"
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
	# the pull requests whose merge (or squash, or rebase) commit was built since the final release
	# before: the highest version below this one. END: the built commit (GITHUB_SHA), else the tag
	gh release list -R "$REPO" --limit 1000 --exclude-drafts --exclude-pre-releases --json tagName --jq '.[].tagName' > "$C"
	prev=$(awk -v tag="$TAG" '
		function key(t, a) { sub(/^v/, "", t); split(t, a, /[-.]/); return sprintf("k%05d%05d%05d%05d", a[1], a[2], a[3], a[5]) }
		BEGIN { new = key(tag) }
		/^v[0-9]+\.[0-9]+\.[0-9]+-[a-z0-9]+\.[0-9]+$/ && $0 != tag { k = key($0); if (k <= new && k > best) { best = k; t = $0 } }
		END { print t }' "$C")
	if [ -n "$prev" ]; then
		# each call on its own: a failed one stops the release instead of shortening the list
		gh api "repos/$REPO/compare/$prev...${END:-$TAG}?per_page=100" --paginate --jq '.commits[].sha' > "$C"
		gh pr list -R "$REPO" --state merged --limit 1000 --json number,title,mergeCommit \
			--jq '.[] | [.mergeCommit.oid, .number, .title] | @tsv' > "$P"
		echo "## Pull requests since $prev"
		echo
		awk -F '\t' 'NR == FNR {built[$1] = 1; next} $1 in built {print $2 "\t" $3}' "$C" "$P" | sort -n |
			while IFS="$(printf '\t')" read -r num title; do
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
