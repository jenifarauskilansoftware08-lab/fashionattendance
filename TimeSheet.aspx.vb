Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI
Imports System.Web.UI.WebControls

Partial Public Class TimeSheet
    Inherits System.Web.UI.Page



    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            Attendance.Employees = Attendance.LoadEmployeesFromDb()
            Attendance.LoadDataFromFile()
            PopulateEmployeeList()

            Dim today = DateTime.Today
            txtStartDate.Text = New DateTime(today.Year, today.Month, 1).ToString("yyyy-MM-dd")
            txtEndDate.Text = today.ToString("yyyy-MM-dd")

            LoadTimeSheet()
        End If
    End Sub

    Private Sub PopulateEmployeeList()
        ddlEmployeeFilter.Items.Clear()
        ddlEmployeeFilter.Items.Add(New ListItem("All Employees", "ALL"))

        Dim activeBranch = BranchHelper.GetBranch(Request)
        Dim filteredEmps = BranchHelper.FilterEmployeesByBranch(Attendance.Employees, activeBranch)

        For Each emp In filteredEmps.OrderBy(Function(x) x.Name)
            ddlEmployeeFilter.Items.Add(New ListItem(emp.Name & " (" & emp.Id & ")", emp.Id))
        Next
    End Sub

    Protected Sub btnSearch_Click(sender As Object, e As EventArgs)
        LoadTimeSheet()
    End Sub

    Protected Sub btnPrint_Click(sender As Object, e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "PrintScript", "window.print();", True)
    End Sub

    Private Sub LoadTimeSheet()
        Attendance.LoadDataFromFile()

        Dim startDt As DateTime
        Dim endDt As DateTime
        If Not DateTime.TryParse(txtStartDate.Text, startDt) Then startDt = New DateTime(DateTime.Today.Year, DateTime.Today.Month, 1)
        If Not DateTime.TryParse(txtEndDate.Text, endDt) Then endDt = DateTime.Today

        Dim activeBranch = BranchHelper.GetBranch(Request)
        Dim reportItems = New List(Of Object)()

        Dim targetEmps = New List(Of Employee)()
        Dim selectedVal = ddlEmployeeFilter.SelectedValue
        If selectedVal = "ALL" OrElse String.IsNullOrEmpty(selectedVal) Then
            targetEmps = BranchHelper.FilterEmployeesByBranch(Attendance.Employees, activeBranch)
        Else
            Dim emp = Attendance.Employees.FirstOrDefault(Function(x) x.Id = selectedVal)
            If emp IsNot Nothing Then targetEmps.Add(emp)
        End If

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
                Dim otH = "--"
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

                    ' OT logic priority: 1. Approved OT hrs in notes 2. Calculated from out time
                    Dim hasApprovedOT As Boolean = False
                    If Not String.IsNullOrEmpty(rec.HalfDayReason) AndAlso rec.HalfDayReason.Contains("OT Approved: ") Then
                        Try
                            Dim reasonPart = rec.HalfDayReason.Split("|"c).FirstOrDefault(Function(s) s.Contains("OT Approved: "))
                            If Not String.IsNullOrEmpty(reasonPart) Then
                                otH = reasonPart.Replace("OT Approved: ", "").Trim()
                                hasApprovedOT = True
                            End If
                        Catch
                        End Try
                    End If

                    If Not hasApprovedOT Then
                        Dim endH As Integer = 18
                        Dim endM As Integer = 0
                        If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.Shift) Then
                            Dim shiftText = emp.Shift.ToLower()
                            If shiftText.Contains("10") AndAlso shiftText.Contains("7") Then
                                endH = 19 : endM = 0
                            ElseIf shiftText.Contains("9:30") OrElse shiftText.Contains("09:30") Then
                                endH = 18 : endM = 30
                            End If
                        End If
                        
                        If Not String.IsNullOrEmpty(rec.OutTime) Then
                            Dim dtOut As DateTime
                            If DateTime.TryParse(rec.OutTime, dtOut) Then
                                Dim shiftEnd = New DateTime(dtOut.Year, dtOut.Month, dtOut.Day, endH, endM, 0)
                                If dtOut > shiftEnd Then
                                    Dim diff = dtOut - shiftEnd
                                    otH = String.Format("{0}h {1}m", Math.Floor(diff.TotalHours), diff.Minutes)
                                End If
                            End If
                        End If
                    End If
                End If

                reportItems.Add(New With {
                    .EmployeeId = emp.Id,
                    .EmployeeName = emp.Name,
                    .AttendanceDate = loopDate.ToString("dd-MM-yyyy"),
                    .Status = statusTxt,
                    .InTime = inT,
                    .OutTime = outT,
                    .LunchOutTime = lOut,
                    .LunchInTime = lIn,
                    .WorkDuration = GetWorkDuration(inT, outT),
                    .LunchDuration = GetLunchDuration(lOut, lIn),
                    .OTHours = otH,
                    .PermissionHours = perm,
                    .ApprovedBy = appBy,
                    .ApprovedAt = TimeHelper.FormatDateTime12h(appAt)
                })
                loopDate = loopDate.AddDays(1)
            End While
        Next

        rptTimeSheet.DataSource = reportItems.OrderByDescending(Function(x)
                                                                    Dim dt As DateTime
                                                                    DateTime.TryParseExact(x.AttendanceDate, "dd-MM-yyyy", Nothing, Globalization.DateTimeStyles.None, dt)
                                                                    Return dt
                                                                End Function).ThenBy(Function(x) x.EmployeeName).ToList()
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

    Public Function GetLunchDuration(lOutObj As Object, lInObj As Object) As String
        Dim loVal = If(lOutObj IsNot Nothing, lOutObj.ToString(), "")
        Dim liVal = If(lInObj IsNot Nothing, lInObj.ToString(), "")
        If loVal = "--" OrElse liVal = "--" OrElse String.IsNullOrEmpty(loVal) OrElse String.IsNullOrEmpty(liVal) Then Return "--"
        Try
            Dim t1 As DateTime, t2 As DateTime
            If DateTime.TryParse(loVal, t1) AndAlso DateTime.TryParse(liVal, t2) Then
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
                Dim shiftEnd = New DateTime(t.Year, t.Month, t.Day, 18, 0, 0)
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
        Return TimeHelper.FormatTime12h(val)
    End Function

    Protected Sub BtnViewRow_Click(sender As Object, e As EventArgs)
        Dim btn As LinkButton = CType(sender, LinkButton)
        Dim args As String() = btn.CommandArgument.Split(";"c)
        If args.Length = 2 Then
            Dim empId As String = args(0)
            Dim dateStr As String = args(1)

            Dim reqDate As DateTime
            If DateTime.TryParseExact(dateStr, "dd-MM-yyyy", Nothing, Globalization.DateTimeStyles.None, reqDate) Then
                Attendance.Employees = Attendance.LoadEmployeesFromDb()
                Attendance.LoadDataFromFile()

                Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em.Id = empId)
                Dim empName = If(emp IsNot Nothing, emp.Name, empId)
                Dim initials = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.Initials), empName.Substring(0, 1).ToUpper(), emp.Initials), "E")
                Dim shift = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.Shift), "-", emp.Shift), "-")

                Dim rec = Attendance.AttendanceData.FirstOrDefault(Function(r) r.EmployeeId.Equals(empId, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = reqDate.Date)

                Dim statusTxt = "NOT MARKED"
                Dim inT = "--"
                Dim outT = "--"
                Dim lOut = "--"
                Dim lIn = "--"
                Dim perm = "--"
                Dim otH = "--"
                Dim appBy = "-"
                Dim inLoc = "-"
                Dim outLoc = "-"

                If rec IsNot Nothing Then
                    statusTxt = If(String.IsNullOrEmpty(rec.Status), "NOT MARKED", rec.Status.ToUpper())
                    inT = FormatTime(rec.InTime)
                    outT = FormatTime(rec.OutTime)
                    lOut = FormatTime(rec.LunchStartTime)
                    lIn = FormatTime(rec.LunchEndTime)
                    perm = If(String.IsNullOrEmpty(rec.PermissionHours), "--", rec.PermissionHours)
                    inLoc = If(String.IsNullOrEmpty(rec.InLocation), "-", rec.InLocation)
                    outLoc = If(String.IsNullOrEmpty(rec.OutLocation), "-", rec.OutLocation)

                    If Not String.IsNullOrEmpty(rec.ApprovedBy) Then
                        appBy = rec.ApprovedBy
                        If Not String.IsNullOrEmpty(rec.ApprovedAt) Then
                            appBy &= " at " & TimeHelper.FormatDateTime12h(rec.ApprovedAt)
                        End If
                    End If

                    ' OT calculation
                    Dim hasApprovedOT As Boolean = False
                    If Not String.IsNullOrEmpty(rec.HalfDayReason) AndAlso rec.HalfDayReason.Contains("OT Approved: ") Then
                        Try
                            Dim reasonPart = rec.HalfDayReason.Split("|"c).FirstOrDefault(Function(s) s.Contains("OT Approved: "))
                            If Not String.IsNullOrEmpty(reasonPart) Then
                                otH = reasonPart.Replace("OT Approved: ", "").Trim()
                                hasApprovedOT = True
                            End If
                        Catch
                        End Try
                    End If

                    If Not hasApprovedOT Then
                        Dim endH As Integer = 18
                        Dim endM As Integer = 0
                        If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.Shift) Then
                            Dim shiftText = emp.Shift.ToLower()
                            If shiftText.Contains("10") AndAlso shiftText.Contains("7") Then
                                endH = 19 : endM = 0
                            ElseIf shiftText.Contains("9:30") OrElse shiftText.Contains("09:30") Then
                                endH = 18 : endM = 30
                            End If
                        End If
                        
                        If Not String.IsNullOrEmpty(rec.OutTime) Then
                            Dim dtOut As DateTime
                            If DateTime.TryParse(rec.OutTime, dtOut) Then
                                Dim shiftEnd = New DateTime(dtOut.Year, dtOut.Month, dtOut.Day, endH, endM, 0)
                                If dtOut > shiftEnd Then
                                    Dim diff = dtOut - shiftEnd
                                    otH = String.Format("{0}h {1}m", Math.Floor(diff.TotalHours), diff.Minutes)
                                End If
                            End If
                        End If
                    End If
                End If

                litModalAvatar.Text = initials
                lblModalEmpName.Text = empName
                lblModalEmpId.Text = empId
                lblModalDate.Text = reqDate.ToString("dd-MM-yyyy")
                lblModalStatus.Text = statusTxt
                lblModalShift.Text = shift
                lblModalInTime.Text = inT
                lblModalOutTime.Text = outT
                lblModalWorkDuration.Text = GetWorkDuration(inT, outT)
                lblModalLunchOut.Text = lOut
                lblModalLunchIn.Text = lIn
                lblModalLunchDuration.Text = GetLunchDuration(lOut, lIn)
                lblModalOTHours.Text = otH
                lblModalPermission.Text = perm
                lblModalInLocation.Text = inLoc
                lblModalOutLocation.Text = outLoc
                lblModalApprovedBy.Text = appBy

                viewModalOverlay.Style("display") = "flex"
            End If
        End If
    End Sub
End Class

