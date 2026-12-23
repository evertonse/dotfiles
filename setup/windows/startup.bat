@echo off
setlocal

REM ============================================================
REM  startup.bat - Deadlock / low-latency tuning
REM  PC: Ryzen 5 4600G, GTX 1660, 8GB + 32GB RAM
REM  Relaunches itself as admin if needed.
REM  A reboot is needed for: bcdedit, memory compression,
REM  network adapter properties, key remap, Raw Accel install.
REM ============================================================

REM ---------------- USER SETTINGS ----------------
set "GAME_DIR=C:\Program Files (x86)\Steam\steamapps\common\Deadlock"

REM 0 = keep Defender on and only exclude the game folder (recommended)
set "DISABLE_DEFENDER=1"
set "DISABLE_WUPDATE_PERMANENT=1"
set "DISABLE_MEMCOMPRESSION=0"
set "HYPERVISOR=Auto"
REM 0 = leave as is, 1 = VBS off (breaks WSL2), 2 = VBS on
set "DISABLE_VBS=0"

set "STARTUP_DIR=C:\Startup"
set "REMAPS_DIR=%STARTUP_DIR%"
set "REMAPS_EXE=remaps.exe"
set "ACCEL_DIR=%STARTUP_DIR%\accel"
REM -----------------------------------------------

fltmc >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

REM ============================================================
REM  Remapper
REM ============================================================
taskkill /f /im %REMAPS_EXE% >nul 2>&1
ping -n 2 127.0.0.1 >nul
if exist "%REMAPS_DIR%\%REMAPS_EXE%" (
    start "" /min /d "%REMAPS_DIR%" "%REMAPS_DIR%\%REMAPS_EXE%"
    ping -n 3 127.0.0.1 >nul
    tasklist /fi "imagename eq %REMAPS_EXE%" | find /i "%REMAPS_EXE%" >nul && (echo %REMAPS_EXE% started.) || (echo WARNING: %REMAPS_EXE% did not stay running.)
) else (
    echo WARNING: %REMAPS_DIR%\%REMAPS_EXE% not found.
)

REM ============================================================
REM  Key remaps (apply after reboot)
REM  Add one line per key:  call :map PHYSICAL_KEY SENDS_THIS
REM  Use the 4-digit codes SharpKeys shows: 00_3A is 003A
REM ============================================================
set "MAP="
set "COUNT=1"

