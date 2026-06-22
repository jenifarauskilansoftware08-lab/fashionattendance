Imports System
Imports System.Data
Imports MySql.Data.MySqlClient

Module CheckBranches
    Sub Main()
        Try
            Dim db As New SqlCn()
            db.connect()
            
            Console.WriteLine("--- Branches ---")
            Dim dtBranch As DataTable = db.GETDATA("SELECT BranchId, BranchName FROM BranchInfo")
            For Each row As DataRow In dtBranch.Rows
                Console.WriteLine($"ID: {row("BranchId")}, Name: {row("BranchName")}")
                
                Dim dtShifts As DataTable = db.GETDATA($"SELECT ShiftName, InTime, OutTime FROM BranchShifts WHERE BranchId = {row("BranchId")}")
                For Each sRow As DataRow In dtShifts.Rows
                    Console.WriteLine($"  - Shift: {sRow("ShiftName")} ({sRow("InTime")} - {sRow("OutTime")})")
                Next
            Next
            
        Catch ex As Exception
            Console.WriteLine("Error: " & ex.Message)
        End Try
    End Sub
End Module
