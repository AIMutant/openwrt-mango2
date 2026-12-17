#!/bin/sh
# Builds the mango2wrt image for the GL.iNet GL-MG1300 from this tree: OpenWrt with the device
# support commits and three small packages (mango2wrt-tools, gl-upgrade, mango2wrt-release).
# Needs a Linux host with the OpenWrt build prerequisites.
#
#   mango2wrt/build.sh -j"$(nproc)"
#
# MANGO2WRT_VERSION   written to /etc/mg1300_version (default: branch and commit)
# MG1300_CCACHE_DIR, MG1300_DL_DIR   compiler cache and download folder outside the tree (CI)
# EXTRA_CONFIG        file with more .config lines (images built on this one)
set -eu
TREE=$(cd "$(dirname "$0")/.." && pwd)
cd "$TREE"

# Every build gets the time of its own commit (#173 of mango2wrt-plus): OpenWrt release tags carry
# a fixed version.date, and with it every file of every image had the same time, so browsers
# kept old LuCI files after an update.
git log -1 --format=%ct > version.date

mkdir -p files/etc
echo "${MANGO2WRT_VERSION:-$(git rev-parse --abbrev-ref HEAD)-$(git rev-parse --short HEAD)}" > files/etc/mg1300_version

./scripts/feeds update -a
./scripts/feeds install -a

cat > .config <<-CFG
	CONFIG_TARGET_ramips=y
	CONFIG_TARGET_ramips_mt7621=y
	CONFIG_TARGET_ramips_mt7621_DEVICE_glinet_gl-mg1300=y
	CONFIG_PACKAGE_luci=y
	CONFIG_PACKAGE_mango2wrt-tools=y
	CONFIG_PACKAGE_gl-upgrade=y
	CONFIG_PACKAGE_luci-app-gl-upgrade=y
	CONFIG_PACKAGE_mango2wrt-release=y
CFG
[ -z "${EXTRA_CONFIG:-}" ] || cat "$EXTRA_CONFIG" >> .config
if [ -n "${MG1300_CCACHE_DIR:-}" ] || [ -n "${MG1300_DL_DIR:-}" ]; then echo "CONFIG_DEVEL=y" >> .config; fi
[ -z "${MG1300_CCACHE_DIR:-}" ] || printf 'CONFIG_CCACHE=y\nCONFIG_CCACHE_DIR="%s"\n' "$MG1300_CCACHE_DIR" >> .config
[ -z "${MG1300_DL_DIR:-}" ] || printf 'CONFIG_DOWNLOAD_FOLDER="%s"\n' "$MG1300_DL_DIR" >> .config

make defconfig
for o in TARGET_ramips_mt7621_DEVICE_glinet_gl-mg1300 PACKAGE_mango2wrt-tools PACKAGE_luci-app-gl-upgrade; do
	grep -q "^CONFIG_$o=y" .config || { echo "CONFIG_$o got lost in make defconfig" >&2; exit 1; }
done

make download "$@"
make "$@"
ls -l bin/targets/ramips/mt7621/*gl-mg1300*
