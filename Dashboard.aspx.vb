Imports System.Web.UI.WebControls


Partial Public Class Dashboard
    Inherits System.Web.UI.Page

    Private Shared Function GetValidPhotoUrl(emp As Employee) As String
        If emp Is Nothing OrElse String.IsNullOrEmpty(emp.PhotoPath) Then Return ""
        Try
            Dim path = "~/" & emp.PhotoPath.Replace("\", "/")
            Dim physicalPath = System.Web.HttpContext.Current.Server.MapPath(path)
            If System.IO.File.Exists(physicalPath) Then
                Return System.Web.VirtualPathUtility.ToAbsolute(path)
            End If
        Catch
        End Try
        Return ""
    End Function

    Private Shared Function GetRequestDetailValue(details As String, label As String) As String
        If String.IsNullOrEmpty(details) Then Return ""

        For Each part In details.Split(","c)
            Dim trimmedPart = part.Trim()
            If trimmedPart.StartsWith(label, StringComparison.OrdinalIgnoreCase) Then
                Return trimmedPart.Substring(label.Length).Trim()
            End If
        Next

        Return ""
    End Function

    Private Shared Function TryParseRequestDate(dateText As String, ByRef parsedDate As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(dateText) Then Return False

        Dim formats() As String = {"dd/MM/yyyy", "d/M/yyyy", "dd-MM-yyyy", "d-M-yyyy", "yyyy-MM-dd", "MM/dd/yyyy"}
        If DateTime.TryParseExact(dateText.Trim(), formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, parsedDate) Then
            Return True
        End If

        Return DateTime.TryParse(dateText, parsedDate)
    End Function

    Private Shared Function IsPermissionRequestForDate(req As EmpRequest, targetDate As DateTime) As Boolean
        If req Is Nothing OrElse Not String.Equals(req.RequestType, "Permission", StringComparison.OrdinalIgnoreCase) Then Return False

        Try
            Dim permissionDate As DateTime
            Dim rawDate = GetRequestDetailValue(req.Details, "Date:")
            If TryParseRequestDate(rawDate, permissionDate) Then
                Return permissionDate.Date = targetDate.Date
            End If

            Dim requestDate As DateTime
            If TryParseRequestDate(req.RequestDateTime, requestDate) OrElse DateTime.TryParse(req.RequestDateTime, requestDate) Then
                Return requestDate.Date = targetDate.Date
            End If
        Catch
        End Try

        Return False
    End Function

    Private Shared Function GetTokenAfterLabel(details As String, label As String, ParamArray endMarkers() As String) As String
        If String.IsNullOrEmpty(details) Then Return ""

        Dim startIndex = details.IndexOf(label, StringComparison.OrdinalIgnoreCase)
        If startIndex < 0 Then Return ""

        startIndex += label.Length
        Dim endIndex = details.Length
        For Each marker In endMarkers
            Dim markerIndex = details.IndexOf(marker, startIndex, StringComparison.OrdinalIgnoreCase)
            If markerIndex >= 0 AndAlso markerIndex < endIndex Then
                endIndex = markerIndex
            End If
        Next

        Return details.Substring(startIndex, endIndex - startIndex).Trim()
    End Function

    Private Shared Function IsRequestForDate(req As EmpRequest, requestType As String, targetDate As DateTime) As Boolean
        If req Is Nothing OrElse Not String.Equals(req.RequestType, requestType, StringComparison.OrdinalIgnoreCase) Then Return False

        Try
            Dim directDate As DateTime
            If TryParseRequestDate(GetRequestDetailValue(req.Details, "Date:"), directDate) Then
                Return directDate.Date = targetDate.Date
            End If

            Dim fromDate As DateTime
            Dim toDate As DateTime
            Dim fromText = GetTokenAfterLabel(req.Details, "Leave From:", " To:", ",")
            Dim toText = GetTokenAfterLabel(req.Details, " To:", ",")
            If TryParseRequestDate(fromText, fromDate) Then
                If TryParseRequestDate(toText, toDate) Then
                    Return targetDate.Date >= fromDate.Date AndAlso targetDate.Date <= toDate.Date
                End If
                Return fromDate.Date = targetDate.Date
            End If

            Dim requestDate As DateTime
            If TryParseRequestDate(req.RequestDateTime, requestDate) OrElse DateTime.TryParse(req.RequestDateTime, requestDate) Then
                Return requestDate.Date = targetDate.Date
            End If
        Catch
        End Try

        Return False
    End Function

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        ' Redirect employees to their own dashboard
        If Not UserHelper.IsAdmin(Session("UserId").ToString()) Then
            Response.Redirect("empDashboard.aspx")
            Return
        End If

        Attendance.LoadDataFromFile() ' Ensure attendance records are loaded
        empAttendance.LoadDataFromFile() ' Explicitly load from json
        empAttendance.LoadRequestsFromFile() ' Load pending requests for notifications
        Attendance.Employees = Attendance.LoadEmployeesFromDb()

        ' Read branch filter: cookie → query string → All Branches
        Dim branchFilter As String = BranchHelper.GetBranch(Request)

        ' Show active-filter badge when a specific branch is selected
        If Not String.IsNullOrEmpty(branchFilter) AndAlso Not String.Equals(branchFilter, "All Branches", StringComparison.OrdinalIgnoreCase) Then
            Dim displayLabel = If(branchFilter = "Coimbatore",
                                  "Head Office - Coimbatore",
                                  "Branch - " & branchFilter)
            lblBranchFilterActive.Text = displayLabel
            pnlBranchBadge.Visible = True
        Else
            branchFilter = "All Branches"
            pnlBranchBadge.Visible = False
        End If

        If Not IsPostBack Then
            BindDashboardData(branchFilter)
            BindChartData(branchFilter)
        End If
    End Sub

    Private Sub BindDashboardData(branchFilter As String)
        Dim today = DateTime.Now.Date

        ' ── Filter employees by branch ────────────────────────────────────────
        Dim filteredEmployees As List(Of Employee)
        If String.Equals(branchFilter, "All Branches", StringComparison.OrdinalIgnoreCase) Then
            filteredEmployees = Attendance.Employees
        Else
            filteredEmployees = BranchHelper.FilterEmployeesByBranch(Attendance.Employees, branchFilter)
        End If

        Dim filteredEmpIds = New HashSet(Of String)(filteredEmployees.Select(Function(emp) emp.Id))

        ' ── Scoped attendance data ────────────────────────────────────────────
        Dim scopedData As List(Of AttendanceRecord)
        If String.Equals(branchFilter, "All Branches", StringComparison.OrdinalIgnoreCase) Then
            scopedData = Attendance.AttendanceData
        Else
            scopedData = Attendance.AttendanceData.Where(Function(a) filteredEmpIds.Contains(a.EmployeeId)).ToList()
        End If

        ' Today's counts
        Dim presentTodayList = scopedData.Where(Function(a) a.AttendanceDate.Date = today AndAlso String.Equals(a.Status, "present", StringComparison.OrdinalIgnoreCase)).ToList()
        Dim leaveTodayList = scopedData.Where(Function(a)
                                                  Return (a.AttendanceDate.Date = today AndAlso String.Equals(a.Status, "leave", StringComparison.OrdinalIgnoreCase)) OrElse
                                                          (a.LeaveFromDate.HasValue AndAlso a.LeaveToDate.HasValue AndAlso
                                                           today >= a.LeaveFromDate.Value.Date AndAlso today <= a.LeaveToDate.Value.Date)
                                              End Function).ToList()
        Dim onDutyList = scopedData.Where(Function(a) a.AttendanceDate.Date = today AndAlso (String.Equals(a.Status, "onduty", StringComparison.OrdinalIgnoreCase) OrElse String.Equals(a.Status, "on duty", StringComparison.OrdinalIgnoreCase))).ToList()
        Dim absentTodayList = scopedData.Where(Function(a) a.AttendanceDate.Date = today AndAlso (String.Equals(a.Status, "absent", StringComparison.OrdinalIgnoreCase))).ToList()

        Dim lateList = scopedData.Where(Function(a)
                                            If a.AttendanceDate.Date <> today OrElse String.IsNullOrEmpty(a.InTime) Then Return False
                                            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = a.EmployeeId)
                                            Return TimeHelper.IsLateWithShift(a.InTime, If(emp IsNot Nothing, emp.Shift, ""), a.AttendanceDate, a.PermissionHours, a.EmployeeId)
                                        End Function).ToList()

        Dim permissionTodayList = scopedData.Where(Function(a)
                                                       Return a.AttendanceDate.Date = today AndAlso
                                                              String.Equals(a.Status, "halfday", StringComparison.OrdinalIgnoreCase) AndAlso
                                                              Not (String.IsNullOrEmpty(a.PermissionHours) OrElse
                                                                   a.PermissionHours.ToLower().Contains("standard") OrElse
                                                                   a.PermissionHours = "4")
                                                   End Function).ToList()

        Dim halfDayTodayList = scopedData.Where(Function(a)
                                                       Return a.AttendanceDate.Date = today AndAlso
                                                              String.Equals(a.Status, "halfday", StringComparison.OrdinalIgnoreCase) AndAlso
                                                              (String.IsNullOrEmpty(a.PermissionHours) OrElse
                                                                   a.PermissionHours.ToLower().Contains("standard") OrElse
                                                                   a.PermissionHours = "4")
                                                   End Function).ToList()

        TotalStaffValue.Text = filteredEmployees.Count.ToString()

        ' Fallback to most recent day if no data today
        Dim anyDataToday = scopedData.Any(Function(a) a.AttendanceDate.Date = today)
        If Not anyDataToday AndAlso scopedData.Any() Then
            today = scopedData.Max(Function(a) a.AttendanceDate).Date
            presentTodayList = scopedData.Where(Function(a) a.AttendanceDate.Date = today AndAlso String.Equals(a.Status, "present", StringComparison.OrdinalIgnoreCase)).ToList()
            leaveTodayList = scopedData.Where(Function(a)
                                                  Return (a.AttendanceDate.Date = today AndAlso String.Equals(a.Status, "leave", StringComparison.OrdinalIgnoreCase)) OrElse
                                                          (a.LeaveFromDate.HasValue AndAlso a.LeaveToDate.HasValue AndAlso
                                                           today >= a.LeaveFromDate.Value.Date AndAlso today <= a.LeaveToDate.Value.Date)
                                              End Function).ToList()
            onDutyList = scopedData.Where(Function(a) a.AttendanceDate.Date = today AndAlso (String.Equals(a.Status, "onduty", StringComparison.OrdinalIgnoreCase) OrElse String.Equals(a.Status, "on duty", StringComparison.OrdinalIgnoreCase))).ToList()
            absentTodayList = scopedData.Where(Function(a) a.AttendanceDate.Date = today AndAlso (String.Equals(a.Status, "absent", StringComparison.OrdinalIgnoreCase))).ToList()
            lateList = scopedData.Where(Function(a)
                                            If a.AttendanceDate.Date <> today OrElse String.IsNullOrEmpty(a.InTime) Then Return False
                                            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = a.EmployeeId)
                                            Return TimeHelper.IsLateWithShift(a.InTime, If(emp IsNot Nothing, emp.Shift, ""), a.AttendanceDate, a.PermissionHours, a.EmployeeId)
                                        End Function).ToList()
            permissionTodayList = scopedData.Where(Function(a)
                                                       Return a.AttendanceDate.Date = today AndAlso
                                                              String.Equals(a.Status, "halfday", StringComparison.OrdinalIgnoreCase) AndAlso
                                                              Not (String.IsNullOrEmpty(a.PermissionHours) OrElse
                                                                   a.PermissionHours.ToLower().Contains("standard") OrElse
                                                                   a.PermissionHours = "4")
                                                   End Function).ToList()
            halfDayTodayList = scopedData.Where(Function(a)
                                                       Return a.AttendanceDate.Date = today AndAlso
                                                              String.Equals(a.Status, "halfday", StringComparison.OrdinalIgnoreCase) AndAlso
                                                              (String.IsNullOrEmpty(a.PermissionHours) OrElse
                                                                   a.PermissionHours.ToLower().Contains("standard") OrElse
                                                                   a.PermissionHours = "4")
                                                   End Function).ToList()
        End If

        PresentTodayValue.Text = presentTodayList.Select(Function(a) a.EmployeeId).Union(onDutyList.Select(Function(a) a.EmployeeId)).Distinct().Count().ToString()
        OnLeaveValue.Text = leaveTodayList.Select(Function(a) a.EmployeeId).Distinct().Count().ToString()
        StaffOnDutyValue.Text = onDutyList.Select(Function(a) a.EmployeeId).Distinct().Count().ToString()
        AbsentTodayValue.Text = absentTodayList.Select(Function(a) a.EmployeeId).Distinct().Count().ToString()
        LateArrivalsValue.Text = lateList.Select(Function(a) a.EmployeeId).Distinct().Count().ToString()
        ' Permission card: today's approved (from attendance) + pending requests for today
        Dim permissionTodayEmpIds = New HashSet(Of String)(permissionTodayList.Select(Function(a) a.EmployeeId))

        ' Also include pending permission requests where the permission date is today
        Dim pendingPermissionsToday = empAttendance.EmpRequests.Where(Function(r)
            If r Is Nothing Then Return False
            If Not String.Equals(r.Status, "Pending", StringComparison.OrdinalIgnoreCase) Then Return False
            Return IsPermissionRequestForDate(r, today)
        End Function).ToList()

        If Not String.Equals(branchFilter, "All Branches", StringComparison.OrdinalIgnoreCase) Then
            pendingPermissionsToday = pendingPermissionsToday.Where(Function(r) filteredEmpIds.Contains(r.EmployeeId)).ToList()
        End If

        ' Merge both sets (avoid duplicate emp IDs)
        For Each req In pendingPermissionsToday
            permissionTodayEmpIds.Add(req.EmployeeId)
        Next
        PermissionTodayValue.Text = permissionTodayEmpIds.Count.ToString()

        ' Half Day logic
        Dim halfDayTodayEmpIds = New HashSet(Of String)(halfDayTodayList.Select(Function(a) a.EmployeeId))
        Dim pendingHalfDaysToday = empAttendance.EmpRequests.Where(Function(r)
            If r Is Nothing Then Return False
            If Not String.Equals(r.Status, "Pending", StringComparison.OrdinalIgnoreCase) Then Return False
            Return IsRequestForDate(r, "Half Day", today)
        End Function).ToList()

        If Not String.Equals(branchFilter, "All Branches", StringComparison.OrdinalIgnoreCase) Then
            pendingHalfDaysToday = pendingHalfDaysToday.Where(Function(r) filteredEmpIds.Contains(r.EmployeeId)).ToList()
        End If

        For Each req In pendingHalfDaysToday
            halfDayTodayEmpIds.Add(req.EmployeeId)
        Next

        Dim leaveTodayEmpIds = New HashSet(Of String)(leaveTodayList.Select(Function(a) a.EmployeeId))
        Dim pendingLeavesToday = empAttendance.EmpRequests.Where(Function(r)
            If r Is Nothing Then Return False
            If Not String.Equals(r.Status, "Pending", StringComparison.OrdinalIgnoreCase) Then Return False
            Return IsRequestForDate(r, "Leave", today)
        End Function).ToList()

        If Not String.Equals(branchFilter, "All Branches", StringComparison.OrdinalIgnoreCase) Then
            pendingLeavesToday = pendingLeavesToday.Where(Function(r) filteredEmpIds.Contains(r.EmployeeId)).ToList()
        End If

        For Each req In pendingLeavesToday
            leaveTodayEmpIds.Add(req.EmployeeId)
        Next
        OnLeaveValue.Text = leaveTodayEmpIds.Count.ToString()

        ' Build Daily Text Report
        Dim reportText As New System.Text.StringBuilder()
        reportText.AppendLine("*Hai*")
        reportText.AppendLine("*Todays Report*")
        
        Dim nowTime = DateTime.Now
        Dim cutOffTime = New DateTime(nowTime.Year, nowTime.Month, nowTime.Day, 10, 0, 0)
        If nowTime > cutOffTime Then
            reportText.AppendLine("*Time: 10:00 am*")
        Else
            reportText.AppendLine($"*Time: {nowTime.ToString("hh:mm tt").ToLower()}*")
        End If
        
        reportText.AppendLine($"*Total Present Staff {PresentTodayValue.Text}/{TotalStaffValue.Text}*")
        reportText.AppendLine()
        
        Dim distinctPermissions = permissionTodayEmpIds.ToList()
        Dim pendingPermissionMap = pendingPermissionsToday.Where(Function(r) Not String.IsNullOrEmpty(r.EmployeeId)).GroupBy(Function(r) r.EmployeeId).ToDictionary(Function(g) g.Key, Function(g) g.First(), StringComparer.OrdinalIgnoreCase)
        Dim approvedPermissionMap = permissionTodayList.Where(Function(a) Not String.IsNullOrEmpty(a.EmployeeId)).GroupBy(Function(a) a.EmployeeId).ToDictionary(Function(g) g.Key, Function(g) g.First(), StringComparer.OrdinalIgnoreCase)
        reportText.AppendLine($"*Permission - {distinctPermissions.Count}*")
        For Each empId In distinctPermissions
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = empId)
            If emp IsNot Nothing Then
                If pendingPermissionMap.ContainsKey(empId) Then
                    reportText.AppendLine($"{emp.Name} - Waiting for Manager Approval")
                ElseIf approvedPermissionMap.ContainsKey(empId) AndAlso Not String.IsNullOrEmpty(approvedPermissionMap(empId).ApprovedBy) Then
                    reportText.AppendLine($"{emp.Name} approved by ({approvedPermissionMap(empId).ApprovedBy})")
                Else
                    reportText.AppendLine(emp.Name)
                End If
            End If
        Next
        reportText.AppendLine()

        Dim distinctHalfDays = halfDayTodayEmpIds.ToList()
        Dim pendingHalfDayMap = pendingHalfDaysToday.Where(Function(r) Not String.IsNullOrEmpty(r.EmployeeId)).GroupBy(Function(r) r.EmployeeId).ToDictionary(Function(g) g.Key, Function(g) g.First(), StringComparer.OrdinalIgnoreCase)
        Dim approvedHalfDayMap = halfDayTodayList.Where(Function(a) Not String.IsNullOrEmpty(a.EmployeeId)).GroupBy(Function(a) a.EmployeeId).ToDictionary(Function(g) g.Key, Function(g) g.First(), StringComparer.OrdinalIgnoreCase)
        reportText.AppendLine($"*Half Day - {distinctHalfDays.Count}*")
        For Each empId In distinctHalfDays
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = empId)
            If emp IsNot Nothing Then
                If pendingHalfDayMap.ContainsKey(empId) Then
                    reportText.AppendLine($"{emp.Name} - Waiting for Manager Approval")
                ElseIf approvedHalfDayMap.ContainsKey(empId) AndAlso Not String.IsNullOrEmpty(approvedHalfDayMap(empId).ApprovedBy) Then
                    reportText.AppendLine($"{emp.Name} approved by ({approvedHalfDayMap(empId).ApprovedBy})")
                Else
                    reportText.AppendLine(emp.Name)
                End If
            End If
        Next
        reportText.AppendLine()

        Dim distinctLeaves = leaveTodayEmpIds.ToList()
        Dim pendingLeaveMap = pendingLeavesToday.Where(Function(r) Not String.IsNullOrEmpty(r.EmployeeId)).GroupBy(Function(r) r.EmployeeId).ToDictionary(Function(g) g.Key, Function(g) g.First(), StringComparer.OrdinalIgnoreCase)
        Dim approvedLeaveMap = leaveTodayList.Where(Function(a) Not String.IsNullOrEmpty(a.EmployeeId)).GroupBy(Function(a) a.EmployeeId).ToDictionary(Function(g) g.Key, Function(g) g.First(), StringComparer.OrdinalIgnoreCase)
        reportText.AppendLine($"*Leave - {distinctLeaves.Count}*")
        For Each empId In distinctLeaves
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = empId)
            If emp IsNot Nothing Then
                If pendingLeaveMap.ContainsKey(empId) Then
                    reportText.AppendLine($"{emp.Name} - Waiting for Manager Approval")
                ElseIf approvedLeaveMap.ContainsKey(empId) AndAlso Not String.IsNullOrEmpty(approvedLeaveMap(empId).ApprovedBy) Then
                    reportText.AppendLine($"{emp.Name} approved by ({approvedLeaveMap(empId).ApprovedBy})")
                Else
                    reportText.AppendLine(emp.Name)
                End If
            End If
        Next
        reportText.AppendLine()
        
        Dim distinctAbsents = absentTodayList.Select(Function(a) a.EmployeeId).Distinct().ToList()
        reportText.AppendLine($"*Yet to arrive - {distinctAbsents.Count}*")
        For Each empId In distinctAbsents
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = empId)
            If emp IsNot Nothing Then reportText.AppendLine(emp.Name)
        Next
        reportText.AppendLine()
        
        reportText.AppendLine("*Staff on Duty*")
        Dim distinctOnDuty = onDutyList.GroupBy(Function(a) a.EmployeeId).Select(Function(g) g.First()).ToList()
        For Each a In distinctOnDuty
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = a.EmployeeId)
            If emp IsNot Nothing Then 
                Dim place = If(String.IsNullOrEmpty(a.OnDutyToPlace), "Work", a.OnDutyToPlace)
                reportText.AppendLine($"{emp.Name} ({place})")
            End If
        Next
        reportText.AppendLine()
        
        reportText.AppendLine("*Late Arrivals*")
        Dim distinctLate = lateList.GroupBy(Function(a) a.EmployeeId).Select(Function(g) g.First()).ToList()
        For Each a In distinctLate
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = a.EmployeeId)
            If emp IsNot Nothing Then 
                Dim inTime = If(String.IsNullOrEmpty(a.InTime), "--", TimeHelper.FormatTime12h(a.InTime))
                reportText.AppendLine($"{emp.Name} ({inTime})")
            End If
        Next

        Dim hfDailyReport As HiddenField = TryCast(Me.Master.FindControl("MainContent").FindControl("hfDailyReport"), HiddenField)
        If hfDailyReport IsNot Nothing Then hfDailyReport.Value = reportText.ToString()

        ' ── Notifications ─────────────────────────────────────────────────────
        Dim notifs As New List(Of Object)()
        Dim recentAttendance = scopedData.OrderByDescending(Function(a) a.AttendanceDate).Take(15).ToList()

        empAttendance.LoadDataFromFile()
        Dim pendingRequests = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.Status = "Pending").ToList()
        Dim pendingMissedLogs = empAttendance.MissedLogRequests.Where(Function(r) r IsNot Nothing AndAlso r.Status = "Pending").ToList()

        ' Filter requests by branch if needed
        If branchFilter <> "All Branches" Then
            pendingRequests = pendingRequests.Where(Function(r) r IsNot Nothing AndAlso filteredEmpIds.Contains(r.EmployeeId)).ToList()
            pendingMissedLogs = pendingMissedLogs.Where(Function(r) r IsNot Nothing AndAlso filteredEmpIds.Contains(r.EmployeeId)).ToList()
        End If

        For Each rec In recentAttendance
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = rec.EmployeeId)
            If emp IsNot Nothing Then
                Dim msg = ""
                Select Case rec.Status.ToLower()
                    Case "present" : msg = "Checked in at " & emp.Branch
                    Case "leave" : msg = "On Leave - " & If(String.IsNullOrEmpty(rec.LeaveReason), "Planned", rec.LeaveReason)
                    Case "onduty", "on duty" : msg = "On Duty - " & If(String.IsNullOrEmpty(rec.OnDutyPurpose), "Work", rec.OnDutyPurpose)
                    Case "absent" : msg = "Marked Absent"
                    Case "halfday" : msg = "Half Day - " & rec.HalfDayReason
                    Case Else : msg = "Status updated: " & rec.Status
                End Select
                Dim displayTime As String = rec.AttendanceDate.ToString("dd MMM")
                If rec.Status.ToLower() = "present" AndAlso Not String.IsNullOrEmpty(rec.InTime) Then
                    displayTime &= " " & TimeHelper.FormatTime12h(rec.InTime)
                End If

                notifs.Add(New With {
                    .Name = emp.Name,
                    .Initials = emp.Initials,
                    .AvatarCssClass = emp.AvatarCssClass,
                    .Message = msg,
                    .Time = displayTime,
                    .SortDate = rec.AttendanceDate,
                    .PhotoUrl = GetValidPhotoUrl(emp)
                })
            End If
        Next

        For Each req In pendingRequests
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = req.EmployeeId)
            Dim initials = If(emp IsNot Nothing, emp.Initials, "R")
            Dim avatar = If(emp IsNot Nothing, emp.AvatarCssClass, "avatar-pending")
            
            ' Robust parsing for DD-MM-YYYY formats used in the app
            Dim reqDate As DateTime = DateTime.Now
            Dim formats As String() = {"dd-MM-yyyy hh:mm tt", "dd-MM-yyyy HH:mm", "yyyy-MM-dd HH:mm", "dd/MM/yyyy HH:mm", "dd-MM-yyyy hh:mm"}
            If Not DateTime.TryParseExact(req.RequestDateTime, formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, reqDate) Then
                ' Fallback to standard parse
                DateTime.TryParse(req.RequestDateTime, reqDate)
            End If

            notifs.Add(New With {
                .Name = req.EmployeeName,
                .Initials = initials,
                .AvatarCssClass = avatar,
                .Message = "Pending approval: " & req.RequestType,
                .Time = reqDate.ToString("dd MMM hh:mm tt"),
                .SortDate = reqDate,
                .PhotoUrl = GetValidPhotoUrl(emp)
            })
        Next

        For Each ml In pendingMissedLogs
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = ml.EmployeeId)
            Dim initials = If(emp IsNot Nothing, emp.Initials, "M")
            Dim avatar = If(emp IsNot Nothing, emp.AvatarCssClass, "avatar-missed")
            notifs.Add(New With {
                .Name = If(emp IsNot Nothing, emp.Name, "Employee"),
                .Initials = initials,
                .AvatarCssClass = avatar,
                .Message = "Missed log correction for " & ml.AttendanceDate.ToString("dd MMM"),
                .Time = ml.RequestDate.ToString("dd MMM hh:mm tt"),
                .SortDate = ml.RequestDate,
                .PhotoUrl = GetValidPhotoUrl(emp)
            })
        Next

        ' ── Tasks Notifications ───────────────────────────────────────────────
        Dim allTasks = LoadTasksPulseFromFile()
        
        ' Filter tasks by branch if needed
        Dim taskItems = allTasks.AsEnumerable()
        If branchFilter <> "All Branches" Then
            taskItems = taskItems.Where(Function(t) filteredEmpIds.Contains(t.EmployeeId))
        End If

        Dim recentlyCompleted = taskItems.Where(Function(t) Not String.IsNullOrEmpty(t.CompletedAt)).Select(Function(t)
                Dim dComp As DateTime
                Return New With { .Task = t, .CompletedDate = If(DateTime.TryParse(t.CompletedAt, dComp), dComp, DateTime.MinValue) }
            End Function).Where(Function(x) x.CompletedDate > DateTime.MinValue).OrderByDescending(Function(x) x.CompletedDate).Take(15).ToList()

        For Each item In recentlyCompleted
            Dim t = item.Task
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = t.EmployeeId)
            notifs.Add(New With {
                .Name = If(emp IsNot Nothing, emp.Name, t.EmployeeName),
                .Initials = If(emp IsNot Nothing, emp.Initials, "T"),
                .AvatarCssClass = If(emp IsNot Nothing, emp.AvatarCssClass, "avatar-task"),
                .Message = "Completed task: " & t.TaskTitle,
                .Time = item.CompletedDate.ToString("dd MMM hh:mm tt"),
                .SortDate = item.CompletedDate,
                .PhotoUrl = GetValidPhotoUrl(emp)
            })
        Next

        Dim sortedNotifs = notifs.OrderByDescending(Function(n) DirectCast(n, Object).SortDate).Take(30).ToList()
        rptNotifications.DataSource = sortedNotifs
        rptNotifications.DataBind()
    End Sub

    Private Sub BindChartData(branchFilter As String)
        Dim dict As New Dictionary(Of String, Dictionary(Of String, Integer()))()

        ' Employees and IDs in scope
        Dim filteredEmployees As List(Of Employee) = BranchHelper.FilterEmployeesByBranch(Attendance.Employees, branchFilter)

        Dim filteredEmpIds = New HashSet(Of String)(filteredEmployees.Select(Function(emp) emp.Id))
        Dim allBranches = filteredEmployees.Select(Function(em) em.Branch).Where(Function(b) Not String.IsNullOrEmpty(b)).Distinct().ToList()

        Dim scopedData As IEnumerable(Of AttendanceRecord)
        If String.Equals(branchFilter, "All Branches", StringComparison.OrdinalIgnoreCase) Then
            scopedData = Attendance.AttendanceData
        Else
            scopedData = Attendance.AttendanceData.Where(Function(a) filteredEmpIds.Contains(a.EmployeeId))
        End If

        For Each rec In scopedData
            Dim mKey = rec.AttendanceDate.Year & "-" & (rec.AttendanceDate.Month - 1)
            If Not dict.ContainsKey(mKey) Then
                dict(mKey) = New Dictionary(Of String, Integer())()
                For Each b In allBranches
                    dict(mKey)(b) = New Integer(30) {}
                Next
            End If

            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = rec.EmployeeId)
            If emp IsNot Nothing AndAlso (rec.Status = "present" OrElse rec.Status = "onduty" OrElse rec.Status = "on duty") Then
                Dim dayIdx = rec.AttendanceDate.Day - 1
                If Not String.IsNullOrEmpty(emp.Branch) AndAlso dict(mKey).ContainsKey(emp.Branch) AndAlso dayIdx < 31 Then
                    dict(mKey)(emp.Branch)(dayIdx) += 1
                End If
            End If
        Next

        Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
        hdnChartData.Value = serializer.Serialize(dict)
    End Sub

    Protected Sub AICommandButton_Click(ByVal sender As Object, ByVal e As EventArgs)
        Response.Write("<script>alert('AI Command Hub opening...');</script>")
    End Sub

    Protected Sub NotificationBellBtn_Click(ByVal sender As Object, ByVal e As EventArgs)
        Response.Write("<script>alert('Checking newest notifications...');</script>")
    End Sub

    Protected Sub PrevMonthButton_Click(sender As Object, e As EventArgs) Handles PrevMonthButton.Click
    End Sub

    Protected Sub NextMonthButton_Click(sender As Object, e As EventArgs) Handles NextMonthButton.Click
    End Sub

    Private Function LoadTasksPulseFromFile() As List(Of TaskItem)
        Try
            Dim path = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/TaskData.json")
            If Not System.IO.File.Exists(path) Then Return New List(Of TaskItem)()
            Dim json = System.IO.File.ReadAllText(path)
            Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
            Return serializer.Deserialize(Of List(Of TaskItem))(json)
        Catch
            Return New List(Of TaskItem)()
        End Try
    End Function

    <System.Web.Services.WebMethod()>
    Public Shared Function GetStaffDetails(category As String, branchFilter As String) As Object
        Try
            ' Ensure data is loaded
            Attendance.LoadDataFromFile()
            empAttendance.LoadDataFromFile()
            Attendance.Employees = Attendance.LoadEmployeesFromDb()

            ' Use local references for Shared properties to avoid BC30369 errors in lambda expressions
            Dim empList = Attendance.Employees
            Dim attList = Attendance.AttendanceData
            Dim currentDate = DateTime.Now.Date

            Dim filteredEmployees As List(Of Employee)
            If String.IsNullOrEmpty(branchFilter) OrElse String.Equals(branchFilter, "All Branches", StringComparison.OrdinalIgnoreCase) Then
                filteredEmployees = empList
            Else
                filteredEmployees = BranchHelper.FilterEmployeesByBranch(empList, branchFilter)
            End If

            Dim filteredEmpIds = New HashSet(Of String)(filteredEmployees.Select(Function(emp) emp.Id))
            Dim scopedData = attList.Where(Function(a) filteredEmpIds.Contains(a.EmployeeId)).ToList()

            ' Fallback to most recent day if no data today
            Dim anyDataToday = scopedData.Any(Function(a) a.AttendanceDate.Date = currentDate)
            If Not anyDataToday AndAlso scopedData.Any() Then
                currentDate = scopedData.Max(Function(a) a.AttendanceDate).Date
            End If

            Dim resultEmployees As New List(Of Object)()
            Dim targetIds As New List(Of String)()

            Select Case category.ToLower()
                Case "total"
                    targetIds = filteredEmployees.Select(Function(e) e.Id).ToList()
                Case "present"
                    targetIds = scopedData.Where(Function(a) a.AttendanceDate.Date = currentDate AndAlso (String.Equals(a.Status, "present", StringComparison.OrdinalIgnoreCase) OrElse String.Equals(a.Status, "onduty", StringComparison.OrdinalIgnoreCase) OrElse String.Equals(a.Status, "on duty", StringComparison.OrdinalIgnoreCase))).Select(Function(a) a.EmployeeId).ToList()
                Case "leave"
                    Dim leaveIds = New HashSet(Of String)(
                        scopedData.Where(Function(a) (a.AttendanceDate.Date = currentDate AndAlso String.Equals(a.Status, "leave", StringComparison.OrdinalIgnoreCase)) OrElse
                                                                (a.LeaveFromDate.HasValue AndAlso a.LeaveToDate.HasValue AndAlso currentDate >= a.LeaveFromDate.Value.Date AndAlso currentDate <= a.LeaveToDate.Value.Date)).Select(Function(a) a.EmployeeId))

                    Dim todayPendingLeaves = empAttendance.EmpRequests.Where(Function(r)
                        If r Is Nothing Then Return False
                        If Not String.Equals(r.Status, "Pending", StringComparison.OrdinalIgnoreCase) Then Return False
                        Return IsRequestForDate(r, "Leave", currentDate)
                    End Function).ToList()

                    If Not String.IsNullOrEmpty(branchFilter) AndAlso Not String.Equals(branchFilter, "All Branches", StringComparison.OrdinalIgnoreCase) Then
                        todayPendingLeaves = todayPendingLeaves.Where(Function(r) filteredEmpIds.Contains(r.EmployeeId)).ToList()
                    End If

                    For Each req In todayPendingLeaves
                        leaveIds.Add(req.EmployeeId)
                    Next
                    targetIds = leaveIds.ToList()
                Case "onduty"
                    targetIds = scopedData.Where(Function(a) a.AttendanceDate.Date = currentDate AndAlso (String.Equals(a.Status, "onduty", StringComparison.OrdinalIgnoreCase) OrElse String.Equals(a.Status, "on duty", StringComparison.OrdinalIgnoreCase))).Select(Function(a) a.EmployeeId).ToList()
                Case "late"
                    targetIds = scopedData.Where(Function(a)
                                                     If a.AttendanceDate.Date <> currentDate OrElse String.IsNullOrEmpty(a.InTime) Then Return False
                                                     Dim emp = empList.FirstOrDefault(Function(e) e.Id = a.EmployeeId)
                                                     Return TimeHelper.IsLateWithShift(a.InTime, If(emp IsNot Nothing, emp.Shift, ""), a.AttendanceDate, a.PermissionHours, a.EmployeeId)
                                                 End Function).Select(Function(a) a.EmployeeId).ToList()
                Case "absent"
                    targetIds = scopedData.Where(Function(a) a.AttendanceDate.Date = currentDate AndAlso String.Equals(a.Status, "absent", StringComparison.OrdinalIgnoreCase)).Select(Function(a) a.EmployeeId).ToList()
                Case "permission"
                    ' Today's approved permissions from AttendanceData
                    Dim permIds = New HashSet(Of String)(
                        scopedData.Where(Function(a)
                            Return a.AttendanceDate.Date = currentDate AndAlso
                                   String.Equals(a.Status, "halfday", StringComparison.OrdinalIgnoreCase) AndAlso
                                   Not (String.IsNullOrEmpty(a.PermissionHours) OrElse
                                        a.PermissionHours.ToLower().Contains("standard") OrElse
                                        a.PermissionHours = "4")
                        End Function).Select(Function(a) a.EmployeeId))

                    ' Also pending permission requests for today
                    Dim todayPendingReqs = empAttendance.EmpRequests.Where(Function(r)
                        If r Is Nothing Then Return False
                        If Not String.Equals(r.Status, "Pending", StringComparison.OrdinalIgnoreCase) Then Return False
                        Return IsPermissionRequestForDate(r, currentDate)
                    End Function).ToList()

                    If Not String.IsNullOrEmpty(branchFilter) AndAlso Not String.Equals(branchFilter, "All Branches", StringComparison.OrdinalIgnoreCase) Then
                        todayPendingReqs = todayPendingReqs.Where(Function(r) filteredEmpIds.Contains(r.EmployeeId)).ToList()
                    End If
                    For Each req In todayPendingReqs
                        permIds.Add(req.EmployeeId)
                    Next
                    targetIds = permIds.ToList()
            End Select

            For Each staffId In targetIds.Distinct()
                Dim currentEmp = empList.FirstOrDefault(Function(e) e.Id = staffId)
                If currentEmp IsNot Nothing Then
                    Dim att = scopedData.FirstOrDefault(Function(a) a.EmployeeId = staffId AndAlso a.AttendanceDate.Date = currentDate)
                    Dim detailMsg = ""
                    If category.ToLower() = "permission" Then
                        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.EmployeeId = staffId AndAlso String.Equals(r.Status, "Pending", StringComparison.OrdinalIgnoreCase) AndAlso IsPermissionRequestForDate(r, currentDate))
                        If req IsNot Nothing Then
                            Dim reason As String = ""
                            Dim fromTime As String = ""
                            Dim toTime As String = ""
                            Dim reqDate As String = ""
                            
                            Dim parts = req.Details.Split(","c)
                            For Each part In parts
                                Dim kv = part.Split(":"c)
                                If kv.Length >= 2 Then
                                    Dim key = kv(0).Trim().ToLower()
                                    Dim val = String.Join(":", kv.Skip(1)).Trim()
                                    If key = "reason" Then
                                        reason = val
                                    ElseIf key = "from" Then
                                        fromTime = val
                                    ElseIf key = "to" Then
                                        toTime = val
                                    ElseIf key = "date" Then
                                        reqDate = val
                                    End If
                                End If
                            Next
                            
                            If Not String.IsNullOrEmpty(fromTime) AndAlso Not String.IsNullOrEmpty(toTime) Then
                                detailMsg = $"{reqDate} ({fromTime} - {toTime}) - {reason} - Waiting for Manager Approval"
                            Else
                                detailMsg = req.Details & " - Waiting for Manager Approval"
                            End If
                        ElseIf att IsNot Nothing AndAlso Not String.IsNullOrEmpty(att.ApprovedBy) Then
                            detailMsg = "Approved by " & att.ApprovedBy
                        Else
                            detailMsg = "Approved"
                        End If
                    ElseIf att IsNot Nothing Then
                        If category.ToLower() = "late" Then detailMsg = "In: " & att.InTime
                        If category.ToLower() = "onduty" OrElse category.ToLower() = "on duty" Then detailMsg = If(String.IsNullOrEmpty(att.OnDutyPurpose), "Work", att.OnDutyPurpose)
                        If category.ToLower() = "leave" Then
                            Dim leaveReq = empAttendance.EmpRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.EmployeeId = staffId AndAlso String.Equals(r.Status, "Pending", StringComparison.OrdinalIgnoreCase) AndAlso IsRequestForDate(r, "Leave", currentDate))
                            If leaveReq IsNot Nothing Then
                                detailMsg = "Waiting for Manager Approval"
                            ElseIf Not String.IsNullOrEmpty(att.ApprovedBy) Then
                                detailMsg = "Approved by " & att.ApprovedBy
                            Else
                                detailMsg = If(String.IsNullOrEmpty(att.LeaveReason), "Personal", att.LeaveReason)
                            End If
                        End If
                        If category.ToLower() = "absent" Then detailMsg = "Marked Absent"
                    ElseIf category.ToLower() = "leave" Then
                        Dim pendingLeaveReq = empAttendance.EmpRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.EmployeeId = staffId AndAlso String.Equals(r.Status, "Pending", StringComparison.OrdinalIgnoreCase) AndAlso IsRequestForDate(r, "Leave", currentDate))
                        If pendingLeaveReq IsNot Nothing Then detailMsg = "Waiting for Manager Approval"
                    End If

                    resultEmployees.Add(New With {
                        .Id = currentEmp.Id,
                        .Name = currentEmp.Name,
                        .Role = currentEmp.Role,
                        .Branch = currentEmp.Branch,
                        .Dept = currentEmp.Dept,
                        .Photo = GetValidPhotoUrl(currentEmp),
                        .Initials = currentEmp.Initials,
                        .AvatarCss = currentEmp.AvatarCssClass,
                        .Extra = detailMsg
                    })
                End If
            Next

            Return New With {.success = True, .employees = resultEmployees}
        Catch ex As Exception
            Return New With {.success = False, .message = ex.Message}
        End Try
    End Function
End Class

