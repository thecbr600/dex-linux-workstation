# Chromium Hardware Acceleration in Debian PRoot (`libpci_fix.so` + `ANGLE_VULKAN`)

**Date:** 2026-12-30  
**Environment:** Debian GNU/Linux 13 (`trixie`, `arm64`), `Linux 6.17.0-PRoot-Distro`, Termux:X11, Snapdragon 8 Elite / Adreno 840 (`0x44050A31`), Turnip (`/opt/turnip-kgsl`, Vulkan `1.4.370`, Mesa `26.99.99`), Chromium `156.0.8078.159-1~deb13u1`

## Problem & Root Cause

1. **Legacy wrapper disabled the GPU:** `/usr/local/bin/chromium` (and `/usr/local/bin/chrome`) still carried old stability/LMK workaround flags: `--disable-gpu`, `--disable-software-rasterizer`, `--renderer-process-limit=1`, `--js-flags="--max-old-space-size=512"`, `--disk-cache-size=1048576`, and `--media-cache-size=1048576`.
2. **Silent GPU process crash (`exit_code=256` / `exit(1)`):** Without `--disable-gpu`, the Chromium GPU process exited immediately across every tested backend (`default`, `angle-gl`, `angle-gl-egl`, `angle-vulkan`, and `angle-swiftshader`). An `LD_PRELOAD` backtrace hook on `exit` / `_exit` / `_Exit` identified the caller:
   ```text
   chromium -> /lib/aarch64-linux-gnu/libpci.so.3(+0xaed4) -> libpci.so.3(+0x3650) -> exit(1)
   ```
   Under Android/PRoot, `/proc/bus/pci/devices` is inaccessible (`Permission denied` / `Keine Berechtigung`), causing `libpci.so.3`'s default error handler to call `exit(1)` before GL, EGL, or Vulkan initialization ever starts.
3. **Ruled-out red herrings:**
   - `/usr/lib/chromium/libEGL.so` and `libGLESv2.so` (6,112 bytes each, no exported EGL/GLES symbols) are not the crash trigger (`dpkg -V chromium` passed cleanly).
   - `gtk_*` / `libgvfsdbus.so` symbol lookup errors in `LD_DEBUG=libs` are normal symbol probing.
   - `/etc/chromium/policies/managed/workstation-shield.json` only defines a tracker `URLBlocklist`.
   - Unsetting `VK_ICD_FILENAMES`, `GALLIUM_DRIVER`, and `MESA_LOADER_DRIVER_OVERRIDE` did not change the `exit(1)` behavior.
4. **Profile-level blocker:** The regular user profile (`/root/.config/chromium/Local State`) still had `"hardware_acceleration_mode":{"enabled":false}`, preventing `libvulkan_freedreno.so` from loading even with the fixed wrapper active.

## Solution

### 1. `LD_PRELOAD` shim: `/usr/local/src/libpci_fix.c` -> `/usr/local/lib/libpci_fix.so`

Redirects `fopen()` / `fopen64()` calls targeting `/proc/bus/pci/devices` to `/dev/null` so `libpci` cleanly sees zero PCI devices. **Must be compiled with Debian's glibc compiler (`/usr/bin/gcc`)**, not Termux's Bionic `clang`.

```c
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>

static FILE *(*real_fopen)(const char *, const char *) = NULL;
static FILE *(*real_fopen64)(const char *, const char *) = NULL;

FILE *fopen(const char *path, const char *mode) {
    if (!real_fopen) real_fopen = dlsym(RTLD_NEXT, "fopen");
    if (path && strcmp(path, "/proc/bus/pci/devices") == 0)
        return real_fopen("/dev/null", mode);
    return real_fopen(path, mode);
}

FILE *fopen64(const char *path, const char *mode) {
    if (!real_fopen64) real_fopen64 = dlsym(RTLD_NEXT, "fopen64");
    if (!real_fopen64) real_fopen64 = dlsym(RTLD_NEXT, "fopen");
    if (path && strcmp(path, "/proc/bus/pci/devices") == 0)
        return real_fopen64("/dev/null", mode);
    return real_fopen64(path, mode);
}
```

Build & install (deployed):

```bash
/usr/bin/gcc -shared -fPIC /usr/local/src/libpci_fix.c -o /usr/local/lib/libpci_fix.so -ldl
chmod 755 /usr/local/lib/libpci_fix.so
```

### 2. Wrapper: `/usr/local/bin/chromium` and `/usr/local/bin/chrome`

`LD_PRELOAD` is scoped strictly to this wrapper (not set system-wide). `--enable-gpu-rasterization` is already provided by `/etc/chromium.d/default-flags`; `--no-sandbox` and `--disable-dev-shm-usage` remain required for PRoot.

```bash
#!/bin/bash
export LD_PRELOAD="/usr/local/lib/libpci_fix.so${LD_PRELOAD:+:$LD_PRELOAD}"
export MESA_VK_WSI_DEBUG=sw
exec /usr/bin/chromium \
  --no-sandbox \
  --test-type \
  --disable-dev-shm-usage \
  --ozone-platform=x11 \
  --ignore-gpu-blocklist \
  --use-gl=angle \
  --use-angle=vulkan \
  --enable-features=Vulkan \
  "$@"
```

Backups: `/usr/local/bin/chromium.bak.20261230`, `/usr/local/bin/chrome.bak.20261230`, `/root/.config/chromium/Local State.bak.20261230`.  
Unchanged: `dex-ai-ui`, `dex-vscode-ui`.

### 3. Re-enable hardware acceleration in profile

Updated `/root/.config/chromium/Local State`: `"hardware_acceleration_mode":{"enabled":true}`.

