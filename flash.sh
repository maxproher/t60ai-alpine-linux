#!/usr/bin/env bash
set -euo pipefail

REQUIRED_FILES=(
    "vbmeta_empty.img"
    "boot_6.6.98.img"
    "alpine_vendor_boot.img"
    "alpine_super_ext4.img"
)

echo "========================================================"
echo "  Alpine Linux 3.25 Installer for Teclast T60AI"
echo "========================================================"
echo

if ! command -v fastboot >/dev/null 2>&1; then
    echo "[ERROR] 'fastboot' is not installed or not in PATH."
    exit 1
fi

for file in "${REQUIRED_FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
        echo "[ERROR] Missing file: $file"
        if [[ "$file" == "alpine_super_ext4.img" ]]; then
            echo "        Please extract alpine_super_ext4.zip into this directory first!"
        fi
        exit 1
    fi
done

echo "[!] WARNING: This will overwrite boot_a, vendor_boot_a, vbmeta_a, and super!"
read -rp "Ensure your tablet is in FASTBOOT mode and press Enter to continue (Ctrl+C to cancel)..."

echo
echo "[1/4] Flashing vbmeta_a..."
fastboot --disable-verity --disable-verification flash vbmeta_a vbmeta_empty.img

echo
echo "[2/4] Flashing boot_a..."
fastboot flash boot_a boot_6.6.98.img

echo
echo "[3/4] Flashing vendor_boot_a..."
fastboot flash vendor_boot_a alpine_vendor_boot.img

echo
echo "[4/4] Flashing super (500 MB ext4)..."
fastboot flash super alpine_super_ext4.img

echo
echo "[OK] All partitions flashed successfully! Rebooting..."
fastboot reboot
echo "Default login: root / alpine"
