

Imports MySql.Data.MySqlClient




Public Class SqlCn
    'Public conn As OleDbConnection
    'Public cmd As OleDbCommand
    'Public ad As OleDbDataAdapter
    Public conn As New MySqlConnection
    Public cmd As New MySqlCommand
    Public sqlCommand1, sqlCommand2, sqlCommand3 As New MySqlCommand
    Public ad As MySqlDataAdapter
    Dim dt As DataTable

    Public Sub New()
        InitializeConnection()
    End Sub

    Private Sub InitializeConnection()
        ' Sets the connection string without opening/closing the connection
        conn.ConnectionString = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;"
    End Sub

#Region "establish connection"
    Public Sub connect()

        Try
            ' First attempt to open the connection
            '    conn = New MySqlConnection("server=sg2plzcpnl489582.prod.sin2.secureserver.net;database=Lic_Reg;uid=fashiondot;pwd=Yi[1Lab~dE,X") ' 1
            ' conn = New MySqlConnection("server=sg2plmcpnl504077.prod.sin2.secureserver.net;database=Lic_Reg;uid=fashiondot;pwd=Yi[1Lab~dE,X") ' 2

            'conn = New MySqlConnection("server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Lic_Reg;uid=fashiondot;pwd=Yi[1Lab~dE,X;Charset=utf8mb4") ' Final  NEW
            '       conn = New MySqlConnection("Database=Mini_Tailoring;Data Source=148.66.156.163;PORT=3306;" &
            '"User Id=Mini_Tailor;Password=0km440!xN")
            conn = New MySqlConnection("server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;")
            conn.Open()
            conn.Close()
        Catch ex1 As Exception
            Try
                ' Second attempt to open the connection
                '    conn = New MySqlConnection("server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Lic_Reg;uid=fashiondot;pwd=Yi[1Lab~dE,X")
                '    conn = New MySqlConnection("server=sg2plmcpnl504077.prod.sin2.secureserver.net;database=Lic_Reg;uid=fashiondot;pwd=Yi[1Lab~dE,X") ' OLD
                conn.Open()
                conn.Close()
            Catch ex2 As Exception
                ' Display error message
                ' MsgBox("ERROR CODE MA-100" & ex2.Message, "ALERT TO USER") ', MsgBox.Ok, MessageBoxIcon.Warning)
                HttpContext.Current.Response.Write("<script>alert('ERROR CODE MA-100');</script>")
                ' HttpContext.Current.Response.Write("<script>alert('ERROR CODE MA-100" & ex2.Message & "');</script>")
            End Try
        End Try


        '' conn = New OleDbConnection("Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" & clink & "\tail_Lc.accdb")
        'Try
        '    ' conn = New OleDbConnection("Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" & clink)
        '    'conn = New OleDbConnection("Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" & FirstName1)
        '    conn = New MySqlConnection("Database=Lic_Reg;Data Source=184.168.113.29;PORT=3306;;" _
        '    & "User Id=fashiondot;Password=Yi[1Lab~dE,X")
        '    'conn = New OleDbConnection("Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" & first3Chars & "FDTT\soft\Database_B_C\tail1.accdb;Persist Security Info=True")
        '    '  MsgBox("Connected")
        '    conn.Open()
        '    conn.Close()

        'Catch E1 As Exception
        '    '  MessageBox.Show("ERROR CODE DB-G-103", "ALERT TO USER", MessageBoxButtons.OK, MessageBoxIcon.Warning)
        '    MessageBox.Show("ERROR CODE DB0-100", "ALERT TO USER", MessageBoxButtons.OK, MessageBoxIcon.Warning)
        '    'MsgBox(E1.Message())
        '    conn.Close()
        'End Try




    End Sub
