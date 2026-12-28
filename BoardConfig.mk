#
# SPDX-FileCopyrightText: 2026 The PixelOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Architecture (64-bit-only Snapdragon 8 Gen 5 / SM8845 / Oryon)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv9-2a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := oryon

# Platform (canoe / alor / sm8850 family)
TARGET_BOARD_PLATFORM := canoe
TARGET_BOOTLOADER_BOARD_NAME := blanc
BOARD_USES_QCOM_HARDWARE := true

# Stock bootloader, vendor, odm, init_boot, vendor_boot, and radio remain untouched on device
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# GKI 6.12 Kernel (KMI_GENERATION=5, built via moto-blanc-dev/kernel_manifest)
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_KERNEL_IMAGE_NAME := Image
TARGET_NO_KERNEL_OVERRIDE := true
BOARD_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_ARGS := --header_version 4
BOARD_BOOTIMAGE_PARTITION_SIZE := 100663296

# Stamped GKI system_dlkm modules matching compiled Image
BOARD_USES_SYSTEM_DLKMIMAGE := true
BOARD_SYSTEM_KERNEL_MODULES := $(wildcard device/motorola/blanc-kernel/system_dlkm/*.ko)
BOARD_SYSTEM_KERNEL_MODULES_LOAD := $(strip $(shell cat device/motorola/blanc-kernel/system_dlkm/modules.load 2>/dev/null))

# Recovery (header v4 ramdisk-only on dedicated recovery_a/recovery_b partition)
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
BOARD_RECOVERY_MKBOOTIMG_ARGS := --header_version 4
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 0x08000000
BOARD_RAMDISK_USE_LZ4 := true
BOARD_USES_FULL_RECOVERY_IMAGE := true
BOARD_USES_METADATA_PARTITION := true
BOARD_ROOT_EXTRA_FOLDERS += mnt/product/logks
BOARD_ROOT_EXTRA_SYMLINKS += \
    /vendor/firmware_mnt:/firmware \
    /vendor/bt_firmware:/bt_firmware \
    /vendor/dsp:/dsp \
    /vendor/soccp_firmware:/soccp_firmware \
    /mnt/vendor/persist:/persist
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_RECOVERY_FSTAB := device/motorola/blanc/rootdir/etc/fstab.qcom
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_DEFAULT_ROTATION := ROTATION_LEFT
TARGET_RECOVERY_UI_MARGIN_HEIGHT := 110
# Install merged 202504 recovery SELinux policy and stock vendor/odm contexts
# into recovery ramdisk right before packing so recovery/fastbootd/adbd/touch work cleanly.
BOARD_RECOVERY_IMAGE_PREPARE = \
    cp -f $(TARGET_RECOVERY_ROOT_OUT)/sepolicy.blanc_merged $(TARGET_RECOVERY_ROOT_OUT)/sepolicy && \
    cp -f vendor/motorola/blanc/prebuilt/selinux/vendor_file_contexts $(TARGET_RECOVERY_ROOT_OUT)/vendor_file_contexts && \
    cp -f vendor/motorola/blanc/prebuilt/selinux/vendor_property_contexts $(TARGET_RECOVERY_ROOT_OUT)/vendor_property_contexts && \
    cp -f vendor/motorola/blanc/prebuilt/selinux/vendor_service_contexts $(TARGET_RECOVERY_ROOT_OUT)/vendor_service_contexts && \
    cp -f vendor/motorola/blanc/prebuilt/selinux/odm_property_contexts $(TARGET_RECOVERY_ROOT_OUT)/odm_property_contexts && \
    sed -i \
        -e 's/^ro\.recovery\.usb\.vid=.*$$/ro.recovery.usb.vid=22B8/' \
        -e 's/^ro\.recovery\.usb\.adb\.pid=.*$$/ro.recovery.usb.adb.pid=2E81/' \
        -e 's/^ro\.recovery\.usb\.fastboot\.pid=.*$$/ro.recovery.usb.fastboot.pid=2E80/' \
        $(TARGET_RECOVERY_ROOT_OUT)/prop.default && \
    printf '\nro.adb.secure.recovery=0\nro.vendor.touch.tsa_name=gdix_tsa_blanc\n' >> $(TARGET_RECOVERY_ROOT_OUT)/prop.default

# Display (outer 1080x2520 @ 420dpi, inner 2232x2484 @ 420dpi)
TARGET_SCREEN_WIDTH := 1080
TARGET_SCREEN_HEIGHT := 2520
TARGET_SCREEN_DENSITY := 420

# Graphics
TARGET_USES_VULKAN := true

# Dynamic Partitions & Filesystems (matches stock super geometry & EROFS layout)
BOARD_SUPER_PARTITION_SIZE := 40466644992
BOARD_SUPER_PARTITION_GROUPS := mot_dp_group
BOARD_MOT_DP_GROUP_SIZE := 40462450688
BOARD_MOT_DP_GROUP_PARTITION_LIST := \
    system \
    system_ext \
    product \
    system_dlkm

BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_EROFS_COMPRESSOR := lz4
BOARD_USES_SYSTEM_EXTIMAGE := true
BOARD_USES_PRODUCTIMAGE := true
BOARD_FLASH_BLOCK_SIZE := 131072

TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm

AB_OTA_UPDATER := true
AB_OTA_PARTITIONS := \
    boot \
    recovery \
    system \
    system_dlkm \
    system_ext \
    product \
    vbmeta_system

# Partial OTA preserves untouched stock vendor/odm/vendor_dlkm partitions in super
BOARD_PARTIAL_OTA_UPDATE_PARTITIONS_LIST := $(AB_OTA_PARTITIONS)

# Verified Boot (AVB — Full AVB with SHA256_RSA4096 chained partitions & avb_custom_key support;
# place private RSA-4096 key at vendor/blanc-signing/avb_blanc_rsa4096.pem or pass BLANC_AVB_KEY_PATH;
# use scripts/build_full_avb_vbmeta.py to merge stock untouched descriptors with flags=0)
ifneq ($(wildcard vendor/blanc-signing/avb_blanc_rsa4096.pem),)
    BLANC_AVB_KEY_PATH ?= vendor/blanc-signing/avb_blanc_rsa4096.pem
else
    BLANC_AVB_KEY_PATH ?= external/avb/test/data/testkey_rsa4096.pem
endif

BOARD_AVB_ENABLE := true
BOARD_AVB_ALGORITHM := SHA256_RSA4096
BOARD_AVB_KEY_PATH := $(BLANC_AVB_KEY_PATH)

BOARD_AVB_VBMETA_SYSTEM := system system_ext product
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := $(BLANC_AVB_KEY_PATH)
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA4096
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 2

BOARD_AVB_BOOT_KEY_PATH := $(BLANC_AVB_KEY_PATH)
BOARD_AVB_BOOT_ALGORITHM := SHA256_RSA4096
BOARD_AVB_BOOT_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_BOOT_ROLLBACK_INDEX_LOCATION := 3

BOARD_AVB_RECOVERY_KEY_PATH := $(BLANC_AVB_KEY_PATH)
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA4096
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 4

BOARD_AVB_SYSTEM_DLKM_KEY_PATH := $(BLANC_AVB_KEY_PATH)
BOARD_AVB_SYSTEM_DLKM_ALGORITHM := SHA256_RSA4096
BOARD_AVB_SYSTEM_DLKM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_SYSTEM_DLKM_ROLLBACK_INDEX_LOCATION := 5

# Build flags (recovery Goodix THP prebuilt ELF copy)
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true

# SELinux (QCOM QSSI system_ext/product policies + blanc additions)
# Stock vendor_sepolicy.cil targets 202504 (Android 16); verify with scripts/check_selinux.sh.
include device/qcom/sepolicy/SEPolicy.mk
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += device/motorola/blanc/sepolicy/private
