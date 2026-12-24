# Changelog

What changed in each release of openwrt-mango2, newest first. The changes of TravelWrt, which `mango2-travelwrt.bin` contains, are in [its changelog](https://github.com/AIMutant/travelwrt/blob/main/CHANGELOG.md). Release candidates (`-rcN`) are test builds for the release named before the suffix.

## v25.12.7-mango2.4

This release updates TravelWrt to `v25.12.7-mg1300.6`, which makes saving reliable again, and adds the version to the names of the image files.

### Changed

- **TravelWrt `v25.12.7-mg1300.6`** in `mango2-travelwrt`: one way of saving on all settings pages, and clearer texts ([release notes](https://github.com/AIMutant/travelwrt/releases/tag/v25.12.7-mg1300.6)).
- **Version in the file names:** `mango2-travelwrt-v25.12.7-mango2.4.bin` and `mango2-openwrt-v25.12.7-mango2.4.bin`. The same images are also there under the names without it, for the online upgrade of older images.

### Fixed

- **Saving in `mango2-travelwrt`:** *Save & Apply* works again on *My Wi-Fi*, for the address range and for the WAN port. After a fresh flash without a cable the router could become unreachable at the next restart ([TravelWrt #294](https://github.com/AIMutant/travelwrt/issues/294)).

### Notes

- **Breaking:** in `mango2-travelwrt` the first Wi-Fi after a fresh flash is called `TravelWrt-XXXX` instead of `Mango2-XXXX`. The password stays `TravelWrt`. An update with *Keep Settings* keeps the name.

## v25.12.7-mango2.3

This release updates TravelWrt to `v25.12.7-mg1300.5` with its new *Tunnels* page and extends the self-test.

### New

- **Self-test:** `mg1300-selftest` checks that the router hands out IP addresses on the LAN.

### Changed

- **TravelWrt `v25.12.7-mg1300.5`** in `mango2-travelwrt.bin`: one page for all tunnels, with OpenVPN, OpenConnect, IKEv2, ZeroTier and Tor as optional packages ([release notes](https://github.com/AIMutant/travelwrt/releases/tag/v25.12.7-mg1300.5)).

### Notes

- **Breaking:** in `mango2-travelwrt.bin` the first Wi-Fi after a fresh flash (`Mango2-XXXX`) has the password `TravelWrt` instead of `mango2setup`. TravelWrt's other breaking changes are in its release notes.
- **Known issue** in `mango2-travelwrt.bin`: *Save & Apply* on *My Wi-Fi* changes nothing, and after a fresh flash without a cable the router can become unreachable ([TravelWrt #294](https://github.com/AIMutant/travelwrt/issues/294)). Fixed in `v25.12.7-mango2.4`.

## v25.12.7-mango2.2

This release adds a crash log that survives a restart and updates TravelWrt to `v25.12.7-mg1300.4`.

### New

- **Crash log:** after a kernel crash the router keeps the kernel's last messages in RAM (ramoops). `mg1300-selftest` says whether there is such a log. [Crash log](README.md#crash-log)

### Changed

- **TravelWrt `v25.12.7-mg1300.4`** in `mango2-travelwrt.bin`, with the packages under their new names `travelwrt-*` ([release notes](https://github.com/AIMutant/travelwrt/releases/tag/v25.12.7-mg1300.4)).

### Fixed

- The start page of the package feed showed an error (404).

### Notes

- No breaking changes.
- **Known issue** in `mango2-travelwrt.bin`: *Save & Apply* on *My Wi-Fi* changes nothing, and after a fresh flash without a cable the router can become unreachable ([TravelWrt #294](https://github.com/AIMutant/travelwrt/issues/294)). Fixed in `v25.12.7-mango2.4`.

## v25.12.7-mango2.1

This release moves to OpenWrt 25.12.7 and offers two images: plain OpenWrt, and OpenWrt with TravelWrt ready to use.

### New

- **OpenWrt 25.12.7** as the base.
- **Two images:** `mango2-openwrt.bin` is plain OpenWrt, `mango2-travelwrt.bin` contains [TravelWrt](https://github.com/AIMutant/travelwrt) `v25.12.7-mg1300.2`.

### Changed

- The page *System ➔ Updates* is easier to read and shows the release date in local time.
- `mg1300-selftest` warns when less than 16 MB of RAM are available.

### Notes

- **Breaking:** the image files have new names. From `v25.12.7-mango2.1-rc1` the online upgrade does not find them; flash once by hand.
- **Known issue** in `mango2-travelwrt.bin`: *Save & Apply* on *My Wi-Fi* changes nothing, and after a fresh flash without a cable the router can become unreachable ([TravelWrt #294](https://github.com/AIMutant/travelwrt/issues/294)). Fixed in `v25.12.7-mango2.4`.

## v25.12.6-mango2.1

The first release as openwrt-mango2: OpenWrt 25.12.6 for the GL.iNet GL-MG1300 (Mango 2).

### New

- **Device support** for the GL-MG1300: flash, both radios, ports, LEDs, slide switch, reset button and USB.
- **Tools:** online upgrade, self-test and hardware test.
- **For developers:** kernel modules from OpenWrt's own feed, ImageBuilder and SDK.

### Notes

- The image to flash is `openwrt-ramips-mt7621-glinet_gl-mg1300-squashfs-sysupgrade.bin`.
- Superseded by the releases for OpenWrt 25.12.7.
