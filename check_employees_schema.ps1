$basePath = "D:\Aniti\AttendanceHRSoftware"
$dllPath = Join-Path $basePath "bin\MySql.Data.dll"
Add-Type -Path $dllPath
$connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;"
$conn = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)
try {
    $conn.Open()
    $dt = $conn.GetSchema("Columns", @($null, "Attendance", "Employees"))
    foreach ($row in $dt.Rows) {
        Write-Host "$($row.COLUMN_NAME) - $($row.DATA_TYPE)"
    }
}
catch {
    Write-Error $_.Exception.Message
}
finally {
    $conn.Close()
}
