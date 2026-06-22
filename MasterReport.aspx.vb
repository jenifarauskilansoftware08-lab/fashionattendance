Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI
Imports System.Web.UI.WebControls

Partial Public Class MasterReport
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Attendance.InitializeData()
        If Not IsPostBack Then
            ' Set default value for the month period text box (YYYY-MM format for type="month").
            Dim currentDate As DateTime = DateTime.Now
            txtMonthPeriod.Text = currentDate.ToString("yyyy-MM")
            
            ' Populate Branch dropdown dynamically
            ddlBranch.Items.Clear()
            ddlBranch.Items.Add(New ListItem("All Branches", "All"))
            Dim branches = Attendance.Employees.Select(Function(em) em.Branch).Where(Function(b) Not String.IsNullOrEmpty(b)).Distinct().OrderBy(Function(b) b).ToList()
            For Each b In branches
                ddlBranch.Items.Add(New ListItem(b, b))
            Next
            
            BindMasterReport()
        End If
    End Sub

    Protected Sub Filter_Changed(ByVal sender As Object, ByVal e As EventArgs)
        BindMasterReport()
    End Sub

    Private Sub BindMasterReport()
        Dim monthStr As String = txtMonthPeriod.Text
        If String.IsNullOrEmpty(monthStr) Then Return

        Dim reportDate As DateTime
        If Not DateTime.TryParse(monthStr & "-01", reportDate) Then Return

        Dim year = reportDate.Year
        Dim month = reportDate.Month
        Dim daysInMonth = DateTime.DaysInMonth(year, month)
        Dim selectedBranch = ddlBranch.SelectedValue

        ' Update Badges
        lblMonthPeriod.Text = reportDate.ToString("MMMM yyyy")
        
        Dim reportData As New List(Of Object)()

        ' Calculate metrics for each employee
        For Each emp In Attendance.Employees
            ' Filter by branch if selected
            If selectedBranch <> "All" AndAlso Not emp.Branch.Equals(selectedBranch, StringComparison.OrdinalIgnoreCase) Then
                Continue For
            End If

            Dim presentCount As Integer = 0
            Dim halfDayCount As Integer = 0
            Dim onDutyCount As Integer = 0
            Dim leaveCount As Integer = 0
            Dim absentCount As Integer = 0
            Dim weekendCount As Integer = 0

            Dim empRecords = Attendance.AttendanceData.Where(Function(r) r.EmployeeId.Equals(emp.Id, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Year = year AndAlso r.AttendanceDate.Month = month).ToList()

            Dim daysToEvaluate As Integer = daysInMonth
            If year = DateTime.Today.Year AndAlso month = DateTime.Today.Month Then
                daysToEvaluate = DateTime.Today.Day
            ElseIf year > DateTime.Today.Year OrElse (year = DateTime.Today.Year AndAlso month > DateTime.Today.Month) Then
                daysToEvaluate = 0
            End If

            For d As Integer = 1 To daysInMonth
                Dim loopDate As New DateTime(year, month, d)
                Dim isWeekend As Boolean = (loopDate.DayOfWeek = DayOfWeek.Sunday)
                If isWeekend Then weekendCount += 1

                Dim rec = empRecords.FirstOrDefault(Function(r) r.AttendanceDate.Date = loopDate.Date)
                If rec IsNot Nothing Then
                    Dim stat = If(rec.Status, "").ToLower()
                    Select Case stat
                        Case "present"
                            presentCount += 1
                        Case "halfday"
                            halfDayCount += 1
                        Case "onduty"
                            onDutyCount += 1
                        Case "leave"
                            leaveCount += 1
                        Case "absent"
                            absentCount += 1
                        Case "permission"
                            presentCount += 1
                        Case Else
                            If Not String.IsNullOrEmpty(rec.InTime) Then
                                presentCount += 1
                            ElseIf d <= daysToEvaluate AndAlso Not isWeekend Then
                                absentCount += 1
                            End If
                    End Select
                Else
                    If d <= daysToEvaluate AndAlso Not isWeekend Then
                        absentCount += 1
                    End If
                End If
            Next

            Dim workedDays As Double = presentCount + onDutyCount + (halfDayCount * 0.5)
            Dim eligibleDays = daysInMonth - weekendCount

            reportData.Add(New With {
                .EmployeeId = emp.Id,
                .Name = emp.Name,
                .Role = emp.Role,
                .Initials = emp.Initials,
                .AvatarCssClass = emp.AvatarCssClass,
                .Branch = emp.Branch,
                .TotalDays = daysInMonth,
                .EligibleDays = eligibleDays,
                .Weekends = weekendCount,
                .PresentCount = presentCount,
                .HalfDayCount = halfDayCount,
                .OnDutyCount = onDutyCount,
                .WorkedDays = workedDays,
                .PaidLeaveCount = leaveCount,
                .UnpaidLeaveCount = absentCount
            })
        Next

        ' Update Totals (Footer)
        Dim totalPresent = reportData.Sum(Function(r) r IsNot Nothing AndAlso DirectCast(r, Object).PresentCount)
        Dim totalHalfDay = reportData.Sum(Function(r) r IsNot Nothing AndAlso DirectCast(r, Object).HalfDayCount)
        Dim totalOnDuty = reportData.Sum(Function(r) r IsNot Nothing AndAlso DirectCast(r, Object).OnDutyCount)
        Dim totalWorked = reportData.Sum(Function(r) r IsNot Nothing AndAlso DirectCast(r, Object).WorkedDays)
        Dim totalPaidLeave = reportData.Sum(Function(r) r IsNot Nothing AndAlso DirectCast(r, Object).PaidLeaveCount)
        Dim totalUnpaidLeave = reportData.Sum(Function(r) r IsNot Nothing AndAlso DirectCast(r, Object).UnpaidLeaveCount)
        Dim totalWeekends = reportData.Sum(Function(r) r IsNot Nothing AndAlso DirectCast(r, Object).Weekends)

        litTotalWeekends.Text = totalWeekends.ToString()
        litTotalPresent.Text = totalPresent.ToString()
        litTotalHalfDay.Text = totalHalfDay.ToString()
        litTotalOnDuty.Text = totalOnDuty.ToString()
        litTotalWorked.Text = totalWorked.ToString("F1")
        litTotalPaidLeave.Text = totalPaidLeave.ToString()
        litTotalUnpaidLeave.Text = totalUnpaidLeave.ToString()

        ' Update coverage badge (using average or total)
        lblPeriodCoverage.Text = String.Format("{0} / {1} Total Days", totalWorked.ToString("F0"), daysInMonth * reportData.Count)

        rptMasterReport.DataSource = reportData
        rptMasterReport.DataBind()
    End Sub

    Protected Function GetSubtleClass(ByVal count As Object) As String
        If count Is Nothing OrElse count.ToString() = "0" Then
            Return "val-subtle"
        End If
        Return ""
    End Function

    Protected Sub btnPrintReport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnPrintReport.Click
        ' Printing is handled client-side via OnClientClick window.print()
    End Sub

End Class

