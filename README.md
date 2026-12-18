# openwrt-mango2

**Plain OpenWrt for the GL.iNet GL-MG1300 (Mango 2).**

> [!NOTE]
> This is the **GL-MG1300 "Mango 2"** (MediaTek MT7621, 128 MB RAM, 128 MB NAND, dual-band MT7615 Wi-Fi). It is **not** the older **GL-MT300N-V2 "Mango v2"** (MT7628, 2.4 GHz only), which upstream OpenWrt supports already. Look at the label on the bottom: it says GL-MG1300.
 Upstream OpenWrt has no image for this travel router, and GL.iNet's own firmware stays on OpenWrt 22.03. This repository is the OpenWrt source tree of a release (now **25.12.6**) with the commits that the Mango 2 needs, and nothing else: standard LuCI, standard settings, `apk`.

Want a ready-made travel router instead (start page, VPN on the slide switch with kill switch, hotel logins, failover, guest Wi-Fi and more)? That is **[mango2wrt-plus](https://github.com/AIMutant/mango2wrt-plus)**, built on this tree.

> [!CAUTION]
> Much of this was written with the help of an AI. Use it at your own risk; there is no warranty (see [COPYING](COPYING)). Back up the original firmware before flashing, in particular the `factory` partition with the Wi-Fi calibration data.

## What differs from OpenWrt

Everything is in the commits on top of the OpenWrt tag; `git log v25.12.6..` lists them.

| Commit | What | Default |
|---|---|---|
| ramips: add support for GL.iNet GL-MG1300 | image definition (NAND, kernel in UBI, as GL's U-Boot expects it), network ports, upgrade | – |
| ramips: add device tree | SoC, flash, radios, LEDs, slide switch, reset button, USB power on GPIO 12 | – |
| base-files, wifi-scripts: board.json in tmpfs | backport: `board.json` no longer rewritten on the flash at every boot | – |
| mt76: configurable TX power ceiling | module parameter `max_txpower`, for the 25 dBm of GL's firmware | off |
| mt76: restore VHT MPDUs and HT A-MSDU | the frame sizes GL's firmware advertises on the same chip | on |
| mango2wrt: packages | `mg1300-selftest`, `mg1300-hwtest`, `mg1300-usb-power`; online upgrade `gl-upgrade` with the page **System ➔ Updates** | upgrade off |
| mango2wrt: build, tests, CI | `mango2wrt/build.sh`, GitHub Actions; OpenWrt's own workflows removed | – |

The rest is OpenWrt as released, including the defaults: **the router is at `192.168.1.1`** (GL's firmware uses `192.168.8.1`), Wi-Fi is off until you set it up.

## Install

The steps are the same as for mango2wrt-plus, whose documentation covers them in detail: [back up](https://github.com/AIMutant/mango2wrt-plus/blob/main/docs/01-backup.md), [download and check](https://github.com/AIMutant/mango2wrt-plus/blob/main/docs/02-download.md), [flash from GL's firmware or U-Boot](https://github.com/AIMutant/mango2wrt-plus/blob/main/docs/03-flash.md). Take the files from the [releases of this repository](../../releases); `sha256sums.sig` is signed with [`mango2wrt.pub`](package/mango2wrt/mango2wrt-release/files/etc/gl-upgrade.d/mango2wrt.pub).

After flashing, open `http://192.168.1.1`, set a password, and run `mg1300-selftest` on the router.

Moving between mango2wrt and mango2wrt-plus: flash **without** *Keep Settings*; the settings of one do not fit the other.

## Build

On a Linux host with the [OpenWrt build prerequisites](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem):

```sh
git clone https://github.com/AIMutant/openwrt-mango2 && cd openwrt-mango2
mango2wrt/build.sh -j"$(nproc)"
```

The images land in `bin/targets/ramips/mt7621/`. Tests of the scripts: `sh mango2wrt/tests/run.sh`.

## New OpenWrt releases

The branch follows the OpenWrt release series: a new release tag of OpenWrt is merged in (`git remote add openwrt https://github.com/openwrt/openwrt.git`, `git fetch openwrt tag v25.12.7`, `git merge v25.12.7`), the image is built and tested, and released as `v25.12.7-mango2wrt.1`.

## Credits

The device support for the Mango 2 is the work of **Kovasky Buezo**: device tree, image definition, the mt76 patches and the analysis of GL.iNet's firmware ([write-up](https://kovasky.me/blogs/glinet_mango2_vanilla_openwrt/)). The `board.json` backport is by Felix Fietkau. OpenWrt is by the [OpenWrt project](https://openwrt.org/) and licensed under the GPL-2.0, see [COPYING](COPYING).