## Backend Selection After `libpci_fix.so`

| Backend | 6 s Probe | Notes |
| :--- | :--- | :--- |
| `default` | `RC=124`, 0 crashes | Continuous `glXGetSyncValuesOML failed.` log spam (~16.6 ms interval) |
| `angle-gl` (GLX/Zink) | `RC=124`, 0 crashes | Continuous `glXGetSyncValuesOML failed.` log spam (~16.6 ms interval) |
| `angle-gl-egl` | `RC=124`, 0 crashes | Grey window / brief hang in live test without `MESA_VK_WSI_DEBUG=sw` |
| **`angle-vulkan` + `MESA_VK_WSI_DEBUG=sw`** | **`RC=124`, 0 crashes** | **Clean & active (`GaneshVulkan`, 80 ms init, `GPU process crash count: 0`)** |

## Verification (`chrome://gpu` & `/proc/$GPUPID/maps`)

- **Loaded in GPU process:** `/opt/turnip-kgsl/lib/aarch64-linux-gnu/libvulkan_freedreno.so` and `/usr/local/lib/libpci_fix.so`
- **Renderer:** `ANGLE (Qualcomm, Vulkan 1.4.370 (Turnip Adreno (TM) 840 (0x44050A31)), turnip Mesa driver-26.99.99)`
- **Skia Backend:** `GaneshVulkan` (`Display type: ANGLE_VULKAN`, `Initialization time: 80`, `GPU process crash count: 0`)
- **Active features:** Canvas, Compositing, Multiple Raster Threads, OpenGL, Rasterization on all pages, Vulkan, WebGL, WebGPU
- **Video decode caveat:** `Video Decode: Hardware accelerated` in `chrome://gpu` is a side effect of `--ignore-gpu-blocklist`. `chrome://media-internals` confirms `VaapiVideoDecoder` is rejected (`kUnsupportedConfig`) and AV1 decoding runs on CPU via `Dav1dVideoDecoder` (`kIsPlatformVideoDecoder: false`).

## Benchmarks (YouTube `7z9KEJPt8_s`, `av01` / `opus`)

| Configuration | Resolution | Viewport | Dropped Frames | Rate |
| :--- | :--- | :--- | :--- | :--- |
| Legacy wrapper (`--disable-gpu`, 1 proc, 512 MB, 1 MiB cache) | 854x480@25 | 1725x970*1.04 | 171 / 740 | 23.1% |
| No limits, explicit `--disable-gpu` | 1280x720@25 | 1134x638*1.56 | 295 / 1557 | 18.9% |
| Default (GPU crash via `libpci.so.3` -> fallback) | 1280x720@25 | 1134x638*1.56 | 587 / 1985 | 29.6% |
| `ANGLE_VULKAN` + `libpci_fix.so` + `MESA_VK_WSI_DEBUG=sw` | 1280x720@25 | 801x451*1.56 | 2 / 1942 | 0.10% |
| `ANGLE_VULKAN` + `libpci_fix.so` + `MESA_VK_WSI_DEBUG=sw` | 1920x1080@25 | 801x451*1.56 | 2 / 1097 | 0.18% |
| `ANGLE_VULKAN` + `libpci_fix.so` + `MESA_VK_WSI_DEBUG=sw` | 1920x1080@25 | 1132x637*1.56 | 3 / 2471 | 0.12% |

## Memory Baseline (Without Heap/Process Caps)

- `free -h`: `14 GiB` RAM (`11 GiB` used, `3.2 GiB` available), `4.0 GiB` swap (`4.0 GiB` used, `17 MiB` free)
- Chromium (`13–14` processes): `1681 MiB` RSS (includes double-counted shared libraries); actual `smaps_rollup` footprint: **`947 MiB` PSS**, **`663 MiB` Private Dirty** (~6.6% of 14 GiB)
- Remaining RAM/swap pressure originates outside PRoot (Android system/apps).

## Open Items & Maintenance Notes

- [ ] **Monitor LMK / swap pressure** during daily use (no hard caps currently active). Targeted fallback flags if needed: `--force-gpu-mem-available-mb=512`, `--js-flags="--max-old-space-size=640"`, `--renderer-process-limit=4`, plus switching Memory Saver from *Max* to *Balanced* with an exception for `youtube.com` (one tab reload observed on *Max*).
- [ ] **Harden launches outside `bash -ic`:** Add fallback `export VK_ICD_FILENAMES="${VK_ICD_FILENAMES:-/opt/turnip-kgsl/share/vulkan/icd.d/freedreno_icd.aarch64.json}"` to the wrapper and point these desktop entries at `/usr/local/bin/chromium`:
  - `/usr/share/applications/chromium.desktop` (override in `~/.local/share/applications/chromium.desktop`)
  - `/root/.local/share/applications/chrome-mjoklplbddabcmpepnokjaffbmgbkkgg-Default.desktop`
  - `/root/Desktop/chrome-mjoklplbddabcmpepnokjaffbmgbkkgg-Default.desktop`
  *(Note: `/root/Desktop/Chromium.desktop` already uses `bash -ic "/usr/local/bin/chrome %U"`.)*
- [ ] **Further testing:** `1080p60` / `4K` AV1 playback, and optionally checking whether `MESA_VK_WSI_DEBUG=sw` is strictly required under `ANGLE_VULKAN`.
- [ ] **Cleanup** (if still present): `/tmp/chr-gpu-test`, `/tmp/chr-*.log`, `/tmp/exit_trace.*`, `/tmp/libpci_fix.*`.
- [ ] **After major `glibc` / `libpci` updates:** Rebuild `/usr/local/lib/libpci_fix.so` from `/usr/local/src/libpci_fix.c` if needed.
