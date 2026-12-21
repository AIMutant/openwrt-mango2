#!/bin/sh
# mango2/travelwrt.sh: which TravelWrt release goes into the image, and its feed. The image itself
# needs a full build (the ImageBuilder) and is checked there (the manifest).
D=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
FAIL=0
ok()   { echo "ok   $1"; }
fail() { echo "FAIL $1"; FAIL=1; }
run()  { env GIT_TERMINAL_PROMPT=0 TRAVELWRT_REPO=AIMutant/none-such WORK="$T/w" OUT="$T/out" sh "$D/travelwrt.sh" > "$T/log" 2>&1; }
touch "$T/ib.tar.zst"

IB=$T/missing run && fail "no ImageBuilder: refused" || { grep -q "no ImageBuilder" "$T/log" && ok "no ImageBuilder: refused" || fail "no ImageBuilder: message"; }
IB=$T/ib.tar.zst TRAVELWRT_REF=main MANGO2_VERSION=v25.12.7-mango2.2 run && fail "a branch: refused" || { grep -q "no release tag" "$T/log" && ok "a branch: refused" || fail "a branch: message"; }
IB=$T/ib.tar.zst TRAVELWRT_REF=v25.12.7-mg1300.1-rc5 MANGO2_VERSION=v25.12.7-mango2.2 run && fail "release candidate in a release: refused" || { grep -q "is a release candidate" "$T/log" && ok "release candidate in a release: refused" || fail "release candidate: message"; }
IB=$T/ib.tar.zst TRAVELWRT_REF=v25.12.7-mg1300.1-rc5 MANGO2_VERSION=v25.12.7-mango2.2-rc1 run
grep -q "^TravelWrt v25.12.7-mg1300.1-rc5 (25.12.7.1_rc5) from https://aimutant.github.io/travelwrt/25.12-rc$" "$T/log" && ok "release candidate: its version, the -rc feed" || fail "rc: $(head -n 1 "$T/log")"
IB=$T/ib.tar.zst TRAVELWRT_REF=v25.12.7-mg1300.2 MANGO2_VERSION=v25.12.7-mango2.2 run
grep -q "^TravelWrt v25.12.7-mg1300.2 (25.12.7.2) from https://aimutant.github.io/travelwrt/25.12$" "$T/log" && ok "release: its version, the feed of the series" || fail "release: $(head -n 1 "$T/log")"
grep -q 'path: |' "$D/../.github/workflows/build.yml" && grep -q 'rel/mango2-openwrt.bin\|"$rel/mango2-openwrt.bin"' "$D/../.github/workflows/build.yml" && ok "workflow: the release gets mango2-openwrt.bin" || fail "workflow: release files"
grep -q '^IMAGE_ASSET_NAME="mango2-openwrt.bin"' "$D/../package/mango2/mango2-release/files/etc/gl-upgrade.conf" && ok "online upgrade: looks for mango2-openwrt.bin" || fail "online upgrade: asset name"
exit $FAIL
