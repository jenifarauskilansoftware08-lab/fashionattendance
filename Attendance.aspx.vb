' Force recompile to fix assembly load error
Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Data
Imports System.Linq
Imports System.Collections.Generic
Imports System.IO
Imports System.Web.Script.Serialization
    Partial Public Class Attendance
        Inherits System.Web.UI.Page

    ' Explicitly declare controls since designer might not update
    Protected WithEvents hfFaceDescriptor As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents hfHasRecord As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents hfIsWFH As Global.System.Web.UI.WebControls.HiddenField

    ' View-summary controls for admin read-only punch time display
    Protected WithEvents pnlViewSummary As Global.System.Web.UI.WebControls.Panel
    Protected WithEvents lblViewInTime As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblViewLunchIn As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblViewLunchOut As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblViewOutTime As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblViewInLocation As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblViewLunchInLocation As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblViewLunchOutLocation As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblViewOutLocation As Global.System.Web.UI.WebControls.Label
    Protected WithEvents pnlImportModal As Global.System.Web.UI.WebControls.Panel
    Protected WithEvents txtLunchStartTime As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents txtLunchEndTime As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents btnStatusWFH As Global.System.Web.UI.WebControls.LinkButton

    ' Private properties for state management
    Private Property CurrentDate As Date
        Get
            If ViewState("CurrentDate") Is Nothing Then
                Return New Date(Date.Today.Year, Date.Today.Month, 1)
            Else
                Return CDate(ViewState("CurrentDate"))
            End If
        End Get
        Set(value As Date)
            ViewState("CurrentDate") = value
        End Set
    End Property

    Private Property ActiveEmployeeId As String
        Get
            Return If(ViewState("ActiveEmployeeId") Is Nothing, String.Empty, ViewState("ActiveEmployeeId").ToString())
        End Get
        Set(value As String)
            ViewState("ActiveEmployeeId") = value
        End Set
    End Property

    Private Property ActiveDay As Integer
        Get
            Return If(ViewState("ActiveDay") Is Nothing, 0, CInt(ViewState("ActiveDay")))
        End Get
        Set(value As Integer)
            ViewState("ActiveDay") = value
        End Set
    End Property

    Protected Property ShowExitStaff As Boolean
        Get
            Return If(ViewState("ShowExitStaff") Is Nothing, False, CBool(ViewState("ShowExitStaff")))
        End Get
        Set(value As Boolean)
            ViewState("ShowExitStaff") = value
        End Set
    End Property


    Private Shared _AttendanceData As List(Of AttendanceRecord)
    Private Shared _lastAttendanceFileTime As DateTime = DateTime.MinValue

    Public Shared Property AttendanceData As List(Of AttendanceRecord)
        Get
            If _AttendanceData Is Nothing Then _AttendanceData = New List(Of AttendanceRecord)()
            Return _AttendanceData
        End Get
        Set(value As List(Of AttendanceRecord))
            _AttendanceData = value
        End Set
    End Property

    Private Shared _Employees As List(Of Employee)
    Public Shared Property Employees As List(Of Employee)
        Get
            If _Employees Is Nothing Then _Employees = New List(Of Employee)()
            Return _Employees
        End Get
        Set(value As List(Of Employee))
            _Employees = value
        End Set
    End Property

    Private Shared Function HasPunchValue(value As String) As Boolean
        If String.IsNullOrWhiteSpace(value) Then Return False
        Dim cleanValue = value.Trim()
        Return cleanValue <> "-" AndAlso cleanValue <> "--:--" AndAlso cleanValue <> "--:-- --"
    End Function

    Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        ' Enforce authentication
        If Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        ' Load records and employees once per page load
        LoadDataFromFile()
        Employees = LoadEmployeesFromDb()

        If Not IsPostBack Then
            ' Initial load
        End If

        ' Always update month display and header visibility on every load/postback
        UpdateMonthDisplay()

        ' Read branch filter: cookie → query string → All Branches
        Dim branchFilter As String = BranchHelper.GetBranch(Request)

        ' Bind the toggle button to ensure the styles/text update
        btnToggleExitStaff.DataBind()

        BindEmployeeRepeater(branchFilter)
    End Sub

    Public Shared Sub InitializeData()
        LoadDataFromFile()
        Employees = LoadEmployeesFromDb()
    End Sub

    Public Shared Function LoadEmployeesFromDb() As List(Of Employee)
        ' We can't use Page-level ViewState in Shared method, but the page instance method will handle the filtering
        Dim showExit As Boolean = False
        Try
            ' If called within a Page context, retrieve the current toggle state
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Handler IsNot Nothing AndAlso TypeOf HttpContext.Current.Handler Is Attendance Then
                showExit = CType(HttpContext.Current.Handler, Attendance).ShowExitStaff
            End If
        Catch
        End Try

        Employees = EmployeeHelper.Load(Not showExit)
        Return Employees
    End Function

    Protected Sub btnToggleExitStaff_Click(sender As Object, e As EventArgs)
        ShowExitStaff = Not ShowExitStaff
        Employees = LoadEmployeesFromDb()
        BindEmployeeRepeater(BranchHelper.GetBranch(Request))
        
        ' Update button text and icons
        btnToggleExitStaff.DataBind()
    End Sub

    Public Shared Sub LoadDataFromFile()
        SyncLock GetType(Attendance)
            Try
                Dim filePath As String = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/AttendanceData.json")
                If System.IO.File.Exists(filePath) Then
                    ' Cache check: only reload if file was modified
                    Dim currentFileTime = System.IO.File.GetLastWriteTime(filePath)
                    If _AttendanceData IsNot Nothing AndAlso _AttendanceData.Count > 0 AndAlso currentFileTime <= _lastAttendanceFileTime Then
                        Return ' Use existing in-memory data
                    End If

                    Dim json As String = System.IO.File.ReadAllText(filePath)
                    If String.IsNullOrWhiteSpace(json) Then Return

                    Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
                    serializer.MaxJsonLength = 2147483647
                    Dim data = serializer.Deserialize(Of List(Of AttendanceRecord))(json)
                    
                    If data IsNot Nothing Then
                        For Each rec As AttendanceRecord In data
                            If rec IsNot Nothing Then
                                ' Normalize dates to local midnight
                                rec.AttendanceDate = rec.AttendanceDate.ToLocalTime().Date
                                If rec.LeaveFromDate.HasValue Then rec.LeaveFromDate = rec.LeaveFromDate.Value.ToLocalTime().Date
                                If rec.LeaveToDate.HasValue Then rec.LeaveToDate = rec.LeaveToDate.Value.ToLocalTime().Date
                                If rec.ReimbursementPaymentDate.HasValue Then rec.ReimbursementPaymentDate = rec.ReimbursementPaymentDate.Value.ToLocalTime().Date
                            End If
                        Next
                        ' atomic update of the reference
                        AttendanceData = data.Where(Function(r) r IsNot Nothing AndAlso r IsNot Nothing).ToList()
                        _lastAttendanceFileTime = currentFileTime

                        ' Log last successful load
                        Try
                            Dim logPath As String = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/save_debug.txt")
                            System.IO.File.AppendAllText(logPath, $"{DateTime.Now}: Loaded {AttendanceData.Count} records." & vbCrLf)
                        Catch
                        End Try
                    End If
                    
                    ' After loading, check for missing "IN" entries for today
                    CheckAndMarkAbsences()
                End If
            Catch ex As Exception
                Try
                    Dim logPath As String = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/save_debug.txt")
                    System.IO.File.AppendAllText(logPath, $"{DateTime.Now}: LOAD ERROR: {ex.Message}" & vbCrLf)
                Catch
                End Try
            End Try
        End SyncLock
    End Sub

    Public Shared Sub CheckAndMarkAbsences()
        Try
            Dim now As DateTime = DateTime.Now
            Dim today As Date = now.Date

            ' Auto-mark absences only if it's past threshold after load
                ' Runs after 10:00 AM
            If now.TimeOfDay < New TimeSpan(10, 0, 0) Then Return
            
            ' Don't run every single load if we can avoid it.
            ' Check if we already processed auto-absences today to prevent redundant file writes.
            Static lastCheckDate As Date = Date.MinValue
            If lastCheckDate = today Then Return
            lastCheckDate = today

            ' Get all active employees
            Dim allEmployees = LoadEmployeesFromDb()
            Dim holidaysList = Holidays.GetSharedHolidays()
            Dim dataChanged As Boolean = False

            For Each emp In allEmployees
                ' Check if today is a holiday for this specific employee's branch
                Dim empBranch = If(emp.Branch IsNot Nothing, emp.Branch.Trim(), "")
                Dim isHolidayToday = False
                If today.DayOfWeek = DayOfWeek.Sunday Then
                    isHolidayToday = True
                ElseIf holidaysList IsNot Nothing Then
                    isHolidayToday = holidaysList.Any(Function(h) today >= h.StartDate.Date AndAlso today <= h.EndDate.Date AndAlso (
                        h.BranchName.Equals("All Branches", StringComparison.OrdinalIgnoreCase) OrElse 
                        h.BranchName.Equals(empBranch, StringComparison.OrdinalIgnoreCase) OrElse 
                        (Not String.IsNullOrEmpty(h.BranchName) AndAlso h.BranchName.Split(","c).Any(Function(b) b.Trim().Equals(empBranch, StringComparison.OrdinalIgnoreCase)))
                    ))
                End If

                If isHolidayToday Then Continue For

                ' Check if this employee has ANY record for today (IN, ABSENT, LEAVE, etc.)
                Dim hasRecord = AttendanceData.Any(Function(r) r.EmployeeId = emp.Id AndAlso r.AttendanceDate.Date = today)

                If Not hasRecord Then
                    ' No record found after 10:00 AM, automatically mark as ABSENT
                    AttendanceData.Add(New AttendanceRecord With {
                        .EmployeeId = emp.Id,
                        .AttendanceDate = today,
                        .Status = "ABSENT",
                        .InTime = "-",
                        .OutTime = "-"
                    })
                    dataChanged = True
                End If
            Next

            If dataChanged Then
                ' Force a save to update the file
                SaveDataToFile()
            End If
        Catch ex As Exception
            ' Fail silently in background sync tasks
        End Try
    End Sub

    Public Shared Sub SaveDataToFile()
        SyncLock GetType(Attendance)
            Try
                Dim filePath As String = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/AttendanceData.json")
                If String.IsNullOrEmpty(filePath) Then Return

                Dim dirPath As String = System.IO.Path.GetDirectoryName(filePath)
                If Not System.IO.Directory.Exists(dirPath) Then
                    System.IO.Directory.CreateDirectory(dirPath)
                End If

                If AttendanceData Is Nothing Then AttendanceData = New List(Of AttendanceRecord)()

                ' Force serialization of CURRENT list
                Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
                serializer.MaxJsonLength = 2147483647
                Dim json As String = serializer.Serialize(AttendanceData)
                System.IO.File.WriteAllText(filePath, json)

                ' Optional: Log the save event to verify it's happening
                Try
                    Dim logPath As String = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/save_debug.txt")
                    System.IO.File.AppendAllText(logPath, $"{DateTime.Now}: Saved {AttendanceData.Count} records." & vbCrLf)
                Catch
                End Try

            Catch ex As Exception
                Try
                    Dim logPath As String = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/save_debug.txt")
                    System.IO.File.AppendAllText(logPath, $"{DateTime.Now}: SAVE ERROR: {ex.Message}" & vbCrLf)
                Catch
                End Try
            End Try
        End SyncLock
    End Sub

    Private Sub UpdateMonthDisplay()
        lblMonthDisplay.Text = CurrentDate.ToString("MMMM yyyy")
        UpdateTableHeaderVisibility()
    End Sub

    Private Sub UpdateTableHeaderVisibility()
        If tableHeadRow Is Nothing Then Return

        Dim year As Integer = CurrentDate.Year
        Dim month As Integer = CurrentDate.Month
        Dim daysInMonth As Integer = Date.DaysInMonth(year, month)
        Dim today As Date = Date.Today

        ' Window for Today / This Week
        Dim timeFilter As String = "Month"
        Dim diff As Integer = (7 + (today.DayOfWeek - DayOfWeek.Monday)) Mod 7
        Dim startOfWeek As Date = today.AddDays(-1 * diff).Date
        Dim endOfWeek As Date = startOfWeek.AddDays(6).Date

        For day As Integer = 1 To 31
            Dim thId As String = "thDay" & day
            Dim th As HtmlTableCell = CType(tableHeadRow.FindControl(thId), HtmlTableCell)

            If th IsNot Nothing Then
                If day > daysInMonth Then
                    th.Visible = False
                Else
                    Dim dayDate As New Date(year, month, day)
                    Dim shouldShow As Boolean = True

                    ' Filter by period
                    If timeFilter = "Today" Then
                        shouldShow = (dayDate.Date = today.Date)
                    ElseIf timeFilter = "Week" Then
                        shouldShow = (dayDate.Date >= startOfWeek AndAlso dayDate.Date <= endOfWeek)
                    End If

                    th.Visible = shouldShow
                    If shouldShow Then
                        Dim todayClass As String = If(dayDate.Date = today.Date, "is-today", "")
                        th.Attributes("class") = todayClass
                        th.InnerHtml = String.Format("<span class=""day-name"">{0}</span><div class=""date-number"">{1}</div>", dayDate.ToString("ddd").ToUpper(), dayDate.Day)
                    End If
                End If
            End If
        Next
    End Sub

    Private Sub UpdateSummaryStats(employees As List(Of Employee))
        lblTotalActiveStaff.Text = employees.Count.ToString()

        Dim today = Date.Today
        Dim startDate As Date = today
        Dim endDate As Date = today

        ' Default to Today's stats if viewing current month, otherwise show whole month summary
        If CurrentDate.Month = today.Month AndAlso CurrentDate.Year = today.Year Then
            startDate = today
            endDate = today
        Else
            startDate = New Date(CurrentDate.Year, CurrentDate.Month, 1)
            endDate = startDate.AddMonths(1).AddDays(-1)
        End If

        ' Only count employees who have joined as of the end of this period
        Dim activeEmployees = employees.Where(Function(emp) Not IsBeforeJoiningMonth(emp, endDate)).ToList()
        Dim empIds = activeEmployees.Select(Function(e) e.Id).ToList()

        lblTotalActiveStaff.Text = activeEmployees.Count.ToString()

        ' Filter records within the selected date range for the current set of employees
        Dim periodRecords = AttendanceData.Where(Function(r) r.AttendanceDate.Date >= startDate AndAlso r.AttendanceDate.Date <= endDate AndAlso empIds.Contains(r.EmployeeId)).ToList()

        ' We count unique employees who have at least one of these statuses in the period
        Dim presentEmpIds = periodRecords.Where(Function(r) r IsNot Nothing AndAlso r.Status.Equals("present", StringComparison.OrdinalIgnoreCase)).Select(Function(r) r.EmployeeId).Distinct().Count()
        Dim onDutyEmpIds = periodRecords.Where(Function(r) r IsNot Nothing AndAlso r.Status.Equals("onduty", StringComparison.OrdinalIgnoreCase) OrElse r.Status.Equals("on duty", StringComparison.OrdinalIgnoreCase)).Select(Function(r) r.EmployeeId).Distinct().Count()
        Dim halfDayEmpIds = periodRecords.Where(Function(r) r IsNot Nothing AndAlso r.Status.Equals("halfday", StringComparison.OrdinalIgnoreCase) OrElse r.Status.Equals("half day", StringComparison.OrdinalIgnoreCase)).Select(Function(r) r.EmployeeId).Distinct().Count()

        ' Present = Any employee who was present, on-duty, or half-day at least once in the period
        ' However, to match the "Daily" feel when Today is selected, we'll just show the combined present/onduty/halfday for today
        ' For Month/Week, we'll show unique employees who showed up
        Dim totalPresentUsers = periodRecords.Where(Function(r)
Dim s = r.Status.ToLower()
                                                        Return s = "present" OrElse s = "onduty" OrElse s = "halfday"
                                                    End Function).Select(Function(r) r.EmployeeId).Distinct().Count()

        lblPresentCount.Text = totalPresentUsers.ToString()

        ' Absent = Total Staff - those who have any presence/leave record in the period
        ' For "Today", this is accurate. For "Month", this might be confusing, so we subtract anyone who was present/onleave at all
        Dim markedEmpIds = periodRecords.Where(Function(r) r IsNot Nothing AndAlso Not String.IsNullOrEmpty(r.Status)).Select(Function(r) r.EmployeeId).Distinct().Count()
        Dim absentCount = Math.Max(0, activeEmployees.Count - totalPresentUsers) ' Simple logic: who hasn't been present?

        lblAbsentCount.Text = absentCount.ToString()
    End Sub

    Private Sub BindEmployeeRepeater(Optional branchFilter As String = "All Branches")
        ' Use already loaded Employees list
        Dim liveEmployees As New List(Of Employee)(Employees)

        ' Hide employees who joined AFTER the month we are viewing
        Dim lastDayOfMonth As New Date(CurrentDate.Year, CurrentDate.Month, Date.DaysInMonth(CurrentDate.Year, CurrentDate.Month))
        liveEmployees = liveEmployees.Where(Function(emp)
                                                If String.IsNullOrEmpty(emp.JoinedDate) Then Return True
                                                Dim jDate As Date
                                                If Date.TryParseExact(emp.JoinedDate, "dd-MM-yyyy", System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, jDate) Then
                                                    Return jDate.Date <= lastDayOfMonth.Date
                                                End If
                                                Return True
                                            End Function).ToList()

        ' Apply Exit Staff filter: If showing exit staff, only show those who exited in the viewed month/year
        If ShowExitStaff Then
            liveEmployees = liveEmployees.Where(Function(emp)
                                                    If emp.RelievedDate.HasValue Then
                                                        Return emp.RelievedDate.Value.Month = CurrentDate.Month AndAlso emp.RelievedDate.Value.Year = CurrentDate.Year
                                                    End If
                                                    Return False ' Should not happen for inactive staff, but safely handle it
                                                End Function).ToList()
        End If

        ' Apply branch filter using robust helper
        liveEmployees = BranchHelper.FilterEmployeesByBranch(liveEmployees, branchFilter)

        rptEmployees.DataSource = liveEmployees
        rptEmployees.DataBind()

        ' Update summary stats based on current filtered employees
        UpdateSummaryStats(liveEmployees)
    End Sub

    Public Function GetWFHCheckedAttr(empId As Object) As String
        If empId Is Nothing Then Return ""
        Dim idStr = empId.ToString().Trim()
        
        Dim context = System.Web.HttpContext.Current
        If context Is Nothing Then Return ""

        Dim wfhList As List(Of String) = Nothing
        If context.Items("WFHList") IsNot Nothing Then
            wfhList = CType(context.Items("WFHList"), List(Of String))
        Else
            Try
                Dim path As String = context.Server.MapPath("~/App_Data/WFHPermissions.json")
                If System.IO.File.Exists(path) Then
                    Dim json As String = System.IO.File.ReadAllText(path)
                    Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
                    Dim parsed = js.Deserialize(Of List(Of String))(json)
                    If parsed IsNot Nothing Then
                        wfhList = parsed.Select(Function(x) x.Trim()).ToList()
                    End If
                End If
            Catch
            End Try
            If wfhList Is Nothing Then wfhList = New List(Of String)()
            context.Items("WFHList") = wfhList
        End If

        If wfhList.Any(Function(x) x.Equals(idStr, StringComparison.OrdinalIgnoreCase)) Then
            Return "checked=""checked"""
        End If
        Return ""
    End Function

    Protected Sub rptEmployees_ItemDataBound(sender As Object, e As RepeaterItemEventArgs) Handles rptEmployees.ItemDataBound
        If e.Item.ItemType = ListItemType.Item OrElse e.Item.ItemType = ListItemType.AlternatingItem Then
            Dim emp = CType(e.Item.DataItem, Employee)
            Dim daysInMonth As Integer = Date.DaysInMonth(CurrentDate.Year, CurrentDate.Month)
            Dim today As Date = Date.Today
            Dim timeFilter As String = "Month"
            Dim diff As Integer = (7 + (today.DayOfWeek - DayOfWeek.Monday)) Mod 7
            Dim startOfWeek As Date = today.AddDays(-1 * diff).Date
            Dim endOfWeek As Date = startOfWeek.AddDays(6).Date

            ' Loop through all 31 days
            For day As Integer = 1 To 31
                ' Handle cell visibility (from second definition)
                Dim tdId As String = "tdDay" & day
                Dim td As HtmlTableCell = CType(e.Item.FindControl(tdId), HtmlTableCell)
                If td IsNot Nothing Then
                    If day > daysInMonth Then
                        td.Visible = False
                    Else
                        Dim dayDate As New Date(CurrentDate.Year, CurrentDate.Month, day)
                        Dim shouldShow As Boolean = True
                        If timeFilter = "Today" Then
                            shouldShow = (dayDate.Date = today.Date)
                        ElseIf timeFilter = "Week" Then
                            shouldShow = (dayDate.Date >= startOfWeek AndAlso dayDate.Date <= endOfWeek)
                        End If
                        td.Visible = shouldShow
                    End If
                End If

                ' Handle button state (from first definition)
                Dim btnId As String = "btnDay" & day
                Dim btn As LinkButton = CType(e.Item.FindControl(btnId), LinkButton)
                If btn IsNot Nothing Then
                    Dim cssClass = GetStatusCssClass(emp, day)
                    If cssClass.Contains("status-na") OrElse cssClass.Contains("status-blank") Then
                        btn.Enabled = False
                        btn.Style.Add("cursor", "default")
                        btn.Attributes.Add("onclick", "return false;")
                    End If
                End If
            Next
        End If
    End Sub


    Protected Sub ChangeMonth_Command(sender As Object, e As CommandEventArgs) Handles btnPrevMonth.Command, btnNextMonth.Command
        Dim delta As Integer = CInt(e.CommandArgument)
        CurrentDate = CurrentDate.AddMonths(delta)
        UpdateMonthDisplay()
        BindEmployeeRepeater(BranchHelper.GetBranch(Request))
    End Sub

    Protected Sub btnDownload_Click(sender As Object, e As EventArgs) Handles btnDownload.Click
        Dim dtMonth As Date = CurrentDate
        Dim builder As New System.Text.StringBuilder()

        ' Generate HTML structured for Excel to ensure PERFECT alignment and styling
        builder.AppendLine("<html xmlns:o=""urn:schemas-microsoft-com:office:office"" xmlns:x=""urn:schemas-microsoft-com:office:excel"" xmlns=""http://www.w3.org/TR/REC-html40"">")
        builder.AppendLine("<head><meta http-equiv=""Content-Type"" content=""text/html; charset=utf-8"">")
        builder.AppendLine("<style>")
        builder.AppendLine("  table { border-collapse: collapse; width: 100%; font-family: 'Segoe UI', Arial, sans-serif; }")
        builder.AppendLine("  th { background-color: #f8fafc; color: #1e293b; border: 1px solid #e2e8f0; padding: 12px 8px; font-weight: bold; text-align: center; }")
        builder.AppendLine("  td { border: 1px solid #e2e8f0; padding: 8px; text-align: left; mso-number-format:'\@'; }") ' mso-number-format:'\@' ensures text stays text
        builder.AppendLine("  .center { text-align: center; }")
        builder.AppendLine("  .status-present { color: #059669; font-weight: 600; }")
        builder.AppendLine("  .status-absent { color: #dc2626; font-weight: 600; }")
        builder.AppendLine("</style></head><body>")

        builder.AppendLine($"<h3>Attendance Report - {dtMonth:MMMM yyyy}</h3>")
        builder.AppendLine("<table>")
        builder.AppendLine("<thead><tr>")
        builder.AppendLine("<th>Employee ID</th>")
        builder.AppendLine("<th>Employee Name</th>")
        builder.AppendLine("<th>Date</th>")
        builder.AppendLine("<th>Status</th>")
        builder.AppendLine("<th>In Time</th>")
        builder.AppendLine("<th>Out Time</th>")
        builder.AppendLine("<th>Leave Reason</th>")
        builder.AppendLine("<th>Half Day Reason</th>")
        builder.AppendLine("<th>On Duty Purpose</th>")
        builder.AppendLine("</tr></thead><tbody>")

        Dim currentMonthRecords = AttendanceData.Where(Function(r) r.AttendanceDate.Year = dtMonth.Year AndAlso r.AttendanceDate.Month = dtMonth.Month).OrderBy(Function(r) r.AttendanceDate).ThenBy(Function(r) r.EmployeeId).ToList()

        For Each rec In currentMonthRecords
            Dim emp = Employees.FirstOrDefault(Function(em) em.Id = rec.EmployeeId)
            Dim empName = If(emp IsNot Nothing, emp.Name, "N/A")
            Dim statusCls = If(rec.Status.ToLower() = "present", "class='status-present center'", If(rec.Status.ToLower() = "absent", "class='status-absent center'", "class='center'"))

            builder.AppendLine("<tr>")
            builder.AppendLine($"<td>{rec.EmployeeId}</td>")
            builder.AppendLine($"<td>{empName}</td>")
            builder.AppendLine($"<td class='center'>{rec.AttendanceDate:dd-MM-yyyy}</td>")
            builder.AppendLine($"<td {statusCls}>{rec.Status.ToUpper()}</td>")
            builder.AppendLine($"<td class='center'>{TimeHelper.FormatTime12h(rec.InTime)}</td>")
            builder.AppendLine($"<td class='center'>{TimeHelper.FormatTime12h(rec.OutTime)}</td>")
            builder.AppendLine($"<td>{rec.LeaveReason}</td>")
            builder.AppendLine($"<td>{rec.HalfDayReason}</td>")
            builder.AppendLine($"<td>{rec.OnDutyPurpose}</td>")
            builder.AppendLine("</tr>")
        Next

        builder.AppendLine("</tbody></table></body></html>")

        Response.Clear()
        Response.Buffer = True
        Response.AddHeader("content-disposition", $"attachment;filename=Attendance_{dtMonth:yyyy_MM}.xls")
        Response.ContentType = "application/vnd.ms-excel"
        Response.Charset = "UTF-8"
        Response.Write(builder.ToString())
        Response.Flush()
        Response.End()
    End Sub

    Protected Sub btnUploadSubmit_Click(sender As Object, e As EventArgs)
        If fileUploadCsv.HasFile Then
            Try
                Dim successCount As Integer = 0
                Dim skipCount As Integer = 0

                Using reader As New System.IO.StreamReader(fileUploadCsv.PostedFile.InputStream)
                    Dim content As String = reader.ReadToEnd()
                    ' Handle various line endings (Windows/Unix/Mac)
                    Dim lines = content.Split({vbCrLf, vbCr, vbLf}, StringSplitOptions.RemoveEmptyEntries)

                    If lines.Length = 0 Then Throw New Exception("The CSV file is empty.")

                    ' Determine if first row is header
                    Dim startIndex = 0
                    If lines(0).ToLower().Contains("employeeid") OrElse lines(0).ToLower().Contains("empid") Then
                        startIndex = 1
                    End If

                    ' Load current employees to validate IDs
                    Dim validEmpIds = Employees.Select(Function(emp) emp.Id.ToLower()).ToList()

                    For i = startIndex To lines.Length - 1
                        Dim line = lines(i).Trim()
                        If String.IsNullOrEmpty(line) Then Continue For

                        ' Simple but more robust CSV split for basic quoted fields
                        Dim parts = System.Text.RegularExpressions.Regex.Split(line, ",(?=(?:[^""]*""[^""]*"")*[^""]*$)")

                        ' We need at least: ID, Name, Date, Status
                        If parts.Length >= 4 Then
                            Dim empId = parts(0).Trim().Replace("""", "")
                            Dim attDateStr = parts(2).Trim().Replace("""", "")
                            Dim statusStr = parts(3).Trim().Replace("""", "").ToLower()

                            ' Validate Employee ID
                            If Not validEmpIds.Contains(empId.ToLower()) Then
                                skipCount += 1
                                Continue For
                            End If

                            Dim attDate As Date
                            If Date.TryParse(attDateStr, attDate) Then
                                ' Atomic Update: Remove existing and add new
                                AttendanceData.RemoveAll(Function(r) r.EmployeeId.ToLower() = empId.ToLower() AndAlso r.AttendanceDate.Date = attDate.Date)

                                Dim newRec As New AttendanceRecord With {
                                    .EmployeeId = empId,
                                    .AttendanceDate = attDate.Date,
                                    .Status = statusStr
                                }

                                ' Optional fields
                                If parts.Length > 4 Then newRec.InTime = parts(4).Trim().Replace("""", "")
                                If parts.Length > 5 Then newRec.OutTime = parts(5).Trim().Replace("""", "")
                                If parts.Length > 6 Then newRec.LeaveReason = parts(6).Trim().Replace("""", "")
                                If parts.Length > 7 Then newRec.HalfDayReason = parts(7).Trim().Replace("""", "")
                                If parts.Length > 8 Then newRec.OnDutyPurpose = parts(8).Trim().Replace("""", "")

                                AttendanceData.Add(newRec)
                                successCount += 1
                            Else
                                skipCount += 1
                            End If
                        Else
                            skipCount += 1
                        End If
                    Next
                End Using

                If successCount > 0 Then
                    SaveDataToFile()
                    BindEmployeeRepeater(BranchHelper.GetBranch(Request))
                    pnlImportModal.Visible = False

                    Dim msg = $"Import complete! {successCount} records updated."
                    If skipCount > 0 Then msg &= $" ({skipCount} rows skipped due to invalid data)."
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "UploadSuccess", $"alert('{msg}');", True)
                Else
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "UploadWarning", "alert('No valid records were found in the CSV.');", True)
                End If

            Catch ex As Exception
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "UploadError", $"alert('Error processing CSV: {ex.Message}');", True)
            End Try
        End If
    End Sub

    Protected Sub btnOpenImportModal_Click(sender As Object, e As EventArgs)
        pnlImportModal.Visible = True
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowImportModal", "var m=document.getElementById('" & pnlImportModal.ClientID & "'); if(m)m.classList.add('show');", True)
    End Sub

    Protected Sub btnCloseImportModal_Click(sender As Object, e As EventArgs)
        pnlImportModal.Visible = False
    End Sub

    Protected Sub btnDownloadSample_Click(sender As Object, e As EventArgs)
        Dim builder As New System.Text.StringBuilder()
        ' Headers
        builder.AppendLine("EmployeeId,EmployeeName,Date,Status,InTime,OutTime,LeaveReason,HalfDayReason,OnDutyPurpose")

        ' Sample Row
        Dim sampleEmp = Employees.FirstOrDefault()
        Dim empId = If(sampleEmp IsNot Nothing, sampleEmp.Id, "EMP101")
        Dim empName = If(sampleEmp IsNot Nothing, sampleEmp.Name, "John Doe")
        Dim today = DateTime.Today.ToString("yyyy-MM-dd")

        builder.AppendLine($"{empId},{empName},{today},present,09:00,18:00,,,")

        Response.Clear()
        Response.Buffer = True
        Response.AddHeader("content-disposition", "attachment;filename=Attendance_Sample.csv")
        Response.ContentType = "text/csv"
        Response.Output.Write(builder.ToString())
        Response.Flush()
        Response.End()
    End Sub

    Public Function GetCellDisplayText(employeeItem As Object, day As Integer) As String
        Try
            Dim daysInMonth As Integer = Date.DaysInMonth(CurrentDate.Year, CurrentDate.Month)
            If day > daysInMonth Then Return String.Empty

            Dim emp As Employee = CType(employeeItem, Employee)
            Dim attendanceDate As New Date(CurrentDate.Year, CurrentDate.Month, day)
            Dim record As AttendanceRecord = AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = emp.Id AndAlso r.AttendanceDate.Date = attendanceDate.Date)
            Return GetCellDisplayText(record, attendanceDate, emp)
        Catch ex As Exception
        End Try
        Return (day).ToString()
    End Function

    Private Function GetCellDisplayText(record As AttendanceRecord, attendanceDate As Date, emp As Employee) As String
        Try
            ' Check for Holiday (Sunday or Registered)
            Dim holidayName As String = ""
            If attendanceDate.DayOfWeek = DayOfWeek.Sunday Then
                holidayName = "SUNDAY"
            Else
                Dim holidaysList = Holidays.GetSharedHolidays()
                If holidaysList IsNot Nothing Then
                    Dim empBranch = If(emp IsNot Nothing, If(emp.Branch IsNot Nothing, emp.Branch.Trim(), ""), "")
                    Dim holiday = holidaysList.FirstOrDefault(Function(h) attendanceDate.Date >= h.StartDate.Date AndAlso attendanceDate.Date <= h.EndDate.Date AndAlso (
                        h.BranchName.Equals("All Branches", StringComparison.OrdinalIgnoreCase) OrElse 
                        h.BranchName.Equals(empBranch, StringComparison.OrdinalIgnoreCase) OrElse 
                        (Not String.IsNullOrEmpty(h.BranchName) AndAlso h.BranchName.Split(","c).Any(Function(b) b.Trim().Equals(empBranch, StringComparison.OrdinalIgnoreCase)))
                    ))
                    If holiday IsNot Nothing Then holidayName = holiday.Name.ToUpper()
                End If
            End If

            If record IsNot Nothing AndAlso record.Status IsNot Nothing Then
                Dim status = record.Status.ToLower()

                ' If marked ABSENT but it's a holiday, show holiday instead
                If status = "absent" AndAlso Not String.IsNullOrEmpty(holidayName) Then
                    Return holidayName
                End If

                If status = "present" OrElse status = "halfday" OrElse status = "onduty" Then
                    Dim text As String = ""

                    ' Add status label for special cases like On Duty, WFH, or Permission
                    Dim isPermission = Not String.IsNullOrEmpty(record.PermissionHours)
                    If isPermission Then
                        text &= "<span style='display:block; font-weight:800; font-size:8px; margin-bottom:2px; color:#ffffff;'>PERMISSION</span>"
                    ElseIf status = "present" AndAlso record.IsWorkFromHome Then
                        text &= "<span style='display:block; font-weight:800; font-size:8px; margin-bottom:2px;'>WFH</span>"
                    ElseIf status = "onduty" Then
                        text &= "<span style='display:block; font-weight:800; font-size:8px; margin-bottom:2px;'>ON DUTY</span>"
                    End If

                    If HasPunchValue(record.InTime) Then
                        Dim isLate As Boolean = TimeHelper.IsLateWithShift(record.InTime, If(emp IsNot Nothing, emp.Shift, ""), attendanceDate, record.PermissionHours, record.EmployeeId)
                        Dim lateStyle As String = If(isLate, " style='color: #ef4444; font-weight: 700;'", "")
                        text &= "<span class='time-row'><b>IN:</b> <span" & lateStyle & ">" & TimeHelper.FormatTime12h(record.InTime) & "</span></span>"
                    End If

                    If HasPunchValue(record.LunchStartTime) OrElse HasPunchValue(record.LunchEndTime) Then
                        text &= "<span class='time-row'><b>L:</b> " & If(Not HasPunchValue(record.LunchStartTime), "?", TimeHelper.FormatTime12h(record.LunchStartTime)) & "-" & If(Not HasPunchValue(record.LunchEndTime), "?", TimeHelper.FormatTime12h(record.LunchEndTime)) & "</span>"
                    End If

                    If HasPunchValue(record.OutTime) Then text &= "<span class='time-row'><b>OUT:</b> " & TimeHelper.FormatTime12h(record.OutTime) & "</span>"

                    If String.IsNullOrEmpty(text) Then 
                        If isPermission Then Return "PERMISSION"
                        Return record.Status.ToUpper()
                    End If
                    Return text
                Else
                    Return record.Status.ToUpper()
                End If
            Else
                ' No record case
                ' NEW LOGIC: Check joining date context FIRST (even before holidays)
                If IsBeforeJoiningMonth(emp, attendanceDate) Then
                    Return "" ' Completely blank for months before they joined
                ElseIf IsBeforeJoiningDate(emp, attendanceDate) Then
                    Return "N/A" ' N/A for days before joining in the same month
                End If

                If Not String.IsNullOrEmpty(holidayName) Then
                    Return holidayName
                End If

                ' NEW LOGIC: Check joining date context
                If IsBeforeJoiningMonth(emp, attendanceDate) Then
                    Return "" ' Completely blank for months before they joined
                ElseIf IsBeforeJoiningDate(emp, attendanceDate) Then
                    Return "N/A" ' N/A for days before joining in the same month
                End If

                If attendanceDate.Date < DateTime.Today.Date Then
                    Return "ABSENT"
                End If
            End If
        Catch ex As Exception
        End Try
        Return ""
    End Function

    Private Function IsBeforeJoiningMonth(emp As Employee, attendanceDate As Date) As Boolean
        If emp Is Nothing OrElse String.IsNullOrEmpty(emp.JoinedDate) Then Return False
        Try
            Dim jDate As Date
            If Date.TryParseExact(emp.JoinedDate, "dd-MM-yyyy", System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, jDate) Then
                Dim viewedMonth = New Date(attendanceDate.Year, attendanceDate.Month, 1)
                Dim joinedMonth = New Date(jDate.Year, jDate.Month, 1)
                Return viewedMonth < joinedMonth
            End If
        Catch
        End Try
        Return False
    End Function

    Private Function IsBeforeJoiningDate(emp As Employee, attendanceDate As Date) As Boolean
        If emp Is Nothing OrElse String.IsNullOrEmpty(emp.JoinedDate) Then Return False
        Try
            Dim joinDate As Date
            If Date.TryParseExact(emp.JoinedDate, "dd-MM-yyyy", System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, joinDate) Then
                Return attendanceDate.Date < joinDate.Date
            End If
        Catch
        End Try
        Return False
    End Function

    Public Function GetStatusCssClass(employeeItem As Object, day As Integer) As String
        Try
            Dim daysInMonth As Integer = Date.DaysInMonth(CurrentDate.Year, CurrentDate.Month)
            If day > daysInMonth Then Return String.Empty

            Dim emp As Employee = CType(employeeItem, Employee)
            Dim attendanceDate As New Date(CurrentDate.Year, CurrentDate.Month, day)
            Dim record As AttendanceRecord = AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = emp.Id AndAlso r.AttendanceDate.Date = attendanceDate.Date)
            Return GetStatusCssClass(record, attendanceDate, emp)
        Catch ex As Exception
        End Try
        Return String.Empty
    End Function

    Private Function GetStatusCssClass(record As AttendanceRecord, attendanceDate As Date, emp As Employee) As String
        Try
            ' 1. Determine if holiday
            Dim isHoliday As Boolean = (attendanceDate.DayOfWeek = DayOfWeek.Sunday)
            If Not isHoliday Then
                Dim holidaysList = Holidays.GetSharedHolidays()
                If holidaysList IsNot Nothing Then
                    Dim empBranch = If(emp IsNot Nothing, If(emp.Branch IsNot Nothing, emp.Branch.Trim(), ""), "")
                    isHoliday = holidaysList.Any(Function(h) attendanceDate.Date >= h.StartDate.Date AndAlso attendanceDate.Date <= h.EndDate.Date AndAlso (
                        h.BranchName.Equals("All Branches", StringComparison.OrdinalIgnoreCase) OrElse 
                        h.BranchName.Equals(empBranch, StringComparison.OrdinalIgnoreCase) OrElse 
                        (Not String.IsNullOrEmpty(h.BranchName) AndAlso h.BranchName.Split(","c).Any(Function(b) b.Trim().Equals(empBranch, StringComparison.OrdinalIgnoreCase) OrElse b.Trim().StartsWith(empBranch, StringComparison.OrdinalIgnoreCase) OrElse empBranch.StartsWith(b.Trim().Split(" "c)(0), StringComparison.OrdinalIgnoreCase)))
                    ))
                End If
            End If

            If record IsNot Nothing Then
                Dim status = record.Status.ToLower()
                ' If marked ABSENT but it's a holiday, show holiday CSS
                If status = "absent" AndAlso isHoliday Then
                    Return "status-holiday"
                End If
                If Not String.IsNullOrEmpty(record.PermissionHours) Then
                    Return "status-permission"
                End If
                ' WFH: present + IsWorkFromHome flag
                If status = "present" AndAlso record.IsWorkFromHome Then
                    Return "status-wfh"
                End If
                Return "status-" + NormalizeAttendanceStatusCss(status)
            Else
                ' No record case
                ' NEW LOGIC: Check joining date context for CSS FIRST
                If IsBeforeJoiningMonth(emp, attendanceDate) Then
                    Return "status-blank"
                ElseIf IsBeforeJoiningDate(emp, attendanceDate) Then
                    Return "status-na"
                End If

                If isHoliday Then
                    Return "status-holiday"
                End If

                If attendanceDate.Date < DateTime.Today.Date Then
                    ' Past day with no record -> Persistent status-absent
                    Return "status-absent"
                ElseIf (attendanceDate.Date = DateTime.Today.Date) Then
                    ' Threshold detection for Auto-Absent: 10:30 AM
                    If DateTime.Now.TimeOfDay > New TimeSpan(10, 30, 0) Then
                        Return "status-absent"
                    End If
                End If
            End If
            Return ""
        Catch
            Return ""
        End Try
    End Function

    Private Shared Function NormalizeAttendanceStatusCss(status As String) As String
        Dim clean = If(status, "").Trim().ToLowerInvariant().Replace(" ", "").Replace("-", "")
        Select Case clean
            Case "onduty"
                Return "onduty"
            Case "halfday"
                Return "halfday"
            Case "compoff", "compoffleave"
                Return "compoff"
            Case "wfh", "workfromhome"
                Return "wfh"
            Case "cl", "casualleave"
                Return "cl"
            Case "permission"
                Return "permission"
            Case "present", "absent", "leave"
                Return clean
            Case Else
                Return clean
        End Select
    End Function

    Public Function GetStatusText(employeeItem As Object, day As Integer) As String
        Try
            Dim daysInMonth As Integer = Date.DaysInMonth(CurrentDate.Year, CurrentDate.Month)
            If day > daysInMonth Then Return String.Empty

            Dim emp As Employee = CType(employeeItem, Employee)
            Dim attendanceDate As New Date(CurrentDate.Year, CurrentDate.Month, day)
            
            ' 1. Check for holiday
            Dim holidayName As String = ""
            Dim holidaysList = Holidays.GetSharedHolidays()
            If holidaysList IsNot Nothing Then
                Dim empBranch = If(emp IsNot Nothing, If(emp.Branch IsNot Nothing, emp.Branch.Trim(), ""), "")
                Dim holiday = holidaysList.FirstOrDefault(Function(h) attendanceDate.Date >= h.StartDate.Date AndAlso attendanceDate.Date <= h.EndDate.Date AndAlso (
                    h.BranchName.Equals("All Branches", StringComparison.OrdinalIgnoreCase) OrElse 
                    h.BranchName.Equals(empBranch, StringComparison.OrdinalIgnoreCase) OrElse 
                    (Not String.IsNullOrEmpty(h.BranchName) AndAlso h.BranchName.Split(","c).Any(Function(b) b.Trim().Equals(empBranch, StringComparison.OrdinalIgnoreCase) OrElse b.Trim().StartsWith(empBranch, StringComparison.OrdinalIgnoreCase) OrElse empBranch.StartsWith(b.Trim().Split(" "c)(0), StringComparison.OrdinalIgnoreCase)))
                ))
                If holiday IsNot Nothing Then holidayName = holiday.Name
            End If
            
            If attendanceDate.DayOfWeek = DayOfWeek.Sunday AndAlso String.IsNullOrEmpty(holidayName) Then
                holidayName = "Sunday"
            End If

            Dim record As AttendanceRecord = AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = emp.Id AndAlso r.AttendanceDate.Date = attendanceDate.Date)

            If record IsNot Nothing Then
                Dim status = record.Status.ToLower()
                If (status = "absent" OrElse status = "auto-absent") AndAlso Not String.IsNullOrEmpty(holidayName) Then
                    Return holidayName.ToUpper()
                End If
                Return record.Status.ToUpper()
            Else
                If Not String.IsNullOrEmpty(holidayName) Then
                    Return holidayName.ToUpper()
                End If
                
                ' No record case
                If IsBeforeJoiningMonth(emp, attendanceDate) OrElse IsBeforeJoiningDate(emp, attendanceDate) Then
                    Return String.Empty
                End If
                
                If attendanceDate.Date < DateTime.Today.Date Then
                    Return "ABSENT"
                End If
            End If
        Catch ex As Exception
        End Try
        Return String.Empty
    End Function

    Public Function GetAvatarHtml(photoPath As Object, initials As Object) As String
        Dim path As String = Convert.ToString(photoPath)
        If Not String.IsNullOrEmpty(path) Then
            Try
                Dim localPath = Server.MapPath("~/" & path)
                If System.IO.File.Exists(localPath) Then
                    Return String.Format("<img src='{0}' style='width:100%; height:100%; object-fit:cover;' />", ResolveUrl("~/" & path))
                End If
            Catch
            End Try
        End If
        Return Convert.ToString(initials)
    End Function

    Public Function GetShiftTime(shiftStr As Object) As String
        Dim s As String = If(shiftStr Is Nothing, "", shiftStr.ToString())
        If String.IsNullOrEmpty(s) Then Return "-"
        
        ' If format is "Shift A (09:30 AM - 06:30 PM)", extract between parentheses
        If s.Contains("(") AndAlso s.Contains(")") Then
            Dim startIdx As Integer = s.IndexOf("(") + 1
            Dim endIdx As Integer = s.LastIndexOf(")")
            If endIdx > startIdx Then
                Return s.Substring(startIdx, endIdx - startIdx)
            End If
        End If
        
        Return s
    End Function

    Protected Sub OpenModal_Command(sender As Object, e As CommandEventArgs) Handles rptEmployees.ItemCommand
        If e.CommandName = "OpenModal" Then
            Dim args As String() = e.CommandArgument.ToString().Split(";"c)
            ActiveEmployeeId = args(0)
            ActiveDay = CInt(args(1))

            Dim selectedDate As New Date(CurrentDate.Year, CurrentDate.Month, ActiveDay)

            If selectedDate.Date > DateTime.Today.Date Then
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "FutureDateAlert", "showCustomPopup('Cannot mark attendance for future dates.');", True)
                Return
            End If

            Dim record As AttendanceRecord = AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso r.AttendanceDate.Date = selectedDate.Date)

            Dim employee As Employee = Employees.FirstOrDefault(Function(emp) emp.Id = ActiveEmployeeId)
            If employee IsNot Nothing Then
                lblModalSubtitle.Text = $"For {employee.Name} on {selectedDate:dd-MM-yyyy}"
            End If

            ' ── Save WFH permission server-side immediately (most reliable path) ──
            Dim isWFHChecked As Boolean = (hfIsWFH IsNot Nothing AndAlso hfIsWFH.Value = "1")
            SetEmployeeWFHPermission(ActiveEmployeeId, selectedDate, isWFHChecked)

            PopulateModalData(ActiveEmployeeId, selectedDate)
            pnlModalOverlay.Visible = True

            ' Check if record already has punched times — if so, start in view mode
            Dim hasTimes As Boolean = False
            If record IsNot Nothing Then
                hasTimes = (
                    HasPunchValue(record.InTime) OrElse
                    HasPunchValue(record.OutTime) OrElse
                    HasPunchValue(record.LunchStartTime) OrElse
                    HasPunchValue(record.LunchEndTime)
                )
            End If

            If hasTimes Then
                ' Populate view labels
                lblViewInTime.Text = TimeHelper.FormatTime12h(If(String.IsNullOrEmpty(record.InTime), "--:--", record.InTime))
                lblViewInLocation.Text = If(String.IsNullOrEmpty(record.InLocation), "No Location", record.InLocation)

                lblViewLunchIn.Text = TimeHelper.FormatTime12h(If(String.IsNullOrEmpty(record.LunchStartTime), "--:--", record.LunchStartTime))
                lblViewLunchInLocation.Text = If(String.IsNullOrEmpty(record.LunchInLocation), "No Location", record.LunchInLocation)

                lblViewLunchOut.Text = TimeHelper.FormatTime12h(If(String.IsNullOrEmpty(record.LunchEndTime), "--:--", record.LunchEndTime))
                lblViewLunchOutLocation.Text = If(String.IsNullOrEmpty(record.LunchOutLocation), "No Location", record.LunchOutLocation)

                lblViewOutTime.Text = TimeHelper.FormatTime12h(If(String.IsNullOrEmpty(record.OutTime), "--:--", record.OutTime))
                lblViewOutLocation.Text = If(String.IsNullOrEmpty(record.OutLocation), "No Location", record.OutLocation)
                pnlViewSummary.Visible = True
            Else
                pnlViewSummary.Visible = False
            End If

            ' Always show edit section and save button for admin to allow corrections
            Dim isWFH As Boolean = (hfIsWFH IsNot Nothing AndAlso hfIsWFH.Value = "1")
            Dim showWFHScript As String = "showWFHButtons(" & If(isWFH, "true", "false") & ");"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowModal",
                "var m=document.getElementById('" & pnlModalOverlay.ClientID & "'); if(m) { m.classList.remove('hiding'); m.classList.add('show'); }" &
                "var es=document.getElementById('editSection'); if(es)es.style.display='';" &
                "var sb=document.getElementById('" & btnSaveAttendance.ClientID & "'); if(sb)sb.style.display='';" &
                showWFHScript,
                True)
        End If
    End Sub

    Private Sub PopulateModalData(employeeId As String, selectedDate As Date)
        Dim record As AttendanceRecord = AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = employeeId AndAlso r.AttendanceDate.Date = selectedDate.Date)

        btnStatusPresent.CssClass = btnStatusPresent.CssClass.Replace(" active", "").Trim()
        btnStatusAbsent.CssClass = btnStatusAbsent.CssClass.Replace(" active", "").Trim()
        btnStatusLeave.CssClass = btnStatusLeave.CssClass.Replace(" active", "").Trim()
        btnStatusHalfDay.CssClass = btnStatusHalfDay.CssClass.Replace(" active", "").Trim()
        btnStatusOnDuty.CssClass = btnStatusOnDuty.CssClass.Replace(" active", "").Trim()
        btnStatusNA.CssClass = btnStatusNA.CssClass.Replace(" active", "").Trim()

        txtInTime.Text = String.Empty
        txtOutTime.Text = String.Empty
        txtLeaveReason.Text = String.Empty
        txtHalfDayReason.Text = String.Empty
        ddlOnDutyPurpose.SelectedIndex = 0
        ddlOnDutyReason.SelectedIndex = 0
        txtLeaveFromDate.Text = String.Empty
        txtLeaveToDate.Text = String.Empty
        txtFromPlace.Text = String.Empty
        txtToPlace.Text = String.Empty
        
        ' Fetch RequestNo if empty
        Dim currentReqNo As String = If(record IsNot Nothing, record.RequestNo, "")
        If String.IsNullOrEmpty(currentReqNo) Then
            currentReqNo = TryFetchRequestNo(employeeId, selectedDate)
        End If
        txtRequestNo.Text = currentReqNo
        'txtExpenseTransportDetails.Text = String.Empty
        'txtExpenseTransportAmount.Text = String.Empty
        'txtExpenseAccommodationDetails.Text = String.Empty
        'txtExpenseAccommodationAmount.Text = String.Empty
        'txtExpenseFoodDetails.Text = String.Empty
        'txtExpenseFoodAmount.Text = String.Empty
        'txtExpenseMiscellaneousDetails.Text = String.Empty
        'txtExpenseMiscellaneousAmount.Text = String.Empty
        'txtReimbursementAmount.Text = "0.00"
        'txtReimbursementReceivedFrom.Text = String.Empty
        'txtReimbursementPaymentDate.Text = String.Empty
        'ddlReimbursementPaymentMode.SelectedIndex = 0
        txtLunchEndTime.Text = String.Empty

        lblViewInLocation.Text = "No Location"
        lblViewLunchInLocation.Text = "No Location"
        lblViewLunchOutLocation.Text = "No Location"
        lblViewOutLocation.Text = "No Location"

        Dim statusToSet As String = "present"
        If record IsNot Nothing Then
            Dim recStatus = record.Status.ToLower()
            If recStatus = "present" AndAlso record.IsWorkFromHome Then
                ' This record was saved as WFH (present + WFH flag)
                statusToSet = "wfh"
            Else
                statusToSet = recStatus
            End If
        End If

        If record IsNot Nothing Then

            Dim inTemp As Date
            Dim outTemp As Date
            If HasPunchValue(record.InTime) AndAlso Date.TryParse(record.InTime, inTemp) Then
                txtInTime.Text = inTemp.ToString("HH:mm")
            End If

            If HasPunchValue(record.OutTime) AndAlso Date.TryParse(record.OutTime, outTemp) Then
                txtOutTime.Text = outTemp.ToString("HH:mm")
            End If
            If HasPunchValue(record.LunchStartTime) Then txtLunchStartTime.Text = record.LunchStartTime
            If HasPunchValue(record.LunchEndTime) Then txtLunchEndTime.Text = record.LunchEndTime
            txtLeaveReason.Text = record.LeaveReason
            If record.LeaveFromDate.HasValue Then txtLeaveFromDate.Text = record.LeaveFromDate.Value.ToString("yyyy-MM-dd")
            If record.LeaveToDate.HasValue Then txtLeaveToDate.Text = record.LeaveToDate.Value.ToString("yyyy-MM-dd")
            txtHalfDayReason.Text = record.HalfDayReason
            If Not String.IsNullOrEmpty(record.OnDutyPurpose) AndAlso ddlOnDutyPurpose.Items.FindByValue(record.OnDutyPurpose) IsNot Nothing Then
                ddlOnDutyPurpose.SelectedValue = record.OnDutyPurpose
            End If
            If Not String.IsNullOrEmpty(record.OnDutyReason) AndAlso ddlOnDutyReason.Items.FindByValue(record.OnDutyReason) IsNot Nothing Then
                ddlOnDutyReason.SelectedValue = record.OnDutyReason
            End If
            txtFromPlace.Text = record.OnDutyFromPlace
            txtToPlace.Text = record.OnDutyToPlace
            'txtExpenseTransportDetails.Text = record.ExpenseTransportDetails
            'txtExpenseTransportAmount.Text = record.ExpenseTransportAmount.ToString()
            'txtExpenseAccommodationDetails.Text = record.ExpenseAccommodationDetails
            'txtExpenseAccommodationAmount.Text = record.ExpenseAccommodationAmount.ToString()
            'txtExpenseFoodDetails.Text = record.ExpenseFoodDetails
            'txtExpenseFoodAmount.Text = record.ExpenseFoodAmount.ToString()
            'txtExpenseMiscellaneousDetails.Text = record.ExpenseMiscellaneousDetails
            'txtExpenseMiscellaneousAmount.Text = record.ExpenseMiscellaneousAmount.ToString()
            'txtReimbursementAmount.Text = record.ReimbursementAmount.ToString("N2")
            'txtReimbursementReceivedFrom.Text = record.ReimbursementReceivedFrom
            'If record.ReimbursementPaymentDate.HasValue Then txtReimbursementPaymentDate.Text = record.ReimbursementPaymentDate.Value.ToString("yyyy-MM-dd")
            'If Not String.IsNullOrEmpty(record.ReimbursementPaymentMode) AndAlso ddlReimbursementPaymentMode.Items.FindByValue(record.ReimbursementPaymentMode) IsNot Nothing Then
            '    ddlReimbursementPaymentMode.SelectedValue = record.ReimbursementPaymentMode
            'End If
        End If

        Select Case statusToSet
            Case "present"
                btnStatusPresent.CssClass &= " active"
            Case "absent"
                btnStatusAbsent.CssClass &= " active"
            Case "leave"
                btnStatusLeave.CssClass &= " active"
            Case "halfday"
                btnStatusHalfDay.CssClass &= " active"
            Case "onduty"
                btnStatusOnDuty.CssClass &= " active"
            Case "na"
                btnStatusNA.CssClass &= " active"
            Case "wfh"
                If btnStatusWFH IsNot Nothing Then btnStatusWFH.CssClass &= " active"
        End Select
        ShowActiveStatusSection(statusToSet)
    End Sub

    Protected Sub SetStatus_Command(sender As Object, e As CommandEventArgs) Handles btnStatusPresent.Command, btnStatusAbsent.Command, btnStatusLeave.Command, btnStatusHalfDay.Command, btnStatusOnDuty.Command, btnStatusNA.Command, btnStatusWFH.Command
        btnStatusPresent.CssClass = btnStatusPresent.CssClass.Replace(" active", "").Trim()
        btnStatusAbsent.CssClass = btnStatusAbsent.CssClass.Replace(" active", "").Trim()
        btnStatusLeave.CssClass = btnStatusLeave.CssClass.Replace(" active", "").Trim()
        btnStatusHalfDay.CssClass = btnStatusHalfDay.CssClass.Replace(" active", "").Trim()
        btnStatusOnDuty.CssClass = btnStatusOnDuty.CssClass.Replace(" active", "").Trim()
        btnStatusNA.CssClass = btnStatusNA.CssClass.Replace(" active", "").Trim()
        If btnStatusWFH IsNot Nothing Then btnStatusWFH.CssClass = btnStatusWFH.CssClass.Replace(" active", "").Trim()

        CType(sender, LinkButton).CssClass &= " active"

        Dim status As String = e.CommandArgument.ToString()
        ShowActiveStatusSection(status)
        pnlModalOverlay.Visible = True
        Dim isWFH As Boolean = (hfIsWFH IsNot Nothing AndAlso hfIsWFH.Value = "1")
        Dim showWFHScript As String = "showWFHButtons(" & If(isWFH, "true", "false") & ");"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowModal", "var m = document.getElementById('" & pnlModalOverlay.ClientID & "'); if(m) m.classList.add('show');" & showWFHScript, True)
    End Sub

    Private Sub ShowActiveStatusSection(status As String)
        pnlSectionTime.Visible = False
        pnlSectionLeave.Visible = False
        pnlSectionHalfDay.Visible = False
        pnlSectionOnDuty.Visible = False

        Select Case status.ToLower()
            Case "present", "absent"
                pnlSectionTime.Visible = True
            Case "leave"
                pnlSectionLeave.Visible = True
            Case "halfday"
                pnlSectionTime.Visible = True
                pnlSectionHalfDay.Visible = True
            Case "onduty"
                pnlSectionTime.Visible = True
                pnlSectionOnDuty.Visible = True
            Case "wfh"
                pnlSectionTime.Visible = True
        End Select
    End Sub

    Protected Sub btnCancelModal_Click(sender As Object, e As EventArgs)
        If pnlModalOverlay IsNot Nothing Then
            pnlModalOverlay.Visible = False
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "HideModal", "var m = document.getElementById('" & pnlModalOverlay.ClientID & "'); if(m) m.classList.remove('show');", True)
        End If
        ' Refresh the grid on every modal close to be sure
        BindEmployeeRepeater(BranchHelper.GetBranch(Request))
    End Sub

    Protected Sub btnSaveAttendance_Click(sender As Object, e As EventArgs) Handles btnSaveAttendance.Click
        SyncLock GetType(Attendance)
            If String.IsNullOrEmpty(ActiveEmployeeId) OrElse ActiveDay = 0 Then Return

            Dim selectedDate As New Date(CurrentDate.Year, CurrentDate.Month, ActiveDay)
            Dim record As AttendanceRecord = AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso r.AttendanceDate.Date = selectedDate.Date)

            Dim currentStatus As String = "present"
            If btnStatusAbsent.CssClass.Contains("active") Then
                currentStatus = "absent"
            ElseIf btnStatusLeave.CssClass.Contains("active") Then
                currentStatus = "leave"
            ElseIf btnStatusHalfDay.CssClass.Contains("active") Then
                currentStatus = "halfday"
            ElseIf btnStatusOnDuty.CssClass.Contains("active") Then
                currentStatus = "onduty"
            ElseIf btnStatusWFH IsNot Nothing AndAlso btnStatusWFH.CssClass.Contains("active") Then
                currentStatus = "wfh"
            End If

            ' Remove any existing records for this day/employee to clear out duplicates loaded from old JSON
            AttendanceData.RemoveAll(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso r.AttendanceDate.Date = selectedDate.Date)

            If record Is Nothing Then
                record = New AttendanceRecord With {.EmployeeId = ActiveEmployeeId, .AttendanceDate = selectedDate}
            End If

            ' Always add the single, unified record
            AttendanceData.Add(record)

            record.Status = currentStatus
            Dim inTimeValue As Date
            Dim outTimeValue As Date
            Dim hasInTimeInput As Boolean = Not String.IsNullOrWhiteSpace(txtInTime.Text)

            ' AUTO STATUS OVERRIDE LOGIC
            ' If the employee came to work (has InTime), automatically convert 'leave', 'absent', etc to 'present'
            If hasInTimeInput AndAlso (currentStatus = "leave" OrElse currentStatus = "absent" OrElse currentStatus = "cl" OrElse currentStatus = "compoff" OrElse currentStatus = "compoffleave" OrElse currentStatus = "na") Then
                currentStatus = "present"
                record.Status = "present"
                ' Clear out the leave reasons since they came to work
                record.LeaveReason = ""
                record.LeaveFromDate = Nothing
                record.LeaveToDate = Nothing
            End If

            If (currentStatus = "present" OrElse currentStatus = "wfh") AndAlso Not hasInTimeInput Then
                currentStatus = "absent"
                record.Status = "absent"
            End If

            If hasInTimeInput Then
                If Date.TryParse(txtInTime.Text, inTimeValue) Then
                    ' Only store InTime if status is NOT absent
                    If currentStatus <> "absent" Then
                        record.InTime = inTimeValue.ToString("hh:mm tt")
                    End If
                Else
                    If currentStatus <> "absent" Then
                        record.InTime = txtInTime.Text.Trim()
                    End If
                End If
            End If

            ' If status is absent, force clear In/Out times regardless
            If currentStatus = "absent" Then
                record.InTime = "-"
                record.OutTime = "-"
                record.LunchStartTime = ""
                record.LunchEndTime = ""
            End If

            If currentStatus <> "absent" AndAlso Not String.IsNullOrWhiteSpace(txtOutTime.Text) Then
                If Date.TryParse(txtOutTime.Text, outTimeValue) Then
                    record.OutTime = outTimeValue.ToString("hh:mm tt")
                    
                    ' Automatic Half Day Calculation for afternoon early departure
                    Try
                        Dim employee As Employee = Employees.FirstOrDefault(Function(emp) emp.Id = ActiveEmployeeId)
                        Dim shiftText As String = If(employee IsNot Nothing, employee.Shift, "")
                        If TimeHelper.IsEarlyDeparture(record.OutTime, shiftText) Then
                            currentStatus = "halfday"
                            record.Status = "halfday"
                            record.HalfDayReason = "Early Departure (Auto)"
                            
                            Dim currentUserId = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString(), "Admin"))
                            record.ApprovedBy = UserHelper.GetAdminDisplayName(currentUserId)
                            record.ApprovedAt = DateTime.Now.ToString("dd-MM-yyyy HH:mm")
                        End If
                    Catch
                    End Try
                Else
                    record.OutTime = txtOutTime.Text.Trim()
                End If
            End If

            record.LeaveReason = txtLeaveReason.Text
            Dim leaveFrom As Date
            Dim leaveTo As Date
            If Date.TryParse(txtLeaveFromDate.Text, leaveFrom) Then record.LeaveFromDate = leaveFrom Else record.LeaveFromDate = Nothing
            If Date.TryParse(txtLeaveToDate.Text, leaveTo) Then record.LeaveToDate = leaveTo Else record.LeaveToDate = Nothing
            record.HalfDayReason = txtHalfDayReason.Text
            record.OnDutyPurpose = ddlOnDutyPurpose.SelectedValue
            record.OnDutyReason = ddlOnDutyReason.SelectedValue
            record.OnDutyFromPlace = txtFromPlace.Text
            record.OnDutyToPlace = txtToPlace.Text
            record.RequestNo = txtRequestNo.Text.Trim()
            ' Save WFH flag: if status is wfh, set IsWorkFromHome = True
            record.IsWorkFromHome = (currentStatus = "wfh")
            ' If WFH, treat as present for payroll purposes
            If currentStatus = "wfh" Then record.Status = "present"

            If currentStatus <> "absent" AndAlso Not String.IsNullOrEmpty(txtLunchStartTime.Text) Then record.LunchStartTime = TimeHelper.FormatTime12h(txtLunchStartTime.Text)
            If currentStatus <> "absent" AndAlso Not String.IsNullOrEmpty(txtLunchEndTime.Text) Then record.LunchEndTime = TimeHelper.FormatTime12h(txtLunchEndTime.Text)

            ' --- Face Recognition Check ---
            Dim newDescriptor = hfFaceDescriptor.Value
            If Not String.IsNullOrEmpty(newDescriptor) Then
                Dim currentDay = record.AttendanceDate
                Dim matchesOther = AttendanceData.Where(Function(a) a.AttendanceDate = currentDay AndAlso a.EmployeeId <> record.EmployeeId AndAlso Not String.IsNullOrEmpty(a.FaceDescriptor)).ToList()

                For Each other In matchesOther
                    If IsFaceMatch(newDescriptor, other.FaceDescriptor) Then
                        Dim otherEmp = Employees.FirstOrDefault(Function(emp) emp.Id = other.EmployeeId)
                        Dim otherName = If(otherEmp IsNot Nothing, otherEmp.Name, "another person")
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "FaceMatchError", $"alert('ACCESS DENIED: Face already attendance potachunu for {otherName.Replace("'", "\'")} today.'); stopCamera();", True)
                        Return
                    End If
                Next
                record.FaceDescriptor = newDescriptor
            End If
            ' ------------------------------

            SaveDataToFile()

            Response.Redirect(Request.RawUrl, False)
            Context.ApplicationInstance.CompleteRequest()
            Return
        End SyncLock
    End Sub




    Protected Sub btnResetField_Click(sender As Object, e As EventArgs)
        Try
            Dim field As String = CType(sender, LinkButton).CommandArgument
            Dim selectedDate As New Date(CurrentDate.Year, CurrentDate.Month, ActiveDay)
            Dim record = AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso r.AttendanceDate.Date = selectedDate.Date)

            If record IsNot Nothing Then
                Select Case field
                    Case "InTime"
                        record.Status = "absent"
                        record.InTime = "-"
                        record.OutTime = "-"
                        record.LunchStartTime = ""
                        record.LunchEndTime = ""
                        record.InLocation = ""
                        record.OutLocation = ""
                        record.LunchInLocation = ""
                        record.LunchOutLocation = ""
                        record.IsWorkFromHome = False
                    Case "LunchIn"
                        record.LunchStartTime = ""
                        record.LunchInLocation = ""
                    Case "LunchOut"
                        record.LunchEndTime = ""
                        record.LunchOutLocation = ""
                    Case "OutTime"
                        record.OutTime = ""
                        record.OutLocation = ""
                End Select

                SaveDataToFile()

                Response.Redirect(Request.RawUrl, False)
                Context.ApplicationInstance.CompleteRequest()
                Return

                ' Check if any punch time still exists
                Dim hasTimes As Boolean = (
                    HasPunchValue(record.InTime) OrElse
                    HasPunchValue(record.OutTime) OrElse
                    HasPunchValue(record.LunchStartTime) OrElse
                    HasPunchValue(record.LunchEndTime)
                )

                If Not hasTimes Then
                    ' If all cleared, just show the edit panel
                    pnlViewSummary.Visible = False
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowEdit",
                        "var es=document.getElementById('editSection'); if(es)es.style.display=''; " &
                        "var sb=document.getElementById('" & btnSaveAttendance.ClientID & "'); if(sb)sb.style.display='';", True)
                Else
                    ' Refresh specific labels in view
                    lblViewInTime.Text = If(String.IsNullOrEmpty(record.InTime), "--:--", TimeHelper.FormatTime12h(record.InTime))
                    lblViewLunchIn.Text = If(String.IsNullOrEmpty(record.LunchStartTime), "--:--", TimeHelper.FormatTime12h(record.LunchStartTime))
                    lblViewLunchOut.Text = If(String.IsNullOrEmpty(record.LunchEndTime), "--:--", TimeHelper.FormatTime12h(record.LunchEndTime))
                    lblViewOutTime.Text = If(String.IsNullOrEmpty(record.OutTime), "--:--", TimeHelper.FormatTime12h(record.OutTime))
                End If

                BindEmployeeRepeater(BranchHelper.GetBranch(Request))
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "FieldResetSuccess", $"alert('{field} has been cleared.');", True)
            End If
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ResetError", "alert('Error resetting field.');", True)
        End Try
    End Sub

    ' Helper to check if two face descriptors are similar (Euclidean distance < 0.5)
    Private Function IsFaceMatch(desc1Json As String, desc2Json As String) As Boolean
        Try
            Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
            Dim d1 = serializer.Deserialize(Of Double())(desc1Json)
            Dim d2 = serializer.Deserialize(Of Double())(desc2Json)
            If d1 Is Nothing OrElse d2 Is Nothing OrElse d1.Length <> d2.Length Then Return False

            Dim sumSq As Double = 0
            For i As Integer = 0 To d1.Length - 1
                sumSq += Math.Pow(d1(i) - d2(i), 2)
            Next
            Return Math.Sqrt(sumSq) < 0.5 ' Threshold: lower is stricter, 0.5 is standard
        Catch
            Return False
        End Try
    End Function

    Private Function TryFetchRequestNo(empId As String, targetDate As Date) As String
        Try
            ' Ensure requests are loaded
            empAttendance.LoadRequestsFromFile()
            Dim allReqs = empAttendance.EmpRequests
            
            If allReqs IsNot Nothing Then
                ' Match based on empId and if targetDate string appears in Details 
                ' Format expected in details: dd-MM-yyyy or dd MMM yyyy
                Dim dateStr1 = targetDate.ToString("dd-MM-yyyy")
                Dim dateStr2 = targetDate.ToString("dd MMM yyyy")
                
                Dim match = allReqs.FirstOrDefault(Function(r)
Return r.EmployeeId = empId AndAlso 
                           r.Status = "Approved" AndAlso 
                           (r.Details.Contains(dateStr1) OrElse r.Details.Contains(dateStr2))
                End Function)
                
                If match IsNot Nothing Then Return match.RequestNo
            End If
        Catch
        End Try
        Return ""
    End Function

    ' ────────────────────────────────────────────────────
    ' WFH Permission Store — persists which employees the
    ' admin has enabled WFH for on a specific date.
    ' Employee portal reads this to show/hide WFH button.
    ' ────────────────────────────────────────────────────
    Public Shared Sub SetEmployeeWFHPermission(empId As String, targetDate As Date, isWFH As Boolean)
        ' Deprecated — permissions now managed directly by SetWFH.ashx
        ' Kept for backward compatibility; delegates to the same file format
        Try
            If String.IsNullOrEmpty(empId) Then Return
            Dim cleanEmpId = empId.Trim()
            Dim ctx = HttpContext.Current
            If ctx Is Nothing Then Return
            Dim path As String = ctx.Server.MapPath("~/App_Data/WFHPermissions.json")
            Dim js As New JavaScriptSerializer()
            Dim list As List(Of String)

            If File.Exists(path) Then
                Try
                    list = js.Deserialize(Of List(Of String))(File.ReadAllText(path))
                Catch
                    list = New List(Of String)()
                End Try
            Else
                list = New List(Of String)()
            End If

            If list IsNot Nothing Then
                list = list.Select(Function(x) x.Trim()).ToList()
            Else
                list = New List(Of String)()
            End If

            If isWFH Then
                If Not list.Any(Function(x) x.Equals(cleanEmpId, StringComparison.OrdinalIgnoreCase)) Then list.Add(cleanEmpId)
            Else
                list.RemoveAll(Function(x) x.Equals(cleanEmpId, StringComparison.OrdinalIgnoreCase))
            End If

            File.WriteAllText(path, js.Serialize(list))
        Catch
        End Try
    End Sub

    Public Shared Function IsEmployeeWFHPermitted(empId As String, targetDate As Date) As Boolean
        Try
            If String.IsNullOrEmpty(empId) Then Return False
            Dim cleanEmpId = empId.Trim()
            Dim ctx = HttpContext.Current
            If ctx Is Nothing Then Return False
            Dim path As String = System.IO.Path.Combine(ctx.Server.MapPath("~/App_Data"), "WFHPermissions.json")
            If Not File.Exists(path) Then Return False
            Dim raw As String = File.ReadAllText(path).Trim()
            If Not raw.StartsWith("[") Then Return False ' Old/corrupt format
            Dim js As New JavaScriptSerializer()
            Dim list = js.Deserialize(Of List(Of String))(raw)
            If list Is Nothing Then Return False
            Return list.Any(Function(x) x IsNot Nothing AndAlso x.Trim().Equals(cleanEmpId, StringComparison.OrdinalIgnoreCase))
        Catch
            Return False
        End Try
    End Function

End Class



