@echo off
setlocal

REM ============================================================
REM  startup.bat - Deadlock / low-latency tuning
REM  PC: Ryzen 5 4600G, GTX 1660, 8GB + 32GB RAM
REM  Relaunches itself as admin if needed. Does NOT register any
REM  startup task: run it from your own startup script.
REM  A reboot is needed for: bcdedit, memory compression,
REM  network adapter properties.
REM ============================================================

REM ---------------- USER SETTINGS ----------------
set "GAME_DIR=C:\Program Files (x86)\Steam\steamapps\common\Deadlock"

REM 0 = keep Defender on and only exclude the game folder (recommended)
REM 1 = turn Defender off via policy (turn Tamper Protection off first)
set "DISABLE_DEFENDER=1"

REM 0 = Windows Update stays available (recommended)
REM 1 = disable the Windows Update service permanently (no security patches)
set "DISABLE_WUPDATE_PERMANENT=1"

REM 1 = turn off RAM compression (saves CPU, uses more RAM)
set "DISABLE_MEMCOMPRESSION=0"

REM Auto = hypervisor on (needed for WSL2/Hyper-V/VBS, costs a few percent CPU)
REM Off  = hypervisor off (slightly faster games, WSL2 will not start)
set "HYPERVISOR=Auto"

REM Virtualization-based security / Memory Integrity (needs a reboot)
REM 0 = leave Windows as it is (default)
REM 1 = turn VBS + Memory Integrity off and the hypervisor off (fastest, less protection, breaks WSL2/Hyper-V)
REM 2 = force VBS + Memory Integrity on (use this to switch back after testing)
set "DISABLE_VBS=0"

REM Folder and exe of the key remapper
set "REMAPS_DIR=C:\ahk"
set "REMAPS_EXE=remaps.exe"
REM -----------------------------------------------

REM ============================================================
REM  Admin check (relaunches itself as admin if needed)
REM ============================================================
fltmc >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

REM ============================================================
REM  Remapper first, so a later failure can't stop it.
REM  Set the working directory (/d): when a script is started at
REM  logon or elevated, the current folder is System32, and
REM  compiled AHK scripts fail if they use relative paths.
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
REM  QoS (DSCP 46). Only helps if your router honors DSCP tags.
REM  Verify the real exe name in Task Manager > Details
REM ============================================================
powershell -NoProfile -Command "Remove-NetQosPolicy -Name 'DeadlockQoS' -Confirm:$false -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "New-NetQosPolicy -Name 'DeadlockQoS' -AppPathNameMatchCondition 'deadlock.exe' -DSCPAction 46 | Out-Null"

powershell -NoProfile -Command "Remove-NetQosPolicy -Name 'LeagueGameQoS' -Confirm:$false -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "New-NetQosPolicy -Name 'LeagueGameQoS' -AppPathNameMatchCondition 'League of Legends.exe' -DSCPAction 46 | Out-Null"

REM ============================================================
REM  Process priority through the registry (Above Normal = 6)
REM ============================================================
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\deadlock.exe\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 6 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\League of Legends.exe\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 6 /f >nul

REM ============================================================
REM  VBS / Memory Integrity (applies after reboot)
REM  Runs before the boot configuration because it can change HYPERVISOR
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
REM  Keyboard (needs sign-out/sign-in to fully apply)
REM  Flags 47 = Filter Keys ON (needed for the fast repeat values below)
REM  Flags 122 = Filter Keys OFF
REM ============================================================
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v AutoRepeatDelay       /t REG_SZ /d 130 /f >nul
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v AutoRepeatRate        /t REG_SZ /d 45  /f >nul
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v DelayBeforeAcceptance /t REG_SZ /d 0   /f >nul
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v BounceTime            /t REG_SZ /d 0   /f >nul
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v Flags                 /t REG_SZ /d 47  /f >nul
reg add "HKCU\Control Panel\Accessibility\Keyboard Response" /v "On Off Feedback"     /t REG_SZ /d 0   /f >nul

REM Disable Sticky Keys (Flags 0 also removes the 5x Shift hotkey)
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

