<%@ Page Language="VB" %>
<%@ Import Namespace="System.Data" %>
<%
    Dim uid = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
    If Not UserHelper.IsAdmin(uid) Then
        Response.Redirect("Login.aspx")
        Return
    End If
    Try
        Dim db As New SqlCn()
        db.connect()
        Dim dt As DataTable = db.GETDATA("SELECT BranchId, BranchName, BranchLocation FROM BranchInfo")
        If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
            Response.Write("<table border='1'><tr><th>ID</th><th>Name</th><th>Location</th></tr>")
            For Each row As DataRow In dt.Rows
                Response.Write("<tr>")
                Response.Write("<td>" & row("BranchId").ToString() & "</td>")
                Response.Write("<td>" & row("BranchName").ToString() & "</td>")
                Response.Write("<td>" & row("BranchLocation").ToString() & "</td>")
                Response.Write("<td><a href='test_db_branches.aspx?del=" & row("BranchId").ToString() & "'>Delete</a></td>")
                Response.Write("</tr>")
            Next
            Response.Write("</table>")
        Else
            Response.Write("No branches found.")
        End If
    Catch ex As Exception
        Response.Write("Error: " & ex.Message)
    End Try

    ' Simple delete logic if needed for testing
    If Request.QueryString("del") IsNot Nothing Then
        Try
            Dim dbDel As New SqlCn()
            dbDel.idu("DELETE FROM BranchInfo WHERE BranchId = " & Request.QueryString("del"))
            Response.Redirect("test_db_branches.aspx")
        Catch ex As Exception
            Response.Write("Delete Error: " & ex.Message)
        End Try
    End If
%>
<br/>
<a href="test_db_branches.aspx">Refresh</a>