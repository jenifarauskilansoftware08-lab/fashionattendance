<%@ Page Language=""VB"" %>
<%@ Import Namespace=""System.Data"" %>
<%@ Import Namespace=""MySql.Data.MySqlClient"" %>
<script runat=""server"">
    Protected Sub Page_Load(sender As Object, e As EventArgs)
        Dim connStr = ""server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;""
        Using conn As New MySqlConnection(connStr)
            conn.Open()
            Dim cmd As New MySqlCommand(""SELECT AutoId, Model, Brand FROM SystemRegistry"", conn)
            Dim da As New MySqlDataAdapter(cmd)
            Dim dt As New DataTable()
            da.Fill(dt)
            For Each row As DataRow In dt.Rows
                Response.Write(""ID: "" & row(""AutoId"") & "" | Model: "" & row(""Model"") & ""<br>"")
            Next
        End Using
    End Sub
</script>
