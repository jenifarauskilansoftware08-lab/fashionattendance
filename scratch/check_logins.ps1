$dllPath = 'd:\atten\AttendanceHRSoftware  main\bin\MySql.Data.dll'
Add-Type -Path $dllPath
$connString = 'server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;'
$conn = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)
$conn.Open()
$cmd = New-Object MySql.Data.MySqlClient.MySqlCommand('SELECT Username, PIN FROM AdminLogins', $conn)
$da = New-Object MySql.Data.MySqlClient.MySqlDataAdapter($cmd)
$dt = New-Object System.Data.DataTable
$null = $da.Fill($dt)
foreach ($r in $dt.Rows) {
    Write-Host ($r.Username + ' : ' + $r.PIN)
}
$conn.Close()
