# llama.cpp on NVIDIA GPUs under NullMoth (macOS x86_64, Vulkan)

A branch of the fork, not an upstream change. Upstream ships no macOS Vulkan build;
NullMoth exposes Turing+ NVIDIA GPUs on Intel/AMD Macs through NVK, which is a
normal Vulkan ICD. The bundled CUDA path only covers sm_86 and newer.

## Toolchain (user prefix, nothing system-wide)

- cmake and ninja: official release archives, checked against their SHA-256.
- `Vulkan-Headers` (tag matching the loader, e.g. `v1.4.362`) and `SPIRV-Headers`,
  each `cmake --install`ed into `$TOOLCHAIN_PREFIX` (the SPIRV-Headers CMake
  package is required by ggml-vulkan).
- `glslc`: built from `google/shaderc` (`utils/git-sync-deps`, then the
  `glslc_exe` target) and copied to `$TOOLCHAIN_PREFIX/bin`.

## Build and run

    scripts/nullmoth/build-macos-x64-vulkan.sh
    scripts/nullmoth/run-nvk.sh build-vulkan/bin/llama-bench --list-devices
    scripts/nullmoth/run-nvk.sh build-vulkan/bin/llama-bench -m model.gguf -ngl 99

`run-nvk.sh` sets `VK_ICD_FILENAMES` to NullMoth's `nvk_icd.json` for that process.
For a CPU-only baseline, run the binary directly without `run-nvk.sh`, so no
Vulkan device is visible.
