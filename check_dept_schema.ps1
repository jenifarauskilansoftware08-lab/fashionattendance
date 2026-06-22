$connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;"

try {
    Add-Type -Path "d:\Aniti\AttendanceHRSoftware\bin\MySql.Data.dll"
    $connection = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)
    $connection.Open()
    
    # Check tables related to department/designation
    $cmd = $connection.CreateCommand()
    $cmd.CommandText = "SHOW TABLES LIKE '%epartment%'"
    $reader = $cmd.ExecuteReader()
    Write-Host "=== Department-related tables ==="
    while ($reader.Read()) { Write-Host $reader[0] }
    $reader.Close()
    
    # Check DepartmentInfo columns
    $cmd2 = $connection.CreateCommand()
    $cmd2.CommandText = "DESCRIBE DepartmentInfo"
    try {
        $reader2 = $cmd2.ExecuteReader()
        Write-Host "`n=== DepartmentInfo columns ==="
        while ($reader2.Read()) { Write-Host "$($reader2['Field']) - $($reader2['Type'])" }
        $reader2.Close()
    } catch { Write-Host "DepartmentInfo table not found: $($_.Exception.Message)" }

    # Check sample data
    $cmd3 = $connection.CreateCommand()
    $cmd3.CommandText = "SELECT * FROM DepartmentInfo LIMIT 5"
    try {
        $reader3 = $cmd3.ExecuteReader()
        Write-Host "`n=== DepartmentInfo sample data ==="
        $first = $true
        while ($reader3.Read()) {
            if ($first) {
                $cols = @()
                for ($i = 0; $i -lt $reader3.FieldCount; $i++) { $cols += $reader3.GetName($i) }
                Write-Host ($cols -join " | ")
                $first = $false
            }
            $vals = @()
            for ($i = 0; $i -lt $reader3.FieldCount; $i++) { $vals += $reader3[$i] }
            Write-Host ($vals -join " | ")
        }
        $reader3.Close()
    } catch { Write-Host "Error reading DepartmentInfo: $($_.Exception.Message)" }

    $connection.Close()
} catch {
    Write-Error "Fatal Error: $($_.Exception.Message)"
}
