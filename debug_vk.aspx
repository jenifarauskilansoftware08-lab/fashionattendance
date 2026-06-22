<%@ Page Language="VB" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="MySql.Data.MySqlClient" %>
<script runat="server">
    Protected Sub Page_Load(sender As Object, e As EventArgs)
        Try
            Dim connStr as String = "server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;Allow Zero Datetime=True;Convert Zero Datetime=True;"
            Using conn As New MySqlConnection(connStr)
                conn.Open()
                
                ' 1. Total count
                Dim cmdAll As New MySqlCommand("SELECT COUNT(*) FROM Employees", conn)
                Dim countAll = cmdAll.ExecuteScalar()
                Response.Write("<h3>Total in DB: " & countAll.ToString() & "</h3>")
                
                ' 2. IsActive = 1
                Dim cmdActive1 As New MySqlCommand("SELECT COUNT(*) FROM Employees WHERE IsActive = 1", conn)
                Dim countActive1 = cmdActive1.ExecuteScalar()
                Response.Write("<p><b>IsActive = 1:</b> " & countActive1.ToString() & "</p>")
                
                ' 3. IsActive = 0
                Dim cmdActive0 As New MySqlCommand("SELECT COUNT(*) FROM Employees WHERE IsActive = 0", conn)
                Dim countActive0 = cmdActive0.ExecuteScalar()
                Response.Write("<p><b>IsActive = 0 (Relieved/Inactive):</b> " & countActive0.ToString() & "</p>")
                
                ' 4. IsActive IS NULL
                Dim cmdActiveNull As New MySqlCommand("SELECT COUNT(*) FROM Employees WHERE IsActive IS NULL", conn)
                Dim countActiveNull = cmdActiveNull.ExecuteScalar()
                Response.Write("<p><b>IsActive IS NULL:</b> " & countActiveNull.ToString() & "</p>")
                
                ' 5. IsActive values list
                Dim dtActive As New DataTable()
                Dim adActive As New MySqlDataAdapter("SELECT IsActive, COUNT(*) as cnt FROM Employees GROUP BY IsActive", conn)
                adActive.Fill(dtActive)
                Response.Write("<h4>Group by IsActive:</h4>")
                For Each row As DataRow In dtActive.Rows
                    Response.Write(String.Format("<p>Value: {0}, Count: {1}</p>", If(IsDBNull(row("IsActive")), "NULL", row("IsActive").ToString()), row("cnt").ToString()))
                Next
            End Using
            
            ' 6. EmployeeHelper.Load(True)
            Dim empsActive = EmployeeHelper.Load(True)
            Response.Write("<h3>EmployeeHelper.Load(True) count: " & empsActive.Count.ToString() & "</h3>")
            
            ' 7. EmployeeHelper.Load(False)
            Dim empsInactive = EmployeeHelper.Load(False)
            Response.Write("<h3>EmployeeHelper.Load(False) count: " & empsInactive.Count.ToString() & "</h3>")
            
            ' 8. Let's inspect some of the loaded employees
            Response.Write("<h4>First 5 Active Employees from EmployeeHelper:</h4>")
            For i As Integer = 0 To Math.Min(5, empsActive.Count) - 1
                Dim emp = empsActive(i)
                Response.Write(String.Format("<p>ID: {0}, Name: {1}, Branch: {2}, IsActive: {3}</p>", emp.Id, emp.Name, emp.Branch, emp.IsActive))
            Next

        Catch ex As Exception
            Response.Write("<p style='color:red'>Error: " & ex.Message & "</p>")
        End Try
    End Sub
</script>
