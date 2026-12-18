#!/bin/sh
# Builds the openwrt-mango2 image for the GL.iNet GL-MG1300 from this tree: OpenWrt with the device
# support commits and three small packages (mango2-tools, gl-upgrade, mango2-release).
# Needs a Linux host with the OpenWrt build prerequisites.
#
#   mango2/build.sh -j"$(nproc)"
#
# MANGO2_VERSION   written to /etc/mg1300_version (default: branch and commit)
# MG1300_CCACHE_DIR, MG1300_DL_DIR   compiler cache and download folder outside the tree (CI)
# MANGO2_FULL=1      also every kernel module and target package (the feed), the ImageBuilder and
#                    the SDK: for a release, about twice the time. Without it only the image.
# EXTRA_CONFIG        file with more .config lines
# private-key.pem     apk signing key of the packages; CI puts the one of the feed there, without it
#                     OpenWrt makes a new one (a test build)
#
# With MANGO2_FULL=1 besides the image: every kernel module (for the package feed), the ImageBuilder
# and the SDK, with which mango2wrt-plus builds its packages and images in minutes.
set -eu
TREE=$(cd "$(dirname "$0")/.." && pwd)
cd "$TREE"

# Every build gets the time of its own commit (#173 of mango2wrt-plus): OpenWrt release tags carry
# a fixed version.date, and with it every file of every image had the same time, so browsers
# kept old LuCI files after an update.
git log -1 --format=%ct > version.date

mkdir -p files/etc
MANGO2_VERSION=${MANGO2_VERSION:-$(git rev-parse --abbrev-ref HEAD)-$(git rev-parse --short HEAD)}
# mango2-feed names the feed of a release (and OpenWrt's kernel module feed) only in a full build:
# only that has OpenWrt's kernel hash
MANGO2_FEED_TAG=
[ "${MANGO2_FULL:-0}" != 1 ] || MANGO2_FEED_TAG=$MANGO2_VERSION
export MANGO2_FEED_TAG
echo "$MANGO2_VERSION" > files/etc/mg1300_version

./scripts/feeds update -a
./scripts/feeds install -a

cat > .config <<-CFG
	CONFIG_TARGET_ramips=y
	CONFIG_TARGET_ramips_mt7621=y
	CONFIG_TARGET_ramips_mt7621_DEVICE_glinet_gl-mg1300=y
	CONFIG_PACKAGE_luci=y
	CONFIG_PACKAGE_mango2-tools=y
	CONFIG_PACKAGE_gl-upgrade=y
	CONFIG_PACKAGE_luci-app-gl-upgrade=y
	CONFIG_PACKAGE_mango2-release=y
	CONFIG_PACKAGE_mango2-feed=y
	# the kernel as OpenWrt's release builds configure it (config.buildinfo of the target): no symbol
	# table, debug information collected. Its configuration gives the hash in the version of every
	# kernel module, and only with the same hash do OpenWrt's kernel modules fit this kernel.
	# CONFIG_KERNEL_KALLSYMS is not set
	CONFIG_COLLECT_KERNEL_DEBUG=y
	CONFIG_REPRODUCIBLE_DEBUG_INFO=y
	CONFIG_KERNEL_BUILD_USER="builder"
	CONFIG_KERNEL_BUILD_DOMAIN="buildhost"
	# no LLVM for eBPF (an hour more per build if anything selects bpf-headers; the packages that
	# need it come from the official feeds). The choice is only offered with DEVEL.
	CONFIG_DEVEL=y
	CONFIG_BPF_TOOLCHAIN_NONE=y
CFG
FULL_OPTS=
if [ "${MANGO2_FULL:-0}" = 1 ]; then
	# every kernel module, as OpenWrt builds them: the kernel hash depends on the modules selected,
	# and only with OpenWrt's hash do routers take kernel modules from OpenWrt's feed. The
	# ImageBuilder carries all packages of this build (kernel modules, mango2 packages).
	FULL_OPTS="ALL_KMODS IB IB_STANDALONE SDK"
	for o in $FULL_OPTS; do echo "CONFIG_$o=y"; done >> .config
fi
[ -z "${EXTRA_CONFIG:-}" ] || cat "$EXTRA_CONFIG" >> .config
if [ -n "${MG1300_CCACHE_DIR:-}" ] || [ -n "${MG1300_DL_DIR:-}" ]; then echo "CONFIG_DEVEL=y" >> .config; fi
[ -z "${MG1300_CCACHE_DIR:-}" ] || printf 'CONFIG_CCACHE=y\nCONFIG_CCACHE_DIR="%s"\n' "$MG1300_CCACHE_DIR" >> .config
[ -z "${MG1300_DL_DIR:-}" ] || printf 'CONFIG_DOWNLOAD_FOLDER="%s"\n' "$MG1300_DL_DIR" >> .config

