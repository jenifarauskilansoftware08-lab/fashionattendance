Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI
Imports System.Web.UI.WebControls

Partial Public Class empMasterReport
    Inherits System.Web.UI.Page

    Protected WithEvents rptMasterReport As Global.System.Web.UI.WebControls.Repeater

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            If Session("AdminId") Is Nothing Then
                If phAdminFilter IsNot Nothing Then phAdminFilter.Visible = False
            End If

            Dim currentDate As DateTime = DateTime.Now
            txtMonthPeriod.Text = currentDate.ToString("yyyy-MM")
            lblMonthPeriod.Text = currentDate.ToString("MMMM yyyy")
            
            LoadMasterReport()
        End If
    End Sub

    Private Sub LoadMasterReport()
        Attendance.LoadDataFromFile()
        Attendance.InitializeData()

        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        Dim selectedMonthStr As String = txtMonthPeriod.Text
        Dim reportDate As DateTime = DateTime.Now
        If Not String.IsNullOrEmpty(selectedMonthStr) Then
            DateTime.TryParse(selectedMonthStr & "-01", reportDate)
        End If

        Dim month = reportDate.Month
        Dim year = reportDate.Year
        Dim totalDaysInMonth = DateTime.DaysInMonth(year, month)

        ' Filter records for this month and user
        Dim myRecords = Attendance.AttendanceData.Where(Function(r) r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase) AndAlso _
                                                        r.AttendanceDate.Month = month AndAlso r.AttendanceDate.Year = year).ToList()

        Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e IsNot Nothing AndAlso (e.Id IsNot Nothing AndAlso e.Id IsNot Nothing AndAlso e.Id.Equals(userId, StringComparison.OrdinalIgnoreCase)))
        
        Dim reportData As New List(Of Object)()
        
        If emp IsNot Nothing Then
            Dim presentCount = myRecords.Where(Function(r) r IsNot Nothing AndAlso r.Status.ToLower() = "present").Count()
            Dim halfDayCount = myRecords.Where(Function(r) r IsNot Nothing AndAlso r.Status.ToLower() = "halfday").Count()
            Dim onDutyCount = myRecords.Where(Function(r) r IsNot Nothing AndAlso r.Status.ToLower() = "onduty").Count()
            Dim leaveCount = myRecords.Where(Function(r) r IsNot Nothing AndAlso r.Status.ToLower() = "leave").Count()

            ' Mock weekend calculation (approx 4 per month)
            Dim weekends = 4 
            
            reportData.Add(New With {
                .EmployeeName = emp.Name,
                .EmployeeRole = emp.Role,
                .Branch = emp.Branch.ToUpper(),
                .EligibleDays = (totalDaysInMonth - weekends) & "/" & totalDaysInMonth,
                .Weekends = weekends,
                .PresentDays = presentCount,
                .HalfDays = halfDayCount,
                .OnDutyDays = onDutyCount,
                .WorkedDays = (presentCount + (halfDayCount * 0.5) + onDutyCount).ToString("F1"),
                .PaidLeave = 0,
                .UnpaidLeave = leaveCount,
                .AvatarColor = "blue"
            })

            lblPeriodCoverage.Text = String.Format("{0} / {1} Days", (presentCount + onDutyCount + halfDayCount), totalDaysInMonth)
        End If

        rptMasterReport.DataSource = reportData
        rptMasterReport.DataBind()
    End Sub

    Protected Function GetInitials(nameObj As Object) As String
        Dim name As String = If(nameObj IsNot Nothing, nameObj.ToString(), "User")
        Dim parts = name.Trim().Split(New Char() {" "c}, StringSplitOptions.RemoveEmptyEntries)
        If parts.Length >= 2 Then
            Return (parts(0)(0) & parts(parts.Length - 1)(0)).ToString().ToUpper()
        ElseIf parts.Length = 1 Then
            Return parts(0)(0).ToString().ToUpper()
        End If
        Return "U"
    End Function

    Protected Sub btnPrintReport_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnPrintReport.Click
        ' Server-side logic if needed
    End Sub

End Class

