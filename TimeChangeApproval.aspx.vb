Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI.WebControls
Imports System.Web.UI.HtmlControls
Imports System.Web.UI

Partial Public Class TimeChangeApproval
    Inherits System.Web.UI.Page

    Private Class StageHistoryItem
        Public Property AvatarBg As String
        Public Property AvatarTxt As String
        Public Property StageLabel As String
        Public Property StageName As String
        Public Property StatusClass As String
        Public Property StatusText As String
    End Class

    Protected lblHistoryTotalCount As Label
    Protected txtHistoryMonthFilter As TextBox
    Protected txtGlobalDateFilter As TextBox
    Protected txtGlobalMonthFilter As TextBox
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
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
        empAttendance.InitializeData()

        ' Fetch all Time Change requests
        Dim allTC = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "Time Change").ToList()

        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), 
                                      If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

        ' Join with employee data to get photo
        Dim displayList = (From r In allTC
                   Join emp In Attendance.Employees On r.EmployeeId Equals emp.Id
                   Select r, emp).ToList().Select(Function(x)
            Dim tcDate As String = ""
            Dim attType As String = ""
            Dim currentIn As String = ""
            Dim currentOut As String = ""
            Dim newIn As String = ""
            Dim newOut As String = ""
            Dim reason As String = ""

            ' Determine status based on any stage being processed (as per user request: hide if anyone accepts)
            Dim userStatus As String = "Pending"
            Dim processedAtStr As String = "---"
            Dim processedAtRaw As DateTime = DateTime.MinValue
            Dim processedBy As String = "---"

            ' Priority order: Stage 5 down to 1 (getting the latest action)
            Dim stages = {
                New With {.Status = x.r.Stage1Status, .By = x.r.Stage1By, .At = x.r.Stage1At},
                New With {.Status = x.r.Stage2Status, .By = x.r.Stage2By, .At = x.r.Stage2At},
                New With {.Status = x.r.Stage3Status, .By = x.r.Stage3By, .At = x.r.Stage3At},
                New With {.Status = x.r.Stage4Status, .By = x.r.Stage4By, .At = x.r.Stage4At},
                New With {.Status = x.r.Stage5Status, .By = x.r.Stage5By, .At = x.r.Stage5At}
            }

            Dim formats() As String = {"dd-MM-yyyy hh:mm:ss tt", "dd-MM-yyyy hh:mm tt", "dd-MM-yyyy h:mm:ss tt", "dd-MM-yyyy h:mm tt", "dd/MM/yyyy hh:mm:ss tt", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm:ss", "dd-MM-yyyy HH:mm:ss", "dd-MM-yyyy HH:mm"}
            Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
            If actStage IsNot Nothing Then
                userStatus = actStage.Status
                processedAtStr = actStage.At
                processedBy = actStage.By
                If Not DateTime.TryParseExact(actStage.At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                    DateTime.TryParse(actStage.At, processedAtRaw)
                End If
            ElseIf x.r.Status IsNot Nothing AndAlso x.r.Status <> "Pending" Then
                ' Fallback to global status if set
                userStatus = x.r.Status
                processedAtStr = If(String.IsNullOrEmpty(x.r.ApprovedAt), "---", x.r.ApprovedAt)
                processedBy = If(String.IsNullOrEmpty(x.r.ApprovedBy), "---", x.r.ApprovedBy)
                If Not String.IsNullOrEmpty(x.r.ApprovedAt) Then
                    if Not DateTime.TryParseExact(x.r.ApprovedAt, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                        DateTime.TryParse(x.r.ApprovedAt, processedAtRaw)
                    End If
                End If
            End If

            If Not String.IsNullOrEmpty(x.r.Details) Then
                Try
                    Dim parts = x.r.Details.Split(New String() {", "}, StringSplitOptions.None)
                    For Each part In parts
                        If part.StartsWith("Date: ") Then tcDate = part.Replace("Date: ", "").Trim()
                        If part.StartsWith("Type: ") Then attType = part.Replace("Type: ", "").Trim()
                        If part.StartsWith("Current: ") Then
                            Dim curr = part.Replace("Current: ", "").Trim()
                            Dim dashIdx = curr.IndexOf("-")
                            If dashIdx >= 0 Then
                                currentIn = curr.Substring(0, dashIdx).Trim()
                                currentOut = curr.Substring(dashIdx + 1).Trim()
                            Else
                                currentIn = curr
                            End If
                        End If
                        If part.StartsWith("New In: ") Then newIn = part.Replace("New In: ", "").Trim()
                        If part.StartsWith("New Out: ") Then newOut = part.Replace("New Out: ", "").Trim()
                        If part.StartsWith("Reason: ") Then reason = part.Replace("Reason: ", "").Trim()
                    Next
                Catch
                    tcDate = x.r.Details
                End Try
            End If

            Dim isDeletable As Boolean = False
            Dim reqDtObj As DateTime
            Dim dtFormats() As String = {"dd-MM-yyyy hh:mm tt", "dd-MM-yyyy HH:mm", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm", "dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "MM/dd/yyyy"}
            If DateTime.TryParseExact(x.r.RequestDateTime, dtFormats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, reqDtObj) OrElse DateTime.TryParse(x.r.RequestDateTime, reqDtObj) Then
                If (DateTime.Now - reqDtObj).TotalDays <= 3.0 Then
                    isDeletable = True
                End If
            Else
                isDeletable = True
            End If

            Return New With {
                .QueryReason = x.r.QueryReason,
                .RequestNo = x.r.RequestNo,
                .EmployeeId = x.r.EmployeeId,
                .EmployeeName = x.r.EmployeeName,
                .Branch = x.r.Branch,
                .PhotoPath = If(String.IsNullOrEmpty(x.emp.PhotoPath), "", ResolveUrl("~/" & x.emp.PhotoPath)),
                .RequestDateTime = x.r.RequestDateTime,
                .TCDate = tcDate,
                .AttType = attType,
                .CurrentIn = TimeHelper.FormatTime12h(currentIn),
                .CurrentOut = TimeHelper.FormatTime12h(currentOut),
                .NewIn = TimeHelper.FormatTime12h(newIn),
                .NewOut = TimeHelper.FormatTime12h(newOut),
                .Reason = reason,
                .Status = x.r.Status,
                .UserStatus = userStatus,
                .ProcessedAt = TimeHelper.FormatDateTime12h(processedAtStr),
                .ProcessedAtRaw = processedAtRaw,
                .ProcessedBy = processedBy,
                .Details = x.r.Details,
                .IsDeletable = isDeletable
            }
        End Function).ToList()

        ' Filter lists
        Dim pendingList = displayList.Where(Function(x) x.UserStatus = "Pending").OrderByDescending(Function(x) x.RequestDateTime).ToList()
        Dim processedList = displayList.Where(Function(x) x.UserStatus <> "Pending").OrderByDescending(Function(x) x.ProcessedAtRaw).ThenByDescending(Function(x) CInt(If(IsNumeric(x.RequestNo), x.RequestNo, "0"))).ThenByDescending(Function(x) x.RequestDateTime).ToList()
        Dim selectedGlobalDate As DateTime
        If txtGlobalDateFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtGlobalDateFilter.Text) AndAlso TryParseDateFilter(txtGlobalDateFilter.Text, selectedGlobalDate) Then
            pendingList = pendingList.Where(Function(x)
                                                Dim gd As DateTime
                                                If TryParseDateFilter(x.RequestDateTime, gd) Then
                                                    Return gd.Date = selectedGlobalDate.Date
                                                End If
                                                Return False
                                            End Function).ToList()
            processedList = processedList.Where(Function(x)
                                                    Dim gd As DateTime
                                                    If TryParseDateFilter(x.RequestDateTime, gd) Then
                                                        Return gd.Date = selectedGlobalDate.Date
                                                    End If
                                                    Return False
                                                End Function).ToList()
        ElseIf txtGlobalMonthFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtGlobalMonthFilter.Text) Then
            Dim selectedGlobalMonth As DateTime
            If DateTime.TryParseExact(txtGlobalMonthFilter.Text.Trim(), "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, selectedGlobalMonth) Then
                pendingList = pendingList.Where(Function(x)
                                                    Dim gm As DateTime
                                                    If TryParseDateFilter(x.RequestDateTime, gm) Then
                                                        Return gm.Year = selectedGlobalMonth.Year AndAlso gm.Month = selectedGlobalMonth.Month
                                                    End If
                                                    Return False
                                                End Function).ToList()
                processedList = processedList.Where(Function(x)
                                                        Dim gm As DateTime
                                                        If TryParseDateFilter(x.RequestDateTime, gm) Then
                                                            Return gm.Year = selectedGlobalMonth.Year AndAlso gm.Month = selectedGlobalMonth.Month
                                                        End If
                                                        Return False
                                                    End Function).ToList()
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
                processedList = processedList.Where(Function(x)
                                                        Dim pd As DateTime
                                                        If TryParseDateFilter(x.RequestDateTime, pd) Then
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
                                                        If TryParseDateFilter(x.RequestDateTime, pm) Then
                                                            Return pm.Year = historyMonth.Year AndAlso pm.Month = historyMonth.Month
                                                        End If
                                                        Return False
                                                    End Function).ToList()
            End If
        End If

        If txtProcessedByFilter IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtProcessedByFilter.Text.Trim()) Then
            Dim pSearch = txtProcessedByFilter.Text.Trim().ToLower()
            processedList = processedList.Where(Function(x) x.ProcessedBy.ToLower().Contains(pSearch)).ToList()
        End If

        ' Update Stats
        litTotalRequests.Text = pendingList.Count.ToString()
        If lblHistoryTotalCount IsNot Nothing Then lblHistoryTotalCount.Text = processedList.Count.ToString()
        upStats.Update()

        rpApprovals.DataSource = pendingList
        rpApprovals.DataBind()

        rpApprovalHistory.DataSource = processedList
        rpApprovalHistory.DataBind()

        pnlEmptyApprovals.Visible = (pendingList.Count = 0)
        tableApprovalWrapper.Visible = True

        pnlEmptyHistory.Visible = (processedList.Count = 0)
        tableHistoryWrapper.Visible = (processedList.Count > 0)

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

    Protected Sub Repeater_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        If e.CommandName = "ShowModal" Then
            Dim arg As String = e.CommandArgument.ToString()
            Dim parts = arg.Split("|"c)
            Dim reqNo = parts(0)
            Dim detailsStr = If(parts.Length > 1, parts(1), "")
            hfSelectedReqNo.Value = arg
            PopulateModal(reqNo, detailsStr)
            upModal.Update()
            
            ' Show modal via JS
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenModal", "showApprovalModal();", True)
        ElseIf e.CommandName = "ApproveReq" Then
            ' Direct approval from grid
            Dim arg As String = e.CommandArgument.ToString()
            Dim parts = arg.Split("|"c)
            Dim reqNo = parts(0)
            Dim detailsStr = If(parts.Length > 1, parts(1), "")
            ProcessApproval(reqNo, detailsStr)
        ElseIf e.CommandName = "RejectReq" Then
            ' Direct rejection from grid
            Dim arg As String = e.CommandArgument.ToString()
            Dim parts = arg.Split("|"c)
            Dim reqNo = parts(0)
            Dim detailsStr = If(parts.Length > 1, parts(1), "")
            ProcessRejection(reqNo, detailsStr)
        ElseIf e.CommandName = "DeleteReq" Then
            ' Direct deletion from grid
            Dim arg As String = e.CommandArgument.ToString()
            Dim parts = arg.Split("|"c)
            Dim reqNo = parts(0)
            Dim detailsStr = If(parts.Length > 1, parts(1), "")
            ProcessDeletion(reqNo, detailsStr)
        End If
    End Sub
    
    Private Sub PopulateModal(reqNo As String, detailsStr As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo AndAlso r.RequestType = "Time Change" AndAlso (detailsStr = "" OrElse r.Details = detailsStr))
        If req Is Nothing Then Return

        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), 
                                       If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

        ' Parse Details
        Dim tcDate As String = "---"
        Dim attType As String = "---"
        Dim currentIn As String = "---"
        Dim currentOut As String = "---"
        Dim newIn As String = "---"
        Dim newOut As String = "---"
        Dim reason As String = "---"

        If Not String.IsNullOrEmpty(req.Details) Then
            Try
                Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                For Each part In parts
                    If part.StartsWith("Date: ") Then tcDate = part.Replace("Date: ", "").Trim()
                    If part.StartsWith("Type: ") Then attType = part.Replace("Type: ", "").Trim()
                    If part.StartsWith("Current: ") Then
                        Dim curr = part.Replace("Current: ", "").Trim()
                        Dim dashIdx = curr.IndexOf("-")
                        If dashIdx >= 0 Then
                            currentIn = curr.Substring(0, dashIdx).Trim()
                            currentOut = curr.Substring(dashIdx + 1).Trim()
                        End If
                    End If
                    If part.StartsWith("New In: ") Then newIn = part.Replace("New In: ", "").Trim()
                    If part.StartsWith("New Out: ") Then newOut = part.Replace("New Out: ", "").Trim()
                    If part.StartsWith("Reason: ") Then reason = part.Replace("Reason: ", "").Trim()
                Next
            Catch
            End Try
        End If

        lblHistReqNo.Text = req.RequestNo
        lblHistEmpName.Text = req.EmployeeName
        lblHistDate.Text = tcDate
        lblHistAttType.Text = attType
        lblHistCurrentTime.Text = String.Format("{0} - {1}", TimeHelper.FormatTime12h(currentIn), TimeHelper.FormatTime12h(currentOut))
        lblHistNewTime.Text = String.Format("{0} - {1}", TimeHelper.FormatTime12h(newIn), TimeHelper.FormatTime12h(newOut))
        lblHistReason.Text = reason

        ' Flow Visibility
        Dim isProcessed = req.Status = "Approved" OrElse req.Status = "Rejected"
        pnlApprovalFlow.Visible = Not isProcessed
        pnlHistoryView.Visible = isProcessed
        lblProgress.Visible = Not isProcessed
        lblModalTitle.Text = If(isProcessed, "Status Summary", "Multi-Level Approval")

        If Not isProcessed Then
            ' Interactive Flow Logic
            Dim isP1 = String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending"
            Dim isP2 = String.IsNullOrEmpty(req.Stage2Status) OrElse req.Stage2Status = "Pending"
            Dim isP3 = String.IsNullOrEmpty(req.Stage3Status) OrElse req.Stage3Status = "Pending"
            Dim isP4 = String.IsNullOrEmpty(req.Stage4Status) OrElse req.Stage4Status = "Pending"
            Dim isP5 = String.IsNullOrEmpty(req.Stage5Status) OrElse req.Stage5Status = "Pending"

            UpdateStageUI(1, req.Stage1Status, req.Stage1By, req.Stage1At, (currentUserId = "peter" OrElse currentUserId = "manager") AndAlso isP1)
            UpdateStageUI(2, req.Stage2Status, req.Stage2By, req.Stage2At, (currentUserId = "hrfdyl") AndAlso isP2)
            UpdateStageUI(3, req.Stage3Status, req.Stage3By, req.Stage3At, (currentUserId = "divya28k") AndAlso isP3)
            UpdateStageUI(4, req.Stage4Status, req.Stage4By, req.Stage4At, (currentUserId = "gopal28k") AndAlso isP4)
            UpdateStageUI(5, req.Stage5Status, req.Stage5By, req.Stage5At, (currentUserId = "rajafdyl") AndAlso isP5)

            Dim approvedCount As Integer = 0
            If req.Stage1Status = "Approved" Then approvedCount += 1
            If req.Stage2Status = "Approved" Then approvedCount += 1
            If req.Stage3Status = "Approved" Then approvedCount += 1
            If req.Stage4Status = "Approved" Then approvedCount += 1
            If req.Stage5Status = "Approved" Then approvedCount += 1
            lblProgress.Text = String.Format("{0} / 5 STEPS COMPLETED", approvedCount)
        Else
            ' Populate History Stages - Only show non-pending
            Dim stages As New List(Of StageHistoryItem)()
            If Not String.IsNullOrEmpty(req.Stage1Status) AndAlso req.Stage1Status <> "Pending" Then
                stages.Add(CreateStageItem("Primary Report", "manager", "M", "#3b82f6", req.Stage1Status, req.Stage1By, req.Stage1At))
            End If
            If Not String.IsNullOrEmpty(req.Stage2Status) AndAlso req.Stage2Status <> "Pending" Then
                stages.Add(CreateStageItem("Secondary Report", "HRFDYL", "H", "#ec4899", req.Stage2Status, req.Stage2By, req.Stage2At))
            End If
            If Not String.IsNullOrEmpty(req.Stage3Status) AndAlso req.Stage3Status <> "Pending" Then
                stages.Add(CreateStageItem("Management Approval", "divya28k (MD)", "D", "#8b5cf6", req.Stage3Status, req.Stage3By, req.Stage3At))
            End If
            If Not String.IsNullOrEmpty(req.Stage4Status) AndAlso req.Stage4Status <> "Pending" Then
                stages.Add(CreateStageItem("Executive Approval", "Gopal28k (MD)", "G", "#f59e0b", req.Stage4Status, req.Stage4By, req.Stage4At))
            End If
            If Not String.IsNullOrEmpty(req.Stage5Status) AndAlso req.Stage5Status <> "Pending" Then
                stages.Add(CreateStageItem("HOD Approval", "Rajafdyl (Department Head)", "R", "#10b981", req.Stage5Status, req.Stage5By, req.Stage5At))
            End If

            rptHistoryStages.DataSource = stages
            rptHistoryStages.DataBind()
        End If

        upModal.Update()
    End Sub

    Private Function CreateStageItem(label As String, name As String, initial As String, color As String, status As String, [by] As String, at As String) As StageHistoryItem
        Dim item As New StageHistoryItem()
        item.StageLabel = label
        item.StageName = name
        item.AvatarTxt = initial
        item.AvatarBg = color

        item.StatusClass = status.ToLower()
        item.StatusText = String.Format("{0} by {1} at {2}", status, [by], at)
        If status = "Approved" Then item.AvatarBg = "#10b981"
        If status = "Rejected" Then item.AvatarBg = "#ef4444"

        Return item
    End Function

    Private Sub UpdateStageUI(level As Integer, status As String, approvedBy As String, approvedAt As String, canApprove As Boolean)
        Dim btnAccept = DirectCast(upModal.FindControl("btnAcceptL" & level), LinkButton)
        Dim btnReject = DirectCast(upModal.FindControl("btnRejectL" & level), LinkButton)
        Dim lblStatus = DirectCast(upModal.FindControl("lblStatusL" & level), Label)
        Dim pnlAvatar = DirectCast(upModal.FindControl("pnlLevel" & level & "Status"), Panel)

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
            btnAccept.Visible = True
            btnReject.Visible = True
            lblStatus.Visible = False
            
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
        Dim arg As String = hfSelectedReqNo.Value
        Dim parts = arg.Split("|"c)
        Dim reqNo = parts(0)
        Dim detailsStr = If(parts.Length > 1, parts(1), "")
        Dim cmd As String = e.CommandName ' AcceptL1, RejectL1, etc.
        Dim level As Integer = Integer.Parse(cmd.Substring(cmd.Length - 1))
        Dim isAccept As Boolean = cmd.StartsWith("Accept")

        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo AndAlso r.RequestType = "Time Change" AndAlso (detailsStr = "" OrElse r.Details = detailsStr))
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

            ' Immediate finalization: If ANYONE accepts, it becomes "Approved" overall.
            ' This moves it from Pending to History for all users.
            If Not isAccept Then
                req.Status = "Rejected"
            Else
                req.Status = "Approved"
                req.ApprovedBy = adminName
                req.ApprovedAt = timeNow
                FinalizeApproval(req)
                
                ' Close modal on final approval
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
            End If

            empAttendance.SaveRequestsToFile()
            
            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()
            
            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
        End If
    End Sub

    Private Sub FinalizeApproval(req As EmpRequest)
        ' Logic for TimeChange Finalization
        Dim tcDate As String = Date.Now.ToString("yyyy-MM-dd")
        Dim newIn As String = ""
        Dim newOut As String = ""

        If Not String.IsNullOrEmpty(req.Details) Then
            Try
                Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                For Each part In parts
                    If part.StartsWith("Date: ") Then tcDate = part.Replace("Date: ", "").Trim()
                    If part.StartsWith("New In: ") Then newIn = part.Replace("New In: ", "").Trim()
                    If part.StartsWith("New Out: ") Then newOut = part.Replace("New Out: ", "").Trim()
                Next
            Catch
            End Try
        End If

        Attendance.LoadDataFromFile()
        Dim recordDate As DateTime
        Dim formats() As String = {"dd/MM/yyyy", "yyyy-MM-dd", "dd-MM-yyyy"}
        If DateTime.TryParseExact(tcDate, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, recordDate) OrElse DateTime.TryParse(tcDate, recordDate) Then
            Dim existingIndex As Integer = Attendance.AttendanceData.FindIndex(Function(r) r IsNot Nothing AndAlso (r.EmployeeId IsNot Nothing AndAlso r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = recordDate.Date))

            Dim record As AttendanceRecord
            If existingIndex >= 0 Then
                record = Attendance.AttendanceData(existingIndex)
            Else
                record = New AttendanceRecord With {
                    .EmployeeId = req.EmployeeId,
                    .AttendanceDate = recordDate.Date,
                    .Status = "present"
                }
                Attendance.AttendanceData.Add(record)
            End If

            If Not String.IsNullOrEmpty(newIn) Then record.InTime = TimeHelper.FormatTime12h(newIn)
            If Not String.IsNullOrEmpty(newOut) Then record.OutTime = TimeHelper.FormatTime12h(newOut)
            
            record.RequestNo = req.RequestNo
            record.RequestedOn = req.RequestDateTime
            record.ApprovedBy = req.ApprovedBy
            record.ApprovedByDesignation = "Management/HOD"
            record.ApprovedAt = req.ApprovedAt
        End If
        Attendance.SaveDataToFile()
    End Sub

    Private Sub ProcessApproval(reqNo As String, detailsStr As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo AndAlso r.RequestType = "Time Change" AndAlso (detailsStr = "" OrElse r.Details = detailsStr))
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")

            ' Record in first available stage for history trace
            If String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending" Then
                req.Stage1Status = "Approved" : req.Stage1By = adminName : req.Stage1At = timeNow
            ElseIf String.IsNullOrEmpty(req.Stage2Status) OrElse req.Stage2Status = "Pending" Then
                req.Stage2Status = "Approved" : req.Stage2By = adminName : req.Stage2At = timeNow
            End If

            ' Finalize globally

            req.Status = "Approved"
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow

            FinalizeApproval(req)
            empAttendance.SaveRequestsToFile()

            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
        End If
    End Sub

    Private Sub ProcessRejection(reqNo As String, detailsStr As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo AndAlso r.RequestType = "Time Change" AndAlso (detailsStr = "" OrElse r.Details = detailsStr))
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")

            req.Status = "Rejected"
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow

            empAttendance.SaveRequestsToFile()
            
            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()
            
            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
        End If
    End Sub

    Private Sub ProcessDeletion(reqNo As String, detailsStr As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo AndAlso r.RequestType = "Time Change" AndAlso (detailsStr = "" OrElse r.Details = detailsStr))
        If req IsNot Nothing Then
            empAttendance.EmpRequests.Remove(req)
            empAttendance.SaveRequestsToFile()

            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
            upApprovals.Update()
            If upHistory IsNot Nothing Then upHistory.Update()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "DelSuccess", "alert('Request deleted successfully!');", True)
        End If
    End Sub

    Protected Sub btnCloseModal_Click(sender As Object, e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
    End Sub

End Class











