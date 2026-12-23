
## Структура репозитория
* `images/` - директория для образов системы (загружаются в раздел Releases)
* `scripts/` - скрипты автоматизации подготовки релиза
* `configs/` - конфигурационные файлы
* `output/` - выходные артефакты

## Image Overview

| Image File | Target Partition | Description |
| :--- | :--- | :--- |
| `boot_6.6.98.img` | `boot` | Linux kernel image (version 6.6.98) |
| `alpine_vendor_boot.img` | `vendor_boot` | Vendor boot image for standard Alpine Linux boot |
| `alpine_vendor_boot_installer.img` | `vendor_boot` | Vendor boot image for installer mode |
| `alpine_super.img` | `super` | Dynamic super partition containing Alpine rootfs (standard block size) |
| `alpine_super_4k.img` | `super` | Dynamic super partition built for 4K block size / page alignment |
| `super_alpine.img` | `super` | Alternative super partition layout |
| `alpine_env.img` | `alpine_env` *(custom)* | Alpine Linux environment / persistent configuration image |
| `alpine_env_installer.img` | `alpine_env` *(custom)* | Environment image configured for initial installation |
| `drivers_blob.img` | `drivers_blob` *(custom)* | Primary kernel modules and hardware drivers blob |
| `drivers_blob_0.img` | `drivers_blob` *(custom)* | Alternative / secondary drivers blob |
| `rescue_init_boot.img` | `init_boot` | Init boot ramdisk for rescue / recovery mode |
| `rescue_vendor_boot.img` | `vendor_boot` | Vendor boot image for rescue / recovery mode |

---

## Flashing Instructions (Fastboot)

### Prerequisites
* **Unlocked Bootloader:** Make sure OEM unlocking is enabled and the bootloader is unlocked (`fastboot flashing unlock`).
* **Platform Tools:** Install up-to-date Android SDK Platform Tools (`adb` and `fastboot`).
* **Backup:** Flashing `super` and wiping `userdata` will erase existing OS data. Back up important files beforehand.

### Step 1: Enter Fastboot Mode
1. Download the required `.img` files from the [Releases](../../releases) page and place them into your `platform-tools` folder.
2. Reboot the device into bootloader mode:
   ```bash
   adb reboot bootloader

D:\~\platform-tools\fastboot flash env_a D:\IDE\tmpa733\rescue\alpine_env_installer.img
D:\~\platform-tools\fastboot flash boot_a D:\IDE\tmpa733\rescue\boot_6.6.98.img
D:\~\platform-tools\fastboot flash vendor_boot_a D:\IDE\tmpa733\rescue\alpine_vendor_boot_installer.img
D:\~\platform-tools\fastboot flash init_boot_a D:\IDE\tmpa733\rescue\rescue_init_boot.img
D:\~\platform-tools\fastboot flash empty D:\IDE\tmpa733\rescue\drivers_blob.img
D:\~\platform-tools\fastboot reboot

## Credits
Скрипты автоматизации и структура репозитория подготовлены при содействии ИИ-ассистента Google.
