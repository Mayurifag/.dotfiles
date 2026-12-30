# OnePlus 15 root after a clean install

- Use the [SukiSU Nova manager](https://github.com/SukiSU-Nova/SukiSU-Nova/releases/tag/v3.0.0).
  Check the running kernel with `adb -s SERIAL shell uname -r`. Select the Nova module that matches its
  architecture, Android kernel branch, and kernel version.
- Keep the original `init_boot.img` from the exact installed ROM build. Use Nova's `ksud boot-patch` on the phone
  with that image. Check the active slot before flashing the patched image to its `init_boot` partition.
  To roll back, restore the original image to the same slot and build.
- After reboot, verify the `kernelsu` module loaded and `ksud debug version` succeeds. Grant root per app in
  **Superuser**. For Zygisk modules, enable **Settings > Built-in Zygisk**, select **Soft restart**, and verify
  64-bit Zygote injection in Nova.
- Optional manual module: AlwaysStrong. Installation has not been verified.

## LSPosed

SukiSU Nova 3.0.0 includes NyaZygisk. For modules that require libxposed API 102, install
[LSPosed 2.2.3](https://github.com/LSPosed/LSPosed/releases/tag/v2.2.3) separately. Select
`LSPosed-v2.2.3-7982-release.zip` in **Module > Install** and reboot. Verify that `adb -s SERIAL shell pidof lspd`
returns a process ID. To opt out of the one-time installation report, create `/data/adb/lspd/skip_telemetry`
with root access before installation.

## YouTube

- Install [Zygisk Detach v1.24.0](https://github.com/j-hc/zygisk-detach/releases/tag/v1.24.0) and
  `youtube-morphe-module-v21.35.448-all.zip` from [Morphe build 521](https://github.com/MANCrimSon/YouTube-ReVanced-Extended/releases/tag/521).
- Reboot and unlock. In the Zygisk Detach WebUI, select only `com.google.android.youtube`, tap **Detach**, and
  verify the selection after reopening the WebUI.

## Wallet

[Google Wallet tap to pay](https://support.google.com/wallet/answer/12200245) requires a screen lock and certified
software. Google lists root, custom ROMs, and unlocked bootloaders as unsupported.
