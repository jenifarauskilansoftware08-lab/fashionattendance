$basePath = "D:\aniti\AttendanceHRSoftware"
$dllPath = Join-Path $basePath "bin\MySql.Data.dll"

Add-Type -Path $dllPath
$connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;"
$conn = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)
$conn.Open()

$query = @"
CREATE TABLE IF NOT EXISTS BranchInfo (
    BranchId INT AUTO_INCREMENT PRIMARY KEY,
    BranchName VARCHAR(255),
    AddressLine VARCHAR(255),
    State VARCHAR(100),
    City VARCHAR(100),
    Pincode VARCHAR(20)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS BranchShifts (
    ShiftId INT AUTO_INCREMENT PRIMARY KEY,
    BranchId INT,
    ShiftName VARCHAR(50),
    InTime VARCHAR(20),
    OutTime VARCHAR(20),
    FOREIGN KEY(BranchId) REFERENCES BranchInfo(BranchId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
"@

$cmd = New-Object MySql.Data.MySqlClient.MySqlCommand($query, $conn)
$cmd.ExecuteNonQuery()
$conn.Close()
Write-Host "Created branch tables"
