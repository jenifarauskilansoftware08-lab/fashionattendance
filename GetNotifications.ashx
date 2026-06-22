<%@ WebHandler Language="vb" Class="GetNotifications" %>

Imports System
Imports System.Web
Imports System.Linq
Imports System.Collections.Generic
Imports System.Data
Imports System.Web.Script.Serialization
Imports System.Web.SessionState
Imports AttendanceHRSoftware

Public Class GetNotifications : Implements IHttpHandler, IRequiresSessionState

    Public Sub ProcessRequest(context As HttpContext) Implements IHttpHandler.ProcessRequest
        context.Response.ContentType = "application/json"
        context.Response.Cache.SetNoStore()

        Try
            Dim userId As String = If(context.Session("UserId") IsNot Nothing, context.Session("UserId").ToString().Trim(), "")
            If String.IsNullOrEmpty(userId) Then
                context.Response.Write("{""items"":[],""count"":0}")
                Return
            End If

            empAttendance.LoadRequestsFromFile()
            Attendance.LoadDataFromFile()
            Attendance.InitializeData()

            Dim isAdmin As Boolean = UserHelper.IsAdmin(userId)
            Dim selectedBranch As String = BranchHelper.GetBranch(context.Request)
            Dim knownBranches = GetKnownBranches()

            Dim items As New List(Of Object)()

            If Not isAdmin Then
                ' ── Employee: show their own requests ─────────────────────────
                Dim myRequests = empAttendance.EmpRequests _
                    .Where(Function(r) r IsNot Nothing AndAlso
                                       r.EmployeeId IsNot Nothing AndAlso
                                       r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase)) _
                    .OrderByDescending(Function(r)
                                           Dim d As DateTime
                                           If r.RequestDate <> DateTime.MinValue Then Return r.RequestDate
                                           Return DateTime.MinValue
                                       End Function) _
                    .Take(50) _
                    .ToList()

                For Each r In myRequests
                    Dim icon As String = GetIconForType(r.RequestType)
                    Dim colorClass As String = GetColorForStatus(r.Status)
                    Dim timeAgo As String = FormatTimeAgo(r.RequestDateTime)
                    items.Add(New With {
                        .type = If(r.RequestType, "Request"),
                        .reqNo = If(r.RequestNo, "-"),
                        .branch = If(context.Session("Branch") IsNot Nothing, NormalizeBranch(context.Session("Branch").ToString()), ""),
                        .branchLabel = If(context.Session("Branch") IsNot Nothing, GetBranchLabel(context.Session("Branch").ToString()), ""),
                        .status = If(r.Status, "Pending"),
                        .time = timeAgo,
                        .icon = icon,
                        .colorClass = colorClass,
                        .details = TrimDetails(r.Details)
                    })
                Next
            Else
                ' ── Admin: show all pending requests ─────────────────────────
                Dim pendingMissed = empAttendance.MissedLogRequests _
                    .Where(Function(r) r IsNot Nothing AndAlso
                                       r.Status <> "Approved" AndAlso
                                       r.Status <> "Rejected") _
                    .OrderByDescending(Function(r)
                                           If r.RequestDate <> DateTime.MinValue Then Return r.RequestDate
                                           Return DateTime.MinValue
                                       End Function) _
                    .ToList()

                For Each r In pendingMissed
                    Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e IsNot Nothing AndAlso e.Id = r.EmployeeId)
                    Dim empName As String = If(emp IsNot Nothing, emp.Name, r.EmployeeId)
                    Dim empBranch As String = If(emp IsNot Nothing AndAlso emp.Branch IsNot Nothing, emp.Branch.Trim(), "")
                    If Not IsBranchAllowed(empBranch, selectedBranch) Then Continue For

                    items.Add(New With {
                        .type = "Missed Log",
                        .reqNo = If(r.RequestNo, "-"),
                        .empName = If(empName, ""),
                        .branch = NormalizeBranch(empBranch),
                        .branchLabel = GetBranchLabel(empBranch),
                        .status = If(r.Status, "Pending"),
                        .time = FormatTimeAgo(If(r.RequestDate = DateTime.MinValue, "", r.RequestDate.ToString("yyyy-MM-dd HH:mm:ss"))),
                        .icon = "fa-edit",
                        .colorClass = "status-pending",
                        .details = "Attendance date: " & r.AttendanceDate.ToString("dd-MM-yyyy")
                    })
                Next

                Dim pending = empAttendance.EmpRequests _
                    .Where(Function(r) r IsNot Nothing AndAlso
                                       r.Status <> "Approved" AndAlso
                                       r.Status <> "Rejected") _
                    .OrderByDescending(Function(r)
                                           Dim d As DateTime
                                           If DateTime.TryParse(r.RequestDateTime, d) Then Return d
                                           Return DateTime.MinValue
                                       End Function) _
                    .Take(50) _
                    .ToList()

                For Each r In pending
                    Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e IsNot Nothing AndAlso e.Id = r.EmployeeId)
                    Dim empName As String = If(emp IsNot Nothing, emp.Name, r.EmployeeName)
                    Dim empBranch As String = If(emp IsNot Nothing AndAlso emp.Branch IsNot Nothing, emp.Branch.Trim(), If(r.Branch IsNot Nothing, r.Branch.Trim(), ""))
                    If Not IsBranchAllowed(empBranch, selectedBranch) Then Continue For

                    Dim icon As String = GetIconForType(r.RequestType)
                    Dim timeAgo As String = FormatTimeAgo(r.RequestDateTime)
                    items.Add(New With {
                        .type = If(r.RequestType, "Request"),
                        .reqNo = If(r.RequestNo, "-"),
                        .empName = If(empName, ""),
                        .branch = NormalizeBranch(empBranch),
                        .branchLabel = GetBranchLabel(empBranch),
                        .status = If(r.Status, "Pending"),
                        .time = timeAgo,
                        .icon = icon,
                        .colorClass = "status-pending",
                        .details = TrimDetails(r.Details)
                    })
                Next
            End If

            Dim js As New JavaScriptSerializer()
            context.Response.Write(js.Serialize(New With {
                .items = items,
                .count = items.Count,
                .isEmployee = Not isAdmin,
                .selectedBranch = selectedBranch,
                .branches = BuildBranchSummary(knownBranches, items)
            }))

        Catch ex As Exception
            context.Response.Write("{""items"":[],""count"":0,""error"":""" & ex.Message.Replace("""", "'") & """}")
        End Try
    End Sub

    Private Function BuildBranchSummary(knownBranches As List(Of String), items As List(Of Object)) As List(Of Object)
        Dim summary As New List(Of Object)()
        If knownBranches Is Nothing Then knownBranches = New List(Of String)()

        For Each branch In knownBranches
            Dim b = NormalizeBranch(branch)
            If summary.Any(Function(x) Convert.ToString(x.GetType().GetProperty("name").GetValue(x, Nothing)).Equals(b, StringComparison.OrdinalIgnoreCase)) Then Continue For

            Dim count = items.Count(Function(item)
                Dim prop = item.GetType().GetProperty("branch")
                Dim itemBranch = If(prop IsNot Nothing, Convert.ToString(prop.GetValue(item, Nothing)), "")
                Return IsSameBranch(itemBranch, b)
            End Function)

            summary.Add(New With {
                .name = b,
                .label = GetBranchLabel(b),
                .count = count
            })
        Next

        Dim unassignedCount = items.Count(Function(item)
            Dim prop = item.GetType().GetProperty("branch")
            Dim itemBranch = If(prop IsNot Nothing, Convert.ToString(prop.GetValue(item, Nothing)), "")
            Return NormalizeBranch(itemBranch).Equals("Unassigned", StringComparison.OrdinalIgnoreCase)
        End Function)

        If unassignedCount > 0 Then
            summary.Add(New With {.name = "Unassigned", .label = "Unassigned", .count = unassignedCount})
        End If

        Return summary
    End Function

    Private Function GetKnownBranches() As List(Of String)
        Dim branches As New List(Of String)()

        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt As DataTable = db.GETDATA("SELECT DISTINCT BranchName FROM BranchInfo WHERE BranchName IS NOT NULL AND BranchName <> '' ORDER BY BranchName")
            If dt IsNot Nothing Then
                For Each row As DataRow In dt.Rows
                    Dim b = If(row("BranchName") IsNot Nothing, row("BranchName").ToString().Trim(), "")
                    If Not String.IsNullOrEmpty(b) AndAlso Not branches.Any(Function(x) IsSameBranch(x, b)) Then
                        branches.Add(b)
                    End If
                Next
            End If
        Catch
        End Try

        If branches.Count = 0 Then
            Try
                branches = Attendance.Employees.
                    Where(Function(e) e IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(e.Branch)).
                    Select(Function(e) e.Branch.Trim()).
                    Where(Function(b) Not String.IsNullOrWhiteSpace(b)).
                    Distinct(StringComparer.OrdinalIgnoreCase).
                    OrderBy(Function(b) b).
                    ToList()
            Catch
            End Try
        End If

        If branches.Count = 0 Then
            branches.AddRange(New String() {"Coimbatore", "Chennai", "Hyderabad", "Bengaluru", "Pune"})
        End If

        Return branches
    End Function

    Private Function NormalizeBranch(branch As String) As String
        If String.IsNullOrWhiteSpace(branch) Then Return "Unassigned"
        Dim b = branch.Trim()
        If b.IndexOf("Coimbatore", StringComparison.OrdinalIgnoreCase) >= 0 OrElse b.IndexOf("Head office", StringComparison.OrdinalIgnoreCase) >= 0 Then Return "Coimbatore"
        Return b
    End Function

    Private Function GetBranchLabel(branch As String) As String
        Dim b = NormalizeBranch(branch)
        If b = "Unassigned" Then Return "Unassigned"
        If b.IndexOf("Coimbatore", StringComparison.OrdinalIgnoreCase) >= 0 Then Return "Head Office - Coimbatore"
        Return "Branch - " & b
    End Function

    Private Function IsSameBranch(leftBranch As String, rightBranch As String) As Boolean
        Dim leftNorm = NormalizeBranch(leftBranch)
        Dim rightNorm = NormalizeBranch(rightBranch)
        Return leftNorm.Equals(rightNorm, StringComparison.OrdinalIgnoreCase) OrElse
               leftNorm.IndexOf(rightNorm, StringComparison.OrdinalIgnoreCase) >= 0 OrElse
               rightNorm.IndexOf(leftNorm, StringComparison.OrdinalIgnoreCase) >= 0
    End Function

    Private Function IsBranchAllowed(empBranch As String, selectedBranch As String) As Boolean
        If String.IsNullOrWhiteSpace(selectedBranch) OrElse selectedBranch.Equals("All Branches", StringComparison.OrdinalIgnoreCase) Then
            Return True
        End If

        Return IsSameBranch(empBranch, selectedBranch)
    End Function

    Private Function GetIconForType(reqType As String) As String
        If reqType Is Nothing Then Return "fa-bell"
        Select Case reqType.Trim().ToLower()
            Case "leave" : Return "fa-calendar-times"
            Case "permission" : Return "fa-user-clock"
            Case "half day", "halfday" : Return "fa-calendar-minus"
            Case "ot reg" : Return "fa-business-time"
            Case "late arrival" : Return "fa-clock"
            Case "onduty" : Return "fa-briefcase"
            Case "time change" : Return "fa-history"
            Case "comp off" : Return "fa-calendar-check"
            Case Else : Return "fa-bell"
        End Select
    End Function

    Private Function GetColorForStatus(status As String) As String
        If status Is Nothing Then Return "notif-pending"
        Select Case status.Trim().ToLower()
            Case "approved" : Return "notif-approved"
            Case "rejected" : Return "notif-rejected"
            Case Else : Return "notif-pending"
        End Select
    End Function

    Private Function FormatTimeAgo(dateStr As String) As String
        If String.IsNullOrEmpty(dateStr) Then Return ""
        Dim dt As DateTime
        If Not DateTime.TryParse(dateStr, dt) Then Return dateStr
        Dim diff = DateTime.Now - dt
        If diff.TotalMinutes < 1 Then Return "just now"
        If diff.TotalMinutes < 60 Then Return CInt(diff.TotalMinutes) & " min ago"
        If diff.TotalHours < 24 Then Return CInt(diff.TotalHours) & " hr ago"
        If diff.TotalDays < 7 Then Return CInt(diff.TotalDays) & " day(s) ago"
        Return dt.ToString("dd MMM yyyy")
    End Function

    Private Function TrimDetails(details As String) As String
        If String.IsNullOrEmpty(details) Then Return ""
        ' Extract Date field from Details string if present
        Dim lines = details.Split(New String() {"|", Chr(10), Chr(13)}, StringSplitOptions.RemoveEmptyEntries)
        For Each line In lines
            If line.Trim().StartsWith("Date:", StringComparison.OrdinalIgnoreCase) Then
                Return line.Trim()
            End If
        Next
        Return If(details.Length > 60, details.Substring(0, 57) & "...", details)
    End Function

    Public ReadOnly Property IsReusable() As Boolean Implements IHttpHandler.IsReusable
        Get
            Return False
        End Get
    End Property

End Class
