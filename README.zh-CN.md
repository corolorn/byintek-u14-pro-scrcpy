[English](README.md) · [Русский](README.ru.md) · [Español](README.es.md) · **简体中文**

# 用 scrcpy 在 Windows 上控制 BYINTEK U14 Pro

实测环境为 BYINTEK U14 Pro（MT5889）、Android 11、固件 `V6.01.04-181351` 和 Windows 版 scrcpy 4.1。投影仪与电脑连接到同一受信任的私人局域网。

**启动脚本 1.1** 在每个 Windows 会话中只允许一个连接。再次运行会尝试激活现有窗口。ADB 连接超时为 9 秒。如果 scrcpy 在 15 秒内没有打开窗口，脚本会结束自己启动的 scrcpy 进程。更改 IP 地址前，请先关闭当前连接。

## 在投影仪上开启 USB 调试

1. 从 [F-Droid](https://f-droid.org/packages/de.szalkowski.activitylauncher/) 下载 Activity Launcher **2.5.1** 的 APK。在 U 盘根目录新建 `APK` 文件夹，将安装包重命名为 `activity.apk`，存为 `/APK/activity.apk`。
2. 将 U 盘插入投影仪，依次进入 **My Device（我的设备）→ USB → APK**，打开 `activity.apk` 并安装。[BYINTEK 安装演示](https://youtu.be/mDPetTeD7KM?t=7)
3. 从应用列表打开 Activity Launcher。在其中查找系统设置，可能显示为 **MainSettings**（`com.android.tv.settings`）或 **设置**（`com.android.settings`）。打开 **关于 → 版本号（Build）**，用遥控器连按 **OK** 七次，直到系统提示已启用开发者模式。
4. 返回系统设置，进入 **开发者选项**。也可在 Activity Launcher 中搜索 `DevelopmentSettings`。打开 **USB 调试**。实测未记录具体的 Android 活动组件名称，菜单名称也可能随界面语言而异。

该固件开启 **USB 调试** 后会通过 Wi‑Fi 在 TCP **5555** 端口提供 ADB。电脑与投影仪之间无需连接 USB 数据线。在投影仪的网络设置中查看其 IPv4 地址。

## 在 Windows 上启动 scrcpy

1. 下载并解压 [官方 Windows 版 scrcpy](https://github.com/Genymobile/scrcpy/blob/master/doc/windows.md)。[下载 connect.cmd](https://github.com/corolorn/byintek-u14-pro-scrcpy/releases/latest/download/connect.cmd) · [查看脚本](connect.cmd)。将脚本复制到 `adb.exe` 和 `scrcpy.exe` 所在的文件夹。
2. 双击 `connect.cmd`，输入投影仪的 IPv4 地址。首次连接时，在投影仪上仅授权自己的电脑。脚本将地址保存到同一文件夹中的 `projector-ip.txt`。地址变更时，在终端运行 `connect.cmd reset`；在 PowerShell 中写作 `.\connect.cmd reset`。
3. 在 Windows 的 scrcpy 窗口中查看并控制投影仪。声音由投影仪播放。

右键单击 `connect.cmd` → **显示更多选项 → 发送到 → 桌面快捷方式**。请勿将端口 5555 暴露到互联网。

也可以在该文件夹中用 PowerShell 手动连接。把示例地址换成投影仪的实际 IPv4 地址。

```powershell
.\adb.exe connect 192.168.1.50:5555
.\adb.exe devices -l
.\scrcpy.exe -s 192.168.1.50:5555 --no-audio --max-size=1280
.\adb.exe disconnect 192.168.1.50:5555
```

用完后，在投影仪的 **开发者选项**中关闭 **USB 调试**。`adb disconnect` 只断开当前电脑的连接，投影仪仍会监听 ADB 端口。

## 常见问题

- **10061（连接被拒绝）**：确认输入的是投影仪当前的 IPv4 地址，两台设备在同一私人局域网内，并检查投影仪上的 USB 调试已开启。
- **unauthorized（未授权）**：查看投影画面，确认调试授权对话框对应自己的电脑，再选择允许。随后重新执行连接命令，并用 `adb devices -l` 确认状态为 `device`。
