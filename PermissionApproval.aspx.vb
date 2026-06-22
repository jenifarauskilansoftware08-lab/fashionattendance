Option Explicit On
Option Strict On

Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI.WebControls

Partial Public Class PermissionApproval
    Inherits System.Web.UI.Page

    Protected lblHistoryTotalCount As Label
    Protected txtHistoryMonthFilter As TextBox
    Protected txtGlobalDateFilter As TextBox
    Protected txtGlobalMonthFilter As TextBox
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        ' Check admin login
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If txtHistoryMonthFilter IsNot Nothing Then txtHistoryMonthFilter.Attributes("type") = "month"
        If txtGlobalMonthFilter IsNot Nothing Then txtGlobalMonthFilter.Attributes("type") = "month"

        If Not IsPostBack Then
            BindGrid()
        End If
    End Sub

    Private Sub ConfigureDateFilter(input As TextBox)
        If input Is Nothing Then Return

        input.Attributes("type") = "text"
        input.Attributes("placeholder") = "dd/mm/yyyy"
        input.Attributes("inputmode") = "numeric"
        input.Attributes("maxlength") = "10"
        input.Attributes("pattern") = "\d{2}/\d{2}/\d{4}"
    End Sub

    Private Function TryParseDateFilter(value As String, ByRef parsedDate As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(value) Then Return False

        Dim formats = New String() {"dd/MM/yyyy", "d/M/yyyy", "dd-MM-yyyy", "d-M-yyyy", "yyyy-MM-dd", "dd-MM-yyyy hh:mm tt", "dd/MM/yyyy hh:mm tt", "dd-MM-yyyy HH:mm", "dd/MM/yyyy HH:mm", "yyyy-MM-dd HH:mm"}
        Return DateTime.TryParseExact(value.Trim(), formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, parsedDate)
    End Function

    Private Sub NormalizeDateFilterText(input As TextBox)
        If input Is Nothing OrElse String.IsNullOrWhiteSpace(input.Text) Then Return

        Dim parsedDate As DateTime
        If TryParseDateFilter(input.Text, parsedDate) Then
            input.Text = parsedDate.ToString("dd/MM/yyyy")
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        ConfigureDateFilter(txtGlobalDateFilter)
        ConfigureDateFilter(txtDateFilter)
        NormalizeDateFilterText(txtGlobalDateFilter)
        NormalizeDateFilterText(txtDateFilter)
    End Sub
    Protected Function GetAvatarHtml(photoPath As Object, employeeName As Object) As String
        Dim path As String = If(photoPath IsNot Nothing, photoPath.ToString(), "")
        Dim name As String = If(employeeName IsNot Nothing, employeeName.ToString(), "")
        Dim initials As String = If(Not String.IsNullOrEmpty(name), name.Substring(0, 1).ToUpper(), "E")

        If Not String.IsNullOrEmpty(path) Then
            Try
                Dim physicalPath As String = Server.MapPath(path)
                If IO.File.Exists(physicalPath) Then
                    Return String.Format("<img src='{0}' class='avatar-img' />", path)
                End If
            Catch
            End Try
        End If
        Return initials
    End Function

    Private Sub BindGrid()
        ' Always start with fresh data from file
        empAttendance.InitializeData()

        ' Fetch all Permission requests
        Dim allPermissions As List(Of EmpRequest) = empAttendance.EmpRequests.Where(Function(r As EmpRequest) r.RequestType = "Permission").ToList()

        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(),
                                       If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

        ' Pre-load all employee dept info from DB as fast lookup dict (covers all branches)
        Dim dbEmpDict As Dictionary(Of String, Employee) = New Dictionary(Of String, Employee)(StringComparer.OrdinalIgnoreCase)
        Try
            For Each e In EmployeeHelper.Load(activeOnly:=False)
                If Not dbEmpDict.ContainsKey(e.Id) Then dbEmpDict(e.Id) = e
            Next
        Catch
        End Try

        ' Left-Join: GroupJoin covers all branches, not just local Attendance cache
        Dim displayList As List(Of PermissionGridRow) = (From r As EmpRequest In allPermissions
                                                         Group Join emp As Employee In Attendance.Employees On r.EmployeeId Equals emp.Id Into empGroup = Group
                                                         Let emp = empGroup.FirstOrDefault()
                                                         Select r, emp).ToList().Select(Function(x)
                                                                                            Dim dbEmp As Employee = Nothing : dbEmpDict.TryGetValue(x.r.EmployeeId, dbEmp)
                                                                                            Dim pInfo As (pDate As String, pReason As String, pTime As String, pNotes As String) = ParsePermissionDetails(x.r.Details)
                                                                                            Dim sAt As (Status As String, ProcessedAt As DateTime, ProcessedBy As String) = GetUserStatusAtStage(x.r, If(x.emp, dbEmp), currentUserId)
                                                                                            
                                                                                            Dim isDeletable As Boolean = False
                                                                                            Dim reqDtObj As DateTime
                                                                                            Dim dtFormats() As String = {"dd-MM-yyyy hh:mm tt", "dd-MM-yyyy HH:mm", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm", "dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd"}
                                                                                            If DateTime.TryParseExact(x.r.RequestDateTime, dtFormats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, reqDtObj) OrElse DateTime.TryParse(x.r.RequestDateTime, reqDtObj) Then
                                                                                                If (DateTime.Now - reqDtObj).TotalDays <= 3.0 Then
                                                                                                    isDeletable = True
                                                                                                End If
                                                                                            Else
                                                                                                isDeletable = True
                                                                                            End If

                                                                                            Dim permDtObj As DateTime
                                                                                            If DateTime.TryParseExact(pInfo.pDate, dtFormats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, permDtObj) OrElse DateTime.TryParse(pInfo.pDate, permDtObj) Then
                                                                                                If (DateTime.Now - permDtObj).TotalDays <= 3.0 Then
                                                                                                    isDeletable = True
                                                                                                End If
                                                                                            End If

                                                                                            Return New PermissionGridRow With {
                                                                                        .QueryReason = x.r.QueryReason,
                                                                                        .RequestNo = x.r.RequestNo,
                                                                                        .EmployeeId = x.r.EmployeeId,
                                                                                        .EmployeeName = x.r.EmployeeName,
                                                                                        .Branch = x.r.Branch,
                                                                                        .PhotoPath = If(x.emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(x.emp.PhotoPath), ResolveUrl("~/" & x.emp.PhotoPath), ""),
                                                                                        .RequestDateTime = x.r.RequestDateTime,
                                                                                        .PermissionDate = pInfo.pDate,
                                                                                        .Reason = pInfo.pReason,
                                                                                        .PermissionHours = pInfo.pTime,
                                                                                        .Details = pInfo.pNotes,
                                                                                        .Status = x.r.Status,
                                                                                        .UserStatus = sAt.Status,
                                                                                        .ProcessedAt = TimeHelper.FormatDateTime12h(sAt.ProcessedAt),
                                                                                        .ProcessedAtRaw = sAt.ProcessedAt,
                                                                                        .ProcessedBy = sAt.ProcessedBy,
                                                                                        .IsDeletable = isDeletable
                                                                                    }
                                                                                        End Function).ToList()

        ' Filter lists
        ' Pending = Global status is Pending AND the current user hasn't acted yet
        ' History = Global status is not Pending OR the current user has acted
        Dim pendingList As List(Of PermissionGridRow) = displayList.Where(Function(x As PermissionGridRow) x.Status = "Pending" AndAlso (x.UserStatus = "Pending" OrElse x.UserStatus = "Waiting for Manager Approval")).OrderByDescending(Function(x As PermissionGridRow) x.RequestDateTime).ToList()
        Dim processedList As List(Of PermissionGridRow) = displayList.Where(Function(x As PermissionGridRow) (x.Status <> "Pending" OrElse (x.UserStatus <> "Pending" AndAlso x.UserStatus <> "Waiting for Manager Approval")) AndAlso x.UserStatus <> "Hidden").OrderByDescending(Function(x As PermissionGridRow) x.ProcessedAtRaw).ThenByDescending(Function(x As PermissionGridRow) CInt(If(IsNumeric(x.RequestNo), x.RequestNo, "0"))).ThenByDescending(Function(x As PermissionGridRow) x.RequestDateTime).ToList()
        Dim selectedGlobalDate As DateTime
        If txtGlobalDateFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtGlobalDateFilter.Text) AndAlso TryParseDateFilter(txtGlobalDateFilter.Text, selectedGlobalDate) Then
            pendingList = pendingList.Where(Function(x)
                                                Dim gd As DateTime
                                                If TryParseDateFilter(x.PermissionDate, gd) Then
                                                    Return gd.Date = selectedGlobalDate.Date
                                                End If
                                                Return False
                                            End Function).ToList()
            processedList = processedList.Where(Function(x)
                                                    Dim gd As DateTime
                                                    If TryParseDateFilter(x.PermissionDate, gd) Then
                                                        Return gd.Date = selectedGlobalDate.Date
                                                    End If
                                                    Return False
                                                End Function).ToList()
        ElseIf txtGlobalMonthFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtGlobalMonthFilter.Text) Then
            Dim selectedGlobalMonth As DateTime
            If DateTime.TryParseExact(txtGlobalMonthFilter.Text.Trim(), "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, selectedGlobalMonth) Then
                pendingList = pendingList.Where(Function(x)
                                                    Dim gm As DateTime
                                                    If TryParseDateFilter(x.PermissionDate, gm) Then
                                                        Return gm.Year = selectedGlobalMonth.Year AndAlso gm.Month = selectedGlobalMonth.Month
                                                    End If
                                                    Return False
                                                End Function).ToList()
                processedList = processedList.Where(Function(x)
                                                        Dim gm As DateTime
                                                        If TryParseDateFilter(x.PermissionDate, gm) Then
                                                            Return gm.Year = selectedGlobalMonth.Year AndAlso gm.Month = selectedGlobalMonth.Month
                                                        End If
                                                        Return False
                                                    End Function).ToList()
            End If
        End If

        ' Apply History Filters
        If txtSearchHistory IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtSearchHistory.Text.Trim()) Then
            Dim search As String = txtSearchHistory.Text.Trim().ToLower()
            processedList = processedList.Where(Function(x As PermissionGridRow) x.EmployeeName.ToLower().Contains(search) OrElse x.EmployeeId.ToLower().Contains(search) OrElse x.RequestNo.ToLower().Contains(search)).ToList()
        End If

        If txtDateFilter IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtDateFilter.Text) Then
            Dim d As DateTime
            If TryParseDateFilter(txtDateFilter.Text, d) Then
                processedList = processedList.Where(Function(x As PermissionGridRow)
                                                        Dim pd As DateTime
                                                        If TryParseDateFilter(x.PermissionDate, pd) Then
                                                            Return pd.Date = d.Date
                                                        End If
                                                        Return False
                                                    End Function).ToList()
            End If
        ElseIf txtHistoryMonthFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtHistoryMonthFilter.Text) Then
            Dim historyMonth As DateTime
            If DateTime.TryParseExact(txtHistoryMonthFilter.Text.Trim(), "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, historyMonth) Then
                processedList = processedList.Where(Function(x)
                                                        Dim pm As DateTime
                                                        If TryParseDateFilter(x.PermissionDate, pm) Then
                                                            Return pm.Year = historyMonth.Year AndAlso pm.Month = historyMonth.Month
                                                        End If
                                                        Return False
                                                    End Function).ToList()
            End If
        End If

        If txtProcessedByFilter IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtProcessedByFilter.Text.Trim()) Then
            Dim pSearch As String = txtProcessedByFilter.Text.Trim().ToLower()
            processedList = processedList.Where(Function(x As PermissionGridRow) x.ProcessedBy.ToLower().Contains(pSearch)).ToList()
        End If

        ' Update Stats
        litTotalPermissions.Text = pendingList.Count.ToString()
        If lblHistoryTotalCount IsNot Nothing Then lblHistoryTotalCount.Text = processedList.Count.ToString()
        upStats.Update()

        ' Show/Hide Pending Wrapper/Empty Panel
        rpApprovals.DataSource = pendingList
        rpApprovals.DataBind()
        pnlEmptyApprovals.Visible = (pendingList.Count = 0)
        tableApprovalWrapper.Visible = True

        ' Show/Hide History Wrapper/Empty Panel
        If processedList.Count = 0 Then
            pnlEmptyHistory.Visible = True
            tableHistoryWrapper.Visible = False
        Else
            pnlEmptyHistory.Visible = False
            tableHistoryWrapper.Visible = True
            rpApprovalHistory.DataSource = processedList
            rpApprovalHistory.DataBind()
        End If

        upApprovals.Update()
        If upHistory IsNot Nothing Then upHistory.Update()
    End Sub
    Protected Sub GlobalDateFilter_Changed(sender As Object, e As EventArgs)
        BindGrid()
        If upApprovals IsNot Nothing Then upApprovals.Update()
        If upHistory IsNot Nothing Then upHistory.Update()
    End Sub

    Protected Sub btnClearGlobalDateFilter_Click(sender As Object, e As EventArgs)
        If txtGlobalDateFilter IsNot Nothing Then txtGlobalDateFilter.Text = ""
        If txtGlobalMonthFilter IsNot Nothing Then txtGlobalMonthFilter.Text = ""
        BindGrid()
        If upApprovals IsNot Nothing Then upApprovals.Update()
        If upHistory IsNot Nothing Then upHistory.Update()
    End Sub

    Protected Sub FilterHistory_Changed(sender As Object, e As EventArgs)
        BindGrid()
        If upHistory IsNot Nothing Then upHistory.Update()
    End Sub

    Protected Sub btnClearFilter_Click(sender As Object, e As EventArgs)
        If txtSearchHistory IsNot Nothing Then txtSearchHistory.Text = ""
        If txtDateFilter IsNot Nothing Then txtDateFilter.Text = ""
        If txtHistoryMonthFilter IsNot Nothing Then txtHistoryMonthFilter.Text = ""
        If txtProcessedByFilter IsNot Nothing Then txtProcessedByFilter.Text = ""
        BindGrid()
        If upHistory IsNot Nothing Then upHistory.Update()
        upHistoryFilters.Update()
    End Sub

    Private Function GetUserStatusAtStage(r As EmpRequest, emp As Employee, userId As String) As (Status As String, ProcessedAt As DateTime, ProcessedBy As String)
        Dim empDept As String = If(emp IsNot Nothing AndAlso emp.Dept IsNot Nothing, emp.Dept.Trim(), "")
        Dim empBranchStr As String = If(emp IsNot Nothing AndAlso emp.Branch IsNot Nothing, emp.Branch.Trim(), "")
        Dim reqEmpId As String = If(r.EmployeeId, "").Trim()

        Dim isManagerApplying As Boolean = (reqEmpId = "2026260301" OrElse reqEmpId = "2026010402" OrElse reqEmpId = "2025240301" OrElse reqEmpId = "2026060501" OrElse reqEmpId = "2026090202")

        Dim isHydPuneBranch As Boolean = empBranchStr.IndexOf("Hyderabad", StringComparison.OrdinalIgnoreCase) >= 0 OrElse empBranchStr.IndexOf("Pune", StringComparison.OrdinalIgnoreCase) >= 0
        Dim isSalesMainEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Sales", StringComparison.OrdinalIgnoreCase) AndAlso Not isHydPuneBranch
        Dim isSalesHydPuneEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Sales", StringComparison.OrdinalIgnoreCase) AndAlso isHydPuneBranch
        Dim isSalesBranchEmp As Boolean = False
        Dim isSoftwareEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Software", StringComparison.OrdinalIgnoreCase)
        Dim isServiceMainEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Service Engineer", StringComparison.OrdinalIgnoreCase) AndAlso Not isHydPuneBranch
        Dim isServiceHydPuneEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Service Engineer", StringComparison.OrdinalIgnoreCase) AndAlso isHydPuneBranch
        Dim isServiceBranchEmp As Boolean = False

        If isManagerApplying Then
            If userId = "2026260301" OrElse userId = "2026010402" OrElse userId = "2025240301" OrElse userId = "2026060501" Then
                Return ("Hidden", DateTime.MinValue, "---")
            End If
        ElseIf isSalesMainEmp AndAlso (userId = "2026010402" OrElse userId = "2025240301" OrElse userId = "2026060501") Then
            Return ("Hidden", DateTime.MinValue, "---")
        ElseIf isSalesHydPuneEmp AndAlso (userId = "2026260301" OrElse userId = "2025240301" OrElse userId = "2026060501") Then
            Return ("Hidden", DateTime.MinValue, "---")
        ElseIf isSalesBranchEmp AndAlso (userId = "2026260301" OrElse userId = "2025240301" OrElse userId = "2026060501") Then
            Return ("Hidden", DateTime.MinValue, "---")
        ElseIf isSoftwareEmp AndAlso (userId = "2026260301" OrElse userId = "2026010402" OrElse userId = "2026060501") Then
            Return ("Hidden", DateTime.MinValue, "---")
        ElseIf isServiceMainEmp AndAlso (userId = "2026260301" OrElse userId = "2026010402" OrElse userId = "2025240301") Then
            Return ("Hidden", DateTime.MinValue, "---")
        ElseIf isServiceHydPuneEmp AndAlso (userId = "2026260301" OrElse userId = "2025240301" OrElse userId = "2026060501") Then
            Return ("Hidden", DateTime.MinValue, "---")
        ElseIf isServiceBranchEmp AndAlso (userId = "2026260301" OrElse userId = "2026060501" OrElse userId = "2025240301") Then
            Return ("Hidden", DateTime.MinValue, "---")
        ElseIf Not isSalesMainEmp AndAlso Not isSalesHydPuneEmp AndAlso Not isSalesBranchEmp AndAlso Not isSoftwareEmp AndAlso Not isServiceMainEmp AndAlso Not isServiceHydPuneEmp AndAlso Not isServiceBranchEmp AndAlso (userId = "2026260301" OrElse userId = "2026010402" OrElse userId = "2025240301" OrElse userId = "2026060501") Then
            Return ("Hidden", DateTime.MinValue, "---")
        End If

        ' Early exit: if request is already finalized (Approved/Rejected), show that status globally
        If r.Status <> "Pending" Then
            Dim dt As DateTime = DateTime.MinValue
            If Not String.IsNullOrEmpty(r.ApprovedAt) Then
                Dim formats() As String = {"dd-MM-yyyy hh:mm:ss tt", "dd-MM-yyyy hh:mm tt", "dd-MM-yyyy h:mm:ss tt", "dd-MM-yyyy h:mm tt", "dd/MM/yyyy hh:mm:ss tt", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm:ss", "dd-MM-yyyy HH:mm:ss", "dd-MM-yyyy HH:mm"}
                If Not DateTime.TryParseExact(r.ApprovedAt, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                    DateTime.TryParse(r.ApprovedAt, dt)
                End If
            End If
            Return (r.Status, dt, If(String.IsNullOrEmpty(r.ApprovedBy), "---", r.ApprovedBy))
        End If

        Dim formats2() As String = {"dd-MM-yyyy hh:mm:ss tt", "dd-MM-yyyy hh:mm tt", "dd-MM-yyyy h:mm:ss tt", "dd-MM-yyyy h:mm tt", "dd/MM/yyyy hh:mm:ss tt", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm:ss", "dd-MM-yyyy HH:mm:ss", "dd-MM-yyyy HH:mm"}

        Dim stages = {
            New With {.Status = r.Stage1Status, .By = r.Stage1By, .At = r.Stage1At},
            New With {.Status = r.Stage2Status, .By = r.Stage2By, .At = r.Stage2At},
            New With {.Status = r.Stage3Status, .By = r.Stage3By, .At = r.Stage3At},
            New With {.Status = r.Stage4Status, .By = r.Stage4By, .At = r.Stage4At},
            New With {.Status = r.Stage5Status, .By = r.Stage5By, .At = r.Stage5At}
        }

        If isManagerApplying Then
            If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                Return ("Pending", DateTime.MinValue, "---")
            Else
                Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
                If actStage IsNot Nothing Then
                    Dim dt As DateTime = DateTime.MinValue
                    If Not String.IsNullOrEmpty(actStage.At) Then
                        If Not DateTime.TryParseExact(actStage.At, formats2, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                            DateTime.TryParse(actStage.At, dt)
                        End If
                    End If
                    Return (actStage.Status, dt, actStage.By)
                Else
                    Return ("Pending", DateTime.MinValue, "---")
                End If
            End If
        ElseIf isSalesMainEmp Then
            If userId = "2026260301" Then
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Pending", DateTime.MinValue, "---")
                Else
                    Dim dt As DateTime = DateTime.MinValue
                    If Not String.IsNullOrEmpty(r.Stage1At) Then
                        If Not DateTime.TryParseExact(r.Stage1At, formats2, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                            DateTime.TryParse(r.Stage1At, dt)
                        End If
                    End If
                    Return (r.Stage1Status, dt, r.Stage1By)
                End If
            Else
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Waiting for Manager Approval", DateTime.MinValue, "---")
                Else
                    Return ("Pending", DateTime.MinValue, "---")
                End If
            End If
        ElseIf isSalesHydPuneEmp Then
            If userId = "2026010402" Then
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Pending", DateTime.MinValue, "---")
                Else
                    Dim dt As DateTime = DateTime.MinValue
                    If Not String.IsNullOrEmpty(r.Stage1At) Then
                        If Not DateTime.TryParseExact(r.Stage1At, formats2, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then DateTime.TryParse(r.Stage1At, dt)
                    End If
                    Return (r.Stage1Status, dt, r.Stage1By)
                End If
            Else
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Waiting for Manager Approval", DateTime.MinValue, "---")
                Else
                    Return ("Pending", DateTime.MinValue, "---")
                End If
            End If
        ElseIf isSalesBranchEmp Then
            If userId = "2026010402" Then
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Pending", DateTime.MinValue, "---")
                Else
                    Dim dt As DateTime = DateTime.MinValue
                    If Not String.IsNullOrEmpty(r.Stage1At) Then
                        If Not DateTime.TryParseExact(r.Stage1At, formats2, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                            DateTime.TryParse(r.Stage1At, dt)
                        End If
                    End If
                    Return (r.Stage1Status, dt, r.Stage1By)
                End If
            Else
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Waiting for Manager Approval", DateTime.MinValue, "---")
                Else
                    Return ("Pending", DateTime.MinValue, "---")
                End If
            End If
        ElseIf isSoftwareEmp Then
            If userId = "2025240301" Then
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Pending", DateTime.MinValue, "---")
                Else
                    Dim dt As DateTime = DateTime.MinValue
                    If Not String.IsNullOrEmpty(r.Stage1At) Then
                        If Not DateTime.TryParseExact(r.Stage1At, formats2, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                            DateTime.TryParse(r.Stage1At, dt)
                        End If
                    End If
                    Return (r.Stage1Status, dt, r.Stage1By)
                End If
            Else
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Waiting for Manager Approval", DateTime.MinValue, "---")
                Else
                    Return ("Pending", DateTime.MinValue, "---")
                End If
            End If
        ElseIf isServiceMainEmp Then
            If userId = "2026060501" Then
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Pending", DateTime.MinValue, "---")
                Else
                    Dim dt As DateTime = DateTime.MinValue
                    If Not String.IsNullOrEmpty(r.Stage1At) Then
                        If Not DateTime.TryParseExact(r.Stage1At, formats2, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                            DateTime.TryParse(r.Stage1At, dt)
                        End If
                    End If
                    Return (r.Stage1Status, dt, r.Stage1By)
                End If
            Else
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Waiting for Manager Approval", DateTime.MinValue, "---")
                Else
                    Return ("Pending", DateTime.MinValue, "---")
                End If
            End If
        ElseIf isServiceHydPuneEmp Then
            If userId = "2026010402" Then
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Pending", DateTime.MinValue, "---")
                Else
                    Dim dt As DateTime = DateTime.MinValue
                    If Not String.IsNullOrEmpty(r.Stage1At) Then
                        If Not DateTime.TryParseExact(r.Stage1At, formats2, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then DateTime.TryParse(r.Stage1At, dt)
                    End If
                    Return (r.Stage1Status, dt, r.Stage1By)
                End If
            Else
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Waiting for Manager Approval", DateTime.MinValue, "---")
                Else
                    Return ("Pending", DateTime.MinValue, "---")
                End If
            End If
        ElseIf isServiceBranchEmp Then
            If userId = "2026010402" Then
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Pending", DateTime.MinValue, "---")
                Else
                    Dim dt As DateTime = DateTime.MinValue
                    If Not String.IsNullOrEmpty(r.Stage1At) Then
                        If Not DateTime.TryParseExact(r.Stage1At, formats2, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                            DateTime.TryParse(r.Stage1At, dt)
                        End If
                    End If
                    Return (r.Stage1Status, dt, r.Stage1By)
                End If
            Else
                If String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending" Then
                    Return ("Waiting for Manager Approval", DateTime.MinValue, "---")
                Else
                    Return ("Pending", DateTime.MinValue, "---")
                End If
            End If
        Else
            Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
            If actStage IsNot Nothing Then
                Dim dt As DateTime = DateTime.MinValue
                If Not String.IsNullOrEmpty(actStage.At) Then
                    If Not DateTime.TryParseExact(actStage.At, formats2, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                        DateTime.TryParse(actStage.At, dt)
                    End If
                End If
                Return (actStage.Status, dt, actStage.By)
            End If
        End If

        Return ("Pending", DateTime.MinValue, "---")
    End Function

    Private Function ParsePermissionDetails(details As String) As (pDate As String, pReason As String, pTime As String, pNotes As String)
        Dim pDate As String = ""
        Dim pReason As String = ""
        Dim pTime As String = ""
        Dim pNotes As String = ""
        Dim pType As String = ""

        If Not String.IsNullOrEmpty(details) AndAlso details.Contains("Date: ") Then
            Try
                Dim parts = details.Split(New String() {", "}, StringSplitOptions.None)
                Dim fromTime As String = ""
                Dim toTime As String = ""
                For Each part In parts
                    If part.StartsWith("Type: ") Then pType = part.Replace("Type: ", "").Trim()
                    If part.StartsWith("Date: ") Then pDate = part.Replace("Date: ", "").Trim()
                    If part.StartsWith("Reason: ") Then pReason = part.Replace("Reason: ", "").Trim()
                    If part.StartsWith("Time: ") Then pTime = part.Replace("Time: ", "").Trim()
                    If part.StartsWith("From: ") Then fromTime = part.Replace("From: ", "").Trim()
                    If part.StartsWith("To: ") Then toTime = part.Replace("To: ", "").Trim()
                    If part.StartsWith("Notes: ") Then pNotes = part.Replace("Notes: ", "").Trim()
                Next
                If String.IsNullOrEmpty(pReason) AndAlso Not String.IsNullOrEmpty(pType) Then
                    pReason = pType
                End If
                If Not String.IsNullOrEmpty(fromTime) AndAlso Not String.IsNullOrEmpty(toTime) Then
                    pTime = fromTime & " to " & toTime
                    Try
                        Dim dt1, dt2 As DateTime
                        If DateTime.TryParse(fromTime, dt1) AndAlso DateTime.TryParse(toTime, dt2) Then
                            Dim diff = dt2 - dt1
                            If diff.TotalMinutes < 0 Then diff = diff.Add(TimeSpan.FromDays(1))
                            Dim totalMins = CInt(diff.TotalMinutes)
                            Dim durationStr As String = ""
                            If totalMins >= 60 Then
                                Dim hrs = totalMins \ 60
                                Dim mins = totalMins Mod 60
                                durationStr = hrs & " Hr" & If(hrs > 1, "s", "")
                                If mins > 0 Then durationStr &= " " & mins & " Min" & If(mins > 1, "s", "")
                            Else
                                durationStr = totalMins & " Min" & If(totalMins > 1, "s", "")
                            End If
                            pTime &= "<br/><span style='font-size:0.75rem; color:#64748b; font-weight:600; background:#f1f5f9; padding:2px 6px; border-radius:4px; display:inline-block; margin-top:4px;'>" & durationStr & "</span>"
                        End If
                    Catch ex As Exception
                    End Try
                ElseIf Not String.IsNullOrEmpty(fromTime) Then
                    pTime = fromTime
                End If
            Catch
                pNotes = details
            End Try
        Else
            pNotes = details
        End If

        Return (pDate, pReason, pTime, pNotes)
    End Function

    ' Helper class for typed GridView binding
    Private Class PermissionGridRow
        Public Property QueryReason As String
        Public Property RequestNo As String
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property Branch As String
        Public Property PhotoPath As String
        Public Property RequestDateTime As String
        Public Property PermissionDate As String
        Public Property Reason As String
        Public Property PermissionHours As String
        Public Property Details As String
        Public Property Status As String
        Public Property UserStatus As String
        Public Property ProcessedAt As String
        Public Property ProcessedAtRaw As DateTime
        Public Property ProcessedBy As String
        Public Property IsDeletable As Boolean
    End Class

    Private Class StageHistoryItem
        Public Property AvatarBg As String
        Public Property AvatarTxt As String
        Public Property StageLabel As String
        Public Property StageName As String
        Public Property StatusClass As String
        Public Property StatusText As String
    End Class

    Protected Sub Repeater_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        If e.CommandName = "ShowModal" Then
            Dim reqNo As String = CStr(e.CommandArgument)
            hfSelectedReqNo.Value = reqNo
            PopulateModal(reqNo)
            upModal.Update()

            ' Show modal via JS
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenModal", "showApprovalModal();", True)
        ElseIf e.CommandName = "ApproveReq" Then
            ' Direct approval from grid
            Dim reqNo As String = CStr(e.CommandArgument)
            ProcessApproval(reqNo)
        ElseIf e.CommandName = "RejectReq" Then
            ' Direct rejection from grid
            Dim reqNo As String = CStr(e.CommandArgument)
            ProcessRejection(reqNo)
        ElseIf e.CommandName = "ShowHistoryModal" Then
            Dim reqNo As String = CStr(e.CommandArgument)
            PopulateHistoryModal(reqNo)
            upModal.Update()

            ' Show history modal via JS
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenHistoryModal", "showHistoryModal();", True)
        ElseIf e.CommandName = "DeleteReq" Then
            ' Delete request from grid
            Dim reqNo As String = CStr(e.CommandArgument)
            ProcessDeletion(reqNo)
        End If
    End Sub

    Private Sub ProcessDeletion(reqNo As String)
        empAttendance.InitializeData()
        Dim req = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Permission")
        If req IsNot Nothing Then
            RemoveAttendanceRecord(req)
            empAttendance.EmpRequests.Remove(req)
            empAttendance.SaveRequestsToFile()

            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "DelSuccess", "alert('Request deleted successfully!');", True)
        End If
    End Sub

    Private Sub PopulateModal(reqNo As String)
        empAttendance.InitializeData()
        Dim req As EmpRequest = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Permission")
        If req Is Nothing Then Return

        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(),
                                      If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))
        Dim isAdmin As Boolean = UserHelper.IsAdmin(currentUserId)

        ' Set stage statuses - Current turn logic:
        ' Helper to check if a stage is pending (including null/empty)
        Dim isP1 = String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending"
        Dim isP2 = String.IsNullOrEmpty(req.Stage2Status) OrElse req.Stage2Status = "Pending"
        Dim isP3 = String.IsNullOrEmpty(req.Stage3Status) OrElse req.Stage3Status = "Pending"
        Dim isP4 = String.IsNullOrEmpty(req.Stage4Status) OrElse req.Stage4Status = "Pending"
        Dim isP5 = String.IsNullOrEmpty(req.Stage5Status) OrElse req.Stage5Status = "Pending"

        ' Set stage statuses - Restricted to specific users
        UpdateStageUI(1, req.Stage1Status, req.Stage1By, req.Stage1At, (currentUserId = "peter") AndAlso isP1)
        UpdateStageUI(2, req.Stage2Status, req.Stage2By, req.Stage2At, (currentUserId = "hrfdyl") AndAlso isP2)
        UpdateStageUI(3, req.Stage3Status, req.Stage3By, req.Stage3At, (currentUserId = "divya28k") AndAlso isP3)
        UpdateStageUI(4, req.Stage4Status, req.Stage4By, req.Stage4At, (currentUserId = "gopal28k") AndAlso isP4)
        UpdateStageUI(5, req.Stage5Status, req.Stage5By, req.Stage5At, (currentUserId = "rajafdyl") AndAlso isP5)

        ' Progress badge
        Dim approvedCount As Integer = 0
        If req.Stage1Status = "Approved" Then approvedCount += 1
        If req.Stage2Status = "Approved" Then approvedCount += 1
        If req.Stage3Status = "Approved" Then approvedCount += 1
        If req.Stage4Status = "Approved" Then approvedCount += 1
        If req.Stage5Status = "Approved" Then approvedCount += 1

        lblProgress.Text = String.Format("{0} / 5 STEPS COMPLETED", approvedCount)
        upModal.Update()
    End Sub

    Private Sub PopulateHistoryModal(reqNo As String)
        empAttendance.InitializeData()
        Dim req As EmpRequest = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Permission")
        If req Is Nothing Then Return

        Dim pInfo = ParsePermissionDetails(req.Details)

        lblHistReqNo.Text = req.RequestNo
        lblHistEmpName.Text = req.EmployeeName
        lblHistDate.Text = pInfo.pDate
        lblHistHours.Text = pInfo.pTime
        lblHistReason.Text = pInfo.pReason
        lblHistDetails.Text = pInfo.pNotes

        ' Populate Stages Repeater - ONLY show Approved or Rejected stages
        Dim stages As New List(Of StageHistoryItem)()

        ' Stage 1: Peter
        If Not String.IsNullOrEmpty(req.Stage1Status) AndAlso req.Stage1Status <> "Pending" Then
            stages.Add(CreateStageItem("Primary Report", "manager", "M", "#3b82f6", req.Stage1Status, req.Stage1By, req.Stage1At))
        End If

        ' Stage 2: HR Manager
        If Not String.IsNullOrEmpty(req.Stage2Status) AndAlso req.Stage2Status <> "Pending" Then
            stages.Add(CreateStageItem("Secondary Report", "HRFDYL", "H", "#ec4899", req.Stage2Status, req.Stage2By, req.Stage2At))
        End If

        ' Stage 3: Divya (MD)
        If Not String.IsNullOrEmpty(req.Stage3Status) AndAlso req.Stage3Status <> "Pending" Then
            stages.Add(CreateStageItem("Management Approval", "divya28k (MD)", "D", "#8b5cf6", req.Stage3Status, req.Stage3By, req.Stage3At))
        End If

        ' Stage 4: Gopal (MD)
        If Not String.IsNullOrEmpty(req.Stage4Status) AndAlso req.Stage4Status <> "Pending" Then
            stages.Add(CreateStageItem("Executive Approval", "Gopal28k (MD)", "G", "#f59e0b", req.Stage4Status, req.Stage4By, req.Stage4At))
        End If

        ' Stage 5: Raja (Department Head)
        If Not String.IsNullOrEmpty(req.Stage5Status) AndAlso req.Stage5Status <> "Pending" Then
            stages.Add(CreateStageItem("HOD Approval", "Rajafdyl (Department Head)", "R", "#10b981", req.Stage5Status, req.Stage5By, req.Stage5At))
        End If

        rptHistoryStages.DataSource = stages
        rptHistoryStages.DataBind()

        upModal.Update()
    End Sub

    Private Function CreateStageItem(label As String, name As String, initial As String, color As String, status As String, [by] As String, at As String) As StageHistoryItem
        Dim item As New StageHistoryItem()
        item.StageLabel = label
        item.StageName = name
        item.AvatarTxt = initial
        item.AvatarBg = color

        item.StatusClass = status.ToLower()
        item.StatusText = status & " by " & [by] & " at " & at
        If status = "Approved" Then item.AvatarBg = "#10b981"
        If status = "Rejected" Then item.AvatarBg = "#ef4444"

        Return item
    End Function

    Private Sub UpdateStageUI(level As Integer, status As String, approvedBy As String, approvedAt As String, canApprove As Boolean)
        Dim btnAccept = DirectCast(upModal.FindControl("btnAcceptL" & level), LinkButton)
        Dim btnReject = DirectCast(upModal.FindControl("btnRejectL" & level), LinkButton)
        Dim lblStatus = DirectCast(upModal.FindControl("lblStatusL" & level), Label)
        Dim pnlAvatar = DirectCast(upModal.FindControl("pnlLevel" & level & "Status"), Panel)

        ' Reset to defaults first
        btnAccept.Visible = True
        btnReject.Visible = True
        lblStatus.Visible = False
        lblStatus.Text = ""
        If pnlAvatar IsNot Nothing Then
            Select Case level
                Case 1 : pnlAvatar.Style("background") = "#3b82f6"
                Case 2 : pnlAvatar.Style("background") = "#ec4899"
                Case 3 : pnlAvatar.Style("background") = "#8b5cf6"
                Case 4 : pnlAvatar.Style("background") = "#f59e0b"
                Case 5 : pnlAvatar.Style("background") = "#10b981"
            End Select
        End If

        If status = "Approved" Then
            btnAccept.Visible = False
            btnReject.Visible = False
            lblStatus.Visible = True
            lblStatus.Text = "Approved by " & approvedBy & "<br/>" & TimeHelper.FormatDateTime12h(approvedAt)
            lblStatus.CssClass = "status-text status-approved"
            If pnlAvatar IsNot Nothing Then pnlAvatar.Style("background") = "#10b981" ' Green
        ElseIf status = "Rejected" Then
            btnAccept.Visible = False
            btnReject.Visible = False
            lblStatus.Visible = True
            lblStatus.Text = "Rejected by " & approvedBy & "<br/>" & TimeHelper.FormatDateTime12h(approvedAt)
            lblStatus.CssClass = "status-text status-rejected"
            If pnlAvatar IsNot Nothing Then pnlAvatar.Style("background") = "#ef4444" ' Red
        Else
            ' Pending
            ' Enable/Disable based on flow
            btnAccept.Enabled = canApprove
            btnReject.Enabled = canApprove
            If Not canApprove Then
                btnAccept.CssClass = "btn-mini btn-mini-disabled"
                btnReject.CssClass = "btn-mini btn-mini-disabled"
            Else
                btnAccept.CssClass = "btn-mini btn-mini-accept"
                btnReject.CssClass = "btn-mini btn-mini-reject"
            End If
        End If
    End Sub

    Protected Sub StageApproval_Command(sender As Object, e As CommandEventArgs)
        Dim reqNo As String = hfSelectedReqNo.Value
        Dim cmd As String = CStr(e.CommandName) ' AcceptL1, RejectL1, etc.
        Dim level As Integer = Integer.Parse(cmd.Substring(cmd.Length - 1))
        Dim isAccept As Boolean = cmd.StartsWith("Accept")

        empAttendance.InitializeData()
        Dim req As EmpRequest = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Permission")
        If req IsNot Nothing Then
            Dim status As String = If(isAccept, "Approved", "Rejected")
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "HRFDYL")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")

            Select Case level
                Case 1 : req.Stage1Status = status : req.Stage1By = adminName : req.Stage1At = timeNow
                Case 2 : req.Stage2Status = status : req.Stage2By = adminName : req.Stage2At = timeNow
                Case 3 : req.Stage3Status = status : req.Stage3By = adminName : req.Stage3At = timeNow
                Case 4 : req.Stage4Status = status : req.Stage4By = adminName : req.Stage4At = timeNow
                Case 5 : req.Stage5Status = status : req.Stage5By = adminName : req.Stage5At = timeNow
            End Select

            ' Immediate finalization: Any decision finalized the request globally
            If Not isAccept Then
                req.Status = "Rejected"
                req.ApprovedBy = adminName
                req.ApprovedAt = timeNow
                RemoveAttendanceRecord(req)
            Else
                req.Status = "Approved"
                req.ApprovedBy = adminName
                req.ApprovedAt = timeNow
                FinalizeApproval(req)
            End If

            ' Close modal on final decision
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)

            empAttendance.SaveRequestsToFile()

            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
        End If
    End Sub

    Private Sub FinalizeApproval(req As EmpRequest)
        ' Logic for Permission Finalization
        Dim pDate As DateTime = DateTime.MinValue
        Dim pReason As String = "Permission"
        Dim pNotes As String = ""
        Dim pFrom As String = "09:00"
        Dim pTo As String = "13:00"
        Dim hOut As Integer = 4
        Dim pTimeRange As String = ""
        Dim pType As String = ""

        If req.Details.Contains("Date: ") Then
            Try
                Dim detailsParts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                For Each part In detailsParts
                    If part.StartsWith("Type: ") Then pType = part.Replace("Type: ", "").Trim()
                    If part.StartsWith("Date: ") Then ApprovalDateHelper.TryParseDateToken(part.Replace("Date: ", "").Trim(), pDate)
                    If part.StartsWith("Reason: ") Then pReason = part.Replace("Reason: ", "").Trim()
                    If part.StartsWith("From: ") Then pFrom = part.Replace("From: ", "").Trim()
                    If part.StartsWith("To: ") Then pTo = part.Replace("To: ", "").Trim()
                    If part.StartsWith("Time: ") Then
                        Dim timeStr = part.Replace("Time: ", "").Trim()
                        If timeStr.Contains(" to ") Then
                            Dim tParts = timeStr.Split(New String() {" to "}, StringSplitOptions.None)
                            pFrom = tParts(0).Trim()
                            pTo = tParts(1).Trim()
                        End If
                    End If
                Next
                If String.IsNullOrEmpty(pReason) AndAlso Not String.IsNullOrEmpty(pType) Then
                    pReason = pType
                End If
                If Not String.IsNullOrEmpty(pFrom) AndAlso Not String.IsNullOrEmpty(pTo) Then
                    Dim dtStart, dtEnd As DateTime
                    If DateTime.TryParse(pFrom, dtStart) AndAlso DateTime.TryParse(pTo, dtEnd) Then
                        Dim diff = dtEnd - dtStart
                        If diff.TotalHours < 0 Then diff = diff.Add(TimeSpan.FromDays(1))
                        hOut = CInt(Math.Ceiling(diff.TotalHours))
                        pTimeRange = pFrom & " to " & pTo
                    End If
                End If
            Catch
            End Try
        End If

        If pDate = DateTime.MinValue Then
            ApprovalDateHelper.TryExtractDateAfterLabel(req.Details, "Date:", pDate)
        End If
        If pDate = DateTime.MinValue Then pDate = DateTime.Now.Date

        Attendance.LoadDataFromFile()
        Dim existingIndex As Integer = Attendance.AttendanceData.FindIndex(Function(r) r IsNot Nothing AndAlso (r.EmployeeId IsNot Nothing AndAlso r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = pDate.Date))

        Dim record As AttendanceRecord
        If existingIndex >= 0 Then
            record = Attendance.AttendanceData(existingIndex)
        Else
            record = New AttendanceRecord With {
                .EmployeeId = req.EmployeeId,
                .AttendanceDate = pDate.Date
            }
            Attendance.AttendanceData.Add(record)
        End If

        record.Status = "halfday"
        record.HalfDayReason = pReason & If(String.IsNullOrEmpty(pNotes), "", " (" & pNotes & ")")

        record.PermissionHours = If(String.IsNullOrEmpty(pTimeRange), hOut.ToString(), pTimeRange)
        record.RequestNo = req.RequestNo
        record.RequestedOn = req.RequestDateTime
        record.PermissionReason = pReason
        record.PermissionNotes = pNotes
        record.ApprovedBy = req.ApprovedBy
        record.ApprovedByDesignation = "Management/HOD"
        record.ApprovedAt = req.ApprovedAt

        Attendance.SaveDataToFile()
        empAttendance.SaveRequestsToFile()
    End Sub

    Private Sub ProcessApproval(reqNo As String)
        empAttendance.InitializeData()
        Dim req As EmpRequest = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Permission")
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")
            Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

            If currentUserId = "2026260301" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501" OrElse currentUserId = "2026010402" Then
                ' Manager approves â†’ set Stage1 AND finalize immediately
                req.Stage1Status = "Approved"
                req.Stage1By = adminName
                req.Stage1At = timeNow
                    empAttendance.SaveRequestsToFile()
                empAttendance.SaveRequestsToFile()
            Else
                req.Status = "Approved"
                req.ApprovedBy = adminName
                req.ApprovedAt = timeNow
                If String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending" Then
                    req.Stage1Status = "Approved" : req.Stage1By = adminName : req.Stage1At = timeNow
                End If
                FinalizeApproval(req)
                empAttendance.SaveRequestsToFile()
            End If

            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
        End If
    End Sub

    Private Sub ProcessRejection(reqNo As String)
        empAttendance.InitializeData()
        Dim req As EmpRequest = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Permission")
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")
            Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

            req.Status = "Rejected"
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow
            If String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending" Then
                req.Stage1Status = "Rejected" : req.Stage1By = adminName : req.Stage1At = timeNow
            End If
            RemoveAttendanceRecord(req)
            empAttendance.SaveRequestsToFile()

            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
        End If
    End Sub

    Private Sub RemoveAttendanceRecord(req As EmpRequest)
        If req Is Nothing Then Return
        Dim pDate As DateTime = DateTime.MinValue

        If Not String.IsNullOrEmpty(req.Details) AndAlso req.Details.Contains("Date: ") Then
            Try
                Dim detailsParts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                For Each part In detailsParts
                    If part.StartsWith("Date: ") Then ApprovalDateHelper.TryParseDateToken(part.Replace("Date: ", "").Trim(), pDate)
                Next
            Catch
            End Try
        End If

        If pDate = DateTime.MinValue Then
            ApprovalDateHelper.TryExtractDateAfterLabel(req.Details, "Date:", pDate)
        End If

        Attendance.LoadDataFromFile()
        Dim dataChanged As Boolean = False

        ' Try to find by RequestNo first
        Dim existingIndex As Integer = -1
        If Not String.IsNullOrEmpty(req.RequestNo) Then
            existingIndex = Attendance.AttendanceData.FindIndex(Function(r) r IsNot Nothing AndAlso (r.EmployeeId IsNot Nothing AndAlso r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso r.RequestNo = req.RequestNo))
        End If

        ' Fallback to date
        If existingIndex = -1 AndAlso pDate <> DateTime.MinValue Then
            existingIndex = Attendance.AttendanceData.FindIndex(Function(r) r IsNot Nothing AndAlso (r.EmployeeId IsNot Nothing AndAlso r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = pDate.Date AndAlso r.Status = "halfday"))
        End If

        If existingIndex >= 0 Then
            Attendance.AttendanceData.RemoveAt(existingIndex)
            dataChanged = True
        End If

        If dataChanged Then
            Attendance.SaveDataToFile()
        End If
    End Sub



    Protected Sub btnCloseModal_Click(sender As Object, e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
    End Sub

    Protected Sub btnCloseHistory_Click(sender As Object, e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseHistoryModal", "closeHistoryModal();", True)
    End Sub
End Class












