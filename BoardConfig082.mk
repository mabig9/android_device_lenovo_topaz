#
# Generated from the stock
# TB710FU_ROW_OPEN_USER_Q00019.0_A16_ZUI_17.5.04.082_ST_260817 images. Do not edit:
# BoardConfig.mk overrides values where needed.
#

# Platform (vendor build.prop ro.board.platform / ro.product.board)
TARGET_BOARD_PLATFORM := pineapple
TARGET_BOOTLOADER_BOARD_NAME := pineapple

# Partition sizes (GPT)
BOARD_BOOTIMAGE_PARTITION_SIZE := 100663296  # boot_a, gpt_main4.bin
BOARD_DTBOIMG_PARTITION_SIZE := 25165824  # dtbo_a, gpt_main4.bin
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608  # init_boot_a, gpt_main4.bin
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 104857600  # recovery_a, gpt_main4.bin
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 100663296  # vendor_boot_a, gpt_main4.bin
# vbmeta_a 65536, vbmeta_system_a 65536, pvmfw_a 1048576, metadata 67108864, super 20401094656

# Dynamic partitions (super_1.img LP metadata)
BOARD_SUPER_PARTITION_SIZE := 20401094656
BOARD_SUPER_PARTITION_GROUPS := qti_dynamic_partitions
BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 19318964224
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST := odm product system system_dlkm system_ext vendor vendor_dlkm
BOARD_USES_METADATA_PARTITION := true

# File systems (vendor/etc/fstab.qcom)
# system: ext4 (BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE)
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_PRODUCT := product
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_ODM := odm
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm

# Boot images (unpack_bootimg)
BOARD_BOOT_HEADER_VERSION := 4  # init_boot 4, vendor_boot 4, recovery 4
BOARD_INIT_BOOT_HEADER_VERSION := 4
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x01000000
BOARD_KERNEL_TAGS_OFFSET := 0x00000100
BOARD_DTB_OFFSET := 0x01f00000
BOARD_KERNEL_CMDLINE := video=vfb:640x400,bpp=32,memsize=3072000
BOARD_BOOTCONFIG := \
    androidboot.hardware=qcom \
    androidboot.memcg=1 \
    androidboot.usbcontroller=a600000.dwc3 \
    androidboot.load_modules_parallel=true \
    androidboot.vendor.qspa=true

# Verified boot layout (vbmeta.img / vbmeta_system.img; keys and rollback values are ours)
# stock algorithm SHA256_RSA4096; chains: boot@3, recovery@1, vbmeta_system@2
BOARD_AVB_BOOT_ROLLBACK_INDEX_LOCATION := 3
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 2
# vbmeta: hash dtbo init_boot vendor_boot; hashtree odm system_dlkm vendor vendor_dlkm
# vbmeta_system: hash pvmfw; hashtree product system system_ext
BOARD_AVB_VBMETA_SYSTEM := product system system_ext
GEN082_AVB_VBMETA_SYSTEM_HASH_PARTITIONS := pvmfw
# security patch in the stock vbmeta props: init_boot 2025-01-05, product 2026-08-05, system 2026-08-05, system_ext 2026-08-05, vendor 2025-01-05
VENDOR_SECURITY_PATCH := 2025-01-05
BOOT_SECURITY_PATCH := 2025-01-05

# API levels, recovery, graphics (vendor build.prop ADDITIONAL_VENDOR_PROPERTIES)
BOARD_SHIPPING_API_LEVEL := 34
# ro.board.api_level 34 is set by the build (release config)
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_USES_VULKAN := true