REM Stop Defender scanning the game files
if exist "%GAME_DIR%" powershell -NoProfile -Command "Add-MpPreference -ExclusionPath '%GAME_DIR%'" >nul 2>&1

REM ============================================================
REM  Services: stop for this session (not permanent)
REM ============================================================
echo Stopping non-essential services...
for %%S in (WSearch DoSvc CDPSvc RetailDemo Fax DiagTrack XblAuthManager XblGameSave XboxNetApiSvc) do sc stop %%S >nul 2>&1

REM Permanently disable indexing and telemetry service
sc config WSearch start= disabled >nul 2>&1
sc config DiagTrack start= disabled >nul 2>&1

REM Windows Update service
if "%DISABLE_WUPDATE_PERMANENT%"=="1" (
    sc config wuauserv start= disabled >nul 2>&1
) else (
    sc config wuauserv start= demand >nul 2>&1
)

REM ============================================================
REM  Background apps and Game DVR
REM ============================================================
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AppPrivacy" /v LetAppsRunInBackground /t REG_DWORD /d 2 /f >nul

reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\System\GameConfigStore" /v GameDVR_FSEBehaviorMode /t REG_DWORD /d 2 /f >nul
reg add "HKCU\System\GameConfigStore" /v GameDVR_FSEBehavior /t REG_DWORD /d 2 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 0 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f >nul

REM HAGS (hardware GPU scheduling): results vary, test before enabling
REM reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 2 /f

REM ============================================================
REM  Network (gameplay traffic is UDP)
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
REM  Memory compression off (SysMain must be startable for this,
REM  that was the cause of error 1058). Takes effect after reboot.
REM ============================================================
if not "%DISABLE_MEMCOMPRESSION%"=="1" goto skip_memcomp
sc config SysMain start= demand >nul 2>&1
net start SysMain >nul 2>&1
powershell -NoProfile -Command "Disable-MMAgent -MemoryCompression"
:skip_memcomp

REM ============================================================
REM  SysMain (Superfetch) off: little benefit with 40GB RAM on an SSD.
REM  If the game is installed on an HDD, remove these two lines.
REM ============================================================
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

REM Unhide the core parking setting in Power Options
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533252-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583" /v Attribute /t REG_DWORD /d 0 /f >nul

REM ============================================================
REM  Power plan
REM  The old version ran "duplicatescheme" every time. That makes a
REM  NEW plan with a random GUID, so "setactive e9a42b02..." pointed
REM  at a plan that may not exist, and copies piled up each boot.
REM  Fix: duplicate Ultimate Performance once into a FIXED GUID
REM  (works on any Windows language), then use that GUID everywhere.
REM ============================================================
set "PLAN=99999999-8888-7777-6666-555555555555"

REM Creates the plan only if it doesn't exist yet (error is harmless otherwise)
powercfg /list | find /i "%PLAN%" >nul 2>&1
if errorlevel 1 powercfg /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 %PLAN% >nul 2>&1

REM Fallback: if Ultimate Performance can't be created, use High Performance
powercfg /list | find /i "%PLAN%" >nul 2>&1
if errorlevel 1 set "PLAN=8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"

powercfg /setactive %PLAN%
if errorlevel 1 echo WARNING: could not activate power plan %PLAN%

REM Full CPU clocks, no core parking (explicit plan GUID, not SCHEME_CURRENT)
powercfg /setacvalueindex %PLAN% SUB_PROCESSOR PROCTHROTTLEMIN 100
powercfg /setacvalueindex %PLAN% SUB_PROCESSOR CPMINCORES 100
powercfg /setacvalueindex %PLAN% SUB_PROCESSOR CPMAXCORES 100

REM USB selective suspend off (USB mouse never sleeps)
powercfg /setacvalueindex %PLAN% 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0

REM PCIe link power saving off
powercfg /setacvalueindex %PLAN% SUB_PCIEXPRESS ASPM 0

REM Re-apply the plan so the new values take effect
powercfg /setactive %PLAN%

echo.
echo Active power plan:
powercfg /getactivescheme
echo.
echo Finished. Reboot once so bcdedit, memory compression and adapter settings apply.
timeout /t 5 >nul
endlocal
