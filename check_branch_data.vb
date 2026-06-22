Imports System
Imports System.Data
Imports MySql.Data.MySqlClient

Module CheckBranchData
    Sub Main()
        Try
            Dim db As New SqlCn()
            db.connect()
            
            Console.WriteLine("--- Unique Branches in Employees ---")
            Dim dt As DataTable = db.GETDATA("SELECT DISTINCT Branch FROM Employees")
            For Each row As DataRow In dt.Rows
                Console.WriteLine("Branch: " & row("Branch").ToString())
            Next

            Console.WriteLine("--- Branches in BranchInfo ---")
            Dim dt2 As DataTable = db.GETDATA("SELECT BranchName FROM BranchInfo")
            For Each row As DataRow In dt2.Rows
                Console.WriteLine("BranchName: " & row("BranchName").ToString())
            Next
            
        Catch ex As Exception
            Console.WriteLine("Error: " & ex.Message)
        End Try
    End Sub
End Module
