Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI.WebControls
Imports System.Web.UI.HtmlControls

Partial Public Class MissedApproval
    Inherits System.Web.UI.Page

    ' Control Declarations (Only for those missed by the designer)
    Protected pnlSummaryView As Panel
    Protected pnlApprovalFlow As Panel
    Protected lblModalTitle As Label
    Protected lblSummaryDate As Label
    Protected lblSummaryReqNo As Label
    Protected lblSummaryIn As Label
    Protected lblSummaryOut As Label
    Protected lblSummaryReason As Label
    Protected lblSummaryProcessedBy As Label
    Protected lblSummaryProcessedAt As Label
    Protected lblFinalStatusText As Label
    Protected divStatusBanner As HtmlGenericControl
    Protected iStatusIcon As HtmlGenericControl
    Protected txtSearchHistory As TextBox
    Protected txtDateFilter As TextBox
    Protected txtHistoryMonthFilter As TextBox
    Protected txtProcessedByFilter As TextBox
    Protected txtGlobalDateFilter As TextBox
    Protected txtGlobalMonthFilter As TextBox
    Protected lblHistoryTotalCount As Label

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        ApplyFilterInputAttributes()

        If Not IsPostBack Then
            BindGrid()
        End If
    End Sub

    Private Sub ApplyFilterInputAttributes()
        ConfigureDateFilter(txtGlobalDateFilter)
        ConfigureDateFilter(txtDateFilter)

        If txtGlobalMonthFilter IsNot Nothing Then
            txtGlobalMonthFilter.Attributes("type") = "month"
        End If
        If txtHistoryMonthFilter IsNot Nothing Then
            txtHistoryMonthFilter.Attributes("type") = "month"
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
        ApplyFilterInputAttributes()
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
        ' Refresh mock data manually to get the latest json objects
        Attendance.InitializeData() ' Loads actual employees from DB
        empAttendance.LoadRequestsFromFile() ' Loads requests from JSON

        ' Fetch all requests
        Dim allReqs = empAttendance.MissedLogRequests.ToList()

        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(),
                                      If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

        ' Join with employee data to get names
        Dim displayList = (From req In allReqs
                          Join emp In Attendance.Employees On req.EmployeeId Equals emp.Id
                          Let actualRecord = Attendance.AttendanceData.FirstOrDefault(Function(rad) rad.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso rad.AttendanceDate.Date = req.AttendanceDate.Date)
                          Let statusInfo = GetUserStatusInfo(req, currentUserId)
                          Let isDeletable = ((DateTime.Now - req.RequestDate).TotalDays <= 3.0) OrElse ((DateTime.Now - req.AttendanceDate).TotalDays <= 3.0)
                          Select New With {
                              .QueryReason = req.QueryReason,
                              .Id = req.Id,
                              .RequestNo = req.RequestNo,
                              .EmployeeId = req.EmployeeId,
                              .EmployeeName = emp.Name,
                              .Branch = emp.Branch,
                              .AttendanceDate = req.AttendanceDate,
                              .CurrentInTime = TimeHelper.FormatTime12h(If(String.IsNullOrEmpty(req.CurrentInTime) OrElse req.CurrentInTime = "-", If(actualRecord IsNot Nothing, actualRecord.InTime, "-"), req.CurrentInTime)),
                              .MissedOutTime = TimeHelper.FormatTime12h(req.MissedOutTime),
                              .Reason = req.Reason,
                              .RequestDate = req.RequestDate,
                              .Status = req.Status,
                              .UserStatus = statusInfo.Status,
                              .ProcessedAt = TimeHelper.FormatDateTime12h(statusInfo.ProcessedAt),
                              .ProcessedAtRaw = statusInfo.ProcessedAt,
                              .ProcessedBy = statusInfo.ProcessedBy,
                              .PhotoPath = If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)),
                              .IsDeletable = isDeletable
                          }).ToList()

        ' Split lists
        ' Pending = Global status is Pending AND the current user hasn't acted yet
        ' History = Global status is not Pending OR the current user has acted
        Dim pendingList = displayList.Where(Function(x) x.Status = "Pending" AndAlso x.UserStatus = "Pending").OrderByDescending(Function(x) x.RequestDate).ToList()
        Dim processedList = displayList.Where(Function(x) x.Status <> "Pending" OrElse x.UserStatus <> "Pending").OrderByDescending(Function(x) x.ProcessedAtRaw).ToList()

        Dim selectedGlobalDate As DateTime
        If txtGlobalDateFilter IsNot Nothing AndAlso TryParseDateFilter(txtGlobalDateFilter.Text, selectedGlobalDate) Then
            pendingList = pendingList.Where(Function(x) x.AttendanceDate.Date = selectedGlobalDate.Date).ToList()
            processedList = processedList.Where(Function(x) x.AttendanceDate.Date = selectedGlobalDate.Date).ToList()
        ElseIf txtGlobalMonthFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtGlobalMonthFilter.Text) Then
            Dim selectedMonth As DateTime
            If DateTime.TryParseExact(txtGlobalMonthFilter.Text.Trim(), "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, selectedMonth) Then
                pendingList = pendingList.Where(Function(x) x.AttendanceDate.Year = selectedMonth.Year AndAlso x.AttendanceDate.Month = selectedMonth.Month).ToList()
                processedList = processedList.Where(Function(x) x.AttendanceDate.Year = selectedMonth.Year AndAlso x.AttendanceDate.Month = selectedMonth.Month).ToList()
            End If
        End If

        ' Apply History Filters
        If txtSearchHistory IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtSearchHistory.Text.Trim()) Then
            Dim search = txtSearchHistory.Text.Trim().ToLower()
            processedList = processedList.Where(Function(x) x.EmployeeName.ToLower().Contains(search) OrElse x.EmployeeId.ToLower().Contains(search) OrElse x.RequestNo.ToLower().Contains(search)).ToList()
        End If

        If txtDateFilter IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtDateFilter.Text) Then
            Dim d As DateTime
            If TryParseDateFilter(txtDateFilter.Text, d) Then
                processedList = processedList.Where(Function(x) x.AttendanceDate.Date = d.Date).ToList()
            End If
        ElseIf txtHistoryMonthFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtHistoryMonthFilter.Text) Then
            Dim historyMonth As DateTime
            If DateTime.TryParseExact(txtHistoryMonthFilter.Text.Trim(), "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, historyMonth) Then
                processedList = processedList.Where(Function(x) x.AttendanceDate.Year = historyMonth.Year AndAlso x.AttendanceDate.Month = historyMonth.Month).ToList()
            End If
        End If

        If txtProcessedByFilter IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtProcessedByFilter.Text.Trim()) Then
            Dim pSearch = txtProcessedByFilter.Text.Trim().ToLower()
            processedList = processedList.Where(Function(x) x.ProcessedBy.ToLower().Contains(pSearch)).ToList()
        End If

        rpApprovals.DataSource = pendingList
        rpApprovals.DataBind()
        pnlEmptyApprovals.Visible = (pendingList.Count = 0)
        tableApprovalWrapper.Visible = True

        rpApprovalHistory.DataSource = processedList
        rpApprovalHistory.DataBind()
        pnlEmptyHistory.Visible = (processedList.Count = 0)
        tableHistoryWrapper.Visible = (processedList.Count > 0)

        ' Update Stats
        If lblTotalRequests IsNot Nothing Then lblTotalRequests.Text = pendingList.Count.ToString()
        If lblHistoryTotalCount IsNot Nothing Then lblHistoryTotalCount.Text = processedList.Count.ToString()

        upApprovals.Update()
        If upHistory IsNot Nothing Then upHistory.Update()
    End Sub

    Protected Sub FilterHistory_Changed(sender As Object, e As EventArgs)
        BindGrid()
    End Sub

    Protected Sub GlobalDateFilter_Changed(sender As Object, e As EventArgs)
        BindGrid()
    End Sub

    Protected Sub btnClearFilter_Click(sender As Object, e As EventArgs)
        If txtSearchHistory IsNot Nothing Then txtSearchHistory.Text = ""
        If txtDateFilter IsNot Nothing Then txtDateFilter.Text = ""
        If txtHistoryMonthFilter IsNot Nothing Then txtHistoryMonthFilter.Text = ""
        If txtProcessedByFilter IsNot Nothing Then txtProcessedByFilter.Text = ""
        BindGrid()
    End Sub

    Protected Sub btnClearGlobalDateFilter_Click(sender As Object, e As EventArgs)
        If txtGlobalDateFilter IsNot Nothing Then txtGlobalDateFilter.Text = ""
        If txtGlobalMonthFilter IsNot Nothing Then txtGlobalMonthFilter.Text = ""
        BindGrid()
    End Sub


    Private Function GetUserStatusInfo(r As MissedLogRequest, userId As String) As (Status As String, ProcessedAt As DateTime, ProcessedBy As String)
        ' Prioritize global terminal status
        If r.Status <> "Pending" Then
            Dim dt As DateTime = DateTime.MinValue
            If Not String.IsNullOrEmpty(r.ApprovedAt) Then
                DateTime.TryParseExact(r.ApprovedAt, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, dt)
            End If
            Return (r.Status, dt, If(String.IsNullOrEmpty(r.ApprovedBy), "---", r.ApprovedBy))
        End If

        Dim userStatus As String = "Pending"
        Dim processedAtRaw As DateTime = DateTime.MinValue
        Dim processedBy As String = "---"

        Select Case userId.ToLower().Trim()
            Case "peter"
                If Not (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending") Then
                    userStatus = r.Stage1Status : processedBy = r.Stage1By : DateTime.TryParseExact(r.Stage1At, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                End If
            Case "hrfdyl"
                If Not (String.IsNullOrEmpty(r.Stage2Status) OrElse r.Stage2Status = "Pending") Then
                    userStatus = r.Stage2Status : processedBy = r.Stage2By : DateTime.TryParseExact(r.Stage2At, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                End If
            Case "divya28k"
                If Not (String.IsNullOrEmpty(r.Stage3Status) OrElse r.Stage3Status = "Pending") Then
                    userStatus = r.Stage3Status : processedBy = r.Stage3By : DateTime.TryParseExact(r.Stage3At, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                End If
            Case "gopal28k"
                If Not (String.IsNullOrEmpty(r.Stage4Status) OrElse r.Stage4Status = "Pending") Then
                    userStatus = r.Stage4Status : processedBy = r.Stage4By : DateTime.TryParseExact(r.Stage4At, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                End If
            Case "rajafdyl"
                If Not (String.IsNullOrEmpty(r.Stage5Status) OrElse r.Stage5Status = "Pending") Then
                    userStatus = r.Stage5Status : processedBy = r.Stage5By : DateTime.TryParseExact(r.Stage5At, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                End If
            Case Else
                ' Not an assigned approver, just show last acted stage (like a generic admin view)
                Dim stages = {
                    New With {.Status = r.Stage1Status, .By = r.Stage1By, .At = r.Stage1At},
                    New With {.Status = r.Stage2Status, .By = r.Stage2By, .At = r.Stage2At},
                    New With {.Status = r.Stage3Status, .By = r.Stage3By, .At = r.Stage3At},
                    New With {.Status = r.Stage4Status, .By = r.Stage4By, .At = r.Stage4At},
                    New With {.Status = r.Stage5Status, .By = r.Stage5By, .At = r.Stage5At}
                }
                Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
                If actStage IsNot Nothing Then
                    userStatus = actStage.Status
                    processedBy = actStage.By
                    DateTime.TryParseExact(actStage.At, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                End If
        End Select

        Return (userStatus, processedAtRaw, processedBy)
    End Function


    Protected Sub Repeater_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        If e.CommandName = "ShowModal" Then
            Dim reqId As String = CStr(e.CommandArgument)
            hfSelectedLogId.Value = reqId
            PopulateModal(reqId)
            upModal.Update()

            ' Show modal via JS
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenModal", "showApprovalModal();", True)
        ElseIf e.CommandName = "ApproveLog" Then
            ' Direct approval from grid
            Dim reqId As String = CStr(e.CommandArgument)
            ProcessApproval(reqId)
        ElseIf e.CommandName = "RejectLog" Then
            ' Direct rejection from grid
            Dim reqId As String = CStr(e.CommandArgument)
            ProcessRejection(reqId)
        ElseIf e.CommandName = "DeleteLog" Then
            Dim reqId As String = CStr(e.CommandArgument)
            ProcessDeletion(reqId)
        End If
    End Sub

    Private Sub ProcessApproval(reqId As String)
        empAttendance.LoadRequestsFromFile()
        Dim req = empAttendance.MissedLogRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.Id = reqId)
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")


            req.Status = "Approved"
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow
            req.ApprovedByDesignation = "Management/HOD"

            FinalizeApproval(req)
            empAttendance.SaveRequestsToFile()

            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()
            BindGrid()
        End If
    End Sub

    Private Sub PopulateModal(reqId As String)
        empAttendance.LoadRequestsFromFile()
        Dim req = empAttendance.MissedLogRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.Id = reqId)
        If req Is Nothing Then Return

        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), 
                                      If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))
        Dim isAdmin As Boolean = UserHelper.IsAdmin(currentUserId)

        ' Set stage statuses
        ' Set stage statuses - Restricted to specific users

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
        
        lblProgress.Text = $"{approvedCount} / 5 STEPS COMPLETED"
        
        ' Toggle View Mode
        Dim isProcessed = req.Status = "Approved" OrElse req.Status = "Rejected"
        pnlSummaryView.Visible = isProcessed
        pnlApprovalFlow.Visible = Not isProcessed
        lblProgress.Visible = Not isProcessed
        lblModalTitle.Text = If(isProcessed, "Status Summary", "Multi-Level Approval")

        If isProcessed Then
            lblSummaryDate.Text = req.AttendanceDate.ToString("dd MMM yyyy")
            lblSummaryReqNo.Text = "#" & req.RequestNo
            lblSummaryIn.Text = TimeHelper.FormatTime12h(req.CurrentInTime)
            lblSummaryOut.Text = TimeHelper.FormatTime12h(req.MissedOutTime)
            lblSummaryReason.Text = req.Reason
            lblSummaryProcessedBy.Text = If(String.IsNullOrEmpty(req.ApprovedBy), "Management", req.ApprovedBy)
            lblSummaryProcessedAt.Text = req.ApprovedAt
            
            lblFinalStatusText.Text = req.Status.ToUpper()
            If req.Status = "Approved" Then
                divStatusBanner.Attributes("class") = "status-banner status-banner-approved"
                iStatusIcon.Attributes("class") = "fas fa-check-circle"
            Else
                divStatusBanner.Attributes("class") = "status-banner status-banner-rejected"
                iStatusIcon.Attributes("class") = "fas fa-times-circle"
            End If
        End If

        upModal.Update()
    End Sub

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
        Dim reqId As String = hfSelectedLogId.Value
        Dim cmd As String = e.CommandName ' AcceptL1, RejectL1, etc.
        Dim level As Integer = Integer.Parse(cmd.Substring(cmd.Length - 1))
        Dim isAccept As Boolean = cmd.StartsWith("Accept")

        empAttendance.LoadRequestsFromFile()
        Dim req = empAttendance.MissedLogRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.Id = reqId)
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
            Else

                req.Status = "Approved"
                req.ApprovedBy = adminName
                req.ApprovedAt = timeNow
                req.ApprovedByDesignation = "Management/HOD"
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

    Private Sub FinalizeApproval(req As MissedLogRequest)
        Attendance.LoadDataFromFile()
        
        ' 1. Try finding by CreateID (New Standard)
        Dim existingIndex As Integer = Attendance.AttendanceData.FindIndex(Function(r) r IsNot Nothing AndAlso (r.EmployeeId IsNot Nothing AndAlso r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = req.AttendanceDate.Date))
        
        ' 2. Fallback: Try finding by Numeric ID (Backward Compatibility)
        If existingIndex < 0 Then
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e IsNot Nothing AndAlso (e.Id IsNot Nothing AndAlso e.Id IsNot Nothing AndAlso e.Id.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase)))
            ' If we found the employee by CreateID, but the record might be under their numeric EmploymentID
            If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.OfficialId) Then
                existingIndex = Attendance.AttendanceData.FindIndex(Function(r) r.EmployeeId.Equals(emp.OfficialId, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = req.AttendanceDate.Date)
            End If
        End If

        Dim record As AttendanceRecord
        If existingIndex >= 0 Then
            record = Attendance.AttendanceData(existingIndex)
            ' Migrate older numeric ID records to CreateID for future consistency
            record.EmployeeId = req.EmployeeId
        Else
            ' If no record exists, create one
            record = New AttendanceRecord With {
                .EmployeeId = req.EmployeeId,
                .AttendanceDate = req.AttendanceDate.Date
            }
            Attendance.AttendanceData.Add(record)
        End If

        ' Set values from request
        record.OutTime = TimeHelper.FormatTime12h(req.MissedOutTime)
        
        ' Preserve or set InTime from the request capture
        If String.IsNullOrEmpty(record.InTime) OrElse record.InTime = "-" Then
            record.InTime = TimeHelper.FormatTime12h(req.CurrentInTime)
        End If
        
        record.Status = "present"
        
        ' Automatic Half Day Calculation for early departure
        Try
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e IsNot Nothing AndAlso (e.Id IsNot Nothing AndAlso e.Id IsNot Nothing AndAlso e.Id.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase)))
            Dim shiftText As String = If(emp IsNot Nothing, emp.Shift, "")
            If TimeHelper.IsEarlyDeparture(record.OutTime, shiftText) Then
                record.Status = "halfday"
                record.HalfDayReason = "Early Departure (Missed Log Auto)"
                record.ApprovedBy = UserHelper.GetAdminDisplayName(Session("AdminId"))
                record.ApprovedAt = DateTime.Now.ToString("dd-MM-yyyy HH:mm")
            End If
        Catch
        End Try

        If Not String.IsNullOrEmpty(req.Reason) Then
            record.OnDutyReason = "Missed log reason: " & req.Reason
        End If
        record.ApprovedBy = req.ApprovedBy
        record.ApprovedAt = req.ApprovedAt
        record.ApprovedByDesignation = "Management/HOD"
        
        Attendance.SaveDataToFile()
    End Sub

    Private Sub ProcessRejection(reqId As String)
        empAttendance.LoadRequestsFromFile()
        Dim req = empAttendance.MissedLogRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.Id = reqId)
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")

            req.Status = "Rejected"
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow

            ' Also record in Stage 1 for history trace
            If String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending" Then
                req.Stage1Status = "Rejected" : req.Stage1By = adminName : req.Stage1At = timeNow
            End If

            empAttendance.SaveRequestsToFile()
            
            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()
            
            BindGrid()
        End If
    End Sub

    Private Sub ProcessDeletion(reqId As String)
        empAttendance.LoadRequestsFromFile()
        Dim req = empAttendance.MissedLogRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.Id = reqId)
        If req IsNot Nothing Then
            empAttendance.MissedLogRequests.Remove(req)
            empAttendance.SaveRequestsToFile()

            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "DelSuccess", "alert('Request deleted successfully.');", True)
        End If
    End Sub

    Protected Sub btnCloseModal_Click(sender As Object, e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
    End Sub
End Class


