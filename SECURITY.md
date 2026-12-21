# Security policy

## Supported versions

Only the latest release of this repository is supported. Security fixes of OpenWrt itself arrive with the next pinned OpenWrt release.

## Reporting a vulnerability

Please do not open a public issue. Use GitHub's private reporting: **Security → Report a vulnerability** on this repository.

Include the release version, what you found and how to reproduce it. Do not include real keys, passwords or serial numbers.

## Scope

In scope: what this repository adds to OpenWrt: the device support of the GL-MG1300, the packages in `package/mango2/` (self-test, online upgrade, release source, feed), `mango2/`, the CI workflows, the releases with both images (plain and TravelWrt), the package feed and its signing. TravelWrt's own packages: [AIMutant/travelwrt](https://github.com/AIMutant/travelwrt/security).

Out of scope: vulnerabilities in OpenWrt, the Linux kernel or packages themselves; report those to OpenWrt (https://openwrt.org/contact). The travel-router functions are in TravelWrt.
