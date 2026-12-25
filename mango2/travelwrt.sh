#!/bin/sh
# Builds the TravelWrt image for the GL.iNet GL-MG1300 in minutes, with the ImageBuilder of this
# tree's full build (MANGO2_FULL=1 mango2/build.sh) and the packages of a TravelWrt release from its
# feed. TravelWrt (github.com/AIMutant/travelwrt) says which packages go into the image
# (configs/packages.txt there); this tree adds what its own image has besides the device's defaults.
#
#   mango2/travelwrt.sh
#
# TRAVELWRT_REF    release of TravelWrt to put in (default: its newest; a release candidate only when
#                  MANGO2_VERSION is one too)
# MANGO2_VERSION   written to /etc/mg1300_version, as in this tree's own image: the online upgrade
#                  compares it with the releases of this repository
# IB               the ImageBuilder (default: the one in bin/targets/ramips/mt7621)
# GH_TOKEN         optional, for the GitHub API (its limit without a token is low on shared runners)
# OUT              where the image goes (default: bin/travelwrt): mango2-travelwrt.bin and its manifest
set -eu
TREE=$(cd "$(dirname "$0")/.." && pwd)
REPO=${TRAVELWRT_REPO:-AIMutant/travelwrt}
FEED_BASE=${TRAVELWRT_FEED_BASE:-https://aimutant.github.io/travelwrt}
OUT=${OUT:-$TREE/bin/travelwrt}
W=${WORK:-$TREE/tmp/travelwrt}
PROFILE=glinet_gl-mg1300
MANGO2_VERSION=${MANGO2_VERSION:-$(git -C "$TREE" rev-parse --abbrev-ref HEAD)-$(git -C "$TREE" rev-parse --short HEAD)}
[ -n "${IB:-}" ] || IB=$(ls "$TREE"/bin/targets/ramips/mt7621/*imagebuilder*.tar.zst 2>/dev/null | head -n 1)
[ -f "$IB" ] || { echo "no ImageBuilder: build with MANGO2_FULL=1 first" >&2; exit 1; }

# ---- which TravelWrt release -----------------------------------------------------------------------
rc=0
case $MANGO2_VERSION in *-rc[0-9]*) rc=1 ;; esac
API=https://api.github.com/repos/$REPO
api() { curl -fsSL ${GH_TOKEN:+-H "Authorization: Bearer $GH_TOKEN"} "$API/$1"; }
tags() { sed -n 's/^ *"tag_name": *"\(v[0-9.]*-\(mg1300\|travelwrt\)\.[0-9]*\(-rc[0-9]*\)\{0,1\}\)",*$/\1/p'; }
if [ -z "${TRAVELWRT_REF:-}" ]; then
	# a release takes TravelWrt's latest final release (GitHub's "latest" never is a pre-release), a
	# release candidate the newest release of all (they come newest first)
	if [ "$rc" = 1 ]; then
		TRAVELWRT_REF=$(api 'releases?per_page=10' | tags | head -n 1)
	else
		TRAVELWRT_REF=$(api releases/latest 2>/dev/null | tags | head -n 1)
	fi
	[ -n "$TRAVELWRT_REF" ] || { echo "no $([ "$rc" = 1 ] || echo 'final ')release of $REPO to build with: release TravelWrt first, or name one in TRAVELWRT_REF" >&2; exit 1; }
fi
case $TRAVELWRT_REF in
	v[0-9]*-mg1300.[0-9]*-rc[0-9]*|v[0-9]*-travelwrt.[0-9]*-rc[0-9]*) [ "$rc" = 1 ] || { echo "$TRAVELWRT_REF is a release candidate, $MANGO2_VERSION is not" >&2; exit 1; } ;;
	v[0-9]*-mg1300.[0-9]*|v[0-9]*-travelwrt.[0-9]*) ;;
	*) echo "TRAVELWRT_REF $TRAVELWRT_REF is no release tag (vX.Y.Z-travelwrt.N or vX.Y.Z-travelwrt.N-rcM, earlier -mg1300.N)" >&2; exit 1 ;;
esac
# the version its packages carry (TravelWrt's packages/plus.mk), and the feed they are on: one per
# OpenWrt series, release candidates in <series>-rc
PV=$(printf '%s' "$TRAVELWRT_REF" | sed -En 's/^v([0-9.]+)-(mg1300|travelwrt)\.([0-9]+)-rc([0-9]+)$/\1.\3_rc\4/p; s/^v([0-9.]+)-(mg1300|travelwrt)\.([0-9]+)$/\1.\3/p')
SERIES=$(printf '%s' "${TRAVELWRT_REF#v}" | cut -d. -f1,2)
case $TRAVELWRT_REF in *-rc[0-9]*) SERIES=$SERIES-rc ;; esac
echo "TravelWrt $TRAVELWRT_REF ($PV) from $FEED_BASE/$SERIES"

rm -rf "$W"; mkdir -p "$W"
git clone -q --depth 1 --branch "$TRAVELWRT_REF" "${TRAVELWRT_GIT:-https://github.com/$REPO}" "$W/travelwrt"
T=$W/travelwrt
# releases up to rc5 took their images from TravelWrt's own releases: their online upgrade would
# look in the wrong place, under the wrong name
grep -q '^IMAGE_ASSET_NAME="mango2-travelwrt.bin"' "$T/rootfs/etc/gl-upgrade.conf" 2>/dev/null \
	|| { echo "TravelWrt $TRAVELWRT_REF is older than the images of openwrt-mango2 (its online upgrade does not take mango2-travelwrt.bin)" >&2; exit 1; }

# ---- the ImageBuilder ------------------------------------------------------------------------------
I=$W/ib
mkdir -p "$I"
tar -C "$I" --strip-components=1 -xf "$IB"
VER=$(sed -n 's/^VERSION_NUMBER:=$(if $(VERSION_NUMBER),$(VERSION_NUMBER),\(.*\))$/\1/p' "$TREE/include/version.mk")
# the package architecture: from the build's configuration, else the ImageBuilder's
ARCH=$(cat "$TREE/.config" "$I/.config" 2>/dev/null | sed -n 's/^CONFIG_TARGET_ARCH_PACKAGES="\(.*\)"$/\1/p' | head -n 1)
[ -n "$VER" ] && [ -n "$ARCH" ] || { echo "no OpenWrt version or package architecture" >&2; exit 1; }
# the ImageBuilder carries all packages of this build (kernel modules included); the rest come from
# OpenWrt's feeds of the same release, TravelWrt's from its feed
R=https://downloads.openwrt.org/releases/$VER
for u in "$R/targets/ramips/mt7621/packages" "$R/packages/$ARCH/base" "$R/packages/$ARCH/packages" \
	"$R/packages/$ARCH/luci" "$R/packages/$ARCH/routing" "$FEED_BASE/$SERIES"; do
	grep -qF "$u/packages.adb" "$I/repositories" 2>/dev/null || echo "$u/packages.adb" >> "$I/repositories"
done
# the keys of those feeds: OpenWrt's release key and TravelWrt's (both kept in TravelWrt)
cp "$T"/configs/keys/*.pem "$T/rootfs/etc/apk/keys/mango2wrt-plus.pem" "$I/keys/"

mkdir -p "$W/files/etc"
echo "$MANGO2_VERSION" > "$W/files/etc/mg1300_version"

# what this tree's image has besides the device's defaults (the ImageBuilder only knows those), the
# packages TravelWrt lists ('-name' leaves one out), and TravelWrt's package for the Mango 2 in place
# of mango2-release: it brings TravelWrt's settings and its own online upgrade. It is
# travelwrt-mango2, called mango2-plus up to v25.12.7-mg1300.2
META=travelwrt-mango2
[ -d "$T/packages/$META" ] || META=mango2-plus
strip() { sed -e 's/[[:space:]]*#.*//' -e '/^[[:space:]]*$/d' "$1" | tr '\n' ' '; }
LIST="luci curl ca-bundle wpad-mbedtls -wpad-basic-mbedtls mango2-tools mango2-feed gl-upgrade luci-app-gl-upgrade $(strip "$T/configs/packages.txt") $META -mango2-release"
# kernel modules TravelWrt wants installable on the router (LTE modems): built with this kernel
for m in $(strip "$T/configs/modules.txt"); do
	ls "$I/packages/$m"-[0-9]*.apk >/dev/null 2>&1 || { echo "kernel module $m is not in this build" >&2; exit 1; }
done

rm -rf "$OUT"; mkdir -p "$OUT"
make -C "$I" image PROFILE="$PROFILE" FILES="$W/files" BIN_DIR="$W/bin" PACKAGES="$LIST"

M=$(ls "$W"/bin/*"$PROFILE"*.manifest)
grep -q "^$META - $PV-" "$M" || { echo "the image has not $META $PV: $(grep "^$META " "$M")" >&2; exit 1; }
! grep -q '^mango2-release ' "$M" || { echo "mango2-release is in the image" >&2; exit 1; }
cp "$W"/bin/*"$PROFILE"*squashfs-sysupgrade.bin "$OUT/mango2-travelwrt.bin"
cp "$M" "$OUT/mango2-travelwrt.manifest"
ls -l "$OUT"
