$dllPath = "d:\git\AttendanceHRSoftware  main\bin\AttendanceHRSoftware.dll"
try {
    Add-Type -Path $dllPath
    Write-Host "Successfully loaded $dllPath"
}
catch {
    Write-Error $_.Exception.Message
}
