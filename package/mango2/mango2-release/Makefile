include $(TOPDIR)/rules.mk

PKG_NAME:=mango2-release
PKG_RELEASE:=1
PKG_LICENSE:=GPL-2.0-only
# in the target packages of this build: the openwrt-mango2 feed and the ImageBuilder carry them
PKG_FLAGS:=nonshared

include $(INCLUDE_DIR)/package.mk

define Package/mango2-release
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Where gl-upgrade finds openwrt-mango2 releases, and their signing key
  DEPENDS:=+gl-upgrade
  PKGARCH:=all
endef

define Package/mango2-release/description
  /etc/gl-upgrade.conf pointing to the releases of AIMutant/openwrt-mango2 and the
  public usign key they are signed with. An image built on openwrt-mango2 leaves
  this package out and brings its own.
endef

define Package/mango2-release/conffiles
/etc/gl-upgrade.conf
endef

define Build/Compile
endef

define Package/mango2-release/install
	$(INSTALL_DIR) $(1)/etc/gl-upgrade.d
	$(INSTALL_CONF) ./files/etc/gl-upgrade.conf $(1)/etc/
	$(INSTALL_DATA) ./files/etc/gl-upgrade.d/mango2.pub $(1)/etc/gl-upgrade.d/
	$(INSTALL_DIR) $(1)/etc/uci-defaults
	$(INSTALL_BIN) ./files/etc/uci-defaults/49-mango2-image-name $(1)/etc/uci-defaults/
endef

$(eval $(call BuildPackage,mango2-release))
