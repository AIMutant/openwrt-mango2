#!/bin/sh
# Tests for mango2/release-notes.sh and mango2/prune-rcs.sh with a stand-in for gh
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
FAIL=0
ok()   { echo "ok   $1"; }
fail() { echo "FAIL $1"; FAIL=1; }
has()  { printf '%s' "$1" | grep -qF -- "$2" && ok "$3" || fail "$3"; }
hasnt(){ printf '%s' "$1" | grep -qF -- "$2" && fail "$3" || ok "$3"; }

mkdir -p "$T/repo/mango2" "$T/bin"
cp "$ROOT/mango2/release-notes.sh" "$ROOT/mango2/prune-rcs.sh" "$T/repo/mango2/"
printf '## Unreleased\n\nWhat comes next.\n\n## v1.0.0-mango2.2\n\nThe summary.\n\n### Breaking changes\n\n- None.\n\n### New\n\n- a new thing\n\n## v1.0.0-mango2.1\n\n- old entry\n' > "$T/repo/CHANGELOG.md"
cat > "$T/bin/gh" <<'GH'
#!/bin/sh
case "$1 $2" in
	"release list") [ -z "${API_FAILS:-}" ] || exit 1
		case "$*" in
			*--exclude-pre-releases*) printf '%s\n' v1.0.0-mango2.1 v0.9.0-mango2.9 ;;
			*--exclude-drafts*) printf '%s\n' v1.0.0-mango2.2 v1.0.0-mango2.1 v1.0.0-mango2.1-rc1 v0.9.0-mango2.1-rc1 ;;
			*) echo "drafts not excluded" >&2; exit 1 ;;
		esac ;;
	"release delete") echo "$3" >> "$DELETED" ;;
esac
GH
chmod +x "$T/bin/gh"
run() { PATH=$T/bin:$PATH DELETED=$T/deleted GITHUB_REPOSITORY=a/b sh "$T/repo/mango2/$1.sh" "$2" "${3:-}"; }

N=$(run release-notes v1.0.0-mango2.2 25.12.7.4-r1)
[ "$(printf '%s\n' "$N" | head -1)" = "The summary." ] && ok "the summary comes first" || fail "the summary comes first"
[ "$(printf '%s\n' "$N" | grep '^## ' | tr -d '\n')" = "## Breaking changes## New" ] && ok "the parts as headings" || fail "the parts as headings"
has "$N" "- a new thing" "changelog section"
hasnt "$N" "old entry" "no other section"
has "$N" "compare/v1.0.0-mango2.1...v1.0.0-mango2.2" "changes since the final release before, not a candidate"
has "$N" "docs/03-flash.md" "installation: a link to the docs"
has "$N" "25.12.7.4-r1" "TravelWrt version"
hasnt "$N" "Release candidate" "a final release is not marked as candidate"
N=$(run release-notes v1.0.0-mango2.2-rc1)
has "$N" "Release candidate for testing" "a candidate is marked"
has "$N" "What comes next." "a candidate takes Unreleased"
has "$N" "compare/v1.0.0-mango2.1...v1.0.0-mango2.2-rc1" "a candidate: changes since the release before"
run release-notes v1.0.0-mango2.3 >/dev/null 2>&1 && fail "final without changelog is refused" || ok "final without changelog is refused"
run release-notes v1.0.0-mango2.3-rc1 >/dev/null 2>&1 && ok "a candidate only needs Unreleased" || fail "a candidate only needs Unreleased"
: > "$T/deleted"; run prune-rcs v1.0.0-mango2.2 --delete >/dev/null
[ "$(cat "$T/deleted")" = v0.9.0-mango2.1-rc1 ] && ok "only candidates older than the release before are removed" || fail "removed: $(cat "$T/deleted")"
N=$(API_FAILS=1 run release-notes v1.0.0-mango2.2 2>/dev/null) && fail "a failed GitHub call stops the release" || ok "a failed GitHub call stops the release"
printf '## v1.0.0-mango2.4\n\nText.\n\n### Breaking changes\n\n- None.\n\n### New\n\n- [k](package/x.pub) [m](mango2/y.pem) [r](README.md#crash-log) [i](../../issues/9)\n' > "$T/repo/CHANGELOG.md"
N=$(run release-notes v1.0.0-mango2.4)
has "$N" "blob/v1.0.0-mango2.4/package/x.pub" "links into package/"
has "$N" "blob/v1.0.0-mango2.4/mango2/y.pem" "links into mango2/"
has "$N" "blob/v1.0.0-mango2.4/README.md#crash-log" "links into the README"
has "$N" "https://github.com/a/b/issues/9" "links to issues"
for bad in '### Breaking changes\n\n- a\n' 'Text.\n\n### New\n\n- a\n' 'Text.\n\n### Breaking changes\n\n' 'Text.\n\n### Breaking changes\n\n- a\n\n### Fixes\n\n- a\n\n### New\n\n- a\n'; do
	printf "## v1.0.0-mango2.4\n\n$bad" > "$T/repo/CHANGELOG.md"
	run release-notes v1.0.0-mango2.4 >/dev/null 2>&1 && fail "another structure is refused: $bad" || ok "another structure is refused"
done
run release-notes v1.0.0-mango2.5-rc1 >/dev/null 2>&1 && fail "a candidate without changes is refused" || ok "a candidate without changes is refused"
# the real changelog: every release in it has the structure
grep -oE '^## v[0-9.]+-mango2\.[0-9]+$' "$ROOT/CHANGELOG.md" | cut -c4- | while read -r t; do
	sh "$ROOT/mango2/release-notes.sh" --check "$t" || echo "$t"
done > "$T/bad" 2>&1
[ ! -s "$T/bad" ] && ok "CHANGELOG.md: every release has the structure" || fail "CHANGELOG.md: $(cat "$T/bad")"
exit $FAIL
