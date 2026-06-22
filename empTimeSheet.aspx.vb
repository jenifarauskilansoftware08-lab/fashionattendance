Imports System
Imports System.Collections.Generic
Imports System.Globalization
Imports System.Linq
Imports System.Web.UI
Imports System.Web.UI.WebControls

Partial Public Class empTimeSheet
    Inherits System.Web.UI.Page



    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        ' Enforce authentication
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            Attendance.Employees = Attendance.LoadEmployeesFromDb()
            Attendance.LoadDataFromFile()

            ' Administrative vs Employee view
            If Session("AdminId") IsNot Nothing Then
                phAdminFilter.Visible = True
                PopulateEmployeeList()
            Else
                phAdminFilter.Visible = False
            End If

            ' Default date range: current month
            Dim today = DateTime.Today
            txtStartDate.Text = New DateTime(today.Year, today.Month, 1).ToString("yyyy-MM-dd")
            txtEndDate.Text = today.ToString("yyyy-MM-dd")
            
            LoadTimeSheet()
        End If
    End Sub

    Private Sub PopulateEmployeeList()
        ddlEmployeeFilter.Items.Clear()
        ' Add All option for admins
        ddlEmployeeFilter.Items.Add(New ListItem("All Employees (Current Branch)", "ALL"))

        ' Filter employees by branch from query string or session
        Dim activeBranch = BranchHelper.GetBranch(Request)
        Dim filteredEmps = BranchHelper.FilterEmployeesByBranch(Attendance.Employees, activeBranch)

        For Each emp In filteredEmps.OrderBy(Function(x) x.Name)
            ddlEmployeeFilter.Items.Add(New ListItem(emp.Name & " (" & emp.Id & ")", emp.Id))
        Next

        ' Initial selection from query string if available
        Dim targetId = Request.QueryString("empId")
        If Not String.IsNullOrEmpty(targetId) Then
            Dim item = ddlEmployeeFilter.Items.FindByValue(targetId)
            If item IsNot Nothing Then item.Selected = True
        End If
    End Sub

    Protected Sub btnSearch_Click(sender As Object, e As EventArgs)
        LoadTimeSheet()
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        LoadTimeSheet()
    End Sub

    Protected Sub btnPrint_Click(sender As Object, e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "PrintScript", "window.print();", True)
    End Sub

    Private Sub LoadTimeSheet()
        Attendance.LoadDataFromFile()
        
        Dim startDt As DateTime
        Dim endDt As DateTime
        If Not TryParseFilterDate(txtStartDate.Text, startDt) Then startDt = New DateTime(DateTime.Today.Year, DateTime.Today.Month, 1)
        If Not TryParseFilterDate(txtEndDate.Text, endDt) Then endDt = DateTime.Today

        Dim activeBranch = BranchHelper.GetBranch(Request)
        Dim reportItems = New List(Of Object)()

        ' Decide which employees to include
        Dim targetEmps = New List(Of Employee)()
        If Session("AdminId") IsNot Nothing Then
            Dim selectedVal = ddlEmployeeFilter.SelectedValue
            If selectedVal = "ALL" OrElse String.IsNullOrEmpty(selectedVal) Then
                targetEmps = BranchHelper.FilterEmployeesByBranch(Attendance.Employees, activeBranch)
            Else
                Dim emp = Attendance.Employees.FirstOrDefault(Function(x) x.Id = selectedVal)
                if emp IsNot Nothing Then targetEmps.Add(emp)
            End If
        Else
            Dim empId = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
            Dim emp = Attendance.Employees.FirstOrDefault(Function(x) x.Id.Equals(empId, StringComparison.OrdinalIgnoreCase))
            if emp IsNot Nothing Then targetEmps.Add(emp)
        End If

        ' Generate records
        For Each emp In targetEmps
            Dim loopDate = startDt.Date
            While loopDate <= endDt.Date
                Dim rec = Attendance.AttendanceData.FirstOrDefault(Function(r) r.EmployeeId.Equals(emp.Id, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = loopDate)
                
                Dim statusTxt = "NOT MARKED"
                Dim inT = "--"
                Dim outT = "--"
                Dim lOut = "--"
                Dim lIn = "--"
                Dim perm = "--"

                Dim appBy = ""
                Dim appAt = ""

                If rec IsNot Nothing Then
                    statusTxt = If(String.IsNullOrEmpty(rec.Status), "NOT MARKED", rec.Status.ToUpper())
                    inT = FormatTime(rec.InTime)
                    outT = FormatTime(rec.OutTime)
                    lOut = FormatTime(rec.LunchStartTime)
                    lIn = FormatTime(rec.LunchEndTime)
                    perm = If(String.IsNullOrEmpty(rec.PermissionHours), "--", rec.PermissionHours)
                    appBy = If(String.IsNullOrEmpty(rec.ApprovedBy), "", rec.ApprovedBy)
                    appAt = If(String.IsNullOrEmpty(rec.ApprovedAt), "", rec.ApprovedAt)
                End If

                reportItems.Add(New With {
                    .EmployeeName = emp.Name,
                    .AttendanceDate = loopDate,
                    .Status = statusTxt,
                    .InTime = inT,
                    .OutTime = outT,
                    .LunchOutTime = lOut,
                    .LunchInTime = lIn,
                    .PermissionHours = perm,
                    .ApprovedBy = appBy,
                    .ApprovedAt = appAt
                })
                loopDate = loopDate.AddDays(1)
            End While
        Next

        ' Bind to repeater
        rptTimeSheet.DataSource = reportItems.OrderByDescending(Function(x) x.AttendanceDate).ThenBy(Function(x) x.EmployeeName).ToList()
        rptTimeSheet.DataBind()
    End Sub

    Public Function GetWorkDuration(inTimeObj As Object, outTimeObj As Object) As String
        Dim iVal = If(inTimeObj IsNot Nothing, inTimeObj.ToString(), "")
        Dim oVal = If(outTimeObj IsNot Nothing, outTimeObj.ToString(), "")
        If iVal = "--" OrElse oVal = "--" OrElse String.IsNullOrEmpty(iVal) OrElse String.IsNullOrEmpty(oVal) Then Return "--"
        Try
            Dim t1 As DateTime, t2 As DateTime
            If DateTime.TryParse(iVal, t1) AndAlso DateTime.TryParse(oVal, t2) Then
                Dim diff = t2 - t1
                If diff.TotalMinutes > 0 Then
                    Return String.Format("{0}h {1}m", Math.Floor(diff.TotalHours), diff.Minutes)
                End If
            End If
        Catch
        End Try
        Return "--"
    End Function

    Public Function GetOTHours(outTimeObj As Object) As String
        Dim oVal = If(outTimeObj IsNot Nothing, outTimeObj.ToString(), "")
        If oVal = "--" OrElse String.IsNullOrEmpty(oVal) Then Return "--"
        Try
            Dim t As DateTime
            If DateTime.TryParse(oVal, t) Then
                Dim shiftEnd = New DateTime(t.Year, t.Month, t.Day, 18, 0, 0) ' 6 PM
                If t > shiftEnd Then
                    Dim diff = t - shiftEnd
                    Return String.Format("{0}h {1}m", Math.Floor(diff.TotalHours), diff.Minutes)
                End If
            End If
        Catch
        End Try
        Return "--"
    End Function

    Private Function FormatTime(val As String) As String
        If String.IsNullOrEmpty(val) OrElse val = "--" Then Return "--"
        Dim dt As DateTime
        If DateTime.TryParse(val, dt) Then Return dt.ToString("hh:mm tt")
        Return val
    End Function

    Private Function TryParseFilterDate(value As String, ByRef parsed As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(value) Then Return False

        Dim formats As String() = {"yyyy-MM-dd", "dd-MM-yyyy", "dd/MM/yyyy", "MM/dd/yyyy", "MMM dd, yyyy", "MMM d, yyyy"}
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
End Class

