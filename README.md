# ASUS Vivobook 15 (X1504ZA): Complete macOS OpenCore Guide & Setup

[![macOS](https://img.shields.io/badge/macOS-Tahoe%2026.7.4%20%7C%20Sequoia%2015.x-blue?style=for-the-badge&logo=apple)](https://www.apple.com/macos)
[![OpenCore](https://img.shields.io/badge/OpenCore-1.0.8-green?style=for-the-badge&logo=codefactor)](https://github.com/acidanthera/OpenCorePkg)
[![Intel](https://img.shields.io/badge/CPU-Intel%20Core%20i5--1235U%20(Alder%20Lake)-0071C5?style=for-the-badge&logo=intel)](https://www.intel.com)
[![Graphics](https://img.shields.io/badge/GPU-Intel%20Iris%20Xe%20Metal%204%20(15360%20MB)-orange?style=for-the-badge&logo=intel)](https://github.com/rodgod-rr/XeGfx-intel-drivers)
[![AMFI](https://img.shields.io/badge/AMFI-ON%20(AMFIAnchor%200.1.2)-success?style=for-the-badge)](https://github.com/b00t0x/AMFIAnchor)
[![Bluetooth](https://img.shields.io/badge/Bluetooth-MT7902%20Working-0082FC?style=for-the-badge&logo=bluetooth)](https://github.com/jigyanshu-codes/SimpleMtkBtFw/releases/tag/v1.1.1)
[![Wi-Fi](https://img.shields.io/badge/Wi--Fi-MT7902%20(WTLWireless)-success?style=for-the-badge)](https://github.com/jigyanshu-codes/WTLWireless)

A verified OpenCore `1.0.8` Hackintosh guide, reusable **`AMFIAnchor`** signing toolkit, performance tuning `LaunchDaemon`, and benchmarks for running **macOS Tahoe `26.7.4` (`25G429`)** on the **ASUS Vivobook 15 (`X1504ZA`)** with **12th Gen Intel Core i5-1235U** and **Intel Iris Xe Graphics (`8086:46A8`)**.

> [!NOTE]
> **December 2026 Milestone: Full Native Experience on macOS Tahoe 26.7.4**
> * **`XeGfx v0.3.0` (`Metal 4`):** `15360 MB` dynamic VRAM, live **GPU Utilization %** in Activity Monitor / Vorssaint / TMOG, Safari (`XeGfxWebKit`), and Brave (**sandbox ON**, 4K HDR hardware decode for H.264, HEVC, AV1, VP9 + HW encode for H.264/HEVC). Best stability/latency achieved with `CASyncFix 0.9.0` + `SharedCacheWire 0.1.1` ON, `freq_min=1200`, `vm_pool=512`, and **`IntelHybridCores 0.5.1` kept OFF** (tracking hard freezes in [rodgod-rr/XeGfx-intel-drivers#23](https://github.com/rodgod-rr/XeGfx-intel-drivers/issues/23)).
> * **`AMFIAnchor 0.1.2` (AMFI 100% ON):** Booting **without `amfi_get_out_of_my_way=1`**, restoring system-wide macOS 26 TCC prompts (`Microphone` verified working in native Discord 2.0 and Brave). Built-in AMFI ON signing is now also shipped right inside `XeGfx Setup 0.3.0` ([#10](https://github.com/rodgod-rr/XeGfx-intel-drivers/issues/10)).
> * **Native MediaTek MT7902 Wi-Fi ([`WTLWireless 0.15.0`](https://github.com/jigyanshu-codes/WTLWireless)) & Bluetooth ([`SimpleMtkBtFw 1.1.1`](https://github.com/jigyanshu-codes/SimpleMtkBtFw/releases/tag/v1.1.1)).**
> * **[`CASyncFix 0.9.0`](https://github.com/trungkiengrxer/CASyncFix) + [`SharedCacheWire 0.1.1`](https://github.com/trungkiengrxer/SharedCacheWire):** Smoother macOS Tahoe Liquid Glass / WindowServer animations (Mission Control, App Exposé, space swipes, Genie minimize, live resize) purely in RAM via Lilu.

> [!IMPORTANT]
> The `EFI/` folder currently committed in this repository is the sanitized **OpenCore `1.0.8` baseline** (placeholder SMBIOS serials, `WhateverXe v0.7.0`). It does **not** bundle `WTLWireless.kext`, `XeGfx*.kext`, `AMFIAnchor.kext`, `IntelHybridCores.kext`, `CASyncFix.kext`, or `SharedCacheWire.kext`. Follow the upgrade sections below and [`Utilities/amfianchor/`](Utilities/amfianchor/) for the live **Dec 2026 macOS Tahoe `26.7.4`** stack. Private signing keys (`~/xegfx-amfi-signing/`) and personal SMBIOS values are **never** included in this repo.

---

## Hardware Specifications & Compatibility

| Component | Hardware Details | Status | Notes |
| :--- | :--- | :---: | :--- |
| **Model** | ASUS Vivobook 15 `X1504ZA` | `Supported` | Dual-boot: macOS Tahoe `26.7.4` + Windows 11 |
| **Processor** | Intel Core i5-1235U (2 P-Cores + 8 E-Cores, Alder Lake-U) | `Working` | Default macOS scheduler (`hw.logicalcpu: 10`) + [`SMCProcessor 1.3.9`](https://github.com/acidanthera/VirtualSMC). `IntelHybridCores 0.5.1` currently kept **OFF** while testing freezes ([#23](https://github.com/rodgod-rr/XeGfx-intel-drivers/issues/23)). |
| **Integrated GPU** | Intel Iris Xe Graphics GT2 (`8086:46A8`) | `Working` | `15360 MB` dynamic VRAM, **`Metal 4`**, live GPU % via [`XeGfx v0.3.0`](https://github.com/rodgod-rr/XeGfx-intel-drivers) (`xe-live` enabled) |
| **Security / TCC** | AMFI & macOS 26 TCC Prompts (Mic, Camera, Screen Recording) | `Working` | **AMFI ON** via [`b00t0x/AMFIAnchor 0.1.2`](https://github.com/b00t0x/AMFIAnchor) + local RSA CA chain |
| **RAM** | 20 GB DDR4 3200 MHz (4 GB Onboard + 16 GB SO-DIMM) | `Working` | Dual-Channel |
| **Storage** | 512 GB Samsung PM9B1 NVMe SSD (`MZVL4512HBLU-00BTW`) | `Working` | `TRIM: Yes`, [`NVMeFix`](https://github.com/acidanthera/NVMeFix), `-nvmefoff` |
| **Display** | 15.6" Full HD (1920×1080) 60 Hz eDP Panel | `Working` | Native brightness slider & Fn hotkeys |
| **HDMI / External** | External Display Output | `Not Yet` | `XeGfxIntelFB` currently exposes 1 head (`debug.xegfx_agdc_maxfb: 1`) |
| **Trackpad** | ASUS Precision Touchpad `ASUP1200` (`ETPD` / I2C) | `Working` | [`VoodooI2C`](https://github.com/VoodooI2C/VoodooI2C) + `VoodooI2CHID` (`-vi2c-force-polling`), tap-to-click enabled |
| **Keyboard** | ASUS I8042 PS/2 Keyboard | `Working` | [`VoodooPS2Controller`](https://github.com/acidanthera/VoodooPS2) + [`BrightnessKeys`](https://github.com/acidanthera/BrightnessKeys) + [`AsusSMC`](https://github.com/hieplpvip/AsusSMC) |
| **Audio** | Realtek ALC256 (`10EC:0256`) + USB DAC + Bluetooth Audio | `Working` | [`AppleALC`](https://github.com/acidanthera/AppleALC) + [`SimpleHDA`](https://github.com/laobamac/SimpleHDA) (`alcid=41`) |
| **Bluetooth** | MediaTek MT7902 USB Bluetooth (`13d3:3579`) | `Working` | [`SimpleMtkBtFw v1.1.1`](https://github.com/jigyanshu-codes/SimpleMtkBtFw/releases/tag/v1.1.1) |
| **Wi-Fi** | MediaTek Wi-Fi 6 MT7902 M.2 PCIe (`14C3:7902`) | `Working` | [`WTLWireless 0.15.0`](https://github.com/jigyanshu-codes/WTLWireless) |
| **Webcam** | ShineTech `USB2.0 HD UVC WebCam` (`HS09`) | `Working` | Native plug-and-play |
| **USB Ports** | USB-C, USB-A 3.2, USB-A 2.0 + internal BT (`HS10`) & Cam (`HS09`) | `Working` | Custom 10-port `UTBMap.kext` + [`USBToolBox`](https://github.com/USBToolBox/kext) |
| **Battery / Power** | ASUS Battery & Power Telemetry | `Working` | [`SMCBatteryManager`](https://github.com/acidanthera/VirtualSMC) + [`AsusSMC`](https://github.com/hieplpvip/AsusSMC), `pmset -b lowpowermode 0` |

---

## Key Upgrades (Dec 2026 Stack)

### 1. Intel Iris Xe `Metal 4` (`rodgod-rr/XeGfx-intel-drivers v0.3.0`)
Replacing `WhateverXe v0.7.0` with **`XeGfx v0.3.0`** (with optional `xe-live`: `echo "1981833728 64387" | sudo tee /Library/GPUBundles/nvmtl-xe/xe-live`) brings full modern graphics acceleration to macOS Tahoe `26.7.4`:
* **`Metal 4`** with `15360 MB` dynamic VRAM and live **GPU Utilization %** exposed in `PerformanceStatistics` (works in Activity Monitor, Vorssaint, and TMOG).
* **Safari GPU Sandbox:** `XeGfxWebKit.kext (1.0.0)` enables native Metal 4 acceleration in Safari.
* **Brave (`159.x`, `Sandboxed: true`, no `--disable-gpu-sandbox`, `0` GPU crashes):**
  * `GraphiteDawnMetal`, WebGL / WebGL2 / WebGPU = **Hardware accelerated**
  * **Hardware Decode (`PWR:Yes`):** H.264 / VP9 Profile 0 & 2 HDR (up to `4096×4096`), H.265/HEVC Main & Main10 / AV1 Main10 HDR (up to `8192×8192`)
  * **Hardware Encode:** H.264 (Baseline / Main / High) & H.265/HEVC Main (up to `4096×2304` / `120 fps`)
* **Antigravity IDE & Discord:** Full GPU acceleration with sandbox enabled; `XeGfx Setup.app` (`0.3.0`) included in `/Applications`.

> [!IMPORTANT]
> **Post-install only:** `XeGfx` is **not** for booting macOS Recovery USB. Complete installation first, then switch from your basic/WhateverXe setup to `XeGfx`. Do **not** mix `WhateverGreen.kext`, `WhateverXe.kext`, or `-igfxvesa` alongside `XeGfx`.

> [!WARNING]
> **Dual Boot-Guard NVRAM Variables:**
> `XeGfx` uses **two** NVRAM boot guards: `xegfx-boot-starts` and `7C436110-AB2A-4BBB-A880-FE41995C9F82:xeintelfb-starts`. If a fast reboot (< 2 min) or crash drops you into unaccelerated fallback mode, clear **both** before rebooting:
> ```bash
> sudo nvram -d xegfx-boot-starts && sudo nvram -d 7C436110-AB2A-4BBB-A880-FE41995C9F82:xeintelfb-starts
> ```
> Also avoid running `spindump` or `stackshot` while `XeGfx` is loaded. Use `sysctl`, `ps`, `/usr/bin/log`, and `/Library/Logs/DiagnosticReports` instead.

### 2. AMFI **100% ON** with `AMFIAnchor 0.1.2` (Fixes Microphone & TCC on macOS 26!)
* **Problem:** On macOS Tahoe 26, booting with `amfi_get_out_of_my_way=1` causes `tccd` to silently reject **new** TCC prompts (`CS_PLATFORM_BINARY set but not AppleSigned; prompt policy is Deny`), blocking microphone access in Discord and other apps system-wide.
* **Fix:** Using **[`b00t0x/AMFIAnchor` (`0.1.2`)](https://github.com/b00t0x/AMFIAnchor)**, you generate your own private local RSA signing chain and re-sign `XeGfx`'s user-space driver binaries so macOS trusts them **with AMFI completely enabled**.
* **Verified live in `TCC.db`:** Native macOS microphone prompt popped in Discord 2.0 (`com.hnc.Discord`) and Brave (`com.brave.Browser`). Both allowed and working.

#### Reusable Setup Scripts (`Utilities/amfianchor/`)
> [!CAUTION]
> **Never commit or share `~/xegfx-amfi-signing/`.** Those are your private signing keys. `.gitignore` already excludes `*.key.pem`, `*.cert.pem`, `*.csr.pem`, `*.srl`, and `xegfx-amfi-signing/`.

1. **One-time CA & codeless anchor kext generation:**
   ```bash
   bash Utilities/amfianchor/setup-ca.sh
   ```
   This downloads `AMFIAnchor 0.1.2` + `rcodesign 0.29.0`, generates your private RSA chain in `~/xegfx-amfi-signing/`, and builds `XeGfxLocalAnchor.kext`.
2. **Add both kexts to `EFI/OC/Kexts/`** right after `Lilu.kext` (`MinKernel: 20.0.0`, `MaxKernel: 25.99.99`):
   * `AMFIAnchor.kext`
   * `XeGfxLocalAnchor.kext` (`ExecutablePath` = empty string)
3. **Re-sign `XeGfx` driver bundles** (backs up `/Library/GPUBundles` to `~/Desktop/` first):
   ```bash
   bash Utilities/amfianchor/resign-xegfx.sh
   ```
   *(Run `resign-xegfx.sh` again after every `XeGfx` update.)*
4. **Verify after reboot #1** (still with `amfi_get_out_of_my_way=1`):
   ```bash
   ioreg -r -c AMFIAnchor -l | grep -E "InstallStatus|AnchorReady|AnchorCount|RejectedAnchors"
   ```
   Expect `InstallStatus = 1`, `AnchorReady = 1`, `AnchorCount = 1`, `RejectedAnchors = 0`.
5. **Only after confirming `InstallStatus = 1`**, remove `amfi_get_out_of_my_way=1` from `boot-args` and reboot. Test on a USB EFI first!

### 3. MediaTek MT7902 Wi-Fi & Bluetooth (macOS Tahoe `26.7.4`)
The committed baseline `EFI/OC/` includes `BlueToolFixup.kext`, `SimpleMtkBtFw.kext` (`v1.1.1`), and `SimpleMtkBtPatcher.kext`, but does **not** bundle `WTLWireless.kext`. To enable both Wi-Fi and Bluetooth:

1. **Keep the PCIe Wi-Fi slot enabled:** In `EFI/OC/config.plist` under `ACPI -> Add`, make sure `SSDT-Disable_Network_RP07.aml` is **`Enabled: false`**. (Already set to `false` in the latest repo `config.plist`; older copies had it `true`, which hides the MT7902 completely.)
2. **Add [`WTLWireless 0.15.0`](https://github.com/jigyanshu-codes/WTLWireless)** to `EFI/OC/Kexts/` and enable **both** entries under `Kernel -> Add` in this exact order:
   * `WTLWireless.kext`
   * `WTLWireless.kext/Contents/PlugIns/WTLWirelessNative.kext`
3. **Keep Bluetooth kexts enabled:** `BlueToolFixup.kext`, `SimpleMtkBtFw.kext` (`v1.1.1`), and `SimpleMtkBtPatcher.kext`.
4. **Add the mandatory MT7902 `boot-args`:**
   ```text
   mtk7902=1 mtkfe=native mtknativeif=1 -btlfxboardid -btlfxallowanyaddr -smbtcompatoff
   ```
   > [!NOTE]
   > Without `mtk7902=1`, `WTLWireless` stays in report-only mode (`W1 stop: opt-in chip without its boot-arg, report only`).
5. **Troubleshooting:** Check driver status with `ioreg -rn WTLWireless | grep MtkState`. If a hard freeze or crash leaves the card stuck at `W1 fail: drv_own`, a warm reboot will not reset it: boot into **Windows 11 once** or unplug AC and hold the power button for 15-20 seconds (EC reset).

### 4. Hybrid CPU Scheduling & Performance Tuning
* **`CpuTopologyRebuild.kext` is kept disabled.** It caused reproducible `xg_irqoff_check` panics (`XeGfx + 0x9e566`, `114-118 ms` IRQ-off) and audio/video rubber-banding on this i5-1235U.
* **`IntelHybridCores 0.5.1` is currently kept disabled (Dec 26 stability update):**
  * During testing on `XeGfx v0.3.0`, we hit 6 silent hard freezes (including in `stage 0` fallback) and severe `up_hold` / IRQ spin stalls even with `xegfx-tune.sh`, `xe-live`, Discord screen share, `CASyncFix`, and `SharedCacheWire` turned off.
  * Disabling `IntelHybridCores 0.5.1` (while keeping `CASyncFix 0.9.0` + `SharedCacheWire 0.1.1` **ON**) immediately eliminated the freezes during testing and improved live metrics dramatically:
    * **`debug.xegfx_spin max_us`:** `1,061 us` -> **`41 us`** (25.9x lower)
    * **`up_hold` slow / max:** `461` (`78.9 ms`) -> **`1`** (`22.7 ms`)
    * **`hold_block` slow / max:** `141` (`21.1 ms`) -> **`0`** (`3.2 ms`)
    * **`pool_new` slow / max:** `7` (`6.3 ms`) -> **`0`** (`3.4 ms`)
    * **`vp_shmem` max:** `106.7 ms` -> **`37.0 ms`**
  * Tracked in [rodgod-rr/XeGfx-intel-drivers#23](https://github.com/rodgod-rr/XeGfx-intel-drivers/issues/23). Only re-enable `IntelHybridCores` if you want to test `0.5.2+` (e.g. `-hcschedoff` split test).
* **`SMCProcessor 1.3.9`** adds live CPU temperature and wattage telemetry.
* **Locked GPU tuning:**
  * `debug.xegfx_freq_min=1200` (full `RP0 1200 MHz` floor; use `1000` for quieter fan)
  * `debug.xegfx_vm_pool=512` (512 MB page pool; dropped `pool_new` misses from `43%` -> `5%`)

Install the safe `stage == 7`-guarded LaunchDaemon from [`Utilities/amfianchor/`](Utilities/amfianchor/):
```bash
sudo cp Utilities/amfianchor/xegfx-tune.sh /usr/local/bin/xegfx-tune.sh
sudo chmod 755 /usr/local/bin/xegfx-tune.sh
sudo cp Utilities/amfianchor/local.xegfx.tune.plist /Library/LaunchDaemons/
sudo chown root:wheel /Library/LaunchDaemons/local.xegfx.tune.plist
sudo launchctl bootstrap system /Library/LaunchDaemons/local.xegfx.tune.plist
```

> [!TIP]
> If you are diagnosing freezes or micro-stutters on `XeGfx v0.3.0` (tracked in [rodgod-rr/XeGfx-intel-drivers#23](https://github.com/rodgod-rr/XeGfx-intel-drivers/issues/23)), test with **defaults first** (skip `xegfx-tune.sh` so `vm_pool`, `freq_min`, `hc_pl1`, and `hc_mode` stay at stock values), then re-enable tuning one parameter at a time.

### 5. Liquid Glass & WindowServer Smoothness (`CASyncFix 0.9.0` + `SharedCacheWire 0.1.1`)
* Tested on macOS Tahoe `26.7.4` (`25G429`) alongside `XeGfx v0.3.0`, `AMFIAnchor 0.1.2`, and `IntelHybridCores 0.5.1`.
* **[`CASyncFix 0.9.0`](https://github.com/trungkiengrxer/CASyncFix)** (load right after `Lilu.kext`, `MinKernel: 25.0.0`) removes QuartzCore's periodic `waitUntilCompleted` CPU stall (`finish_every = 128`), raises `flush_every` to `256`, and flattens glass windows during whole-window animations. Reversible with `-casynccoff`.
* **[`SharedCacheWire 0.1.1`](https://github.com/trungkiengrxer/SharedCacheWire)** (load **last** in `Kernel -> Add`, ~4.5 MB RAM) keeps patched dyld shared cache pages wired to avoid `SIGBUS` crashes under memory pressure.

---

## Verified Benchmarks (`mtlbench` Progression)

| Configuration | `draw` avg | `blit` avg | `clear` avg | `eb lookup` | `eb submit` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `XeGfx v0.1.4` (defaults) | `6.72 ms` | N/A | N/A | N/A | N/A |
| `XeGfx v0.1.6` (`1200 MHz`, `512 MB` pool) | `4.09 ms` | `2.95 ms` | `11.22 ms` | `293 µs` | `72 µs` |
| `XeGfx v0.2.1-2` + `IHC 0.5.1` (`mode 2`) | **`3.24 ms`** (2.1× faster) | `2.99 ms` | **`4.22 ms`** | **`208 µs`** (`0.08%` slow) | **`58 µs`** (`0` slow, 4.1× faster) |
| `XeGfx v0.2.1-2` + `IHC 0.5.1` (`25 W` PL1, `mode 4`) | `3.71 ms` | `2.78 ms` (`max 3.19`) | `5.49 ms` | N/A | N/A |
| `XeGfx v0.3.0` + `IHC 0.5.1` (`28 W` PL1, `mode 4`, default) | `3.71 ms` (`min 2.77`) | **`1.67 ms`** (`max 2.16`) | `5.75 ms` (`min 1.93`) | N/A | N/A |
| **`XeGfx v0.3.0 + xe-live`** (`1981833728 64387`, `28 W`, `mode 4`) | **`3.04 ms`** (`min 2.31`, **2.2× faster**) | **`1.61 ms`** (`min 1.27`, **1.8× faster**) | **`2.44 ms`** (`min 1.70`, **4.6× faster**) | **`106 µs`** (**2× faster**) | **`84 µs`** (`0` slow) |

Additional `v0.3.0 + xe-live` telemetry vs `v0.2.1-2`:
* **IRQ spin max latency:** `742 µs` -> **`46 µs`** (**16× lower**)
* **Memory allocation misses:** `191,105` -> **`1,952`** (**98× fewer**)
* **Idle `WindowServer` CPU:** `~45.5%` -> **`~21.9%`**
* **Verification errors:** `0/64` clear, `0/256` blit
* **Optional UI animation speedups** (all animations stay ON): `NSWindowResizeTime = 0.05`, `expose-animation-duration = 0.1`, `autohide-delay = 0`, `autohide-time-modifier = 0.15`

---

## Screenshots (macOS Tahoe 26.7.4)

| About This Mac (Serial Redacted) | System Information: Iris Xe `Metal 4` |
| :---: | :---: |
| ![About This Mac](Screenshots/01_About_This_Mac.png) | ![Graphics Metal 4](Screenshots/02_Graphics_Metal4.jpg) |

| TMOG: Hybrid P/E CPU Scheduling | TMOG: Live GPU Utilization % |
| :---: | :---: |
| ![TMOG CPU](Screenshots/03_TMOG_CPU_Hybrid.jpg) | ![TMOG GPU](Screenshots/05_TMOG_GPU_Utilization.jpg) |

| TMOG: 20 GB Memory (0 B Swap) |
| :---: |
| ![TMOG Memory](Screenshots/04_TMOG_Memory.jpg) |

> [!TIP]
> Don't be confused by **`2.5 GHz Apple M4`** in About This Mac. That's just cosmetic via [`RestrictEvents`](https://github.com/acidanthera/RestrictEvents) (`revcpuname = Apple M4`, `revpatch=sbvmm,cpuname`). The actual CPU is the **Intel Core i5-1235U** (10 cores: 2P + 8E).

---

## Installation & Safety Notes

1. **BIOS Settings (`F2`) - CRITICAL for booting past `EB|LOG:EXITBS:START`:**
   * **Secure Boot:** `Disabled`
   * **Fast Boot:** `Disabled`
   * **Hyper-Threading:** `Disabled` *(Leaving Hyper-Threading ON is a major cause of getting stuck at **`EB|LOG:EXITBS:START`** on 12th-Gen Alder Lake laptops; confirmed on this X1504ZA and reported by others in Issues.)*
   * **Intel VMD / RAID:** `Disabled` (`AHCI` mode)
   * **VT-x:** `Enabled`
   * Also keep `CpuTopologyRebuild.kext` disabled (causes audio breakage and severe video stuttering on this laptop).
2. **Generate Unique SMBIOS (`MacBookPro16,2`):** The included [`EFI/OC/config.plist`](EFI/OC/config.plist) uses sanitized placeholders (`C02000000000`). Generate unique values with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) (see [`Utilities/generate_smbios.md`](Utilities/generate_smbios.md)).
3. **Always back up `config.plist` and test on a USB EFI first.** Never delete or overwrite `/EFI/Microsoft` on your internal NVMe SSD when dual-booting Windows.
4. **Keep macOS Automatic Updates disabled** (`AutomaticDownload` / `AutomaticCheckEnabled` = `false`) so background updates don't interrupt your EFI.
5. **Keep key hardware `boot-args`:** `-nvmefoff` (Samsung PM9B1 NVMe stability) and `-vi2c-force-polling` (ASUS I2C trackpad).
6. **Known quirk:** If YouTube audio in Brave occasionally drops out or sounds robotic after resuming, mute/unmute the Brave tab (caused by `coreaudiod` buffer/sample-rate mismatch between apps like Vorssaint and Brave).
7. **Legacy [`WhateverXe`](https://github.com/b00t0x/WhateverXe) baseline:** [`Utilities/activate_acceleration.sh`](Utilities/activate_acceleration.sh) is retained in the repo for anyone still using the older `WhateverXe v0.7.0` EFI baseline in `EFI/`.

---

## Repository Structure

```text
├── EFI/
│   ├── BOOT/BOOTx64.efi                        # OpenCore 1.0.8 UEFI Bootloader
│   └── OC/                                     # Baseline OpenCore 1.0.8 config (sanitized SMBIOS)
├── Screenshots/                                # System proof screenshots
├── Utilities/
│   ├── amfianchor/
│   │   ├── setup-ca.sh                         # Generate private local CA + XeGfxLocalAnchor.kext
│   │   ├── resign-xegfx.sh                     # Re-sign XeGfx bundles with rcodesign
│   │   ├── xegfx-tune.sh                       # stage == 7-guarded GPU/IHC tuning script
│   │   └── local.xegfx.tune.plist              # LaunchDaemon plist for xegfx-tune.sh
│   ├── activate_acceleration.sh                # Legacy WhateverXe AuxKC helper
│   ├── Restore_1536MB_Acceleration.command     # Legacy Finder launcher
│   ├── fix_tethering.sh                        # Restart usbmuxd / iPhone USB Ethernet
│   ├── optimize_power.sh                       # pmset helper
│   └── generate_smbios.md                      # GenSMBIOS guide
├── .gitignore                                  # Blocks private keys, certs, backups, archives
└── README.md                                   # Documentation
```

---

## Credits & Acknowledgements

* **[jigyanshu-codes](https://github.com/jigyanshu-codes/WTLWireless):** [`WTLWireless`](https://github.com/jigyanshu-codes/WTLWireless) (native MT7902 Wi-Fi), [`SimpleMtkBtFw`](https://github.com/jigyanshu-codes/SimpleMtkBtFw/releases/tag/v1.1.1) (MT7902 Bluetooth), and X1504ZA verification
* **[rodgod-rr](https://github.com/rodgod-rr/XeGfx-intel-drivers):** `XeGfx` (`Metal 4`, live GPU %, `XeGfx Setup.app`), `XeGfxWebKit`, and `IntelHybridCores`
* **[b00t0x](https://github.com/b00t0x/AMFIAnchor):** [`AMFIAnchor`](https://github.com/b00t0x/AMFIAnchor) (AMFI-ON code-signing trust anchor) and pioneering [`WhateverXe`](https://github.com/b00t0x/WhateverXe)
* **[Acidanthera](https://github.com/acidanthera):** [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg), [Lilu](https://github.com/acidanthera/Lilu), [VirtualSMC](https://github.com/acidanthera/VirtualSMC) (`SMCProcessor`, `SMCBatteryManager`), [AppleALC](https://github.com/acidanthera/AppleALC), [BrcmPatchRAM](https://github.com/acidanthera/BrcmPatchRAM) (`BlueToolFixup`), [NVMeFix](https://github.com/acidanthera/NVMeFix), [RestrictEvents](https://github.com/acidanthera/RestrictEvents), [VoodooPS2](https://github.com/acidanthera/VoodooPS2), [BrightnessKeys](https://github.com/acidanthera/BrightnessKeys)
* **[laobamac](https://github.com/laobamac):** [`SimpleHDA`](https://github.com/laobamac/SimpleHDA) & upstream `SimpleMtkBtFw`
* **[flxxxxddd](https://github.com/flxxxxddd/SimpleMtkBtFw):** `SimpleMtkBtFw` connac2 & Bluetooth audio patcher
* **[indygreg / apple-platform-rs](https://github.com/indygreg/apple-platform-rs):** `rcodesign`
* **[Alexandred](https://github.com/alexandred)** & **[CoolStar](https://github.com/coolstar):** `VoodooI2C` & `VoodooGPIO`
* **[DhinakG / USBToolBox](https://github.com/USBToolBox):** `USBToolBox` & custom port mapping
* **[hieplpvip](https://github.com/hieplpvip/AsusSMC)** & **[lvs1974](https://github.com/lvs1974/CpuTscSync):** `AsusSMC` & `CpuTscSync`
* **[trungkiengrxer](https://github.com/trungkiengrxer/CASyncFix):** [`CASyncFix`](https://github.com/trungkiengrxer/CASyncFix) & [`SharedCacheWire`](https://github.com/trungkiengrxer/SharedCacheWire) (Tahoe Liquid Glass / WindowServer smoothness)
* **[Dortania](https://dortania.github.io/):** OpenCore Install & ACPI Guides

---

If this guide or the `AMFIAnchor` signing scripts helped you get your ASUS Vivobook or Alder Lake laptop running macOS Tahoe cleanly, please leave a Star on GitHub!
