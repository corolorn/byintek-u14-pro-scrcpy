[English](README.md) · [Русский](README.ru.md) · **Español** · [简体中文](README.zh-CN.md)

# BYINTEK U14 Pro con scrcpy por Wi-Fi desde Windows

Configuración probada en un BYINTEK U14 Pro con Android 11, firmware V6.01.04-181351 y chip MT5889, desde Windows con scrcpy 4.1.

**Versión 1.1.** El script permite una conexión por sesión de Windows. Al ejecutarlo de nuevo, intenta activar la ventana existente. El intento de conexión ADB tiene un límite de 9 segundos. Si scrcpy no abre una ventana en 15 segundos, el script cierra la copia que inició. Cierra la sesión antes de cambiar la IP.

## Activar ADB en el proyector

1. Descarga el APK de **Activity Launcher 2.5.1** y guárdalo como `/APK/activity.apk` en una memoria USB. [Descarga en F-Droid](https://f-droid.org/packages/de.szalkowski.activitylauncher/)
2. Conecta la memoria al proyector. Con el mando, abre **My Device → USB → APK** y selecciona `activity.apk` para instalarlo. [Demostración en vídeo](https://youtu.be/mDPetTeD7KM?t=7)
3. Abre **Activity Launcher** y busca `MainSettings` en `com.android.tv.settings` o en `com.android.settings`. En los ajustes de Android, abre **About** y pulsa **Build** siete veces para habilitar las opciones de desarrollador. Vuelve a los ajustes y abre **Developer options**. Si no aparece en el menú, busca `DevelopmentSettings` en Activity Launcher. El componente exacto que funcionó en la prueba quedó sin registrar.
4. Activa **USB debugging**. En este firmware, el interruptor habilitó ADB por Wi-Fi en el puerto TCP **5555** sin conectar un cable USB al PC. Anota la dirección IPv4 del proyector en los ajustes de red.

## Conectar desde Windows

1. Descarga y descomprime el ZIP oficial de Windows, por ejemplo `scrcpy-win64-v4.1.zip` para un PC x64. [Versión 4.1](https://github.com/Genymobile/scrcpy/releases/tag/v4.1) · [Documentación de scrcpy para Windows](https://github.com/Genymobile/scrcpy/blob/master/doc/windows.md)
2. Conecta el PC y el proyector a la misma red local privada. [Descarga connect.cmd](https://github.com/corolorn/byintek-u14-pro-scrcpy/releases/latest/download/connect.cmd) · [Ver código](connect.cmd). Copia el archivo a la carpeta que contiene `adb.exe` y `scrcpy.exe`, ejecútalo y escribe la dirección IPv4 del proyector. Si aparece una solicitud de depuración en el proyector, acéptala solo si corresponde a tu PC.
3. El script guarda la dirección junto a él en `projector-ip.txt`. Para cambiarla, ejecuta `connect.cmd reset` en CMD o `.\connect.cmd reset` en PowerShell. El sonido sigue saliendo por el proyector.

Para crear un acceso directo, haz clic derecho en `connect.cmd` → **Mostrar más opciones → Enviar a → Escritorio (crear acceso directo)**. No expongas el puerto 5555 a Internet.

### Conexión manual en PowerShell

Abre PowerShell en la carpeta de scrcpy y sustituye `192.168.1.50` por la IPv4 del proyector. Tras cerrar scrcpy, ejecuta la última orden para desconectar el PC.

```powershell
.\adb.exe connect 192.168.1.50:5555
.\adb.exe devices -l
.\scrcpy.exe -s 192.168.1.50:5555 --no-audio --max-size=1280
.\adb.exe disconnect 192.168.1.50:5555
```

## Solución de problemas

| Mensaje | Qué comprobar |
| --- | --- |
| `10061` | Se rechazó la conexión. Comprueba la IPv4 actual del proyector, que ambos equipos estén en la misma red privada y que **USB debugging** siga activado. |
| `unauthorized` | Busca la solicitud de autorización en el proyector. Acéptala solo si corresponde a tu PC y vuelve a comprobar el estado con `.\adb.exe devices -l`. |

Al terminar, desactiva **USB debugging** en el proyector. `adb disconnect` cierra la conexión del PC y deja habilitada la depuración en el proyector.
