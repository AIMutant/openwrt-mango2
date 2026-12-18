include $(TOPDIR)/rules.mk

PKG_NAME:=mango2-feed
PKG_RELEASE:=1
PKG_LICENSE:=GPL-2.0-only

include $(INCLUDE_DIR)/package.mk

# the release tag of this build (mango2/build.sh exports it); empty for a test build
MANGO2_FEED_TAG:=$(shell printf '%s' '$(MANGO2_VERSION)' | grep -Ex 'v[0-9]+\.[0-9]+\.[0-9]+-mango2\.[0-9]+(-rc[0-9]+)?')
PKG_FLAGS:=nonshared

define Package/mango2-feed
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Kernel modules of this build from the openwrt-mango2 package feed
  PKGARCH:=all
endef

define Package/mango2-feed/description
  The kernel of openwrt-mango2 is built here, so the kernel modules of the
  official OpenWrt feed do not fit it. This package points apk to the
  modules and target packages of this release on the openwrt-mango2 feed
  and turns the official target feed off. The other feeds stay OpenWrt's.
endef

define Build/Compile
endef

define Package/mango2-feed/install
	$(INSTALL_DIR) $(1)/etc/apk/repositories.d $(1)/etc/uci-defaults
	$(INSTALL_BIN) ./files/mango2-feed.defaults $(1)/etc/uci-defaults/20-mango2-feed
	$(if $(MANGO2_FEED_TAG), \
		echo 'https://aimutant.github.io/openwrt-mango2/$(MANGO2_FEED_TAG)/packages.adb' > $(1)/etc/apk/repositories.d/mango2.list, \
		echo '# test build: no feed of its own' > $(1)/etc/apk/repositories.d/mango2.list)
endef

$(eval $(call BuildPackage,mango2-feed))
