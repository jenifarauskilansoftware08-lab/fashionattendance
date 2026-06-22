
Add-Type -Path "D:\aniti\AttendanceHRSoftware\bin\MySql.Data.dll"
$connStr = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4"
$conn = New-Object MySql.Data.MySqlClient.MySqlConnection($connStr)
try {
    $conn.Open()
    $cmd = $conn.CreateCommand()
    $cmd.CommandText = "SELECT * FROM BranchShifts LIMIT 10"
    $adapter = New-Object MySql.Data.MySqlClient.MySqlDataAdapter($cmd)
    $dt = New-Object System.Data.DataTable
    $adapter.Fill($dt) | Out-Null
    $dt | Format-Table -AutoSize
} finally {
    $conn.Close()
}
