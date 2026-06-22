Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI.WebControls
Imports AttendanceHRSoftware
Imports System.Globalization

Partial Public Class empLateLedger
    Inherits System.Web.UI.Page

    ' Defined a specific class instead of anonymous types for cleaner data binding
    Public Class LateLedgerRecord
        Public Property RequestNo As String
        Public Property EmployeeName As String
        Public Property EmployeeRole As String
        Public Property AttendanceDate As DateTime
        Public Property InTime As String
        Public Property OutTime As String
        Public Property TotalLate As String
        Public Property Deduction As String
        Public Property Status As String
        Public Property ApprovedBy As String
        Public Property ApprovedAt As String
    End Class

    Private Property ActiveShiftText As String
        Get
            Return If(ViewState("ActiveShiftText"), "General Shift (10:00 AM - 07:00 PM)")
        End Get
        Set(ByVal value As String)
            ViewState("ActiveShiftText") = value
        End Set
    End Property

    Private Property UserMinRate As Decimal
        Get
            Return If(ViewState("UserMinRate"), 0D)
        End Get
        Set(ByVal value As Decimal)
            ViewState("UserMinRate") = value
        End Set
    End Property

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

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            Dim now As DateTime = DateTime.Now
            Dim firstDay As New DateTime(now.Year, now.Month, 1)
            Dim lastDay As New DateTime(now.Year, now.Month, DateTime.DaysInMonth(now.Year, now.Month))
            
            txtStartDate.Text = firstDay.ToString("yyyy-MM-dd")
            txtEndDate.Text = lastDay.ToString("yyyy-MM-dd")
            
            LoadLedgerData()
        End If
    End Sub

    Protected Sub Filter_Changed(ByVal sender As Object, ByVal e As EventArgs)
        PageIndex = 0
        LoadLedgerData()
    End Sub

    Private Sub LoadLedgerData()
        Attendance.LoadDataFromFile()
        Attendance.InitializeData()
        empAttendance.LoadRequestsFromFile()

        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        LoadUserInfo(userId)

        Dim startDate As DateTime
        Dim endDate As DateTime

        If Not TryParseFilterDate(txtStartDate.Text, startDate) Then
            startDate = DateTime.MinValue
        End If

        If Not TryParseFilterDate(txtEndDate.Text, endDate) Then
            endDate = DateTime.MaxValue
        Else
            endDate = endDate.Date.AddDays(1).AddSeconds(-1)
        End If

        ' 1. Get Approved Late Records from AttendanceData
        Dim approvedLate = (From r In Attendance.AttendanceData
                            Where r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase) AndAlso IsLate(r.InTime, r.PermissionHours)
                            Where r.AttendanceDate >= startDate AndAlso r.AttendanceDate <= endDate
                            Select r, emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(r.EmployeeId, StringComparison.OrdinalIgnoreCase))
                            Select New LateLedgerRecord With {
                              .RequestNo = If(String.IsNullOrEmpty(r.RequestNo), "L-" & r.AttendanceDate.ToString("ddMMyy"), r.RequestNo),
                              .EmployeeName = If(emp IsNot Nothing, emp.Name, "User"),
                              .EmployeeRole = If(emp IsNot Nothing, emp.Role, "Staff Member"),
                              .AttendanceDate = r.AttendanceDate,
                              .InTime = r.InTime,
                              .OutTime = r.OutTime,
                              .TotalLate = GetTotalLate(r.InTime, r.PermissionHours),
                              .Deduction = GetDeduction(r.InTime, r.PermissionHours),
                              .Status = "Approved",
                              .ApprovedBy = r.ApprovedBy,
                              .ApprovedAt = r.ApprovedAt
                          }).ToList()

        ' 2. Get Pending Late Requests from EmpRequests
        Dim pendingLate = (From r In empAttendance.EmpRequests
                           Where r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase) AndAlso
                          r.RequestType.Equals("Late Arrival", StringComparison.OrdinalIgnoreCase) AndAlso
                          r.Status.Equals("Pending", StringComparison.OrdinalIgnoreCase)
                           Select New LateLedgerRecord With {
                              .RequestNo = r.RequestNo,
                              .EmployeeName = r.EmployeeName,
                              .EmployeeRole = "Staff Member",
                              .AttendanceDate = ParseLateDateRawSafe(r.Details),
                              .InTime = ParseLateInTimeSafe(r.Details),
                              .OutTime = "-",
                              .TotalLate = "Pending",
                              .Deduction = "0.00",
                              .Status = "Pending",
                              .ApprovedBy = "",
                              .ApprovedAt = ""
                          }).Where(Function(p) p.AttendanceDate >= startDate AndAlso p.AttendanceDate <= endDate).ToList()

        ' Combine and sort
        Dim combined As New List(Of LateLedgerRecord)()
        combined.AddRange(approvedLate)
        combined.AddRange(pendingLate)

        Dim sorted = combined.OrderByDescending(Function(l) l.AttendanceDate).ToList()

        Dim totalCount As Integer = sorted.Count
        Dim pageSizeVal As Integer = PageSize
        Dim totalPages As Integer = CInt(Math.Ceiling(totalCount / pageSizeVal))
        If totalPages = 0 Then totalPages = 1

        If PageIndex >= totalPages Then
            PageIndex = totalPages - 1
        End If
        If PageIndex < 0 Then PageIndex = 0

        Dim pagedData = sorted.Skip(PageIndex * pageSizeVal).Take(pageSizeVal).ToList()

        rptLateLedger.DataSource = pagedData
        rptLateLedger.DataBind()

        ' Update custom pager outside the table
        If lblPageIndex IsNot Nothing AndAlso btnPrev IsNot Nothing AndAlso btnNext IsNot Nothing AndAlso pnlPager IsNot Nothing Then
            lblPageIndex.Text = (PageIndex + 1).ToString()
            btnPrev.Enabled = (PageIndex > 0)
            btnNext.Enabled = (PageIndex < totalPages - 1)
            pnlPager.Visible = True
        End If

        ' Update Showing text
        lblShowingRecords.Text = $"Showing {If(totalCount = 0, 0, PageIndex * pageSizeVal + 1)} to {Math.Min((PageIndex + 1) * pageSizeVal, totalCount)} of {totalCount} records"

        ' Calculate Metrics
        CalculateMetrics(sorted, startDate, endDate)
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

    Private Sub CalculateMetrics(data As List(Of LateLedgerRecord), startDate As DateTime, endDate As DateTime)
        litTotalRecords.Text = data.Count().ToString()

        Dim approvedCount = data.Where(Function(d) d.Status = "Approved").Count()
        litApprovedCount.Text = approvedCount.ToString()

        Dim totalDeduction As Decimal = 0
        Dim totalLateMins As Integer = 0
        Dim lateCount As Integer = 0

        For Each item In data
            If item.Status <> "Pending" Then
                Dim dedVal As Decimal
                If Decimal.TryParse(item.Deduction, dedVal) Then totalDeduction += dedVal

                Dim lateStr = item.TotalLate
                If Not String.IsNullOrEmpty(lateStr) AndAlso lateStr.Contains(" mins") Then
                    Dim val As Integer
                    If Integer.TryParse(lateStr.Replace(" mins", ""), val) Then
                        totalLateMins += val
                        lateCount += 1
                    End If
                End If
            End If
        Next

        litTotalDeductions.Text = "&#8377;" & totalDeduction.ToString("N2")
        litAvgLate.Text = If(lateCount > 0, Math.Round(totalLateMins / lateCount).ToString() & " mins", "0 mins")

        ' Calculate Days logic precisely respecting bounds
        Dim activeStartDate = If(startDate = DateTime.MinValue, (If(data.Any(), data.Min(Function(d) d.AttendanceDate), DateTime.Today)), startDate)
        Dim activeEndDate = If(endDate = DateTime.MaxValue, (If(data.Any(), data.Max(Function(d) d.AttendanceDate), DateTime.Today)), endDate)
        
        Dim diffDays = (activeEndDate.Date - activeStartDate.Date).Days + 1
        litDateRange.Text = diffDays.ToString() & " Days"
        
        If litDateRangeSub IsNot Nothing Then
            litDateRangeSub.Text = activeStartDate.ToString("dd MMM") & " - " & activeEndDate.ToString("dd MMM yyyy")
        End If
    End Sub

    Protected Function GetAvatarUrl(nameObj As Object) As String
        Dim name As String = If(nameObj IsNot Nothing, nameObj.ToString(), "")
        Return "https://ui-avatars.com/api/?name=" & Server.UrlEncode(name) & "&background=random&color=fff"
    End Function

    ' Safe parsing helpers for Late Requests
    Private Function ParseLateDateRawSafe(details As String) As DateTime
        Try
            If details.Contains("Late Date: ") Then
                Dim startIdx = details.IndexOf("Late Date: ") + 11
                Dim endIdx = details.IndexOf(",", startIdx)
                If endIdx = -1 Then endIdx = details.Length
                Dim dateStr = details.Substring(startIdx, endIdx - startIdx).Trim()
                Dim dt As DateTime
                If DateTime.TryParseExact(dateStr, "dd/MM/yyyy", Nothing, System.Globalization.DateTimeStyles.None, dt) Then
                    Return dt
                End If
            End If
        Catch
        End Try
        Return DateTime.MinValue
    End Function

    Private Function ParseLateInTimeSafe(details As String) As String
        Try
            If details.Contains("Arrival Time: ") Then
                Dim startIdx = details.IndexOf("Arrival Time: ") + 14
                Dim endIdx = details.IndexOf(",", startIdx)
                If endIdx = -1 Then endIdx = details.Length
                Return details.Substring(startIdx, endIdx - startIdx).Trim()
            End If
        Catch
        End Try
        Return "-"
    End Function

    Private Sub LoadUserInfo(userId As String)
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt = db.GETDATA("SELECT Shift, BaseSalary FROM Employees WHERE CreateID = '" & userId.Replace("'", "''") & "'")
            If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                ActiveShiftText = dt.Rows(0)("Shift").ToString()
                Dim salary As Decimal = 0
                If Not IsDBNull(dt.Rows(0)("BaseSalary")) Then salary = Convert.ToDecimal(dt.Rows(0)("BaseSalary"))
                
                If salary > 0 Then
                    ' User requirement: Calculate based on 8 working hours per day
                    ' BaseSalary / 30 days / 8 hours / 60 minutes
                    UserMinRate = salary / (30D * 8D * 60D)
                Else
                    UserMinRate = 1.0D ' Fallback
                End If
            End If
        Catch
        End Try
        
        If String.IsNullOrEmpty(ActiveShiftText) Then ActiveShiftText = "General Shift (10:00 AM - 07:00 PM)"
    End Sub

    Private Function GetPermissionEndTime(refDate As DateTime, permHours As String) As DateTime
        If String.IsNullOrEmpty(permHours) Then Return DateTime.MinValue
        Try
            Dim separator As String = If(permHours.Contains("-"), "-", " to ")
            If permHours.Contains(separator) Then
                Dim parts = permHours.Split(New String() {separator}, StringSplitOptions.None)
                Dim startStr = parts(0).Trim()
                Dim endStr = parts(1).Trim()
                
                Dim startTime As DateTime
                Dim endTime As DateTime
                
                If DateTime.TryParse(startStr, startTime) AndAlso DateTime.TryParse(endStr, endTime) Then
                    ' Ensure they are on the refDate
                    startTime = New DateTime(refDate.Year, refDate.Month, refDate.Day, startTime.Hour, startTime.Minute, 0)
                    endTime = New DateTime(refDate.Year, refDate.Month, refDate.Day, endTime.Hour, endTime.Minute, 0)
                    
                    ' Only consider it a morning permission if it starts before noon
                    If startTime.Hour < 12 Then
                        Return endTime
                    End If
                End If
            End If
        Catch
        End Try
        Return DateTime.MinValue
    End Function

    Private Function IsLate(inTimeStr As String, Optional permHours As String = "") As Boolean
        If String.IsNullOrEmpty(inTimeStr) Then Return False
        Try
            Dim inTime As DateTime
            If DateTime.TryParse(inTimeStr, inTime) Then
                Dim shiftText = ActiveShiftText.ToLower()
                Dim cutoffH As Integer = 9
                Dim cutoffM As Integer = 15

                If shiftText.Contains("10") AndAlso shiftText.Contains("7") Then
                    cutoffH = 10 : cutoffM = 11
                ElseIf shiftText.Contains("9:30") OrElse shiftText.Contains("09:30") Then
                    cutoffH = 9 : cutoffM = 40
                End If

                Dim shiftGrace = New DateTime(inTime.Year, inTime.Month, inTime.Day, cutoffH, cutoffM, 0)
                
                ' Adjust for Approved Permission
                Dim permEnd = GetPermissionEndTime(inTime, permHours)
                If permEnd <> DateTime.MinValue Then
                    ' User requirement: "2min thandi in vecha matum tha late"
                    ' So if permission ends at 10:30, 10:32 is okay, 10:33 is late
                    shiftGrace = permEnd.AddMinutes(2)
                End If

                Return inTime > shiftGrace
            End If
        Catch
        End Try
        Return False
    End Function

    Protected Function GetEmployeeInitials(nameObj As Object) As String
        Dim name As String = If(nameObj IsNot Nothing, nameObj.ToString(), "User")
        Dim parts = name.Trim().Split(New Char() {" "c}, StringSplitOptions.RemoveEmptyEntries)
        If parts.Length >= 2 Then
            Return (parts(0)(0) & parts(parts.Length - 1)(0)).ToString().ToUpper()
        ElseIf parts.Length = 1 Then
            Return parts(0)(0).ToString().ToUpper()
        End If
        Return "U"
    End Function

    Protected Function GetAvatarStyle(nameObj As Object) As String
        Return "background: #f1f5f9; color: #1e293b; border: 1px solid #e2e8f0;"
    End Function

    Protected Function GetTotalLate(inTimeStr As Object, Optional permHours As String = "") As String
        If inTimeStr Is Nothing OrElse String.IsNullOrEmpty(inTimeStr.ToString()) Then Return "0 mins"
        Try
            Dim inTime As DateTime
            If DateTime.TryParse(inTimeStr.ToString(), inTime) Then
                Dim shiftH As Integer = 10
                Dim shiftM As Integer = 0
                If ActiveShiftText.ToLower().Contains("9:30") OrElse ActiveShiftText.ToLower().Contains("09:30") Then
                    shiftH = 9 : shiftM = 30
                End If

                Dim shiftStart = New DateTime(inTime.Year, inTime.Month, inTime.Day, shiftH, shiftM, 0)
                
                ' Adjust shift start if permission exists
                Dim permEnd = GetPermissionEndTime(inTime, permHours)
                If permEnd <> DateTime.MinValue Then
                    shiftStart = permEnd
                End If

                Dim diff = inTime - shiftStart
                If diff.TotalMinutes > 0 Then
                    Return Math.Floor(diff.TotalMinutes).ToString() & " mins"
                End If
            End If
        Catch
        End Try
        Return "0 mins"
    End Function

    Protected Function GetDeduction(inTimeStr As Object, Optional permHours As String = "") As String
        If inTimeStr Is Nothing OrElse String.IsNullOrEmpty(inTimeStr.ToString()) Then Return "0.00"
        Try
            Dim inTime As DateTime
            If DateTime.TryParse(inTimeStr.ToString(), inTime) Then
                Dim shiftH As Integer = 10
                Dim shiftM As Integer = 0
                If ActiveShiftText.ToLower().Contains("9:30") OrElse ActiveShiftText.ToLower().Contains("09:30") Then
                    shiftH = 9 : shiftM = 30
                End If

                Dim shiftStart = New DateTime(inTime.Year, inTime.Month, inTime.Day, shiftH, shiftM, 0)
                
                ' Adjust shift start if permission exists
                Dim permEnd = GetPermissionEndTime(inTime, permHours)
                If permEnd <> DateTime.MinValue Then
                    shiftStart = permEnd
                End If

                Dim diff = inTime - shiftStart
                If diff.TotalMinutes > 0 Then
                    Return (Math.Floor(diff.TotalMinutes) * UserMinRate).ToString("N2")
                End If
            End If
        Catch
        End Try
        Return "0.00"
    End Function

    Protected Function FormatTime(timeObj As Object) As String
        If timeObj Is Nothing OrElse String.IsNullOrEmpty(timeObj.ToString()) Then Return "-"
        Try
            Dim dt As DateTime
            If DateTime.TryParse(timeObj.ToString(), dt) Then
                Return dt.ToString("hh:mm tt")
            End If
        Catch
        End Try
        Return timeObj.ToString()
    End Function

    Protected Function GetApprovalInfo(approvedByObj As Object, approvedAtObj As Object, statusObj As Object) As String
        Dim approvedBy As String = If(approvedByObj IsNot Nothing, approvedByObj.ToString(), "")
        Dim approvedAt As String = If(approvedAtObj IsNot Nothing, approvedAtObj.ToString(), "")
        Dim status As String = If(statusObj IsNot Nothing, statusObj.ToString().ToLower(), "")

        If Not String.IsNullOrEmpty(approvedBy) Then
            Return "<div style='font-size:0.7rem; color:#64748b; margin-top:4px;'>" &
                   "<i class='fas fa-user-check' style='color:#10b981; margin-right:3px;'></i>" &
                   Server.HtmlEncode(approvedBy) & "</div>" &
                   "<div style='font-size:0.68rem; color:#94a3b8;'>" & Server.HtmlEncode(approvedAt) & "</div>"
        ElseIf status = "pending" Then
            Return "<div style='font-size:0.7rem; color:#f59e0b; margin-top:4px;'>" &
                   "<i class='fas fa-hourglass-half' style='margin-right:3px;'></i>Pending Review</div>"
        End If
        Return ""
    End Function

    Protected Function FormatRequestedOn(reqOn As Object) As String
        If reqOn Is Nothing OrElse String.IsNullOrEmpty(reqOn.ToString()) OrElse reqOn.ToString() = "-" Then Return "-"
        Try
            Dim dt As DateTime
            If DateTime.TryParse(reqOn.ToString(), dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If
        Catch
        End Try
        Return reqOn.ToString()
    End Function

    Protected Sub ddlPageSize_SelectedIndexChanged(sender As Object, e As EventArgs)
        PageIndex = 0
        PageSize = Convert.ToInt32(ddlPageSize.SelectedValue)
        LoadLedgerData()
    End Sub

    Protected Sub btnPrev_Click(sender As Object, e As EventArgs)
        If PageIndex > 0 Then
            PageIndex -= 1
            LoadLedgerData()
        End If
    End Sub

    Protected Sub btnNext_Click(sender As Object, e As EventArgs)
        PageIndex += 1
        LoadLedgerData()
    End Sub
End Class

