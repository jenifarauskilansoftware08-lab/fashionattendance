Add-Type -Path "bin\MySql.Data.dll"
$connStr = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;"
$conn = New-Object MySql.Data.MySqlClient.MySqlConnection($connStr)
$conn.Open()
$cmd = $conn.CreateCommand()
$cmd.CommandText = "SELECT * FROM BranchInfo"
$r = $cmd.ExecuteReader()
while($r.Read()) {
    Write-Host "$($r['BranchId']) - $($r['BranchName'])"
}
$r.Close()
$conn.Close()
