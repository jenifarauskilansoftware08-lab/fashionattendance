Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports AttendanceHRSoftware
Imports System.Globalization

Partial Public Class empPermissionLedger
    Inherits System.Web.UI.Page

    Protected WithEvents litTotalRecords As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litDateRange As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litDateRangeSub As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litAvgHours As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litTotalHours As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litTotalDeduction As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litTotalCL As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litApprovedCount As Global.System.Web.UI.WebControls.Literal

    Private Property PageIndex As Integer
        Get
            Return If(ViewState("PageIndex") Is Nothing, 0, CInt(ViewState("PageIndex")))
        End Get
        Set(value As Integer)
            ViewState("PageIndex") = value
        End Set
    End Property

    Private Property PageSize As Integer
        Get
            If ddlPageSize IsNot Nothing AndAlso Not String.IsNullOrEmpty(ddlPageSize.SelectedValue) Then
                Return Convert.ToInt32(ddlPageSize.SelectedValue)
            End If
            Return If(ViewState("PageSize") Is Nothing, 10, CInt(ViewState("PageSize")))
        End Get
        Set(value As Integer)
            ViewState("PageSize") = value
            If ddlPageSize IsNot Nothing Then
                Dim item = ddlPageSize.Items.FindByValue(value.ToString())
                If item IsNot Nothing Then
                    ddlPageSize.ClearSelection()
                    item.Selected = True
                End If
            End If
        End Set
    End Property

    Public Class PermissionLedgerRecord
        Public Property RequestNo As String
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property EmployeeRole As String
        Public Property Initials As String
        Public Property PermissionDate As String
        Public Property PermissionDateRaw As DateTime
        Public Property Reason As String
        Public Property Details As String
        Public Property Hours As String
        Public Property CLApplied As String = "0"
        Public Property DeductionAmount As String = "0.00"
        Public Property TotalHoursDuration As String
        Public Property RequestedOn As String
        Public Property ApprovedBy As String
        Public Property ApprovedAt As String
        Public Property Status As String
    End Class

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            If Session("AdminId") Is Nothing Then
                If phAdminFilter IsNot Nothing Then phAdminFilter.Visible = False
            End If
            
            ' Do not prefill dates to allow placeholder dd/mm/yyyy to display
            txtStartDateFilter.Text = ""
            txtEndDateFilter.Text = ""

            LoadEmployeeFilter()
            BindPermissionRepeater()
        End If
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        PageIndex = 0
        BindPermissionRepeater()
    End Sub

    Private Sub BindPermissionRepeater()
        Attendance.LoadDataFromFile()
        Attendance.InitializeData()
        empAttendance.LoadRequestsFromFile()

        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        Dim isAdmin As Boolean = Session("AdminId") IsNot Nothing
        Dim selectedEmployeeId As String = If(ddlEmployeesFilter IsNot Nothing AndAlso ddlEmployeesFilter.SelectedValue <> "All", ddlEmployeesFilter.SelectedValue, "")
        
        Dim startDate As DateTime = DateTime.MinValue
        Dim endDate As DateTime = DateTime.MaxValue

        If Not String.IsNullOrEmpty(txtStartDateFilter.Text) Then
            TryParseFilterDate(txtStartDateFilter.Text, startDate)
        End If
        If Not String.IsNullOrEmpty(txtEndDateFilter.Text) Then
            TryParseFilterDate(txtEndDateFilter.Text, endDate)
            endDate = endDate.Date.AddDays(1).AddTicks(-1)
        End If

        Dim allPermissions As New List(Of PermissionLedgerRecord)()
        Dim clUsageTracker As New Dictionary(Of String, Double)()

        If Attendance.AttendanceData IsNot Nothing Then
            ' Match Admin Logic: Filter by "halfday" and exclude "Standard Half Day"
            Dim query = Attendance.AttendanceData.Where(Function(a) (isAdmin OrElse a.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase)) AndAlso
                                                       (String.IsNullOrEmpty(selectedEmployeeId) OrElse a.EmployeeId.Equals(selectedEmployeeId, StringComparison.OrdinalIgnoreCase)) AndAlso
                                                       a.Status.ToLower() = "halfday" AndAlso 
                                                       Not (String.IsNullOrEmpty(a.PermissionHours) OrElse 
                                                            a.PermissionHours.ToLower().Contains("standard") OrElse 
                                                            a.PermissionHours = "4"))

            ' Date Filter
            query = query.Where(Function(a) a.AttendanceDate >= startDate AndAlso a.AttendanceDate <= endDate)

            ' Sort by date to apply CL logic correctly
            Dim queryList = query.OrderBy(Function(a) a.AttendanceDate).ToList()

            For Each record In queryList
                Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(record.EmployeeId, StringComparison.OrdinalIgnoreCase))
                Dim empName = If(emp IsNot Nothing, emp.Name, record.EmployeeId)
                Dim empRole = If(emp IsNot Nothing, emp.Role, "Staff Member")

                ' Calculation Logic (Matching Admin)
                Dim displayHours As String = If(String.IsNullOrEmpty(record.PermissionHours), "4", record.PermissionHours)
                Dim calcDur As Double = 0
                If displayHours.Contains(" to ") Then
                    Dim parts = displayHours.Split(New String() {" to "}, StringSplitOptions.None)
                    If parts.Length = 2 Then
                        Dim t1, t2 As DateTime
                        If DateTime.TryParse(parts(0), t1) AndAlso DateTime.TryParse(parts(1), t2) Then
                            Dim dur = (t2 - t1).TotalHours
                            If dur < 0 Then dur += 24
                            calcDur = dur
                        End If
                    End If
                End If
                If calcDur = 0 Then Double.TryParse(displayHours.Replace(" Hours", "").Trim(), calcDur)
                If calcDur = 0 Then calcDur = 4

                Dim entry As New PermissionLedgerRecord With {
                    .RequestNo = If(String.IsNullOrEmpty(record.RequestNo), "-", record.RequestNo),
                    .EmployeeId = record.EmployeeId,
                    .EmployeeName = empName,
                    .EmployeeRole = empRole,
                    .Initials = GetInitials(empName),
                    .PermissionDate = record.AttendanceDate.ToString("dd-MM-yyyy"),
                    .PermissionDateRaw = record.AttendanceDate,
                    .Reason = If(Not String.IsNullOrEmpty(record.PermissionReason), record.PermissionReason, If(Not String.IsNullOrEmpty(record.HalfDayReason), record.HalfDayReason, "Permission")),
                    .Details = If(Not String.IsNullOrEmpty(record.PermissionNotes), record.PermissionNotes, "-"),
                    .Hours = displayHours,
                    .TotalHoursDuration = Math.Round(calcDur, 1).ToString() & " hr",
                    .RequestedOn = FormatRequestedOn(record.RequestedOn),
                    .ApprovedBy = If(String.IsNullOrEmpty(record.ApprovedBy), "-", record.ApprovedBy),
                    .ApprovedAt = FormatRequestedOn(record.ApprovedAt),
                    .Status = "Approved",
                    .CLApplied = "0",
                    .DeductionAmount = "0.00"
                }

                ' CL Calculation
                Dim isEligibleForCL As Boolean = False
                If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.JoinedDate) Then
                    Dim jDate As DateTime
                    Dim formats As String() = {"dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy", "d-M-yyyy", "M/d/yyyy"}
                    If DateTime.TryParseExact(emp.JoinedDate, formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, jDate) Then
                        If jDate > DateTime.MinValue AndAlso record.AttendanceDate >= jDate.AddMonths(6) Then
                            isEligibleForCL = True
                        End If
                    ElseIf DateTime.TryParse(emp.JoinedDate, jDate) Then
                        If jDate > DateTime.MinValue AndAlso record.AttendanceDate >= jDate.AddMonths(6) Then
                            isEligibleForCL = True
                        End If
                    End If
                End If

                Dim deductionHours As Double = calcDur
                If isEligibleForCL Then
                    Dim monthKey = record.EmployeeId.ToLower() & record.AttendanceDate.ToString("yyyyMM")
                    Dim accumulatedCL As Double = 0
                    If clUsageTracker.ContainsKey(monthKey) Then
                        accumulatedCL = clUsageTracker(monthKey)
                    End If

                    Dim remainingCL = Math.Max(0.0, 1.5 - accumulatedCL)
                    If remainingCL > 0 Then
                        Dim freeApplied = Math.Min(calcDur, remainingCL)
                        deductionHours = calcDur - freeApplied
                        clUsageTracker(monthKey) = accumulatedCL + freeApplied
                        entry.CLApplied = Math.Round(freeApplied, 1).ToString() & " hr"
                    Else
                        entry.CLApplied = "0"
                    End If
                Else
                    entry.CLApplied = "0"
                End If

                If deductionHours > 0 AndAlso emp IsNot Nothing Then
                    If emp.BaseSalary > 0 Then
                        Dim hourlyRate As Decimal = (emp.BaseSalary / 30D) / 8D
                        Dim amount As Decimal = CDec(deductionHours) * hourlyRate
                        entry.DeductionAmount = amount.ToString("N2")
                    Else
                        entry.DeductionAmount = (deductionHours * 100).ToString("N2")
                    End If
                End If

                allPermissions.Add(entry)
            Next
        End If

        Dim requestPermissions = (From r In empAttendance.EmpRequests
                                 Where (isAdmin OrElse r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase)) AndAlso
                                 (String.IsNullOrEmpty(selectedEmployeeId) OrElse r.EmployeeId.Equals(selectedEmployeeId, StringComparison.OrdinalIgnoreCase)) AndAlso
                                 r.RequestType.Equals("Permission", StringComparison.OrdinalIgnoreCase) AndAlso 
                                 (r.Status.Equals("Pending", StringComparison.OrdinalIgnoreCase) OrElse r.Status.Equals("Rejected", StringComparison.OrdinalIgnoreCase))
                                 Select New PermissionLedgerRecord With {
                                     .RequestNo = r.RequestNo,
                                     .EmployeeId = r.EmployeeId,
                                     .EmployeeName = r.EmployeeName,
                                     .EmployeeRole = "Staff",
                                     .Initials = GetInitials(r.EmployeeName),
                                     .PermissionDate = ParseDateDisplaySafe(r.Details, "Date: "),
                                     .PermissionDateRaw = ParseDateSafe(r.Details, "Date: "),
                                     .Hours = ParseHoursSafe(r.Details),
                                     .Reason = ParseReasonSafe(r.Details),
                                     .RequestedOn = r.RequestDateTime,
                                     .ApprovedBy = If(String.IsNullOrEmpty(r.ApprovedBy), "-", r.ApprovedBy),
                                     .ApprovedAt = FormatRequestedOn(r.ApprovedAt),
                                     .Details = r.Details,
                                     .Status = r.Status
                                 }).Where(Function(p) p.PermissionDateRaw >= startDate AndAlso p.PermissionDateRaw <= endDate).ToList()

        For Each entry In requestPermissions
            Dim originalDetails = entry.Details
            
            ' Fix empty Reason using Type fallback
            Dim parsedReason = entry.Reason
            If String.IsNullOrEmpty(parsedReason) OrElse parsedReason = "-" Then
                Dim typeVal = ParseTypeSafe(originalDetails)
                If Not String.IsNullOrEmpty(typeVal) AndAlso typeVal <> "-" Then
                    parsedReason = typeVal & " Permission"
                Else
                    parsedReason = "Permission"
                End If
            End If
            entry.Reason = parsedReason

            ' Calculate Hours Duration
            Dim displayHours As String = If(String.IsNullOrEmpty(entry.Hours), "4", entry.Hours)
            Dim calcDur As Double = 0
            If displayHours.Contains(" to ") Then
                Dim parts = displayHours.Split(New String() {" to "}, StringSplitOptions.None)
                If parts.Length = 2 Then
                    Dim t1, t2 As DateTime
                    If DateTime.TryParse(parts(0), t1) AndAlso DateTime.TryParse(parts(1), t2) Then
                        Dim dur = (t2 - t1).TotalHours
                        If dur < 0 Then dur += 24
                        calcDur = dur
                    End If
                End If
            End If
            If calcDur = 0 Then Double.TryParse(displayHours.Replace(" Hours", "").Trim(), calcDur)
            If calcDur = 0 Then calcDur = 4

            entry.TotalHoursDuration = Math.Round(calcDur, 1).ToString() & " hr"

            entry.CLApplied = "0"
            entry.DeductionAmount = "0.00"

            ' Overwrite Details with Status Text
            entry.Details = If(entry.Status = "Pending", "Pending Request", "Request " & entry.Status)
        Next

        allPermissions.AddRange(requestPermissions)
        
        Dim sortedPermissions = allPermissions.OrderByDescending(Function(p) p.PermissionDateRaw).ToList()

        Dim totalCount As Integer = sortedPermissions.Count
        Dim pageSizeVal As Integer = PageSize
        Dim totalPages As Integer = CInt(Math.Ceiling(totalCount / pageSizeVal))
        If totalPages = 0 Then totalPages = 1

        If PageIndex >= totalPages Then
            PageIndex = totalPages - 1
        End If
        If PageIndex < 0 Then PageIndex = 0

        Dim pagedData = sortedPermissions.Skip(PageIndex * pageSizeVal).Take(pageSizeVal).ToList()

        rpPermissions.DataSource = pagedData
        rpPermissions.DataBind()

        ' Update custom pager outside the table
        If lblPageIndex IsNot Nothing AndAlso btnPrev IsNot Nothing AndAlso btnNext IsNot Nothing AndAlso pnlPager IsNot Nothing Then
            lblPageIndex.Text = (PageIndex + 1).ToString()
            btnPrev.Enabled = (PageIndex > 0)
            btnNext.Enabled = (PageIndex < totalPages - 1)
            pnlPager.Visible = True
        End If

        ' Update Showing text
        lblShowingRecords.Text = $"Showing {If(totalCount = 0, 0, PageIndex * pageSizeVal + 1)} to {Math.Min((PageIndex + 1) * pageSizeVal, totalCount)} of {totalCount} records"

        ' Metrics Calculation
        If litTotalRecords IsNot Nothing Then litTotalRecords.Text = sortedPermissions.Count.ToString()

        Dim totalHoursNum As Double = 0
        Dim totalCLHoursNum As Double = 0
        Dim totalDeductionAmount As Decimal = 0

        For Each p In sortedPermissions
            Dim pVal As Double
            If Not String.IsNullOrEmpty(p.TotalHoursDuration) AndAlso Double.TryParse(p.TotalHoursDuration.Replace("hr", "").Trim(), pVal) Then
                totalHoursNum += pVal
            End If

            If Not String.IsNullOrEmpty(p.CLApplied) AndAlso p.CLApplied <> "0" Then
                Dim clVal As Double
                If Double.TryParse(p.CLApplied.Replace("hr", "").Trim(), clVal) Then
                    totalCLHoursNum += clVal
                End If
            End If

            Dim pAmt As Decimal
            If Not String.IsNullOrEmpty(p.DeductionAmount) AndAlso Decimal.TryParse(p.DeductionAmount.Replace("₹", "").Trim(), pAmt) Then
                totalDeductionAmount += pAmt
            End If
        Next

        If litTotalHours IsNot Nothing Then litTotalHours.Text = Math.Round(totalHoursNum, 1).ToString()
        If litTotalCL IsNot Nothing Then litTotalCL.Text = Math.Round(totalCLHoursNum, 1).ToString()
        If litTotalDeduction IsNot Nothing Then litTotalDeduction.Text = "&#8377; " & totalDeductionAmount.ToString("N2")

        If sortedPermissions.Count > 0 Then
            If litAvgHours IsNot Nothing Then litAvgHours.Text = Math.Round(totalHoursNum / sortedPermissions.Count, 1).ToString()
        Else
            If litAvgHours IsNot Nothing Then litAvgHours.Text = "0"
        End If

        If litApprovedCount IsNot Nothing Then litApprovedCount.Text = sortedPermissions.Where(Function(x) x.Status = "Approved").Count().ToString()

        ' Date Calculation for Metrics
        Dim minDate = DateTime.Today
        Dim maxDate = DateTime.Today
        Dim hasFilterStart = Not String.IsNullOrEmpty(txtStartDateFilter.Text) AndAlso TryParseFilterDate(txtStartDateFilter.Text, minDate)
        Dim hasFilterEnd = Not String.IsNullOrEmpty(txtEndDateFilter.Text) AndAlso TryParseFilterDate(txtEndDateFilter.Text, maxDate)

        If sortedPermissions.Count > 0 Then
            If Not hasFilterStart Then
                minDate = sortedPermissions.Min(Function(x) x.PermissionDateRaw)
            End If
            If Not hasFilterEnd Then
                maxDate = sortedPermissions.Max(Function(x) x.PermissionDateRaw)
            End If
        End If

        Dim diffDays = (maxDate.Date - minDate.Date).Days + 1
        If diffDays < 0 Then diffDays = 0
        If litDateRange IsNot Nothing Then litDateRange.Text = diffDays.ToString() & " Days"
        If litDateRangeSub IsNot Nothing Then litDateRangeSub.Text = minDate.ToString("dd MMM") & " - " & maxDate.ToString("dd MMM yyyy")
    End Sub

    Private Sub LoadEmployeeFilter()
        If ddlEmployeesFilter Is Nothing Then Return

        Attendance.LoadDataFromFile()
        Attendance.InitializeData()

        ddlEmployeesFilter.Items.Clear()
        ddlEmployeesFilter.Items.Add(New ListItem("All Employees", "All"))

        For Each emp In Attendance.Employees.OrderBy(Function(e) e.Name)
            ddlEmployeesFilter.Items.Add(New ListItem(emp.Name, emp.Id))
        Next
    End Sub

    Private Function TryParseFilterDate(value As String, ByRef parsed As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(value) Then Return False

        Dim formats As String() = {"yyyy-MM-dd", "dd-MM-yyyy", "dd/MM/yyyy", "MM/dd/yyyy", "MMM dd, yyyy"}
        If DateTime.TryParseExact(value.Trim(), formats, CultureInfo.InvariantCulture, DateTimeStyles.None, parsed) Then
            parsed = parsed.Date
            Return True
        End If

        If DateTime.TryParse(value.Trim(), parsed) Then
            parsed = parsed.Date
            Return True
        End If

        Return False
    End Function

    Private Function ParseDateSafe(details As String, marker As String) As DateTime
        Try
            If String.IsNullOrEmpty(details) OrElse Not details.Contains(marker) Then Return DateTime.MinValue
            Dim startIdx = details.IndexOf(marker) + marker.Length
            Dim endIdx = details.IndexOf(",", startIdx)
            If endIdx = -1 Then endIdx = details.Length
            Dim dateStr = details.Substring(startIdx, endIdx - startIdx).Trim()
            Dim dt As DateTime
            Dim formats As String() = {"dd/MM/yyyy", "yyyy-MM-dd", "dd-MM-yyyy", "MM/dd/yyyy"}
            If DateTime.TryParseExact(dateStr, formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, dt) Then
                Return dt
            End If
            If DateTime.TryParse(dateStr, dt) Then
                Return dt
            End If
        Catch
        End Try
        Return DateTime.MinValue
    End Function

    Private Function ParseDateDisplaySafe(details As String, marker As String) As String
        Try
            If String.IsNullOrEmpty(details) OrElse Not details.Contains(marker) Then Return "-"
            Dim startIdx = details.IndexOf(marker) + marker.Length
            Dim endIdx = details.IndexOf(",", startIdx)
            if endIdx = -1 Then endIdx = details.Length
            Return details.Substring(startIdx, endIdx - startIdx).Trim()
        Catch
            Return "-"
        End Try
    End Function

    Private Function ParseHoursSafe(details As String) As String
        Try
            If String.IsNullOrEmpty(details) Then Return "-"
            Dim fromTime As String = "", toTime As String = ""
            if details.Contains("From: ") Then
                Dim startIdx = details.IndexOf("From: ") + 6
                Dim endIdx = details.IndexOf(",", startIdx)
                if endIdx = -1 Then endIdx = details.Length
                fromTime = details.Substring(startIdx, endIdx - startIdx).Trim()
            End If
            if details.Contains("To: ") Then
                Dim startIdx = details.IndexOf("To: ") + 4
                Dim endIdx = details.IndexOf(",", startIdx)
                if endIdx = -1 Then endIdx = details.Length
                toTime = details.Substring(startIdx, endIdx - startIdx).Trim()
            End If
            If Not String.IsNullOrEmpty(fromTime) AndAlso Not String.IsNullOrEmpty(toTime) Then
                Return fromTime & " to " & toTime
            End If
        Catch
        End Try
        Return "-"
    End Function

    Private Function ParseReasonSafe(details As String) As String
        Try
            If String.IsNullOrEmpty(details) OrElse Not details.Contains("Reason: ") Then Return "-"
            Dim startIdx = details.IndexOf("Reason: ") + 8
            Dim endIdx = details.IndexOf(",", startIdx)
            if endIdx = -1 Then endIdx = details.Length
            Return details.Substring(startIdx, endIdx - startIdx).Trim()
        Catch
            Return "-"
        End Try
    End Function

    Private Function ParseTypeSafe(details As String) As String
        Try
            If String.IsNullOrEmpty(details) OrElse Not details.Contains("Type: ") Then Return "-"
            Dim startIdx = details.IndexOf("Type: ") + 6
            Dim endIdx = details.IndexOf(",", startIdx)
            If endIdx = -1 Then endIdx = details.Length
            Return details.Substring(startIdx, endIdx - startIdx).Trim()
        Catch
            Return "-"
        End Try
    End Function

    Private Function GetInitials(name As String) As String
        If String.IsNullOrWhiteSpace(name) Then Return "U"
        Dim parts = name.Trim().Split(New Char() {" "c}, StringSplitOptions.RemoveEmptyEntries)
        If parts.Length >= 2 Then
            Return (parts(0)(0) & parts(parts.Length - 1)(0)).ToString().ToUpper()
        ElseIf parts.Length = 1 Then
            Return parts(0)(0).ToString().ToUpper()
        End If
        Return "U"
    End Function

    Protected Function FormatRequestedOn(reqOn As Object) As String
        Dim s As String = If(reqOn IsNot Nothing, reqOn.ToString(), "")
        If String.IsNullOrEmpty(s) OrElse s = "-" Then Return "-"
        Dim dt As DateTime
        If DateTime.TryParse(s, dt) Then
            Return dt.ToString("dd-MM-yyyy hh:mm tt")
        End If
        Return s
    End Function

    Protected Sub btnSaveEntry_Click(sender As Object, e As EventArgs) Handles btnSaveEntry.Click
        ' Logic for manual entry if needed
    End Sub

    Protected Sub BtnViewRow_Click(sender As Object, e As EventArgs)
        ' Logic for viewing details
    End Sub

    Protected Sub ddlPageSize_SelectedIndexChanged(sender As Object, e As EventArgs)
        PageIndex = 0
        PageSize = Convert.ToInt32(ddlPageSize.SelectedValue)
        BindPermissionRepeater()
    End Sub

    Protected Sub btnPrev_Click(sender As Object, e As EventArgs)
        If PageIndex > 0 Then
            PageIndex -= 1
            BindPermissionRepeater()
        End If
    End Sub

    Protected Sub btnNext_Click(sender As Object, e As EventArgs)
        PageIndex += 1
        BindPermissionRepeater()
    End Sub
End Class

