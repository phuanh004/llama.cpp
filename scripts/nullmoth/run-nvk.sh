#!/usr/bin/env bash
# Run a llama.cpp binary against NullMoth's NVK Vulkan driver for this process
# only (no system-wide ICD install). Usage: run-nvk.sh <binary> [args...]
set -euo pipefail
VULKAN_LOADER_DIR="${VULKAN_LOADER_DIR:-/Library/GPUBundles/nvmtl}"
export VK_ICD_FILENAMES="${VK_ICD_FILENAMES:-$VULKAN_LOADER_DIR/nvk_icd.json}"
[[ -e "$VK_ICD_FILENAMES" ]] || { echo "error: missing $VK_ICD_FILENAMES" >&2; exit 1; }
exec "$@"
