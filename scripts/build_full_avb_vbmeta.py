#!/usr/bin/env python3
"""Build a Full-AVB (flags=0, dm-verity enforcing) vbmeta.img for Moto Razr Fold (blanc).

Combines untouched stock partition descriptors (dtbo, init_boot, pvmfw, vendor_boot,
odm, vendor, vendor_dlkm) from EITHER:
  - --stock-vbmeta <vbmeta.img>  (filtered to untouched stock partitions), OR
  - --stock-image <img_or_footer> (repeatable; e.g. dtbo.img, init_boot.img, pvmfw.img,
                                   vendor_boot.img, odm_vbmeta.img, vendor_vbmeta.img,
                                   vendor_dlkm_vbmeta.img extracted directly from device)
with PixelOS's rebuilt partitions (vbmeta_system, boot, recovery, system_dlkm).

Modes:
  - embedded (default): matches stock Motorola vbmeta layout 1:1 — chains vbmeta_system:2
                        and embeds boot, recovery, and system_dlkm hash/hashtree descriptors
                        directly inside vbmeta.img (verified on blanc hardware).
  - chained           : experimental chained mode (note: blanc ABL cannot open logical
                        partition system_dlkm inside super via chain_partition).
"""
import argparse
import os
import subprocess
import sys
import tempfile


def load_avbtool(avb_dir: str):
    sys.path.insert(0, avb_dir)
    import avbtool  # type: ignore
    return avbtool


def extract_stock_untouched_vbmeta(avbtool, stock_vbmeta_path: str, out_path: str, keep_partitions: set[str]):
    avb = avbtool.Avb()
    img = avbtool.ImageHandler(stock_vbmeta_path, read_only=True)
    _, hdr, descriptors, _ = avb._parse_image(img)

    kept_descs = []
    kept_props = []
    for d in descriptors:
        if isinstance(d, (avbtool.AvbHashDescriptor, avbtool.AvbHashtreeDescriptor)):
            if d.partition_name in keep_partitions:
                kept_descs.append(d)
        elif isinstance(d, avbtool.AvbPropertyDescriptor):
            if d.key in ("HAB_META", "BUILD_ID") or any(
                d.key.startswith(f"com.android.build.{p}.") for p in keep_partitions
            ):
                kept_props.append((d.key, d.value))

    aux = bytearray()
    for d in kept_descs:
        aux.extend(d.encode())
    for k, v in kept_props:
        pd = avbtool.AvbPropertyDescriptor(bytearray())
        pd.key = k
        pd.value = v
        aux.extend(pd.encode())

    rem = len(aux) % 64
    if rem:
        aux.extend(b"\x00" * (64 - rem))

    new_hdr = avbtool.AvbVBMetaHeader()
    new_hdr.required_libavb_version_major = hdr.required_libavb_version_major
    new_hdr.required_libavb_version_minor = hdr.required_libavb_version_minor
    new_hdr.authentication_data_block_size = 0
    new_hdr.auxiliary_data_block_size = len(aux)
    new_hdr.algorithm_type = 0
    new_hdr.flags = 0
    new_hdr.rollback_index = hdr.rollback_index
    new_hdr.descriptors_offset = 0
    new_hdr.descriptors_size = len(aux)
    new_hdr.release_string = b"avbtool 1.3.0"

    with open(out_path, "wb") as f:
        f.write(new_hdr.encode())
        f.write(aux)

    return hdr.rollback_index, [d.partition_name for d in kept_descs]


def main() -> int:
    default_top = os.environ.get(
        "ANDROID_BUILD_TOP",
        os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../..")),
    )
    p = argparse.ArgumentParser(description="Build Full-AVB (flags=0) vbmeta.img for blanc.")
    p.add_argument("--avb-dir", default=os.path.join(default_top, "external/avb"), help="Directory containing avbtool.py")
    p.add_argument("--avbtool", default=os.path.join(default_top, "out/host/linux-x86/bin/avbtool"), help="Path to avbtool binary")
    p.add_argument("--stock-vbmeta", default=None, help="Path to stock vbmeta.img matching device slot")
    p.add_argument("--stock-image", action="append", default=[], help="Stock partition image or extracted AVB footer vbmeta (repeatable)")
    p.add_argument("--key", required=True, help="Path to AVB RSA signing private key (.pem)")
    p.add_argument("--algorithm", default="SHA256_RSA4096", help="AVB algorithm (default: SHA256_RSA4096)")
    p.add_argument("--mode", choices=["embedded", "chained"], default="embedded", help="embedded (verified stock layout, default) or chained")
    p.add_argument("--boot", required=True, help="Path to built boot.img")
    p.add_argument("--recovery", required=True, help="Path to built recovery.img")
    p.add_argument("--system-dlkm", required=True, help="Path to built system_dlkm.img")
    p.add_argument("--flags", type=int, default=0, help="VBMeta flags (0 = full AVB + enforcing dm-verity)")
    p.add_argument("--rollback-index", type=int, default=6, help="Rollback index (default: 6)")
    p.add_argument("--hab-meta", default="blanc_11", help="Optional HAB_META property (empty to omit)")
    p.add_argument("--output", required=True, help="Output vbmeta.img path")
    args = p.parse_args()

    if not args.stock_vbmeta and not args.stock_image:
        p.error("Provide --stock-vbmeta and/or --stock-image")

    keep_stock = {"dtbo", "init_boot", "pvmfw", "vendor_boot", "odm", "vendor", "vendor_dlkm"}

    with tempfile.TemporaryDirectory(prefix="blanc_avb_") as td:
        pubkey = os.path.join(td, "pubkey.avbpubkey")
        subprocess.run(
            [args.avbtool, "extract_public_key", "--key", args.key, "--output", pubkey],
            check=True,
        )

        rb = args.rollback_index
        cmd = [
            args.avbtool,
            "make_vbmeta_image",
            "--algorithm", args.algorithm,
            "--key", args.key,
            "--flags", str(args.flags),
            "--padding_size", "4096",
        ]

        if args.stock_vbmeta:
            avbtool = load_avbtool(args.avb_dir)
            stock_subset = os.path.join(td, "stock_untouched.img")
            stock_rb, kept_names = extract_stock_untouched_vbmeta(
                avbtool, args.stock_vbmeta, stock_subset, keep_stock
            )
            rb = max(rb, stock_rb)
            print(f"Extracted untouched stock descriptors (rb={stock_rb}): {', '.join(kept_names)}")
            cmd += ["--include_descriptors_from_image", stock_subset]

        for img_path in args.stock_image:
            cmd += ["--include_descriptors_from_image", img_path]

        if args.hab_meta and not args.stock_vbmeta:
            cmd += ["--prop", f"HAB_META:{args.hab_meta}"]

        cmd += [
            "--rollback_index", str(rb),
            "--chain_partition", f"vbmeta_system:2:{pubkey}",
        ]

        if args.mode == "chained":
            cmd += [
                "--chain_partition", f"boot:3:{pubkey}",
                "--chain_partition", f"recovery:4:{pubkey}",
                "--chain_partition", f"system_dlkm:5:{pubkey}",
            ]
        else:
            cmd += [
                "--include_descriptors_from_image", args.boot,
                "--include_descriptors_from_image", args.recovery,
                "--include_descriptors_from_image", args.system_dlkm,
            ]

        cmd += ["--output", args.output]
        subprocess.run(cmd, check=True)
        print(f"Built Full-AVB ({args.mode}, flags={args.flags}) vbmeta: {args.output}")
        subprocess.run([args.avbtool, "info_image", "--image", args.output], check=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
