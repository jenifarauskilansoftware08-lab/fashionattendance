$basePath = "D:\aniti\AttendanceHRSoftware"
$dllPath = Join-Path $basePath "bin\MySql.Data.dll"
Add-Type -Path $dllPath
$connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;"
$conn = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)
$conn.Open()

$tables = @("BranchInfo", "BranchShifts")
foreach ($table in $tables) {
    Write-Host "Columns for $table :"
    $query = "DESCRIBE $table"
    $cmd = New-Object MySql.Data.MySqlClient.MySqlCommand($query, $conn)
    $reader = $cmd.ExecuteReader()
    while ($reader.Read()) {
        Write-Host ($reader["Field"].ToString() + " - " + $reader["Type"].ToString())
    }
    $reader.Close()
    Write-Host ""
}

$conn.Close()
