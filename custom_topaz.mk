#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)

# Inherit from topaz device
$(call inherit-product, device/lenovo/topaz/device.mk)

# Inherit some common PixelOS stuff.
$(call inherit-product, vendor/custom/config/common_full_tablet_wifionly.mk)

# Product identity of the stock 082 firmware (gen082_identity.mk)
include device/lenovo/topaz/gen082_identity.mk

PRODUCT_NAME := custom_topaz
PRODUCT_DEVICE := topaz
PRODUCT_MANUFACTURER := $(STOCK_MANUFACTURER)
PRODUCT_BRAND := $(STOCK_BRAND)
PRODUCT_MODEL := $(STOCK_MODEL)

PRODUCT_BRAND_FOR_ATTESTATION := $(STOCK_BRAND_FOR_ATTESTATION)
PRODUCT_DEVICE_FOR_ATTESTATION := $(STOCK_DEVICE_FOR_ATTESTATION)
PRODUCT_MANUFACTURER_FOR_ATTESTATION := $(STOCK_MANUFACTURER_FOR_ATTESTATION)
PRODUCT_MODEL_FOR_ATTESTATION := $(STOCK_MODEL_FOR_ATTESTATION)
PRODUCT_NAME_FOR_ATTESTATION := $(STOCK_NAME_FOR_ATTESTATION)

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="$(STOCK_BUILD_DESCRIPTION)" \
    BuildFingerprint=$(STOCK_BUILD_FINGERPRINT) \
    DeviceName=$(STOCK_DEVICE) \
    DeviceProduct=$(STOCK_NAME) \
    SystemDevice=$(STOCK_DEVICE) \
    SystemName=$(STOCK_NAME)

# The fingerprint above ends in release-keys, so the build tag has to say the same: user
# recovery refuses an OTA whose post-build tag differs from ro.build.tags (install.cpp), and
# the build would write test-keys for our test-key signed builds (it sets ro.build.tags with ?=).
PRODUCT_SYSTEM_PROPERTIES += \
    ro.build.tags=release-keys
# product/etc/build.prop carries its own ro.build.tags and is loaded last (Android and
# recovery prop.default), so it needs the same value or test-keys wins again.
PRODUCT_PRODUCT_PROPERTIES += \
    ro.build.tags=release-keys

# Lenovo customizations of the lapis tree (hardware/lenovo/custom)
$(call inherit-product-if-exists, hardware/lenovo/custom/custom.mk)
