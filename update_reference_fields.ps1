$connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;"

try {
    Add-Type -Path "d:\Aniti\AttendanceHRSoftware\bin\MySql.Data.dll"
    $connection = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)
    $connection.Open()

    $commands = @(
        "ALTER TABLE Employees ADD COLUMN IF NOT EXISTS ReferenceID VARCHAR(50) AFTER PermanentAddress;",
        "ALTER TABLE Employees ADD COLUMN IF NOT EXISTS PrimaryEmergencyName VARCHAR(100) AFTER ReferenceID;",
        "ALTER TABLE Employees ADD COLUMN IF NOT EXISTS PrimaryEmergencyPhone VARCHAR(20) AFTER PrimaryEmergencyName;",
        "ALTER TABLE Employees ADD COLUMN IF NOT EXISTS SecondaryEmergencyName VARCHAR(100) AFTER PrimaryEmergencyPhone;",
        "ALTER TABLE Employees ADD COLUMN IF NOT EXISTS SecondaryEmergencyPhone VARCHAR(20) AFTER SecondaryEmergencyName;",
        "ALTER TABLE Employees ADD COLUMN IF NOT EXISTS SecondaryRelationship VARCHAR(50) AFTER SecondaryEmergencyPhone;"
    )

    foreach ($cmdText in $commands) {
        $command = $connection.CreateCommand()
        $command.CommandText = $cmdText
        try {
            $command.ExecuteNonQuery() | Out-Null
            Write-Host "Executed: $cmdText"
        } catch {
            Write-Host "Skipped or Error: $cmdText - $($_.Exception.Message)"
        }
    }

    $connection.Close()
    Write-Host "Migration completed successfully."
} catch {
    Write-Error "Fatal Error: $($_.Exception.Message)"
}
