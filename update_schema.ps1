$basePath = "D:\aniti\AttendanceHRSoftware"
$dllPath = Join-Path $basePath "bin\MySql.Data.dll"
Add-Type -Path $dllPath
$connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;"
$conn = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)
$conn.Open()

$queries = @(
    "ALTER TABLE BranchInfo ADD COLUMN IF NOT EXISTS BranchManager VARCHAR(255)",
    "ALTER TABLE BranchInfo ADD COLUMN IF NOT EXISTS BankName VARCHAR(255)",
    "ALTER TABLE BranchInfo ADD COLUMN IF NOT EXISTS AccountNo VARCHAR(100)",
    "ALTER TABLE BranchInfo ADD COLUMN IF NOT EXISTS IfscCode VARCHAR(100)",
    "ALTER TABLE BranchInfo ADD COLUMN IF NOT EXISTS MonthlyRent VARCHAR(100)"
)

foreach ($q in $queries) {
    try {
        $cmd = New-Object MySql.Data.MySqlClient.MySqlCommand($q, $conn)
        $cmd.ExecuteNonQuery()
        Write-Host "Executed: $q"
    } catch {
        Write-Host "Failed: $q - $($_.Exception.Message)"
    }
}

$conn.Close()
