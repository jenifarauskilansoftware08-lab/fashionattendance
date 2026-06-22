Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Data
Imports MySql.Data.MySqlClient

Partial Public Class empProfileSetting
    Inherits System.Web.UI.Page

    ' Manually declare controls ONLY if they are missing from designer or need explicit handling
    Protected WithEvents btnRemoveCurrentPhoto As Global.System.Web.UI.WebControls.LinkButton

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        ' Redirect Admin to their own profile settings
        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        If UserHelper.IsAdmin(userId) Then
            Response.Redirect("ProfileSettings.aspx")
            Return
        End If

        If Not IsPostBack Then
            LoadEmployeeProfile()
        End If


    End Sub

    Private Sub LoadEmployeeProfile()
        Try
            Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
            If String.IsNullOrEmpty(userId) Then
                Response.Redirect("Login.aspx")
                Return
            End If

            Dim db As New SqlCn()
            db.connect()

            ' Fetch latest record for this CreateID
            Dim dt As DataTable = db.GETDATA($"SELECT * FROM Employees WHERE CreateID = '{userId.Replace("'", "''")}' AND IsActive = 1 ORDER BY Id DESC LIMIT 1")

            If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                Dim row As DataRow = dt.Rows(0)

                ' --- Profile View Mode (Sidebar) ---
                lblUserName.Text = row("FullName").ToString()
                lblDesignationShort.Text = If(IsDBNull(row("Designation")), "Team Member", row("Designation").ToString())
                lblEmploymentID.Text = "ID: #" & row("EmploymentID").ToString()
                
                ' Avatar
                Dim photoPath As String = row("PhotoPath").ToString()
                If Not String.IsNullOrEmpty(photoPath) Then
                    imgAvatar.ImageUrl = "~/" & photoPath
                    
                    ' Hide camera section if photo already exists, show remove button
                    camera_section.Visible = False
                    btnRemoveCurrentPhoto.Visible = True
                Else
                    imgAvatar.ImageUrl = "https://ui-avatars.com/api/?name=" & Server.UrlEncode(row("FullName").ToString()) & "&background=6366f1&color=fff&size=300"
                    ' Show camera section if no photo, hide remove button
                    camera_section.Visible = True
                    btnRemoveCurrentPhoto.Visible = False
                End If

                ' --- Professional Details (Right Side) ---
                lblBranch.Text = If(IsDBNull(row("Branch")), "General", row("Branch").ToString())
                lblDepartment.Text = If(IsDBNull(row("Department")), "Main Office", row("Department").ToString())
                lblDesignation.Text = If(IsDBNull(row("Designation")), "Employee", row("Designation").ToString())
                lblOfficialNo.Text = If(IsDBNull(row("OfficialNumber")), "N/A", row("OfficialNumber").ToString())
                
                Dim doj As Object = row("DateOfJoining")
                lblJoinedDate.Text = If(IsDBNull(doj), "Not Set", Convert.ToDateTime(doj).ToString("dd MMMM yyyy"))
                
                lblLoginID.Text = row("CreateID").ToString()
            Else
                lblUserName.Text = "No Profile Data"
            End If

        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "err", "console.error('" & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub

    Protected Sub btnSaveCapturedPhoto_Click(sender As Object, e As EventArgs)
        Try
            Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
            If String.IsNullOrEmpty(userId) Then Return

            Dim base64String As String = hfCapturedPhoto.Value
            If Not String.IsNullOrEmpty(base64String) Then
                ' Split the base64 string to get the data part
                If base64String.Contains(",") Then
                    base64String = base64String.Split(","c)(1)
                End If

                Dim imageBytes As Byte() = Convert.FromBase64String(base64String)
                
                ' Ensure upload directory exists
                Dim uploadPath As String = Server.MapPath("~/Uploads/StaffPhotos/")
                If Not System.IO.Directory.Exists(uploadPath) Then
                    System.IO.Directory.CreateDirectory(uploadPath)
                End If

                ' Generate unique filename
                Dim fileName As String = "EMP_" & userId.Replace(" ", "_") & "_" & DateTime.Now.ToString("yyyyMMddHHmmss") & ".jpg"
                Dim relativePath As String = "Uploads/StaffPhotos/" & fileName
                Dim fullPath As String = System.IO.Path.Combine(uploadPath, fileName)

                ' Save file to disk
                System.IO.File.WriteAllBytes(fullPath, imageBytes)

                ' Update Database
                Dim db As New SqlCn()
                db.connect()
                Dim updated As Integer = db.idur($"UPDATE Employees SET PhotoPath = '{relativePath}' WHERE CreateID = '{userId.Replace("'", "''")}'")

                If updated > 0 Then
                    ' Success: Reload profile to update UI
                    hfCapturedPhoto.Value = "" ' Clear hidden field
                    LoadEmployeeProfile()
                    ClientScript.RegisterStartupScript(Me.GetType(), "success", "alert('Photo updated successfully!');", True)
                Else
                    ClientScript.RegisterStartupScript(Me.GetType(), "error", "alert('Failed to update photo in database.');", True)
                End If
            End If
        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "err", "alert('Error saving photo: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub

    Protected Sub btnRemoveCurrentPhoto_Click(sender As Object, e As EventArgs)
        Try
            Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
            If String.IsNullOrEmpty(userId) Then Return

            Dim db As New SqlCn()
            db.connect()
            
            ' Update Database to remove photopath
            Dim updated As Integer = db.idur($"UPDATE Employees SET PhotoPath = NULL WHERE CreateID = '{userId.Replace("'", "''")}'")

            If updated > 0 Then
                LoadEmployeeProfile()
                ClientScript.RegisterStartupScript(Me.GetType(), "success", "alert('Photo removed successfully!');", True)
            Else
                ClientScript.RegisterStartupScript(Me.GetType(), "error", "alert('Failed to remove photo from database.');", True)
            End If
        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "err", "alert('Error removing photo: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub
End Class

