$basePath = "D:\Aniti\AttendanceHRSoftware"
$dllPath = Join-Path $basePath "bin\MySql.Data.dll"
Add-Type -Path $dllPath

$connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;"
$conn = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)
$conn.Open()
Write-Host "Connected."

$queries = @(
    "ALTER TABLE Employees ADD COLUMN IF NOT EXISTS SerialNo INT NULL AFTER Id;",
    "ALTER TABLE Employees ADD COLUMN IF NOT EXISTS CreatedDate DATE NULL AFTER SerialNo;"
)

foreach ($q in $queries) {
    $cmd = New-Object MySql.Data.MySqlClient.MySqlCommand($q, $conn)
    $cmd.ExecuteNonQuery() | Out-Null
    Write-Host "Done: $q"
}

$conn.Close()
Write-Host "Migration complete."
