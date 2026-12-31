# Alpine Linux for Teclast T60AI (`sun60iw2`)

![Alpine Linux](https://shields.io)
![Architecture](https://shields.io)
![Kernel](https://shields.io)
![Release](https://shields.io)

Port of **Alpine Linux 3.25** (AArch64, `diskless` / `apkovl` mode) for the **Teclast T60AI** tablet powered by the **Allwinner A733** (`sun60iw2`) SoC.

---

## 📋 Hardware Status

| Component | Chip / Interface | Status | Notes |
| :--- | :--- | :---: | :--- |
| **Display** | FocalTech FT8201P (`2000×1200`, MIPI-DSI) | ✅ Working | Early `fb0` console via patched `vendor_boot` DTB |
| **Touchscreen** | FocalTech FT8201P (SPI1, `spi1.0`) | ✅ Working | Out-of-tree `focaltech_tp.ko` (`BUS_VER_V2`), auto-loads `focaltech_ts_fw_ID2039.bin` (`fw v0xb8`) to PRAM at boot, exposes `/dev/input/event2` |
| **GPU** | Imagination PowerVR BXM-4-64 (`BVNC 36.56.104.183`) | ✅ Working | `pvrsrvkm.ko` + `rgx.fw` (`1008 MHz @ 960 mV`), exposes `/dev/dri/card1` & `/dev/dri/renderD128` |
| **VPU** | Allwinner CedarX (`ve@1c0e000`, `ve2@1c10000`) | ✅ Working | `sunxi-ve.ko` loaded, exposes `/dev/cedar_dev` (requires `glibc` / `libcedarc` user-space) |
| **2D & Deinterlace** | Allwinner G2D (`5440000.g2d`) & DI | ✅ Working | `g2d_sunxi.ko` & `deinterlace.ko` loaded, expose `/dev/g2d` & `/dev/deinterlace` |
| **NPU** | VeriSilicon VIP9000 (`VIPLite 2.0.3.5`) | ✅ Working | `vipcore.ko` loaded (`852 MHz @ 800 mV`), exposes `/dev/vipcore` |
| **Memory Scaling** | Allwinner DMC Devfreq | ✅ Working | `sun55iw3-devfreq.ko` active (`800 / 1200 / 1440 / 1800 MHz`) |
| **Backlight & ALS** | STK3311 (`I2C-1`, `0x48`) | ✅ Working | Automatic brightness control via `auto-brightness` OpenRC service |
| **Audio** | AC101 Codec + Dual Awinic AW87xxx (`0x58`, `0x5a`) | ✅ Working | Factory `aw87xxx_acf.bin` loaded automatically at boot |
| **Wi-Fi** | AIC8800D80 (`wlan0`) | ✅ Working | Vendor modules loaded from `/dev/sda20` |
| **USB-C Port** | `xhci2` + HUSB311 Type-C Controller | ✅ Working | Configured in **USB 3.0 Host** mode (supports hubs, keyboards, mice) |
| **Battery / PMIC** | AXP8191 + AXP515 | ✅ Working | Charging & battery level telemetry exposed in `/sys/class/power_supply/` |
| **Cameras** | OmniVision `OV13B10` (Rear) + `GC6153` (Front) | 🚧 WIP | `sunxi-vin` ISP framework verified (`/dev/media0`); sensor modules (`CONFIG_SENSOR_OV13B10`, `CONFIG_SENSOR_GC6153`) need to be enabled in kernel config |
| **Bluetooth** | AIC8800D80 (UART / BTLPM) | ❌ Not working | Not configured yet |

---

## 💾 Storage & Partition Layout (`/dev/sda`)

Alpine runs in `diskless` mode from RAM while storing persistent overlays (`lbu`), GPU/Touch/Wi-Fi modules & firmware, and an offline `apks/` cache on the repurposed `super` partition:

| Partition | Device | Role in Alpine Linux |
| :--- | :--- | :--- |
| `boot_a` | `/dev/sda13` | Linux `6.6.98` kernel + Alpine `initramfs` |
| `vendor_boot_a` | `/dev/sda14` | Patched Device Tree Blob (DTB) |
| `super` | `/dev/sda11` | `ext4` (4K block size) mounted at `/media/sda11` (`t60ai.apkovl.tar.gz`, `lib/modules`, `lib/firmware`, `apks/`) |
| `vendor_dlkm_a` | `/dev/sda20` | Read-only vendor `.ko` kernel modules (Wi-Fi, audio, etc.) |

---

## 🚀 Installation

### Prerequisites
1. Unlocked bootloader on your Teclast T60AI.
2. Working `adb` and `fastboot` tools on your PC.
3. Full backup of your stock partitions (`boot_a`, `vendor_boot_a`, `super`, `vbmeta_a`).
4. *(Optional)* USB-C hub/adapter + USB keyboard for local console access (OpenSSH server is active on boot, and the SPI touchscreen initializes automatically).

### Step-by-Step Flashing

> **Warning:** Flashing `super` will overwrite Android's dynamic partitions!

1. Download the latest images from the [**Releases Page**](https://github.com):
   * `boot_6.6.98.img`
   * `alpine_vendor_boot.img`
   * `alpine_super_ext4.zip`
   * `vbmeta_empty.img`
2. Extract `alpine_super_ext4.zip` so that **`alpine_super_ext4.img`** is in the same folder as the other `.img` files and flashing scripts.
3. Reboot the tablet into `fastboot` mode:
   ```bash
   adb reboot bootloader
   ```
4. Run the automated flashing script for your OS:
   * **Windows:** double-click `flash.bat` (or run it in CMD)
   * **Linux / macOS:** run `chmod +x flash.sh && ./flash.sh`

   *(Or flash manually via `fastboot`):*
   ```bash
   fastboot --disable-verity --disable-verification flash vbmeta_a vbmeta_empty.img
   fastboot flash boot_a boot_6.6.98.img
   fastboot flash vendor_boot_a alpine_vendor_boot.img
   fastboot flash super alpine_super_ext4.img
   fastboot reboot
   ```

---

## 🛠️ First Boot & Configuration

* **Default Login:** user **`root`**, password **`alpine`** (OpenSSH server is active on boot).
* **Connect to Wi-Fi:**
  ```bash
  wpa_passphrase "YOUR_SSID" "YOUR_PASSWORD" >> /etc/wpa_supplicant/wpa_supplicant.conf
  rc-service wpa_supplicant restart
  ```
* **Save Changes Persistently:**
  Since Alpine runs in RAM (`diskless` mode), always commit system configuration changes to `/media/sda11` before rebooting:
  ```bash
  lbu commit -d
  ```

---

## 📜 Disclaimer

This project is provided **as-is** without any warranty. Flashing custom images involves risk—you are solely responsible for any damage or data loss on your device.

## Credits
Скрипты автоматизации и структура репозитория подготовлены при содействии ИИ-ассистента Google.

