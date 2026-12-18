include $(TOPDIR)/rules.mk

PKG_NAME:=mango2-tools
PKG_RELEASE:=1
PKG_LICENSE:=GPL-2.0-only
# in the target packages of this build: the openwrt-mango2 feed and the ImageBuilder carry them
PKG_FLAGS:=nonshared

include $(INCLUDE_DIR)/package.mk

define Package/mango2-tools
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=GL.iNet GL-MG1300 self-test, hardware checks and USB power switch
  DEPENDS:=@TARGET_ramips_mt7621_DEVICE_glinet_gl-mg1300
  PKGARCH:=all
endef

define Package/mango2-tools/description
  mg1300-selftest checks a freshly flashed router (read-only), mg1300-hwtest
  helps to check the slide switch, LEDs and GPIOs, mg1300-usb-power switches
  the power of the USB port. Images built on openwrt-mango2 add checks to the
  self-test in /usr/share/mg1300/selftest.d.
endef

define Build/Compile
endef

define Package/mango2-tools/install
	$(INSTALL_DIR) $(1)/usr/sbin $(1)/usr/share/mg1300/selftest.d
	$(INSTALL_BIN) ./files/usr/sbin/mg1300-selftest ./files/usr/sbin/mg1300-hwtest \
		./files/usr/sbin/mg1300-usb-power $(1)/usr/sbin/
endef

$(eval $(call BuildPackage,mango2-tools))
