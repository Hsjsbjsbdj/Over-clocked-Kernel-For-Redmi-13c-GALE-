# Overclocked Kernel ( Based off 🎩​Elegant Kernel) — Redmi 13C / POCO C65 (MTK G85)

**Overclocked Kernel (based off 🎩​Elegant Kernel) ** is a custom Android kernel focused on **performance and stability **.

Designed specifically for **Xiaomi Redmi 13C / POCO C65 (MediaTek Helio G85)**.

![Stars](https://img.shields.io/github/stars/EricDev-cb/Amegakure-redmi-13c-poco-c65?style=social)
![Target](https://img.shields.io/badge/SoC-MediaTek%20Helio%20G85-orange)
---

## ✨ Features & Goals

- ⚡ **Enhanced Performance:** Optimized CPU governors , I/O schedulers and Overclocked the Cpu 2.3ghz (big cores) 2ghz (small cores , Overclocked the gpu to 1.3ghz Overvolt big cores to 1.125 volts and small cores to 0.99375 volts for smoother daily usage.
- 🛡️ **Root Ready:** Built-in **Apatch** support.
- 🛠️ **Rock-Solid Stability:** Tested against thermal throttling and system freezes.

---

## 📱 Supported Devices

| Device | Codename | SoC |
| :--- | :--- | :--- |
| **Xiaomi Redmi 13C** | `gale` | MediaTek Helio G85 |
| **POCO C65** | `gust` | MediaTek Helio G85 |

> ❗ **Disclaimer:** Flashing custom kernels carries risks. Make sure to backup your `boot` partition before proceeding!

---

## ⚠️ Flash Instructions

### Method 1: ADB Sideload via Rom Recovery (Recommended)

1. Reboot your device into LineageOS Recovery:
   ```bash
   adb reboot recovery
   ```
2. Navigate to **Apply Update** > **Apply from ADB**.
3. Connect your phone to your PC/Mac and run:
   ```bash
   adb sideload ElegantKernel-gale.zip
   ```
4. *Note:* You will encounter a "Signature verification failed" warning. This is completely normal for unofficial zips. Select **Yes / Continue** to proceed with the installation.
5. Reboot to the system.

### Method 2: Standard Custom Recovery (TWRP / OrangeFox)

1. Reboot your device into your custom recovery.
2. Locate the downloaded `ElegantKernel-gale.zip` file.
3. Swipe to flash.
4. Reboot to the system.

## 🛠 Build

```bash
git clone https://github.com/EricDev-cb/android_kernel_xiaomi_gale_elegant.git

chmod +x build.sh
./build.sh
```
## Credits

This project is based on the kernel source originally maintained by **EricDev-Cb**.

Source repository:
https://github.com/EricDev-cb/android_kernel_xiaomi_gale_elegant
