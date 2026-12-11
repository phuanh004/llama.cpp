#!/usr/bin/env bash
# Build llama.cpp for macOS x86_64 with the Metal backend. ggml-metal uses the
# system default Metal device, which on a Hackintosh with an AMD iGPU driving the
# panel is that iGPU (e.g. Renoir via NootedRed). Used as the AMD baseline next
# to the NVIDIA Vulkan build from build-macos-x64-vulkan.sh.
#
# Inputs (environment, all optional): BUILD_DIR (default build-metal), CMAKE,
# NINJA, EXTRA_CMAKE_ARGS.
# Usage: scripts/nullmoth/build-macos-x64-metal.sh [targets...]
#        (default targets: llama-bench llama-completion)
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" || "$(uname -m)" != "x86_64" ]]; then
    echo "error: this script builds natively on macOS x86_64 only" >&2
    exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BUILD_DIR="${BUILD_DIR:-build-metal}"
CMAKE="${CMAKE:-cmake}"
NINJA="${NINJA:-ninja}"
TARGETS=("$@")
[[ ${#TARGETS[@]} -eq 0 ]] && TARGETS=(llama-bench llama-completion)

cd "$ROOT"
# GGML_METAL_EMBED_LIBRARY keeps the shaders inside the binary (compiled at first run).
"$CMAKE" -S . -B "$BUILD_DIR" -G Ninja \
    -DCMAKE_MAKE_PROGRAM="$(command -v "$NINJA")" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 \
    -DCMAKE_IGNORE_PREFIX_PATH=/usr/local \
    -DGGML_METAL=ON -DGGML_METAL_EMBED_LIBRARY=ON -DGGML_VULKAN=OFF \
    -DGGML_BLAS=OFF -DGGML_NATIVE=ON -DBUILD_SHARED_LIBS=OFF \
    -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_SERVER=OFF -DLLAMA_OPENSSL=OFF \
    ${EXTRA_CMAKE_ARGS:-}

"$CMAKE" --build "$BUILD_DIR" --target "${TARGETS[@]}"
echo "built: ${TARGETS[*]} in $ROOT/$BUILD_DIR/bin"
