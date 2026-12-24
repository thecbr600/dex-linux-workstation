# Dex-Linux-Workstation

[![GitHub Stars](https://img.shields.io/github/stars/thecbr600/dex-linux-workstation?style=flat&logo=github)](https://github.com/thecbr600/dex-linux-workstation/stargazers)
[![Open Issues](https://img.shields.io/github/issues/thecbr600/dex-linux-workstation?style=flat&logo=github&color=brightgreen)](https://github.com/thecbr600/dex-linux-workstation/issues)
[![Closed Issues](https://img.shields.io/github/issues-closed/thecbr600/dex-linux-workstation?style=flat&logo=github&color=blue)](https://github.com/thecbr600/dex-linux-workstation/issues?q=is%3Aissue+is%3Aclosed)
[![License](https://img.shields.io/github/license/thecbr600/dex-linux-workstation?style=flat)](https://github.com/thecbr600/dex-linux-workstation/blob/main/LICENSE)
![Platform](https://img.shields.io/badge/SoC-Snapdragon%20%7C%20MediaTek-blueviolet?style=flat&logo=android)
![Unique Clones](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/badges/clones.json)

A robust, low-latency **Debian 13 (Trixie)** desktop environment running natively on Android via Termux, PRoot, and Termux:X11.

No VNC, no root required (Knox `0x0` intact), and full audio support. Tested and optimized for modern flagship hardware (e.g., Samsung Galaxy S25/S26 Ultra, Galaxy Tab S10 Ultra), delivering the hardware-accelerated desktop workflow the discontinued official *Linux on DeX* originally promised.

- **Proof of Concept Video:** [Watch on YouTube](https://youtu.be/3X4EliaiAoY?is=9dkTdEM-_ZWulJTe)
- **Documentation & Benchmarks:** [Project Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki) | [Compatibility List](COMPATIBILITY.md)

### Verified Real-World Telemetry (No Root)

| 30-Minute Compiler & Load Baseline | 4.26-Hour Docked Soak Test (S26 Ultra, 80% PD Bypass) |
| :---: | :---: |
| ![30m Soak Telemetry](docs/assets/soak_30m_telemetry.png) | ![4.26h S26 Ultra Soak Telemetry](docs/assets/snapdragon_s26u_4h_telemetry.png) |

| Benchmark / Metric | Result | Verified Details |
| :--- | :---: | :--- |
| **30m Redis Source Builds** | **9 / 9 Builds** (`Exit 0`) | 31.8 min continuous `make` (`Ø 3m 30s`/build, 8.3% variance, 0 PPK kills) |
| **4.26h SoC Temperature** | **36.0 °C** Median | Mean 37.6 °C (`31–75 °C` range), Light 70% profile, zero thermal throttling |
| **4.26h Battery Temperature** | **26.7 °C** Median | Mean 27.2 °C (`25.0–30.3 °C`), cooler than ambient under continuous load |
| **4.26h Battery Level Drift** | **0.0 %** (`80% → 80%`) | Full USB-C Power Delivery bypass confirmed across 473 samples (256 min) |
| **4.26h RAM Footprint / LMK** | **~10.1 GB** / **0 Kills** | Stable allocation (`9.4–11.5 GB`), zero Android Low Memory Killer events |

---

## 1. Required Android APKs

Download and install the official GitHub releases (do **not** use the outdated Google Play Store builds, as mismatched signing keys break IPC between Termux and Termux:X11):

- **Termux:** [GitHub Releases](https://github.com/termux/termux-app/releases) (`termux-app_...github-debug_arm64-v8a.apk`)
- **Termux:X11:** [Nightly Releases](https://github.com/termux/termux-x11/releases/tag/nightly) (`termux-x11-universal-debug.apk`)
- **Termux:API *(optional, for benchmark telemetry & AI watch alerts)*:** [GitHub Releases](https://github.com/termux/termux-api/releases) (`termux-api-app_...github.debug.apk`)

> **Important Android Requirement:** Disable Android's **Phantom Process Killer** (*Settings > Developer options > Disable child process restrictions*) and set battery usage for **Termux** and **Termux:X11** to **Unrestricted**. See the [Android Setup Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki/Android-Setup) for ADB commands and details.

---

## 2. Quick Start (2-Step Modular Installation)

Run completely in user space inside **Termux**:

### Step 1: Base System Setup
Installs Debian 13 (Trixie) with a lean XFCE4 desktop, native Termux:X11 UNIX socket rendering, and PulseAudio TCP sound:
```bash
pkg update -y && pkg install curl -y && curl -fsSL [https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/setup.sh](https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/setup.sh) | bash
```

### Step 2: Hardware GPU Acceleration (Turnip / Adreno)
Direct Adreno Vulkan acceleration (**Turnip-KGSL + Zink**) replaces the legacy VirGL/virpipe bridge without touching `setup.sh`.

1. Follow the Turnip/Vulkan setup in the Wiki:
  - **[Gaming & GPU: Turnip, Box64 & Wine/DXVK](https://github.com/thecbr600/dex-linux-workstation/wiki/Gaming-Turnip-Box64-Wine)**
2. Patch your `~/desktop` and `~/mobile` starters automatically via **[addon/install-turnip.sh](addon/install-turnip.sh)** (idempotent, creates `.bak` backups):

```bash
curl -fsSL [https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/install-turnip.sh](https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/install-turnip.sh) | bash
```

> **Note:** Legacy VirGL (`addon/install-gpu.sh`) has been retired. For **MediaTek Immortalis (`PanVK` + `Zink` + `proot-fast`)** — where the GPU pipeline is now finalized and entering daily-driver testing — see the **[MediaTek / PanVK Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki/MediaTek-Experimental)**.

---

## 3. Optional Add-ons

Extend your workstation after completing the base setup.

> **Tip:** If you install both **GPU Acceleration** and **Auto-Close X11**, run `autoclose.sh` **last** so the XFCE logout hook is preserved.

- **Local GPU AI Workstation (`DeX AI`)** — Native Adreno/Vulkan `llama-server` managed by an on-demand proxy (`0 MB` idle footprint, `Qwen3-4B Q5_K_M`, standalone desktop launcher, and Wear OS RAM/thermal alerts):
  ```bash
  curl -fsSL [https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/dex-ai/install.sh](https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/dex-ai/install.sh) | bash
  ```
- **VS Code Server** — Browser-based VS Code (`code-server`) for local development:
  ```bash
  curl -fsSL [https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/install-code-server.sh](https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/install-code-server.sh) | bash
  ```
- **Super Key Mapping** — Maps the hardware Super/Meta key to open the XFCE application menu:
  ```bash
  curl -fsSL [https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/enable-super-key.sh](https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/enable-super-key.sh) | bash
  ```
  > *Samsung DeX:* Enable **Intercept system shortcuts** in **Termux:X11 → Preferences → Keyboard**, allow **Termux:X11 KeyInterceptor** in Android Accessibility, and restart Termux:X11 ([details](https://github.com/thecbr600/dex-linux-workstation/wiki/Android-Setup#super--windows-key-on-samsung-dex)).
- **Home Screen Shortcuts** *(native Termux)* — Creates 1-tap `DeX Desktop` & `DeX Mobile` icons via `Termux:Widget`:
  ```bash
  curl -fsSL [https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/shortcuts.sh](https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/shortcuts.sh) | bash
  ```
- **Auto-Close X11 on Logout** *(native Termux)* — Closes `Termux:X11` and background services automatically when logging out of XFCE:
  ```bash
  curl -fsSL [https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/autoclose.sh](https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/autoclose.sh) | bash
  ```

---

## 4. Deep Dive, Benchmarks & Architecture

All technical documentation, telemetry charts, and troubleshooting guides live in the **[Project Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki)**:

- **[Android Setup & Prerequisites](https://github.com/thecbr600/dex-linux-workstation/wiki/Android-Setup)** — Phantom Process Killer, battery settings, and `Termux:Widget` setup.
- **[Architecture & Stack](https://github.com/thecbr600/dex-linux-workstation/wiki/Architecture)** — PulseAudio TCP bridge, X11 UNIX sockets, and our LMK-safe Chromium wrapper.
- **[Hardware & Benchmarks](https://github.com/thecbr600/dex-linux-workstation/wiki/Hardware-and-Benchmarks)** — Snapdragon 8 Elite vs. MediaTek Dimensity 9300+ (`glmark2`), 30-minute sustained load & 4.26-hour S26 Ultra soak telemetry, and full Redis source build verification.
- **[Local GPU AI & Watch Telemetry](https://github.com/thecbr600/dex-linux-workstation/wiki/Local-GPU-AI)** — On-demand Vulkan `llama-server` proxy, custom `.gguf` model overrides, and Wear OS RAM/thermal watchdog.
- **[Gaming: Turnip, Box64 & Wine/DXVK](https://github.com/thecbr600/dex-linux-workstation/wiki/Gaming-Turnip-Box64-Wine)** — Direct Adreno 840 Vulkan driver setup, `mailbox` Termux:X11 flicker fix, Box64 Dynarec flags, and DXVK HUD verification.
- **[MediaTek / PanVK & `proot-fast`](https://github.com/thecbr600/dex-linux-workstation/wiki/MediaTek-Experimental)** — Dimensity 9300+ / Immortalis-G720 direct `/dev/mali0` GPU pipeline (`PanVK` + `Zink`), minimal `PR_ioctl`-only `proot-fast` (`v5.1.107.105`), A/B benchmarks, and X11/WSI fixes.
- **[Troubleshooting & FAQ](https://github.com/thecbr600/dex-linux-workstation/wiki/Troubleshooting-and-FAQ)** — Common PRoot constraints, VPN routing, and CDN cache tips.

---

## 4.1 MediaTek Status: GPU Pipeline Finalized (Entering Daily-Driver Testing)

> **Milestone Reached (Non-Root MediaTek Dimensity / Immortalis MC12):** The direct GPU pipeline on **Galaxy Tab S10 Ultra** (`PanVK` Vulkan 1.4 + `Zink` OpenGL 4.6 over `/dev/mali0`, Mesa 25.0.7) is now finalized and verified without breaking Debian package management. The stack is now transitioning into **real-world daily-driver testing**.

- **PRoot Removed from the GPU Hotpath (`proot-fast`):** Built a minimal-invasive port of only the `PR_ioctl` Seccomp-BPF filter (building on [DroidDeck](https://github.com/Droid-Deck/DroidDeck) `0004`/`0013`) onto upstream **`termux/proot v5.1.107.105`**. GPU `ioctl()` calls pass directly in-kernel (`SECCOMP_RET_ALLOW`), while `statx` file ownership (`stat:0:0:2`), `setpriv` (`RC 0`), and `apt`/`man-db` triggers remain 100% intact.
- **Verified A/B Results (`PanVK-G720-Immortalis MC12`):**
  - **PRoot `ioctl()` Interceptions (1 s `glmark2`):** `755` → **`0`** (**−100% `ptrace` stops** on the GPU path)
  - **Vulkan (`vkmark` headless, `clear`):** `~307 FPS` → **`918 FPS`** (**~3.0× speedup**)
  - **OpenGL 4.6 via Zink (`glmark2 --off-screen`, 3-scene A/B):** `204` → **`251`** (**+23.0%**, `build` +28.4%, `jellyfish` +25.8%)
  - **Windowed X11 (`MESA_VK_WSI_DEBUG=sw`, GPU vs. CPU `llvmpipe`):** `terrain` jumps from **`1 FPS` (`2333 ms`)** to **`67–77 FPS` (`13.1 ms`)**; full `glmark2` windowed score **`101`** (simple scenes cap around ~105–110 FPS due to Termux:X11 SW-present overhead, without falling back to `llvmpipe`).
- **Next Phase:** Real-world daily-driver validation (Chromium `chrome://gpu`, VS Code, audio, and long-session stability). Full technical write-up, regressions solved, and benchmark tables live in the **[MediaTek / PanVK Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki/MediaTek-Experimental)**.

---

## 5. Scope & Support Policy

This project is an opinionated blueprint for desktop-replacement workflows on **modern flagship mobile hardware**:

- **Hardware Baseline:** Modern ARM64 flagship SoC (Snapdragon 8 Gen series, MediaTek Dimensity 9000+ series), **12 GB+ RAM** (16 GB recommended), and **UFS 3.1 / 4.0** storage.
- **No Legacy / Budget Support:** Issues regarding performance on sub-spec or legacy devices will be closed without triage.
- **Debian 13 (Trixie) Only:** Alternate distributions (Ubuntu, Arch, Kali) are out of scope.
- **Contributing:** PRs and technical discussions around **Turnip / Adreno** optimizations, **MediaTek (`PanVK` / `Zink` / `proot-fast`)** tuning and daily-driver testing, `seccomp`/PRoot overhead, and automated storage sync (`rclone`) are welcome.

---

## 6. Upstream Watch: AVF & Native Linux on Android

We stay intentionally on **Termux + PRoot** with direct host GPU access (no root, Knox `0x0` intact), since most existing Snapdragon flagships still do not expose the non-protected VMs required by Android's **Linux Terminal (AVF)**. That said, we closely monitor **AVF** — along with the broader **Linux-on-Android** ecosystem (alternative runtimes, hypervisor changes, and GPU/compute backends). The moment something matures into a genuine, stable upgrade for this stack (such as a hybrid VM + host-GPU workflow), we will build, verify, and ship it here.
