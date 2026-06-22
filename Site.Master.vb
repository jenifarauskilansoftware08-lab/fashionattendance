Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.HtmlControls
Imports System.Collections.Generic
Imports System.Linq

''' <summary>
''' Shared helper — readable from any page via BranchHelper.GetBranch(Request)
''' </summary>
Public Module BranchHelper
    Public Function GetBranch(request As HttpRequest) As String
        Dim ctx = HttpContext.Current
        If ctx Is Nothing Then Return "All Branches"

        Dim uid = If(ctx.Session("UserId") IsNot Nothing, ctx.Session("UserId").ToString(), "")

        ' ── Employee: branch is always their own (locked) ─────────────────────
        If uid <> "" AndAlso Not UserHelper.IsAdmin(uid) Then
            Dim empBranch = If(ctx.Session("Branch") IsNot Nothing, ctx.Session("Branch").ToString(), "")
            If Not String.IsNullOrEmpty(empBranch) Then Return empBranch
        End If

        ' ── Fallback 1: Query string (Highest Priority) ───────────────
        Dim qs = request.QueryString("branch")
        If qs IsNot Nothing Then
            Dim cleanQs = qs.Trim()
            If String.IsNullOrEmpty(cleanQs) OrElse String.Equals(cleanQs, "All Branches", StringComparison.OrdinalIgnoreCase) OrElse String.Equals(cleanQs, "null", StringComparison.OrdinalIgnoreCase) Then
                If UserHelper.IsAdmin(uid) Then ctx.Session("AdminBranch") = "All Branches"
                Try
                    Dim newCookie As New HttpCookie("SelectedBranch", "All Branches")
                    newCookie.Expires = DateTime.Now.AddDays(365)
                    newCookie.Path = "/"
                    ctx.Response.Cookies.Add(newCookie)
                Catch
                End Try
                Return "All Branches"
            Else
                If UserHelper.IsAdmin(uid) Then ctx.Session("AdminBranch") = cleanQs
                Try
                    Dim newCookie As New HttpCookie("SelectedBranch", HttpUtility.UrlEncode(cleanQs))
                    newCookie.Expires = DateTime.Now.AddDays(365)
                    newCookie.Path = "/"
                    ctx.Response.Cookies.Add(newCookie)
                Catch
                End Try
                Return cleanQs
            End If
        End If

        ' ── Admin: read from Session ────────────────────
        Dim adminBranch = If(ctx.Session("AdminBranch") IsNot Nothing, ctx.Session("AdminBranch").ToString(), "")
        If Not String.IsNullOrEmpty(adminBranch) Then
            Return adminBranch
        End If

        ' ── Fallback 3: Cookie ───────────────────────
        Dim cookie = request.Cookies("SelectedBranch")
        If cookie IsNot Nothing AndAlso Not String.IsNullOrEmpty(cookie.Value) Then
            Dim branch = HttpUtility.UrlDecode(cookie.Value).Trim()
            If Not String.IsNullOrEmpty(branch) AndAlso Not String.Equals(branch, "All Branches", StringComparison.OrdinalIgnoreCase) Then
                If UserHelper.IsAdmin(uid) Then ctx.Session("AdminBranch") = branch
                Return branch
            End If
        End If

        Return "All Branches"
    End Function

    ''' <summary>
    ''' Filter a list of employees by the active branch.
    ''' </summary>
    Public Function FilterEmployeesByBranch(employees As List(Of Employee), branch As String) As List(Of Employee)
        If employees Is Nothing Then Return New List(Of Employee)()
        
        ' Robust check for "All Branches" or empty filter
        If String.IsNullOrEmpty(branch) OrElse String.Equals(branch, "All Branches", StringComparison.OrdinalIgnoreCase) Then
            Return employees
        End If

        Return employees.Where(
            Function(emp)
                If emp.Branch Is Nothing Then Return False
                ' Flexible match: check if filter exists in DB string or vice versa
                ' Handles "Coimbatore" matching "Coimbatore (Head office)"
                Dim dbBranch = emp.Branch.Trim()
                Return dbBranch.IndexOf(branch, StringComparison.OrdinalIgnoreCase) >= 0 OrElse
                       branch.IndexOf(dbBranch, StringComparison.OrdinalIgnoreCase) >= 0
            End Function
        ).ToList()
    End Function
