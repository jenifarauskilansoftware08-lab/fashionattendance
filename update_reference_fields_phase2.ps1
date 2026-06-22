$connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;"

try {
    Add-Type -Path "d:\Aniti\AttendanceHRSoftware\bin\MySql.Data.dll"
    $connection = New-Object MySql.Data.MySqlClient.MySqlConnection($connString)
    $connection.Open()

    $commands = @(
        "ALTER TABLE Employees ADD COLUMN IF NOT EXISTS SecondaryEmergencyPhone2 VARCHAR(20) AFTER SecondaryEmergencyPhone;"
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
    Write-Host "Migration (Phase 2) completed successfully."
} catch {
    Write-Error "Fatal Error: $($_.Exception.Message)"
}
