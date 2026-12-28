# Android Device Tree for Motorola Razr Fold (`blanc`)

Pure-source device configuration for **Motorola Razr Fold** (`blanc` / `blanc_cn` / `XT2651-4`, Qualcomm Snapdragon 8 Gen 5 / `SM8845` / `canoe`) targeting **PixelOS 17.2 (Android 17 QPR2)** over untouched stock Android 16 (`VSR 202504`) vendor/odm/vendor_dlkm/init_boot/vendor_boot partitions.

## Branch Conventions (`moto-blanc-dev`)

- `pixelos-17-qpr2` — PixelOS 17.2 (Android 17 QPR2, SDK 37)

## Highlights

- **Self-compiled GKI 6.12 Kernel (`KMI_GENERATION=5`)**: `6.12.38-android16-5` built via [`moto-blanc-dev/kernel_manifest`](https://github.com/moto-blanc-dev/kernel_manifest) with 0 missing symbols and 0 CRC mismatches across all 660 stock vendor `.ko` modules.
- **Dual-Screen Foldable Support**: Outer `1080×2520` + Inner `2232×2484` @ 420 dpi, calibrated WCG/HDR color management, `ro.bootanim.multidisplay=true`, foldable RROs (`BlancFrameworkOverlay`, `BlancSystemUIOverlay`, `BlancSettingsOverlay`).
- **Recovery Touch Support**: Goodix THP dual-screen touch (`odm_tsc` + 6 `vendor_dlkm` touch modules loaded via `init.recovery.touch.sh` under `u:r:recovery:s0`), `ROTATION_LEFT`, USB VID/PID (`22B8:2E81`/`2E80`), merged 202504 SELinux policy.
- **Full AVB (`flags=0`, `dm-verity` Enforcing) + `avb_custom_key` Support**: Dedicated RSA-4096 signing key override (`BLANC_AVB_KEY_PATH` / `vendor/blanc-signing/avb_blanc_rsa4096.pem`) and `scripts/build_full_avb_vbmeta.py` to merge untouched stock descriptors with rebuilt `boot`, `recovery`, `system_dlkm`, and chained `vbmeta_system:2`.
- **Virtual A/B Partial OTA + PixelOS Updater**: Built-in `Updater` + `BlancUpdaterOverlay` fetching from [`moto-blanc-dev/ota`](https://github.com/moto-blanc-dev/ota) and streaming from Cloudflare R2 (`blanc-ota.hcgstudio.com`).
- **Headless eSIM (`OpenEUICC`)**: Exposed under **Settings → Network & internet → SIMs** with no launcher icon; source patch maintained cleanly under `patches/packages_apps_OpenEUICC/`.
- **Multi-Camera, IMS/VoLTE/VoWiFi, Fingerprint, NFC/UWB, Audio, Wi-Fi 7 & BT LE Audio**: Verified on hardware with SELinux `Enforcing`.

## Patches & Pre-Flash Gate Scripts

- `patches/apply-patches.sh` — Applies required `frameworks/base` and `packages/apps/OpenEUICC` patches idempotently.
- `scripts/check_selinux.sh` — Host `secilc` gate validating both system and recovery SELinux policies against stock `202504` vendor/odm CILs.
- `scripts/build_full_avb_vbmeta.py` — Generates `flags=0` Full-AVB `vbmeta.img` matching stock Motorola embedded layout.

## Build & Install Documentation

See [`moto-blanc-dev/docs`](https://github.com/moto-blanc-dev/docs) for full reproducible build ([`build.md`](https://github.com/moto-blanc-dev/docs/blob/main/build.md)) and flashing ([`pixelos/install.md`](https://github.com/moto-blanc-dev/docs/blob/main/pixelos/install.md)) guides.
