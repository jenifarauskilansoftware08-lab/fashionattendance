Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Collections.Generic
Imports System.Linq
Imports System.Globalization

Partial Public Class empLeaveLedger
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            If Session("AdminId") Is Nothing Then
                If phAdminFilter IsNot Nothing Then phAdminFilter.Visible = False
            End If
            LoadEmployeeFilter()
            BindLeaveRepeater()
        End If
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindLeaveRepeater()
    End Sub

    Private Sub BindLeaveRepeater()
        Attendance.LoadDataFromFile()
        Attendance.InitializeData()
        empAttendance.LoadRequestsFromFile()

        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        Dim isAdmin As Boolean = Session("AdminId") IsNot Nothing

        ' 1. Get Approved Leaves from AttendanceData
        Dim approvedLeaveRecords = Attendance.AttendanceData.
            Where(Function(r) r IsNot Nothing AndAlso (isAdmin OrElse r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase)) AndAlso
                              Not String.IsNullOrEmpty(r.Status) AndAlso
                              r.Status.ToLower() = "leave").
            GroupBy(Function(r)
Dim fromDate = If(r.LeaveFromDate.HasValue, r.LeaveFromDate.Value.Date, r.AttendanceDate.Date)
                        Dim toDate = If(r.LeaveToDate.HasValue, r.LeaveToDate.Value.Date, fromDate)
                        Dim req = If(String.IsNullOrEmpty(r.RequestNo), "", r.RequestNo.Trim())
                        Return r.EmployeeId & "|" & req & "|" & fromDate.ToString("yyyyMMdd") & "|" & toDate.ToString("yyyyMMdd")
                    End Function).
            Select(Function(g) g.OrderBy(Function(r) r.AttendanceDate).First()).
            ToList()

        Dim approvedLeaves = (From r In approvedLeaveRecords
                      Select New With {
                          .EmployeeId = r.EmployeeId,
                          .EmployeeName = If(Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(r.EmployeeId, StringComparison.OrdinalIgnoreCase)) IsNot Nothing, Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(r.EmployeeId, StringComparison.OrdinalIgnoreCase)).Name, "User"),
                          .EmployeeRole = If(Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(r.EmployeeId, StringComparison.OrdinalIgnoreCase)) IsNot Nothing, Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(r.EmployeeId, StringComparison.OrdinalIgnoreCase)).Role, "Employee"),
                          .Initials = GetInitials(If(Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(r.EmployeeId, StringComparison.OrdinalIgnoreCase)) IsNot Nothing, Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(r.EmployeeId, StringComparison.OrdinalIgnoreCase)).Name, "User")),
                          .DateRange = If(r.LeaveToDate.HasValue AndAlso r.LeaveFromDate.HasValue AndAlso r.LeaveFromDate.Value <> r.LeaveToDate.Value, 
                                         $"{r.LeaveFromDate.Value:dd-MM-yyyy} to {r.LeaveToDate.Value:dd-MM-yyyy}", 
                                         r.AttendanceDate.ToString("dd-MM-yyyy")),
                          .FromDate = If(r.LeaveFromDate.HasValue, r.LeaveFromDate.Value, r.AttendanceDate),
                          .DaysCount = GetDaysCount(r),
                          .DeductionAmount = GetLeaveDeduction(r.EmployeeId, GetDaysCount(r)),
                          .Reason = r.LeaveReason,
                          .Details = "Approved Leave",
                          .RequestNo = If(String.IsNullOrEmpty(r.RequestNo), "-", r.RequestNo),
                          .RequestedOn = FormatRequestedOn(r.RequestedOn),
                          .AvatarBgColor = "#f1f5f9",
                          .AvatarTextColor = "#1e293b",
                          .AvatarBorderColor = "#e2e8f0",
                          .Status = "Approved"
                      }).ToList()

        ' 2. Get Pending Leaves from EmpRequests
        Dim pendingLeaves = (From r In empAttendance.EmpRequests
                            Where (isAdmin OrElse r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase)) AndAlso _
                            r.RequestType.Equals("Leave", StringComparison.OrdinalIgnoreCase) AndAlso _
                            r.Status.Equals("Pending", StringComparison.OrdinalIgnoreCase)
                            Select New With {
                                .EmployeeId = r.EmployeeId,
                                .EmployeeName = r.EmployeeName,
                                .EmployeeRole = "Staff",
                                .Initials = GetInitials(r.EmployeeName),
                                .DateRange = ParseLeaveRangeSafe(r.Details),
                                .FromDate = ParseLeaveDateSafe(r.Details, "Leave From: "),
                                .DaysCount = ParseLeaveDaysSafe(r.Details),
                                .DeductionAmount = GetLeaveDeduction(r.EmployeeId, ParseLeaveDaysSafe(r.Details)),
                                .Reason = ParseLeaveReasonSafe(r.Details),
                                .Details = "Pending Approval",
                                .RequestNo = r.RequestNo,
                                .RequestedOn = r.RequestDateTime,
                                .AvatarBgColor = "#eff6ff",
                                .AvatarTextColor = "#3b82f6",
                                .AvatarBorderColor = "#dbeafe",
                                .Status = "Pending"
                            }).ToList()

        ' Combine and sort
        Dim allLeaves = approvedLeaves.Cast(Of Object)().Union(pendingLeaves.Cast(Of Object)()).ToList()
        
        ' Filters
        Dim filterEmp = ddlFilterEmployee.SelectedValue
        Dim filterStart As DateTime
        Dim filterEnd As DateTime
        Dim hasStartDate = TryParseFilterDate(txtFilterFromDate.Text, filterStart)
        Dim hasEndDate = TryParseFilterDate(txtFilterToDate.Text, filterEnd)

        Dim filteredLeaves = allLeaves.Where(Function(l)
                                                 Dim empIdObj = l.GetType().GetProperty("EmployeeName").GetValue(l, Nothing)
                                                 Dim empId = If(empIdObj IsNot Nothing, empIdObj.ToString(), "")
                                                 Dim fDateObj = l.GetType().GetProperty("FromDate").GetValue(l, Nothing)
                                                 Dim fDate = If(fDateObj IsNot Nothing, CType(fDateObj, DateTime), DateTime.MinValue)
                                                 
                                                 Dim matchEmp = String.IsNullOrEmpty(filterEmp) OrElse empId.IndexOf(filterEmp, StringComparison.OrdinalIgnoreCase) >= 0
                                                 Dim matchDate = True
                                                 If hasStartDate Then matchDate = matchDate AndAlso fDate.Date >= filterStart.Date
                                                 If hasEndDate Then matchDate = matchDate AndAlso fDate.Date <= filterEnd.Date
                                                 
                                                 Return matchEmp AndAlso matchDate
                                             End Function).ToList()

                Dim sortedLeaves = filteredLeaves.OrderBy(Function(l)
                                                           Dim pDate = l.GetType().GetProperty("FromDate").GetValue(l, Nothing)
                                                           Return If(pDate IsNot Nothing, CType(pDate, DateTime), DateTime.MinValue)
                                                       End Function).ToList()

        ' Calculate CL Logic
        Dim clUsageTracker As New Dictionary(Of String, Double)()
        Dim finalDisplayLeaves As New List(Of Object)()

        For Each l In sortedLeaves
            Dim empId = l.GetType().GetProperty("EmployeeId").GetValue(l, Nothing).ToString()
            Dim fDateObj = l.GetType().GetProperty("FromDate").GetValue(l, Nothing)
            Dim fDate = If(fDateObj IsNot Nothing, CType(fDateObj, DateTime), DateTime.MinValue)
            Dim daysCountStr = l.GetType().GetProperty("DaysCount").GetValue(l, Nothing).ToString()
            
            Dim calcDur As Double = 1
            If daysCountStr.Contains(" ") Then Double.TryParse(daysCountStr.Split(" "c)(0), calcDur)

            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(empId, StringComparison.OrdinalIgnoreCase))
            
            Dim isEligibleForCL As Boolean = False
            If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.JoinedDate) Then
                Dim jDate As DateTime
                Dim formats As String() = {"dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy", "d-M-yyyy", "M/d/yyyy"}
                If DateTime.TryParseExact(emp.JoinedDate, formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, jDate) Then
                    If jDate > DateTime.MinValue AndAlso fDate >= jDate.AddMonths(6) Then
                        isEligibleForCL = True
                    End If
                ElseIf DateTime.TryParse(emp.JoinedDate, jDate) Then
                    If jDate > DateTime.MinValue AndAlso fDate >= jDate.AddMonths(6) Then
                        isEligibleForCL = True
                    End If
                End If
            End If

            Dim deductionDays As Double = calcDur
            Dim clAppliedStr As String = "-"
            
            If isEligibleForCL Then
                Dim monthKey = empId.ToLower() & fDate.ToString("yyyyMM")
                Dim accumulatedCL As Double = 0
                If clUsageTracker.ContainsKey(monthKey) Then accumulatedCL = clUsageTracker(monthKey)

                Dim remainingCL = Math.Max(0.0, 1.0 - accumulatedCL) ' 1 free leave per month
                If remainingCL > 0 Then
                    Dim freeApplied = Math.Min(calcDur, remainingCL)
                    deductionDays = calcDur - freeApplied
                    clUsageTracker(monthKey) = accumulatedCL + freeApplied
                    clAppliedStr = freeApplied.ToString() & If(freeApplied = 1, " Day", " Days")
                End If
            End If

            Dim deductionAmountStr As String = "0.00"
            If deductionDays > 0 AndAlso emp IsNot Nothing AndAlso emp.BaseSalary > 0 Then
                Dim dailyRate As Decimal = emp.BaseSalary / 30D
                Dim amount As Decimal = CDec(deductionDays) * dailyRate
                deductionAmountStr = "₹" & amount.ToString("N2")
            ElseIf deductionDays > 0 Then
                deductionAmountStr = "₹" & (deductionDays * 500).ToString("N2") ' Fallback
            Else
                deductionAmountStr = "0.00"
            End If

            ' Create new anonymous object to hold the CLApplied and updated DeductionAmount
            finalDisplayLeaves.Add(New With {
                .EmployeeId = empId,
                .EmployeeName = l.GetType().GetProperty("EmployeeName").GetValue(l, Nothing),
                .EmployeeRole = l.GetType().GetProperty("EmployeeRole").GetValue(l, Nothing),
                .Initials = l.GetType().GetProperty("Initials").GetValue(l, Nothing),
                .DateRange = l.GetType().GetProperty("DateRange").GetValue(l, Nothing),
                .FromDate = fDate,
                .DaysCount = daysCountStr,
                .Reason = l.GetType().GetProperty("Reason").GetValue(l, Nothing),
                .Details = l.GetType().GetProperty("Details").GetValue(l, Nothing),
                .RequestNo = l.GetType().GetProperty("RequestNo").GetValue(l, Nothing),
                .RequestedOn = l.GetType().GetProperty("RequestedOn").GetValue(l, Nothing),
                .AvatarBgColor = l.GetType().GetProperty("AvatarBgColor").GetValue(l, Nothing),
                .AvatarTextColor = l.GetType().GetProperty("AvatarTextColor").GetValue(l, Nothing),
                .AvatarBorderColor = l.GetType().GetProperty("AvatarBorderColor").GetValue(l, Nothing),
                .Status = l.GetType().GetProperty("Status").GetValue(l, Nothing),
                .CLApplied = clAppliedStr,
                .DeductionAmount = deductionAmountStr
            })
        Next

        ' Sort again by descending date for display
        finalDisplayLeaves = finalDisplayLeaves.OrderByDescending(Function(l) l.GetType().GetProperty("FromDate").GetValue(l, Nothing)).ToList()

        ' Metrics
        Dim totalRecords = finalDisplayLeaves.Count
        Dim totalLeavesCount As Double = 0
        Dim approvedCount = 0
        
        For Each l In finalDisplayLeaves
            Dim daysCountStr = l.GetType().GetProperty("DaysCount").GetValue(l, Nothing).ToString()
            Dim daysVal As Double = 1
            If daysCountStr.Contains(" ") Then Double.TryParse(daysCountStr.Split(" "c)(0), daysVal)
            
            Dim status = l.GetType().GetProperty("Status").GetValue(l, Nothing).ToString()
            If status.Equals("Approved", StringComparison.OrdinalIgnoreCase) Then
                totalLeavesCount += daysVal
                approvedCount += 1
            End If
        Next
        
        litTotalRecords.Text = totalRecords.ToString()
        If hasStartDate AndAlso hasEndDate Then
            Dim span = (filterEnd - filterStart).Days + 1
            litDateRange.Text = If(span = 1, "1 Day", span & " Days")
            litDateRangeSub.Text = filterStart.ToString("dd MMM") & " - " & filterEnd.ToString("dd MMM yyyy")
        Else
            litDateRange.Text = "All Time"
            litDateRangeSub.Text = "-"
        End If
        
        litTotalLeaves.Text = totalLeavesCount.ToString() & If(totalLeavesCount = 1, " Day", " Days")
        litApprovedCount.Text = approvedCount.ToString()

        rptLeaveEntries.DataSource = finalDisplayLeaves
        rptLeaveEntries.DataBind()
    End Sub

    Private Sub LoadEmployeeFilter()
        If ddlFilterEmployee Is Nothing Then Return

        Attendance.LoadDataFromFile()
        Attendance.InitializeData()

        ddlFilterEmployee.Items.Clear()
        ddlFilterEmployee.Items.Add(New ListItem("All Employees", ""))

        For Each emp In Attendance.Employees.OrderBy(Function(e) e.Name)
            ddlFilterEmployee.Items.Add(New ListItem(emp.Name, emp.Name))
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

    ' Safe parsing helpers for Leave Requests
    Private Function ParseLeaveRangeSafe(details As String) As String
        Try
            If String.IsNullOrEmpty(details) Then Return "-"
            Dim fromDate = "", toDate = ""
            If details.Contains("Leave From: ") Then
                Dim startIdx = details.IndexOf("Leave From: ") + 12
                Dim endIdx = details.IndexOf(" To: ", startIdx)
                If endIdx <> -1 Then fromDate = details.Substring(startIdx, endIdx - startIdx).Trim()
            End If
            If details.Contains(" To: ") Then
                Dim startIdx = details.IndexOf(" To: ") + 5
                Dim endIdx = details.IndexOf(",", startIdx)
                If endIdx = -1 Then endIdx = details.Length
                toDate = details.Substring(startIdx, endIdx - startIdx).Trim()
            End If
            If Not String.IsNullOrEmpty(fromDate) AndAlso Not String.IsNullOrEmpty(toDate) Then
                Return fromDate & " to " & toDate
            End If
            Return If(String.IsNullOrEmpty(fromDate), "-", fromDate)
        Catch
            Return "-"
        End Try
    End Function

    Private Function ParseLeaveDateSafe(details As String, marker As String) As DateTime
        Try
            If String.IsNullOrEmpty(details) OrElse Not details.Contains(marker) Then Return DateTime.MinValue
            Dim startIdx = details.IndexOf(marker) + marker.Length
            Dim endIdx = details.IndexOf(If(marker.Contains("From"), " To: ", ","), startIdx)
            If endIdx = -1 Then endIdx = details.Length
            Dim dateStr = details.Substring(startIdx, endIdx - startIdx).Trim()
            Dim dt As DateTime
            If TryParseFilterDate(dateStr, dt) Then
                Return dt
            End If
        Catch
        End Try
        Return DateTime.MinValue
    End Function

    Private Function ParseLeaveDaysSafe(details As String) As String
        Try
            If details.Contains("Days: ") Then
                Dim startIdx = details.IndexOf("Days: ") + 6
                Dim endIdx = details.IndexOf(",", startIdx)
                If endIdx = -1 Then endIdx = details.Length
                Dim days = details.Substring(startIdx, endIdx - startIdx).Trim()
                Return If(days = "1", "1 Day", days & " Days")
            End If
        Catch
        End Try
        Return "1 Day"
    End Function

    Private Function ParseLeaveReasonSafe(details As String) As String
        Try
            If details.Contains("Reason: ") Then
                Dim startIdx = details.IndexOf("Reason: ") + 8
                Dim endIdx = details.IndexOf(",", startIdx)
                If endIdx = -1 Then endIdx = details.Length
                Return details.Substring(startIdx, endIdx - startIdx).Trim()
            End If
        Catch
        End Try
        Return "-"
    End Function

    Private Function GetDaysCount(r As AttendanceRecord) As String
        If r.LeaveFromDate.HasValue AndAlso r.LeaveToDate.HasValue Then
            Dim days As Integer = 0
            Dim tempDate As DateTime = r.LeaveFromDate.Value.Date
            While tempDate <= r.LeaveToDate.Value.Date
                If tempDate.DayOfWeek <> DayOfWeek.Sunday Then
                    days += 1
                End If
                tempDate = tempDate.AddDays(1)
            End While
            Return If(days = 1, "1 Day", days & " Days")
        End If
        Return "1 Day"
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

    Private Function GetLeaveDeduction(empId As String, daysCountStr As String) As String
        Try
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(empId, StringComparison.OrdinalIgnoreCase))
            If emp IsNot Nothing AndAlso emp.BaseSalary > 0 Then
                Dim daysVal As Double = 1
                If daysCountStr.Contains(" ") Then
                    Double.TryParse(daysCountStr.Split(" "c)(0), daysVal)
                End If
                Dim dailyRate As Decimal = emp.BaseSalary / 30D
                Dim deduction As Decimal = CDec(daysVal) * dailyRate
                Return "₹" & deduction.ToString("N2")
            End If
        Catch
        End Try
        Return "-"
    End Function

    Protected Sub btnSaveEntry_Click(ByVal sender As Object, ByVal e As EventArgs)
        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        
        Dim fromDate As Date
        Dim toDate As Date
        Dim reason As String = txtReason.Text

        If Not Date.TryParse(txtFromDate.Text, fromDate) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "alert", "alert('Invalid From Date');", True)
            Return
        End If

        If Not Date.TryParse(txtToDate.Text, toDate) Then
            toDate = fromDate
        End If

        Attendance.LoadDataFromFile()
        
        Dim newRec As New AttendanceRecord With {
            .EmployeeId = userId,
            .AttendanceDate = fromDate,
            .Status = "leave",
            .LeaveFromDate = fromDate,
            .LeaveToDate = toDate,
            .LeaveReason = reason,
            .InTime = "",
            .OutTime = ""
        }

        Attendance.AttendanceData.Add(newRec)
        Attendance.SaveDataToFile()

        BindLeaveRepeater()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeModal(); alert('Leave entry saved!');", True)
    End Sub

    Public Function GetAvatarStyle(ByVal bgColor As Object, ByVal textColor As Object, ByVal borderColor As Object) As String
        Return String.Format("background: {0}; color: {1}; border-color: {2};", bgColor, textColor, borderColor)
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

    Protected Sub BtnViewRow_Click(sender As Object, e As EventArgs)
        Dim btn As Button = CType(sender, Button)
        Dim args As String() = btn.CommandArgument.Split(";"c)
        If args.Length = 2 Then
            Dim empId As String = args(0)
            Dim dateStr As String = args(1)

            Attendance.LoadDataFromFile()
            If Attendance.AttendanceData IsNot Nothing Then
                Dim record = Attendance.AttendanceData.FirstOrDefault(Function(a) a.EmployeeId = empId AndAlso a.AttendanceDate.ToString("yyyy-MM-dd") = dateStr AndAlso a.Status.ToLower() = "leave")

                If record IsNot Nothing Then
                    Dim emp = Attendance.Employees.FirstOrDefault(Function(empObj) empObj.Id.Equals(record.EmployeeId, StringComparison.OrdinalIgnoreCase))
                    Dim empName = If(emp IsNot Nothing, emp.Name, record.EmployeeId)

                    ddlEmployee.Items.Clear()
                    ddlEmployee.Items.Add(New ListItem(empName, record.EmployeeId))
                    ddlEmployee.SelectedValue = record.EmployeeId

                    txtFromDate.Text = If(record.LeaveFromDate.HasValue, record.LeaveFromDate.Value.ToString("yyyy-MM-dd"), record.AttendanceDate.ToString("yyyy-MM-dd"))
                    txtToDate.Text = If(record.LeaveToDate.HasValue, record.LeaveToDate.Value.ToString("yyyy-MM-dd"), record.AttendanceDate.ToString("yyyy-MM-dd"))
                    txtReason.Text = record.LeaveReason

                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenModalScript", "openModal();", True)
                End If
            End If
        End If
    End Sub
    End Class



