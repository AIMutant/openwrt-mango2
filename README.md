# openwrt-mango2

**OpenWrt for the GL.iNet GL-MG1300 (Mango 2): plain, or with [TravelWrt](https://github.com/AIMutant/travelwrt) ready to use.**

> [!NOTE]
> This is the **GL-MG1300 "Mango 2"** (MT7621, dual-band Wi-Fi). It is **not** the older **GL-MT300N-V2 "Mango v2"** (MT7628, 2.4 GHz only), which upstream OpenWrt supports already. The label on the bottom says GL-MG1300.

## Features

- **[OpenWrt 25.12.7](mango2/README.md#what-differs-from-openwrt)** with the device support for the Mango 2 and few changes
- **[OpenWrt's own kernel modules](mango2/README.md#packages-and-kernel-modules)** fit; packages install with `apk`
- **[Online upgrade](https://github.com/AIMutant/travelwrt/blob/main/docs/10-online-upgrade.md)** with [signed releases](https://github.com/AIMutant/travelwrt/blob/main/docs/10-online-upgrade.md#signed-releases)
- **[Self-test and hardware test](https://github.com/AIMutant/travelwrt/blob/main/docs/04-test.md)** on the router
- **[Crash log](mango2/README.md#crash-log)** that survives a restart

## Which image

| Image | What it is |
|---|---|
| `mango2-openwrt-<version>.bin` | plain OpenWrt; [TravelWrt](https://github.com/AIMutant/travelwrt) can be [added later](https://github.com/AIMutant/travelwrt/blob/main/docs/03-flash.md#way-a-the-installer) |
| `mango2-travelwrt-<version>.bin` | OpenWrt with [TravelWrt](https://github.com/AIMutant/travelwrt) ready to use: Wi-Fi uplink, tunnels, kill switch, failover, guest Wi-Fi ([features](https://github.com/AIMutant/travelwrt#features)) |

[All files of a release](mango2/README.md#files-of-a-release)

## Installation

> [!WARNING]
> Flashing replaces the firmware of your router. Always make the backup first: the `factory` partition with the Wi-Fi calibration cannot be recreated.

1. **[Back up](https://github.com/AIMutant/travelwrt/blob/main/docs/01-backup.md)** the original firmware.
2. **[Download](https://github.com/AIMutant/travelwrt/blob/main/docs/02-download.md)** an image from the [releases](../../releases) and check its signature.
3. **[Flash](https://github.com/AIMutant/travelwrt/blob/main/docs/03-flash.md)** it without keeping the old settings.
4. **Open the router:** `http://192.168.1.1` with plain OpenWrt, `http://192.168.8.1` with TravelWrt, and set a password.
5. **[Test](https://github.com/AIMutant/travelwrt/blob/main/docs/04-test.md)** the router with `mango2-selftest` (`mg1300-selftest` in images up to mango2.4).

## Documentation

[Documentation](https://github.com/AIMutant/travelwrt/blob/main/docs/README.md) · [FAQ](https://github.com/AIMutant/travelwrt/blob/main/docs/05-faq.md) · [openwrt-mango2 in detail](mango2/README.md) · [Build it yourself](mango2/README.md#build) · [Changelog](CHANGELOG.md)

## Breaking changes

| Release | Change |
|---|---|
| `v25.12.7-mango2.4` | With TravelWrt, the first Wi-Fi after a flash is called `TravelWrt-XXXX` instead of `Mango2-XXXX` |
| `v25.12.7-mango2.3` | With TravelWrt, the first Wi-Fi has the password `TravelWrt` instead of `mango2setup` |
| `v25.12.7-mango2.1` | The image files have new names; from `v25.12.7-mango2.1-rc1` flash once by hand |

## Background

Upstream OpenWrt has no image for the GL-MG1300, and GL.iNet's own firmware for it is based on OpenWrt 22.03 ([what it contains](https://github.com/AIMutant/travelwrt/blob/main/docs/21-stock-firmware-analysis.md)). Kovasky Buezo brought plain OpenWrt to the router and wrote about it: [Vanilla OpenWrt on the GL.iNet Mango 2](https://kovasky.me/blogs/glinet_mango2_vanilla_openwrt/).

This repository continues that work: it is the source tree of an OpenWrt release with the [commits the Mango 2 needs](mango2/README.md#what-differs-from-openwrt) on top. The travel functions are a project of their own, [TravelWrt](https://github.com/AIMutant/travelwrt), so that they also run on other routers.

Sources:

- [OpenWrt](https://openwrt.org/) and its [source code](https://github.com/openwrt/openwrt)
- [Original repository of the device support](https://git.agrajag.cloud/Agrajag.cloud/openwrt-gl-mg1300) (GPL-2.0)

## Contributing

- **Test on real hardware** and post the result of `mango2-selftest` (`mg1300-selftest` in images up to mango2.4) in the [issues](../../issues). Remove passwords, keys and MAC addresses first.
- **Device support, images and online upgrade** belong here; pages and travel functions belong to [TravelWrt](https://github.com/AIMutant/travelwrt/issues).
- **Pull requests** are welcome. [How to build and test](mango2/README.md#build).
- **Report security problems** privately, as described in [SECURITY.md](SECURITY.md).

### Credits

- **Kovasky Buezo**: device tree, image definition, the mt76 patches and the analysis of GL.iNet's firmware. Many thanks!
- **Felix Fietkau**: the `board.json` backport.
- **The OpenWrt project**, which all of this is built on.

## Disclaimer

This is an independent community project, not affiliated with GL.iNet or OpenWrt. Much of it was written with AI assistance. Flashing firmware can make a router unusable: use it at your own risk, without any warranty.

It might also kill your cat, take over the world or run off with your wife. None of this has been observed in testing so far. 😉

## License

GPL-2.0, see [COPYING](COPYING).