End Module


Partial Public Class SiteMaster
    Inherits Global.System.Web.UI.MasterPage

    ' Manually declared to ensure it's recognized even if designer is out of sync
    Protected WithEvents lnkMasterProfile As Global.System.Web.UI.HtmlControls.HtmlAnchor
    Protected WithEvents lnkMasterProfileDesktop As Global.System.Web.UI.HtmlControls.HtmlAnchor
    Protected WithEvents MasterUserAvatarDesktop As Global.System.Web.UI.HtmlControls.HtmlImage
    Protected WithEvents MasterUserNameLabelDesktop As Global.System.Web.UI.HtmlControls.HtmlGenericControl

    ' Expose the logged-in user's branch for use in inline script
    Public ReadOnly Property LoggedInBranch As String
        Get
            If Session("Branch") IsNot Nothing Then
                Return Session("Branch").ToString()
            End If
            Return ""
        End Get
    End Property

    Public ReadOnly Property IsEmployee As Boolean
        Get
            Dim uid = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
            Return uid <> "" AndAlso Not UserHelper.IsAdmin(uid)
        End Get
    End Property

    Protected Sub Page_Init(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Init
        ' Enforce Session Authentication
        If Session("UserId") Is Nothing AndAlso Not Request.Url.AbsolutePath.ToLower().Contains("login.aspx") Then
            ' Try to restore from persistent cookie
            If Request.Cookies("UserId") IsNot Nothing Then
                Dim cookieUserId As String = Request.Cookies("UserId").Value
                If Not String.IsNullOrEmpty(cookieUserId) Then
                        If UserHelper.IsAdmin(cookieUserId) Then
                            Session("UserId") = cookieUserId.ToLower()
                            Session("AdminId") = cookieUserId.ToLower()
                            Session("UserName") = UserHelper.GetAdminDisplayName(cookieUserId)
                        Else
                        ' Re-fetch employee details to populate session
                        Try
                            Dim db As New SqlCn()
                            db.connect()
                            Dim dt As DataTable = db.GETDATA($"SELECT CreateID, FullName, Branch, Designation FROM Employees WHERE CreateID = '{cookieUserId.Replace("'", "''")}' AND IsActive = 1 ORDER BY Id DESC LIMIT 1")
                            If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                                Session("UserId") = dt.Rows(0)("CreateID").ToString()
                                Session("UserName") = dt.Rows(0)("FullName").ToString()
                                Session("Branch") = dt.Rows(0)("Branch").ToString()
                                Session("Designation") = dt.Rows(0)("Designation").ToString()
                            End If
                        Catch
                        End Try
                    End If
                End If
            End If
        End If
        ' If still nothing, redirect to login
        If Session("UserId") Is Nothing AndAlso Not Request.Url.AbsolutePath.ToLower().Contains("login.aspx") Then
            Response.Redirect("Login.aspx")
        End If
    End Sub

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load

        ' Display logged in user name
        If Session("UserName") IsNot Nothing Then
            Dim loggedName As String = Session("UserName").ToString()
            If MasterUserNameLabel IsNot Nothing Then MasterUserNameLabel.InnerText = loggedName
            
            ' Add Desktop version
            If MasterUserNameLabelDesktop IsNot Nothing Then MasterUserNameLabelDesktop.InnerText = loggedName
            
            ' Fetch PhotoPath if it exists in session or reload from DB if needed
            Dim photoUrl As String = "https://ui-avatars.com/api/?name=" & HttpUtility.UrlEncode(loggedName) & "&background=d946ef&color=fff"
            
            Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
            If Not String.IsNullOrEmpty(userId) Then
                Attendance.LoadEmployeesFromDb() ' Ensure cache is good
                Dim emps = Attendance.Employees
                If emps IsNot Nothing Then
                    Dim emp = emps.FirstOrDefault(Function(empObj) empObj IsNot Nothing AndAlso empObj.Id IsNot Nothing AndAlso empObj.Id.Equals(userId, StringComparison.OrdinalIgnoreCase))
                    If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.PhotoPath) Then
                        Dim pPath As String = emp.PhotoPath.Replace("\"c, "/"c)
                        If Not pPath.Contains("/") Then
                            If System.IO.File.Exists(Server.MapPath("~/EmployeePhotos/" & pPath)) Then
                                pPath = "EmployeePhotos/" & pPath
                            ElseIf System.IO.File.Exists(Server.MapPath("~/Uploads/StaffPhotos/" & pPath)) Then
                                pPath = "Uploads/StaffPhotos/" & pPath
                            End If
                        End If
                        photoUrl = ResolveUrl("~/" & pPath)
                    End If
                End If
            End If
            If MasterUserAvatar IsNot Nothing Then MasterUserAvatar.Src = photoUrl
            If MasterUserAvatarDesktop IsNot Nothing Then MasterUserAvatarDesktop.Src = photoUrl
        End If

        ' Update profile link based on user type
        If IsEmployee Then
            If lnkMasterProfile IsNot Nothing Then lnkMasterProfile.HRef = "empProfileSetting.aspx"
            If lnkMasterProfileDesktop IsNot Nothing Then lnkMasterProfileDesktop.HRef = "empProfileSetting.aspx"
        Else
            If lnkMasterProfile IsNot Nothing Then lnkMasterProfile.HRef = "ProfileSettings.aspx"
            If lnkMasterProfileDesktop IsNot Nothing Then lnkMasterProfileDesktop.HRef = "ProfileSettings.aspx"
        End If

        ' Update notification badge for Admins on every load
        If Not IsEmployee Then
            UpdateNotificationBadge()
        End If
    End Sub

    Public Sub UpdateNotificationBadge()
        Try
            ' Get current user for stage-based filtering
            Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(),
                                          If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

            ' Load data from files to get latest counts
            empAttendance.InitializeData()

            ' Robust Logic: Count everything pending for the current user's stage
            Dim totalPending = 0

            ' Missed Log Requests — check stage-level, not overall Status
            ' (overall Status may be "Approved" prematurely from single-approver path)
            For Each r In empAttendance.MissedLogRequests
                If r.Status = "Rejected" OrElse r.Status = "Approved" Then Continue For ' Skip fully rejected/approved
                Dim isPendingForMe = False
                Select Case currentUserId
                    Case "2026260301", "2025240301", "2026060501" : isPendingForMe = False
                    Case "peter" : isPendingForMe = (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                    Case "hrfdyl" : isPendingForMe = (String.IsNullOrEmpty(r.Stage2Status) OrElse r.Stage2Status = "Pending")
                    Case "divya28k" : isPendingForMe = (String.IsNullOrEmpty(r.Stage3Status) OrElse r.Stage3Status = "Pending")
                    Case "gopal28k" : isPendingForMe = (String.IsNullOrEmpty(r.Stage4Status) OrElse r.Stage4Status = "Pending")
                    Case "rajafdyl" : isPendingForMe = (String.IsNullOrEmpty(r.Stage5Status) OrElse r.Stage5Status = "Pending")
                    Case Else : isPendingForMe = (r.Status = "Pending" OrElse String.IsNullOrEmpty(r.Status))
                End Select
                If isPendingForMe Then totalPending += 1
            Next

            ' Other Requests
            For Each r In empAttendance.EmpRequests
                If r.Status <> "Rejected" AndAlso r.Status <> "Approved" Then
                    Dim isPendingForMe = False
                    Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = r.EmployeeId)
                    Dim empDept As String = If(emp IsNot Nothing AndAlso emp.Dept IsNot Nothing, emp.Dept.Trim(), "")
                    Dim empBranchStr As String = If(emp IsNot Nothing AndAlso emp.Branch IsNot Nothing, emp.Branch.Trim(), "")
                    Dim reqEmpId As String = If(r.EmployeeId, "").Trim()

                    Dim isManagerApplying As Boolean = (reqEmpId = "2026260301" OrElse reqEmpId = "2026010402" OrElse reqEmpId = "2025240301" OrElse reqEmpId = "2026060501")

                    Dim isSalesMainEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Sales", StringComparison.OrdinalIgnoreCase) AndAlso (String.IsNullOrEmpty(empBranchStr) OrElse empBranchStr.IndexOf("Coimbatore", StringComparison.OrdinalIgnoreCase) >= 0 OrElse empBranchStr.IndexOf("Head office", StringComparison.OrdinalIgnoreCase) >= 0)
                    Dim isSalesBranchEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Sales", StringComparison.OrdinalIgnoreCase) AndAlso Not (String.IsNullOrEmpty(empBranchStr) OrElse empBranchStr.IndexOf("Coimbatore", StringComparison.OrdinalIgnoreCase) >= 0 OrElse empBranchStr.IndexOf("Head office", StringComparison.OrdinalIgnoreCase) >= 0)
                    Dim isSoftwareEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Software", StringComparison.OrdinalIgnoreCase)
                    Dim isServiceMainEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Service Engineer", StringComparison.OrdinalIgnoreCase) AndAlso (String.IsNullOrEmpty(empBranchStr) OrElse empBranchStr.IndexOf("Coimbatore", StringComparison.OrdinalIgnoreCase) >= 0 OrElse empBranchStr.IndexOf("Head office", StringComparison.OrdinalIgnoreCase) >= 0)
                    Dim isServiceBranchEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Service Engineer", StringComparison.OrdinalIgnoreCase) AndAlso Not (String.IsNullOrEmpty(empBranchStr) OrElse empBranchStr.IndexOf("Coimbatore", StringComparison.OrdinalIgnoreCase) >= 0 OrElse empBranchStr.IndexOf("Head office", StringComparison.OrdinalIgnoreCase) >= 0)

                    If isManagerApplying Then
                        If currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501" Then
                            isPendingForMe = False
                        Else
                            isPendingForMe = (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                        End If
                    ElseIf isSalesMainEmp Then
                        If currentUserId = "2026260301" Then
                            isPendingForMe = (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                        Else
                            isPendingForMe = Not (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                        End If
                    ElseIf isSalesBranchEmp Then
                        If currentUserId = "2026010402" Then
                            isPendingForMe = (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                        Else
                            isPendingForMe = Not (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                        End If
                    ElseIf isSoftwareEmp Then
                        If currentUserId = "2025240301" Then
                            isPendingForMe = (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                        Else
                            isPendingForMe = Not (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                        End If
                    ElseIf isServiceMainEmp Then
                        If currentUserId = "2026060501" Then
                            isPendingForMe = (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                        Else
                            isPendingForMe = Not (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                        End If
                    ElseIf isServiceBranchEmp Then
                        If currentUserId = "2026010402" Then
                            isPendingForMe = (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                        Else
                            isPendingForMe = Not (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                        End If
                    Else
                        If currentUserId = "2026260301" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501" OrElse currentUserId = "2026010402" Then
                            isPendingForMe = False
                        Else
                            Select Case currentUserId
                                Case "peter" : isPendingForMe = (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                                Case "hrfdyl" : isPendingForMe = (String.IsNullOrEmpty(r.Stage2Status) OrElse r.Stage2Status = "Pending")
                                Case "divya28k" : isPendingForMe = (String.IsNullOrEmpty(r.Stage3Status) OrElse r.Stage3Status = "Pending")
                                Case "gopal28k" : isPendingForMe = (String.IsNullOrEmpty(r.Stage4Status) OrElse r.Stage4Status = "Pending")
                                Case "rajafdyl" : isPendingForMe = (String.IsNullOrEmpty(r.Stage5Status) OrElse r.Stage5Status = "Pending")
                                Case Else : isPendingForMe = True
                            End Select
                        End If
                    End If
                    If isPendingForMe Then totalPending += 1
                End If
            Next

            If totalPending > 0 Then
                If lblRequestBadge IsNot Nothing Then
                    lblRequestBadge.Text = totalPending.ToString()
                    lblRequestBadge.Style("display") = "flex"
                    lblRequestBadge.Visible = True
                End If
            Else
                If lblRequestBadge IsNot Nothing Then
                    lblRequestBadge.Style("display") = "none"
                    lblRequestBadge.Visible = False
                End If
            End If

        Catch ex As Exception
            lblRequestBadge.Visible = False
        End Try
    End Sub

    Public Function GetAppVersion() As String
        Return System.Reflection.Assembly.GetExecutingAssembly().GetName().Version.ToString()
    End Function
End Class




