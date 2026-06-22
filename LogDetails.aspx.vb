Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls

' Note: Namespace block removed because it's automatically handled by the project's RootNamespace (AttendanceHRSoftware)
Partial Public Class LogDetails
    Inherits System.Web.UI.Page

    ' Declarations for ASP.NET controls (Required for Web Application projects)
    Protected WithEvents litTotalCount As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents txtDateRange As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents ddlBranch As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents ddlCategory As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents txtSearchName As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents btnSearch As Global.System.Web.UI.WebControls.Button
    Protected WithEvents rptLogs As Global.System.Web.UI.WebControls.Repeater

    ' Model for the unified log entry
    Public Class LogDetailItem
        Public Property EventTime As DateTime
        Public Property ReferenceDate As Date
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property Branch As String
        Public Property Category As String ' Punch In, Punch Out, Leave, OT, etc.
        Public Property Description As String
        Public Property Status As String ' present, pending, approved, rejected
        Public Property RequestNo As String
        Public Property PhotoPath As String
    End Class

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Try
            If Session("UserId") Is Nothing Then
                Response.Redirect("Login.aspx")
                Return
            End If

            ' Admin only access
            If Not UserHelper.IsAdmin(Session("UserId").ToString()) Then
                Response.Redirect("empDashboard.aspx")
                Return
            End If

            If Not IsPostBack Then
                ' Load all shared data stores
                Attendance.LoadDataFromFile()
                Attendance.Employees = Attendance.LoadEmployeesFromDb()
                empAttendance.LoadRequestsFromFile()

                ' Initial filter: Today and Yesterday
                txtDateRange.Text = DateTime.Now.AddDays(-1).ToString("yyyy-MM-dd") & " to " & DateTime.Now.ToString("yyyy-MM-dd")
            End If

            ' Always BindLogs to ensure fresh data and correctly loaded list for JS filter
            BindLogs()
        Catch ex As Exception
            ' Redirect to ErrorHandler on fatal load failure
            Response.Redirect("ErrorHandler.aspx?msg=" & Server.UrlEncode("Load Error: " & ex.Message))
        End Try
    End Sub

    Protected Sub btnSearch_Click(sender As Object, e As EventArgs) Handles btnSearch.Click
        BindLogs()
    End Sub

    Private Sub BindLogs()
        Try
            ' Note: Branch, Type, and Name filters are handled real-time via JavaScript
            ' Server-side focuses strictly on Date-Range fetching for performance.

            ' Parse date range
            Dim startDate = DateTime.MinValue
            Dim endDate = DateTime.MaxValue
            If Not String.IsNullOrEmpty(txtDateRange.Text) Then
                Dim parts = txtDateRange.Text.Split(New String() {" to "}, StringSplitOptions.RemoveEmptyEntries)
                Dim formats = New String() {"yyyy-MM-dd", "dd/MM/yyyy", "dd-MM-yyyy", "d/M/yyyy", "d-M-yyyy"}
                If parts.Length >= 1 Then
                    Dim parsedStart As DateTime
                    If DateTime.TryParseExact(parts(0).Trim(), formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, parsedStart) OrElse DateTime.TryParse(parts(0).Trim(), parsedStart) Then
                        startDate = parsedStart.Date
                    End If
                End If
                If parts.Length >= 2 Then
                    Dim parsedEnd As DateTime
                    If DateTime.TryParseExact(parts(1).Trim(), formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, parsedEnd) OrElse DateTime.TryParse(parts(1).Trim(), parsedEnd) Then
                        endDate = parsedEnd.Date.AddDays(1).AddSeconds(-1)
                    End If
                ElseIf startDate <> DateTime.MinValue Then
                    endDate = startDate.Date.AddDays(1).AddSeconds(-1)
                End If
            End If

            Dim masterList As New List(Of LogDetailItem)()

            ' ── 1. Attendance Records (Punches & Daily Status) ─────────────────
            Dim attData = Attendance.AttendanceData
            If attData IsNot Nothing Then
                For Each r In attData
                    If r Is Nothing Then Continue For
                    Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em IsNot Nothing AndAlso em.Id = r.EmployeeId)
                    If emp Is Nothing Then Continue For

                    Dim recordDate = r.AttendanceDate.Date
                    If recordDate < startDate.Date OrElse recordDate > endDate.Date Then Continue For

                    ' 1a. Log the actual Status (Leave, OnDuty, HalfDay, Late, etc.)
                    If r.Status IsNot Nothing AndAlso r.Status.ToLower() <> "absent" Then
                        Dim cat = r.Status.ToUpper()
                        If cat = "PRESENT" Then cat = "Attendance"

                        Dim statusDesc = $"Marked as {r.Status.ToUpper()}"
                        If r.Status.ToLower() = "leave" Then statusDesc = $"ON LEAVE. Reason: {If(r.LeaveReason, "N/A")}"
                        If r.Status.ToLower() = "halfday" Then statusDesc = $"HALF DAY. Reason: {If(r.HalfDayReason, "N/A")}"
                        If r.Status.ToLower() = "onduty" Then statusDesc = $"ON DUTY. Purpose: {If(r.OnDutyPurpose, "Official")}. To: {If(r.OnDutyToPlace, "N/A")}"

                        masterList.Add(New LogDetailItem With {
                            .EventTime = recordDate.AddMinutes(1), ' Start of day
                            .ReferenceDate = recordDate,
                            .EmployeeId = If(r.EmployeeId, ""),
                            .EmployeeName = If(emp.Name, "N/A"),
                            .Branch = If(emp.Branch, "N/A"),
                            .PhotoPath = If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)),
                            .Category = cat,
                            .Description = statusDesc,
                            .Status = "present"
                        })
                    End If

                    ' 1b. Check for Permission in AttendanceRecord
                    If Not String.IsNullOrEmpty(r.PermissionHours) And r.PermissionHours <> "0" Then
                        masterList.Add(New LogDetailItem With {
                            .EventTime = recordDate.AddMinutes(5), ' Just after start
                            .ReferenceDate = recordDate,
                            .EmployeeId = If(r.EmployeeId, ""),
                            .EmployeeName = If(emp.Name, "N/A"),
                            .Branch = If(emp.Branch, "N/A"),
                            .PhotoPath = If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)),
                            .Category = "Permission",
                            .Description = $"PERMISSION TAKEN: {r.PermissionHours} Hours. Reason: {If(r.PermissionReason, "N/A")}",
                            .Status = "present"
                        })
                    End If

                    ' 1c. Punches
                    If Not String.IsNullOrEmpty(r.InTime) Then
                        Dim inDt = CombineDateAndTime(r.AttendanceDate, r.InTime)
                        If inDt >= startDate AndAlso inDt <= endDate Then
                            masterList.Add(New LogDetailItem With {
                                .EventTime = inDt, .ReferenceDate = r.AttendanceDate,
                                .EmployeeId = If(r.EmployeeId, ""), .EmployeeName = If(emp.Name, "N/A"),
                                .Branch = If(emp.Branch, "N/A"),
                                .PhotoPath = If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)),
                                .Category = "Punch In",
                                .Description = $"Marked In Time. Location: {If(r.InLocation, "HQ")}", .Status = "present"
                            })
                        End If
                    End If

                    If Not String.IsNullOrEmpty(r.OutTime) Then
                        Dim outDt = CombineDateAndTime(r.AttendanceDate, r.OutTime)
                        If outDt >= startDate AndAlso outDt <= endDate Then
                            Dim workSummary = ""
                            Dim netHours = CalculateNetWorkingHours(r)
                            If netHours > 0 Then workSummary = " (Total working hours: " & netHours.ToString("F2") & " hrs)"

                            masterList.Add(New LogDetailItem With {
                                .EventTime = outDt, .ReferenceDate = r.AttendanceDate,
                                .EmployeeId = If(r.EmployeeId, ""), .EmployeeName = If(emp.Name, "N/A"),
                                .Branch = If(emp.Branch, "N/A"),
                                .PhotoPath = If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)),
                                .Category = "Punch Out",
                                .Description = $"Logged out for the day. Location: {If(r.OutLocation, "HQ")}" & workSummary, .Status = "present"
                            })
                        End If
                    End If

                    If Not String.IsNullOrEmpty(r.LunchStartTime) Then
                        Dim lInDt = CombineDateAndTime(r.AttendanceDate, r.LunchStartTime)
                        If lInDt >= startDate AndAlso lInDt <= endDate Then
                            masterList.Add(New LogDetailItem With {
                                .EventTime = lInDt, .ReferenceDate = r.AttendanceDate,
                                .EmployeeId = If(r.EmployeeId, ""), .EmployeeName = If(emp.Name, "N/A"),
                                .Branch = If(emp.Branch, "N/A"),
                                .PhotoPath = If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)),
                                .Category = "Lunch In",
                                .Description = $"Started lunch break. Location: {If(r.LunchInLocation, "HQ")}", .Status = "present"
                            })
                        End If
                    End If

                    If Not String.IsNullOrEmpty(r.LunchEndTime) Then
                        Dim lOutDt = CombineDateAndTime(r.AttendanceDate, r.LunchEndTime)
                        If lOutDt >= startDate AndAlso lOutDt <= endDate Then
                            masterList.Add(New LogDetailItem With {
                                .EventTime = lOutDt, .ReferenceDate = r.AttendanceDate,
                                .EmployeeId = If(r.EmployeeId, ""), .EmployeeName = If(emp.Name, "N/A"),
                                .Branch = If(emp.Branch, "N/A"),
                                .PhotoPath = If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)),
                                .Category = "Lunch Out",
                                .Description = $"Ended lunch break. Location: {If(r.LunchOutLocation, "HQ")}", .Status = "present"
                            })
                        End If
                    End If
                Next
            End If

            ' ── 2. Emp Requests ──────────────────────────────────────────────
            Dim eReqs = empAttendance.EmpRequests
            If eReqs IsNot Nothing Then
                For Each req In eReqs
                    If req Is Nothing Then Continue For
                    Dim reqTime As DateTime
                    If Not DateTime.TryParse(req.RequestDateTime, reqTime) Then Continue For
                    If reqTime < startDate OrElse reqTime > endDate Then Continue For

                    masterList.Add(New LogDetailItem With {
                        .EventTime = reqTime, .ReferenceDate = reqTime.Date,
                        .EmployeeId = If(req.EmployeeId, ""), .EmployeeName = If(req.EmployeeName, "N/A"),
                        .Branch = If(req.Branch, "N/A"),
                        .PhotoPath = (From em In Attendance.Employees Where em.Id = req.EmployeeId Select em.PhotoPath).FirstOrDefault(),
                        .Category = If(req.RequestType, "Request"),
                        .Description = If(req.Details, ""), .Status = If(req.Status, "Pending"),
                        .RequestNo = If(req.RequestNo, "")
                    })
                Next
            End If

            ' ── 3. Missed Log Requests ─────────────────────────────────────────
            Dim mReqs = empAttendance.MissedLogRequests
            If mReqs IsNot Nothing Then
                For Each ml In mReqs
                    If ml Is Nothing Then Continue For
                    Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em IsNot Nothing AndAlso em.Id = ml.EmployeeId)
                    If ml.RequestDate < startDate OrElse ml.RequestDate > endDate Then Continue For

                    masterList.Add(New LogDetailItem With {
                        .EventTime = ml.RequestDate, .ReferenceDate = ml.AttendanceDate,
                        .EmployeeId = If(ml.EmployeeId, ""), .EmployeeName = If(emp IsNot Nothing, If(emp.Name, "N/A"), If(ml.EmployeeId, "N/A")),
                        .Branch = If(emp IsNot Nothing, If(emp.Branch, "N/A"), "-"),
                        .PhotoPath = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)), ""),
                        .Category = "Missed Log Correction",
                        .Description = $"Missing Out Time: {If(ml.MissedOutTime, "N/A")} for {ml.AttendanceDate:dd MMM}. Reason: {If(ml.Reason, "N/A")}",
                        .Status = If(ml.Status, "Pending"), .RequestNo = If(ml.RequestNo, "")
                    })
                Next
            End If

            ' ── 4. Tasks ─────────────────────────────────────────
            Dim tPath = Server.MapPath("~/App_Data/TaskData.json")
            If System.IO.File.Exists(tPath) Then
                Dim json = System.IO.File.ReadAllText(tPath)
                Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
                Dim tReqs = serializer.Deserialize(Of List(Of TaskItem))(json)
                If tReqs IsNot Nothing Then
                    For Each t In tReqs.AsEnumerable()
                        If t Is Nothing Then Continue For
                        Dim tTime As DateTime
                        If DateTime.TryParse(t.StartDate, tTime) Then
                            If tTime >= startDate.Date AndAlso tTime <= endDate.Date Then
                                Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em IsNot Nothing AndAlso em.Id = t.EmployeeId)
                                masterList.Add(New LogDetailItem With {
                                    .EventTime = tTime.AddHours(10),
                                    .ReferenceDate = tTime.Date,
                                    .EmployeeId = If(t.EmployeeId, ""), .EmployeeName = If(t.EmployeeName, "N/A"),
                                    .Branch = If(t.Branch, "N/A"),
                                    .PhotoPath = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)), ""),
                                    .Category = "Tasks",
                                    .Description = $"Task Assigned: {If(t.TaskTitle, "")}. Priority: {If(t.Priority, "")}.",
                                    .Status = If(t.Status, "Assigned"),
                                    .RequestNo = If(t.TaskId, "")
                                })
                            End If
                        End If

                        Dim dComp As DateTime
                        If Not String.IsNullOrEmpty(t.CompletedAt) AndAlso DateTime.TryParse(t.CompletedAt, dComp) Then
                            If dComp >= startDate AndAlso dComp <= endDate Then
                                Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em IsNot Nothing AndAlso em.Id = t.EmployeeId)
                                masterList.Add(New LogDetailItem With {
                                    .EventTime = dComp, .ReferenceDate = dComp.Date,
                                    .EmployeeId = If(t.EmployeeId, ""), .EmployeeName = If(t.EmployeeName, "N/A"),
                                    .Branch = If(t.Branch, "N/A"),
                                    .PhotoPath = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)), ""),
                                    .Category = "Task Update",
                                    .Description = $"Task '{If(t.TaskTitle, "")}' marked as {If(t.Status, "Completed")}.",
                                    .Status = If(t.Status, "Completed"),
                                    .RequestNo = If(t.TaskId, "")
                                })
                            End If
                        End If
                    Next
                End If
            End If

            ' ── 5. Work Entry Reports ─────────────────────────────────────────
            Dim wPath = Server.MapPath("~/App_Data/WorkEntries.json")
            If System.IO.File.Exists(wPath) Then
                Dim json = System.IO.File.ReadAllText(wPath)
                Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
                serializer.MaxJsonLength = Integer.MaxValue
                Dim wReqs = serializer.Deserialize(Of List(Of AdminWorkReportData))(json)
                If wReqs IsNot Nothing Then
                    For Each w In wReqs
                        If w Is Nothing Then Continue For
                        Dim wTime As DateTime
                        If Not String.IsNullOrEmpty(w.EntryDate) AndAlso Not String.IsNullOrEmpty(w.EntryTime) Then
                            wTime = CombineDateAndTime(DateTime.Parse(w.EntryDate), w.EntryTime)
                        Else
                            wTime = w.CreatedAt
                        End If

                        If wTime >= startDate AndAlso wTime <= endDate Then
                            Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em IsNot Nothing AndAlso em.Id = w.EmployeeNo)
                            masterList.Add(New LogDetailItem With {
                                .EventTime = wTime, .ReferenceDate = wTime.Date,
                                .EmployeeId = If(w.EmployeeNo, ""), .EmployeeName = If(w.EmployeeName, "N/A"),
                                .Branch = If(w.Branch, "N/A"),
                                .PhotoPath = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)), ""),
                                .Category = "Work Entry",
                                .Description = $"Submitted Work Report: {If(w.Summary, "")}",
                                .Status = If(w.Status, "Submitted"),
                                .RequestNo = If(w.RequestNo, "")
                            })
                        End If
                    Next
                End If
            End If

            ' ── 6. System Activity / Logins ─────────────────────────────────────────
            Dim actPath = Server.MapPath("~/App_Data/ActivityLogs.json")
            If System.IO.File.Exists(actPath) Then
                Dim json = System.IO.File.ReadAllText(actPath)
                Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
                serializer.MaxJsonLength = Integer.MaxValue
                Dim aLogs = serializer.Deserialize(Of List(Of ActivityLog))(json)
                If aLogs IsNot Nothing Then
                    For Each a In aLogs
                        If a Is Nothing Then Continue For
                        Dim aTime As DateTime = a.Timestamp

                        If aTime >= startDate AndAlso aTime <= endDate Then
                            Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em IsNot Nothing AndAlso em.Id = a.EmployeeId)
                            masterList.Add(New LogDetailItem With {
                                .EventTime = aTime, .ReferenceDate = aTime.Date,
                                .EmployeeId = If(a.EmployeeId, ""), .EmployeeName = If(a.EmployeeName, "N/A"),
                                .Branch = If(emp IsNot Nothing, If(emp.Branch, "N/A"), "HQ"),
                                .PhotoPath = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)), ""),
                                .Category = If(a.ActionType, "System Login"),
                                .Description = If(a.Description, "Logged into portal"),
                                .Status = "Active Log",
                                .RequestNo = ""
                            })
                        End If
                    Next
                End If
            End If

            ' Sort: Newest First
            Dim sorted = masterList.Where(Function(x) x IsNot Nothing AndAlso x.EventTime >= startDate AndAlso x.EventTime <= endDate).OrderByDescending(Function(x) x.EventTime).ToList()

            ' Bind
            rptLogs.DataSource = sorted
            rptLogs.DataBind()

            litTotalCount.Text = sorted.Count.ToString()
        Catch ex As Exception
            rptLogs.DataSource = New List(Of LogDetailItem)()
            rptLogs.DataBind()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "BindError", "console.error('Bind Error: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Private Function CalculateNetWorkingHours(r As AttendanceRecord) As Double
        Try
            If String.IsNullOrEmpty(r.InTime) OrElse String.IsNullOrEmpty(r.OutTime) Then Return 0
            Dim inT = CombineDateAndTime(r.AttendanceDate, r.InTime)
            Dim outT = CombineDateAndTime(r.AttendanceDate, r.OutTime)
            Dim duration = outT - inT
            If duration.TotalMinutes < 0 Then duration = duration.Add(TimeSpan.FromDays(1))
            Dim totalHrs = duration.TotalHours
            If Not String.IsNullOrEmpty(r.LunchStartTime) AndAlso Not String.IsNullOrEmpty(r.LunchEndTime) Then
                Dim lIn = CombineDateAndTime(r.AttendanceDate, r.LunchStartTime)
                Dim lOut = CombineDateAndTime(r.AttendanceDate, r.LunchEndTime)
                Dim lunchDur = lOut - lIn
                If lunchDur.TotalMinutes < 0 Then lunchDur = lunchDur.Add(TimeSpan.FromDays(1))
                totalHrs -= lunchDur.TotalHours
            End If
            Return Math.Max(0, totalHrs)
        Catch
            Return 0
        End Try
    End Function

    Private Function CombineDateAndTime(baseDate As Date, timeStr As String) As DateTime
        Try
            If String.IsNullOrEmpty(timeStr) Then Return baseDate
            Dim ts As DateTime
            If DateTime.TryParse(timeStr, ts) Then Return New DateTime(baseDate.Year, baseDate.Month, baseDate.Day, ts.Hour, ts.Minute, 0)
            Dim parts = timeStr.Split(":"c)
            If parts.Length >= 2 Then
                Dim h As Integer = 0, m As Integer = 0
                Dim hPart = New String(parts(0).Where(AddressOf Char.IsDigit).ToArray())
                Dim mPart = New String(parts(1).TakeWhile(AddressOf Char.IsDigit).ToArray())
                If Integer.TryParse(hPart, h) AndAlso Integer.TryParse(mPart, m) Then
                    If timeStr.ToUpper().Contains("PM") AndAlso h < 12 Then h += 12
                    If timeStr.ToUpper().Contains("AM") AndAlso h = 12 Then h = 0
                    If h >= 0 AndAlso h < 24 AndAlso m >= 0 AndAlso m < 60 Then Return New DateTime(baseDate.Year, baseDate.Month, baseDate.Day, h, m, 0)
                End If
            End If
            Return New DateTime(baseDate.Year, baseDate.Month, baseDate.Day, 0, 0, 0)
        Catch
            Return baseDate
        End Try
    End Function

    Protected Function GetCategoryIcon(cat As String) As String
        Select Case If(cat, "").ToUpper()
            Case "PUNCH IN" : Return "fa-sign-in-alt"
            Case "PUNCH OUT" : Return "fa-sign-out-alt"
            Case "LUNCH IN", "LUNCH OUT" : Return "fa-utensils"
            Case "PERMISSION" : Return "fa-user-clock"
            Case "LEAVE" : Return "fa-calendar-times"
            Case "ONDUTY" : Return "fa-briefcase"
            Case "HALFDAY" : Return "fa-adjust"
            Case "OT REG" : Return "fa-business-time"
            Case "LATE ARRIVAL", "LATE" : Return "fa-hourglass-half"
            Case "TIME CHANGE" : Return "fa-history"
            Case "ADVANCE REQUEST" : Return "fa-hand-holding-usd"
            Case "MISSED LOG CORRECTION" : Return "fa-edit"
            Case "TASKS" : Return "fa-tasks"
            Case "TASK UPDATE" : Return "fa-clipboard-check"
            Case "WORK ENTRY" : Return "fa-file-signature"
            Case "SYSTEM LOGIN", "ADMIN LOGIN" : Return "fa-desktop"
            Case Else : Return "fa-info-circle"
        End Select
    End Function

    Protected Function GetStatusCss(status As String) As String
        Select Case If(status, "").ToLower()
            Case "present", "approved" : Return "status-approved"
            Case "pending" : Return "status-pending"
            Case "rejected" : Return "status-rejected"
            Case Else : Return "status-other"
        End Select
    End Function
End Class
