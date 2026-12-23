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
printf '## What differs from OpenWrt\n\n| Commit | What |\n|---|---|\n| thing | [Crash log](#crash-log) |\n\n## Next\n' > "$T/repo/README.md"
printf '## v1.0.0-mango2.2\n\n### New\n\n- a new thing\n\n### Breaking changes\n\n- None known.\n\n## v1.0.0-mango2.1\n\n- old entry\n' > "$T/repo/CHANGELOG.md"
cat > "$T/bin/gh" <<'GH'
#!/bin/sh
case "$1 $2" in
	"release list")
		case "$*" in
			*publishedAt*) echo '[{"tagName":"v1.0.0-mango2.1","publishedAt":"2026-01-01","isPrerelease":false,"isDraft":false},{"tagName":"v1.0.0-mango2.2-rc1","publishedAt":"2026-01-05","isPrerelease":true,"isDraft":false}]' ;;
			*) printf '%s\n' v1.0.0-mango2.2 v1.0.0-mango2.1 v1.0.0-mango2.1-rc1 v0.9.0-mango2.1-rc1 ;;
		esac ;;
	"api "*) printf '9\tafter\n'; echo "$2" > "$ASKED" ;;
	"release delete") echo "$3" >> "$DELETED" ;;
esac
GH
chmod +x "$T/bin/gh"
run() { PATH=$T/bin:$PATH DELETED=$T/deleted ASKED=$T/asked GITHUB_REPOSITORY=a/b sh "$T/repo/mango2/$1.sh" "$2" "${3:-}"; }

N=$(run release-notes v1.0.0-mango2.2 25.12.7.4-r1)
has "$N" "- [#9](https://github.com/a/b/pull/9): after" "pull request as number and description"
grep -q 'compare/v1.0.0-mango2.1...v1.0.0-mango2.2' "$T/asked" && ok "commits since the final release before" || fail "commits since the final release before"
[ "$(printf '%s\n' "$N" | grep -c '^- None known.')" = 1 ] && ok "breaking changes listed once" || fail "breaking changes listed once"
has "$N" "## Pull requests since v1.0.0-mango2.1" "candidates do not count as release before"
has "$N" "- None known." "breaking changes, also when none are known"
has "$N" "- a new thing" "changelog section"
hasnt "$N" "old entry" "no other section"
has "$N" "blob/v1.0.0-mango2.2/README.md#crash-log" "features with full links"
has "$N" "25.12.7.4-r1" "TravelWrt version"
run release-notes v1.0.0-mango2.3 >/dev/null 2>&1 && fail "final without changelog is refused" || ok "final without changelog is refused"
run release-notes v1.0.0-mango2.3-rc1 >/dev/null 2>&1 && ok "a candidate needs none" || fail "a candidate needs none"
: > "$T/deleted"; run prune-rcs v1.0.0-mango2.2 --delete >/dev/null
[ "$(cat "$T/deleted")" = v0.9.0-mango2.1-rc1 ] && ok "only candidates older than the release before are removed" || fail "removed: $(cat "$T/deleted")"
exit $FAIL
