Imports System
Imports System.Data
Imports MySql.Data.MySqlClient

Public Class DBTester
    Public Shared Sub Main()
        Try
            Dim connString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;"
            Using conn As New MySqlConnection(connString)
                conn.Open()
                Console.WriteLine("Connected successfully.")
                
                Dim dt = conn.GetSchema("Tables")
                Console.WriteLine("Tables in database:")
                For Each row As DataRow In dt.Rows
                    Console.WriteLine("- " & row("TABLE_NAME").ToString())
                Next
            End Using
        Catch ex As Exception
            Console.WriteLine("Error: " & ex.Message)
        End Try
    End Sub
End Class
