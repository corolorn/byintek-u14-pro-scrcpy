@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
if not exist ".\adb.exe" goto missing
if not exist ".\scrcpy.exe" goto missing
set "ip="
set "enteredIP="
if /i "%~1"=="reset" goto prompt
if exist projector-ip.txt set /p "enteredIP="<projector-ip.txt
if defined enteredIP goto validate
:prompt
set /p "enteredIP=Projector IPv4 (example 192.168.1.50): "
:validate
for /f "delims=" %%A in ('powershell.exe -NoProfile -Command "$v=$env:enteredIP; if ($v -match '^[0-9]{1,3}(\.[0-9]{1,3}){3}$' -and ([ipaddress]::Parse($v)).ToString() -eq $v) {Write-Output $v}"') do set "ip=%%A"
if not defined ip goto invalid
set "target=%ip%:5555"
echo Connecting to %target% ... Allow debugging on the projector if prompted.
".\adb.exe" connect "%target%"
".\adb.exe" -s "%target%" get-state | findstr.exe /x "device" >nul
if errorlevel 1 goto failed
>projector-ip.txt echo %ip%
".\scrcpy.exe" -s "%target%" --no-audio --max-size=1280 --window-title=BYINTEK-U14-Pro
if errorlevel 1 goto failed
popd
exit /b 0
:missing
echo Copy connect.cmd next to adb.exe and scrcpy.exe in the extracted scrcpy folder.
goto fail
:invalid
echo Invalid IPv4. Run connect.cmd reset to enter a new address.
goto fail
:failed
echo Check USB debugging, the projector IP and Wi-Fi. To change IP run connect.cmd reset.
:fail
pause
popd
exit /b 1
