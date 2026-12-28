#!/system/bin/sh
# Load Moto/Goodix THP touchscreen kernel modules in recovery (runs in u:r:recovery:s0).
for m in \
    mmi_annotate.ko \
    mmi_info.ko \
    mmi_relay.ko \
    sensors_class.ko \
    touchscreen_mmi.ko \
    goodix_brl_thp.ko; do
    insmod "/vendor/lib/modules/touch/${m}" || true
done
