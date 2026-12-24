@echo off
setlocal
title Alpine Linux Flasher for Teclast T60AI

echo ========================================================
echo   Alpine Linux 3.25 Installer for Teclast T60AI
echo ========================================================
echo.

:: Check required image files
for %%F in (vbmeta_empty.img boot_6.6.98.img alpine_vendor_boot.img alpine_super_ext4.img) do (
    if not exist "%%F" (
        echo [ERROR] Missing file: %%F
        if "%%F"=="alpine_super_ext4.img" (
            echo         Please extract alpine_super_ext4.zip into this folder first!
        )
        echo.
        pause
        exit /b 1
    )
)

where fastboot >nul 2>&1
if errorlevel 1 (
    echo [ERROR] 'fastboot' was not found in PATH.
    echo         Place platform-tools in PATH or run this script from the platform-tools folder.
    pause
    exit /b 1
)

echo [!] WARNING: This will overwrite boot_a, vendor_boot_a, vbmeta_a, and super!
echo [!] Make sure your tablet is connected in FASTBOOT mode.
echo.
pause

echo.
echo [1/4] Flashing vbmeta_a...
fastboot --disable-verity --disable-verification flash vbmeta_a vbmeta_empty.img
if errorlevel 1 goto :error

echo.
echo [2/4] Flashing boot_a...
fastboot flash boot_a boot_6.6.98.img
if errorlevel 1 goto :error

echo.
echo [3/4] Flashing vendor_boot_a...
fastboot flash vendor_boot_a alpine_vendor_boot.img
if errorlevel 1 goto :error

echo.
echo [4/4] Flashing super (500 MB ext4)...
fastboot flash super alpine_super_ext4.img
if errorlevel 1 goto :error

echo.
echo [OK] All partitions flashed successfully! Rebooting...
fastboot reboot
echo.
echo Default login: root / alpine
pause
exit /b 0

:error
echo.
echo [FAILED] Flashing aborted due to a fastboot error!
pause
exit /b 1
