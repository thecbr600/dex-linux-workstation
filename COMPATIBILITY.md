# Tested & Supported Devices

This list tracks Android devices evaluated with **DeX Linux Workstation** (**Debian 13 / Trixie** only).

> **Want to add your device?**  
> If you have verified `setup.sh` (and any GPU layer) on your hardware, open a Pull Request or Issue with your details. Please separate RAM, SoC/GPU, and video output status.

## Verified Hardware

| Device | RAM | SoC / GPU | Video Output | Status | Notes |
| :--- | :---: | :--- | :--- | :---: | :--- |
| **Samsung Galaxy S26 Ultra** | 16 GB | Snapdragon 8 Elite Gen 5 / Adreno 840 | Wired & Wireless DeX (DP Alt Mode) | Verified | Turnip-KGSL + Zink, `libpci_fix.so` + Chromium `ANGLE_VULKAN` video (AV1 & H.264), `code-server`, 4.26h PD-bypass soak, `477 MiB` idle `PSS` |
| **Samsung Galaxy Tab S10 Ultra** | 16 GB | MediaTek Dimensity 9300+ / Immortalis-G720 MC12 | On-Device & External | Verified *(manual GPU stack)* | Requires manual **`proot-fast` + PanVK `v1.7.0` + Zero-Copy** (not bundled in `setup.sh`). Chromium GPU works; **Chromium video optimization still open** |

## Compatibility Matrix (3 Independent Axes)

A device meeting one axis (e.g., 8 GB or 12 GB RAM) does **not** automatically match flagship GPU or monitor behavior.

### 1. Memory (RAM) — Office & Browsing

| RAM Tier | Suitability | Status | Assessment |
| :--- | :--- | :---: | :--- |
| **8 GB** | Entry / Conditional | Derived *(untested)* | Idle desktop (`477 MiB` `PSS`, ~`400 MiB` without `code-server`) fits easily; light office and a few tabs should work. Heavy multi-tab browsing/WebGL will trigger earlier Android background kills and tab reloads. Keep `code-server` on demand and enable browser Memory Saver. |
| **12 GB** | Good | Derived *(untested)* | Comfortable baseline for daily office, browsing, and background Android apps without frequent tab reloads. |
| **16 GB** | Comfort Zone | Verified *(S26 Ultra, Tab S10 Ultra)* | Ample headroom for XFCE, `code-server`, DeX, video playback, and parallel browser tabs. |

### 2. SoC & GPU Stack

| Platform | PRoot Runtime in `setup.sh` | Accelerated GPU Stack | Chromium GPU | Chromium Video |
| :--- | :--- | :--- | :---: | :---: |
| **Qualcomm Snapdragon (Adreno)** | Stock Termux `proot` | Turnip-KGSL + Zink *(manual Turnip install + `addon/install-turnip.sh`)* | Fixed (`libpci_fix.so` + `ANGLE_VULKAN`) | Verified (`0.03%` H.264 / `0.12–0.18%` AV1 drops at `1080p25`) |
| **MediaTek Dimensity (Immortalis)** | Stock Termux `proot` *(no `proot-fast`!)* | Manual `mali-panvk` `v1.7.0` + Zink + `proot-fast` + Zero-Copy patch | Fixed | **Open** |
| **Other SoCs (e.g., Exynos / Tensor)** | Stock Termux `proot` | Software rendering (`llvmpipe`) unless community driver exists | Unverified | Unverified |

### 3. External 32" Monitor Output

| Output Type | Example Hardware | Experience |
| :--- | :--- | :--- |
| **Native USB-C DP Alt Mode + DeX** | Galaxy S25/S26 Ultra, Tab S10 Ultra | Best — direct wired/wireless desktop resolution |
| **USB 2.0 without DP Alt Mode / no DeX** | Mid-range models (e.g., Galaxy A5x class) | Workaround only — DisplayLink adapter + *DisplayLink Presenter*, Smart View mirroring, or VNC/`xrdp`/`scrcpy` via a monitor-attached host |

## Baseline Requirements

- **Architecture:** `aarch64` / `arm64-v8a` (Android 12+)
- **OS inside PRoot:** **Debian 13 (Trixie)** only
- **Storage:** ~4–5 GB installed (~6 GB free recommended)
- **Apps:** Official GitHub builds of **Termux** and **Termux:X11** (never Google Play)

## Contribution Template

```markdown
| **Device Name** | XX GB | SoC / GPU | Wired / Wireless / Tablet / Workaround | Verified | Notes (Android version, `setup.sh` only vs. manual GPU stack, Chromium video status) |
```