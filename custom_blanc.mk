#
# SPDX-FileCopyrightText: 2026 The PixelOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit device configuration
$(call inherit-product, device/motorola/blanc/device.mk)

# Build flags
TARGET_DISABLE_EPPE := true
TARGET_FACE_UNLOCK_SUPPORTED := true
TARGET_PROVIDES_FACE_UNLOCK_HAL := false
TARGET_SUPPORTS_QUICK_TAP := false
TARGET_BOOT_ANIMATION_RES := 1080
TARGET_SCREEN_WIDTH := 1080
TARGET_SCREEN_HEIGHT := 2520

# Inherit PixelOS book-style foldable telephony configuration (includes GMS, large_screen_foldable_common)
$(call inherit-product, vendor/custom/config/common_full_foldable_book_telephony.mk)

# Product identity
PRODUCT_NAME := custom_blanc
PRODUCT_DEVICE := blanc
PRODUCT_BRAND := motorola
PRODUCT_MODEL := XT2651-4
PRODUCT_MANUFACTURER := motorola

PRODUCT_GMS_CLIENTID_BASE := android-motorola

# Certified stock build identity (W3WBC36.36-44-7)
PRODUCT_BUILD_PROP_OVERRIDES += \
    DeviceName=blanc \
    DeviceProduct=blanc_cn \
    BuildDesc="blanc_cn-user 16 W3WBC36.36-44-7 0b0759-3e90e release-keys" \
    BuildFingerprint=motorola/blanc_cn/blanc:16/W3WBC36.36-44-7/0b0759-3e90e:user/release-keys
