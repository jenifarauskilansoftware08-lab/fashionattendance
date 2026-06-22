$basePath = "D:\Aniti\AttendanceHRSoftware"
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

    $query = "CREATE TABLE IF NOT EXISTS Employees (
        Id INT AUTO_INCREMENT PRIMARY KEY,
        -- Personal Info
        FullName VARCHAR(100),
        OfficialNumber VARCHAR(50),
        PersonalNumber VARCHAR(20),
        PersonalEmail VARCHAR(100),
        Gender VARCHAR(10),
        DateOfJoining DATE,
        MaritalStatus VARCHAR(20),
        DateOfBirth DATE,
        TemporaryAddress TEXT,
        PermanentAddress TEXT,
        ReferenceNumber VARCHAR(50),
        ContactPerson1 VARCHAR(100),
        ContactPerson2 VARCHAR(100),
        PhotoPath VARCHAR(255),
        IsVerified BOOLEAN DEFAULT FALSE,
        IsActive BOOLEAN DEFAULT TRUE,
        
        -- Employment
        Designation VARCHAR(100),
        Department VARCHAR(100),
        Branch VARCHAR(100),
        Shift VARCHAR(100),
        EmployeeType VARCHAR(50),
        ProbationMonths INT,
        InterviewedBy VARCHAR(100),
        AppointmentDetails TEXT,
        EmploymentID VARCHAR(50) UNIQUE,
        Rights VARCHAR(50),
        CreateID VARCHAR(50),
        PIN VARCHAR(10),
        
        -- Financial
        BaseSalary DECIMAL(18, 2),
        PerDay DECIMAL(18, 2),
        PerHour DECIMAL(18, 2),
        IsESIEligible BOOLEAN DEFAULT FALSE,
        IsPFEligible BOOLEAN DEFAULT FALSE,
        AccountHolderName VARCHAR(100),
        AccountType VARCHAR(50),
        BankName VARCHAR(100),
        AccountNumber VARCHAR(50),
        IFSCCode VARCHAR(20),
        PANNumber VARCHAR(20),
        
        CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;"

    $cmd = New-Object MySql.Data.MySqlClient.MySqlCommand($query, $conn)
    $cmd.ExecuteNonQuery()
    Write-Host "Employees table created/verified successfully."

}
catch {
    Write-Error "SQL Error: $($_.Exception.Message)"
}
finally {
    if ($conn.State -eq [System.Data.ConnectionState]::Open) {
        $conn.Close()
    }
}
