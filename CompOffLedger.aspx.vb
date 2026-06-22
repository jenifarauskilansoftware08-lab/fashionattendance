Imports System
Imports System.Collections.Generic
Imports System.Globalization
Imports System.Linq
Imports System.Web.UI.WebControls

Partial Public Class CompOffLedger
    Inherits System.Web.UI.Page

    Protected WithEvents ddlEmployeesFilter As DropDownList
    Protected WithEvents txtStartDateFilter As TextBox
    Protected WithEvents txtEndDateFilter As TextBox
    Protected WithEvents txtSearch As TextBox
    Protected WithEvents ddlPageSize As DropDownList
    Protected WithEvents rptCompOffLedger As Repeater
    Protected WithEvents pnlEmpty As Panel
    Protected WithEvents pnlPager As Panel
    Protected WithEvents lblPageIndex As Label
    Protected WithEvents lblPageCount As Label
    Protected WithEvents btnPrev As Button
    Protected WithEvents btnNext As Button
    Protected WithEvents lblShowingRecords As Label
    Protected WithEvents litTotalRecords As Literal
    Protected WithEvents litDateRange As Literal
    Protected WithEvents litDateRangeSub As Literal
    Protected WithEvents litApprovedCount As Literal
    Protected WithEvents litPendingCount As Literal
    Protected WithEvents litRejectedCount As Literal

    Private Class CompOffLedgerRecord
        Public Property RequestNo As String
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property Branch As String
        Public Property Initials As String
        Public Property CompOffDate As String
        Public Property WorkedDays As String
        Public Property Reason As String
        Public Property RequestedOn As String
        Public Property ApprovedByInfo As String
        Public Property Status As String
        Public Property SortDate As DateTime
    End Class

    Private Property PageIndex As Integer
        Get
            Return If(ViewState("CompOffLedgerPageIndex") Is Nothing, 0, CInt(ViewState("CompOffLedgerPageIndex")))
        End Get
        Set(value As Integer)
            ViewState("CompOffLedgerPageIndex") = value
        End Set
    End Property

    Private ReadOnly Property PageSize As Integer
        Get
            Dim value As Integer = 10
            If ddlPageSize IsNot Nothing Then Integer.TryParse(ddlPageSize.SelectedValue, value)
            Return value
        End Get
    End Property

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            Dim today = DateTime.Now
            txtStartDateFilter.Text = New DateTime(today.Year, today.Month, 1).ToString("yyyy-MM-dd")
            txtEndDateFilter.Text = New DateTime(today.Year, today.Month, DateTime.DaysInMonth(today.Year, today.Month)).ToString("yyyy-MM-dd")
            LoadEmployees()
            BindLedger()
        End If
    End Sub

    Private Sub LoadEmployees()
        ddlEmployeesFilter.Items.Clear()
        ddlEmployeesFilter.Items.Add(New ListItem("All Employees", "All"))

        Dim employees As IEnumerable(Of Employee) = Enumerable.Empty(Of Employee)()
        Try
            employees = EmployeeHelper.Load(activeOnly:=False)
        Catch
            Attendance.InitializeData()
            employees = Attendance.Employees
        End Try

        For Each emp In employees.Where(Function(e) e IsNot Nothing).OrderBy(Function(e) e.Name)
            ddlEmployeesFilter.Items.Add(New ListItem(emp.Name, emp.Id))
        Next
    End Sub

    Private Sub BindLedger()
        empAttendance.InitializeData()
        Attendance.InitializeData()

        Dim employeeLookup As New Dictionary(Of String, Employee)(StringComparer.OrdinalIgnoreCase)
        For Each emp In Attendance.Employees.Where(Function(e) e IsNot Nothing)
            If Not employeeLookup.ContainsKey(emp.Id) Then employeeLookup(emp.Id) = emp
        Next

        Dim startDate = ParseDateOrDefault(txtStartDateFilter.Text, DateTime.MinValue).Date
        Dim endDate = ParseDateOrDefault(txtEndDateFilter.Text, DateTime.MaxValue)
        If endDate <> DateTime.MaxValue Then endDate = endDate.Date.AddDays(1).AddTicks(-1)

        Dim selectedEmpId = If(ddlEmployeesFilter.SelectedValue, "All")
        Dim search = If(txtSearch IsNot Nothing AndAlso txtSearch.Text IsNot Nothing, txtSearch.Text, "").Trim().ToLowerInvariant()
        Dim records As New List(Of CompOffLedgerRecord)()
        Dim loadedRequestNos As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)

        For Each att In Attendance.AttendanceData.Where(Function(a) a IsNot Nothing AndAlso String.Equals(a.Status, "compoff", StringComparison.OrdinalIgnoreCase))
            If att.AttendanceDate < startDate OrElse att.AttendanceDate > endDate Then Continue For
            If selectedEmpId <> "All" AndAlso Not String.Equals(att.EmployeeId, selectedEmpId, StringComparison.OrdinalIgnoreCase) Then Continue For

            Dim reqNo = If(String.IsNullOrWhiteSpace(att.RequestNo), "CO-" & att.AttendanceDate.ToString("ddMMyy"), att.RequestNo)
            loadedRequestNos.Add(reqNo)
            Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso String.Equals(r.RequestNo, reqNo, StringComparison.OrdinalIgnoreCase))
            records.Add(CreateRecord(att.EmployeeId, reqNo, att.AttendanceDate, If(att.CompOffReason, ""), If(req IsNot Nothing, req.RequestDateTime, ""), If(att.ApprovedBy, ""), If(att.ApprovedAt, ""), "Approved", employeeLookup))
        Next

        For Each req In empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso String.Equals(r.RequestType, "Comp Off", StringComparison.OrdinalIgnoreCase))
            If selectedEmpId <> "All" AndAlso Not String.Equals(req.EmployeeId, selectedEmpId, StringComparison.OrdinalIgnoreCase) Then Continue For
            If Not String.IsNullOrWhiteSpace(req.RequestNo) AndAlso loadedRequestNos.Contains(req.RequestNo) Then Continue For

            Dim compDate = ExtractDate(req.Details)
            If compDate <> DateTime.MinValue AndAlso (compDate < startDate OrElse compDate > endDate) Then Continue For
            If compDate = DateTime.MinValue Then
                Dim reqDate = ParseDateOrDefault(req.RequestDateTime, DateTime.MinValue)
                If reqDate <> DateTime.MinValue AndAlso (reqDate < startDate OrElse reqDate > endDate) Then Continue For
            End If

            records.Add(CreateRecord(req.EmployeeId, req.RequestNo, compDate, If(req.Details, ""), req.RequestDateTime, If(req.ApprovedBy, ""), If(req.ApprovedAt, ""), If(String.IsNullOrWhiteSpace(req.Status), "Pending", req.Status), employeeLookup))
        Next

        If Not String.IsNullOrWhiteSpace(search) Then
            records = records.Where(Function(r) r.EmployeeName.ToLowerInvariant().Contains(search) OrElse
                                                r.EmployeeId.ToLowerInvariant().Contains(search) OrElse
                                                r.RequestNo.ToLowerInvariant().Contains(search)).ToList()
        End If

        Dim sorted = records.OrderByDescending(Function(r) r.SortDate).ThenByDescending(Function(r) r.RequestNo).ToList()
        litTotalRecords.Text = sorted.Count.ToString()
        UpdateDateRangeMetric(startDate, endDate)
        litApprovedCount.Text = sorted.Where(Function(r) String.Equals(r.Status, "Approved", StringComparison.OrdinalIgnoreCase)).Count().ToString()
        litPendingCount.Text = sorted.Where(Function(r) r.Status.IndexOf("Pending", StringComparison.OrdinalIgnoreCase) >= 0 OrElse r.Status.IndexOf("Waiting", StringComparison.OrdinalIgnoreCase) >= 0).Count().ToString()
        litRejectedCount.Text = sorted.Where(Function(r) String.Equals(r.Status, "Rejected", StringComparison.OrdinalIgnoreCase)).Count().ToString()

        Dim totalPages = Math.Max(1, CInt(Math.Ceiling(sorted.Count / CDbl(PageSize))))
        If PageIndex >= totalPages Then PageIndex = totalPages - 1
        If PageIndex < 0 Then PageIndex = 0

        Dim pageData = sorted.Skip(PageIndex * PageSize).Take(PageSize).ToList()
        rptCompOffLedger.DataSource = pageData
        rptCompOffLedger.DataBind()

        pnlEmpty.Visible = (sorted.Count = 0)
        pnlPager.Visible = True
        lblPageIndex.Text = (PageIndex + 1).ToString()
        lblPageCount.Text = totalPages.ToString()
        btnPrev.Enabled = PageIndex > 0
        btnNext.Enabled = PageIndex < totalPages - 1

        Dim fromRec = If(sorted.Count = 0, 0, PageIndex * PageSize + 1)
        Dim toRec = Math.Min(sorted.Count, (PageIndex + 1) * PageSize)
        lblShowingRecords.Text = String.Format("Showing {0} to {1} of {2} records", fromRec, toRec, sorted.Count)
    End Sub

    Private Function CreateRecord(empId As String, reqNo As String, compDate As DateTime, details As String, requestedOn As String, approvedBy As String, approvedAt As String, status As String, employees As Dictionary(Of String, Employee)) As CompOffLedgerRecord
        Dim emp As Employee = Nothing
        employees.TryGetValue(If(empId, ""), emp)
        Dim empName = If(emp IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(emp.Name), emp.Name, If(String.IsNullOrWhiteSpace(empId), "Unknown", empId))
        Dim branch = If(emp IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(emp.Branch), emp.Branch, "-")

        Return New CompOffLedgerRecord With {
            .RequestNo = If(String.IsNullOrWhiteSpace(reqNo), "-", reqNo),
            .EmployeeId = If(String.IsNullOrWhiteSpace(empId), "-", empId),
            .EmployeeName = empName,
            .Branch = branch,
            .Initials = GetInitials(empName),
            .CompOffDate = If(compDate = DateTime.MinValue, ExtractValue(details, "Leave From", "-"), compDate.ToString("dd-MM-yyyy")),
            .WorkedDays = ExtractWorkedDays(details),
            .Reason = ExtractValue(details, "Reason", If(String.IsNullOrWhiteSpace(details), "Comp Off", details)),
            .RequestedOn = FormatDateTimeStr(requestedOn),
            .ApprovedByInfo = FormatApprovedBy(approvedBy, approvedAt),
            .Status = If(String.IsNullOrWhiteSpace(status), "Pending", status),
            .SortDate = If(compDate = DateTime.MinValue, ParseDateOrDefault(requestedOn, DateTime.MinValue), compDate)
        }
    End Function

    Private Function ExtractDate(details As String) As DateTime
        Dim raw = ExtractValue(details, "Leave From", "")
        If String.IsNullOrWhiteSpace(raw) Then raw = ExtractValue(details, "Comp Off Date", "")
        Return ParseDateOrDefault(raw, DateTime.MinValue)
    End Function

    Private Function ExtractWorkedDays(details As String) As String
        Dim days = ExtractValue(details, "Days", "")
        If String.IsNullOrWhiteSpace(days) Then Return "1 Day"
        If days.IndexOf("day", StringComparison.OrdinalIgnoreCase) >= 0 Then Return days
        Return days & " Days"
    End Function

    Private Function ExtractValue(details As String, key As String, fallback As String) As String
        If String.IsNullOrWhiteSpace(details) Then Return fallback
        Dim marker = key & ":"
        Dim start = details.IndexOf(marker, StringComparison.OrdinalIgnoreCase)
        If start < 0 Then Return fallback
        start += marker.Length
        Dim finish = details.IndexOf(","c, start)
        If finish < 0 Then finish = details.Length
        Dim value = details.Substring(start, finish - start).Trim()
        Return If(String.IsNullOrWhiteSpace(value), fallback, value)
    End Function

    Private Function ParseDateOrDefault(raw As String, fallback As DateTime) As DateTime
        If String.IsNullOrWhiteSpace(raw) OrElse raw = "-" OrElse raw = "---" Then Return fallback
        Dim formats = {"yyyy-MM-dd", "dd-MM-yyyy", "dd/MM/yyyy", "MM/dd/yyyy", "dd-MM-yyyy hh:mm tt", "dd-MM-yyyy HH:mm", "dd/MM/yyyy hh:mm tt", "M/d/yyyy h:mm:ss tt"}
        Dim dt As DateTime
        If DateTime.TryParseExact(raw.Trim(), formats, CultureInfo.InvariantCulture, DateTimeStyles.None, dt) Then Return dt
        If DateTime.TryParse(raw, dt) Then Return dt
        Return fallback
    End Function

    Private Function FormatDateTimeStr(raw As String) As String
        Dim dt = ParseDateOrDefault(raw, DateTime.MinValue)
        If dt = DateTime.MinValue Then Return If(String.IsNullOrWhiteSpace(raw), "-", raw)
        Return dt.ToString("dd-MM-yyyy hh:mm tt")
    End Function

    Private Function FormatApprovedBy(name As String, at As String) As String
        If String.IsNullOrWhiteSpace(name) OrElse name = "-" Then Return "-"
        Dim output = Server.HtmlEncode(name)
        Dim formattedAt = FormatDateTimeStr(at)
        If Not String.IsNullOrWhiteSpace(formattedAt) AndAlso formattedAt <> "-" AndAlso formattedAt <> "---" Then
            output &= "<br/><span style='color:#94a3b8;font-size:.75rem;'>" & Server.HtmlEncode(formattedAt) & "</span>"
        End If
        Return output
    End Function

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

    Private Function GetInitials(name As String) As String
        If String.IsNullOrWhiteSpace(name) Then Return "?"
        Dim parts = name.Trim().Split(New Char() {" "c}, StringSplitOptions.RemoveEmptyEntries)
        If parts.Length >= 2 Then Return (parts(0)(0).ToString() & parts(parts.Length - 1)(0).ToString()).ToUpperInvariant()
        Return parts(0)(0).ToString().ToUpperInvariant()
    End Function

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        PageIndex = 0
        BindLedger()
    End Sub

    Protected Sub ddlPageSize_SelectedIndexChanged(sender As Object, e As EventArgs)
        PageIndex = 0
        BindLedger()
    End Sub

    Protected Sub btnPrev_Click(sender As Object, e As EventArgs)
        If PageIndex > 0 Then PageIndex -= 1
        BindLedger()
    End Sub

    Protected Sub btnNext_Click(sender As Object, e As EventArgs)
        PageIndex += 1
        BindLedger()
    End Sub

    Protected Sub btnClearFilters_Click(sender As Object, e As EventArgs)
        Dim today = DateTime.Now
        ddlEmployeesFilter.SelectedValue = "All"
        txtStartDateFilter.Text = New DateTime(today.Year, today.Month, 1).ToString("yyyy-MM-dd")
        txtEndDateFilter.Text = New DateTime(today.Year, today.Month, DateTime.DaysInMonth(today.Year, today.Month)).ToString("yyyy-MM-dd")
        If txtSearch IsNot Nothing Then txtSearch.Text = ""
        PageIndex = 0
        BindLedger()
    End Sub
End Class
