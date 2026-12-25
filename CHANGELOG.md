# Changelog

What changed in each release of openwrt-mango2, newest first. The changes of TravelWrt, which `mango2-travelwrt.bin` contains, are in [its changelog](https://github.com/AIMutant/travelwrt/blob/main/CHANGELOG.md). Release candidates (`-rcN`) are test builds for the release named before the suffix.

## Unreleased

Updates TravelWrt to `v25.12.7-travelwrt.7`, whose internal names are `travelwrt`; settings are taken over by themselves. Make a backup before you update.

### Breaking changes

- [TravelWrt #315](https://github.com/AIMutant/travelwrt/pull/315): TravelWrt's commands, services, settings and files are called `travelwrt` instead of `mg1300`; own scripts need the new names ([table](https://github.com/AIMutant/travelwrt/blob/main/docs/03-flash.md#the-rename-from-mg1300-to-travelwrt))

### Changes

- [#35](../../pull/35): the router's tools are called `mango2-selftest`, `mango2-hwtest` and `mango2-usb-power`; the `mg1300-*` names still work. TravelWrt's internal names become `travelwrt` ([TravelWrt #303](https://github.com/AIMutant/travelwrt/issues/303)): [#33](../../pull/33) takes its release tags `-travelwrt.N`, [#34](../../pull/34) finds its files under the new names

### Known issues

- Not yet tested on hardware: this update with and without keeping the settings, and the way back

## v25.12.7-mango2.4

Updates TravelWrt to `v25.12.7-mg1300.6`, which makes saving reliable again. The image files now carry the version in their names.

### Breaking changes

- [TravelWrt #302](https://github.com/AIMutant/travelwrt/pull/302): with TravelWrt, the first Wi-Fi after a fresh flash is called `TravelWrt-XXXX` instead of `Mango2-XXXX`; the password stays `TravelWrt`

### Changes

- [#27](../../pull/27): the version is in the names of the image files; the names without it stay for the online upgrade of older images
- TravelWrt `v25.12.7-mg1300.6` ([release notes](https://github.com/AIMutant/travelwrt/releases/tag/v25.12.7-mg1300.6))

### Fixes

- [TravelWrt #296](https://github.com/AIMutant/travelwrt/pull/296): with TravelWrt, *Save & Apply* works again on *My Wi-Fi*, for the address range and for the WAN port (fixes [TravelWrt #294](https://github.com/AIMutant/travelwrt/issues/294))

## v25.12.7-mango2.3

Updates TravelWrt to `v25.12.7-mg1300.5` with its new *Tunnels* page, and extends the self-test.

### Breaking changes

- [TravelWrt #287](https://github.com/AIMutant/travelwrt/pull/287): with TravelWrt, the first Wi-Fi after a fresh flash has the password `TravelWrt` instead of `mango2setup` (fixes [TravelWrt #286](https://github.com/AIMutant/travelwrt/issues/286))

### New

- [#20](../../pull/20): `mg1300-selftest` checks that the router hands out IP addresses on the LAN

### Changes

- TravelWrt `v25.12.7-mg1300.5` ([release notes](https://github.com/AIMutant/travelwrt/releases/tag/v25.12.7-mg1300.5))

### Known issues

- With TravelWrt, *Save & Apply* on *My Wi-Fi* changes nothing, and after a fresh flash without a cable the router can become unreachable ([TravelWrt #294](https://github.com/AIMutant/travelwrt/issues/294)). Fixed in `v25.12.7-mango2.4`.

## v25.12.7-mango2.2

Adds a crash log that survives a restart, and updates TravelWrt to `v25.12.7-mg1300.4`.

### Breaking changes

- None.

### New

- [#19](../../pull/19): after a kernel crash the router keeps the kernel's last messages in RAM; `mg1300-selftest` reports them (fixes [#9](../../issues/9))

### Changes

- [#18](../../pull/18): TravelWrt `v25.12.7-mg1300.4` with the new package names `travelwrt-*` ([release notes](https://github.com/AIMutant/travelwrt/releases/tag/v25.12.7-mg1300.4))

### Fixes

- [#17](../../pull/17): the start page of the package feed showed an error (404)

### Known issues

- With TravelWrt, *Save & Apply* on *My Wi-Fi* changes nothing, and after a fresh flash without a cable the router can become unreachable ([TravelWrt #294](https://github.com/AIMutant/travelwrt/issues/294)). Fixed in `v25.12.7-mango2.4`.

## v25.12.7-mango2.1

Moves to OpenWrt 25.12.7 and offers two images: plain OpenWrt, and OpenWrt with TravelWrt ready to use.

### Breaking changes

- [#15](../../pull/15): the image files have new names. From `v25.12.7-mango2.1-rc1` the online upgrade does not find them; flash once by hand.

### New

- [#15](../../pull/15): two images, `mango2-openwrt.bin` (plain) and `mango2-travelwrt.bin` (with TravelWrt `v25.12.7-mg1300.2`)

### Changes

- [#10](../../pull/10): based on OpenWrt 25.12.7
- [#11](../../pull/11): the page *System ➔ Updates* is easier to read and shows the release date in local time
- [#6](../../pull/6): `mg1300-selftest` warns when less than 16 MB of RAM are available

### Known issues

- With TravelWrt, *Save & Apply* on *My Wi-Fi* changes nothing, and after a fresh flash without a cable the router can become unreachable ([TravelWrt #294](https://github.com/AIMutant/travelwrt/issues/294)). Fixed in `v25.12.7-mango2.4`.

## v25.12.6-mango2.1

The first release as openwrt-mango2: OpenWrt 25.12.6 for the GL.iNet GL-MG1300 (Mango 2). The image to flash is `openwrt-ramips-mt7621-glinet_gl-mg1300-squashfs-sysupgrade.bin`.

### Breaking changes

- None.

### New

- Device support for the GL-MG1300: flash, both radios, ports, LEDs, slide switch, reset button and USB
- Online upgrade, self-test and hardware test
- [#2](../../pull/2), [#4](../../pull/4): OpenWrt's own kernel modules fit; ImageBuilder and SDK for developers