#End Region
#Region "insert_delete_update"
    Public Sub idu(ByVal query As String)
        Try
            If conn.State <> ConnectionState.Open Then conn.Open()
            cmd = New MySqlCommand(query, conn)
            cmd.ExecuteNonQuery()
        Catch E1 As Exception
            Throw E1
        Finally
            If conn.State = ConnectionState.Open Then conn.Close()
        End Try
    End Sub
    Public Function idur(ByVal query As String) As Integer
        Dim rowsAffected As Integer = 0
        Try
            If conn.State <> ConnectionState.Open Then conn.Open()
            cmd = New MySqlCommand(query, conn)
            rowsAffected = cmd.ExecuteNonQuery()
        Catch E1 As Exception
            Throw E1
        Finally
            If conn.State = ConnectionState.Open Then conn.Close()
        End Try
        Return rowsAffected
    End Function
    Public Sub idup(ByVal query As String, ByVal parameters As List(Of MySqlParameter))
        Try
            If conn.State <> ConnectionState.Open Then conn.Open()
            Using cmd As New MySqlCommand(query, conn)
                If parameters IsNot Nothing Then
                    For Each param In parameters
                        cmd.Parameters.Add(param)
                    Next
                End If
                cmd.ExecuteNonQuery()
            End Using
        Catch ex As Exception
            Throw ex
        Finally
            If conn.State = ConnectionState.Open Then conn.Close()
        End Try
    End Sub
    Public Function InsertAndReturnId(query As String, parameters As List(Of MySqlParameter)) As Integer
        Dim insertedId As Integer = 0
        Try
            If conn.State <> ConnectionState.Open Then conn.Open()
            Using cmd As New MySqlCommand(query, conn)
                cmd.Parameters.AddRange(parameters.ToArray())
                insertedId = Convert.ToInt32(cmd.ExecuteScalar())
            End Using
        Catch ex As Exception
            Throw ex
        Finally
            If conn.State = ConnectionState.Open Then conn.Close()
        End Try
        Return insertedId
    End Function
    Public Function nscalar(ByVal query As String, ByVal parameters As List(Of MySqlParameter)) As Object
        Dim result As Object = Nothing
        Try
            If conn.State <> ConnectionState.Open Then conn.Open()
            Using cmd As New MySqlCommand(query, conn)
                If parameters IsNot Nothing Then
                    cmd.Parameters.AddRange(parameters.ToArray())
                End If
                result = cmd.ExecuteScalar()
            End Using
        Catch ex As Exception
            Throw ex
        Finally
            If conn.State = ConnectionState.Open Then conn.Close()
        End Try
        Return result
    End Function
#End Region
    Public Function GETDATA(ByVal QUERY As String) As DataTable
        Try
            If conn.State <> ConnectionState.Open Then conn.Open()
            ad = New MySqlDataAdapter(QUERY, conn)
            dt = New DataTable()
            ad.Fill(dt)
        Catch E1 As Exception
            Throw E1
        Finally
            If conn.State = ConnectionState.Open Then conn.Close()
        End Try
        Return dt
    End Function
    Public Function GETDATAP(ByVal QUERY As String, Optional ByVal parameters As List(Of MySqlParameter) = Nothing) As DataTable
        Dim dt As New DataTable()
        Try
            If conn.State <> ConnectionState.Open Then conn.Open()
            Using cmd As New MySqlCommand(QUERY, conn)
                If parameters IsNot Nothing Then
                    For Each param As MySqlParameter In parameters
                        cmd.Parameters.Add(param)
                    Next
                End If
                Using ad As New MySqlDataAdapter(cmd)
                    ad.Fill(dt)
                End Using
            End Using
        Catch ex As Exception
            Throw ex
        Finally
            If conn.State = ConnectionState.Open Then conn.Close()
        End Try
        Return dt
    End Function
    Public Function scalar(ByVal query As String) As Object
        Dim result As Object = Nothing
        Try
            If conn.State <> ConnectionState.Open Then conn.Open()
            cmd = New MySqlCommand(query, conn)
            result = cmd.ExecuteScalar()
        Catch ex As Exception
            Throw ex
        Finally
            If conn.State = ConnectionState.Open Then conn.Close()
        End Try
        Return result
    End Function
    Public Function scalarp(ByVal query As String, Optional ByVal parameters As List(Of MySqlParameter) = Nothing) As Object
        Dim result As Object = Nothing
        Try
            If conn Is Nothing Then connect()
            If conn.State <> ConnectionState.Open Then conn.Open()
            cmd = New MySqlCommand(query, conn)
            If parameters IsNot Nothing Then
                cmd.Parameters.AddRange(parameters.ToArray())
            End If
            result = cmd.ExecuteScalar()
        Catch ex As Exception
            Throw ex
        Finally
            If conn IsNot Nothing AndAlso conn.State = ConnectionState.Open Then
                conn.Close()
            End If
        End Try
        Return result
    End Function


End Class

