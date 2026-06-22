Imports System.IO
Imports MySql.Data.MySqlClient

Partial Public Class Profile
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not IsPostBack Then
            LoadCompanyProfile()
        End If
    End Sub

    Private Sub LoadCompanyProfile()
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt As DataTable = db.GETDATA("SELECT * FROM CompanyProfile LIMIT 1")
            
            If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                Dim row As DataRow = dt.Rows(0)
                txtCompanyName.Text = row("CompanyName").ToString()
                txtAddressLine1.Text = row("AddressLine1").ToString()
                txtAddressLine2.Text = row("AddressLine2").ToString()
                txtPhoneNumber.Text = row("PhoneNumber").ToString()
                txtEmailID.Text = row("EmailID").ToString()
                txtGstNo.Text = row("GstNo").ToString()
                txtCinNo.Text = row("CinNo").ToString()
                
                Dim logoPath As String = row("LogoPath").ToString()
                If Not String.IsNullOrEmpty(logoPath) Then
                    imgLogoPreview.ImageUrl = "~/" & logoPath
                    imgLogoPreview.CssClass = "" ' Remove hidden
                    photo_placeholder.Visible = False
                End If
            End If
        Catch ex As Exception
            ' Log error or show message
        End Try
    End Sub

    Protected Sub btnSaveProfile_Click(sender As Object, e As EventArgs) Handles btnSaveProfile.Click
        Try
            Dim db As New SqlCn()
            db.connect()
            
            Dim logoPath As String = ""
            
            ' Fetch existing logo path first in case no new file is uploaded
            Dim dtExisting As DataTable = db.GETDATA("SELECT LogoPath FROM CompanyProfile LIMIT 1")
            If dtExisting IsNot Nothing AndAlso dtExisting.Rows.Count > 0 Then
                logoPath = dtExisting.Rows(0)("LogoPath").ToString()
            End If

            ' Handle Logo Upload
            If fuLogo.HasFile Then
                Dim fileExt As String = Path.GetExtension(fuLogo.FileName).ToLower()
                Dim allowedExtensions As String() = {".jpg", ".jpeg", ".png"}
                
                If allowedExtensions.Contains(fileExt) Then
                    Dim uploadFolder As String = Server.MapPath("~/EmployeePhotos/") ' Reusing folder for simplicity
                    If Not Directory.Exists(uploadFolder) Then
                        Directory.CreateDirectory(uploadFolder)
                    End If
                    
                    Dim fileName As String = "company_logo_" & DateTime.Now.ToString("yyyyMMddHHmmss") & fileExt
                    Dim fullPath As String = Path.Combine(uploadFolder, fileName)
                    fuLogo.SaveAs(fullPath)
                    logoPath = "EmployeePhotos/" & fileName
                End If
            End If

            Dim query As String = "UPDATE CompanyProfile SET CompanyName=@CN, AddressLine1=@A1, AddressLine2=@A2, PhoneNumber=@Phone, EmailID=@Email, GstNo=@GST, CinNo=@CIN, LogoPath=@Logo"
            
            Dim params As New List(Of MySqlParameter) From {
                New MySqlParameter("@CN", txtCompanyName.Text),
                New MySqlParameter("@A1", txtAddressLine1.Text),
                New MySqlParameter("@A2", txtAddressLine2.Text),
                New MySqlParameter("@Phone", txtPhoneNumber.Text),
                New MySqlParameter("@Email", txtEmailID.Text),
                New MySqlParameter("@GST", txtGstNo.Text),
                New MySqlParameter("@CIN", txtCinNo.Text),
                New MySqlParameter("@Logo", logoPath)
            }
            
            db.idup(query, params)
            
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "SaveSuccess", "alert('Profile saved successfully!');", True)
            LoadCompanyProfile() ' Refresh UI
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "SaveError", $"alert('Error saving profile: {ex.Message.Replace("'", "\'")}');", True)
        End Try
    End Sub

    Protected Sub btnCancelProfile_Click(sender As Object, e As EventArgs) Handles btnCancelProfile.Click
        Response.Redirect("Dashboard.aspx")
    End Sub

End Class
