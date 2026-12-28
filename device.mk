#
# SPDX-FileCopyrightText: 2026 The PixelOS Project
# SPDX-License-Identifier: Apache-2.0
#

# 1. 64-bit-only base (MUST be inherited first!)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)

# 2. Full telephony base (provides AOSP base_system, framework, SELinux, telephony)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# 3. Dalvik heap base
$(call inherit-product, frameworks/native/build/phone-xhdpi-6144-dalvik-heap.mk)

# 4. Updatable APEX & Virtual A/B
$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/vabc_features.mk)
PRODUCT_VIRTUAL_AB_COMPRESSION_METHOD := lz4

# Shipping API level & dynamic partitions (stock vendor is Android 16 / VSR 202504)
PRODUCT_SHIPPING_API_LEVEL := 36
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_VIRTUAL_AB_OTA := true
TARGET_ENFORCE_AB_OTA_PARTITION_LIST := false
PRODUCT_ENFORCE_ARTIFACT_PATH_REQUIREMENTS :=

# System-side + GKI boot + system_dlkm + dedicated recovery over stock vendor/odm/vendor_dlkm/init_boot/vendor_boot
PRODUCT_BUILD_VENDOR_IMAGE := false
PRODUCT_BUILD_ODM_IMAGE := false
PRODUCT_BUILD_SYSTEM_DLKM_IMAGE := true
PRODUCT_BUILD_VENDOR_DLKM_IMAGE := false
PRODUCT_BUILD_BOOT_IMAGE := true
PRODUCT_BUILD_INIT_BOOT_IMAGE := false
PRODUCT_BUILD_VENDOR_BOOT_IMAGE := false
PRODUCT_BUILD_RECOVERY_IMAGE := true

# Self-compiled Android 16 GKI 6.12 kernel (KMI_GENERATION=5)
PRODUCT_COPY_FILES += \
    device/motorola/blanc-kernel/Image:kernel

PRODUCT_SOONG_NAMESPACES += \
    hardware/qcom-caf/bootctrl

# 64-bit-only device & 16KB ELF alignment support on 4KB kernel
TARGET_SUPPORTS_64_BIT_APPS := true
PRODUCT_MAX_PAGE_SIZE_SUPPORTED := 16384
PRODUCT_NO_BIONIC_PAGE_SIZE_MACRO := true

# Characteristics & AAPT density (420dpi on both inner and outer screens)
PRODUCT_CHARACTERISTICS := nosdcard
PRODUCT_AAPT_CONFIG := normal large xlarge
PRODUCT_AAPT_PREF_CONFIG := xxhdpi

# QCOM commonsys display & audio HAL extensions (system_ext)
$(call inherit-product, vendor/qcom/opensource/commonsys/display/config/display-product-commonsys.mk)

PRODUCT_PACKAGES += \
    libaudiohalvendorextn \
    qtiaudiohalvendorextn \
    libqti_vndfwk_detect \
    libqti_vndfwk_detect_system

# QCOM telephony / IMS open-source framework libraries
PRODUCT_PACKAGES += \
    extphonelib \
    extphonelib.xml \
    extphonelib-product \
    extphonelib_product.xml \
    ims-ext-common \
    ims_ext_common.xml \
    qti-telephony-hidl-wrapper \
    qti_telephony_hidl_wrapper.xml \
    qti-telephony-hidl-wrapper-prd \
    qti_telephony_hidl_wrapper_prd.xml \
    qti-telephony-utils \
    qti_telephony_utils.xml \
    qti-telephony-utils-prd \
    qti_telephony_utils_prd.xml

# Runtime libraries required by prebuilt QTI IMS / DiagHAL blobs
PRODUCT_PACKAGES += \
    libion \
    android.hidl.allocator@1.0 \
    android.hidl.memory@1.0 \
    libhidlmemory

# STMicroelectronics NFC init triggers & blanc runtime fixes
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/init.st.nfc.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/init.st.nfc.rc \
    $(LOCAL_PATH)/rootdir/etc/init.blanc.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/init.blanc.rc

# System properties
PRODUCT_SYSTEM_PROPERTIES += \
    ro.telephony.default_network=27,27 \
    ro.telephony.call_ring.multiple=false \
    telephony.lteOnCdmaDevice=1 \
    ril.subscription.types=RUIM \
    ro.dalvik.vm.enable_uffd_gc=true

