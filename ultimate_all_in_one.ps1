Write-Host "=== ULTIMATE GAMING WINDOWS SETUP ==="

# -----------------------------
# ADMIN CHECK
# -----------------------------

if (-not ([Security.Principal.WindowsPrincipal] `
[Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(`
[Security.Principal.WindowsBuiltInRole] "Administrator")) {

    Write-Host "Script muss als Administrator gestartet werden."
    Pause
    exit
}

# -----------------------------
# RESTORE POINT
# -----------------------------

Write-Host "Restore Point erstellen..."
Checkpoint-Computer -Description "BeforeGamingSetup" -RestorePointType "MODIFY_SETTINGS"

# -----------------------------
# CHRIS TITUS WINUTIL
# -----------------------------

Write-Host "Starte Chris Titus WinUtil..."

try {
    irm https://christitus.com/win | iex
} catch {
    Write-Host "WinUtil konnte nicht geladen werden."
}

# -----------------------------
# GAMING REGISTRY TWEAKS
# -----------------------------

Write-Host "Gaming Registry Tweaks..."

# Scheduler
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d ffffffff /f
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 0 /f

# GPU scheduling
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 2 /f

# Disable Game DVR
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f

# Mouse acceleration off
reg add "HKCU\Control Panel\Mouse" /v MouseSpeed /t REG_SZ /d 0 /f
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold1 /t REG_SZ /d 0 /f
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold2 /t REG_SZ /d 0 /f

# -----------------------------
# SERVICES DISABLE
# -----------------------------

Write-Host "Stoppe unnötige Services..."

$services = @(
"DiagTrack",
"SysMain",
"WSearch",
"MapsBroker",
"Fax",
"RetailDemo",
"XblAuthManager",
"XblGameSave",
"XboxNetApiSvc"
)

foreach ($svc in $services) {

    Stop-Service $svc -ErrorAction SilentlyContinue
    Set-Service $svc -StartupType Disabled -ErrorAction SilentlyContinue

}

# -----------------------------
# ULTIMATE POWER PLAN
# -----------------------------

Write-Host "Ultimate Power Plan..."

powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61
powercfg -setactive SCHEME_MIN

# -----------------------------
# PROGRAM INSTALL
# -----------------------------

Write-Host "Installiere Programme..."

winget install Discord.Discord -e --silent
winget install Spotify.Spotify -e --silent
winget install Valve.Steam -e --silent
winget install Brave.Brave -e --silent
winget install Mozilla.Firefox -e --silent
winget install Google.Chrome -e --silent

# -----------------------------
# BOOST SCRIPT ERSTELLEN
# -----------------------------

Write-Host "Erstelle Boost Script..."

$boost = @"

# GAMING BOOST

Stop-Service DiagTrack -Force
Stop-Service SysMain -Force
Stop-Service WSearch -Force

reg add HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile /v NetworkThrottlingIndex /t REG_DWORD /d ffffffff /f
reg add HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile /v SystemResponsiveness /t REG_DWORD /d 0 /f

powercfg -setactive SCHEME_MIN

"@

$boost | Out-File C:\gaming_boost.ps1

# -----------------------------
# AUTOSTART
# -----------------------------

$startup = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup"

Set-Content "$startup\gaming_boost.cmd" "powershell -ExecutionPolicy Bypass -File C:\gaming_boost.ps1"

# -----------------------------
# CLEANUP
# -----------------------------

Write-Host "Cleanup..."

Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "=== SETUP FERTIG ==="
Pause