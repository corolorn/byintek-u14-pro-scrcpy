**English** · [Русский](README.ru.md) · [Español](README.es.md) · [简体中文](README.zh-CN.md)

# BYINTEK U14 Pro • Wi-Fi control with scrcpy on Windows

Mirror the projector on your PC and use your mouse and keyboard. Audio stays on the projector. No Google Play account or USB cable to the PC is required.

**The key setting is USB debugging.** On the unit we tested, enabling it made ADB available over Wi-Fi on TCP port 5555. There was no separate Wireless debugging switch.

| Projector | Firmware | PC |
| --- | --- | --- |
| U14 Pro, MediaTek MT5889 | Android 11 · V6.01.04-181351 | Windows · scrcpy 4.1 |

This is a community guide for one tested configuration. Other firmware may behave differently. Use a trusted private network and keep port 5555 off the public internet.

**Launcher 1.1** allows one session per Windows user session. Running it again tries to focus the existing window. The ADB connection attempt times out after 9 seconds. If scrcpy never opens a window, the launcher stops its own copy after 15 seconds. Close the current session before changing the IP.

## 1. Find Android settings

If you can already open **Developer options**, skip to step 2.

1. Download the [Activity Launcher APK from F-Droid](https://f-droid.org/packages/de.szalkowski.activitylauncher/). We used 2.5.1. Create a folder named `APK` at the root of a USB drive and save the file as `APK/activity.apk`.
2. Connect the drive to the projector. Open **My Device → your USB drive → APK → activity.apk**. Choose the drive showing its capacity. The nearby **File Fast Transmission** tile may show an empty folder. [Watch the U14 Pro demonstration at 0:07](https://youtu.be/mDPetTeD7KM?t=7).
3. Install and open Activity Launcher. Search for `MainSettings` under `com.android.tv.settings`, or look for the Settings app under `com.android.settings`. These are possible paths. We did not record which component opened on the test unit.
4. Open **About → Build number** and press **OK** seven times. Go back to **Developer options**. If hidden, search for `DevelopmentSettings` in Activity Launcher.

## 2. Connect over Wi-Fi

1. Put both devices on the same private LAN. Look up the projector's IPv4 address in its network settings. Enable **USB debugging** on the projector.
2. Extract the [official scrcpy Windows ZIP](https://github.com/Genymobile/scrcpy/blob/master/doc/windows.md) to a writable folder. Keep all files together. [Tested release 4.1](https://github.com/Genymobile/scrcpy/releases/tag/v4.1).
3. [Download connect.cmd](https://github.com/corolorn/byintek-u14-pro-scrcpy/releases/latest/download/connect.cmd) · [Read the script](connect.cmd). Put it beside `adb.exe` and `scrcpy.exe`. Double-click it and enter the projector IP without the port. Approve only your own PC if prompted.
4. After a successful ADB connection, the script saves the IP locally in `projector-ip.txt`. For one-click access, right-click `connect.cmd` → **Show more options → Send to → Desktop (create shortcut)**.

**When finished**, close scrcpy and disable USB debugging on the projector. Running `adb disconnect` alone leaves debugging enabled. Turn it back on for your next session.

## Manual connection in PowerShell

Open PowerShell in the scrcpy folder. Replace the example address with the projector's IP. The last line disconnects the PC after the window closes.

```powershell
.\adb.exe connect 192.168.1.50:5555
.\adb.exe devices -l
.\scrcpy.exe -s 192.168.1.50:5555 --no-audio --max-size=1280
.\adb.exe disconnect 192.168.1.50:5555
```

| Problem | Try this |
| --- | --- |
| APK missing | Check the drive and folder in step 1. The short filename and folder worked for us. They may be optional. |
| Connection refused (10061) | Check the projector IP and USB debugging. Some firmware may leave network ADB disabled. |
| `unauthorized` | Check the projector for a prompt, approve your PC and retry. |
| IP changed | Run `.\connect.cmd reset` in PowerShell or delete `projector-ip.txt`. |

[BYINTEK support, items 15–16](https://www.byintek.com/u14-pro-version/) · [Android developer options](https://developer.android.com/studio/debug/dev-options) · [ADB reference](https://developer.android.com/tools/adb)
