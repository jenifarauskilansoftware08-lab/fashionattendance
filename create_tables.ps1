
$basePath = "D:\Soft_Department\FASHION_DOT\R&D\AttendanceHRSoftware"
$dllPath = Join-Path $basePath "bin\MySql.Data.dll"

if (-not (Test-Path $dllPath)) {
    Write-Error "DLL not found at $dllPath"
    exit 1
}

try {
    Add-Type -Path $dllPath
    Write-Host "Loaded MySql.Data.dll"
}
catch {
    Write-Error "Failed to load DLL: $($_.Exception.Message)"
    exit 1
}

$connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;"
$conn = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)

try {
    $conn.Open()
    Write-Host "Connected to database."

    $queries = @(
        "CREATE TABLE IF NOT EXISTS OfficialStaff (
            EmpId VARCHAR(50) PRIMARY KEY,
            Name VARCHAR(100),
            UserRole VARCHAR(100),
            AvatarUrl VARCHAR(255)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;",

        "CREATE TABLE IF NOT EXISTS MobileRegistry (
            AssetId INT AUTO_INCREMENT PRIMARY KEY,
            RecordId VARCHAR(50),
            EmployeeName VARCHAR(100),
            EmployeeId VARCHAR(50),
            AvatarUrl VARCHAR(255),
            UserRole VARCHAR(100),
            HandsetInfo VARCHAR(255),
            DateIssued DATE,
            SearchString TEXT
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;",

        "CREATE TABLE IF NOT EXISTS SystemRegistry (
            AssetId INT AUTO_INCREMENT PRIMARY KEY,
            EmployeeName VARCHAR(100),
            EmployeeId VARCHAR(50),
            AvatarUrl VARCHAR(255),
            UserRole VARCHAR(100),
            Brand VARCHAR(100),
            Model VARCHAR(100),
            HardwareType VARCHAR(50),
            Addons TEXT,
            DateIssued DATE,
            SearchString TEXT
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;",

        "CREATE TABLE IF NOT EXISTS InventoryRegistry (
            InventoryId INT AUTO_INCREMENT PRIMARY KEY,
            AssetNumber VARCHAR(50),
            Status VARCHAR(50),
            CurrentUser VARCHAR(100),
            UserRole VARCHAR(100),
            HistoryEmployee VARCHAR(100),
            HistoryAssignedDate DATE,
            HistorySurrenderedDate DATE,
            HistoryStatus VARCHAR(50),
            SearchString TEXT
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;"
    )

    foreach ($query in $queries) {
        $cmd = New-Object MySql.Data.MySqlClient.MySqlCommand($query, $conn)
        $cmd.ExecuteNonQuery()
        Write-Host "Table created/verified."
    }

    # Seed OfficialStaff if empty
    $checkCmd = New-Object MySql.Data.MySqlClient.MySqlCommand("SELECT COUNT(*) FROM OfficialStaff", $conn)
    $count = $checkCmd.ExecuteScalar()

    if ($count -eq 0) {
        $seedStaff = @(
            "INSERT INTO OfficialStaff (EmpId, Name, UserRole, AvatarUrl) VALUES 
            ('EMP-1', 'John Doe', 'ADMIN', 'https://ui-avatars.com/api/?name=John+Doe&background=random'),
            ('EMP-3', 'Jane Smith', 'UI/UX DESIGNER', 'https://ui-avatars.com/api/?name=Jane+Smith&background=random'),
            ('EMP-5', 'Mary Johnson', 'PROJECT MANAGER', 'https://ui-avatars.com/api/?name=Mary+Johnson&background=random'),
            ('EMP-4', 'Peter Jones', 'BACKEND DEVELOPER', 'https://ui-avatars.com/api/?name=Peter+Jones&background=random'),
            ('EMP-7', 'Sarah Connor', 'FRONTEND DEVELOPER', 'https://ui-avatars.com/api/?name=Sarah+Connor&background=random')"
        )
        foreach ($seed in $seedStaff) {
            $cmd = New-Object MySql.Data.MySqlClient.MySqlCommand($seed, $conn)
            $cmd.ExecuteNonQuery()
            Write-Host "Seeded OfficialStaff."
        }
    }

    Write-Host "DB Setup complete."

}
catch {
    Write-Error "SQL Error: $($_.Exception.Message)"
}
finally {
    if ($conn.State -eq [System.Data.ConnectionState]::Open) {
        $conn.Close()
    }
}
