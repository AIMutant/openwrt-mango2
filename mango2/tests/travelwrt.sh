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
IB=$T/ib.tar.zst MANGO2_VERSION=v25.12.7-mango2.2 run && fail "a release without a final TravelWrt: refused" || { grep -q "release TravelWrt first" "$T/log" && ok "a release without a final TravelWrt: refused, clearly" || fail "no final TravelWrt: $(cat "$T/log")"; }
IB=$T/ib.tar.zst TRAVELWRT_REF=v25.12.7-travelwrt.7-rc1 MANGO2_VERSION=v25.12.7-mango2.5-rc1 run
grep -q "^TravelWrt v25.12.7-travelwrt.7-rc1 (25.12.7.7_rc1) from https://aimutant.github.io/travelwrt/25.12-rc$" "$T/log" && ok "the new tag form: same version, same feed" || fail "new tag: $(head -n 1 "$T/log")"
printf '%s\n' '    "tag_name": "v25.12.7-travelwrt.7",' '    "tag_name": "v25.12.7-mg1300.6-rc2",' '    "tag_name": "v9",' > "$T/api"
[ "$(eval "$(grep '^tags()' "$D/travelwrt.sh")"; tags < "$T/api" | tr '\n' ' ')" = "v25.12.7-travelwrt.7 v25.12.7-mg1300.6-rc2 " ] && ok "release list: both tag forms" || fail "release list"
# a TravelWrt release from before the move (its online upgrade still takes its own releases)
G=$T/git; mkdir -p "$G/rootfs/etc"
echo 'IMAGE_ASSET_NAME="openwrt-ramips-mt7621-glinet_gl-mg1300-squashfs-sysupgrade.bin"' > "$G/rootfs/etc/gl-upgrade.conf"
git -C "$G" init -q && git -C "$G" add -A && git -C "$G" -c user.name=t -c user.email=t@t commit -qm old && git -C "$G" tag v25.12.7-mg1300.1-rc5
IB=$T/ib.tar.zst TRAVELWRT_GIT=$G TRAVELWRT_REF=v25.12.7-mg1300.1-rc5 MANGO2_VERSION=v25.12.7-mango2.2-rc1 run && fail "TravelWrt from before the move: refused" || { grep -q "older than the images of openwrt-mango2" "$T/log" && ok "TravelWrt from before the move: refused" || fail "old TravelWrt: $(tail -n 1 "$T/log")"; }
# the image name of earlier releases in a gl-upgrade.conf changed by hand
U=$D/../package/mango2/mango2-release/files/etc/uci-defaults/49-mango2-image-name
printf '%s\n' 'ONLINE_UPGRADE="1"' 'IMAGE_ASSET_NAME="openwrt-ramips-mt7621-glinet_gl-mg1300-squashfs-sysupgrade.bin"' > "$T/conf"
GL_UPGRADE_CONF=$T/conf GL_UPGRADE_LOCAL=$T/none sh "$U"
grep -qx 'IMAGE_ASSET_NAME="mango2-openwrt.bin"' "$T/conf" && grep -qx 'ONLINE_UPGRADE="1"' "$T/conf" && ok "changed gl-upgrade.conf: the new image name, the rest stays" || fail "image name in a changed conf"
grep -q '49-mango2-image-name' "$D/../package/mango2/mango2-release/Makefile" && ok "packaged in mango2-release" || fail "image name script packaged"
grep -q 'name: TravelWrt image' "$D/../.github/workflows/build.yml" && [ "$(grep -c 'GH_TOKEN: \${{ github.token }}' "$D/../.github/workflows/build.yml")" -ge 1 ] \
	&& ! sed -n '/- name: Build$/,/- name: TravelWrt image/p' "$D/../.github/workflows/build.yml" | grep -q GH_TOKEN && ok "workflow: the token only in the step of the TravelWrt image" || fail "workflow: token in the build step"
grep -q 'path: |' "$D/../.github/workflows/build.yml" && grep -q 'rel/mango2-openwrt.bin\|"$rel/mango2-openwrt.bin"' "$D/../.github/workflows/build.yml" && ok "workflow: the release gets mango2-openwrt.bin" || fail "workflow: release files"
grep -q 'cp "$f.bin" "$f-$V.bin"' "$D/../.github/workflows/build.yml" && ok "workflow: the version in the file names" || fail "workflow: version in the file names"
grep -q '^IMAGE_ASSET_NAME="mango2-openwrt.bin"' "$D/../package/mango2/mango2-release/files/etc/gl-upgrade.conf" && ok "online upgrade: looks for mango2-openwrt.bin" || fail "online upgrade: asset name"
exit $FAIL
