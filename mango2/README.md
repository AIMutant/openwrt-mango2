# openwrt-mango2 in detail

What the images contain, how they are built and what helps when something goes wrong. The short version is in the [README](../README.md).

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

## Files of a release

Every [release](https://github.com/AIMutant/openwrt-mango2/releases) has these files:

| File | What it is |
|---|---|
| `mango2-openwrt-<version>.bin` | plain OpenWrt: the tree of this repository, nothing else |
| `mango2-travelwrt-<version>.bin` | the same OpenWrt with [TravelWrt](https://github.com/AIMutant/travelwrt) ready to use: made from the ImageBuilder of the same build and the packages of TravelWrt's newest release (named in the release notes) |
| `mango2-openwrt.bin`, `mango2-travelwrt.bin` | the same two images without the version in the name, for the online upgrade of images up to `v25.12.7-mango2.4-rc1`; releases up to that one have only these |
| `sha256sums` | the checksums of the images |
| `sha256sums.sig` | its signature, key [`mango2.pub`](../package/mango2/mango2-release/files/etc/gl-upgrade.d/mango2.pub) |

Both are sysupgrade images, flashed the same way. The online upgrade (**System ➔ Updates**) takes the one of the kind already installed. The ImageBuilder, the SDK, the initramfs kernel and the manifests of a release build are in the artifact of its [Build run](https://github.com/AIMutant/openwrt-mango2/actions/workflows/build.yml) (kept 90 days), or built with `MANGO2_FULL=1` (see [Build](#build)).

Coming from `v25.12.7-mango2.1-rc1`: its online upgrade looks for the old, long image name; flash the next release once by hand, from then on the online upgrade finds `mango2-*.bin`.

## Crash log

After a kernel crash the router restarts by itself. The kernel's last messages are then in `/sys/fs/pstore`:

- `dmesg-ramoops-*`: the messages of the crash
- `console-ramoops-0`: the kernel's messages of the last run, also after a normal restart

They are in RAM: a warm restart (crash, watchdog, `reboot`) keeps them, unplugging the power does not. `mg1300-selftest` reports logs of an earlier crash; delete them when read (`rm /sys/fs/pstore/dmesg-ramoops-*`). They can contain MAC addresses and network names: remove those before posting a log in public.

## Packages and kernel modules

The kernel of a release is configured exactly as OpenWrt's, so it has the same hash and **OpenWrt's kernel modules fit** (the build checks the hash against OpenWrt's release and stops otherwise). Kernel modules and target packages come from OpenWrt's feeds. Each release has a small **feed of its own** with the packages of this tree and the patched WLAN drivers (mt76, a higher release number than OpenWrt's, so apk keeps them), signed with [`openwrt-mango2-apk.pem`](openwrt-mango2-apk.pem):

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
