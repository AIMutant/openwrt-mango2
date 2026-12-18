include $(TOPDIR)/rules.mk

PKG_NAME:=mango2wrt-release
PKG_RELEASE:=1
PKG_LICENSE:=GPL-2.0-only

include $(INCLUDE_DIR)/package.mk

define Package/mango2wrt-release
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Where gl-upgrade finds mango2wrt releases, and their signing key
  DEPENDS:=+gl-upgrade
  PKGARCH:=all
endef

define Package/mango2wrt-release/description
  /etc/gl-upgrade.conf pointing to the releases of AIMutant/openwrt-mango2 and the
  public usign key they are signed with. An image built on mango2wrt leaves
  this package out and brings its own.
endef

define Package/mango2wrt-release/conffiles
/etc/gl-upgrade.conf
endef

define Build/Compile
endef

define Package/mango2wrt-release/install
	$(INSTALL_DIR) $(1)/etc/gl-upgrade.d
	$(INSTALL_CONF) ./files/etc/gl-upgrade.conf $(1)/etc/
	$(INSTALL_DATA) ./files/etc/gl-upgrade.d/mango2wrt.pub $(1)/etc/gl-upgrade.d/
endef

$(eval $(call BuildPackage,mango2wrt-release))
