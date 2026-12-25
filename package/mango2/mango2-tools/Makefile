include $(TOPDIR)/rules.mk

PKG_NAME:=mango2-tools
PKG_RELEASE:=2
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
  mango2-selftest checks a freshly flashed router (read-only), mango2-hwtest
  helps to check the slide switch, LEDs and GPIOs, mango2-usb-power switches
  the power of the USB port. Images built on openwrt-mango2 add checks to the
  self-test in /usr/share/mg1300/selftest.d or /usr/share/travelwrt/selftest.d. The tools were called mg1300-* in
  earlier images; those names still work.
endef

define Build/Compile
endef

define Package/mango2-tools/install
	$(INSTALL_DIR) $(1)/usr/sbin $(1)/usr/share/mg1300/selftest.d
	$(INSTALL_BIN) ./files/usr/sbin/mango2-selftest ./files/usr/sbin/mango2-hwtest \
		./files/usr/sbin/mango2-usb-power $(1)/usr/sbin/
	# the names of earlier images, for one more series
	$(LN) mango2-selftest $(1)/usr/sbin/mg1300-selftest
	$(LN) mango2-hwtest $(1)/usr/sbin/mg1300-hwtest
	$(LN) mango2-usb-power $(1)/usr/sbin/mg1300-usb-power
endef

$(eval $(call BuildPackage,mango2-tools))
