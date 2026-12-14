@echo off
setlocal

REM ============================================================
REM  startup.bat - Deadlock / low-latency tuning
REM  PC: Ryzen 5 4600G, GTX 1660, 8GB + 32GB RAM
REM  Relaunches itself as admin and registers a logon task for
REM  itself (highest privileges, no UAC prompt at login).
REM  Delete any other startup entry or task for this file.
REM  A reboot is needed for: bcdedit, memory compression,
REM  network adapter properties.
REM ============================================================

REM ---------------- USER SETTINGS ----------------
REM Folder of the game (used for the Defender exclusion)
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
REM  Run this script at every logon as admin (no UAC prompt)
REM ============================================================
schtasks /create /tn "GameTune" /tr "\"%~f0\" silent" /sc onlogon /rl highest /f >nul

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
REM  Helper programs
REM ============================================================
REM start "" "C:\ahk\mouse.ahk"

taskkill /f /im remaps.exe >nul 2>&1
start "" /min "C:\ahk\remaps.exe"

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
REM  Windows Defender
REM ============================================================
if "%DISABLE_DEFENDER%"=="1" goto defender_off

REM Defender stays on: remove any "off" policy from earlier runs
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

REM Don't wait for a keypress when started by the logon task
if /i not "%~1"=="silent" pause
endlocal
