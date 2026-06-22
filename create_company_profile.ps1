$basePath = "D:\aniti\AttendanceHRSoftware"
$dllPath = Join-Path $basePath "bin\MySql.Data.dll"
Add-Type -Path $dllPath
$connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;"
$conn = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)
$conn.Open()

$query = "CREATE TABLE IF NOT EXISTS CompanyProfile (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    CompanyName VARCHAR(255),
    AddressLine1 VARCHAR(255),
    AddressLine2 VARCHAR(255),
    PhoneNumber VARCHAR(50),
    EmailID VARCHAR(100),
    GstNo VARCHAR(50),
    CinNo VARCHAR(50),
    LogoPath VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;"

try {
    $cmd = New-Object MySql.Data.MySqlClient.MySqlCommand($query, $conn)
    $cmd.ExecuteNonQuery()
    Write-Host "Table CompanyProfile created/verified."
    
    # Check if a row exists, if not insert one empty row
    $checkCmd = New-Object MySql.Data.MySqlClient.MySqlCommand("SELECT COUNT(*) FROM CompanyProfile", $conn)
    $count = $checkCmd.ExecuteScalar()
    if ($count -eq 0) {
        $insertCmd = New-Object MySql.Data.MySqlClient.MySqlCommand("INSERT INTO CompanyProfile (CompanyName) VALUES ('Fashion Dot')", $conn)
        $insertCmd.ExecuteNonQuery()
        Write-Host "Inserted initial record."
    }
} catch {
    Write-Host "Error: $($_.Exception.Message)"
}

$conn.Close()
