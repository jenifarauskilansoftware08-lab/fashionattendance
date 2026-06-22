<%@ Page Language=""VB"" %>
<%@ Import Namespace=""System.Data"" %>
<%@ Import Namespace=""MySql.Data.MySqlClient"" %>
<script runat=""server"">
    Protected Sub Page_Load(sender As Object, e As EventArgs)
        Dim connStr = ""server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;""
        Using conn As New MySqlConnection(connStr)
            conn.Open()
            ' Select all rows to check
            Dim cmd As New MySqlCommand(""SELECT AutoId, Model FROM SystemRegistry WHERE AutoId = '1'"", conn)
            Dim da As New MySqlDataAdapter(cmd)
            Dim dt As New DataTable()
            da.Fill(dt)
            
            If dt.Rows.Count > 1 Then
                Dim i As Integer = 100
                For Each row As DataRow In dt.Rows
                    Dim model As String = row(""Model"").ToString()
                    Dim updateCmd As New MySqlCommand(""UPDATE SystemRegistry SET AutoId = "" & i & "" WHERE Model = '"" & model.Replace(""'"", """""") & ""' LIMIT 1"", conn)
                    updateCmd.ExecuteNonQuery()
                    i += 1
                Next
            End If
            
            Response.Write(""Done"")
        End Using
    End Sub
</script>
