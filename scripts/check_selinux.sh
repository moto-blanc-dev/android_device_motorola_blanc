#!/usr/bin/env bash
# Pre-flash SELinux gate check for Moto Razr Fold (blanc):
# 1. Compiles built PixelOS system/system_ext/product CILs against stock Android 16 (202504)
#    vendor_sepolicy.cil, plat_pub_versioned.cil, and odm_sepolicy.cil using host secilc.
# 2. Compiles built PixelOS recovery CIL + 202504 compat + stock vendor/odm CILs using host secilc.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOP="${ANDROID_BUILD_TOP:-$(cd "${SCRIPT_DIR}/../../../.." && pwd)}"
OUT="${TOP}/out/target/product/blanc"
SECILC="${TOP}/out/host/linux-x86/bin/secilc"
STOCK_SE="${TOP}/vendor/motorola/blanc/prebuilt/selinux"
VER="$(tr -d '\r\n ' < "${STOCK_SE}/plat_sepolicy_vers.txt")"

echo "=== Moto Razr Fold (blanc) Pre-Flash SELinux Gate Check (vendor vers=${VER}) ==="
test -x "${SECILC}" || { echo "Missing ${SECILC}; run 'm secilc' first." >&2; exit 1; }

TMP_SYS="$(mktemp /tmp/blanc_sepolicy_sys.XXXXXX)"
TMP_REC="$(mktemp /tmp/blanc_sepolicy_rec.XXXXXX)"
trap 'rm -f "${TMP_SYS}" "${TMP_REC}"' EXIT

# 1. System boot SELinux gate
SYS_CILS=(
    "${OUT}/system/etc/selinux/plat_sepolicy.cil"
    "${OUT}/system/etc/selinux/mapping/${VER}.cil"
    "${OUT}/system/etc/selinux/mapping/${VER}.compat.cil"
    "${OUT}/system_ext/etc/selinux/system_ext_sepolicy.cil"
    "${OUT}/system_ext/etc/selinux/mapping/${VER}.cil"
    "${OUT}/system_ext/etc/selinux/mapping/${VER}.compat.cil"
    "${OUT}/product/etc/selinux/product_sepolicy.cil"
    "${OUT}/product/etc/selinux/mapping/${VER}.cil"
    "${STOCK_SE}/plat_pub_versioned.cil"
    "${STOCK_SE}/vendor_sepolicy.cil"
    "${STOCK_SE}/odm_sepolicy.cil"
)

SYS_ARGS=()
for f in "${SYS_CILS[@]}"; do
    if [[ -f "$f" ]]; then
        SYS_ARGS+=("$f")
    else
        echo "  (optional/absent) $f"
    fi
done

"${SECILC}" -m -M true -G -N -c 30 "${SYS_ARGS[@]}" -o "${TMP_SYS}" -f /dev/null
echo "PASS [SYSTEM]:   Merged system+system_ext+product+stock_vendor(${VER})+stock_odm compiled cleanly ($(stat -c%s "${TMP_SYS}") bytes)"

# 2. Recovery merged SELinux gate
REC_SEPOLICY_CIL="${OUT}/obj/ETC/recovery_sepolicy.cil_intermediates/recovery_sepolicy.cil"
if [[ -f "${REC_SEPOLICY_CIL}" ]]; then
    REC_CILS=(
        "${REC_SEPOLICY_CIL}"
        "${OUT}/system/etc/selinux/mapping/${VER}.cil"
        "${TOP}/device/motorola/blanc/sepolicy/plat_sepolicy_genfs_202504.cil"
        "${OUT}/system_ext/etc/selinux/mapping/${VER}.cil"
        "${OUT}/product/etc/selinux/mapping/${VER}.cil"
        "${STOCK_SE}/plat_pub_versioned.cil"
        "${STOCK_SE}/vendor_sepolicy.cil"
        "${STOCK_SE}/odm_sepolicy.cil"
    )
    REC_ARGS=()
    for f in "${REC_CILS[@]}"; do
        [[ -f "$f" ]] && REC_ARGS+=("$f")
    done
    "${SECILC}" -m -M true -G -N -c 30 "${REC_ARGS[@]}" -o "${TMP_REC}" -f /dev/null
    echo "PASS [RECOVERY]: Merged recovery+stock_vendor(${VER})+stock_odm compiled cleanly ($(stat -c%s "${TMP_REC}") bytes)"
elif [[ -s "${OUT}/recovery/root/sepolicy" ]]; then
    echo "PASS [RECOVERY]: Pre-merged recovery/root/sepolicy present ($(stat -c%s "${OUT}/recovery/root/sepolicy") bytes)"
else
    echo "FAIL [RECOVERY]: Missing recovery SELinux policy artifacts!" >&2
    exit 1
fi
