#!/usr/bin/env bash
# Apply source patches for Moto Razr Fold (blanc) to a synced PixelOS 17 QPR2 tree.
# Usage: ./device/motorola/blanc/patches/apply-patches.sh [ROM_ROOT]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_ROOT="${1:-$(cd "${SCRIPT_DIR}/../../../.." && pwd)}"

apply_dir() {
    local rel_repo="$1"
    local patch_dir="${SCRIPT_DIR}/$2"
    local repo_path="${ROM_ROOT}/${rel_repo}"

    if [ ! -d "${repo_path}" ]; then
        echo "WARN: skipping ${rel_repo} (directory not found at ${repo_path})" >&2
        return 0
    fi

    for p in "${patch_dir}"/*.patch; do
        [ -f "$p" ] || continue
        local base="$(basename "$p")"
        if git -C "${repo_path}" apply --reverse --check "$p" 2>/dev/null; then
            echo "[SKIP] ${rel_repo}: ${base} (already applied)"
        else
            echo "[APPLY] ${rel_repo}: ${base}"
            git -C "${repo_path}" apply "$p"
        fi
    done
}

apply_dir "frameworks/base" "frameworks_base"
apply_dir "packages/apps/OpenEUICC" "packages_apps_OpenEUICC"

echo "Done applying Moto Razr Fold (blanc) patches."
