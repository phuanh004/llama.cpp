#!/usr/bin/env bash
# Build llama.cpp for macOS x86_64 with the Vulkan backend, linked against the
# Vulkan loader that ships with NullMoth (NVK for NVIDIA GPUs on Intel/AMD Macs).
#
# Upstream publishes no macOS Vulkan build; this script fills that gap. Nothing
# is installed system-wide: the toolchain lives under TOOLCHAIN_PREFIX and the
# resulting binaries carry an rpath to the NullMoth loader directory.
#
# Inputs (environment, all optional):
#   TOOLCHAIN_PREFIX  prefix holding bin/glslc, include/vulkan and the
#                     SPIRV-Headers CMake package     (default: $HOME/llama-build/prefix)
#   VULKAN_LOADER_DIR directory holding libvulkan.1.dylib
#                                                     (default: /Library/GPUBundles/nvmtl)
#   BUILD_DIR         build directory                 (default: build-vulkan)
#   CMAKE, NINJA      tool paths if not on PATH
#   EXTRA_CMAKE_ARGS  appended to the configure line
#
# Usage: scripts/nullmoth/build-macos-x64-vulkan.sh [targets...]
#        (default targets: llama-bench llama-completion)
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" || "$(uname -m)" != "x86_64" ]]; then
    echo "error: this script builds natively on macOS x86_64 only" >&2
    exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TOOLCHAIN_PREFIX="${TOOLCHAIN_PREFIX:-$HOME/llama-build/prefix}"
VULKAN_LOADER_DIR="${VULKAN_LOADER_DIR:-/Library/GPUBundles/nvmtl}"
BUILD_DIR="${BUILD_DIR:-build-vulkan}"
CMAKE="${CMAKE:-cmake}"
NINJA="${NINJA:-ninja}"
TARGETS=("$@")
[[ ${#TARGETS[@]} -eq 0 ]] && TARGETS=(llama-bench llama-completion)

GLSLC="$TOOLCHAIN_PREFIX/bin/glslc"
LOADER="$VULKAN_LOADER_DIR/libvulkan.1.dylib"
for f in "$GLSLC" "$LOADER" "$TOOLCHAIN_PREFIX/include/vulkan/vulkan_core.h"; do
    [[ -e "$f" ]] || { echo "error: missing $f" >&2; exit 1; }
done
file -L "$LOADER" | grep -q x86_64 || { echo "error: $LOADER is not x86_64" >&2; exit 1; }

cd "$ROOT"
# /usr/local is ignored so a stray Homebrew Vulkan, SPIRV or OpenSSL is never picked up.
"$CMAKE" -S . -B "$BUILD_DIR" -G Ninja \
    -DCMAKE_MAKE_PROGRAM="$(command -v "$NINJA")" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 \
    -DCMAKE_PREFIX_PATH="$TOOLCHAIN_PREFIX" \
    -DCMAKE_IGNORE_PREFIX_PATH=/usr/local \
    -DCMAKE_BUILD_RPATH="$VULKAN_LOADER_DIR" \
    -DGGML_VULKAN=ON -DGGML_METAL=OFF -DGGML_BLAS=OFF -DGGML_NATIVE=ON \
    -DBUILD_SHARED_LIBS=OFF \
    -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_SERVER=OFF -DLLAMA_OPENSSL=OFF \
    -DVulkan_LIBRARY="$LOADER" \
    -DVulkan_INCLUDE_DIR="$TOOLCHAIN_PREFIX/include" \
    -DVulkan_GLSLC_EXECUTABLE="$GLSLC" \
    ${EXTRA_CMAKE_ARGS:-}

# Fail loudly if CMake resolved Vulkan or SPIRV anywhere unexpected.
bad=$(grep -E '^(Vulkan_|SPIRV-Headers_DIR)' "$BUILD_DIR/CMakeCache.txt" | grep -E '/usr/local|/opt/homebrew' || true)
[[ -z "$bad" ]] || { echo "error: unexpected Vulkan/SPIRV paths:" >&2; echo "$bad" >&2; exit 1; }

"$CMAKE" --build "$BUILD_DIR" --target "${TARGETS[@]}"
echo "built: ${TARGETS[*]} in $ROOT/$BUILD_DIR/bin"
echo "run with: scripts/nullmoth/run-nvk.sh $BUILD_DIR/bin/llama-bench --list-devices"
