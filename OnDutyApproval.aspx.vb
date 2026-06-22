Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI.WebControls

Partial Public Class OnDutyApproval
    Inherits System.Web.UI.Page

    ' Control Declarations (Manual)
    Protected txtSearchHistory As TextBox
    Protected txtDateFilter As TextBox
    Protected txtHistoryMonthFilter As TextBox
    Protected txtGlobalDateFilter As TextBox
    Protected txtGlobalMonthFilter As TextBox
    Protected txtProcessedByFilter As TextBox

    Protected btnClearFilter As LinkButton
    Protected upHistoryFilters As UpdatePanel
    Protected rpApprovals As Repeater
    Protected rpApprovalHistory As Repeater
    Protected pnlEmptyApprovals As Panel
    Protected pnlEmptyHistory As Panel
    Protected tableApprovalWrapper As Panel
    Protected tableHistoryWrapper As Panel

    ' Modal Controls (New)
    Protected litModalAvatar As Literal
    Protected lblModalEmpIdBranch As Label
    Protected lblModalOnDutyDate As Label
    Protected lblModalTotalDays As Label
    Protected lblModalRequestedOn As Label
    Protected lblModalDetails As Label
    Protected divProcessedBy As System.Web.UI.HtmlControls.HtmlGenericControl
    Protected lblModalProcessedBy As Label
    Protected lblModalProcessedAt As Label
    Protected btnModalApprove As LinkButton
    Protected btnModalReject As LinkButton

    Protected lblHistoryTotalCount As Label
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
            Return name.Substring(0, 1)
        Else
            Return "E"
        End If
    End Function

    Private Sub BindGrid()
        empAttendance.InitializeData()

        Dim allOnDuty = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "Onduty").ToList()

        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(),
                                      If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

        Dim displayList = (From r In allOnDuty
                           Join emp In Attendance.Employees On r.EmployeeId Equals emp.Id
                           Select r, emp).ToList().Select(Function(x)
                                                              Dim odDate As String = ""
                                                              Dim odReason As String = ""
                                                              Dim odDays As String = ""
                                                              Dim odNotes As String = ""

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

                                                              ' Prioritize global terminal status
                                                              If x.r.Status IsNot Nothing AndAlso x.r.Status <> "Pending" Then
                                                                  userStatus = x.r.Status
                                                                  processedAtStr = If(String.IsNullOrEmpty(x.r.ApprovedAt), "---", x.r.ApprovedAt)
                                                                  processedBy = If(String.IsNullOrEmpty(x.r.ApprovedBy), "---", x.r.ApprovedBy)
                                                                  If Not String.IsNullOrEmpty(x.r.ApprovedAt) Then
                                                                      DateTime.TryParseExact(x.r.ApprovedAt, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                                                                  End If
                                                              Else
                                                                  Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
                                                                  If actStage IsNot Nothing Then
                                                                      userStatus = actStage.Status
                                                                      processedAtStr = actStage.At
                                                                      processedBy = actStage.By
                                                                      DateTime.TryParseExact(actStage.At, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                                                                  End If
                                                              End If

                                                              ' Parse details
                                                              If Not String.IsNullOrEmpty(x.r.Details) AndAlso x.r.Details.Contains("Onduty From: ") Then
                                                                  Try
                                                                      Dim parts = x.r.Details.Split(New String() {", "}, StringSplitOptions.None)
                                                                      Dim fromDate As String = ""
                                                                      Dim toDate As String = ""
                                                                      For Each part In parts
                                                                          If part.StartsWith("Onduty From: ") Then
                                                                              Dim dtPart = part.Replace("Onduty From: ", "")
                                                                              If dtPart.Contains(" To: ") Then
                                                                                  Dim tSplit = dtPart.Split(New String() {" To: "}, StringSplitOptions.None)
                                                                                  fromDate = tSplit(0).Trim()
                                                                                  toDate = tSplit(1).Trim()
                                                                              End If
                                                                          End If
                                                                          If part.StartsWith("Days: ") Then odDays = part.Replace("Days: ", "").Trim()
                                                                          If part.StartsWith("Reason: ") Then odReason = part.Replace("Reason: ", "").Trim()
                                                                          If part.StartsWith("Notes: ") Then odNotes = part.Replace("Notes: ", "").Trim()
                                                                      Next
                                                                      If fromDate <> "" AndAlso toDate <> "" Then
                                                                          odDate = If(fromDate = toDate, fromDate, fromDate & " to " & toDate)
                                                                      End If
                                                                  Catch
                                                                      odNotes = x.r.Details
                                                                  End Try
                                                              Else
                                                                  odNotes = x.r.Details
                                                              End If

                                                              Dim isDeletable As Boolean = True

                                                              Return New With {
                        .QueryReason = x.r.QueryReason,
                        .RequestNo = x.r.RequestNo,
                        .EmployeeId = x.r.EmployeeId,
                        .EmployeeName = x.r.EmployeeName,
                        .Branch = x.r.Branch,
                        .PhotoPath = If(String.IsNullOrEmpty(x.emp.PhotoPath), "", ResolveUrl("~/" & x.emp.PhotoPath)),
                        .RequestDateTime = x.r.RequestDateTime,
                        .OnDutyDate = odDate,
                        .Reason = odReason,
                        .OnDutyDays = odDays,
                        .Details = odNotes,
                        .Status = x.r.Status,
                        .UserStatus = userStatus,
                        .ProcessedAt = TimeHelper.FormatDateTime12h(processedAtStr),
                        .ProcessedAtRaw = processedAtRaw,
                        .ProcessedBy = processedBy,
                        .IsDeletable = isDeletable
                    }
                                                          End Function).ToList()

        ' Sort lists: Pending (Newest Request), Processed (Newest Action)
        Dim pendingList = displayList.Where(Function(x) x.UserStatus = "Pending") _
            .OrderByDescending(Function(x)
                                   Dim d As DateTime
                                   Return If(DateTime.TryParse(x.RequestDateTime, d), d, DateTime.MinValue)
                               End Function).ToList()

        Dim processedList = displayList.Where(Function(x) x.UserStatus <> "Pending") _
            .OrderByDescending(Function(x) x.ProcessedAtRaw).ToList()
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
        pnlEmptyApprovals.Visible = (pendingList.Count = 0)
        tableApprovalWrapper.Visible = True

        rpApprovalHistory.DataSource = processedList
        rpApprovalHistory.DataBind()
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
            Dim reqNo As String = e.CommandArgument.ToString()
            hfSelectedReqNo.Value = reqNo
            PopulateModal(reqNo)
            upModal.Update()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenModal", "showApprovalModal();", True)
        ElseIf e.CommandName = "ApproveReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            ProcessApproval(reqNo)
        ElseIf e.CommandName = "RejectReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            ProcessRejection(reqNo)
        ElseIf e.CommandName = "DeleteReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            ProcessDeletion(reqNo)
        End If
    End Sub

    Private Sub ProcessDeletion(reqNo As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo AndAlso r.RequestType = "Onduty")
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

    Private Sub PopulateModal(reqNo As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo AndAlso r.RequestType = "Onduty")
        If req Is Nothing Then Return

        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(),
                                      If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

        ' Populate Request Info Card
        Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = req.EmployeeId)
        If emp IsNot Nothing Then
            litModalAvatar.Text = GetAvatarHtml(If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)), emp.Name)
            lblModalEmpName.Text = emp.Name
            lblModalEmpIdBranch.Text = req.EmployeeId & " | " & req.Branch
        End If

        lblModalReqNo.Text = req.RequestNo
        lblModalRequestedOn.Text = req.RequestDateTime

        ' Parse Details
        Dim odDate As String = "---"
        Dim odReason As String = "---"
        Dim odDays As String = "---"
        Dim odNotes As String = "---"

        If Not String.IsNullOrEmpty(req.Details) AndAlso req.Details.Contains("Onduty From: ") Then
            Try
                Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                Dim fromDate As String = ""
                Dim toDate As String = ""
                For Each part In parts
                    If part.StartsWith("Onduty From: ") Then
                        Dim dtPart = part.Replace("Onduty From: ", "")
                        If dtPart.Contains(" To: ") Then
                            Dim tSplit = dtPart.Split(New String() {" To: "}, StringSplitOptions.None)
                            fromDate = tSplit(0).Trim()
                            toDate = tSplit(1).Trim()
                        End If
                    End If
                    If part.StartsWith("Days: ") Then odDays = part.Replace("Days: ", "").Trim()
                    If part.StartsWith("Reason: ") Then odReason = part.Replace("Reason: ", "").Trim()
                    If part.StartsWith("Notes: ") Then odNotes = part.Replace("Notes: ", "").Trim()
                Next
                If fromDate <> "" AndAlso toDate <> "" Then
                    odDate = If(fromDate = toDate, fromDate, fromDate & " to " & toDate)
                End If
            Catch
                odNotes = req.Details
            End Try
        Else
            odNotes = req.Details
        End If

        lblModalOnDutyDate.Text = odDate
        lblModalTotalDays.Text = odDays
        lblModalReason.Text = odReason
        lblModalDetails.Text = odNotes

        ' Processed By Info
        Dim userStatus As String = "Pending"
        Dim processedAt As String = ""
        Dim processedBy As String = ""

        Dim stages = {
            New With {.Status = req.Stage1Status, .By = req.Stage1By, .At = req.Stage1At},
            New With {.Status = req.Stage2Status, .By = req.Stage2By, .At = req.Stage2At},
            New With {.Status = req.Stage3Status, .By = req.Stage3By, .At = req.Stage3At},
            New With {.Status = req.Stage4Status, .By = req.Stage4By, .At = req.Stage4At},
            New With {.Status = req.Stage5Status, .By = req.Stage5By, .At = req.Stage5At}
        }

        ' Prioritize global terminal status
        If req.Status <> "Pending" Then
            userStatus = req.Status
            processedAt = If(String.IsNullOrEmpty(req.ApprovedAt), "---", req.ApprovedAt)
            processedBy = If(String.IsNullOrEmpty(req.ApprovedBy), "---", req.ApprovedBy)
        Else
            Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
            If actStage IsNot Nothing Then
                userStatus = actStage.Status
                processedAt = actStage.At
                processedBy = actStage.By
            End If
        End If

        If userStatus <> "Pending" Then
            divProcessedBy.Visible = True
            lblModalProcessedBy.Text = processedBy & " (" & userStatus & ")"
            lblModalProcessedAt.Text = TimeHelper.FormatDateTime12h(processedAt)

            btnModalApprove.Visible = False
            btnModalReject.Visible = False
        Else
            divProcessedBy.Visible = False
            btnModalApprove.Visible = True
            btnModalReject.Visible = True
        End If


        upModal.Update()
    End Sub

    Protected Sub StageApproval_Command(sender As Object, e As CommandEventArgs)
        Dim reqNo As String = hfSelectedReqNo.Value
        Dim cmd As String = e.CommandName
        Dim level As Integer = Integer.Parse(cmd.Substring(cmd.Length - 1))
        Dim isAccept As Boolean = cmd.StartsWith("Accept")

        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo AndAlso r.RequestType = "Onduty")
        If req IsNot Nothing Then
            Dim status As String = If(isAccept, "Approved", "Rejected")
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Management")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")

            Select Case level
                Case 1 : req.Stage1Status = status : req.Stage1By = adminName : req.Stage1At = timeNow
                Case 2 : req.Stage2Status = status : req.Stage2By = adminName : req.Stage2At = timeNow
                Case 3 : req.Stage3Status = status : req.Stage3By = adminName : req.Stage3At = timeNow
                Case 4 : req.Stage4Status = status : req.Stage4By = adminName : req.Stage4At = timeNow
                Case 5 : req.Stage5Status = status : req.Stage5By = adminName : req.Stage5At = timeNow
            End Select

            If Not isAccept Then
                req.Status = "Rejected"
                req.ApprovedBy = adminName
                req.ApprovedAt = timeNow
                empAttendance.SaveRequestsToFile()
                Dim masterRej = CType(Me.Master, SiteMaster)
                If masterRej IsNot Nothing Then masterRej.UpdateNotificationBadge()
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
                BindGrid()
                If upHistory IsNot Nothing Then upHistory.Update()
            Else
                ' Immediate finalization for any authorized approver

                req.Status = "Approved"
                req.ApprovedBy = adminName
                req.ApprovedAt = timeNow
                FinalizeApproval(req)

                ' Close modal on approval
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)

                Dim master = CType(Me.Master, SiteMaster)
                If master IsNot Nothing Then master.UpdateNotificationBadge()
                BindGrid()
                If upHistory IsNot Nothing Then upHistory.Update()
            End If
        End If
    End Sub

    Private Sub FinalizeApproval(req As EmpRequest)
        Dim lDateFrom As DateTime = DateTime.Now.Date
        Dim lDateTo As DateTime = DateTime.Now.Date
        Dim odReason As String = "On Duty"

        If Not String.IsNullOrEmpty(req.Details) AndAlso req.Details.Contains("Onduty From: ") Then
            Try
                Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                For Each part In parts
                    part = part.Trim()
                    If part.StartsWith("Onduty From: ") Then
                        Dim range = part.Replace("Onduty From: ", "")
                        Dim dts = range.Split(New String() {" To: "}, StringSplitOptions.None)
                        Dim formats() As String = {"dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "MM/dd/yyyy"}

                        If Not DateTime.TryParseExact(dts(0).Trim(), formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, lDateFrom) Then
                            DateTime.TryParse(dts(0).Trim(), lDateFrom)
                        End If

                        If dts.Length > 1 Then
                            If Not DateTime.TryParseExact(dts(1).Trim(), formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, lDateTo) Then
                                DateTime.TryParse(dts(1).Trim(), lDateTo)
                            End If
                        Else
                            lDateTo = lDateFrom
                        End If
                    End If
                    If part.StartsWith("Reason: ") Then odReason = part.Replace("Reason: ", "").Trim()
                Next
            Catch
                odReason = req.Details
            End Try
        Else
            odReason = req.Details
        End If

        Attendance.LoadDataFromFile()
        Dim currentDate As DateTime = lDateFrom
        While currentDate <= lDateTo
            Dim currDateObj As DateTime = currentDate.Date

            ' Skip Sunday, do not mark as OnDuty
            If currDateObj.DayOfWeek <> DayOfWeek.Sunday Then
                Dim existingIndex As Integer = Attendance.AttendanceData.FindIndex(Function(r) r IsNot Nothing AndAlso (r.EmployeeId IsNot Nothing AndAlso r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = currDateObj))

                Dim record As AttendanceRecord
                If existingIndex >= 0 Then
                    record = Attendance.AttendanceData(existingIndex)
                Else
                    record = New AttendanceRecord With {
                        .EmployeeId = req.EmployeeId,
                        .AttendanceDate = currDateObj
                    }
                    Attendance.AttendanceData.Add(record)
                End If

                record.Status = "onduty"
                record.OnDutyPurpose = odReason
                If String.IsNullOrEmpty(record.InTime) Then record.InTime = "09:00"
                If String.IsNullOrEmpty(record.OutTime) Then record.OutTime = "18:00"
                record.RequestNo = req.RequestNo
                record.RequestedOn = req.RequestDateTime
                record.ApprovedBy = req.ApprovedBy
                record.ApprovedByDesignation = "Management/HOD"
                record.ApprovedAt = req.ApprovedAt
                record.OnDutyFromPlace = "Office"
                record.OnDutyToPlace = "Client Site"
            End If

            currentDate = currentDate.AddDays(1)
        End While
        Attendance.SaveDataToFile()
        empAttendance.SaveRequestsToFile()
    End Sub

    Private Sub ProcessApproval(reqNo As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo AndAlso r.RequestType = "Onduty")
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")

            ' Record in first stage for trace
            If String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending" Then
                req.Stage1Status = "Approved" : req.Stage1By = adminName : req.Stage1At = timeNow
            ElseIf String.IsNullOrEmpty(req.Stage2Status) OrElse req.Stage2Status = "Pending" Then
                req.Stage2Status = "Approved" : req.Stage2By = adminName : req.Stage2At = timeNow
            End If


            req.Status = "Approved"
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow

            FinalizeApproval(req)
            empAttendance.SaveRequestsToFile()

            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()
            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
        End If
    End Sub

    Private Sub ProcessRejection(reqNo As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo AndAlso r.RequestType = "Onduty")
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")

            req.Status = "Rejected"
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow

            ' Also record in Stage 1 for history trace if it was a direct rejection
            If String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending" Then
                req.Stage1Status = "Rejected" : req.Stage1By = adminName : req.Stage1At = timeNow
            End If

            empAttendance.SaveRequestsToFile()
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()
            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
        End If
    End Sub

    Protected Sub btnCloseModal_Click(sender As Object, e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
    End Sub

    Protected Sub btnModalApprove_Click(sender As Object, e As EventArgs)
        ProcessApproval(hfSelectedReqNo.Value)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
    End Sub

    Protected Sub btnModalReject_Click(sender As Object, e As EventArgs)
        ProcessRejection(hfSelectedReqNo.Value)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
    End Sub
End Class











