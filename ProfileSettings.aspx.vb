Option Explicit On
Option Strict On

Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Data
Imports System.IO
Imports MySql.Data.MySqlClient

Partial Public Class ProfileSettings
    Inherits System.Web.UI.Page

    Public db As New SqlCn()
    Private _userId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        ' Enforce Admin Access
        _userId = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        If Not UserHelper.IsAdmin(_userId) Then
            If _userId <> "" Then
                Response.Redirect("empProfileSetting.aspx")
            Else
                Response.Redirect("Login.aspx")
            End If
            Return
        End If

        If Not IsPostBack Then
            LoadProfileData()
            ' Set initial visibility of panels
            pnlViewMode.Visible = True
            pnlEditMode.Visible = False
            pnlPasswordModal.Visible = False
        End If
    End Sub

    Private Sub LoadProfileData()
        Try
            db.connect()
            ' Fetch from CompanyProfile
            Dim dtCompany As DataTable = db.GETDATA("SELECT * FROM CompanyProfile LIMIT 1")
            
            If dtCompany IsNot Nothing AndAlso dtCompany.Rows.Count > 0 Then
                Dim row = dtCompany.Rows(0)
                lblOrganization.Text = row("CompanyName").ToString()
                lblPrimaryBranch.Text = row("AddressLine2").ToString()
                lblGstNo.Text = row("GstNo").ToString()
                lblCinNo.Text = row("CinNo").ToString()
                lblContactNo.Text = row("PhoneNumber").ToString()
                lblEmail.Text = row("EmailID").ToString()
                
                ' Sync Edit fields
                txtFullName.Text = row("CompanyName").ToString()
                txtEmailAddress.Text = row("EmailID").ToString()
                txtMobileNumber.Text = row("PhoneNumber").ToString()
                txtAddress.Text = row("AddressLine2").ToString()

                ' Fetch individual Admin info
                Dim adminDisplayName = UserHelper.GetAdminDisplayName(_userId)
                txtAdminUsername.Text = _userId
                txtAdminDisplayName.Text = adminDisplayName

                ' Average counts
                lblUserID.Text = _userId.ToUpper()
                lblUserJoinDate.Text = "January 2024"
                
                lblUserName.Text = adminDisplayName
                lblUsernameValue.Text = _userId
                
                ' Avatar
                If Not String.IsNullOrEmpty(row("LogoPath").ToString()) Then
                    imgAvatar.ImageUrl = row("LogoPath").ToString()
                    imgAvatarLarge.ImageUrl = row("LogoPath").ToString()
                End If
            End If

            ' Get User counts from Employees
            Dim dtStaff As DataTable = db.GETDATA("SELECT COUNT(*) as Total FROM Employees WHERE IsActive = 1")
            If dtStaff IsNot Nothing AndAlso dtStaff.Rows.Count > 0 Then
                lblStaffCount.Text = String.Format("{0:N0}", dtStaff.Rows(0)("Total"))
            End If

            ' Get Branch counts from BranchInfo table
            Dim dtBranch As DataTable = db.GETDATA("SELECT COUNT(*) as Total FROM BranchInfo")
            If dtBranch IsNot Nothing AndAlso dtBranch.Rows.Count > 0 Then
                lblBranchCount.Text = dtBranch.Rows(0)("Total").ToString() & " Active"
            End If
            
            lblUptime.Text = "98%"
        Catch ex As Exception
            ' Fallback to static if error
        End Try
    End Sub

    Protected Sub btnEditProfile_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnEditProfile.Click
        pnlViewMode.Visible = False
        pnlEditMode.Visible = True
        pnlPasswordModal.Visible = False
    End Sub

    Protected Sub btnCancelEdit_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnCancelEdit.Click
        pnlViewMode.Visible = True
        pnlEditMode.Visible = False
        pnlPasswordModal.Visible = False
    End Sub

    Protected Sub btnSaveChanges_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnSaveChanges.Click
        Try
            db.connect()
            
            Dim logoPath As String = ""
            ' Fetch existing logo path
            Dim dtExisting As DataTable = db.GETDATA("SELECT LogoPath FROM CompanyProfile LIMIT 1")
            If dtExisting IsNot Nothing AndAlso dtExisting.Rows.Count > 0 Then
                logoPath = dtExisting.Rows(0)("LogoPath").ToString()
            End If

            ' Handle File Upload
            If fileUploadProfile.HasFile Then
                Dim fileExt As String = Path.GetExtension(fileUploadProfile.FileName).ToLower()
                Dim allowedExtensions As String() = {".jpg", ".jpeg", ".png"}
                
                If allowedExtensions.Contains(fileExt) Then
                    Dim uploadFolder As String = Server.MapPath("~/EmployeePhotos/")
                    If Not Directory.Exists(uploadFolder) Then
                        Directory.CreateDirectory(uploadFolder)
                    End If
                    
                    Dim fileName As String = "company_logo_" & DateTime.Now.ToString("yyyyMMddHHmmss") & fileExt
                    Dim fullPath As String = Path.Combine(uploadFolder, fileName)
                    fileUploadProfile.SaveAs(fullPath)
                    logoPath = "EmployeePhotos/" & fileName
                End If
            End If

            Dim query As String = "UPDATE CompanyProfile SET CompanyName=@CN, EmailID=@Email, PhoneNumber=@Phone, AddressLine2=@Addr, LogoPath=@Logo WHERE Id = 1"
            
            Dim params As New List(Of MySqlParameter) From {
                New MySqlParameter("@CN", txtFullName.Text),
                New MySqlParameter("@Email", txtEmailAddress.Text),
                New MySqlParameter("@Phone", txtMobileNumber.Text),
                New MySqlParameter("@Addr", txtAddress.Text),
                New MySqlParameter("@Logo", logoPath)
            }
            
            db.idup(query, params)

            ' --- Update Admin Individual Info (Username / Display Name) ---
            Dim newAdminUsername = txtAdminUsername.Text.Trim().ToLower()
            Dim newAdminDisplayName = txtAdminDisplayName.Text.Trim()
            
            If Not String.IsNullOrEmpty(newAdminUsername) Then
                Try
                    ' Ensure table and column exist
                    db.idu("CREATE TABLE IF NOT EXISTS AdminLogins (Username VARCHAR(50) PRIMARY KEY, PIN VARCHAR(10))")
                    Try
                        db.idu("ALTER TABLE AdminLogins ADD COLUMN DisplayName VARCHAR(100)")
                    Catch
                    End Try

                    ' Check if user already exists in AdminLogins
                    Dim dtAdmin = db.GETDATA($"SELECT Username FROM AdminLogins WHERE Username = '{_userId.Replace("'", "''")}'")
                    
                    If dtAdmin IsNot Nothing AndAlso dtAdmin.Rows.Count > 0 Then
                        ' Update existing record
                        If newAdminUsername <> _userId.ToLower() Then
                            ' If username changed, we must update the primary key
                            db.idu($"UPDATE AdminLogins SET Username = '{newAdminUsername.Replace("'", "''")}', DisplayName = '{newAdminDisplayName.Replace("'", "''")}' WHERE Username = '{_userId.Replace("'", "''")}'")
                            _userId = newAdminUsername ' Update local variable
                            Session("UserId") = _userId ' Update session
                        Else
                            ' Only display name changed
                            db.idu($"UPDATE AdminLogins SET DisplayName = '{newAdminDisplayName.Replace("'", "''")}' WHERE Username = '{_userId.Replace("'", "''")}'")
                        End If
                    Else
                        ' Insert new record for this admin
                        db.idu($"INSERT INTO AdminLogins (Username, PIN, DisplayName) VALUES ('{newAdminUsername.Replace("'", "''")}', '1234', '{newAdminDisplayName.Replace("'", "''")}')")
                        _userId = newAdminUsername
                        Session("UserId") = _userId
                    End If
                    
                    Session("UserName") = newAdminDisplayName
                Catch ex As Exception
                    ' Log or handle error if needed
                End Try
            End If
            
            LoadProfileData() ' Reload
            
            pnlViewMode.Visible = True
            pnlEditMode.Visible = False
            Response.Write("<script>alert('Profile updated successfully!');</script>")
        Catch ex As Exception
            Response.Write("<script>alert('Error: " & ex.Message.Replace("'", "") & "');</script>")
        End Try
    End Sub

    Protected Sub btnChangePassword_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnChangePassword.Click
        pnlPasswordModal.Visible = True
    End Sub

    Protected Sub btnManageLoginSessions_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnManageLoginSessions.Click
        ' Placeholder response
        Response.Write("<script>alert('Device management module coming soon.');</script>")
    End Sub

    Protected Sub btnUpdatePassword_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnUpdatePassword.Click
        Dim newPin = txtNewPassword.Text.Trim()
        Dim confirmPin = txtConfirmPassword.Text.Trim()
        
        If newPin.Length < 4 OrElse Not IsNumeric(newPin) Then
            Response.Write("<script>alert('PIN must be at least 4 digits.');</script>")
            Return
        End If
        
        If newPin <> confirmPin Then
            Response.Write("<script>alert('PINs do not match.');</script>")
            Return
        End If

        Try
            db.connect()
            ' Ensure table exists for individual admin passwords
            Try
                db.idu("CREATE TABLE IF NOT EXISTS AdminLogins (Username VARCHAR(50) PRIMARY KEY, PIN VARCHAR(10))")
            Catch
            End Try

            ' Update only for the current logged-in admin
            Dim currentAdmin = _userId.ToLower()
            
            ' Check if this admin already has a record in AdminLogins
            Dim dtCheck = db.GETDATA($"SELECT Username FROM AdminLogins WHERE Username = '{currentAdmin.Replace("'", "''")}'")
            
            If dtCheck IsNot Nothing AndAlso dtCheck.Rows.Count > 0 Then
                ' Update existing
                db.idu($"UPDATE AdminLogins SET PIN = '{newPin.Replace("'", "''")}' WHERE Username = '{currentAdmin.Replace("'", "''")}'")
            Else
                ' Insert new record
                db.idu($"INSERT INTO AdminLogins (Username, PIN) VALUES ('{currentAdmin.Replace("'", "''")}', '{newPin.Replace("'", "''")}')")
            End If
            
            Response.Write("<script>alert('Your individual Security PIN updated successfully!');</script>")
            pnlPasswordModal.Visible = False
        Catch ex As Exception
            Response.Write("<script>alert('Error updating PIN: " & ex.Message.Replace("'", "") & "');</script>")
        End Try
    End Sub

    Protected Sub lnkCancelModal_Click(ByVal sender As Object, ByVal e As EventArgs) Handles lnkCancelModal.Click
        pnlPasswordModal.Visible = False
    End Sub

    Protected Sub chkPermission_CheckedChanged(sender As Object, e As EventArgs) Handles chkManagePayroll.CheckedChanged, chkUserProvisioning.CheckedChanged, chkGlobalSystemSettings.CheckedChanged, chkExportComplianceReports.CheckedChanged
        ' Logic for toggling permissions (Mock for now)
    End Sub
End Class
