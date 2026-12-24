# Changelog

What changed in each release of openwrt-mango2, newest first. The changes of TravelWrt, which `mango2-travelwrt.bin` contains, are in [its changelog](https://github.com/AIMutant/travelwrt/blob/main/CHANGELOG.md). Release candidates (`-rcN`) are test builds for the release named before the suffix.

## v25.12.7-mango2.4

### Fixed

- `mango2-travelwrt`: saving works again on *My Wi-Fi* and for the address range and the WAN port. In `v25.12.7-mango2.3` *Save & Apply* changed nothing there, and after a fresh flash without a cable the router could become unreachable at the next restart ([TravelWrt #294](https://github.com/AIMutant/travelwrt/issues/294)).

### Changed

- The images carry the version in their file names: `mango2-travelwrt-v25.12.7-mango2.4.bin`, `mango2-openwrt-v25.12.7-mango2.4.bin`. The names without it stay in the releases for the online upgrade of older images.
- `mango2-travelwrt` carries TravelWrt `v25.12.7-mg1300.6`: one way of saving on all settings pages, clearer texts ([its changelog](https://github.com/AIMutant/travelwrt/blob/main/CHANGELOG.md#v25127-mg13006)).

### Breaking changes

- `mango2-travelwrt`: the first Wi-Fi after a fresh flash is called `TravelWrt-XXXX` instead of `Mango2-XXXX`; the password stays `TravelWrt`. An update with *Keep Settings* keeps the name.

## v25.12.7-mango2.3

### New

- `mg1300-selftest` checks that the router hands out IP addresses on the LAN.
- The notes of a release list its changes, breaking changes and pull requests; old release candidates are removed after a release.

### Changed

- `mango2-travelwrt.bin` carries TravelWrt `v25.12.7-mg1300.5`: the page *Tunnels*, and `TravelWrt` as the password of the first Wi-Fi after a flash ([its changelog](https://github.com/AIMutant/travelwrt/blob/main/CHANGELOG.md#v25127-mg13005)).

### Breaking changes

- `mango2-travelwrt.bin`: the first Wi-Fi after a fresh flash (`Mango2-XXXX`) has the password `TravelWrt` instead of `mango2setup`. TravelWrt's other breaking changes are in its changelog.

## v25.12.7-mango2.2

### New

- **Crash log that survives a restart:** after a kernel crash the router keeps the kernel's last messages in RAM (ramoops); `mg1300-selftest` says whether there is such a log.

### Changed

- `mango2-travelwrt.bin` carries TravelWrt's packages under their new names (`travelwrt-*`).

### Fixed

- The start page of the package feed showed an error (404).

### Breaking changes

- None known.

## v25.12.7-mango2.1

### New

- OpenWrt 25.12.7.
- Two images per release under short names: `mango2-openwrt.bin` (plain OpenWrt) and `mango2-travelwrt.bin` (with TravelWrt).

### Changed

- The page *System ➔ Updates* is easier to read and shows the release date in local time.
- `mg1300-selftest` warns about RAM below 16 MB available.

### Breaking changes

- The image files have new names. From `v25.12.7-mango2.1-rc1` the online upgrade does not find them: flash once by hand.

## v25.12.6-mango2.1

The first release as openwrt-mango2.

### New

- OpenWrt 25.12.6 with the device support for the GL-MG1300: flash, both radios, ports, LEDs, slide switch, reset button, USB.
- Online upgrade, self-test and hardware test; kernel modules from OpenWrt's own feed; ImageBuilder and SDK.

### Breaking changes

- None known.
