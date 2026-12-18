include $(TOPDIR)/rules.mk

PKG_NAME:=gl-upgrade
PKG_RELEASE:=1
PKG_LICENSE:=GPL-2.0-only
# in the target packages of this build: the openwrt-mango2 feed and the ImageBuilder carry them
PKG_FLAGS:=nonshared

include $(INCLUDE_DIR)/package.mk

define Package/gl-upgrade
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Online upgrade from GitHub or Gitea releases, signed with usign
  DEPENDS:=+usign +uclient-fetch +libustream-mbedtls +ca-bundle
  PKGARCH:=all
endef

define Package/gl-upgrade/description
  Checks the releases of a repository, downloads the sysupgrade image, checks
  its SHA256 and usign signature and flashes it. Off until switched on with
  "gl-upgrade enable". Repository and keys: /etc/gl-upgrade.conf and
  /etc/gl-upgrade.d (package mango2-release, or an image's own).
endef

define Package/luci-app-gl-upgrade
  SECTION:=luci
  CATEGORY:=LuCI
  SUBMENU:=3. Applications
  TITLE:=LuCI page System > Updates for gl-upgrade
  DEPENDS:=+gl-upgrade +luci-base +rpcd
  PKGARCH:=all
endef

define Build/Compile
endef

define Package/gl-upgrade/install
	$(INSTALL_DIR) $(1)/usr/sbin $(1)/lib/upgrade/keep.d
	$(INSTALL_BIN) ./files/usr/sbin/gl-upgrade $(1)/usr/sbin/
	$(INSTALL_DATA) ./files/lib/upgrade/keep.d/gl-upgrade $(1)/lib/upgrade/keep.d/
endef

define Package/luci-app-gl-upgrade/install
	$(INSTALL_DIR) $(1)/usr/libexec/rpcd $(1)/usr/share/luci/menu.d $(1)/usr/share/rpcd/acl.d \
		$(1)/www/luci-static/resources/view/system
	$(INSTALL_BIN) ./files/usr/libexec/rpcd/gl-upgrade $(1)/usr/libexec/rpcd/
	$(INSTALL_DATA) ./files/usr/share/luci/menu.d/luci-app-gl-upgrade.json $(1)/usr/share/luci/menu.d/
	$(INSTALL_DATA) ./files/usr/share/rpcd/acl.d/luci-app-gl-upgrade.json $(1)/usr/share/rpcd/acl.d/
	$(INSTALL_DATA) ./files/www/luci-static/resources/view/system/gl-upgrade.js \
		$(1)/www/luci-static/resources/view/system/
endef

$(eval $(call BuildPackage,gl-upgrade))
$(eval $(call BuildPackage,luci-app-gl-upgrade))
