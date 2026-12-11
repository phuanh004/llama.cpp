# llama.cpp on the AMD iGPU of a Hackintosh (macOS x86_64, Metal)

A branch of the fork, not an upstream change. ggml-metal uses the system default
Metal device; on an AMD-iGPU Hackintosh (e.g. Renoir via NootedRed) that is the
iGPU. This build is the AMD baseline next to the NVIDIA Vulkan build on the
`nullmoth/macos-x64-vulkan` branch.

    scripts/nullmoth/build-macos-x64-metal.sh
    build-metal/bin/llama-bench --list-devices
    build-metal/bin/llama-bench -m model.gguf -ngl 99

Only cmake, ninja and the Xcode Command Line Tools are needed. Integrated GPUs
may report a small `recommendedMaxWorkingSetSize`; lower `-ngl` if a model does
not fit.
