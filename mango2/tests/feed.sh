#!/bin/sh
# Tests for the first-boot script of mango2-feed: a release gets OpenWrt's kernel module feed after the
# target feed; a test build (no feed of its own) is left alone; the target feed that rc2 and earlier
# turned off comes back.
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
S=$ROOT/package/mango2/mango2-feed/files/mango2-feed.defaults
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
FAIL=0
ok()   { echo "ok   $1"; }
fail() { echo "FAIL $1"; FAIL=1; }
U=https://downloads.openwrt.org/releases/25.12.6
TF=$U/targets/ramips/mt7621/packages/packages.adb
KF=$U/targets/ramips/mt7621/kmods/6.12.112-1-0123456789abcdef0123456789abcdef/packages.adb
dist() { printf '%s\n' "$TF" "$U/packages/mipsel_24kc/base/packages.adb" "$U/packages/mipsel_24kc/luci/packages.adb" > "$T/distfeeds.list"; }
run() { MANGO2_APK_REPOS=$T MANGO2_KMODS_FILE=$T/kmods sh "$S"; }
echo 6.12.112-1-0123456789abcdef0123456789abcdef > "$T/kmods"
release() { echo 'https://aimutant.github.io/openwrt-mango2/v25.12.6-mango2.1/packages.adb' > "$T/mango2.list"; }

dist; release; run
[ "$(sed -n 2p "$T/distfeeds.list")" = "$KF" ] && ok "kernel module feed right after the target feed" || fail "kmods line: $(cat "$T/distfeeds.list")"
grep -qx "$TF" "$T/distfeeds.list" && grep -qx "$U/packages/mipsel_24kc/luci/packages.adb" "$T/distfeeds.list" && ok "the other feeds stay" || fail "the other feeds stay"
run; [ "$(grep -c /kmods/ "$T/distfeeds.list")" = 1 ] && [ "$(wc -l < "$T/distfeeds.list")" = 4 ] && ok "a second run changes nothing" || fail "a second run"

# a router that had rc2 (target feed turned off)
printf '%s\n' "# $TF (kernel modules: see mango2.list)" "$U/packages/mipsel_24kc/base/packages.adb" > "$T/distfeeds.list"; release; run
grep -qx "$TF" "$T/distfeeds.list" && grep -qx "$KF" "$T/distfeeds.list" && ok "target feed of rc2 back on, kernel modules added" || fail "from rc2: $(cat "$T/distfeeds.list")"

# test build: no feed of its own, its kernel is not OpenWrt's
dist; echo '# test build: no feed of its own' > "$T/mango2.list"; run
! grep -q /kmods/ "$T/distfeeds.list" && ok "test build: no kernel module feed" || fail "test build: kmods added"

# no kmods file (should not happen): nothing changes
dist; release; rm -f "$T/kmods"; run
! grep -q /kmods/ "$T/distfeeds.list" && ok "without the kernel version nothing is added" || fail "kmods without version"
exit $FAIL
