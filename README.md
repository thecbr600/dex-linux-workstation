# dex-linux-workstation

[![GitHub Stars](https://img.shields.io/github/stars/thecbr600/dex-linux-workstation?style=flat&logo=github)](https://github.com/thecbr600/dex-linux-workstation/stargazers)
[![Open Issues](https://img.shields.io/github/issues/thecbr600/dex-linux-workstation?style=flat&logo=github&color=brightgreen)](https://github.com/thecbr600/dex-linux-workstation/issues)
[![Closed Issues](https://img.shields.io/github/issues-closed/thecbr600/dex-linux-workstation?style=flat&logo=github&color=blue)](https://github.com/thecbr600/dex-linux-workstation/issues?q=is%3Aissue+is%3Aclosed)
[![License](https://img.shields.io/github/license/thecbr600/dex-linux-workstation?style=flat)](https://github.com/thecbr600/dex-linux-workstation/blob/main/LICENSE)
![Platform](https://img.shields.io/badge/SoC-Snapdragon%20%7C%20MediaTek-blueviolet?style=flat&logo=android)
![Total Unique Clones](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/badges/clones.json)

A lean, low-latency, reproducible **Debian 13 (Trixie)** desktop workstation running on Android via Termux, PRoot, and Termux:X11 — no root (Knox `0x0` intact), no VNC, direct host GPU acceleration (via optional SoC-specific setup), and full audio support.

Built and tested daily on modern flagship hardware (e.g., Samsung Galaxy S26 Ultra, Galaxy Tab S10 Ultra), delivering the desktop workflow the discontinued official *Linux on DeX* originally promised.

- **Proof of Concept Video:** [Watch on YouTube](https://youtu.be/3X4EliaiAoY)
- **Documentation & Benchmarks:** [Project Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki) | [Compatibility List](COMPATIBILITY.md)

### At a Glance: Why This Exists

- **Real-world baseline:** Used daily on a **Galaxy S26 Ultra (16 GB RAM, Snapdragon 8 Elite Gen 5 / Adreno 840)** docked to a 32" monitor — replacing ~99% of everyday laptop work (desktop, office, browsing, coding, local Vulkan/Zink, plus cloud gaming such as GeForce NOW for AAA titles).
- **Platform status:** Both **Snapdragon (Turnip-KGSL)** and **MediaTek (PanVK + `proot-fast` + Zero-Copy)** run GPU-accelerated desktops. **Chromium video optimization** is solved and verified on Snapdragon (S26 Ultra); it remains **open** on MediaTek (Tab S10 Ultra).
- **What this isn't:** No wrapper APK, no VNC bridge, no frozen third-party disk images, no root. Just transparent shell scripts pulling standard upstream packages (**Termux + Termux:X11 + Debian 13**).
- **Known limits:** No native Docker/cgroups, no `systemd` as PID 1, no kernel-level anti-cheat games, and occasional Android-side Termux:X11 frontend freezes (~2–3× observed since Sept 2026 — Debian, X11, and browser sessions stay alive underneath and resume immediately when reopening Termux:X11).

### Verified Real-World Telemetry (Snapdragon S26 Ultra, No Root)

| 30-Minute Compiler & Load Baseline | 4.26-Hour Docked Soak Test (S26 Ultra, 80% PD Bypass) |
| :---: | :---: |
| ![30m Soak Telemetry](docs/assets/soak_30m_telemetry.png) | ![4.26h S26 Ultra Soak Telemetry](docs/assets/snapdragon_s26u_4h_telemetry.png) |

| Benchmark / Metric | Result | Verified Details |
| :--- | :---: | :--- |
| **Idle Debian/XFCE Stack** | **477 MiB RAM** + **9 MiB Swap** | Real `PSS` / `SwapPss` across 41 processes incl. `termux-x11`, panel, audio & `code-server` (~400 MiB without `code-server`; Android/DeX UI excluded) |
| **YouTube 1080p25 (H.264)** | **~0.03% Drops** | `5 / 15,782` frames dropped with `libpci_fix.so` + `ANGLE_VULKAN` (GPU compositing via `GaneshVulkan`) |
| **YouTube 1080p25 (AV1)** | **0.12–0.18% Drops** | `3 / 2,471` & `2 / 1,097` frames dropped (vs. `18.9–29.6%` legacy/fallback); AV1 decodes on CPU (`Dav1dVideoDecoder`) |
| **30m Redis Source Builds** | **9 / 9 Builds** (`Exit 0`) | 31.8 min continuous `make` (`Ø 3m 30s`/build, 8.3% variance, 0 PPK kills) |
| **4.26h SoC Temperature** | **36.0 °C** Median | Mean 37.6 °C (`31–75 °C` range), Light 70% profile, zero thermal throttling |
| **4.26h Battery Temperature** | **26.7 °C** Median | Mean 27.2 °C (`25.0–30.3 °C`), near-ambient with zero thermal runaway |
| **4.26h Battery Level Drift** | **0.0 %** (`80% → 80%`) | Full USB-C Power Delivery bypass confirmed across 473 samples (256 min) |
| **4.26h Total Host RAM / LMK** | **~10.1 GB** / **0 Kills** | Full Android host + container (`9.4–11.5 GB`), zero Android Low Memory Killer events |

---

## 1. Required Android APKs

Download and install the official GitHub releases — do **not** use the Google Play Store build, which is a diverging, unsupported fork with mismatched signing keys and platform restrictions that break IPC between Termux and Termux:X11:

- **Termux:** [GitHub Releases](https://github.com/termux/termux-app/releases) (`termux-app_...github-debug_arm64-v8a.apk`)
- **Termux:X11:** [Nightly Releases](https://github.com/termux/termux-x11/releases/tag/nightly) (`termux-x11-universal-debug.apk`)
- **Termux:API *(optional, for benchmark telemetry)*:** [GitHub Releases](https://github.com/termux/termux-api/releases) (`termux-api-app_...github.debug.apk`)

> **Important Android Requirement:** Disable Android's **Phantom Process Killer** (*Settings > Developer options > Disable child process restrictions*) and set battery usage for **Termux** and **Termux:X11** to **Unrestricted**. See the [Android Setup Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki/Android-Setup) for ADB commands and details.

---

## 2. Quick Start (Modular Installation)

Runs completely in user space inside **Termux** (no root required).

- **Setup time:** ~20 minutes (first-time base installation)
- **Storage required:** ~4–5 GB installed (~6 GB free recommended for base Debian + XFCE4 + apps + GPU setup)

### Step 1: Base System Setup (All SoCs)
Installs **Debian 13 (Trixie)** with a lean XFCE4 desktop, core apps (Chromium, LibreOffice, GIMP, MPV), native Termux:X11 UNIX socket rendering, and PulseAudio TCP sound:
```bash
pkg update -y && pkg install curl -y && curl -fsSL [https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/setup.sh](https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/setup.sh) | bash
```

> **Important — What `setup.sh` does *not* include:** The base setup always runs on **stock Termux `proot`** without custom GPU drivers. It does **not** install `/opt/turnip-kgsl`, `libpci_fix.so`, the Chromium `ANGLE_VULKAN` wrapper, custom `mali-panvk`, **`proot-fast`**, or Zero-Copy WSI patches. On **MediaTek**, running only `setup.sh` gives you **no `proot-fast`**. Proceed to the SoC-specific Step 2 below.

### Step 2: SoC-Specific GPU & Browser Setup

Pick the path matching your device's GPU (legacy VirGL `addon/install-gpu.sh` is retired):

- **Qualcomm Snapdragon (Adreno / Turnip-KGSL + Zink):**
  1. Set up Turnip/Vulkan via **[Gaming & GPU: Turnip, Box64 & Wine/DXVK](https://github.com/thecbr600/dex-linux-workstation/wiki/Gaming-Turnip-Box64-Wine)**.
  2. Patch `~/desktop` and `~/mobile` exports (`VK_ICD_FILENAMES`, `GALLIUM_DRIVER=zink`, `MESA_LOADER_DRIVER_OVERRIDE=zink`) via **[addon/install-turnip.sh](addon/install-turnip.sh)** (idempotent, creates `.bak` backups; does *not* install Turnip itself or the Chromium fixes):
     ```bash
     curl -fsSL [https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/install-turnip.sh](https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/install-turnip.sh) | bash
     ```
  3. Enable accelerated Chromium & smooth YouTube playback (`libpci_fix.so` shim + `ANGLE_VULKAN` wrapper + `Local State`): **[Chromium GPU & Video (Turnip)](https://github.com/thecbr600/dex-linux-workstation/wiki/Chromium-Turnip-Vulkan)**.
- **MediaTek Dimensity (Immortalis / PanVK + `proot-fast` + Zero-Copy):**
  - Currently a manual setup (not bundled in `setup.sh`). See [Section 4.1](#41-mediatek-status-manual-stack-and-current-gaps) and the full **[MediaTek / PanVK & `proot-fast` Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki/MediaTek-Experimental)**.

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

- **VS Code Server** — Browser-based VS Code (`code-server`) for local development & stack maintenance:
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

## 4. Documentation & SoC-Specific Guides

All deep technical guides, telemetry charts, patches, and troubleshooting steps live in the **[Project Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki)**:

**Shared Base**
- **[Android Setup & Prerequisites](https://github.com/thecbr600/dex-linux-workstation/wiki/Android-Setup)** — Phantom Process Killer, battery settings, Super key, and `Termux:Widget`.
- **[Architecture & Core Stack](https://github.com/thecbr600/dex-linux-workstation/wiki/Architecture)** — PRoot layers, Termux:X11 UNIX sockets, and PulseAudio TCP loopback.
- **[Troubleshooting & FAQ](https://github.com/thecbr600/dex-linux-workstation/wiki/Troubleshooting-and-FAQ)** — PRoot limits, `libpci.so.3` / `exit 256`, VPN routing, and rare Termux:X11 frontend freezes.

**Qualcomm Snapdragon (Adreno / Turnip)**
- **[Chromium GPU & Video (Turnip + `libpci_fix.so`)](https://github.com/thecbr600/dex-linux-workstation/wiki/Chromium-Turnip-Vulkan)** — Complete fix for Chromium GPU crashes, `ANGLE_VULKAN` wrapper, `Local State`, and YouTube playback metrics.
- **[Gaming: Turnip, Box64 & Wine/DXVK](https://github.com/thecbr600/dex-linux-workstation/wiki/Gaming-Turnip-Box64-Wine)** — Direct Adreno 840 Vulkan driver setup, Box64 Dynarec flags, and DXVK verification.

**MediaTek Dimensity (Immortalis / PanVK)**
- **[MediaTek / PanVK & `proot-fast` (Zero-Copy)](https://github.com/thecbr600/dex-linux-workstation/wiki/MediaTek-Experimental)** — Dimensity 9300+ / Immortalis-G720 direct `/dev/mali0` pipeline, `proot-fast` (`v5.1.107.105`), WSI sync-file patch, and full A/B benchmarks.

**Measurements**
- **[Hardware & Benchmarks](https://github.com/thecbr600/dex-linux-workstation/wiki/Hardware-and-Benchmarks)** — Snapdragon & MediaTek benchmark records, idle `PSS`/`SwapPss`, Redis builds, and 4.26-hour soak telemetry.

### 4.1 MediaTek Status: Manual Stack and Current Gaps

On the **Galaxy Tab S10 Ultra** (Dimensity 9300+ / Immortalis-G720 MC12, 16 GB RAM, non-root), the manual GPU stack (**PanVK `v1.7.0`** `f434375` + Debian **Mesa `25.0.7-2+deb13u1` Zink** + **`proot-fast` `v5.1.107.105`** `PR_ioctl`-only filter + **`panvk-wsi-sync-file-fix.patch`** aligned with open [`JimVulkan/mali-panvk` PR #48](https://github.com/JimVulkan/mali-panvk/pull/48)) delivers flicker-free **Zero-Copy DRI3/Present** without `MESA_VK_WSI_DEBUG=sw`:

- **PRoot `ioctl()` interceptions (1 s `glmark2`):** `755` → **`0`** (−100% `ptrace` stops)
- **Headless Vulkan (`vkmark`, `clear`):** `~307` → **`918 FPS`** (~3.0×)
- **Windowed `vkmark` (`xcb`, `clear`):** `150` (`sw`) → **`521–612 FPS`** (`577 FPS` full clock)
- **Full windowed `glmark2` (`800×600`, 33 scenes):** `101` (`sw`) → **`259`** (full clock)
- **`glmark2` `1600×900` (`jellyfish`):** `59` (`sw`) → **`171–172 FPS`** (Eco) / **`183 FPS`** (full clock)

**Important notes:**
- **Not in base `setup.sh`:** Users who only run `setup.sh` do **not** get `proot-fast`, custom PanVK, or Zero-Copy.
- **Open item:** Chromium GPU acceleration is fixed; **Chromium video playback optimization** (equivalent to the Snapdragon S26 Ultra benchmark) is still **open**.
- Full A/B tables, patch diffs, and caveats live exclusively in the **[MediaTek / PanVK & `proot-fast` Wiki](https://github.com/thecbr600/dex-linux-workstation/wiki/MediaTek-Experimental)**.

---

## 5. Scope & Support Policy

This project is an opinionated blueprint for desktop-replacement workflows on **modern flagship mobile hardware**:

- **Hardware Baseline:** Modern ARM64 flagship SoC (Snapdragon 8 Gen / 8 Elite series or MediaTek Dimensity 9000+ series), **12 GB+ RAM** (16 GB recommended), and **UFS 3.1 / 4.0** storage. See **[COMPATIBILITY.md](COMPATIBILITY.md)** for the 3-axis breakdown across RAM (including a theoretical 8 GB entry assessment), SoC/GPU, and external video output.
- **No Legacy / Budget Support:** Issues regarding performance on sub-spec or legacy devices will be closed without triage.
- **Debian 13 (Trixie) Only:** Alternate distributions (Ubuntu, Arch, Kali) are out of scope.
- **Contributing:** PRs and technical discussions around **Turnip / Adreno** tuning, **MediaTek (`PanVK` / `Zink` / `proot-fast`)** validation and Chromium video, `seccomp`/PRoot overhead, and automated storage sync (`rclone`) are welcome.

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
- **Optional Add-on Ecosystem** — `code-server`, `Box64`, `Wine`, and `DXVK`.

---

## License & Media Reuse

Distributed under the repository **[LICENSE](https://github.com/thecbr600/dex-linux-workstation/blob/main/LICENSE)**. Screenshots and telemetry charts in `docs/assets/` may be reused in articles and reviews with attribution.