Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls

Partial Public Class HalfDayLedger
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            ' Set default date range to current month
            Dim today = DateTime.Now
            txtStartDateFilter.Text = New DateTime(today.Year, today.Month, 1).ToString("yyyy-MM-dd")
            txtEndDateFilter.Text = today.ToString("yyyy-MM-dd")

            LoadEmployees()
            BindLedger()
        End If
    End Sub

    Private Sub LoadEmployees()
        Attendance.LoadDataFromFile()
        ddlEmployeesFilter.Items.Clear()
        ddlEmployeesFilter.Items.Add(New ListItem("All Employees", "All"))

        Dim emps = Attendance.Employees.OrderBy(Function(e) e.Name).ToList()
        For Each emp In emps
            ddlEmployeesFilter.Items.Add(New ListItem(emp.Name, emp.Name))
        Next
    End Sub

    Private Sub BindLedger()
        Attendance.LoadDataFromFile()
        If Attendance.AttendanceData Is Nothing Then Return

        Dim selectedEmp = ddlEmployeesFilter.SelectedValue
        Dim startDate As DateTime = DateTime.MinValue
        Dim endDate As DateTime = DateTime.MaxValue

        If Not String.IsNullOrEmpty(txtStartDateFilter.Text) Then
            DateTime.TryParse(txtStartDateFilter.Text, startDate)
        End If
        If Not String.IsNullOrEmpty(txtEndDateFilter.Text) Then
            DateTime.TryParse(txtEndDateFilter.Text, endDate)
            endDate = endDate.Date.AddDays(1).AddTicks(-1)
        End If

        Dim searchText = If(txtSearch IsNot Nothing AndAlso txtSearch.Text IsNot Nothing, txtSearch.Text, "").Trim().ToLower()

        ' Filter logic: Only show "Standard Half Day" records that are APPROVED.
        ' Exclude short permissions (e.g. "09:30 AM to 10:30 AM") which should go to Permission Ledger.
        ' Ensure fresh data is loaded
        Attendance.LoadDataFromFile()
        Attendance.LoadEmployeesFromDb()
        empAttendance.InitializeData()

        Dim pendingOrRejectedReqNos = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "Half Day" AndAlso (r.Status = "Pending" OrElse r.Status = "Rejected")).Select(Function(r) r.RequestNo).ToHashSet()

        Dim query = Attendance.AttendanceData.Where(Function(a) a.Status.ToLower() = "halfday" AndAlso
                                                                Not pendingOrRejectedReqNos.Contains(a.RequestNo) AndAlso
                                                                Not String.IsNullOrEmpty(a.ApprovedBy) AndAlso a.ApprovedBy <> "-" AndAlso a.ApprovedBy <> "Rejected").AsQueryable()

        ' Apply Date Filters
        query = query.Where(Function(a) a.AttendanceDate >= startDate AndAlso a.AttendanceDate <= endDate)

        Dim ledgerList As New List(Of Object)()
        Dim totalHalfDays As Integer = 0
        Dim paidHalfDays As Integer = 0
        Dim totalDeductionAmount As Decimal = 0

        For Each record In query
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(record.EmployeeId, StringComparison.OrdinalIgnoreCase))
            Dim empName = If(emp IsNot Nothing, emp.Name, record.EmployeeId)

            ' Apply Employee Filter
            If selectedEmp <> "All" AndAlso Not String.IsNullOrEmpty(selectedEmp) AndAlso Not String.Equals(empName, selectedEmp, StringComparison.OrdinalIgnoreCase) Then
                Continue For
            End If

            ' Apply Search Filter
            If Not String.IsNullOrEmpty(searchText) Then
                If Not (empName.ToLower().Contains(searchText) OrElse record.EmployeeId.ToLower().Contains(searchText) OrElse (record.RequestNo IsNot Nothing AndAlso record.RequestNo.ToLower().Contains(searchText))) Then
                    Continue For
                End If
            End If

            totalHalfDays += 1
            
            ' Determine if it's a deduction based on whether employee already took Casual Leave (CL) or an earlier Half Day in that month
            Dim recDate = record.AttendanceDate
            Dim hasEarlierLeave = Attendance.AttendanceData.Any(Function(r) r.EmployeeId = record.EmployeeId AndAlso
                                                                            r.AttendanceDate.Year = recDate.Year AndAlso
                                                                            r.AttendanceDate.Month = recDate.Month AndAlso
                                                                            r.AttendanceDate.Date < recDate.Date AndAlso
                                                                            (r.Status.ToLower() = "leave" OrElse r.Status.ToLower() = "halfday"))

            Dim isProbation As Boolean = False
            If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.JoinedDate) Then
                Dim doj As DateTime
                Dim dateFormats As String() = {"dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy"}
                If DateTime.TryParseExact(emp.JoinedDate, dateFormats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, doj) OrElse DateTime.TryParse(emp.JoinedDate, doj) Then
                    Dim targetMonthDate As New DateTime(recDate.Year, recDate.Month, 1)
                    Dim totalMonths = ((targetMonthDate.Year - doj.Year) * 12) + targetMonthDate.Month - doj.Month
                    Dim probationCutoff = If(emp.ProbationMonths > 0, emp.ProbationMonths, 6)
                    If totalMonths < probationCutoff Then
                        isProbation = True
                    End If
                End If
            End If

            Dim isDeduction As Boolean = (hasEarlierLeave OrElse isProbation)
            If Not isDeduction Then
                paidHalfDays += 1
            End If

            Dim deductionAmount As Decimal = 0
            If isDeduction AndAlso emp IsNot Nothing Then
                ' Half day deduction = 0.5 * (BaseSalary / 30)
                Dim perDay = If(emp.BaseSalary > 0, emp.BaseSalary / 30D, If(emp.PerDay > 0, emp.PerDay, 666.67D))
                deductionAmount = (perDay / 2D)
                totalDeductionAmount += deductionAmount
            End If

            ledgerList.Add(New With {
                .EmployeeId = record.EmployeeId,
                .EmployeeName = empName,
                .Initials = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.Initials), empName.Substring(0, 1).ToUpper(), emp.Initials), "E"),
                .HalfDayDate = record.AttendanceDate.ToString("dd-MM-yyyy"),
                .Reason = If(Not String.IsNullOrEmpty(record.HalfDayReason), record.HalfDayReason, If(Not String.IsNullOrEmpty(record.PermissionReason), record.PermissionReason, "Half Day")),
                .Timing = If(Not String.IsNullOrEmpty(record.PermissionHours), record.PermissionHours, "Standard Half Day"),
                .IsDeduction = isDeduction,
                .DeductionAmount = deductionAmount,
                .ApprovedBy = If(String.IsNullOrEmpty(record.ApprovedBy) OrElse record.ApprovedBy = "-", "Admin", record.ApprovedBy),
                .ApprovedAt = If(String.IsNullOrEmpty(record.ApprovedAt) OrElse record.ApprovedAt = "-", record.AttendanceDate.ToString("dd-MM-yyyy HH:mm"), record.ApprovedAt),
                .RequestNo = If(String.IsNullOrEmpty(record.RequestNo), "-", record.RequestNo)
            })
        Next

        ' Sort by date descending
        Dim sortedList = ledgerList.OrderByDescending(Function(x) DateTime.ParseExact(x.HalfDayDate, "dd-MM-yyyy", Nothing)).ToList()

        rptHalfDayLedger.DataSource = sortedList
        rptHalfDayLedger.DataBind()

        ' Update Stats
        litTotalHalfDays.Text = totalHalfDays.ToString()
        If litShowingRecords IsNot Nothing Then litShowingRecords.Text = String.Format("Showing {0} of {0} records", totalHalfDays)
        litPaidHalfDays.Text = paidHalfDays.ToString()
        litTotalDeductions.Text = totalDeductionAmount.ToString("N2")
        UpdateDateRangeMetric(startDate, endDate)
        Dim deductionCount As Integer = Math.Max(0, totalHalfDays - paidHalfDays)
        litAvgDeduction.Text = If(deductionCount > 0, (totalDeductionAmount / deductionCount).ToString("N2"), "0.00")
    End Sub

    Private Sub UpdateDateRangeMetric(startDate As DateTime, endDate As DateTime)
        If litDateRange Is Nothing OrElse litDateRangeSub Is Nothing Then Return

        If startDate = DateTime.MinValue OrElse endDate = DateTime.MaxValue Then
            litDateRange.Text = "All Time"
            litDateRangeSub.Text = "Showing all records"
            Return
        End If

        Dim endDay = endDate.Date
        Dim days = Math.Max(1, CInt((endDay - startDate.Date).TotalDays) + 1)
        litDateRange.Text = days.ToString() & " Days"
        litDateRangeSub.Text = startDate.ToString("dd MMM") & " - " & endDay.ToString("dd MMM yyyy")
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindLedger()
    End Sub

    Protected Sub btnClearFilters_Click(sender As Object, e As EventArgs)
        Dim today = DateTime.Now
        txtStartDateFilter.Text = New DateTime(today.Year, today.Month, 1).ToString("yyyy-MM-dd")
        txtEndDateFilter.Text = today.ToString("yyyy-MM-dd")
        ddlEmployeesFilter.SelectedValue = "All"
        If txtSearch IsNot Nothing Then txtSearch.Text = ""
        BindLedger()
    End Sub

    Protected Sub btnRefresh_Click(sender As Object, e As EventArgs)
        BindLedger()
    End Sub

    Protected Sub btnExport_Click(sender As Object, e As EventArgs)
        ' Placeholder for export functionality
    End Sub

    Protected Sub BtnViewRow_Click(sender As Object, e As EventArgs)
        Dim btn As Button = CType(sender, Button)
        Dim args As String() = btn.CommandArgument.Split(";"c)
        If args.Length = 2 Then
            Dim empId As String = args(0)
            Dim dateStr As String = args(1)

            Attendance.LoadDataFromFile()
            If Attendance.AttendanceData IsNot Nothing Then
                Dim record = Attendance.AttendanceData.FirstOrDefault(Function(a) a.EmployeeId = empId AndAlso a.AttendanceDate.ToString("dd-MM-yyyy") = dateStr AndAlso a.Status.ToLower() = "halfday")

                If record IsNot Nothing Then
                    Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em.Id = record.EmployeeId)
                    Dim empName = If(emp IsNot Nothing, emp.Name, record.EmployeeId)
                    Dim initials = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.Initials), empName.Substring(0, 1).ToUpper(), emp.Initials), "E")

                    litModalAvatar.Text = initials
                    lblModalEmpName.Text = empName
                    lblModalEmpId.Text = record.EmployeeId
                    lblModalReqNo.Text = If(String.IsNullOrEmpty(record.RequestNo), "-", record.RequestNo)
                    lblModalDate.Text = record.AttendanceDate.ToString("dd-MM-yyyy")
                    lblModalTiming.Text = If(Not String.IsNullOrEmpty(record.PermissionHours), record.PermissionHours, "Standard Half Day")

                    ' Determine if deduction
                    Dim recDate = record.AttendanceDate
                    Dim hasEarlierLeave = Attendance.AttendanceData.Any(Function(r) r.EmployeeId = record.EmployeeId AndAlso
                                                                                    r.AttendanceDate.Year = recDate.Year AndAlso
                                                                                    r.AttendanceDate.Month = recDate.Month AndAlso
                                                                                    r.AttendanceDate.Date < recDate.Date AndAlso
                                                                                    (r.Status.ToLower() = "leave" OrElse r.Status.ToLower() = "halfday"))

                    Dim isProbation As Boolean = False
                    If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.JoinedDate) Then
                        Dim doj As DateTime
                        Dim dateFormats As String() = {"dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy"}
                        If DateTime.TryParseExact(emp.JoinedDate, dateFormats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, doj) OrElse DateTime.TryParse(emp.JoinedDate, doj) Then
                            Dim targetMonthDate As New DateTime(recDate.Year, recDate.Month, 1)
                            Dim totalMonths = ((targetMonthDate.Year - doj.Year) * 12) + targetMonthDate.Month - doj.Month
                            Dim probationCutoff = If(emp.ProbationMonths > 0, emp.ProbationMonths, 6)
                            If totalMonths < probationCutoff Then
                                isProbation = True
                            End If
                        End If
                    End If

                    Dim isDeduction As Boolean = (hasEarlierLeave OrElse isProbation)
                    Dim deductionAmount As Decimal = 0
                    If isDeduction AndAlso emp IsNot Nothing Then
                        Dim perDay = If(emp.BaseSalary > 0, emp.BaseSalary / 30D, If(emp.PerDay > 0, emp.PerDay, 666.67D))
                        deductionAmount = (perDay / 2D)
                    End If

                    lblModalDedStatus.Text = If(isDeduction, "Deduction (-0.5 Day Salary)", "Paid Half Day")
                    lblModalDeduction.Text = "Rs. " & deductionAmount.ToString("N2")
                    lblModalApprovedBy.Text = If(String.IsNullOrEmpty(record.ApprovedBy) OrElse record.ApprovedBy = "-", "Admin", record.ApprovedBy) & " on " & If(String.IsNullOrEmpty(record.ApprovedAt) OrElse record.ApprovedAt = "-", record.AttendanceDate.ToString("dd-MM-yyyy HH:mm"), record.ApprovedAt)
                    lblModalReason.Text = If(Not String.IsNullOrEmpty(record.HalfDayReason), record.HalfDayReason, If(Not String.IsNullOrEmpty(record.PermissionReason), record.PermissionReason, "Half Day"))

                    viewModalOverlay.Style("display") = "flex"
                End If
            End If
        End If
    End Sub

    Public Function GetAvatarColor(index As Integer) As String
        Dim colors = {"#0284c7", "#0ea5e9", "#38bdf8", "#0369a1", "#075985"}
        Return colors(index Mod colors.Length)
    End Function
End Class

