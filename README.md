# openwrt-mango2

**OpenWrt for the GL.iNet GL-MG1300 (Mango 2): plain, or with TravelWrt ready to use.**

> [!NOTE]
> This is the **GL-MG1300 "Mango 2"** (MediaTek MT7621, 128 MB RAM, 128 MB NAND, dual-band MT7615 Wi-Fi). It is **not** the older **GL-MT300N-V2 "Mango v2"** (MT7628, 2.4 GHz only), which upstream OpenWrt supports already. Look at the label on the bottom: it says GL-MG1300.

Upstream OpenWrt has no image for this travel router, and GL.iNet's own firmware stays on OpenWrt 22.03. This repository is the OpenWrt source tree of a release (now **25.12.7**) with the commits that the Mango 2 needs, and nothing else: standard LuCI, standard settings, `apk`.

## Want a travel router? TravelWrt

This image is plain OpenWrt on purpose. Everything that makes the Mango 2 a travel router is in **[TravelWrt](https://github.com/AIMutant/travelwrt)**, the GL.iNet-style travel-router interface rebuilt from scratch on stock OpenWrt: apk packages for this image, from a feed of their own, updated with `apk upgrade`. What it adds:

| Feature | What it does |
|---|---|
| **Start page and easy view** | big tiles for internet, VPN, Wi-Fi with QR code, devices and updates; a short menu *Travel* with every page, the full LuCI menu one click away ([pages](https://github.com/AIMutant/travelwrt/blob/main/docs/16-control-room-theme.md#start-page)) |
| **Wi-Fi uplink** | hotel, train and phone hotspot with Travelmate: scan, tap, password; saved networks in order, login pages, MAC address per network ([docs](https://github.com/AIMutant/travelwrt/blob/main/docs/19-internet.md#travelmate-hotel-and-airport-wi-fi)) |
| **VPN on the slide switch** | paste the WireGuard configuration, the switch turns the tunnel on and off, the LEDs show its state ([docs](https://github.com/AIMutant/travelwrt/blob/main/docs/08-slide-switch.md)) |
| **Kill switch and hotel login** | devices reach the internet only through the tunnel; a hotel login opens it for 5 minutes ([docs](https://github.com/AIMutant/travelwrt/blob/main/docs/08-slide-switch.md#kill-switch-and-hotel-login)) |
| **DNS with the VPN** | only the VPN's DNS while the tunnel is up, internal domains of the network behind it ([docs](https://github.com/AIMutant/travelwrt/blob/main/docs/08-slide-switch.md#dns-while-the-tunnel-is-up)) |
| **Failover** | cable, USB tethering and Wi-Fi uplink checked with pings, traffic moves to one that works ([docs](https://github.com/AIMutant/travelwrt/blob/main/docs/19-internet.md#fallback-order-and-failover-wired-tethering-wi-fi)) |
| **Devices, guest Wi-Fi and more** | who is connected, names and blocks; guest Wi-Fi with QR code; schedule, LEDs by state, VPN exceptions, WireGuard server, diagnose ([docs](https://github.com/AIMutant/travelwrt/blob/main/docs/17-more-functions.md)) |
| **My Wi-Fi** | admin password, Wi-Fi name, password, WPA3 and country in one step after the flash, applied with rollback; a random Wi-Fi address ([docs](https://github.com/AIMutant/travelwrt/blob/main/docs/06-tweaks.md#first-things-after-the-flash)) |
| **Control Room theme** | dark, light and mono; also on its own on any OpenWrt 25.12 ([docs](https://github.com/AIMutant/travelwrt/blob/main/docs/16-control-room-theme.md)) |
| **Capture hotspot** | tcpdump, monitor mode and a capture page for your own network ([docs](https://github.com/AIMutant/travelwrt/blob/main/docs/14-sniffing.md)) |
| **Move from GL.iNet's firmware** | export and import of Wi-Fi, WireGuard and LAN settings ([docs](https://github.com/AIMutant/travelwrt/blob/main/docs/13-config-migration.md)) |

All of it, with defaults and how to undo each change: [Tweaks](https://github.com/AIMutant/travelwrt/blob/main/docs/06-tweaks.md) and [Changes to OpenWrt](https://github.com/AIMutant/travelwrt/blob/main/docs/00-changes-from-openwrt.md). Most of it is off until you switch it on.

Its installer asks which packages you want and adds them, no other flash needed; settings stay:

```sh
wget -O /tmp/install.sh https://aimutant.github.io/travelwrt/install.sh && sh /tmp/install.sh
```

Or flash the TravelWrt image of a release here: the same OpenWrt with all of TravelWrt, ready to use (see [Download](#download)).

> [!CAUTION]
> Much of this was written with the help of an AI. Use it at your own risk; there is no warranty (see [COPYING](COPYING)). Back up the original firmware before flashing, in particular the `factory` partition with the Wi-Fi calibration data.

## What differs from OpenWrt

Everything is in the commits on top of the OpenWrt tag; `git log v25.12.7..` lists them.

| Commit | What | Default |
|---|---|---|
| ramips: add support for GL.iNet GL-MG1300 | image definition (NAND, kernel in UBI, as GL's U-Boot expects it), network ports, upgrade | – |
| ramips: add device tree | SoC, flash, radios, LEDs, slide switch, reset button, USB power on GPIO 12 | – |
| base-files, wifi-scripts: board.json in tmpfs | backport: `board.json` no longer rewritten on the flash at every boot | – |
| mt76: configurable TX power ceiling | module parameter `max_txpower`, for the 25 dBm of GL's firmware | off |
| mt76: restore VHT MPDUs and HT A-MSDU | the frame sizes GL's firmware advertises on the same chip | on |
| mango2: packages | `mg1300-selftest`, `mg1300-hwtest`, `mg1300-usb-power` (`mango2-tools`); online upgrade `gl-upgrade` with the page **System ➔ Updates**; `mango2-feed`, see below | upgrade off |
| mango2: build, tests, CI | `mango2/build.sh`, `mango2/travelwrt.sh` (the TravelWrt image), GitHub Actions; OpenWrt's own workflows removed | – |

The rest is OpenWrt as released, including the defaults: **the router is at `192.168.1.1`** (GL's firmware uses `192.168.8.1`), Wi-Fi is off until you set it up.

## Download

Every [release](../../releases) has four files, nothing more:

| File | What it is |
|---|---|
| `mango2-openwrt.bin` | plain OpenWrt: the tree of this repository, nothing else |
| `mango2-travelwrt.bin` | the same OpenWrt with [TravelWrt](https://github.com/AIMutant/travelwrt) ready to use: made from the ImageBuilder of the same build and the packages of TravelWrt's newest release (named in the release notes) |
| `sha256sums` | the checksums of both images |
| `sha256sums.sig` | its signature, key [`mango2.pub`](package/mango2/mango2-release/files/etc/gl-upgrade.d/mango2.pub) |

Both are sysupgrade images, flashed the same way. The online upgrade (**System ➔ Updates**) takes the one of the kind already installed. The ImageBuilder, the SDK, the initramfs kernel and the manifests of a release build are in the artifact of its [Build run](../../actions/workflows/build.yml) (kept 90 days), or built with `MANGO2_FULL=1` (see [Build](#build)).

> [!IMPORTANT]
> **Breaking change since `v25.12.7-mango2.1-rc1`:** the images have short names (`mango2-openwrt.bin`, `mango2-travelwrt.bin` in place of `openwrt-ramips-mt7621-glinet_gl-mg1300-squashfs-sysupgrade.bin`), and releases no longer carry the ImageBuilder and the SDK. The online upgrade of rc1 still looks for the old name: flash the next release once by hand; from then on it finds the new name.

## Install

The steps are the same as for TravelWrt, whose documentation covers them in detail: [back up](https://github.com/AIMutant/travelwrt/blob/main/docs/01-backup.md), [download and check this image](https://github.com/AIMutant/travelwrt/blob/main/docs/02-download.md#modular-openwrt-mango2), [flash from GL's firmware or U-Boot](https://github.com/AIMutant/travelwrt/blob/main/docs/03-flash.md), then optionally [the installer of TravelWrt](https://github.com/AIMutant/travelwrt/blob/main/docs/03-flash.md#way-a-the-installer). Take `mango2-openwrt.bin` or `mango2-travelwrt.bin` with `sha256sums` and `sha256sums.sig` from the [releases of this repository](../../releases).

After flashing, open `http://192.168.1.1`, set a password, and run `mg1300-selftest` on the router.

Moving from plain openwrt-mango2 to TravelWrt: the installer above, settings stay, or the TravelWrt image. Back from TravelWrt to plain openwrt-mango2: flash **without** *Keep Settings*, its settings do not fit plain OpenWrt.

## Packages and kernel modules

The kernel of a release is configured exactly as OpenWrt's, so it has the same hash and **OpenWrt's kernel modules fit** (the build checks the hash against OpenWrt's release and stops otherwise). Kernel modules and target packages come from OpenWrt's feeds. Each release has a small **feed of its own** with the packages of this tree and the patched WLAN drivers (mt76, a higher release number than OpenWrt's, so apk keeps them), signed with [`openwrt-mango2-apk.pem`](mango2/openwrt-mango2-apk.pem):

```
https://aimutant.github.io/openwrt-mango2/<tag>/packages.adb
```

The image has the key and the feed (`/etc/apk/repositories.d/mango2.list`, package `mango2-feed`), and `mango2-feed` adds OpenWrt's kernel module feed, which images built outside OpenWrt's build hosts do not list. So `apk update && apk add kmod-usb-net-rndis` just works. Releases up to `v25.12.6-mango2.1-rc2` had a kernel of their own and every kernel module on their feed; flashing a later release puts the official feeds back.

A full build also makes the **ImageBuilder** and the **SDK**. With them, images with other package sets and own packages are made in minutes, without building OpenWrt; the TravelWrt image is made that way (`mango2/travelwrt.sh`).

## Build

On a Linux host with the [OpenWrt build prerequisites](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem):

```sh
git clone https://github.com/AIMutant/openwrt-mango2 && cd openwrt-mango2
mango2/build.sh -j"$(nproc)"
```

The images land in `bin/targets/ramips/mt7621/`. That builds only the image (about half an hour on four cores); `MANGO2_FULL=1 mango2/build.sh -j"$(nproc)"` adds every kernel module, the ImageBuilder and the SDK, as a release does; then `mango2/travelwrt.sh` makes the TravelWrt image with that ImageBuilder in a few minutes (`bin/travelwrt/`; `TRAVELWRT_REF` picks the release of TravelWrt, default its newest). In GitHub Actions the same choice is the `full` input of the Build workflow; a release always builds everything. Tests of the scripts: `sh mango2/tests/run.sh`.

The kernel is configured as in OpenWrt's release builds (no symbol table, debug information collected, the settings of the target's `config.buildinfo`). The build prints the kernel's hash; when it is the one of OpenWrt's release, OpenWrt's kernel modules fit too. The hash also depends on the kernel modules selected, so only a full build (every kernel module, as OpenWrt builds them) has it.

## New OpenWrt releases

The branch follows the OpenWrt release series: a new release tag of OpenWrt is merged in (`git remote add openwrt https://github.com/openwrt/openwrt.git`, `git fetch openwrt tag v25.12.7`, `git merge v25.12.7`), the image is built and tested, and released as `v25.12.7-mango2.1`.

## Credits

The device support for the Mango 2 is the work of **Kovasky Buezo**: device tree, image definition, the mt76 patches and the analysis of GL.iNet's firmware ([write-up](https://kovasky.me/blogs/glinet_mango2_vanilla_openwrt/)). The `board.json` backport is by Felix Fietkau. OpenWrt is by the [OpenWrt project](https://openwrt.org/) and licensed under the GPL-2.0, see [COPYING](COPYING).
