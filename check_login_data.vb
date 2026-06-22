Imports System
Imports System.Data
Imports MySql.Data.MySqlClient

Module CheckEmployee
    Sub Main()
        Try
            Dim db As New SqlCn()
            db.connect()
            
            Console.WriteLine("--- Checking Employee: diwakar@123 ---")
            Dim dtProject As DataTable = db.GETDATA("SELECT FullName, CreateID, PIN, IsActive FROM Employees WHERE CreateID = 'diwakar@123'")
            
            If dtProject.Rows.Count > 0 Then
                Dim row As DataRow = dtProject.Rows(0)
                Console.WriteLine("Found: " & row("FullName").ToString())
                Console.WriteLine("CreateID: " & row("CreateID").ToString())
                Console.WriteLine("PIN: " & row("PIN").ToString())
                Console.WriteLine("IsActive: " & row("IsActive").ToString())
            Else
                Console.WriteLine("Employee 'diwakar@123' NOT found in database.")
                
                Console.WriteLine("" & vbCrLf & "--- All Active Employees with CreateIDs ---")
                Dim dtAll As DataTable = db.GETDATA("SELECT FullName, CreateID, PIN FROM Employees WHERE CreateID IS NOT NULL AND CreateID <> ''")
                If dtAll IsNot Nothing Then
                    For Each r As DataRow In dtAll.Rows
                        Console.WriteLine(r("FullName").ToString() & " | ID: " & r("CreateID").ToString() & " | PIN: " & r("PIN").ToString())
                    Next
                End If
            End If
            
        Catch ex As Exception
            Console.WriteLine("Error: " & ex.Message)
        End Try
    End Sub
End Module
