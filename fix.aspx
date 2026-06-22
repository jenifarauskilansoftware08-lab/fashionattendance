<%@ Page Language="VB" AutoEventWireup="false" %>
<script runat="server">
    Protected Sub Page_Load(sender As Object, e As EventArgs)
        Dim db As New DB()
        Try
            db.idu("ALTER TABLE SystemRegistry DROP COLUMN AutoId")
            Response.Write("Dropped AutoId<br>")
        Catch ex As Exception
            Response.Write("Error dropping AutoId: " & ex.Message & "<br>")
        End Try
        
        Try
            db.idu("ALTER TABLE SystemRegistry DROP PRIMARY KEY")
            Response.Write("Dropped Primary Key<br>")
        Catch ex As Exception
            Response.Write("Error dropping PK: " & ex.Message & "<br>")
        End Try
        
        Try
            db.idu("ALTER TABLE SystemRegistry ADD AutoId INT NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST")
            Response.Write("Added AutoId with Auto_Increment<br>")
        Catch ex As Exception
            Response.Write("Error adding AutoId: " & ex.Message & "<br>")
        End Try
        
        Response.Write("Done.")
    End Sub
</script>
