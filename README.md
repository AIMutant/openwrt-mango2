# openwrt-mango2

> [!WARNING]
> **Do not flash any openwrt-mango2 release for now, neither `mango2-travelwrt.bin` nor `mango2-openwrt.bin`, and do not use the online upgrade.** A GL-MG1300 was no longer reachable after flashing; this does not seem limited to the newest release. The cause is not known yet. An update follows, probably on 24 December 2026 or shortly after.

**OpenWrt for the GL.iNet GL-MG1300 (Mango 2): plain, or with TravelWrt ready to use.**

> [!NOTE]
> This is the **GL-MG1300 "Mango 2"** (MediaTek MT7621, 128 MB RAM, 128 MB NAND, dual-band MT7615 Wi-Fi). It is **not** the older **GL-MT300N-V2 "Mango v2"** (MT7628, 2.4 GHz only), which upstream OpenWrt supports already. Look at the label on the bottom: it says GL-MG1300.

Upstream OpenWrt has no image for this travel router, and GL.iNet's own firmware stays on OpenWrt 22.03. This repository is the OpenWrt source tree of a release (now **25.12.7**) with the commits that the Mango 2 needs, and nothing else: standard LuCI, standard settings, `apk`.

## Want a travel router? TravelWrt

This image is plain OpenWrt on purpose. Everything that makes the Mango 2 a travel router is in **[TravelWrt](https://github.com/AIMutant/travelwrt)**, the GL.iNet-style travel-router interface rebuilt from scratch on stock OpenWrt: apk packages for this image, from a feed of their own, updated with `apk upgrade`. What it adds:

| Function | What you get |
|---|---|
| **Start page and easy view** | big tiles for internet, VPN, Wi-Fi with QR code and devices; one menu *TravelWrt* with every page, the full LuCI one click away |
| **Wi-Fi uplink** | hotel, train and phone hotspot with Travelmate: scan, tap, password; login pages detected |
| **VPN on the slide switch** | paste a WireGuard configuration; the switch turns it on and off, a kill switch keeps devices off the internet without it |
| **Failover** | cable, USB tethering and Wi-Fi uplink, checked with pings |
| **And more** | devices, guest Wi-Fi, schedule, VPN exceptions, WireGuard server, diagnose, capture, the *Control Room* theme |

All of it, with defaults and how to undo each change: [First steps](https://github.com/AIMutant/travelwrt/blob/main/docs/06-tweaks.md) and [Changes to OpenWrt](https://github.com/AIMutant/travelwrt/blob/main/docs/00-changes-from-openwrt.md). Most of it is off until you switch it on.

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
| ramips: crash log in RAM | 64 KB of RAM keep the kernel's last messages over a warm restart (`kmod-ramoops`), see [Crash log](#crash-log) | on |
| mango2: packages | `mg1300-selftest`, `mg1300-hwtest`, `mg1300-usb-power` (`mango2-tools`); online upgrade `gl-upgrade` with the page **System ➔ Updates**; `mango2-feed`, see below | upgrade off |
| mango2: build, tests, CI | `mango2/build.sh`, `mango2/travelwrt.sh` (the TravelWrt image), GitHub Actions; OpenWrt's own workflows removed | – |

The rest is OpenWrt as released, including the defaults: **the router is at `192.168.1.1`** (GL's firmware uses `192.168.8.1`), Wi-Fi is off until you set it up.

## Download

Every [release](../../releases) has these files:

| File | What it is |
|---|---|
| `mango2-openwrt-<version>.bin` | plain OpenWrt: the tree of this repository, nothing else |
| `mango2-travelwrt-<version>.bin` | the same OpenWrt with [TravelWrt](https://github.com/AIMutant/travelwrt) ready to use: made from the ImageBuilder of the same build and the packages of TravelWrt's newest release (named in the release notes) |
| `mango2-openwrt.bin`, `mango2-travelwrt.bin` | the same two images without the version in the name, for the online upgrade of images up to `v25.12.7-mango2.4-rc1`; releases up to that one have only these |
| `sha256sums` | the checksums of the images |
| `sha256sums.sig` | its signature, key [`mango2.pub`](package/mango2/mango2-release/files/etc/gl-upgrade.d/mango2.pub) |

Both are sysupgrade images, flashed the same way. The online upgrade (**System ➔ Updates**) takes the one of the kind already installed. The ImageBuilder, the SDK, the initramfs kernel and the manifests of a release build are in the artifact of its [Build run](../../actions/workflows/build.yml) (kept 90 days), or built with `MANGO2_FULL=1` (see [Build](#build)).

Coming from `v25.12.7-mango2.1-rc1`: its online upgrade looks for the old, long image name; flash the next release once by hand, from then on the online upgrade finds `mango2-*.bin`.

## Install

The steps are the same as for TravelWrt, whose documentation covers them in detail: [back up](https://github.com/AIMutant/travelwrt/blob/main/docs/01-backup.md), [download and check this image](https://github.com/AIMutant/travelwrt/blob/main/docs/02-download.md#modular-openwrt-mango2), [flash from GL's firmware or U-Boot](https://github.com/AIMutant/travelwrt/blob/main/docs/03-flash.md), then optionally [the installer of TravelWrt](https://github.com/AIMutant/travelwrt/blob/main/docs/03-flash.md#way-a-the-installer). Take `mango2-openwrt-<version>.bin` or `mango2-travelwrt-<version>.bin` with `sha256sums` and `sha256sums.sig` from the [releases of this repository](../../releases).

After flashing, open `http://192.168.1.1`, set a password, and run `mg1300-selftest` on the router. From v25.12.7-mango2.3 on it also checks that the router hands out IP addresses on the LAN.

Moving from plain openwrt-mango2 to TravelWrt: the installer above, settings stay, or the TravelWrt image. Back from TravelWrt to plain openwrt-mango2: flash **without** *Keep Settings*, its settings do not fit plain OpenWrt.

## Crash log

After a kernel crash the router restarts by itself. The kernel's last messages are then in `/sys/fs/pstore`:

- `dmesg-ramoops-*`: the messages of the crash
- `console-ramoops-0`: the kernel's messages of the last run, also after a normal restart

They are in RAM: a warm restart (crash, watchdog, `reboot`) keeps them, unplugging the power does not. `mg1300-selftest` reports logs of an earlier crash; delete them when read (`rm /sys/fs/pstore/dmesg-ramoops-*`). They can contain MAC addresses and network names: remove those before posting a log in public.

## Status

**Release: v25.12.7-mango2.3** on OpenWrt 25.12.7. Verified on a real GL-MG1300: boot, both radios with the factory calibration, LEDs, slide switch and reset button, USB, Wi-Fi throughput, online upgrade with settings kept. The full list is in the [changelog of TravelWrt](https://github.com/AIMutant/travelwrt/blob/main/CHANGELOG.md#verified-on-hardware). Security problems: [SECURITY.md](SECURITY.md).

What changed in each release: [CHANGELOG.md](CHANGELOG.md). After a final release the candidates older than the release before it are removed; their git tags stay.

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
