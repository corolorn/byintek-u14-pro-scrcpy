@echo off
setlocal
set "BYINTEK_FILE=%~f0"
set "BYINTEK_RESET="
set "BYINTEK_DESKTOP="
if /i "%~1"=="reset" set "BYINTEK_RESET=1"
powershell.exe -NoProfile -Command "$body = (Get-Content -LiteralPath $env:BYINTEK_FILE -Raw) -split '#--POWERSHELL--',3; & ([scriptblock]::Create($body[-1]))"
exit /b %errorlevel%
#--POWERSHELL--
$ErrorActionPreference = 'Stop'
$root = Split-Path -LiteralPath $env:BYINTEK_FILE
$title = 'BYINTEK-U14-Pro'
$desktop = $env:BYINTEK_DESKTOP -eq '1'
$guard = [Threading.Mutex]::new($false,'Local\BYINTEK-U14-Pro-scrcpy')
$owns = $false
$screen = $null
$status = 0

function Start-Tool($name, $arguments, $capture) {
    $info = [Diagnostics.ProcessStartInfo]::new()
    $info.FileName = Join-Path $root $name
    $info.WorkingDirectory = $root
    $info.Arguments = $arguments
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $capture
    $info.RedirectStandardError = $capture
    return [Diagnostics.Process]::Start($info)
}

function Invoke-Adb($arguments, $milliseconds) {
    $client = Start-Tool 'adb.exe' $arguments $true
    try {
        $stdout = $client.StandardOutput.ReadToEndAsync()
        $stderr = $client.StandardError.ReadToEndAsync()
        if (!$client.WaitForExit($milliseconds)) {
            $client.Kill()
            throw 'ADB timeout. Check projector power, IP and Wi-Fi.'
        }
        if (!$stdout.Wait(1000) -or !$stderr.Wait(1000)) { throw 'ADB output timeout.' }
        return ($stdout.Result + $stderr.Result).Trim()
    } finally { $client.Dispose() }
}

try {
    try { $owns = $guard.WaitOne(0) } catch [Threading.AbandonedMutexException] { $owns = $true }
    if (!$owns) {
        [void](New-Object -ComObject WScript.Shell).AppActivate($title)
        return
    }
    foreach ($tool in 'adb.exe','scrcpy.exe') {
        if (!(Test-Path -LiteralPath (Join-Path $root $tool) -PathType Leaf)) {
            throw 'Copy connect.cmd beside adb.exe and scrcpy.exe in the extracted scrcpy folder.'
        }
    }
    $config = Join-Path $root 'projector-ip.txt'
    $ip = $null
    if (!$env:BYINTEK_RESET -and (Test-Path -LiteralPath $config)) {
        $ip = Get-Content -LiteralPath $config -TotalCount 1
    }
    if (!$ip -and !$desktop) { $ip = Read-Host 'Projector IPv4 (example 192.168.1.50)' }
    $addr = $null
    if ($ip -notmatch '^[0-9]{1,3}(\.[0-9]{1,3}){3}$' -or
        ![ipaddress]::TryParse($ip,[ref]$addr) -or $addr.ToString() -cne $ip) {
        throw 'Invalid projector IPv4 address.'
    }
    $target = $ip + ':5555'
    Write-Host "Connecting to $target ... Approve your PC on the projector if prompted."
    $reply = Invoke-Adb "connect $target" 9000
    if ($reply -notmatch '(?m)^(already )?connected to ') { throw "ADB connection failed. $reply" }
    $state = Invoke-Adb "-s $target get-state" 3500
    if ($state -ne 'device') { throw "Projector not ready. Check USB debugging and authorization. $state" }
    if (!$desktop) { Set-Content -LiteralPath $config -Value $ip -Encoding ASCII }
    $options = "-s $target --no-audio --max-size=1280 --window-title=$title"
    if ($desktop) { $options += ' --keyboard=uhid' }
    $screen = Start-Tool 'scrcpy.exe' $options $false
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $opened = $false
    while (!$screen.WaitForExit(500)) {
        $screen.Refresh()
        if ($screen.MainWindowHandle -ne [IntPtr]::Zero) {
            $opened = $true
            $clock.Restart()
        } elseif ($opened -and $clock.ElapsedMilliseconds -gt 5000) {
            break
        } elseif (!$opened -and $clock.ElapsedMilliseconds -gt 15000) {
            if (!$screen.HasExited) { $screen.Kill() }
            throw 'scrcpy did not open a window within 15 seconds.'
        }
    }
    if (!$opened -and $screen.HasExited) { throw 'scrcpy stopped before opening a window.' }
} catch {
    $status = 1
    $message = $_.Exception.Message + [Environment]::NewLine + 'Check Wi-Fi and USB debugging. To change IP run connect.cmd reset.'
    if ($desktop) { [void](New-Object -ComObject WScript.Shell).Popup($message,6,$title,48) }
    else { Write-Host $message; Start-Sleep 5 }
} finally {
    if ($screen) {
        try { if (!$screen.HasExited) { $screen.Kill() } } catch {}
        $screen.Dispose()
    }
    if ($owns) { $guard.ReleaseMutex() }
    $guard.Dispose()
}
exit $status
