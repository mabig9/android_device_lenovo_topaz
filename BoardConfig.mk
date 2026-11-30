#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/lenovo/topaz

# Inherit from the common SM8650 board configuration.
include device/lenovo/sm8650-common/BoardConfigCommon.mk

# Board values of the stock 082 images
include $(DEVICE_PATH)/BoardConfig082.mk

# Kernel, modules, dtb and dtbo of the stock 082 firmware (topaz-kernel)
KERNEL_PATH := device/lenovo/topaz-kernel

TARGET_FORCE_PREBUILT_KERNEL := true
# 082 kernel release 6.1.157-android14-11 (system_dlkm/lib/modules)
TARGET_KERNEL_VERSION := 6.1
TARGET_PREBUILT_KERNEL := $(KERNEL_PATH)/prebuilt/kernel

# The dtb is the 082 one with its six region strings changed ROW -> PRC,
# byte-identical to the vendor_boot LTBox installed on this PRC board.
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_PREBUILT_DTBIMAGE_DIR := $(KERNEL_PATH)/dtb
BOARD_PREBUILT_DTBOIMAGE := $(KERNEL_PATH)/dtbo.img

KERNEL_MODULES_DIR := $(KERNEL_PATH)/modules

# GKI modules in system_dlkm/lib/modules/<kernel release>/ like the 082
# system_dlkm (its system_dlkm_modprobe.sh reads lib/modules/*/modules.load).
# Kept off BOARD_SYSTEM_KERNEL_MODULES, so the vendor modules.dep no longer
# lists the GKI modules either (082 vendor_dlkm does not).
TOPAZ_KERNEL_RELEASE := 6.1.157-android14-11-g82d681c9b06b-ab14634535
BOARD_KERNEL_MODULE_DIRS := $(TOPAZ_KERNEL_RELEASE)
BOARD_SYSTEM_KERNEL_MODULES_$(TOPAZ_KERNEL_RELEASE) := $(shell find $(KERNEL_MODULES_DIR)/system_dlkm -name '*.ko' 2>/dev/null)
BOARD_SYSTEM_KERNEL_MODULES_LOAD_$(TOPAZ_KERNEL_RELEASE) := $(strip $(foreach m,$(shell cat $(KERNEL_MODULES_DIR)/system_dlkm/modules.load),$(notdir $(m))))

BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(wildcard $(KERNEL_MODULES_DIR)/vendor_boot/*.ko)
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_BLOCKLIST_FILE := $(KERNEL_MODULES_DIR)/vendor_boot/modules.blocklist
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(shell cat $(KERNEL_MODULES_DIR)/vendor_boot/modules.load))
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := $(strip $(shell cat $(KERNEL_MODULES_DIR)/vendor_boot/modules.load.recovery))

BOARD_VENDOR_KERNEL_MODULES := $(wildcard $(KERNEL_MODULES_DIR)/vendor_dlkm/*.ko)
BOARD_VENDOR_KERNEL_MODULES_BLOCKLIST_FILE := $(KERNEL_MODULES_DIR)/vendor_dlkm/modules.blocklist
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(strip $(shell cat $(KERNEL_MODULES_DIR)/vendor_dlkm/modules.load))

# Verified Boot
# pvmfw is the stock one (proprietary-firmware.txt, same file). The bootloader
# looks for its hash descriptor in the vbmeta chain and marks the slot
# unbootable without it.
# Like the stock 082 vbmeta_system (GEN082_AVB_VBMETA_SYSTEM_HASH_PARTITIONS),
# take it from the unsigned 082 pvmfw.img footer into vbmeta_system.
BOARD_AVB_MAKE_VBMETA_SYSTEM_IMAGE_ARGS += --include_descriptors_from_image $(KERNEL_PATH)/pvmfw.img

# Security patch levels: follow the PixelOS platform patch. The 082 values
# (BoardConfig082.mk, 2025-01-05) are lower than what the device already
# reported to KeyMint (2026-08-05 on the earlier build), and KeyMint rejects
# keys after a patch level downgrade.
BOOT_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
VENDOR_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)

# Properties (stock 082 build.prop of each partition)
TARGET_ODM_PROP += $(DEVICE_PATH)/odm.prop
TARGET_PRODUCT_PROP += $(DEVICE_PATH)/product.prop
TARGET_SYSTEM_EXT_PROP += $(DEVICE_PATH)/system_ext.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Assert
TARGET_OTA_ASSERT_DEVICE := topaz,TB710FU

# Display (082 vendor.display.lcd_density / ro.sf.lcd_density 400)
TARGET_SCREEN_DENSITY := 400

# Recovery: the Novatek touch reports portrait coordinates on the landscape
# panel (verified with the TB710FU TWRP)
TARGET_RECOVERY_DEFAULT_TOUCH_ROTATION := ROTATION_RIGHT

# SEPolicy
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/private

# SELinux is enforcing, debug builds included. TOPAZ_PERMISSIVE=true makes a
# build permissive again for bring-up (honored on userdebug/eng only).
ifeq ($(TOPAZ_PERMISSIVE),true)
BOARD_BOOTCONFIG += androidboot.selinux=permissive
endif

# Include the proprietary files BoardConfig.
include vendor/lenovo/topaz/BoardConfigVendor.mk

# Optional customizations (hardware/lenovo/custom), when present
-include hardware/lenovo/custom/BoardConfigCustom.mk
