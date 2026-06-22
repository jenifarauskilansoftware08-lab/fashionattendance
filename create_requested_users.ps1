$basePath = "D:\git\AttendanceHRSoftware"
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

$users = @(
    @{ CreateID = "Divya28k"; FullName = "Divya Administrator"; PIN = "1234" },
    @{ CreateID = "Gopal28k"; FullName = "Gopal Administrator"; PIN = "1234" },
    @{ CreateID = "Rajafdyl"; FullName = "Rajafdyl Administrator"; PIN = "1234" },
    @{ CreateID = "manager"; FullName = "Manager Administrator"; PIN = "1234" }
)

try {
    $conn.Open()
    Write-Host "Connected to database."

    foreach ($user in $users) {
        $createID = $user.CreateID
        $fullName = $user.FullName
        $pin = $user.PIN

        # Check if user already exists
        $checkQuery = "SELECT COUNT(*) FROM Employees WHERE CreateID = '$createID'"
        $checkCmd = New-Object MySql.Data.MySqlClient.MySqlCommand($checkQuery, $conn)
        $count = $checkCmd.ExecuteScalar()

        if ($count -eq 0) {
            $insertQuery = "INSERT INTO Employees (CreateID, FullName, PIN, IsActive, Designation, Department, Branch) 
                            VALUES ('$createID', '$fullName', '$pin', 1, 'Administrator', 'Management', 'Head Office')"
            $insertCmd = New-Object MySql.Data.MySqlClient.MySqlCommand($insertQuery, $conn)
            $insertCmd.ExecuteNonQuery()
            Write-Host "Created user: $createID"
        } else {
            # Update PIN just in case
            $updateQuery = "UPDATE Employees SET PIN = '$pin', IsActive = 1 WHERE CreateID = '$createID'"
            $updateCmd = New-Object MySql.Data.MySqlClient.MySqlCommand($updateQuery, $conn)
            $updateCmd.ExecuteNonQuery()
            Write-Host "Updated user PIN: $createID"
        }
    }

}
catch {
    Write-Error "SQL Error: $($_.Exception.Message)"
}
finally {
    if ($conn.State -eq [System.Data.ConnectionState]::Open) {
        $conn.Close()
    }
}
