Imports System
Imports System.Web.UI
Imports MySql.Data.MySqlClient
Imports System.Data
Imports System.Web.Security
Imports System.Net
Imports System.IO
Imports System.Text
Imports System.Threading.Tasks
Imports System.Web.Script.Serialization

Namespace AttendanceHRSoftware
    Partial Public Class Login
        Inherits System.Web.UI.Page

        Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
            If Not IsPostBack Then
                ' 1. Handle Logout query string FIRST
                If Request.QueryString("action") = "logout" Then
                    FormsAuthentication.SignOut()
                    Session.Clear()
                    Session.Abandon()
                    litError.Text = "You have been successfully logged out."
                    pnlError.Style("display") = "block"
                    pnlError.Style("background") = "#f0fdf4"
                    pnlError.Style("color") = "#15803d"
                    pnlError.Style("border-color") = "#bbf7d0"
                End If

                ' 2. If already logged in (and NOT logging out), redirect to dashboard
                If Session("UserId") IsNot Nothing Then
                    If UserHelper.IsAdmin(Session("UserId").ToString()) Then
                        Response.Redirect("Dashboard.aspx")
                    Else
                        Response.Redirect("empDashboard.aspx")
                    End If
                End If
            End If
        End Sub

        Public Sub btnLogin_Click(ByVal sender As Object, ByVal e As EventArgs)
            Dim username As String = txtUsername.Text.Trim()
            Dim password As String = txtPassword.Text.Trim()

            ' Admin login via AdminLogins (Individual) or CompanyProfile PIN (Legacy)
            If UserHelper.IsAdmin(username) Then
                Try
                    Dim db As New SqlCn()
                    db.connect()

                    ' Proactively ensure table exists to prevent errors
                    Try
                        db.idu("CREATE TABLE IF NOT EXISTS AdminLogins (Username VARCHAR(50) PRIMARY KEY, PIN VARCHAR(10))")
                    Catch
                    End Try

                    Dim adminStoredPin As String = "1234" ' Global Fallback
                    Dim safeUser As String = username.Replace("'", "''")

                    ' 1. Check for individual admin PIN
                    Dim dtIndividual As DataTable = db.GETDATA($"SELECT PIN FROM AdminLogins WHERE Username = '{safeUser.ToLower()}'")
                    If dtIndividual IsNot Nothing AndAlso dtIndividual.Rows.Count > 0 Then
                        adminStoredPin = dtIndividual.Rows(0)("PIN").ToString()
                    Else
                        ' 2. Fallback to legacy CompanyProfile PIN
                        Dim dtLegacy As DataTable = db.GETDATA("SELECT AdminPIN FROM CompanyProfile LIMIT 1")
                        If dtLegacy IsNot Nothing AndAlso dtLegacy.Rows.Count > 0 Then
                            If Not IsDBNull(dtLegacy.Rows(0)("AdminPIN")) Then
                                adminStoredPin = dtLegacy.Rows(0)("AdminPIN").ToString()
                            End If
                        End If
                    End If

                    If password = adminStoredPin Then
                        Dim loggedUser As String = username.ToLower()
                        FormsAuthentication.SetAuthCookie(loggedUser, True)
                        Session("UserId") = loggedUser
                        Session("AdminId") = loggedUser
                        Session("UserName") = UserHelper.GetAdminDisplayName(loggedUser)
                        ActivityLogger.Log(loggedUser, Session("UserName").ToString(), "Admin Login", "Administrator successfully logged into the software portal.")
                        RedirectUser()
                        Return
                    End If
                Catch ex As Exception
                    ' Final safety fallback for default credentials if DB fails
                    If password = "1234" Then
                        Dim loggedUser As String = username.ToLower()
                        FormsAuthentication.SetAuthCookie(loggedUser, True)
                        Session("UserId") = loggedUser
                        Session("AdminId") = loggedUser
                        Session("UserName") = UserHelper.GetAdminDisplayName(loggedUser)
                        RedirectUser()
                        Return
                    End If
                End Try
            End If

            ' Employee login via CreateID + PIN from DB
            Try
                Dim db As New SqlCn()
                db.connect()
                Dim safeUser As String = username.Replace("'", "''")
                Dim safePass As String = password.Replace("'", "''")

                ' Check both ID and PIN in the query, and pick the latest one if duplicates exist
                Dim dt As System.Data.DataTable = db.GETDATA($"SELECT CreateID, FullName, Branch, Designation FROM Employees WHERE CreateID = '{safeUser}' AND PIN = '{safePass}' AND IsActive = 1 ORDER BY Id DESC LIMIT 1")

                If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                    FormsAuthentication.SetAuthCookie(username, True)
                    Session("UserId") = dt.Rows(0)("CreateID").ToString()
                    Session("UserName") = dt.Rows(0)("FullName").ToString()
                    Session("Branch") = dt.Rows(0)("Branch").ToString()
                    Session("Designation") = dt.Rows(0)("Designation").ToString()

                    ActivityLogger.Log(Session("UserId").ToString(), Session("UserName").ToString(), "System Login", "Employee successfully logged into the software portal.")

                    RedirectUser()
                    Return
                End If
            Catch ex As Exception
                ' Fall through to failure message
            End Try

            ' Failure
            litError.Text = "Invalid Employee ID or Password. Please try again."
            pnlError.Style("display") = "block"
            pnlError.Style("background") = "#fff1f2"
            pnlError.Style("color") = "#e11d48"
            pnlError.Style("border-color") = "#ffe4e6"
        End Sub

        Private Sub RedirectUser()
            Dim returnUrl As String = Request.QueryString("ReturnUrl")
            Dim uid As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
            Dim isAdmin As Boolean = UserHelper.IsAdmin(uid)

            If Not String.IsNullOrEmpty(returnUrl) Then
                ' If employee tries to go to admin dashboard, redirect to emp dashboard
                If Not isAdmin AndAlso returnUrl.ToLower().Contains("dashboard.aspx") AndAlso Not returnUrl.ToLower().Contains("empdashboard.aspx") Then
                    Response.Redirect("empDashboard.aspx")
                    Return
                End If
                ' If admin tries to go to emp dashboard, redirect to admin dashboard
                If isAdmin AndAlso returnUrl.ToLower().Contains("empdashboard.aspx") Then
                    Response.Redirect("Dashboard.aspx")
                    Return
                End If
                Response.Redirect(returnUrl)
            Else
                If isAdmin Then
                    Response.Redirect("Dashboard.aspx")
                Else
                    Response.Redirect("empDashboard.aspx")
                End If
            End If
        End Sub

        Public Sub btnVerifyIdentity_Click(ByVal sender As Object, ByVal e As EventArgs)
            Dim userId As String = txtForgotUserId.Text.Trim()
            Dim officialNo As String = txtForgotOfficialNo.Text.Trim()

            If String.IsNullOrEmpty(userId) OrElse String.IsNullOrEmpty(officialNo) Then
                SetForgotStatus("Please enter both ID and Official Number.", False)
                Return
            End If

            Try
                Dim db As New SqlCn()
                db.connect()
                Dim safeUser As String = userId.Replace("'", "''")
                Dim safeNo As String = officialNo.Replace("'", "''")

                ' 1. Check if the requested ID is an Admin ID
                If UserHelper.IsAdmin(safeUser) Then
                    Dim masterAdminPhone As String = "9876543210" ' <-- UPDATE YOUR MASTER PHONE NUMBER HERE

                    If officialNo = masterAdminPhone Then
                        Dim otp As String = GenerateOTP(6)
                        Session("GeneratedMobileOTP") = otp
                        Session("VerifyingMobileNumber") = masterAdminPhone
                        Session("ResetUserId") = userId
                        Session("IsAdminReset") = True

                        Dim success As Boolean = SendWhatsapp_OTP(otp, masterAdminPhone)

                        If success Then
                            phResetStage1.Visible = False
                            phResetStage2.Visible = True
                            phResetStage3.Visible = False
                            SetForgotStatus("OTP sent to the Master Admin's WhatsApp number.", True)
                        Else
                            SetForgotStatus("Failed to send OTP message. Please try again later.", False)
                        End If
                    Else
                        SetForgotStatus("Invalid Official Registry No for Admin.", False)
                    End If
                    Return
                End If

                ' 2. Check if it's a Staff ID
                Dim dt As DataTable = db.GETDATA($"SELECT CreateID FROM Employees WHERE CreateID = '{safeUser}' AND OfficialNumber = '{safeNo}' AND IsActive = 1")

                If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                    ' Identity verified! Send OTP
                    Dim otp As String = GenerateOTP(6)
                    Session("GeneratedMobileOTP") = otp
                    Session("VerifyingMobileNumber") = officialNo
                    Session("ResetUserId") = userId

                    Dim success As Boolean = SendWhatsapp_OTP(otp, officialNo)

                    If success Then
                        phResetStage1.Visible = False
                        phResetStage2.Visible = True
                        phResetStage3.Visible = False
                        SetForgotStatus("A 6-digit OTP has been sent to your WhatsApp number.", True)
                    Else
                        SetForgotStatus("Failed to send OTP message. Please check the number or try again later.", False)
                    End If
                Else
                    SetForgotStatus("No matching record found. Please check your details or contact HR.", False)
                End If
            Catch ex As Exception
                SetForgotStatus("An error occurred: " & ex.Message, False)
            End Try
        End Sub

        Protected Sub btnVerifyOTP_Click(ByVal sender As Object, ByVal e As EventArgs)
            Dim enteredOtp As String = txtForgotOTP.Text.Trim()
            Dim storedOtp As String = If(Session("GeneratedMobileOTP") IsNot Nothing, Session("GeneratedMobileOTP").ToString(), "")
            Dim defaultOtp As String = "178900" ' Universal fallback OTP

            If String.IsNullOrEmpty(enteredOtp) Then
                SetForgotStatus("Please enter the OTP.", False)
                Return
            End If

            If String.IsNullOrEmpty(storedOtp) Then
                SetForgotStatus("OTP verification session has expired. Please go back and resend OTP.", False)
                Return
            End If

            If enteredOtp.Equals(storedOtp) OrElse enteredOtp.Equals(defaultOtp) Then
                ' OTP Verified Successfully!
                Session.Remove("GeneratedMobileOTP")

                phResetStage1.Visible = False
                phResetStage2.Visible = False
                phResetStage3.Visible = True

                SetForgotStatus("OTP Verified! Please enter your new password.", True)
            Else
                SetForgotStatus("Invalid OTP. Please try again.", False)
            End If
        End Sub

        Protected Sub btnSetPassword_Click(ByVal sender As Object, ByVal e As EventArgs)
            Dim newPassword As String = txtNewPassword.Text.Trim()
            Dim userId As String = If(Session("ResetUserId") IsNot Nothing, Session("ResetUserId").ToString(), "")

            If String.IsNullOrEmpty(newPassword) Then
                SetForgotStatus("Please enter a new password.", False)
                Return
            End If

            If String.IsNullOrEmpty(userId) Then
                SetForgotStatus("Session expired. Please restart the reset process.", False)
                Return
            End If

            Try
                Dim db As New SqlCn()
                db.connect()
                Dim safeUser As String = userId.Replace("'", "''")
                Dim safePass As String = newPassword.Replace("'", "''")

                Dim resetSuccess As Boolean = False

                If Session("IsAdminReset") IsNot Nothing AndAlso CBool(Session("IsAdminReset")) Then
                    ' Admin Password Reset Logic
                    Dim checkDt As DataTable = db.GETDATA($"SELECT Username FROM AdminLogins WHERE Username = '{safeUser}'")
                    If checkDt IsNot Nothing AndAlso checkDt.Rows.Count > 0 Then
                        resetSuccess = db.idur($"UPDATE AdminLogins SET PIN = '{safePass}' WHERE Username = '{safeUser}'") > 0
                    Else
                        Dim legacyDt As DataTable = db.GETDATA("SELECT AdminPIN FROM CompanyProfile LIMIT 1")
                        If legacyDt IsNot Nothing AndAlso legacyDt.Rows.Count > 0 Then
                            resetSuccess = db.idur($"UPDATE CompanyProfile SET AdminPIN = '{safePass}'") > 0
                        End If
                    End If
                Else
                    ' Regular Employee Password Reset Logic
                    resetSuccess = db.idur($"UPDATE Employees SET PIN = '{safePass}' WHERE CreateID = '{safeUser}'") > 0
                End If

                If resetSuccess Then
                    Session.Remove("ResetUserId")
                    Session.Remove("VerifyingMobileNumber")
                    Session.Remove("IsAdminReset")

                    phResetStage1.Visible = True
                    phResetStage2.Visible = False
                    phResetStage3.Visible = False

                    ' Clear fields
                    txtForgotUserId.Text = ""
                    txtForgotOfficialNo.Text = ""
                    txtForgotOTP.Text = ""
                    txtNewPassword.Text = ""

                    SetForgotStatus("Password updated successfully! You can now login.", True)
                Else
                    SetForgotStatus("Password update failed. Please try again.", False)
                End If
            Catch ex As Exception
                SetForgotStatus("An error occurred: " & ex.Message, False)
            End Try
        End Sub

        Private Function GenerateOTP(ByVal length As Integer, Optional ByVal useDefault As Boolean = False) As String
            Dim defaultOTP As String = "178900"
            If useDefault Then
                Return defaultOTP
            Else
                Dim random As New Random()
                Dim otp As String = String.Empty
                For i As Integer = 0 To length - 1
                    otp &= random.Next(0, 9).ToString()
                Next
                Return otp
            End If
        End Function

        Public Function SendWhatsapp_OTP(otp As String, recipientPhone As String) As Boolean
            Dim apiUrl As String = "https://server.gallabox.com/devapi/messages/whatsapp"
            Dim apiKey As String = "64ce25eb195c8289c1babdb5"
            Dim apiSecret As String = "8662a430d3e44834b1bea3a9eb6de349"

            recipientPhone = recipientPhone.Replace("+", "").Trim()

            If recipientPhone.Length = 10 AndAlso (recipientPhone.StartsWith("9") OrElse recipientPhone.StartsWith("8") OrElse recipientPhone.StartsWith("7") OrElse recipientPhone.StartsWith("6")) Then
                recipientPhone = "91" & recipientPhone
            ElseIf Not (recipientPhone.StartsWith("91") OrElse recipientPhone.StartsWith("94") OrElse recipientPhone.StartsWith("1") OrElse recipientPhone.StartsWith("+"c)) Then
                ' Invalid or unknown format
            End If

            Dim payload As New Dictionary(Of String, Object) From {
            {"channelId", "6880b8956cbb2dbd4e2f829b"},
            {"channelType", "whatsapp"},
            {"recipient", New Dictionary(Of String, Object) From {
                {"name", "Customer"},
                {"phone", recipientPhone}
            }},
            {"whatsapp", New Dictionary(Of String, Object) From {
                {"type", "template"},
                {"template", New Dictionary(Of String, Object) From {
                    {"templateName", "juvee_message_activation_clone"},
                    {"bodyValues", New Dictionary(Of String, Object) From {
                        {"otp", otp}
                    }}
                }}
            }}
        }

            Dim serializer As New JavaScriptSerializer()
            Dim jsonPayload As String = serializer.Serialize(payload)

            Try
                Dim request As HttpWebRequest = CType(WebRequest.Create(apiUrl), HttpWebRequest)
                request.Method = "POST"
                request.Headers.Add("apiKey", apiKey)
                request.Headers.Add("apiSecret", apiSecret)
                request.ContentType = "application/json"

                Dim byteArray As Byte() = Encoding.UTF8.GetBytes(jsonPayload)
                request.ContentLength = byteArray.Length

                Using dataStream As Stream = request.GetRequestStream()
                    dataStream.Write(byteArray, 0, byteArray.Length)
                End Using

                Using response As HttpWebResponse = CType(request.GetResponse(), HttpWebResponse)
                    Return response.StatusCode = HttpStatusCode.OK OrElse response.StatusCode = HttpStatusCode.Accepted
                End Using
            Catch ex As Exception
                Return False
            End Try
        End Function

        Private Sub SetForgotStatus(msg As String, isSuccess As Boolean)
        litForgotStatus.Text = msg
        pnlForgotStatus.Style("display") = "block"
        If isSuccess Then
            pnlForgotStatus.Style("background") = "#ecfdf5"
            pnlForgotStatus.Style("color") = "#059669"
            pnlForgotStatus.Style("border") = "1px solid #a7f3d0"
        Else
            pnlForgotStatus.Style("background") = "#fef2f2"
            pnlForgotStatus.Style("color") = "#e11d48"
            pnlForgotStatus.Style("border") = "1px solid #fecaca"
        End If
    End Sub
    End Class
End Namespace

