$basePath = "d:\654\AttendanceHRSoftware"
$dllPath = Join-Path $basePath "bin\MySql.Data.dll"
Add-Type -Path $dllPath
$connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;"
$conn = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)
try {
    $conn.Open()
    $cmd = New-Object MySql.Data.MySqlClient.MySqlCommand("SELECT * FROM Employees WHERE CreateID = 'admin'", $conn)
    $reader = $cmd.ExecuteReader()
    if ($reader.Read()) {
        for ($i = 0; $i -lt $reader.FieldCount; $i++) {
            Write-Host "$($reader.GetName($i)): $($reader.GetValue($i))"
        }
    } else {
        Write-Host "No admin user found in Employees table."
    }
}
catch {
    Write-Error $_.Exception.Message
}
finally {
    $conn.Close()
}
