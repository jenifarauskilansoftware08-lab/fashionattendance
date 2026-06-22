Imports System
Imports System.Data
Imports MySql.Data.MySqlClient

Module CheckData
    Sub Main()
        Try
            Dim db As New SqlCn()
            db.connect()
            
            Console.WriteLine("--- Branch Statistics ---")
            Dim dtBranch As DataTable = db.GETDATA("SELECT Branch, COUNT(*) as Count FROM Employees WHERE IsActive = 1 GROUP BY Branch ORDER BY Count DESC")
            For Each row As DataRow In dtBranch.Rows
                Console.WriteLine($"{row("Branch")}: {row("Count")}")
            Next
            
            Console.WriteLine("--- Total Stats ---")
            Dim dtTotal As DataTable = db.GETDATA("SELECT IsActive, COUNT(*) as Count FROM Employees GROUP BY IsActive")
            For Each row As DataRow In dtTotal.Rows
                Console.WriteLine($"IsActive {row("IsActive")}: {row("Count")}")
            Next
            
        Catch ex As Exception
            Console.WriteLine("Error: " & ex.Message)
        End Try
    End Sub
End Module