# System_ext properties (QCOM VA framework flag, audio adapter, BT LE Audio / aptX, camera aux)
PRODUCT_SYSTEM_EXT_PROPERTIES += \
    ro.vendor.qti.va_aosp.support=1 \
    ro.audio.ihaladaptervendorextension_enabled=true \
    audio.deep_buffer.media=true \
    audio.offload.disable=false \
    audio.offload.video=false \
    audio.offload.min.duration.secs=60 \
    audio.offload.gapless.enabled=false \
    persist.vendor.audio.dualmic.config=endfire \
    persist.vendor.audio.fluence.voicecall=true \
    persist.vendor.audio.fluence.voicecomm=true \
    persist.vendor.audio.fluence.voicerec=false \
    persist.vendor.audio.fluence.speaker=false \
    vendor.audio.parser.ip.buffer.size=262144 \
    vendor.audio.snd_card.open.retries=50 \
    bluetooth.device.class_of_device=90,2,12 \
    bluetooth.profile.sap.server.enabled=true \
    bluetooth.profile.pbap.sim.enabled=true \
    ro.bluetooth.leaudio_offload.supported=true \
    persist.bluetooth.leaudio_offload.disabled=false \
    bluetooth.leaudio.dual_bidirection_swb.supported=true \
    bluetooth.leaudio.notify.idle.during_call=true \
    bluetooth.hfp.codec_aptx_voice.enabled=true \
    bluetooth.hfp.swb.aptx.power_management.enabled=false \
    persist.vendor.camera.expose.aux=1 \
    vendor.camera.aux.packagelist=org.lineageos.aperture,com.google.android.GoogleCamera,com.android.camera \
    vendor.camera.aux.packagelist2=com.google.android.apps.googlecamera.fishfood,com.android.settings \
    vendor.camera.aux.logicalCamPackagelist=org.lineageos.aperture,com.google.android.GoogleCamera \
    persist.vendor.camera.privapp.list=org.lineageos.aperture,com.google.android.apps.googlecamera.fishfood \
    persist.vendor.dpm.feature=11 \
    vendor.mm.enable.qcom_parser=33554978 \
    vendor.mm.en.sec.smoothstreaming=false \
    dalvik.vm.systemuicompilerfilter=speed

