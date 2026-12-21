# Galaxy Tab S10 Ultra (Dimensity 9300+ / Immortalis-G720 MC12) – PRoot Status

As of: 2026-12-21 (Debian 13 Trixie PRoot, XFCE4, Termux:X11, PulseAudio TCP)

## What Works
- **Desktop & Audio:** `./desktop` (XFCE / Termux:X11) and PulseAudio (`127.0.0.1:4713`) run reliably.
- **Driver Detection:** `mali-panvk` + Mesa/Zink reports OpenGL 4.6 (Compatibility Profile) (`Mesa 25.0.7-2+deb13u1`), and Dawn/WebGPU detects `PanVK-G720-Immortalis MC12`.

## Measured Limits
- `glmark2` (windowed, VSync off): ~96–102 FPS in early scenes.
- `glmark2 --off-screen`: 211 (Run 1, `terrain` 47 FPS) / 207 (Run 2, `terrain` 53 FPS).
- `vkmark` (`xcb`, `MESA_VK_WSI_DEBUG=sw`): 136.
- **Main Bottlenecks:** `MESA_VK_WSI_DEBUG=sw` (no zero-copy in unrooted PRoot), Zink translation overhead, PanVK maturity on G720, and high X11 resolution (`2960x1848`).

## Known Blockers
- **Chromium 156 / YouTube:** The `/usr/local/bin/chromium` wrapper (backup: `/usr/local/bin/chromium.bak`) contained `--disable-gpu`, `--disable-software-rasterizer`, and `1 MB` caches. After removing those restrictions, the GPU process on `chrome://gpu` still crashes three times with `exit 256` and falls back to software rendering.

## Next Steps
1. Clean up `/usr/local/bin/chromium`.
2. Test `exit 256` against `--use-angle=vulkan` vs. SwiftShader/software GL.
3. Re-verify with reduced Termux:X11 resolution/scaling.
