Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI.WebControls
Imports System.Web.UI

Partial Public Class AdvanceApproval
    Inherits System.Web.UI.Page

    Public Class StageHistoryItem
        Public Property StageLabel As String
        Public Property StageName As String
        Public Property StatusText As String
        Public Property StatusClass As String
        Public Property AvatarBg As String
        Public Property AvatarTxt As String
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
    Public Function GetAvatarHtml(photoPath As Object, employeeName As Object) As String
        Dim path As String = Convert.ToString(photoPath)
        Dim name As String = Convert.ToString(employeeName)

        If Not String.IsNullOrEmpty(path) Then
            Return "<img src='" & path & "' class='avatar-img' />"
        ElseIf Not String.IsNullOrEmpty(name) AndAlso name.Length > 0 Then
            Return name.Substring(0, 1).ToUpper()
        Else
            Return "E"
        End If
    End Function

    Private Sub BindGrid()
        empAttendance.InitializeData()

        ' Fetch all Advance requests
        Dim allAdvances = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "Advance Request").ToList()

        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(),
                                      If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

        ' Join with employee data to get photo
        Dim displayList = (From r In allAdvances
                   Join emp In Attendance.Employees On r.EmployeeId Equals emp.Id
                   Select r, emp).ToList().Select(Function(x)
                                             Dim amount As String = ""
                                             Dim repay As String = ""
                                             Dim mode As String = ""
                                             Dim reason As String = ""

                                             ' Determine current user's status based on THEIR turn
                                             Dim userStatus As String = "Pending"
                                             Dim processedAtStr As String = "---"
                                             Dim processedAtRaw As DateTime = DateTime.MinValue
                                             Dim processedBy As String = "---"

                                             ' Priority 1: If the request is already finalized (Approved/Rejected), show the final decision maker
                                             If x.r.Status IsNot Nothing AndAlso x.r.Status <> "Pending" Then
                                                 processedBy = If(String.IsNullOrEmpty(x.r.ApprovedBy), "---", x.r.ApprovedBy)
                                                 processedAtStr = If(String.IsNullOrEmpty(x.r.ApprovedAt), "---", x.r.ApprovedAt)
                                                 userStatus = x.r.Status
                                                 DateTime.TryParseExact(processedAtStr, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                                             Else
                                                 ' Priority 2: Still pending, check stage for current user
                                                 If currentUserId = "peter" Then 
                                                     userStatus = If(String.IsNullOrEmpty(x.r.Stage1Status), "Pending", x.r.Stage1Status)
                                                     processedAtStr = x.r.Stage1At
                                                     processedBy = x.r.Stage1By
                                                 ElseIf currentUserId = "hrfdyl" Then 
                                                     userStatus = If(String.IsNullOrEmpty(x.r.Stage2Status), "Pending", x.r.Stage2Status)
                                                     processedAtStr = x.r.Stage2At
                                                     processedBy = x.r.Stage2By
                                                 ElseIf currentUserId = "divya28k" Then 
                                                     userStatus = If(String.IsNullOrEmpty(x.r.Stage3Status), "Pending", x.r.Stage3Status)
                                                     processedAtStr = x.r.Stage3At
                                                     processedBy = x.r.Stage3By
                                                 ElseIf currentUserId = "gopal28k" Then 
                                                     userStatus = If(String.IsNullOrEmpty(x.r.Stage4Status), "Pending", x.r.Stage4Status)
                                                     processedAtStr = x.r.Stage4At
                                                     processedBy = x.r.Stage4By
                                                 ElseIf currentUserId = "rajafdyl" Then 
                                                     userStatus = If(String.IsNullOrEmpty(x.r.Stage5Status), "Pending", x.r.Stage5Status)
                                                     processedAtStr = x.r.Stage5At
                                                     processedBy = x.r.Stage5By
                                                 End If
                                                 DateTime.TryParseExact(processedAtStr, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                                             End If

                                             If Not String.IsNullOrEmpty(x.r.Details) Then
                                                 Try
                                                     Dim parts = x.r.Details.Split(New String() {", "}, StringSplitOptions.None)
                                                     For Each part In parts
                                                         If part.StartsWith("Amount: ") Then
                                                             amount = part.Replace("Amount: ", "").Trim()
                                                             ' clean formatting character if powershell mis-encoded â‚¹ as ?
                                                             If amount.StartsWith("?") Then amount = "â‚¹" & amount.Substring(1)
                                                         End If
                                                         If part.StartsWith("Repay in: ") Then repay = part.Replace("Repay in: ", "").Trim()
                                                         If part.StartsWith("Mode: ") Then mode = part.Replace("Mode: ", "").Trim()
                                                         If part.StartsWith("Reason: ") Then reason = part.Replace("Reason: ", "").Trim()
                                                     Next
                                                 Catch
                                                     reason = x.r.Details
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
                                                .Amount = amount,
                                                .RepayMonths = repay,
                                                .Mode = mode,
                                                .Reason = reason,
                                                .Status = x.r.Status,
                                                .UserStatus = userStatus,
                                                .ProcessedAt = TimeHelper.FormatDateTime12h(processedAtStr),
                                                .ProcessedAtRaw = processedAtRaw,
                                                .ProcessedBy = processedBy,
                                                .IsDeletable = isDeletable
                                             }
                                         End Function).ToList()

        ' Filter lists
        Dim pendingList = displayList.Where(Function(x) x.UserStatus = "Pending").OrderByDescending(Function(x) x.RequestDateTime).ToList()
        Dim processedList = displayList.Where(Function(x) x.UserStatus <> "Pending").OrderByDescending(Function(x) x.ProcessedAtRaw).ToList()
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
    End Sub

    Protected Sub btnClearFilter_Click(sender As Object, e As EventArgs)
        If txtSearchHistory IsNot Nothing Then txtSearchHistory.Text = ""
        If txtDateFilter IsNot Nothing Then txtDateFilter.Text = ""
        If txtHistoryMonthFilter IsNot Nothing Then txtHistoryMonthFilter.Text = ""
        If txtProcessedByFilter IsNot Nothing Then txtProcessedByFilter.Text = ""
        BindGrid()
        upHistoryFilters.Update()
    End Sub

    Protected Sub btnCloseHistory_Click(sender As Object, e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "closeHistory", "closeHistoryModal();", True)
    End Sub

    Protected Sub Repeater_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        If e.CommandName = "ShowModal" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            PopulateHistoryModal(reqNo)
            upModal.Update()
        ElseIf e.CommandName = "ApproveReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            ProcessApprovalAction(reqNo, True)
        ElseIf e.CommandName = "RejectReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            ProcessApprovalAction(reqNo, False)
        ElseIf e.CommandName = "DeleteReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            ProcessDeletion(reqNo)
        End If
    End Sub

    Private Sub PopulateHistoryModal(reqNo As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo)

        If req IsNot Nothing Then
            lblHistReqNo.Text = req.RequestNo
            lblHistEmpName.Text = req.EmployeeName
            
            Dim amount As String = "---"
            Dim repay As String = "---"
            Dim mode As String = "---"
            Dim reason As String = "---"

            If Not String.IsNullOrEmpty(req.Details) Then
                Try
                    Dim parts = req.Details.Split(New String() {", ", ","}, StringSplitOptions.RemoveEmptyEntries)
                    For Each part In parts
                        Dim p = part.Trim()
                        If p.StartsWith("Amount:") Then 
                            amount = p.Replace("Amount:", "").Trim()
                            If amount.StartsWith("?") Then amount = "â‚¹" & amount.Substring(1)
                        End If
                        If p.StartsWith("Repay in:") Then repay = p.Replace("Repay in:", "").Trim()
                        If p.StartsWith("Mode:") Then mode = p.Replace("Mode:", "").Trim()
                        If p.StartsWith("Reason:") Then reason = p.Replace("Reason:", "").Trim()
                    Next
                Catch
                    reason = req.Details
                End Try
                If reason = "---" Then reason = req.Details
            End If

            lblHistAmount.Text = amount
            lblHistRepay.Text = repay
            lblHistMode.Text = mode
            lblHistReason.Text = reason

            Dim stages As New List(Of StageHistoryItem)()

            ' Stage 1: Peter
            If Not String.IsNullOrEmpty(req.Stage1Status) AndAlso req.Stage1Status <> "Pending" Then
                stages.Add(New StageHistoryItem With {
                    .StageLabel = "Primary Report",
                    .StageName = "manager",
                    .StatusText = req.Stage1Status & " by " & req.Stage1By & " at " & req.Stage1At,
                    .StatusClass = req.Stage1Status.ToLower(),
                    .AvatarBg = "#3b82f6",
                    .AvatarTxt = "M"
                })
            End If

            ' Stage 2: HR Manager
            If Not String.IsNullOrEmpty(req.Stage2Status) AndAlso req.Stage2Status <> "Pending" Then
                stages.Add(New StageHistoryItem With {
                    .StageLabel = "Secondary Report",
                    .StageName = "HRFDYL",
                    .StatusText = req.Stage2Status & " by " & req.Stage2By & " at " & req.Stage2At,
                    .StatusClass = req.Stage2Status.ToLower(),
                    .AvatarBg = "#ec4899",
                    .AvatarTxt = "H"
                })
            End If

            ' Stage 3: Divya (MD)
            If Not String.IsNullOrEmpty(req.Stage3Status) AndAlso req.Stage3Status <> "Pending" Then
                stages.Add(New StageHistoryItem With {
                    .StageLabel = "Management Approval",
                    .StageName = "divya28k (MD)",
                    .StatusText = req.Stage3Status & " by " & req.Stage3By & " at " & req.Stage3At,
                    .StatusClass = req.Stage3Status.ToLower(),
                    .AvatarBg = "#8b5cf6",
                    .AvatarTxt = "D"
                })
            End If

            ' Stage 4: Gopal (MD)
            If Not String.IsNullOrEmpty(req.Stage4Status) AndAlso req.Stage4Status <> "Pending" Then
                stages.Add(New StageHistoryItem With {
                    .StageLabel = "Executive Approval",
                    .StageName = "Gopal28k (MD)",
                    .StatusText = req.Stage4Status & " by " & req.Stage4By & " at " & req.Stage4At,
                    .StatusClass = req.Stage4Status.ToLower(),
                    .AvatarBg = "#f59e0b",
                    .AvatarTxt = "G"
                })
            End If

            ' Stage 5: Raja (Department Head)
            If Not String.IsNullOrEmpty(req.Stage5Status) AndAlso req.Stage5Status <> "Pending" Then
                stages.Add(New StageHistoryItem With {
                    .StageLabel = "HOD Approval",
                    .StageName = "Rajafdyl (Department Head)",
                    .StatusText = req.Stage5Status & " by " & req.Stage5By & " at " & req.Stage5At,
                    .StatusClass = req.Stage5Status.ToLower(),
                    .AvatarBg = "#10b981",
                    .AvatarTxt = "R"
                })
            End If

            rptHistoryStages.DataSource = stages
            rptHistoryStages.DataBind()

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "showHistory", "showHistoryModal();", True)
        End If
    End Sub

    Private Sub ProcessApprovalAction(reqNo As String, isApprove As Boolean)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo AndAlso r.RequestType = "Advance Request")
        
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Management")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")

            ' Finalize the request with direct single-actor action
            req.Status = If(isApprove, "Approved", "Rejected")
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow

            empAttendance.SaveDataToFile()
            empAttendance.SaveRequestsToFile()

            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
        End If
    End Sub

    Private Sub ProcessDeletion(reqNo As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo IsNot Nothing AndAlso r.RequestNo.Trim().Equals(reqNo.Trim(), StringComparison.OrdinalIgnoreCase) AndAlso r.RequestType IsNot Nothing AndAlso r.RequestType.Trim().Equals("Advance Request", StringComparison.OrdinalIgnoreCase))
        If req IsNot Nothing Then
            empAttendance.EmpRequests.Remove(req)
            empAttendance.SaveRequestsToFile()

            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "DelSuccess", "alert('Request deleted successfully.');", True)
        End If
    End Sub
End Class











