# Run this script as Administrator to fix the 0x800711C7 error permanently.

Write-Host "Setting Smart App Control to OFF..." -ForegroundColor Cyan
try {
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy" -Name "VerifiedAndReputablePolicyState" -Value 0 -ErrorAction Stop
    Write-Host "Successfully disabled Smart App Control in registry." -ForegroundColor Green
}
catch {
    Write-Host "Failed to disable SAC via registry. Please do it manually in Windows Security settings." -ForegroundColor Red
}

Write-Host "Adding project folder to Windows Defender Exclusions..." -ForegroundColor Cyan
try {
    Add-MpPreference -ExclusionPath "D:\git\AttendanceHRSoftware  main" -ErrorAction Stop
    Write-Host "Successfully added exclusion." -ForegroundColor Green
}
catch {
    Write-Host "Failed to add exclusion. Please run as Administrator." -ForegroundColor Red
}

Write-Host "Unblocking all files in the project..." -ForegroundColor Cyan
Get-ChildItem -Path "D:\git\AttendanceHRSoftware  main" -Recurse | Unblock-File
Write-Host "Done!" -ForegroundColor Green

Write-Host "`nPlease restart your computer for these changes to take effect." -ForegroundColor Yellow
