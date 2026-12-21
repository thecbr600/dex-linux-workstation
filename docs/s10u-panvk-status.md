# Galaxy Tab S10 Ultra (Dimensity 9300+ / Immortalis-G720 MC12) – PRoot Status

Stand: 2026-12-21 (Debian 13 Trixie PRoot, XFCE4, Termux:X11, PulseAudio TCP)

## Was funktioniert
- Desktop & Audio: `./desktop` (XFCE / Termux:X11) und PulseAudio (`127.0.0.1:4713`) laufen stabil.
- Treiber-Erkennung: `mali-panvk` + Mesa/Zink meldet OpenGL 4.6 (Compatibility Profile) (`Mesa 25.0.7-2+deb13u1`), Dawn/WebGPU erkennt `PanVK-G720-Immortalis MC12`.

## Gemessene Grenzen
- `glmark2` (windowed, VSync aus): ~96–102 FPS in frühen Szenen.
- `glmark2 --off-screen`: 211 (Lauf 1, `terrain` 47 FPS) / 207 (Lauf 2, `terrain` 53 FPS).
- `vkmark` (`xcb`, `MESA_VK_WSI_DEBUG=sw`): 136.
- Hauptbremsen: `MESA_VK_WSI_DEBUG=sw` (kein Zero-Copy im ungerooteten PRoot), Zink-Overhead, PanVK-Reifegrad für G720 sowie hohe X11-Auflösung (`2960x1848`).

## Bekannte Blocker
- Chromium 156 / YouTube: Wrapper `/usr/local/bin/chromium` (Backup: `/usr/local/bin/chromium.bak`) enthielt `--disable-gpu`, `--disable-software-rasterizer` und `1 MB`-Caches. Nach Entfernen der Sperren crasht der GPU-Prozess auf `chrome://gpu` weiterhin dreimal mit `exit 256` und fällt auf Software-Rendering zurück.

## Nächste Schritte
1. `/usr/local/bin/chromium` sauber bereinigen.
2. `exit 256` gegen `--use-angle=vulkan` vs. SwiftShader/Software-GL prüfen.
3. Mit reduzierter Termux:X11-Auflösung/Skalierung gegenprüfen.
