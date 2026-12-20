#!/bin/sh
export DISPLAY="${DISPLAY:-:0}"
export VK_ICD_FILENAMES=/opt/turnip-kgsl/share/vulkan/icd.d/freedreno_icd.aarch64.json
export GALLIUM_DRIVER=zink
export MESA_LOADER_DRIVER_OVERRIDE=zink
export MESA_VK_WSI_PRESENT_MODE=mailbox
export BOX64_DYNAREC=1
exec box64 /opt/wine/bin/wine "$@"
