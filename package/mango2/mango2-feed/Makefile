include $(TOPDIR)/rules.mk

PKG_NAME:=mango2-feed
PKG_RELEASE:=1
PKG_LICENSE:=GPL-2.0-only

include $(INCLUDE_DIR)/package.mk
include $(INCLUDE_DIR)/kernel.mk

# the release tag of a full build (mango2/build.sh exports it); empty for any other build, whose
# kernel is not OpenWrt's
MANGO2_FEED_TAG:=$(shell printf '%s' '$(MANGO2_FEED_TAG)' | grep -Ex 'v[0-9]+\.[0-9]+\.[0-9]+-mango2\.[0-9]+(-rc[0-9]+)?')
PKG_FLAGS:=nonshared

define Package/mango2-feed
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Package feed of openwrt-mango2 and OpenWrt's kernel module feed
  PKGARCH:=all
endef

define Package/mango2-feed/description
  The kernel of an openwrt-mango2 release is OpenWrt's (same configuration,
  same hash), so OpenWrt's kernel modules fit it. This package adds OpenWrt's
  kernel module feed, which an image built outside OpenWrt's build hosts
  does not list, and the openwrt-mango2 feed of this release with the
  packages of this tree and the patched WLAN drivers.
endef

define Build/Compile
endef

define Package/mango2-feed/install
	$(INSTALL_DIR) $(1)/etc/apk/repositories.d $(1)/etc/uci-defaults $(1)/usr/share/mango2
	$(INSTALL_BIN) ./files/mango2-feed.defaults $(1)/etc/uci-defaults/20-mango2-feed
	echo '$(LINUX_VERSION)-$(LINUX_RELEASE)-$(LINUX_VERMAGIC)' > $(1)/usr/share/mango2/kmods
	$(if $(MANGO2_FEED_TAG), \
		echo 'https://aimutant.github.io/openwrt-mango2/$(MANGO2_FEED_TAG)/packages.adb' > $(1)/etc/apk/repositories.d/mango2.list, \
		echo '# test build: no feed of its own' > $(1)/etc/apk/repositories.d/mango2.list)
endef

$(eval $(call BuildPackage,mango2-feed))
