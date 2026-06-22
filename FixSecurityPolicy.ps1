# Run this script as Administrator to fix the 0x800711C7 error.

$projectPath = "D:\git\AttendanceHRSoftware  main"
$tempPath = Join-Path $projectPath "TempFiles"

if (-not (Test-Path $tempPath)) {
    New-Item -Path $tempPath -ItemType Directory -Force
}

Write-Host "1. Adding project folder to Windows Defender Exclusions..." -ForegroundColor Cyan
try {
    Add-MpPreference -ExclusionPath $projectPath -ErrorAction Stop
    Write-Host "   - Successfully added exclusion for $projectPath" -ForegroundColor Green
}
catch {
    Write-Host "   - [WARNING] Failed to add Defender exclusion. Ensure you are running as Administrator." -ForegroundColor Red
}

Write-Host "`n2. Attempting to disable Smart App Control (SAC) via Registry..." -ForegroundColor Cyan
try {
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy" -Name "VerifiedAndReputablePolicyState" -Value 0 -ErrorAction Stop
    Write-Host "   - Successfully set VerifiedAndReputablePolicyState to 0 (Off/Evaluation Bypass)." -ForegroundColor Green
}
catch {
    Write-Host "   - [ERROR] Failed to modify registry. Check Administrator permissions." -ForegroundColor Red
    Write-Host "     If this fails, manually disable 'Smart App Control' in Windows Security settings." -ForegroundColor Yellow
}

Write-Host "`n3. Unblocking all files in the project folder..." -ForegroundColor Cyan
Get-ChildItem -Path $projectPath -Recurse | Unblock-File
Write-Host "   - Done unblocking." -ForegroundColor Green

Write-Host "`n4. Clearing legacy ASP.NET temp files to avoid stale blocks..." -ForegroundColor Cyan
$legacyTemp = "D:\Temp\AspNetWeb"
if (Test-Path $legacyTemp) {
    try {
        Remove-Item -Path "$legacyTemp\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "   - Cleared $legacyTemp" -ForegroundColor Green
    }
    catch {
        Write-Host "   - Could not clear $legacyTemp (files might be in use)." -ForegroundColor Yellow
    }
}

Write-Host "`n5. Restarting IIS Express to apply changes..." -ForegroundColor Cyan
Stop-Process -Name iisexpress -ErrorAction SilentlyContinue
Write-Host "   - IIS Express stopped. It will restart when you run the project in Visual Studio." -ForegroundColor Green

Write-Host "`nFIX COMPLETE." -ForegroundColor Green
Write-Host "Please restart your browser or Visual Studio if the error persists." -ForegroundColor Yellow