make defconfig
for o in TARGET_ramips_mt7621_DEVICE_glinet_gl-mg1300 PACKAGE_mango2-tools PACKAGE_luci-app-gl-upgrade PACKAGE_mango2-feed COLLECT_KERNEL_DEBUG BPF_TOOLCHAIN_NONE $FULL_OPTS; do
	grep -q "^CONFIG_$o=y" .config || { echo "CONFIG_$o got lost in make defconfig" >&2; exit 1; }
done
grep -q "^# CONFIG_KERNEL_KALLSYMS is not set" .config || { echo "CONFIG_KERNEL_KALLSYMS got switched on" >&2; exit 1; }

# mango2-feed carries the kernel hash and the feed: built anew each time (nothing else tells
# OpenWrt that the kernel configuration or the feed changed)
make package/mango2-feed/clean
make download "$@" || make download -j1 V=s
# with the compiler cache, ccache first: the other host tools are compiled through it, and when
# they are built at the same time as ccache itself, one of them fails at random (tools/liblzo)
[ -z "${MG1300_CCACHE_DIR:-}" ] || make "$@" tools/ccache/compile
# a failed parallel build is tried once more in parallel (a race between jobs goes away), and only
# then with one job and the whole log, to show the cause: one job for the whole rest of the build
# takes hours
make "$@" || make "$@" || make -j1 V=s
ls -l bin/targets/ramips/mt7621/*gl-mg1300*
[ "${MANGO2_FULL:-0}" != 1 ] || ls -l bin/targets/ramips/mt7621/*imagebuilder* bin/targets/ramips/mt7621/*sdk*
# the hash of the kernel configuration: the same as in OpenWrt's release means its kernel modules fit
KERNEL=$(sed -n 's/^kernel - //p' bin/targets/ramips/mt7621/*gl-mg1300.manifest)
echo "kernel $KERNEL"
[ "${MANGO2_FULL:-0}" = 1 ] || exit 0

# A full build is a release: routers take kernel modules and target packages from OpenWrt's feeds
# (mango2-feed adds the kernel module feed), so the kernel must be OpenWrt's
VER=$(sed -n 's/^VERSION_NUMBER:=$(if $(VERSION_NUMBER),$(VERSION_NUMBER),\(.*\))$/\1/p' include/version.mk)
if [ "${MANGO2_SKIP_KERNEL_CHECK:-0}" != 1 ]; then
	U=https://downloads.openwrt.org/releases/$VER/targets/ramips/mt7621
	OFFICIAL=$(curl -fsSL "$U/openwrt-$VER-ramips-mt7621.manifest" | sed -n 's/^kernel - //p')
	[ -n "$OFFICIAL" ] || { echo "no kernel in OpenWrt's manifest of $VER (MANGO2_SKIP_KERNEL_CHECK=1 skips this)" >&2; exit 1; }
	[ "$KERNEL" = "$OFFICIAL" ] || { echo "kernel $KERNEL is not OpenWrt's $OFFICIAL: its kernel modules would not fit" >&2; exit 1; }
	echo "kernel is OpenWrt's: its kernel modules fit"
fi

# mango2-feed must carry the same hash: otherwise routers get a kernel module feed that is not there
K=$(find build_dir -path '*/ipkg-*/mango2-feed/usr/share/mango2/kmods' | head -n 1)
KV=${KERNEL%%~*}; KH=${KERNEL#*~}; KH=${KH%-r*}
grep -qx "$KV-[0-9]*-$KH" "$K" || { echo "mango2-feed carries $(cat "$K" 2>/dev/null), not the kernel $KERNEL" >&2; exit 1; }

# The feed of this release: only what OpenWrt's feeds do not have or have without our changes, the
# packages of package/mango2 and the WLAN drivers (mt76, patched)
F=bin/mango2-feed
rm -rf "$F"; mkdir -p "$F"
for n in $(sed -n 's/^define Package\/\([^/]*\)$/\1/p' package/mango2/*/Makefile package/kernel/mt76/Makefile) \
	$(sed -n 's/^define KernelPackage\/\([^/]*\)$/kmod-\1/p' package/kernel/mt76/Makefile); do
	find bin/targets bin/packages -name "$n-[0-9]*.apk" -exec cp {} "$F/" \;
done
for n in mango2-tools mango2-feed mango2-release gl-upgrade luci-app-gl-upgrade kmod-mt7615e kmod-mt76-core; do
	ls "$F/$n"-[0-9]*.apk >/dev/null 2>&1 || { echo "$n is missing from the feed" >&2; exit 1; }
done
(cd "$F" && "$TREE/staging_dir/host/bin/apk" mkndx --root "$TREE" --keys-dir "$TREE" --allow-untrusted \
	--sign "$TREE/private-key.pem" --output packages.adb ./*.apk)
ls "$F" | wc -l