call :map 0028 0029 & REM  ' to `
call :map 0035 0027 & REM  / to ;
call :map 0027 0035 & REM  ; to /
call :map 001A 000E & REM  [ to Backspace
call :map 0029 0028 & REM  ` to '
call :map E05D 0001 & REM  Application to Escape
call :map 000E 001A & REM  Backspace to [
call :map 003A 001D & REM  Caps Lock to Left Ctrl
call :map 0056 E038 & REM  ISO extra to Right Alt
call :map 001D 003A & REM  Left Ctrl to Caps Lock
call :map E05B 000E & REM  Left Windows to Backspace
call :map E01D E05B & REM  Right Ctrl to Left Windows

REM Turn COUNT (entries + 1) into two hex digits
set "HEX=0123456789ABCDEF"
set /a HI=COUNT/16, LO=COUNT%%16
call set "SIZE=%%HEX:~%HI%,1%%%%HEX:~%LO%,1%%"

reg add "HKLM\SYSTEM\CurrentControlSet\Control\Keyboard Layout" /v "Scancode Map" /t REG_BINARY /d 0000000000000000%SIZE%000000%MAP%00000000 /f >nul

REM ============================================================
REM  Raw Accel: install if missing, otherwise apply settings
REM ============================================================
for %%F in (installer.exe writer.exe settings.json) do (
    if not exist "%ACCEL_DIR%\%%F" (
        echo ERROR: %ACCEL_DIR%\%%F not found.
        timeout /t 3 >nul
        goto accel_done
    )
)

sc query rawaccel >nul 2>&1
if errorlevel 1 (
    pushd "%ACCEL_DIR%"
    installer.exe
    popd
    echo Reboot to load the Raw Accel driver.
) else (
    "%ACCEL_DIR%\writer.exe" "%ACCEL_DIR%\settings.json" || (echo ERROR: writer.exe failed. & timeout /t 3 >nul)
)
:accel_done

REM ============================================================
REM  QoS (DSCP 46)
REM ============================================================
powershell -NoProfile -Command "Remove-NetQosPolicy -Name 'DeadlockQoS' -Confirm:$false -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "New-NetQosPolicy -Name 'DeadlockQoS' -AppPathNameMatchCondition 'deadlock.exe' -DSCPAction 46 | Out-Null"
powershell -NoProfile -Command "Remove-NetQosPolicy -Name 'LeagueGameQoS' -Confirm:$false -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "New-NetQosPolicy -Name 'LeagueGameQoS' -AppPathNameMatchCondition 'League of Legends.exe' -DSCPAction 46 | Out-Null"

REM ============================================================
REM  Process priority (Above Normal = 6)
REM ============================================================
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\deadlock.exe\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 6 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\League of Legends.exe\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 6 /f >nul

REM ============================================================
REM  VBS / Memory Integrity (applies after reboot)
REM ============================================================
if "%DISABLE_VBS%"=="1" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v EnableVirtualizationBasedSecurity /t REG_DWORD /d 0 /f >nul
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Enabled /t REG_DWORD /d 0 /f >nul
    set "HYPERVISOR=Off"
)
if "%DISABLE_VBS%"=="2" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v EnableVirtualizationBasedSecurity /t REG_DWORD /d 1 /f >nul
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Enabled /t REG_DWORD /d 1 /f >nul
    set "HYPERVISOR=Auto"
)

REM ============================================================
REM  Boot configuration (applies after reboot)
REM ============================================================
bcdedit /deletevalue useplatformclock >nul 2>&1
bcdedit /set disabledynamictick yes >nul 2>&1
bcdedit /set hypervisorlaunchtype %HYPERVISOR% >nul 2>&1

REM ============================================================
REM  Keyboard (Flags 47 = Filter Keys ON, 122 = OFF)
REM ============================================================
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v AutoRepeatDelay       /t REG_SZ /d 130 /f >nul
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v AutoRepeatRate        /t REG_SZ /d 45  /f >nul
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v DelayBeforeAcceptance /t REG_SZ /d 0   /f >nul
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v BounceTime            /t REG_SZ /d 0   /f >nul
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v Flags                 /t REG_SZ /d 47  /f >nul
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v "On Off Feedback"     /t REG_SZ /d 0   /f >nul
reg add "HKCU\Control Panel\Accessibility\StickyKeys" /v Flags /t REG_SZ /d 0 /f >nul

REM ============================================================
REM  Windows Defender
REM ============================================================
if "%DISABLE_DEFENDER%"=="1" goto defender_off

reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v DisableAntiSpyware /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableRealtimeMonitoring /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableBehaviorMonitoring /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableOnAccessProtection /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableScanOnRealtimeEnable /f >nul 2>&1
powershell -NoProfile -Command "Set-MpPreference -DisableRealtimeMonitoring $false" >nul 2>&1
goto defender_done

:defender_off
echo Disabling Microsoft Defender policy and real-time protection...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v DisableAntiSpyware /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableRealtimeMonitoring /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableBehaviorMonitoring /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableOnAccessProtection /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableScanOnRealtimeEnable /t REG_DWORD /d 1 /f >nul
powershell -NoProfile -Command "Set-MpPreference -DisableRealtimeMonitoring $true" >nul 2>&1
:defender_done

if exist "%GAME_DIR%" powershell -NoProfile -Command "Add-MpPreference -ExclusionPath '%GAME_DIR%'" >nul 2>&1

REM ============================================================
REM  Services
REM ============================================================
echo Stopping non-essential services...
for %%S in (WSearch RetailDemo Fax DiagTrack XblAuthManager XblGameSave XboxNetApiSvc) do sc stop %%S >nul 2>&1

sc config WSearch start= disabled >nul 2>&1
sc config DiagTrack start= disabled >nul 2>&1

if "%DISABLE_WUPDATE_PERMANENT%"=="1" (
    sc config wuauserv start= disabled >nul 2>&1
) else (
    sc config wuauserv start= demand >nul 2>&1
)

REM ============================================================
REM  Notifications
REM ============================================================
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\AppPrivacy" /v LetAppsRunInBackground /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\PushNotifications" /v ToastEnabled /t REG_DWORD /d 1 /f >nul
sc config WpnService start= auto >nul 2>&1
sc start WpnService >nul 2>&1
sc start CDPSvc >nul 2>&1

REM ============================================================
REM  Game DVR
REM ============================================================
reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\System\GameConfigStore" /v GameDVR_FSEBehaviorMode /t REG_DWORD /d 2 /f >nul
reg add "HKCU\System\GameConfigStore" /v GameDVR_FSEBehavior /t REG_DWORD /d 2 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 0 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f >nul

REM ============================================================
REM  Network
REM ============================================================
netsh interface tcp set heuristics disabled >nul 2>&1
netsh int tcp set global autotuninglevel=normal >nul 2>&1
netsh int tcp set global ecncapability=disabled >nul 2>&1
netsh int tcp set global timestamps=disabled >nul 2>&1
netsh int tcp set global rss=enabled >nul 2>&1
netsh int tcp set global rsc=disabled >nul 2>&1
netsh int udp set global uro=enabled >nul 2>&1
netsh int udp set global uso=enabled >nul 2>&1

powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { $n = $_.Name; Disable-NetAdapterRsc -Name $n -ErrorAction SilentlyContinue; foreach ($p in 'Energy-Efficient Ethernet','Green Ethernet','Power Saving Mode','Ultra Low Power Mode','Advanced EEE','Gigabit Lite') { Set-NetAdapterAdvancedProperty -Name $n -DisplayName $p -DisplayValue 'Disabled' -NoRestart -ErrorAction SilentlyContinue }; Set-NetAdapterPowerManagement -Name $n -SelectiveSuspend Disabled -NoRestart -ErrorAction SilentlyContinue }" >nul 2>&1

reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 4294967295 /f >nul

REM ============================================================
REM  Memory compression and SysMain
REM ============================================================
if not "%DISABLE_MEMCOMPRESSION%"=="1" goto skip_memcomp
sc config SysMain start= demand >nul 2>&1
net start SysMain >nul 2>&1
powershell -NoProfile -Command "Disable-MMAgent -MemoryCompression"
:skip_memcomp

net stop SysMain >nul 2>&1
sc config SysMain start= disabled >nul 2>&1

REM ============================================================
REM  Visual effects and telemetry policy
REM ============================================================
reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SilentInstalledAppsEnabled /t REG_DWORD /d 0 /f >nul

REM ============================================================
REM  CPU scheduling
REM ============================================================
reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 38 /f >nul
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v DisableBoost /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533252-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583" /v Attribute /t REG_DWORD /d 0 /f >nul

REM ============================================================
REM  Power plan (fixed GUID so copies don't pile up)
REM ============================================================
set "PLAN=99999999-8888-7777-6666-555555555555"
powercfg /list | find /i "%PLAN%" >nul 2>&1
if errorlevel 1 powercfg /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 %PLAN% >nul 2>&1
powercfg /list | find /i "%PLAN%" >nul 2>&1
if errorlevel 1 set "PLAN=8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"

powercfg /setactive %PLAN%
if errorlevel 1 echo WARNING: could not activate power plan %PLAN%

powercfg /setacvalueindex %PLAN% SUB_PROCESSOR PROCTHROTTLEMIN 100
powercfg /setacvalueindex %PLAN% SUB_PROCESSOR CPMINCORES 100
powercfg /setacvalueindex %PLAN% SUB_PROCESSOR CPMAXCORES 100
powercfg /setacvalueindex %PLAN% 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg /setacvalueindex %PLAN% SUB_PCIEXPRESS ASPM 0
powercfg /setactive %PLAN%

echo.
echo Active power plan:
powercfg /getactivescheme
echo.
echo Finished. Reboot once so boot, keyboard, driver and adapter settings apply.
timeout /t 5 >nul
endlocal
exit /b

REM Scancode entries are stored as: new key, physical key, low byte first
:map
set "FROM=%~1"
set "TO=%~2"
set "MAP=%MAP%%TO:~2,2%%TO:~0,2%%FROM:~2,2%%FROM:~0,2%"
set /a COUNT+=1
exit /b
