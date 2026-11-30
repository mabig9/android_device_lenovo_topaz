#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

TARGET_IS_TABLET := true

# AAPT
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi

# Boot animation (panel 3200x2000, natively landscape)
TARGET_SCREEN_HEIGHT := 2000
TARGET_SCREEN_WIDTH := 3200

# Carrier
PRODUCT_VENDOR_PROPERTIES += \
    ro.carrier=wifi-only

# Lenovo apps and settings (hardware/lenovo and lenovo/)
PRODUCT_PACKAGES += \
    DolbyVisionService \
    LenovoParts \
    LunarisDolby \
    PenService \
    VideoMotion \
    ZuiKeyboardUpdate \
    ZuiKeyboardUpdateOlympia \
    lenovo-input

# Updater: TB710FU SourceForge folder instead of the TB520FU one (overlay/UpdaterTopazResTarget)
PRODUCT_PACKAGES += \
    UpdaterTopazResTarget

# WiFi Display (Miracast): the 082 QTI session with the compat shims and the
# QTI display config clients built from source
PRODUCT_PACKAGES += \
    libdisplayconfig.system.qti \
    libgui_shim \
    libinput_shim \
    vendor.display.config@2.0 \
    vendor.qti.hardware.display.config-V5-ndk \
    vendor.qti.hardware.display.config-V16-ndk

PRODUCT_SYSTEM_EXT_PROPERTIES += \
    persist.debug.wfd.enable=1 \
    persist.sys.wfd.virtual=0

# Display configuration (082 system/etc/display_hdr.xml)
PRODUCT_COPY_FILES += \
    device/lenovo/topaz/configs/displayconfig-system/display_hdr.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/displayconfig/display_hdr.xml

# Init (dtb region for the updater)
PRODUCT_PACKAGES += \
    init.lenovo.region.rc \
    init.lenovo.region.sh

# Refuses an update whose vendor_boot dtb is for the other board region (PRC
# package on a ROW board or the other way round), which the locked bootloader
# would power off at boot; see postinstall/topaz_region_check.cpp. Not
# optional: if it fails, update_engine keeps the current slot.
AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system_ext=true \
    POSTINSTALL_PATH_system_ext=bin/topaz_region_check \
    FILESYSTEM_TYPE_system_ext=ext4 \
    POSTINSTALL_OPTIONAL_system_ext=false

PRODUCT_PACKAGES += \
    topaz_region_check

# Overlays (lapis tree with the 082 values)
PRODUCT_ENFORCE_RRO_TARGETS := *
PRODUCT_PACKAGES += \
    FrameworksResTarget \
    PenServiceResTarget \
    SettingsProviderResTarget \
    SettingsResTarget \
    SystemUIResTarget \
    TopazWifiResTarget \
    ZuiUDeviceResTarget

# Recovery: the flashless NT36532 touch IC needs its firmware in recovery
PRODUCT_COPY_FILES += \
    $(foreach f,fw mp,vendor/lenovo/topaz/proprietary/vendor/firmware/novatek_ts_$(f).bin:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/novatek_ts_$(f).bin)

# Recovery: ADSP loader modules for init.recovery.qcom.rc (no lib/ in the
# destination: PRODUCT_COPY_FILES rejects ELF files under bin/ and lib/)
RECOVERY_ADSP_MODULES := q6_pdr_dlkm q6_notifier_dlkm snd_event_dlkm gpr_dlkm spf_core_dlkm adsp_loader_dlkm
PRODUCT_COPY_FILES += \
    $(foreach m,$(RECOVERY_ADSP_MODULES),device/lenovo/topaz-kernel/modules/vendor_dlkm/$(m).ko:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/modules/$(m).ko)

# Shipping API level and characteristics of the stock 082 firmware
include device/lenovo/topaz/gen082_product.mk

# Health (health/: QTI healthd-ext with the Lenovo charge limits)
PRODUCT_PACKAGES += \
    android.hardware.health-service.lenovo \
    android.hardware.health-service.lenovo_recovery

# Sensors (AOSP multi-HAL with the 082 QSH sub-HAL, sensors.qsh.so)
PRODUCT_PACKAGES += \
    android.hardware.sensors-service.multihal \
    sensors.dynamic_sensor_hal

# Input device configurations (stock 082, configs/)
include device/lenovo/topaz/configs/input.mk

# Overlays (stock 082 vendor overlays, rro_overlays/)
include device/lenovo/topaz/rro_overlays/overlays.mk

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    device/lenovo/topaz \
    device/lenovo/topaz/lenovo/DolbyVisionService \
    device/lenovo/topaz/lenovo/KeyboardUpdate \
    device/lenovo/topaz/lenovo/PenService \
    hardware/lenovo

# VINTF
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += device/lenovo/topaz/vintf/device_framework_matrix.xml

# Bring-up builds
ifeq ($(TOPAZ_DEBUG),true)
$(call inherit-product, device/lenovo/topaz/debug/topaz-debug.mk)
endif

# Inherit from the common SM8650 configuration.
$(call inherit-product, device/lenovo/sm8650-common/common.mk)

# Inherit from the proprietary files makefile.
$(call inherit-product, vendor/lenovo/topaz/topaz-vendor.mk)
