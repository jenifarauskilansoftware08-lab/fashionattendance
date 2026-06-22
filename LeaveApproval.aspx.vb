Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI.WebControls

    Partial Public Class LeaveApproval
        Inherits System.Web.UI.Page


    Public Class StageHistoryItem
        Public Property StageLabel As String
        Public Property StageName As String
        Public Property AvatarTxt As String
        Public Property AvatarBg As String
        Public Property StatusClass As String
        Public Property StatusText As String
    End Class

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

    Private Function DateInRange(selectedDate As DateTime, fromDate As DateTime, toDate As DateTime) As Boolean
        If fromDate = DateTime.MinValue Then Return False
        If toDate = DateTime.MinValue Then toDate = fromDate

        Return selectedDate.Date >= fromDate.Date AndAlso selectedDate.Date <= toDate.Date
    End Function

    Private Function MonthInRange(selectedMonth As DateTime, fromDate As DateTime, toDate As DateTime) As Boolean
        If fromDate = DateTime.MinValue Then Return False
        If toDate = DateTime.MinValue Then toDate = fromDate

        Dim monthStart = New DateTime(selectedMonth.Year, selectedMonth.Month, 1)
        Dim monthEnd = monthStart.AddMonths(1).AddDays(-1)
        Return fromDate.Date <= monthEnd.Date AndAlso toDate.Date >= monthStart.Date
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
        Dim initials As String = If(Not String.IsNullOrEmpty(name) AndAlso name.Length > 0, name.Substring(0, 1).ToUpper(), "E")

        If Not String.IsNullOrEmpty(path) Then
            Try
                Dim physicalPath As String = Server.MapPath(path)
                If IO.File.Exists(physicalPath) Then
                    Return "<img src='" & path & "' class='avatar-img' />"
                End If
            Catch
            End Try
        End If
        Return initials
    End Function

    Private Sub BindGrid()
        ' Always start with fresh data from file
        empAttendance.InitializeData()

        ' Fetch all LEAVE requests
        Dim allLeaves = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "Leave").ToList()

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

        ' Left-Join with employee data to get photo (use GroupJoin so branch employees not in local cache still appear)
        Dim displayList = (From r In allLeaves
                   Group Join emp In Attendance.Employees On r.EmployeeId Equals emp.Id Into empGroup = Group
                   Let emp = empGroup.FirstOrDefault()
                   Select r, emp).ToList().Select(Function(x)
            Dim lFrom As String = ""
            Dim lTo As String = ""
            Dim lDays As String = ""
            Dim lReason As String = ""
            Dim lNotes As String = ""
            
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
            
            ' Use local emp if found; else fall back to DB dictionary for dept/branch
            Dim dbEmp As Employee = Nothing
            dbEmpDict.TryGetValue(x.r.EmployeeId, dbEmp)
            Dim empDept As String = If(x.emp IsNot Nothing AndAlso x.emp.Dept IsNot Nothing, x.emp.Dept.Trim(), If(dbEmp IsNot Nothing, dbEmp.Dept.Trim(), ""))
            Dim empBranchStr As String = If(x.emp IsNot Nothing AndAlso x.emp.Branch IsNot Nothing, x.emp.Branch.Trim(), If(dbEmp IsNot Nothing, dbEmp.Branch.Trim(), If(x.r.Branch IsNot Nothing, x.r.Branch.Trim(), "")))
            Dim reqEmpId As String = If(x.r.EmployeeId, "").Trim()

            Dim isManagerApplying As Boolean = (reqEmpId = "2026260301" OrElse reqEmpId = "2026010402" OrElse reqEmpId = "2025240301" OrElse reqEmpId = "2026060501" OrElse reqEmpId = "2026090202")

            Dim isHydPuneBranch As Boolean = empBranchStr.IndexOf("Hyderabad", StringComparison.OrdinalIgnoreCase) >= 0 OrElse empBranchStr.IndexOf("Pune", StringComparison.OrdinalIgnoreCase) >= 0
            Dim isSalesMainEmp As Boolean = String.Equals(empDept, "Sales", StringComparison.OrdinalIgnoreCase) AndAlso Not isHydPuneBranch
            Dim isSalesHydPuneEmp As Boolean = String.Equals(empDept, "Sales", StringComparison.OrdinalIgnoreCase) AndAlso isHydPuneBranch
            Dim isSalesBranchEmp As Boolean = False
            Dim isSoftwareEmp As Boolean = String.Equals(empDept, "Software", StringComparison.OrdinalIgnoreCase)
            Dim isServiceMainEmp As Boolean = String.Equals(empDept, "Service Engineer", StringComparison.OrdinalIgnoreCase) AndAlso Not isHydPuneBranch
            Dim isServiceHydPuneEmp As Boolean = String.Equals(empDept, "Service Engineer", StringComparison.OrdinalIgnoreCase) AndAlso isHydPuneBranch
            Dim isServiceBranchEmp As Boolean = False

            If isManagerApplying Then
                If currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501" Then
                    userStatus = "Hidden"
                ElseIf x.r.Status IsNot Nothing AndAlso x.r.Status <> "Pending" Then
                    userStatus = x.r.Status
                    processedAtStr = If(String.IsNullOrEmpty(x.r.ApprovedAt), "---", x.r.ApprovedAt)
                    processedBy = If(String.IsNullOrEmpty(x.r.ApprovedBy), "---", x.r.ApprovedBy)
                    If Not String.IsNullOrEmpty(x.r.ApprovedAt) Then
                        If Not DateTime.TryParseExact(x.r.ApprovedAt, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                            DateTime.TryParse(x.r.ApprovedAt, processedAtRaw)
                        End If
                    End If
                Else
                    If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                        userStatus = "Pending"
                    Else
                        Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
                        If actStage IsNot Nothing Then
                            userStatus = actStage.Status
                            processedAtStr = actStage.At
                            processedBy = actStage.By
                            If Not DateTime.TryParseExact(actStage.At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                DateTime.TryParse(actStage.At, processedAtRaw)
                            End If
                        Else
                            userStatus = "Pending"
                        End If
                    End If
                End If
            ElseIf isSalesMainEmp AndAlso (currentUserId = "2026010402" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501") Then
                userStatus = "Hidden"
            ElseIf isSalesHydPuneEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501") Then
                userStatus = "Hidden"
            ElseIf isSalesBranchEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501") Then
                userStatus = "Hidden"
            ElseIf isSoftwareEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2026060501") Then
                userStatus = "Hidden"
            ElseIf isServiceMainEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2025240301") Then
                userStatus = "Hidden"
            ElseIf isServiceHydPuneEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501") Then
                userStatus = "Hidden"
            ElseIf isServiceBranchEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2026060501" OrElse currentUserId = "2025240301") Then
                userStatus = "Hidden"
            ElseIf Not isSalesMainEmp AndAlso Not isSalesHydPuneEmp AndAlso Not isSalesBranchEmp AndAlso Not isSoftwareEmp AndAlso Not isServiceMainEmp AndAlso Not isServiceHydPuneEmp AndAlso Not isServiceBranchEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501") Then
                userStatus = "Hidden"
            ElseIf x.r.Status IsNot Nothing AndAlso x.r.Status <> "Pending" Then
                userStatus = x.r.Status
                processedAtStr = If(String.IsNullOrEmpty(x.r.ApprovedAt), "---", x.r.ApprovedAt)
                processedBy = If(String.IsNullOrEmpty(x.r.ApprovedBy), "---", x.r.ApprovedBy)
                If Not String.IsNullOrEmpty(x.r.ApprovedAt) Then
                    If Not DateTime.TryParseExact(x.r.ApprovedAt, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                        DateTime.TryParse(x.r.ApprovedAt, processedAtRaw)
                    End If
                End If
            Else
                If isSalesMainEmp Then
                    If currentUserId = "2026260301" Then
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Pending"
                        Else
                            userStatus = x.r.Stage1Status
                            processedAtStr = x.r.Stage1At
                            processedBy = x.r.Stage1By
                            If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                            End If
                        End If
                    Else
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Waiting for Manager Approval"
                        Else
                            userStatus = "Pending"
                        End If
                    End If
                ElseIf isSalesHydPuneEmp Then
                    If currentUserId = "2026010402" Then
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Pending"
                        Else
                            userStatus = x.r.Stage1Status
                            processedAtStr = x.r.Stage1At
                            processedBy = x.r.Stage1By
                            If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                            End If
                        End If
                    Else
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Waiting for Manager Approval"
                        Else
                            userStatus = "Pending"
                        End If
                    End If
                ElseIf isSalesBranchEmp Then
                    If currentUserId = "2026010402" Then
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Pending"
                        Else
                            userStatus = x.r.Stage1Status
                            processedAtStr = x.r.Stage1At
                            processedBy = x.r.Stage1By
                            If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                            End If
                        End If
                    Else
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Waiting for Manager Approval"
                        Else
                            userStatus = "Pending"
                        End If
                    End If
                ElseIf isSoftwareEmp Then
                    If currentUserId = "2025240301" Then
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Pending"
                        Else
                            userStatus = x.r.Stage1Status
                            processedAtStr = x.r.Stage1At
                            processedBy = x.r.Stage1By
                            If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                            End If
                        End If
                    Else
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Waiting for Manager Approval"
                        Else
                            userStatus = "Pending"
                        End If
                    End If
                ElseIf isServiceMainEmp Then
                    If currentUserId = "2026060501" Then
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Pending"
                        Else
                            userStatus = x.r.Stage1Status
                            processedAtStr = x.r.Stage1At
                            processedBy = x.r.Stage1By
                            If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                            End If
                        End If
                    Else
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Waiting for Manager Approval"
                        Else
                            userStatus = "Pending"
                        End If
                    End If
                ElseIf isServiceHydPuneEmp Then
                    If currentUserId = "2026010402" Then
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Pending"
                        Else
                            userStatus = x.r.Stage1Status
                            processedAtStr = x.r.Stage1At
                            processedBy = x.r.Stage1By
                            If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                            End If
                        End If
                    Else
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Waiting for Manager Approval"
                        Else
                            userStatus = "Pending"
                        End If
                    End If
                ElseIf isServiceBranchEmp Then
                    If currentUserId = "2026010402" Then
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Pending"
                        Else
                            userStatus = x.r.Stage1Status
                            processedAtStr = x.r.Stage1At
                            processedBy = x.r.Stage1By
                            If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                            End If
                        End If
                    Else
                        If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                            userStatus = "Waiting for Manager Approval"
                        Else
                            userStatus = "Pending"
                        End If
                    End If
                Else
                    Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
                    If actStage IsNot Nothing Then
                        userStatus = actStage.Status
                        processedAtStr = actStage.At
                        processedBy = actStage.By
                        If Not DateTime.TryParseExact(actStage.At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                            DateTime.TryParse(actStage.At, processedAtRaw)
                        End If
                    End If
                End If
            End If
            
            ' Format: "Leave From: {lFrom} To: {lTo}, Days: {lDays}, Reason: {lReason}, Notes: {lDetails}"
            If Not String.IsNullOrEmpty(x.r.Details) AndAlso x.r.Details.Contains("Leave From:") Then
                Try
                    Dim parts = x.r.Details.Split(New String() {", "}, StringSplitOptions.None)
                    For Each part In parts
                        part = part.Trim()
                        If part.StartsWith("Leave From: ") Then 
                           Dim range = part.Replace("Leave From: ", "")
                           Dim dts = range.Split(New String() {" To: "}, StringSplitOptions.None)
                           lFrom = dts(0).Trim()
                           If dts.Length > 1 Then lTo = dts(1).Trim()
                        End If
                        If part.StartsWith("Days: ") Then lDays = part.Replace("Days: ", "").Trim()
                        If part.StartsWith("Reason: ") Then lReason = part.Replace("Reason: ", "").Trim()
                        If part.StartsWith("Notes: ") Then lNotes = part.Replace("Notes: ", "").Trim()
                    Next
                Catch
                    lReason = x.r.Details
                End Try
            Else
                lReason = x.r.Details
            End If

            Dim isDeletable As Boolean = True
            Dim lFromDate As DateTime = DateTime.MinValue
            Dim lToDate As DateTime = DateTime.MinValue
            TryParseDateFilter(lFrom, lFromDate)
            TryParseDateFilter(lTo, lToDate)
            If lToDate = DateTime.MinValue Then lToDate = lFromDate

            Return New With {
                .QueryReason = x.r.QueryReason,
                .RequestNo = x.r.RequestNo,
                .EmployeeId = x.r.EmployeeId,
                .EmployeeName = x.r.EmployeeName,
                .Branch = x.r.Branch,
                .PhotoPath = If(x.emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(x.emp.PhotoPath), ResolveUrl("~/" & x.emp.PhotoPath), ""),
                .RequestDateTime = x.r.RequestDateTime,
                .Duration = lFrom & " to " & lTo,
                .LeaveFromDate = lFromDate,
                .LeaveToDate = lToDate,
                .TotalDays = lDays,
                .Reason = lReason,
                .Details = lNotes,
                .Status = x.r.Status,
                .UserStatus = userStatus,
                .ProcessedAt = TimeHelper.FormatDateTime12h(processedAtStr),
                .ProcessedAtRaw = processedAtRaw,
                .ProcessedBy = processedBy,
                .IsDeletable = isDeletable
            }
        End Function).ToList()

        ' Filter lists
        Dim pendingList = displayList.Where(Function(x) x.UserStatus = "Pending" OrElse x.UserStatus = "Waiting for Manager Approval").OrderByDescending(Function(x)
                               Dim reqDt As DateTime
                               Dim dtFormats() As String = {"dd-MM-yyyy hh:mm tt", "dd-MM-yyyy HH:mm", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm", "dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd"}
                               If DateTime.TryParseExact(x.RequestDateTime, dtFormats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, reqDt) OrElse DateTime.TryParse(x.RequestDateTime, reqDt) Then
                                   Return reqDt
                               End If
                               Return DateTime.MinValue
                           End Function).ToList()

        Dim processedList = displayList.Where(Function(x) x.UserStatus <> "Pending" AndAlso x.UserStatus <> "Waiting for Manager Approval" AndAlso x.UserStatus <> "Hidden").OrderByDescending(Function(x) x.ProcessedAtRaw).ThenByDescending(Function(x)
                               Dim reqDt As DateTime
                               Dim dtFormats() As String = {"dd-MM-yyyy hh:mm tt", "dd-MM-yyyy HH:mm", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm", "dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd"}
                               If DateTime.TryParseExact(x.RequestDateTime, dtFormats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, reqDt) OrElse DateTime.TryParse(x.RequestDateTime, reqDt) Then
                                   Return reqDt
                               End If
                               Return DateTime.MinValue
                           End Function).ToList()
        Dim selectedGlobalDate As DateTime
        If txtGlobalDateFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtGlobalDateFilter.Text) AndAlso TryParseDateFilter(txtGlobalDateFilter.Text, selectedGlobalDate) Then
            pendingList = pendingList.Where(Function(x) DateInRange(selectedGlobalDate, x.LeaveFromDate, x.LeaveToDate)).ToList()
            processedList = processedList.Where(Function(x) DateInRange(selectedGlobalDate, x.LeaveFromDate, x.LeaveToDate)).ToList()
        ElseIf txtGlobalMonthFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtGlobalMonthFilter.Text) Then
            Dim selectedGlobalMonth As DateTime
            If DateTime.TryParseExact(txtGlobalMonthFilter.Text.Trim(), "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, selectedGlobalMonth) Then
                pendingList = pendingList.Where(Function(x) MonthInRange(selectedGlobalMonth, x.LeaveFromDate, x.LeaveToDate)).ToList()
                processedList = processedList.Where(Function(x) MonthInRange(selectedGlobalMonth, x.LeaveFromDate, x.LeaveToDate)).ToList()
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
                processedList = processedList.Where(Function(x) DateInRange(d, x.LeaveFromDate, x.LeaveToDate)).ToList()
            End If
        ElseIf txtHistoryMonthFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtHistoryMonthFilter.Text) Then
            Dim historyMonth As DateTime
            If DateTime.TryParseExact(txtHistoryMonthFilter.Text.Trim(), "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, historyMonth) Then
                processedList = processedList.Where(Function(x) MonthInRange(historyMonth, x.LeaveFromDate, x.LeaveToDate)).ToList()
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

        ' Active Approvals Panel Visibility
        rpApprovals.DataSource = pendingList
        rpApprovals.DataBind()
        pnlEmptyApprovals.Visible = (pendingList.Count = 0)
        tableApprovalWrapper.Visible = True

        ' History Panel Visibility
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

    Protected Sub Repeater_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        If e.CommandName = "ApproveReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            ProcessApprovalAction(reqNo, True)
        ElseIf e.CommandName = "RejectReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            ProcessApprovalAction(reqNo, False)
        ElseIf e.CommandName = "DeleteReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            DeleteRequest(reqNo)
        ElseIf e.CommandName = "ShowModal" OrElse e.CommandName = "ShowHistoryModal" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            PopulateHistoryModal(reqNo)
            If upHistory IsNot Nothing Then upHistory.Update()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowHistoryModal", "showHistoryModal();", True)
        End If
    End Sub

    Private Sub DeleteRequest(reqNo As String)
        empAttendance.InitializeData()
        Dim req = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Leave")
        
        If req IsNot Nothing Then
            RemoveAttendanceRecord(req)
            empAttendance.EmpRequests.Remove(req)
            empAttendance.SaveRequestsToFile()
            
            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "DelSuccess", "alert('Request deleted successfully.');", True)
        End If
    End Sub

    Private Sub ProcessApprovalAction(reqNo As String, isApprove As Boolean)
        empAttendance.InitializeData()
        Dim req = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Leave")
        
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Management")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm:ss tt")
            Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

            Dim currentUserId_auto As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))
            
            If currentUserId_auto = "2026260301" OrElse currentUserId_auto = "2025240301" OrElse currentUserId_auto = "2026060501" OrElse currentUserId_auto = "2026010402" Then
                req.Stage1Status = If(isApprove, "Approved", "Rejected")
                req.Stage1By = adminName
                req.Stage1At = timeNow
                
                If Not isApprove Then
                    req.Status = "Rejected"
                    RemoveAttendanceRecord(req)
                End If
                empAttendance.SaveRequestsToFile()

                Dim mstr = CType(Me.Master, SiteMaster)
                If mstr IsNot Nothing Then mstr.UpdateNotificationBadge()

                BindGrid()
                If upHistory IsNot Nothing Then upHistory.Update()
                Return
            End If

            req.Status = If(isApprove, "Approved", "Rejected")
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow

            ' Also record in Stage 1 for history trace
            If String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending" Then
                req.Stage1Status = req.Status : req.Stage1By = adminName : req.Stage1At = timeNow
            End If

            If isApprove Then
                FinalizeApproval(req)
            Else
                RemoveAttendanceRecord(req)
                empAttendance.SaveRequestsToFile()
            End If

            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
        End If
    End Sub

    Private Sub RemoveAttendanceRecord(req As EmpRequest)
        If req Is Nothing Then Return
        Dim lDateFrom As DateTime = DateTime.MinValue
        Dim lDateTo As DateTime = DateTime.MinValue

        ApprovalDateHelper.TryExtractDateRangeAfterLabel(req.Details, "Leave From:", lDateFrom, lDateTo)

        If lDateFrom <> DateTime.MinValue Then
            Attendance.LoadDataFromFile()
            Dim currentDate As DateTime = lDateFrom
            Dim endD As DateTime = If(lDateTo <> DateTime.MinValue, lDateTo, lDateFrom)
            Dim dataChanged As Boolean = False
            
            While currentDate <= endD
                Dim currDateObj As DateTime = currentDate.Date
                Dim removedCount As Integer = Attendance.AttendanceData.RemoveAll(Function(r) r IsNot Nothing AndAlso (r.EmployeeId IsNot Nothing AndAlso r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = currDateObj AndAlso r.Status = "leave"))
                If removedCount > 0 Then
                    dataChanged = True
                End If
                currentDate = currentDate.AddDays(1)
            End While
            
            If dataChanged Then
                Attendance.SaveDataToFile()
            End If
        End If
    End Sub

    Private Sub FinalizeApproval(req As EmpRequest)
        ' Logic for Leave Approval
        Dim lDateFrom As DateTime = DateTime.MinValue
        Dim lDateTo As DateTime = DateTime.MinValue
        Dim lReason As String = "Leave"
        Dim lNotes As String = ""

        If Not String.IsNullOrEmpty(req.Details) AndAlso req.Details.Contains("Leave From:") Then
            Try
                ApprovalDateHelper.TryExtractDateRangeAfterLabel(req.Details, "Leave From:", lDateFrom, lDateTo)

                Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                
                For Each part In parts
                    part = part.Trim()
                    If part.StartsWith("Reason: ") Then lReason = part.Replace("Reason: ", "").Trim()
                    If part.StartsWith("Notes: ") Then lNotes = part.Replace("Notes: ", "").Trim()
                Next
            Catch
                lReason = req.Details
            End Try
        Else
            lReason = req.Details
        End If

        If lDateFrom = DateTime.MinValue Then lDateFrom = DateTime.Now.Date
        If lDateTo = DateTime.MinValue Then lDateTo = lDateFrom

        Dim fullReason As String = lReason
        If Not String.IsNullOrEmpty(lNotes) Then fullReason &= " (" & lNotes & ")"

        Attendance.LoadDataFromFile()
        Dim currentDate As DateTime = lDateFrom
        While currentDate <= lDateTo
            Dim currDateObj As DateTime = currentDate.Date
            
            ' Skip Sunday, do not mark as Leave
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

                record.Status = "leave"
                record.LeaveReason = fullReason
                record.LeaveFromDate = lDateFrom
                record.LeaveToDate = lDateTo
                record.RequestNo = req.RequestNo
                record.RequestedOn = req.RequestDateTime
                record.ApprovedBy = req.ApprovedBy
                record.ApprovedByDesignation = "Management/HOD"
                record.ApprovedAt = req.ApprovedAt
            End If
            
            currentDate = currentDate.AddDays(1)
        End While
        Attendance.SaveDataToFile()
        empAttendance.SaveRequestsToFile()
    End Sub

    Private Sub PopulateHistoryModal(reqNo As String)
        empAttendance.InitializeData()
        Dim req = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Leave")
        If req Is Nothing Then Return

        ' Parse Details
        Dim lFrom As String = ""
        Dim lTo As String = ""
        Dim lDays As String = ""
        Dim lReason As String = ""
        Dim lNotes As String = ""

        If Not String.IsNullOrEmpty(req.Details) AndAlso req.Details.Contains("Leave From:") Then
            Try
                Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                For Each part In parts
                    If part.Trim().StartsWith("Leave From: ") Then
                        Dim range = part.Replace("Leave From: ", "")
                        Dim dts = range.Split(New String() {" To: "}, StringSplitOptions.None)
                        lFrom = dts(0).Trim()
                        If dts.Length > 1 Then lTo = dts(1).Trim()
                    End If
                    If part.Trim().StartsWith("Days: ") Then lDays = part.Replace("Days: ", "").Trim()
                    If part.Trim().StartsWith("Reason: ") Then lReason = part.Replace("Reason: ", "").Trim()
                    If part.Trim().StartsWith("Notes: ") Then lNotes = part.Replace("Notes: ", "").Trim()
                Next
            Catch
            End Try
        End If

        lblHistReqNo.Text = req.RequestNo
        lblHistEmpName.Text = req.EmployeeName
        lblHistDate.Text = lFrom & " to " & lTo
        lblHistDays.Text = lDays
        lblHistReason.Text = lReason
        lblHistDetails.Text = lNotes

        ' Populate Stages Repeater - ONLY show non-pending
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

        ' If no explicit stages but processed globally, show final action
        If stages.Count = 0 AndAlso req.Status <> "Pending" Then
             stages.Add(CreateStageItem("Final Approval", req.ApprovedBy, "A", "#6366f1", req.Status, req.ApprovedBy, req.ApprovedAt))
        End If

        rptHistoryStages.DataSource = stages
        rptHistoryStages.DataBind()
    End Sub

    Private Function CreateStageItem(label As String, name As String, initial As String, color As String, status As String, [by] As String, at As String) As StageHistoryItem
        Dim item As New StageHistoryItem()
        item.StageLabel = label
        item.StageName = name
        item.AvatarTxt = If(String.IsNullOrEmpty(name), initial, name.Substring(0, 1))
        item.AvatarBg = color

        item.StatusClass = status.ToLower()
        item.StatusText = String.Format("{0} by {1} at {2}", status, [by], at)
        If status = "Approved" Then item.AvatarBg = "#10b981"
        If status = "Rejected" Then item.AvatarBg = "#ef4444"

        Return item
    End Function

    Protected Sub btnCloseHistory_Click(sender As Object, e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseHistoryModal", "closeHistoryModal();", True)
    End Sub
End Class












