# dex-linux-workstation

[![GitHub Stars](https://img.shields.io/github/stars/thecbr600/dex-linux-workstation?style=flat&logo=github)](https://github.com/thecbr600/dex-linux-workstation/stargazers)
[![Open Issues](https://img.shields.io/github/issues/thecbr600/dex-linux-workstation?style=flat&logo=github&color=brightgreen)](https://github.com/thecbr600/dex-linux-workstation/issues)
[![Closed Issues](https://img.shields.io/github/issues-closed/thecbr600/dex-linux-workstation?style=flat&logo=github&color=blue)](https://github.com/thecbr600/dex-linux-workstation/issues?q=is%3Aissue+is%3Aclosed)
[![License](https://img.shields.io/github/license/thecbr600/dex-linux-workstation?style=flat)](https://github.com/thecbr600/dex-linux-workstation/blob/main/LICENSE)
![Platform](https://img.shields.io/badge/SoC-Snapdragon%20%7C%20MediaTek-blueviolet?style=flat&logo=android)
![Total Unique Clones](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/badges/clones.json)

A lean, low-latency, reproducible **Debian 13 (Trixie)** desktop workstation running on Android via Termux, PRoot, and Termux:X11 — no root (Knox `0x0` intact), no VNC, direct host GPU acceleration, and full audio support.

Built and tested daily on modern flagship hardware (e.g., Samsung Galaxy S25/S26 Ultra, Galaxy Tab S10 Ultra), delivering the desktop workflow the discontinued official *Linux on DeX* originally promised.

- **Proof of Concept Video:** [Watch on YouTube](https://youtu.be/3X4EliaiAoY)
- **Documentation & Benchmarks:** [Project Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki) | [Compatibility List](COMPATIBILITY.md)

### At a Glance: Why This Exists

- **Real-world baseline:** Used daily on a **Galaxy S26 Ultra (16 GB RAM, Snapdragon 8 Elite Gen 5 / Adreno 840)** docked to a 32" monitor — replacing ~99% of everyday laptop work (desktop, coding, local Vulkan/Zink, plus cloud gaming such as GeForce NOW for AAA titles).
- **What this isn't:** No wrapper APK, no VNC bridge, no frozen third-party disk images, no root. Just transparent shell scripts pulling standard upstream packages (**Termux + Termux:X11 + Debian 13**).
- **Known PRoot limits:** No native Docker/cgroups, no `systemd` as PID 1, and no kernel-level anti-cheat games.

### Verified Real-World Telemetry (No Root)

| 30-Minute Compiler & Load Baseline | 4.26-Hour Docked Soak Test (S26 Ultra, 80% PD Bypass) |
| :---: | :---: |
| ![30m Soak Telemetry](docs/assets/soak_30m_telemetry.png) | ![4.26h S26 Ultra Soak Telemetry](docs/assets/snapdragon_s26u_4h_telemetry.png) |

| Benchmark / Metric | Result | Verified Details |
| :--- | :---: | :--- |
| **30m Redis Source Builds** | **9 / 9 Builds** (`Exit 0`) | 31.8 min continuous `make` (`Ø 3m 30s`/build, 8.3% variance, 0 PPK kills) |
| **4.26h SoC Temperature** | **36.0 °C** Median | Mean 37.6 °C (`31–75 °C` range), Light 70% profile, zero thermal throttling |
| **4.26h Battery Temperature** | **26.7 °C** Median | Mean 27.2 °C (`25.0–30.3 °C`), near-ambient with zero thermal runaway |
| **4.26h Battery Level Drift** | **0.0 %** (`80% → 80%`) | Full USB-C Power Delivery bypass confirmed across 473 samples (256 min) |
| **4.26h RAM Footprint / LMK** | **~10.1 GB** / **0 Kills** | Stable allocation (`9.4–11.5 GB`), zero Android Low Memory Killer events |

---

## 1. Required Android APKs

Download and install the official GitHub releases — do **not** use the Google Play Store build, which is a diverging, unsupported fork with mismatched signing keys and platform restrictions that break IPC between Termux and Termux:X11:

- **Termux:** [GitHub Releases](https://github.com/termux/termux-app/releases) (`termux-app_...github-debug_arm64-v8a.apk`)
- **Termux:X11:** [Nightly Releases](https://github.com/termux/termux-x11/releases/tag/nightly) (`termux-x11-universal-debug.apk`)
- **Termux:API *(optional, for benchmark telemetry & AI watch alerts)*:** [GitHub Releases](https://github.com/termux/termux-api/releases) (`termux-api-app_...github.debug.apk`)

> **Important Android Requirement:** Disable Android's **Phantom Process Killer** (*Settings > Developer options > Disable child process restrictions*) and set battery usage for **Termux** and **Termux:X11** to **Unrestricted**. See the [Android Setup Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki/Android-Setup) for ADB commands and details.

---

## 2. Quick Start (2-Step Modular Installation)

Runs completely in user space inside **Termux** (no root required).

- **Setup time:** ~20 minutes (first-time installation)
- **Storage required:** ~4–5 GB installed (~6 GB free recommended for base Debian + XFCE4 + apps + GPU setup; optional `DeX AI` models require additional space)

### Step 1: Base System Setup
Installs Debian 13 (Trixie) with a lean XFCE4 desktop, core apps (Chromium, LibreOffice, GIMP, MPV), native Termux:X11 UNIX socket rendering, and PulseAudio TCP sound:
```bash
pkg update -y && pkg install curl -y && curl -fsSL https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/setup.sh | bash
```

### Step 2: Direct GPU Acceleration (Turnip / Adreno)
Direct Adreno Vulkan acceleration (**Turnip-KGSL + Zink**) replaces the legacy VirGL/virpipe bridge without touching `setup.sh`.

1. Follow the Turnip/Vulkan setup in the Wiki:
   - **[Gaming & GPU: Turnip, Box64 & Wine/DXVK](https://github.com/thecbr600/dex-linux-workstation/wiki/Gaming-Turnip-Box64-Wine)**
2. Patch your `~/desktop` and `~/mobile` starters automatically via **[addon/install-turnip.sh](addon/install-turnip.sh)** (idempotent, creates `.bak` backups):
```bash
curl -fsSL https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/install-turnip.sh | bash
```

> **Note:** Legacy VirGL (`addon/install-gpu.sh`) has been retired. For **MediaTek Immortalis (`PanVK` + `Zink` + `proot-fast`)**, see [Section 4.1](#41-mediatek-status-direct-gpu-pipeline-finalized) and the **[MediaTek / PanVK Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki/MediaTek-Experimental)**.

### Clean Uninstall
Remove the Debian 13 rootfs (and all data inside it) along with the launcher scripts from Termux at any time:
```bash
proot-distro remove debian && rm -f ~/desktop ~/mobile
```
To remove everything with zero traces on Android, simply uninstall **Termux** and **Termux:X11**.

---

## 3. Optional Add-ons

Extend your workstation after completing the base setup.

> **Tip:** If you install both **GPU Acceleration** and **Auto-Close X11**, run `autoclose.sh` **last** so the XFCE logout hook is preserved.

- **Local GPU AI Workstation (`DeX AI`)** — On-demand Adreno/Vulkan `llama-server` proxy (`0 MB` idle footprint, `Qwen3-4B Q5_K_M`, standalone desktop launcher, and Wear OS RAM/thermal alerts):
  ```bash
  curl -fsSL https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/dex-ai/install.sh | bash
  ```
- **VS Code Server** — Browser-based VS Code (`code-server`) for local development:
  ```bash
  curl -fsSL https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/install-code-server.sh | bash
  ```
- **Super Key Mapping** — Maps the hardware Super/Meta key to open the XFCE application menu:
  ```bash
  curl -fsSL https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/enable-super-key.sh | bash
  ```
  > *Samsung DeX:* Enable **Intercept system shortcuts** in **Termux:X11 → Preferences → Keyboard**, allow **Termux:X11 KeyInterceptor** in Android Accessibility, and restart Termux:X11 ([details](https://github.com/thecbr600/dex-linux-workstation/wiki/Android-Setup#super--windows-key-on-samsung-dex)).
- **Home Screen Shortcuts** *(native Termux)* — Creates 1-tap `DeX Desktop` & `DeX Mobile` icons via `Termux:Widget`:
  ```bash
  curl -fsSL https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/shortcuts.sh | bash
  ```
- **Auto-Close X11 on Logout** *(native Termux)* — Closes `Termux:X11` and background services automatically when logging out of XFCE:
  ```bash
  curl -fsSL https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/autoclose.sh | bash
  ```

---

## 4. Deep Dive, Benchmarks & Architecture

Full technical documentation, telemetry charts, and troubleshooting guides live in the **[Project Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki)**:

- **[Android Setup & Prerequisites](https://github.com/thecbr600/dex-linux-workstation/wiki/Android-Setup)** — Phantom Process Killer, battery settings, and `Termux:Widget` setup.
- **[Architecture & Stack](https://github.com/thecbr600/dex-linux-workstation/wiki/Architecture)** — PulseAudio TCP bridge, X11 UNIX sockets, and the LMK-safe Chromium wrapper.
- **[Hardware & Benchmarks](https://github.com/thecbr600/dex-linux-workstation/wiki/Hardware-and-Benchmarks)** — Snapdragon vs. MediaTek (`glmark2`), 30-minute sustained load & 4.26-hour S26 Ultra soak telemetry, and full Redis source build verification.
- **[Local GPU AI & Watch Telemetry](https://github.com/thecbr600/dex-linux-workstation/wiki/Local-GPU-AI)** — On-demand Vulkan `llama-server` proxy, custom `.gguf` model overrides, and Wear OS RAM/thermal watchdog.
- **[Gaming: Turnip, Box64 & Wine/DXVK](https://github.com/thecbr600/dex-linux-workstation/wiki/Gaming-Turnip-Box64-Wine)** — Direct Adreno 840 Vulkan driver setup, `mailbox` Termux:X11 flicker fix, Box64 Dynarec flags, and DXVK HUD verification.
- **[MediaTek / PanVK & `proot-fast`](https://github.com/thecbr600/dex-linux-workstation/wiki/MediaTek-Experimental)** — Dimensity 9300+ / Immortalis-G720 direct `/dev/mali0` GPU pipeline (`PanVK` + `Zink`), minimal `PR_ioctl`-only `proot-fast` (`v5.1.107.105`), A/B benchmarks, and X11/WSI fixes.
- **[Troubleshooting & FAQ](https://github.com/thecbr600/dex-linux-workstation/wiki/Troubleshooting-and-FAQ)** — Common PRoot constraints, VPN routing, and CDN cache tips.

### 4.1 MediaTek Status: Direct GPU Pipeline & Zero-Copy X11

On the Galaxy Tab S10 Ultra (Dimensity 9300+ / Immortalis-G720 MC12, 16 GB RAM, non-root), the direct `/dev/mali0` pipeline (**PanVK v1.7.0** `f434375`, Vulkan 1.4 + Debian **Mesa `25.0.7-2+deb13u1` Zink**, OpenGL 4.6) is working and in daily-driver validation. To remove GPU `ptrace` overhead without breaking Debian packaging, `proot-fast` ports only the minimal `PR_ioctl` Seccomp-BPF filter (based on DroidDeck `0004` / `0013`) onto upstream `termux/proot v5.1.107.105` — keeping `statx` (`stat:0:0:2`), `setpriv` (`RC 0`), and `apt` / `man-db` intact.

With an `EINTR`-safe `poll()` wait before `sync_file` import in `wsi_common_drm.c` (aligned with the open upstream [`JimVulkan/mali-panvk` PR #48](https://github.com/JimVulkan/mali-panvk/pull/48)), the earlier `MESA_VK_WSI_DEBUG=sw` workaround has been retired in favor of **flicker-free Zero-Copy** on Termux:X11 (`sw` remains only as a fallback/baseline).

| A/B Metric (`PanVK-G720-Immortalis MC12`) | Before / Baseline | After (`proot-fast` + Zero-Copy) | Notes / Delta |
| :--- | :---: | :---: | :--- |
| PRoot `ioctl()` interceptions (1 s `glmark2`) | `755` | **`0`** | −100% `ptrace` stops on GPU path |
| Vulkan headless (`vkmark`, `clear`) | `~307 FPS` | **`918 FPS`** | ~3.0× speedup (`proot-fast` A/B) |
| OpenGL 4.6 / Zink (`glmark2 --off-screen`, 3-scene: `build`/`jellyfish`/`refract`) | `204` | **`251`** | +23.0% (`build` +28.4%, `jellyfish` +25.8%) |
| Windowed X11 `terrain` (`800×600`, `sw` vs. `llvmpipe` / Zero-Copy) | `1 FPS` (`2333 ms`) | **`78–86 FPS`** | Dec 25 `sw` was `67–77 FPS` (`13.1 ms`); `69 FPS` deep in 33-scene run |
| Windowed X11 `vkmark` (`--winsys xcb -b clear`) | `150 FPS` (`sw`) | **`521–612 FPS`** | `577 FPS` (`1.733 ms`) at full clock |
| Full windowed `glmark2` (`800×600`, 33 scenes) | `101` (`sw`*) | **`259`** | Full clock; 20/33 scenes sit at `~280 FPS` (`272–288 FPS`) |
| `glmark2` `1600×900` (`jellyfish` / `refract`) | `59 FPS` (`sw`, `jellyfish`) | **`171–172` / `130–132 FPS`** (Eco) | Full clock: `183 / 134 FPS` on-screen vs. `229 / 153 FPS` off-screen |

*\*Dec 25 `MESA_VK_WSI_DEBUG=sw` baseline capped simple windowed scenes around `~105–110 FPS` due to SW-present overhead. Our daily profile intentionally uses Samsung's **70% CPU cap** (`1.60 / 2.40 / 2.40 GHz`) for sustained thermals; unlocking full clocks (`2.00 / 2.85 / 3.40 GHz`) adds ~9–11% in short blocks (`800×600` 4-scene: `193 → 210`; 3-scene: `167 → 186`; isolated cold `refract`: `178–180 → 190 FPS`), while heavy sustained scenes dip under sequence/thermal load. At `1600×900`, Termux:X11 adds `~1 ms`/frame over `--off-screen`. See the **MediaTek/PanVK Wiki** (link here) for full traces, fixed regressions, and ongoing `dma_heap` / soak-test validation.*
---

## 5. Scope & Support Policy

This project is an opinionated blueprint for desktop-replacement workflows on **modern flagship mobile hardware**:

- **Hardware Baseline:** Modern ARM64 flagship SoC (Snapdragon 8 Gen / 8 Elite series — e.g., S26 Ultra with Snapdragon 8 Elite Gen 5 / Adreno 840 — or MediaTek Dimensity 9000+ series), **12 GB+ RAM** (16 GB recommended), and **UFS 3.1 / 4.0** storage.
- **No Legacy / Budget Support:** Issues regarding performance on sub-spec or legacy devices will be closed without triage.
- **Debian 13 (Trixie) Only:** Alternate distributions (Ubuntu, Arch, Kali) are out of scope.
- **Contributing:** PRs and technical discussions around **Turnip / Adreno** tuning, **MediaTek (`PanVK` / `Zink` / `proot-fast`)** daily-driver validation, `seccomp`/PRoot overhead, and automated storage sync (`rclone`) are welcome.

---

## 6. Upstream Watch: AVF & Native Linux on Android

We stay intentionally on **Termux + PRoot** with direct host GPU access (no root, Knox `0x0` intact), because many current Snapdragon flagships still report *"Only protected VMs are supported"* and do not expose the non-protected VMs required by Android's **Linux Terminal (AVF)**. We continue to monitor AVF and the broader Linux-on-Android ecosystem; once a hybrid VM + host-GPU workflow matures into a genuine, stable upgrade, we will build, verify, and ship it here.

---

## 7. Credits & Acknowledgments

This workstation stands on the shoulders of upstream open-source projects — our role is clean integration, verification, and long-term maintenance:

- **[Termux](https://github.com/termux/termux-app), [Termux:X11](https://github.com/termux/termux-x11), [proot-distro](https://github.com/termux/proot-distro) & [termux/proot](https://github.com/termux/proot)** — Core userspace runtime, native X11 UNIX-socket display server, and PRoot foundation.
- **Debian Project & XFCE** — Upstream Debian 13 (Trixie) ARM64 userland and lightweight desktop environment.
- **Mesa (`Turnip`, `PanVK`, `Zink`)** — Open-source Vulkan and OpenGL-over-Vulkan graphics drivers for Adreno and Mali/Immortalis GPUs.
- **[DroidDeck](https://github.com/Droid-Deck/DroidDeck)** — Upstream `PR_ioctl` Seccomp-BPF filter work (`0004`/`0013`) that our minimal `proot-fast` port builds upon.
- **[JimVulkan/mali-panvk](https://github.com/JimVulkan/mali-panvk)** — Upstream Android `kbase` (`/dev/mali0`) PanVK driver work enabling direct Mali/Immortalis acceleration without root.
- **Optional Add-on Ecosystem** — `llama.cpp` (`DeX AI`), `code-server`, `Box64`, `Wine`, and `DXVK`.

---

## License & Media Reuse

Distributed under the repository **[LICENSE](https://github.com/thecbr600/dex-linux-workstation/blob/main/LICENSE)**. Screenshots and telemetry charts in `docs/assets/` may be reused in articles and reviews with attribution.
