@echo off
setlocal

REM ============================================================
REM  startup.bat - Deadlock / low-latency tuning
REM  PC: Ryzen 5 4600G, GTX 1660, 8GB + 32GB RAM
REM  Must run as Administrator. Use Task Scheduler with
REM  "Run with highest privileges" for automatic start at logon.
REM  A reboot is needed for: bcdedit, memory compression,
REM  network adapter properties.
REM ============================================================

REM ---------------- USER SETTINGS ----------------
REM Folder of the game (used for the Defender exclusion)
set "GAME_DIR=C:\Program Files (x86)\Steam\steamapps\common\Deadlock"

REM 1 = turn Defender off via policy. Does nothing while Tamper Protection is on.
REM 0 = keep Defender on and only exclude the game folder (recommended).
set "DISABLE_DEFENDER=1"

REM 1 = disable the Windows Update service permanently (no security patches).
REM 0 = only stop it for this session.
set "DISABLE_WUPDATE_PERMANENT=1"

REM 1 = turn off RAM compression (saves CPU and memory bandwidth, uses more RAM)
set "DISABLE_MEMCOMPRESSION=1"

REM Auto = hypervisor on (needed for WSL2/Hyper-V/VBS, costs a few percent CPU)
REM Off  = hypervisor off (slightly faster games, WSL2 will not start)
set "HYPERVISOR=Auto"
REM -----------------------------------------------

REM ---- Admin check ----
net session >nul 2>&1
if errorlevel 1 (
    echo This script must be run as Administrator.
    pause
    exit /b 1
)

REM ============================================================
REM  Helper programs
REM ============================================================
REM start "" "C:\ahk\mouse.ahk"

taskkill /f /im remaps.exe >nul 2>&1
start "" /min "C:\ahk\remaps.exe"

REM ============================================================
REM  QoS (DSCP 46). Only helps if your router honors DSCP tags.
REM  Verify the real exe name in Task Manager (Deadlock = project8.exe)
REM ============================================================
powershell -NoProfile -Command "Remove-NetQosPolicy -Name 'DeadlockQoS' -Confirm:$false -ErrorAction SilentlyContinue; New-NetQosPolicy -Name 'DeadlockQoS' -AppPathNameMatchCondition 'project8.exe' -DSCPAction 46 | Out-Null" >nul 2>&1
powershell -NoProfile -Command "Remove-NetQosPolicy -Name 'LeagueGameQoS' -Confirm:$false -ErrorAction SilentlyContinue; New-NetQosPolicy -Name 'LeagueGameQoS' -AppPathNameMatchCondition 'League of Legends.exe' -DSCPAction 46 | Out-Null" >nul 2>&1
powershell -NoProfile -Command "Remove-NetQosPolicy -Name 'LeagueClientQoS' -Confirm:$false -ErrorAction SilentlyContinue; New-NetQosPolicy -Name 'LeagueClientQoS' -AppPathNameMatchCondition 'LeagueClientUx.exe' -DSCPAction 46 | Out-Null" >nul 2>&1

REM ============================================================
REM  Boot configuration (applies after reboot)
REM ============================================================
REM HPET: make sure the platform clock is not forced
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
REM  Process priority through the registry (High = 3)
REM ============================================================
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\project8.exe\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\League of Legends.exe\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul

REM ============================================================
REM  Windows Defender
REM ============================================================
if not "%DISABLE_DEFENDER%"=="1" goto skip_defender
echo Disabling Microsoft Defender policy and real-time protection...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v DisableAntiSpyware /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableRealtimeMonitoring /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableBehaviorMonitoring /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableOnAccessProtection /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableScanOnRealtimeEnable /t REG_DWORD /d 1 /f >nul
powershell -NoProfile -Command "Set-MpPreference -DisableRealtimeMonitoring $true" >nul 2>&1
:skip_defender

REM Safer alternative: stop Defender scanning the game files
if exist "%GAME_DIR%" powershell -NoProfile -Command "Add-MpPreference -ExclusionPath '%GAME_DIR%'" >nul 2>&1

REM ============================================================
REM  Services: stop for this session (not permanent)
REM ============================================================
echo Stopping non-essential services...
for %%S in (WSearch DoSvc Spooler bthserv WbioSrvc CDPSvc TabletInputService RetailDemo XboxGipSvc XblAuthManager XblGameSave XboxNetApiSvc Fax DiagTrack wuauserv) do sc stop %%S >nul 2>&1

REM Permanently disable indexing and telemetry service
sc config WSearch start= disabled >nul 2>&1
sc config DiagTrack start= disabled >nul 2>&1

if "%DISABLE_WUPDATE_PERMANENT%"=="1" sc config wuauserv start= disabled >nul 2>&1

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

REM UDP offloads (need a recent Windows build, errors are harmless)
netsh int udp set global uro=enabled >nul 2>&1
netsh int udp set global uso=enabled >nul 2>&1

REM Per-adapter: RSC off, power-saving features off.
REM Every cmdlet is silenced because names depend on the driver.
REM -NoRestart avoids a connection drop; changes apply after reboot.
powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { $n = $_.Name; Disable-NetAdapterRsc -Name $n -ErrorAction SilentlyContinue; foreach ($p in 'Energy-Efficient Ethernet','Green Ethernet','Power Saving Mode','Ultra Low Power Mode','Advanced EEE','Gigabit Lite') { Set-NetAdapterAdvancedProperty -Name $n -DisplayName $p -DisplayValue 'Disabled' -NoRestart -ErrorAction SilentlyContinue }; Set-NetAdapterPowerManagement -Name $n -SelectiveSuspend Disabled -NoRestart -ErrorAction SilentlyContinue }" >nul 2>&1

REM Stop Windows throttling network packets while multimedia apps run
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 4294967295 /f >nul

REM ============================================================
REM  Memory compression (needs the SysMain service to be startable,
REM  that was the cause of error 1058). Takes effect after reboot.
REM ============================================================
if not "%DISABLE_MEMCOMPRESSION%"=="1" goto skip_memcomp
sc config SysMain start= demand >nul 2>&1
net start SysMain >nul 2>&1
powershell -NoProfile -Command "Disable-MMAgent -MemoryCompression"
net stop SysMain >nul 2>&1
:skip_memcomp

REM ============================================================
REM  Visual effects and telemetry policy
REM ============================================================
reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SilentInstalledAppsEnabled /t REG_DWORD /d 0 /f >nul

REM ============================================================
REM  CPU scheduling and power
REM ============================================================
REM Foreground game gets bigger CPU slices
reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 38 /f >nul
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v DisableBoost /f >nul 2>&1

REM Unhide the core parking setting in Power Options
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533252-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583" /v Attribute /t REG_DWORD /d 0 /f >nul

REM Optional: Ultimate Performance plan (create it once, then activate)
REM powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61
REM powercfg -setactive e9a42b02-d5df-448d-aa00-03f14749eb61

REM Full CPU clocks, no core parking
powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN 100 >nul
powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100 >nul
powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMAXCORES 100 >nul

REM USB selective suspend off (USB mouse never sleeps)
powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 >nul

REM PCIe link power saving off
powercfg /setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ASPM 0 >nul

REM Apply the power settings
powercfg /setactive SCHEME_CURRENT >nul

echo.
echo Finished. Reboot once so bcdedit, memory compression and adapter settings apply.
REM pause
endlocal
