Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports AttendanceHRSoftware

Partial Public Class DeductionLedger
    Inherits System.Web.UI.Page

    Public Class DeductionEntry
        Public Property RequestNo As String
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property EmployeeRole As String
        Public Property [Date] As String
        Public Property Type As String
        Public Property Description As String
        Public Property Amount As Decimal
        Public Property SortDate As DateTime
    End Class

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            Attendance.InitializeData()
            empAttendance.InitializeData()
            LoadFilters()
            BindLedger()
        End If
    End Sub

    Private Function FindControlRecursive(ByVal root As Control, ByVal id As String) As Control
        If root Is Nothing Then Return Nothing
        If root.ID = id Then Return root
        For Each child As Control In root.Controls
            Dim found = FindControlRecursive(child, id)
            If found IsNot Nothing Then Return found
        Next
        Return Nothing
    End Function

    Private Sub LoadFilters()
        Dim ddlFilterEmployees = TryCast(FindControlRecursive(Me, "ddlFilterEmployees"), DropDownList)
        Dim ddlFilterMonth = TryCast(FindControlRecursive(Me, "ddlFilterMonth"), DropDownList)

        ' ── Employees ──
        Dim empList = EmployeeHelper.Load(True)
        If ddlFilterEmployees IsNot Nothing Then
            ddlFilterEmployees.DataSource = empList
            ddlFilterEmployees.DataTextField = "Name"
            ddlFilterEmployees.DataValueField = "Id"
            ddlFilterEmployees.DataBind()
            ddlFilterEmployees.Items.Insert(0, New ListItem("All Employees", ""))
        End If

        ' ── Month (last 6 months + All Periods) ──
        If ddlFilterMonth IsNot Nothing Then
            Dim months As New List(Of ListItem)()
            Dim current As DateTime = New DateTime(DateTime.Today.Year, DateTime.Today.Month, 1)
            For i As Integer = 0 To 5
                Dim m = current.AddMonths(-i)
                months.Add(New ListItem(m.ToString("MMMM yyyy"), m.ToString("MM-yyyy")))
            Next
            ddlFilterMonth.DataSource = months
            ddlFilterMonth.DataBind()
            ddlFilterMonth.Items.Insert(0, New ListItem("All Periods", ""))
            ddlFilterMonth.SelectedValue = ""
        End If
    End Sub

    Private Sub BindLedger()
        Dim entries As New List(Of DeductionEntry)()

        Dim ddlFilterEmployees = TryCast(FindControlRecursive(Me, "ddlFilterEmployees"), DropDownList)
        Dim ddlFilterType = TryCast(FindControlRecursive(Me, "ddlFilterType"), DropDownList)
        Dim ddlFilterMonth = TryCast(FindControlRecursive(Me, "ddlFilterMonth"), DropDownList)
        Dim litTotalRecords = TryCast(FindControlRecursive(Me, "litTotalRecords"), Literal)
        Dim litTotalDeduction = TryCast(FindControlRecursive(Me, "litTotalDeduction"), Literal)
        Dim rptDeductions = TryCast(FindControlRecursive(Me, "rptDeductions"), Repeater)

        Dim isAllPeriods As Boolean = (ddlFilterMonth IsNot Nothing AndAlso ddlFilterMonth.SelectedValue = "")
        Dim targetMonth As Integer = DateTime.Today.Month
        Dim targetYear As Integer = DateTime.Today.Year
        If Not isAllPeriods AndAlso ddlFilterMonth IsNot Nothing AndAlso Not String.IsNullOrEmpty(ddlFilterMonth.SelectedValue) Then
            Dim monthParts = ddlFilterMonth.SelectedValue.Split("-"c)
            If monthParts.Length = 2 Then
                Integer.TryParse(monthParts(0), targetMonth)
                Integer.TryParse(monthParts(1), targetYear)
            End If
        End If

        Dim monthStart As New DateTime(targetYear, targetMonth, 1)
        Dim monthEnd As New DateTime(targetYear, targetMonth, DateTime.DaysInMonth(targetYear, targetMonth))

        ' ── Ensure data is loaded ──
        Attendance.InitializeData()
        empAttendance.InitializeData()

        ' ── Employee filter ──
        Dim selectedEmpId = ""
        If ddlFilterEmployees IsNot Nothing Then selectedEmpId = ddlFilterEmployees.SelectedValue

        Dim allEmployees = EmployeeHelper.Load(True)
        Dim employees = If(String.IsNullOrEmpty(selectedEmpId),
                           allEmployees,
                           allEmployees.Where(Function(e) e.Id = selectedEmpId).ToList())

        ' ── Selected type filter ──
        Dim selectedType = ""
        If ddlFilterType IsNot Nothing Then selectedType = ddlFilterType.SelectedValue

        For Each emp In employees
            Dim empRecords = If(isAllPeriods,
                                Attendance.AttendanceData.Where(Function(a) a.EmployeeId.Equals(emp.Id, StringComparison.OrdinalIgnoreCase)).ToList(),
                                Attendance.AttendanceData.Where(Function(a) a.EmployeeId.Equals(emp.Id, StringComparison.OrdinalIgnoreCase) AndAlso a.AttendanceDate.Year = targetYear AndAlso a.AttendanceDate.Month = targetMonth).ToList())

            Dim baseSalary As Decimal = If(emp.BaseSalary > 0, emp.BaseSalary, 20000D)

            ' ══════════════════════════════════════════════════
            ' 1. LATE ARRIVAL deductions (Approved requests)
            ' ══════════════════════════════════════════════════
            If String.IsNullOrEmpty(selectedType) OrElse selectedType = "Late" Then
                Try
                    Dim approvedLate = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso _
                        r.RequestType.Equals("Late Arrival", StringComparison.OrdinalIgnoreCase) AndAlso
                        r.Status.Equals("Approved", StringComparison.OrdinalIgnoreCase) AndAlso
                        r.EmployeeId.Equals(emp.Id, StringComparison.OrdinalIgnoreCase)).ToList()

                    For Each req In approvedLate
                        Dim lateDateStr As String = ""
                        Dim actualInTime As String = "-"
                        If Not String.IsNullOrEmpty(req.Details) Then
                            Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                            For Each part In parts
                                If part.StartsWith("Late Date: ") Then lateDateStr = part.Replace("Late Date: ", "").Trim()
                                If part.StartsWith("Arrival Time: ") Then actualInTime = part.Replace("Arrival Time: ", "").Trim()
                            Next
                        End If

                        Dim lateDate As DateTime = DateTime.Today
                        Dim formats() As String = {"dd/MM/yyyy", "yyyy-MM-dd", "dd-MM-yyyy"}
                        If Not String.IsNullOrEmpty(lateDateStr) Then
                            DateTime.TryParseExact(lateDateStr, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, lateDate)
                        Else
                            DateTime.TryParse(req.RequestDateTime, lateDate)
                        End If

                        If isAllPeriods OrElse (lateDate.Year = targetYear AndAlso lateDate.Month = targetMonth) Then
                            Dim shiftH As Integer = 9 : Dim shiftM As Integer = 30
                            If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.Shift) Then
                                Dim shiftText = emp.Shift.ToLower()
                                If shiftText.Contains("10") AndAlso shiftText.Contains("7") Then
                                    shiftH = 10 : shiftM = 0
                                End If
                            End If

                            Dim lateMins As Integer = 0
                            Dim deductionAmt As Decimal = 0

                            If actualInTime <> "-" Then
                                Dim actualTime As DateTime
                                If DateTime.TryParse(actualInTime, actualTime) Then
                                    Dim shiftStart As New DateTime(actualTime.Year, actualTime.Month, actualTime.Day, shiftH, shiftM, 0)
                                    If actualTime > shiftStart Then
                                        lateMins = CInt((actualTime - shiftStart).TotalMinutes)
                                        Dim minRate As Decimal = (baseSalary / 30D) / 8D / 60D
                                        If emp IsNot Nothing AndAlso emp.BaseSalary > 0 Then
                                            Dim perDay As Decimal = emp.BaseSalary / 30D
                                            Dim perHour As Decimal = perDay / 8D
                                            minRate = perHour / 60D
                                        ElseIf emp IsNot Nothing AndAlso emp.PerHour > 0 Then
                                            minRate = emp.PerHour / 60D
                                        End If
                                        deductionAmt = Math.Round(CDec(Math.Max(0, lateMins) * minRate), 2)
                                    End If
                                End If
                            End If

                            If deductionAmt > 0 Then
                                entries.Add(New DeductionEntry With {
                                    .RequestNo = req.RequestNo,
                                    .EmployeeId = emp.Id,
                                    .EmployeeName = emp.Name,
                                    .EmployeeRole = emp.Designation,
                                    .Date = lateDate.ToString("dd MMM yyyy"),
                                    .Type = "Late Arrival",
                                    .Description = $"Late arrival at {actualInTime} (shift {shiftH}:{shiftM:D2}). Late by {lateMins} mins.",
                                    .Amount = deductionAmt,
                                    .SortDate = lateDate
                                })
                            End If
                        End If
                    Next
                Catch ex As Exception
                End Try
            End If

            ' ══════════════════════════════════════════════════
            ' 2. PERMISSION (Half-Day) deductions
            ' ══════════════════════════════════════════════════
            If String.IsNullOrEmpty(selectedType) OrElse selectedType = "Permission" Then
                Try
                    Dim doj As DateTime
                    Dim isCLEligible As Boolean = False
                    Dim dojFormats As String() = {"dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy"}
                    If Not String.IsNullOrEmpty(emp.JoinedDate) AndAlso
                       (DateTime.TryParseExact(emp.JoinedDate, dojFormats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, doj) OrElse
                        DateTime.TryParse(emp.JoinedDate, doj)) Then
                        Dim totalMonths = ((monthStart.Year - doj.Year) * 12) + monthStart.Month - doj.Month
                        If totalMonths >= 6 Then isCLEligible = True
                    End If

                    Dim clUsageTracker As New Dictionary(Of String, Double)()

                    For Each rec In empRecords.Where(Function(a) a.Status.ToLower() = "halfday").OrderBy(Function(a) a.AttendanceDate)
                        Dim calcDur As Double = 0
                        Dim displayHours As String = rec.PermissionHours

                        If Not String.IsNullOrEmpty(displayHours) AndAlso displayHours.Contains(" to ") Then
                            Dim timeParts = displayHours.Split(New String() {" to "}, StringSplitOptions.None)
                            If timeParts.Length = 2 Then
                                Dim t1, t2 As DateTime
                                If DateTime.TryParse(timeParts(0), t1) AndAlso DateTime.TryParse(timeParts(1), t2) Then
                                    Dim dur = (t2 - t1).TotalHours
                                    If dur < 0 Then dur += 24
                                    calcDur = dur
                                End If
                            End If
                        End If

                        If calcDur = 0 Then
                            If Not String.IsNullOrEmpty(displayHours) Then
                                Double.TryParse(displayHours.Replace(" Hours", "").Trim(), calcDur)
                            End If
                            If calcDur = 0 Then
                                Dim dtIn, dtOut As DateTime
                                If DateTime.TryParse(rec.InTime, dtIn) AndAlso DateTime.TryParse(rec.OutTime, dtOut) Then
                                    calcDur = (dtOut.TimeOfDay - dtIn.TimeOfDay).TotalHours
                                End If
                            End If
                            If calcDur = 0 AndAlso Not String.IsNullOrEmpty(rec.HalfDayReason) Then
                                calcDur = 4.0
                            End If
                        End If

                        Dim deductionHours As Double = calcDur
                        Dim freeNote As String = ""
                        If isCLEligible Then
                            Dim monthKey = rec.EmployeeId & rec.AttendanceDate.ToString("yyyyMM")
                            If Not clUsageTracker.ContainsKey(monthKey) Then
                                Dim freeApplied = Math.Min(calcDur, 1.5)
                                deductionHours = calcDur - freeApplied
                                clUsageTracker(monthKey) = 1.0
                                If freeApplied > 0 Then freeNote = $" (1.5 hrs CL applied)"
                            End If
                        End If

                        If deductionHours > 0 Then
                            Dim permHourlyRate As Decimal = (baseSalary / 30D) / 8D
                            Dim amount = Math.Round(CDec(deductionHours) * permHourlyRate, 2)
                            Dim permDesc = $"Permission/Half-Day: {Math.Round(deductionHours, 2)} hrs deducted{freeNote}"
                            If Not String.IsNullOrEmpty(displayHours) Then permDesc &= $" ({displayHours})"

                            entries.Add(New DeductionEntry With {
                                .RequestNo = If(String.IsNullOrEmpty(rec.RequestNo), "PERM-" & rec.AttendanceDate.ToString("ddMMyy"), rec.RequestNo),
                                .EmployeeId = emp.Id,
                                .EmployeeName = emp.Name,
                                .EmployeeRole = emp.Designation,
                                .Date = rec.AttendanceDate.ToString("dd MMM yyyy"),
                                .Type = "Permission",
                                .Description = permDesc,
                                .Amount = amount,
                                .SortDate = rec.AttendanceDate
                            })
                        End If
                    Next
                Catch ex As Exception
                End Try
            End If

            ' ══════════════════════════════════════════════════
            ' 3. ADVANCE deductions
            ' ══════════════════════════════════════════════════
            If String.IsNullOrEmpty(selectedType) OrElse selectedType = "Advance" Then
                Try
                    Dim approvedAdvances = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso _
                        r.RequestType.Equals("Advance Request", StringComparison.OrdinalIgnoreCase) AndAlso
                        r.Status.Equals("Approved", StringComparison.OrdinalIgnoreCase) AndAlso
                        r.EmployeeId.Equals(emp.Id, StringComparison.OrdinalIgnoreCase)).ToList()

                    For Each req In approvedAdvances
                        Dim reqDate As DateTime
                        DateTime.TryParse(req.RequestDateTime, reqDate)

                        If isAllPeriods OrElse (reqDate.Year = targetYear AndAlso reqDate.Month = targetMonth) Then
                            Dim amountStr As String = "-"
                            Dim reasonStr As String = "-"
                            If Not String.IsNullOrEmpty(req.Details) Then
                                Try
                                    Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                                    For Each part In parts
                                        Dim trimmedPart = part.Trim()
                                        If trimmedPart.StartsWith("Amount: ") Then 
                                            amountStr = trimmedPart.Replace("Amount: ", "").Trim()
                                            If amountStr.StartsWith("?") Then amountStr = amountStr.Substring(1)
                                            If amountStr.StartsWith("₹") Then amountStr = amountStr.Substring(1)
                                        End If
                                        If trimmedPart.StartsWith("Reason: ") Then reasonStr = trimmedPart.Replace("Reason: ", "").Trim()
                                    Next
                                Catch
                                    reasonStr = req.Details
                                End Try
                            End If

                            Dim amtVal As Decimal = 0
                            If Decimal.TryParse(amountStr.Replace(",", "").Trim(), amtVal) AndAlso amtVal > 0 Then
                                entries.Add(New DeductionEntry With {
                                    .RequestNo = req.RequestNo,
                                    .EmployeeId = emp.Id,
                                    .EmployeeName = emp.Name,
                                    .EmployeeRole = emp.Designation,
                                    .Date = reqDate.ToString("dd MMM yyyy"),
                                    .Type = "Advance",
                                    .Description = $"Salary Advance: {reasonStr}",
                                    .Amount = amtVal,
                                    .SortDate = reqDate
                                })
                            End If
                        End If
                    Next

                    Dim ov = PayrollOverrideHelper.GetForEmployee(emp.Id, targetYear, targetMonth)
                    Dim advanceOverride As Decimal = If(ov IsNot Nothing, ov.AdvanceOverride, 0)
                    If Not isAllPeriods AndAlso advanceOverride > 0 Then
                        entries.Add(New DeductionEntry With {
                            .RequestNo = "ADV-" & targetMonth & "-" & emp.Id.Substring(Math.Max(0, emp.Id.Length - 4)),
                            .EmployeeId = emp.Id,
                            .EmployeeName = emp.Name,
                            .EmployeeRole = emp.Designation,
                            .Date = monthEnd.ToString("dd MMM yyyy"),
                            .Type = "Advance",
                            .Description = "Salary Advance Repayment Override",
                            .Amount = advanceOverride,
                            .SortDate = monthEnd
                        })
                    End If
                Catch ex As Exception
                End Try
            End If

        Next ' end For Each emp

        ' ── Sort & Bind ──
        Dim finalData = entries.OrderByDescending(Function(e) e.SortDate).ThenBy(Function(e) e.EmployeeName).ToList()

        If litTotalRecords IsNot Nothing Then litTotalRecords.Text = finalData.Count.ToString()
        If litTotalDeduction IsNot Nothing Then litTotalDeduction.Text = "&#8377;" & finalData.Sum(Function(e) e.Amount).ToString("N2")

        If rptDeductions IsNot Nothing Then
            rptDeductions.DataSource = finalData
            rptDeductions.DataBind()
        End If
    End Sub

    Protected Sub Filter_Changed(ByVal sender As Object, ByVal e As EventArgs)
        BindLedger()
    End Sub
End Class