# Product properties (display orientation, HDR/WCG, SF durations, audio, BT, IMS, Dalvik 16GB)
PRODUCT_PRODUCT_PROPERTIES += \
    ro.sf.lcd_density=420 \
    ro.surface_flinger.primary_display_orientation=ORIENTATION_270 \
    ro.surface_flinger.has_HDR_display=true \
    ro.surface_flinger.has_wide_color_display=true \
    ro.surface_flinger.use_color_management=true \
    ro.surface_flinger.protected_contents=true \
    ro.surface_flinger.supports_background_blur=1 \
    ro.surface_flinger.max_frame_buffer_acquired_buffers=3 \
    ro.surface_flinger.force_hwc_copy_for_virtual_displays=true \
    ro.surface_flinger.max_virtual_display_dimension=4096 \
    ro.surface_flinger.enable_frame_rate_override=true \
    ro.surface_flinger.use_content_detection_for_refresh_rate=true \
    ro.surface_flinger.set_idle_timer_ms=500 \
    ro.surface_flinger.set_touch_timer_ms=1000 \
    ro.surface_flinger.wcg_composition_dataspace=143261696 \
    ro.surface_flinger.clear_slots_with_set_layer_buffer=false \
    debug.sf.use_phase_offsets_as_durations=1 \
    debug.sf.early.app.duration=13666666 \
    debug.sf.early.sf.duration=10500000 \
    debug.sf.earlyGl.app.duration=13666666 \
    debug.sf.earlyGl.sf.duration=10500000 \
    debug.sf.late.app.duration=13666666 \
    debug.sf.late.sf.duration=10500000 \
    debug.sf.enable_adpf_cpu_hint=true \
    debug.sf.enable_gl_backpressure=1 \
    debug.sf.enable_hwc_vds=0 \
    debug.sf.auto_latch_unsignaled=1 \
    debug.sf.latch_unsignaled=0 \
    debug.sf.predict_hwc_composition_strategy=0 \
    debug.sf.treat_170m_as_sRGB=1 \
    debug.sf.ignore_hwc_physical_display_orientation=true \
    debug.hwui.use_hint_manager=true \
    ro.config.blur_effects_level=2 \
    af.fast_track_multiplier=1 \
    audio.sys.noisy.broadcast.delay=500 \
    audio.sys.mute.latency.factor=2 \
    audio.sys.routing.latency=0 \
    audio.sys.offload.pstimeout.secs=3 \
    ro.af.client_heap_size_kbyte=7168 \
    media.stagefright.audio.deep=false \
    aaudio.mmap_policy=2 \
    aaudio.mmap_exclusive_policy=2 \
    aaudio.hw_burst_min_usec=2000 \
    audio.timecheck.timeout_duration_ms=8000 \
    audio.record.delay=100 \
    ro.audio.monitorWindowRotation=true \
    ro.bootanim.multidisplay=true \
    bluetooth.profile.a2dp.source.enabled=true \
    bluetooth.profile.avrcp.target.enabled=true \
    bluetooth.profile.avrcp.controller.enabled=true \
    bluetooth.profile.hfp.ag.enabled=true \
    bluetooth.profile.gatt.enabled=true \
    bluetooth.profile.hid.host.enabled=true \
    bluetooth.profile.hid.device.enabled=false \
    bluetooth.profile.map.server.enabled=true \
    bluetooth.profile.opp.enabled=true \
    bluetooth.profile.pan.nap.enabled=true \
    bluetooth.profile.pan.panu.enabled=true \
    bluetooth.profile.pbap.server.enabled=true \
    bluetooth.profile.bas.client.enabled=true \
    bluetooth.profile.asha.central.enabled=true \
    bluetooth.device_id.vendor_id=0x001D \
    persist.vendor.rcs.singlereg.feature=1 \
    persist.vendor.radio.force_gba_over_isim_app=1 \
    persist.vendor.radio.jbims=1 \
    persist.vendor.vt.supported=1 \
    persist.vendor.ims.playout_delay=50 \
    persist.vendor.ims.cam_sensor_delay=20 \
    persist.vendor.ims.display_delay=40 \
    persist.vendor.cne.feature=1 \
    persist.vendor.data.iwlan.enable=true \
    persist.vendor.sys.cnd.iwlan=1 \
    persist.dbg.ims_volte_enable=1 \
    persist.dbg.volte_avail_ovr=1 \
    persist.dbg.vt_avail_ovr=1 \
    persist.dbg.wfc_avail_ovr=1 \
    dalvik.vm.heapstartsize=16m \
    dalvik.vm.heapgrowthlimit=384m \
    dalvik.vm.heapsize=768m \
    dalvik.vm.heaptargetutilization=0.5 \
    dalvik.vm.heapminfree=6m \
    dalvik.vm.heapmaxfree=36m \
    ro.media.codec.max_mbps=4210360 \
    remote_provisioning.enable_rkpd=true \
    remote_provisioning.hostname=remoteprovisioning.googleapis.com \
    persist.st_nfc_alwayson_ese=1 \
    net.pixelos.build_type=unofficial

# Stock Google SIM Manager (EuiccGoogle via blanc-vendor.mk) + EuiccPolicy partner overlay
PRODUCT_PACKAGES += \
    EuiccPolicy \
    BlancEuiccPolicyOverlay

# Runtime Resource Overlays (complements stock /vendor/overlay/ foldable RROs)
PRODUCT_PACKAGES += \
    BlancFrameworkOverlay \
    BlancSystemUIOverlay \
    BlancSettingsOverlay \
    BlancTelephonyOverlay \
    BlancApertureOverlay \
    BlancWifiOverlay \
    BlancNfcOverlay \
    BlancUwbOverlay

# Recovery, A/B OTA runtime, and PixelOS Updater (moto-blanc-dev/ota)
PRODUCT_PACKAGES += \
    blanc_merged_recovery_sepolicy \
    android.hardware.boot-service.qti.recovery \
    android.hardware.fastboot-service.example_recovery \
    android.hardware.health-service.qti_recovery \
    fastbootd \
    update_engine \
    update_engine_client \
    update_verifier \
    otapreopt_script \
    bootctl \
    update_engine_sideload \
    Updater \
    BlancUpdaterOverlay

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/init.recovery.qcom.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.qcom.rc \
    $(LOCAL_PATH)/rootdir/bin/init.recovery.touch.sh:$(TARGET_COPY_OUT_RECOVERY)/root/system/bin/init.recovery.touch.sh \
    vendor/custom/config/permissions/privapp-permissions-custom.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-custom.xml

# Proprietary QTI IMS / Telephony / Location blobs
$(call inherit-product, vendor/motorola/blanc/blanc-vendor.mk)
