#!/bin/sh
# Tests for the first-boot script of mango2-feed: the official target feed goes off when the image
# names a feed of its own, and stays when it does not (a test build).
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
S=$ROOT/package/mango2/mango2-feed/files/mango2-feed.defaults
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
FAIL=0
ok()   { echo "ok   $1"; }
fail() { echo "FAIL $1"; FAIL=1; }
U=https://downloads.openwrt.org/releases/25.12.6
dist() { printf '%s\n' "$U/targets/ramips/mt7621/packages/packages.adb" "$U/packages/mipsel_24kc/base/packages.adb" "$U/packages/mipsel_24kc/luci/packages.adb" > "$T/distfeeds.list"; }

dist; echo 'https://aimutant.github.io/openwrt-mango2/v25.12.6-mango2.1/packages.adb' > "$T/mango2.list"
MANGO2_APK_REPOS=$T sh "$S"
grep -q "^# $U/targets/ramips/mt7621/packages/packages.adb" "$T/distfeeds.list" && ok "official target feed off" || fail "official target feed off"
grep -q "^$U/packages/mipsel_24kc/base/packages.adb" "$T/distfeeds.list" && grep -q "^$U/packages/mipsel_24kc/luci/packages.adb" "$T/distfeeds.list" && ok "the other feeds stay" || fail "the other feeds stay"
MANGO2_APK_REPOS=$T sh "$S"; [ "$(grep -c '^# ' "$T/distfeeds.list")" = 1 ] && ok "a second run changes nothing" || fail "a second run changes nothing"

dist; echo '# test build: no feed of its own' > "$T/mango2.list"
MANGO2_APK_REPOS=$T sh "$S"
! grep -q '^#' "$T/distfeeds.list" && ok "test build: official feeds untouched" || fail "test build: official feeds untouched"
exit $FAIL
