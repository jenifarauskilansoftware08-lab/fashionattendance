Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Globalization
Partial Public Class empHalfDayLedger
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            ' No default date as per user request
            txtStartDateFilter.Text = ""
            txtEndDateFilter.Text = ""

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
            TryParseFilterDate(txtStartDateFilter.Text, startDate)
        End If
        If Not String.IsNullOrEmpty(txtEndDateFilter.Text) Then
            TryParseFilterDate(txtEndDateFilter.Text, endDate)
            endDate = endDate.Date.AddDays(1).AddTicks(-1)
        End If

        Dim searchText = txtSearch.Text.Trim().ToLower()

        ' Filter logic: Only show "Standard Half Day" records. 
        ' Exclude short permissions (e.g. "09:30 AM to 10:30 AM") which should go to Permission Ledger.
        Dim allRecs = Attendance.AttendanceData
        Dim totalLoaded = allRecs.Count

        Dim query = allRecs.Where(Function(a)
                                      If a.Status Is Nothing Then Return False
                                      Dim s = a.Status.ToLower().Replace(" ", "")
                                      Return (s = "halfday" OrElse s = "half-day") AndAlso
                                             (String.IsNullOrEmpty(a.PermissionHours) OrElse
                                              a.PermissionHours.ToLower().Contains("standard") OrElse
                                              a.PermissionHours = "4")
                                  End Function).ToList()

        Dim matchedStatusCount = query.Count

        ' Apply Date Filters
        query = query.Where(Function(a) a.AttendanceDate.Date >= startDate.Date AndAlso a.AttendanceDate.Date <= endDate.Date).ToList()
        Dim dateFilteredCount = query.Count

        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        Dim isAdmin As Boolean = Session("AdminId") IsNot Nothing

        If Not String.IsNullOrEmpty(userId) AndAlso Not isAdmin Then
            query = query.Where(Function(a) a.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase)).ToList()
        End If

        Dim finalCount = query.Count
        litDebug.Text = "" ' Removed debug as per user request

        Dim ledgerList As New List(Of Object)()
        Dim totalHalfDays As Integer = 0
        Dim paidHalfDays As Integer = 0
        Dim totalDeductionAmount As Decimal = 0

        For Each record In query
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(record.EmployeeId, StringComparison.OrdinalIgnoreCase))
            Dim empName = If(emp IsNot Nothing, emp.Name, record.EmployeeId)

            ' Apply Employee Filter
            If selectedEmp <> "All" AndAlso Not String.Equals(empName, selectedEmp, StringComparison.OrdinalIgnoreCase) Then
                Continue For
            End If

            ' Apply Search Filter
            If Not String.IsNullOrEmpty(searchText) Then
                If Not (empName.ToLower().Contains(searchText) OrElse record.EmployeeId.ToLower().Contains(searchText)) Then
                    Continue For
                End If
            End If

            totalHalfDays += 1

            ' Determine if it's a deduction
            ' Default: Half day is a deduction unless it was approved as a "Paid Half Day" (e.g. PermissionIsDeduction = False)
            Dim isDeduction As Boolean = True
            If record.PermissionIsDeduction = False AndAlso Not String.IsNullOrEmpty(record.ApprovedBy) Then
                isDeduction = False
                paidHalfDays += 1
            End If

            Dim deductionAmount As Decimal = 0
            If isDeduction AndAlso emp IsNot Nothing Then
                ' Half day deduction = 0.5 * (BaseSalary / 30)
                Dim perDay = emp.BaseSalary / 30
                deductionAmount = (perDay / 2)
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
                .Status = If(String.IsNullOrEmpty(record.ApprovedBy) OrElse record.ApprovedBy = "-", "Pending", If(record.Status.ToLower().Contains("rejected"), "Rejected", "Approved")),
                .ApprovedBy = If(String.IsNullOrEmpty(record.ApprovedBy), "-", record.ApprovedBy),
                .ApprovedAt = If(String.IsNullOrEmpty(record.ApprovedAt), "-", record.ApprovedAt),
                .RequestNo = If(String.IsNullOrEmpty(record.RequestNo), "-", record.RequestNo)
            })
        Next

        ' Sort by date descending
        Dim sortedList = ledgerList.OrderByDescending(Function(x) DateTime.ParseExact(x.HalfDayDate, "dd-MM-yyyy", Nothing)).ToList()

        rptHalfDayLedger.DataSource = sortedList
        rptHalfDayLedger.DataBind()

        ' Update Stats
        litTotalHalfDays.Text = totalHalfDays.ToString()
        litPaidHalfDays.Text = paidHalfDays.ToString()
        litTotalDeductions.Text = totalDeductionAmount.ToString("N2")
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

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindLedger()
    End Sub

    Protected Sub btnClearFilters_Click(sender As Object, e As EventArgs)
        Dim today = DateTime.Now
        txtStartDateFilter.Text = New DateTime(today.Year, today.Month, 1).ToString("yyyy-MM-dd")
        txtEndDateFilter.Text = today.ToString("yyyy-MM-dd")
        ddlEmployeesFilter.SelectedValue = "All"
        txtSearch.Text = ""
        BindLedger()
    End Sub

    Protected Sub btnRefresh_Click(sender As Object, e As EventArgs)
        BindLedger()
    End Sub

    Protected Sub btnExport_Click(sender As Object, e As EventArgs)
        ' Placeholder for export functionality
    End Sub

    Public Function GetAvatarColor(index As Integer) As String
        Dim colors = {"#0284c7", "#0ea5e9", "#38bdf8", "#0369a1", "#075985"}
        Return colors(index Mod colors.Length)
    End Function
End Class

