Imports System
Imports System.Data
Imports System.Linq
Imports System.Collections.Generic
Imports System.Web.UI.WebControls


Partial Public Class empDashboard
    Inherits System.Web.UI.Page

    Private Class PulseItem
        Public Property Action As String
        Public Property Details As String
        Public Property PulseDate As String
        Public Property SortDate As DateTime
    End Class

    ' Declarations for server controls missing from the designer file
    Protected WithEvents lblEmpID As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblDesignation As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblDepartment As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblBranch As Global.System.Web.UI.WebControls.Label
    Protected WithEvents litDOJ As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litShift As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents imgEmployeePhoto As Global.System.Web.UI.WebControls.Image
    Protected WithEvents lblDaysPresent As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblLeavesTaken As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblOnDutyDays As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblLateDays As Global.System.Web.UI.WebControls.Label
    Protected WithEvents rptUserActivity As Global.System.Web.UI.WebControls.Repeater
    Protected WithEvents reqEmpName As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqEmpId As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqBranch As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqNo As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqDateTime As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents hfShiftInTime As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents hfShiftOutTime As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents reqDetails As Global.System.Web.UI.WebControls.DropDownList

    Protected WithEvents reqLeaveFromDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqLeaveToDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqLeaveDaysHidden As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents reqLeaveReason As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents reqLeaveDetails As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqOnDutyFromDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqOnDutyToDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqOnDutyReason As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents reqOnDutyDaysHidden As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents reqOnDutyDetails As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqLateDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqLateTime As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqLateReason As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents reqOTDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqOTHours As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqOTMinutes As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqOTReason As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents reqTCDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqTCAttType As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents reqTCNewIn As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqTCNewOut As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqTCReason As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents reqAdvAmount As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqAdvRepayMonths As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents reqAdvReason As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents reqOtherText As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents upRequest As Global.System.Web.UI.UpdatePanel
    Protected WithEvents NotificationBellBtn As Global.System.Web.UI.WebControls.LinkButton
    Protected WithEvents PrevMonthButton As Global.System.Web.UI.WebControls.LinkButton
    Protected WithEvents NextMonthButton As Global.System.Web.UI.WebControls.LinkButton
    Private Property CurrentDate As Date
        Get
            If ViewState("CurrentDate") Is Nothing Then
                ViewState("CurrentDate") = New Date(Date.Today.Year, Date.Today.Month, 1)
            End If
            Return CDate(ViewState("CurrentDate"))
        End Get
        Set(value As Date)
            ViewState("CurrentDate") = value
        End Set
    End Property

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
            If Session("UserId") Is Nothing Then
                Response.Redirect("Login.aspx")
                Return
            End If

            ' Redirect admins to the main dashboard
            If UserHelper.IsAdmin(Session("UserId").ToString()) Then
                Response.Redirect("Dashboard.aspx")
                Return
            End If

            If Not IsPostBack Then
                LoadEmployeeData()
            End If
        End Sub

        Private Sub LoadEmployeeData()
            Try
                Dim userId As String = Session("UserId").ToString()
                Dim db As New SqlCn()
                db.connect()

                ' Fetch employee details
                Dim dt As DataTable = db.GETDATA($"SELECT * FROM Employees WHERE CreateID = '{userId}' AND IsActive = 1")

                If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                    Dim row As DataRow = dt.Rows(0)
                    Dim empID As String = row("EmploymentID").ToString()

                    ' Personalize Welcome Message
                    DashboardWelcomeLabel.Text = $"Welcome back, {row("FullName")}. Here's your profile and attendance overview."

                    ' Set Current Date
                    If CurrentDate.Month = Date.Today.Month AndAlso CurrentDate.Year = Date.Today.Year Then
                        CurrentDateLabel.Text = Date.Today.ToString("dddd, MMMM dd, yyyy")
                    Else
                        CurrentDateLabel.Text = CurrentDate.ToString("MMMM yyyy")
                    End If

                    ' Populate Profile Details
                    lblEmpID.Text = empID
                    lblDesignation.Text = row("Designation").ToString()
                    lblDepartment.Text = row("Department").ToString()
                    lblBranch.Text = row("Branch").ToString()
                    litDOJ.Text = If(IsDBNull(row("DateOfJoining")), "N/A", Convert.ToDateTime(row("DateOfJoining")).ToString("dd MMM yyyy"))
                    litShift.Text = row("Shift").ToString()

                    Dim photoPath As String = row("PhotoPath").ToString()
                    If Not String.IsNullOrEmpty(photoPath) Then
                        imgEmployeePhoto.ImageUrl = "~/" & photoPath
                    Else
                        Dim fullName As String = If(IsDBNull(row("FullName")), "", row("FullName").ToString())
                        imgEmployeePhoto.ImageUrl = "https://ui-avatars.com/api/?name=" & Server.UrlEncode(fullName) & "&background=00a67d&color=fff"
                    End If

                    ' Populate Apply Request Fields
                    reqEmpName.Text = row("FullName").ToString()
                    reqEmpId.Text = userId
                    reqBranch.Text = row("Branch").ToString()
                    reqNo.Text = GenerateRequestNo()
                    hfShiftInTime.Value = "09:00"
                    hfShiftOutTime.Value = "18:00"

                    ' Load Real Stats from JSON
                    InitializeAttendanceData()
                    ' Important: Use userId (Session/CreateID) or empID to match records, as Admin module may use EmploymentID
                    Dim uIdTrimmed = If(userId, "").Trim().ToLower()
                    Dim empIDTrimmed = If(empID, "").Trim().ToLower()
                    Dim myRecords = AttendanceData.Where(Function(r)
Dim rEmpId = If(r.EmployeeId, "").Trim().ToLower()
                        Return rEmpId = uIdTrimmed OrElse rEmpId = empIDTrimmed
                    End Function).ToList()
                    
                    Dim currentMonth = CurrentDate.Month
                    Dim currentYear = CurrentDate.Year
                    Dim monthRecords = myRecords.Where(Function(r) r.AttendanceDate.Month = currentMonth AndAlso r.AttendanceDate.Year = currentYear).ToList()

                    Dim presentRecords = monthRecords.Where(Function(r)
Dim statusLower = NormalizeStatus(r.Status)
                                                                Return statusLower = "present" OrElse statusLower = "halfday"
                                                            End Function).ToList()

                    lblDaysPresent.Text = presentRecords.Count.ToString()
                    lblLeavesTaken.Text = monthRecords.Where(Function(r) r IsNot Nothing AndAlso NormalizeStatus(r.Status) = "leave").Count.ToString()
                    lblOnDutyDays.Text = monthRecords.Where(Function(r) r IsNot Nothing AndAlso NormalizeStatus(r.Status) = "onduty").Count.ToString()

                    Dim totalMins As Integer = 0
                    Dim validDaysCount As Integer = 0
                    For Each r In presentRecords
                        If Not String.IsNullOrEmpty(r.InTime) AndAlso r.InTime <> "-" Then
                            Dim dtParsed As DateTime
                            If DateTime.TryParse(r.InTime, dtParsed) Then
                                totalMins += (dtParsed.Hour * 60) + dtParsed.Minute
                                validDaysCount += 1
                            End If
                        End If
                    Next
                    If validDaysCount > 0 Then
                        Dim avgMins As Integer = totalMins \ validDaysCount
                        Dim avgH As Integer = avgMins \ 60
                        Dim avgM As Integer = avgMins Mod 60
                        Dim dtDummy As New DateTime(2000, 1, 1, avgH, avgM, 0)
                        lblAvgInTime.Text = dtDummy.ToString("hh:mm tt")
                    Else
                        lblAvgInTime.Text = "-"
                    End If

                    ' Calculate Late Days (Shift-based)
                    Dim lateH As Integer = 9
                    Dim lateM As Integer = 40 ' Default
                    Dim shiftStr As String = row("Shift").ToString().ToLower()
                    If shiftStr.Contains("10") AndAlso shiftStr.Contains("7") Then
                        lateH = 10 : lateM = 11
                    ElseIf shiftStr.Contains("9:30") OrElse shiftStr.Contains("09:30") Then
                        lateH = 9 : lateM = 40
                    End If

                    Dim lateCount As Integer = 0
                    For Each r In monthRecords
                        If TimeHelper.IsLate(r.InTime, lateH, lateM) Then
                            lateCount += 1
                        End If
                    Next
                    lblLateDays.Text = lateCount.ToString()

                    ' Load Activity
                    Dim activityList As New List(Of PulseItem)()
                    
                    ' 1. Load Attendance Activity
                    For Each r In myRecords.OrderByDescending(Function(res) res.AttendanceDate).Take(20)
                         Dim inTimeDisplay = r.InTime
                        ' Shift-based late highlight
                        If TimeHelper.IsLate(r.InTime, lateH, lateM) Then
                            inTimeDisplay = $"<span style='color:#ef4444; font-weight:bold;'>{r.InTime}</span>"
                        End If
                        
                        Dim statusUpper = If(r.Status, "").ToUpper()
                        activityList.Add(New PulseItem With {
                                .Action = statusUpper,
                                .Details = $"In: {inTimeDisplay}, Out: {r.OutTime}",
                                .PulseDate = r.AttendanceDate.ToString("dd MMM"),
                                .SortDate = r.AttendanceDate
                            })
                    Next

                    ' 2. Load Task Activity
                    Dim allTasks = LoadTasksPulseFromFile()
                    Dim myTasks = allTasks.Where(Function(t) t.EmployeeId = empID).AsEnumerable()
                    
                    ' New Assignments
                    For Each t In myTasks.OrderByDescending(Function(res) res.StartDate).Take(10)
                        Dim dStart As DateTime
                        DateTime.TryParse(t.StartDate, dStart)
                        Dim dDue As DateTime
                        DateTime.TryParse(t.Deadline, dDue)

                        activityList.Add(New PulseItem With {
                            .Action = "<span style='color:#6366f1;'>NEW TASK</span>",
                            .Details = $"<b>{t.TaskTitle}</b><br/>Due: {dDue.ToString("dd MMM")} | Priority: {t.Priority}",
                            .PulseDate = dStart.ToString("dd MMM"),
                            .SortDate = dStart
                        })
                    Next

                    ' Completed Tasks
                    For Each t In myTasks.Where(Function(res) Not String.IsNullOrEmpty(res.CompletedAt)).Take(10)
                        Dim dComp As DateTime
                        If DateTime.TryParse(t.CompletedAt, dComp) Then
                             activityList.Add(New PulseItem With {
                                .Action = "<span style='color:#10b981;'>TASK COMPLETED</span>",
                                .Details = $"<b>{t.TaskTitle}</b><br/>Done at {dComp.ToString("hh:mm tt")}",
                                .PulseDate = dComp.ToString("dd MMM"),
                                .SortDate = dComp
                            })
                        End If
                    Next

                    If activityList.Count = 0 Then
                         activityList.Add(New PulseItem With {.Action = "Welcome", .Details = "No attendance or task records found yet.", .PulseDate = DateTime.Now.ToString("dd MMM"), .SortDate = DateTime.Now})
                    End If

                    ' Map to Activity (Sorted by date)
                    rptUserActivity.DataSource = activityList.OrderByDescending(Function(a) a.SortDate).Take(15).ToList()
                    rptUserActivity.DataBind()

                 End If
            Catch ex As Exception
                LogDashboardError(ex)
            End Try
        End Sub

        Private Function LoadTasksPulseFromFile() As List(Of TaskItem)
            Try
                Dim path = Server.MapPath("~/App_Data/TaskData.json")
                If Not System.IO.File.Exists(path) Then Return New List(Of TaskItem)()
                Dim json = System.IO.File.ReadAllText(path)
                Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
                Return serializer.Deserialize(Of List(Of TaskItem))(json)
            Catch
                 Return New List(Of TaskItem)()
            End Try
        End Function

        ' --- Attendance Data Loading Logic (Mirroring Attendance.aspx.vb) ---
        Private AttendanceData As New List(Of AttendanceRecord)


        Private Sub InitializeAttendanceData()
            Try
                Attendance.LoadEmployeesFromDb()
                Attendance.LoadDataFromFile()
                AttendanceData = Attendance.AttendanceData.Where(Function(r) r IsNot Nothing AndAlso r IsNot Nothing).ToList()

                ' Load Requests
                LoadRequestsFromFile()
            Catch ex As Exception
                AttendanceData = New List(Of AttendanceRecord)()
                LogDashboardError(ex)
            End Try
        End Sub

        Private Function NormalizeStatus(status As String) As String
            Dim value = If(status, "").Trim().ToLowerInvariant()
            value = value.Replace(" ", "").Replace("-", "")

            Select Case value
                Case "present", "p"
                    Return "present"
                Case "halfday", "half"
                    Return "halfday"
                Case "onduty", "od"
                    Return "onduty"
                Case "leave", "onleave"
                    Return "leave"
                Case "absent", "a"
                    Return "absent"
                Case Else
                    Return value
            End Select
        End Function

        Private Sub LogDashboardError(ex As Exception)
            Try
                Dim logPath As String = Server.MapPath("~/App_Data/dashboard_debug.txt")
                System.IO.File.AppendAllText(logPath, $"{DateTime.Now}: {ex.Message}{Environment.NewLine}")
            Catch
            End Try
        End Sub

        ' --- Apply Request Logic ---

        Public Shared Property EmpRequests As List(Of EmpRequest)
            Get
                Return empAttendance.EmpRequests
            End Get
            Set(ByVal value As List(Of EmpRequest))
                empAttendance.EmpRequests = value
            End Set
        End Property

        Private Sub LoadRequestsFromFile()
            empAttendance.LoadRequestsFromFile()
        End Sub

        Private Sub SaveRequestsToFile()
            empAttendance.SaveRequestsToFile()
        End Sub

        Private Function GenerateRequestNo() As String
            Dim lastReq = EmpRequests.OrderByDescending(Function(r) r.RequestNo).FirstOrDefault()
            Dim nextNum As Integer = 1
            If lastReq IsNot Nothing AndAlso lastReq.RequestNo.StartsWith("REQ") Then
                Integer.TryParse(lastReq.RequestNo.Substring(3), nextNum)
                nextNum += 1
            End If
            Return "REQ" & nextNum.ToString("D5")
        End Function

        Protected Sub btnSubmitRequest_Click(ByVal sender As Object, ByVal e As EventArgs)
            Try
                Dim detailText As String = ""

                Select Case reqDetails.SelectedValue
                    Case "Permission"
                        Dim reason = reqPermReason.SelectedValue
                        If String.IsNullOrEmpty(reason) AndAlso hfPermType IsNot Nothing AndAlso Not String.IsNullOrEmpty(hfPermType.Value) Then
                            reason = hfPermType.Value
                        End If
                        detailText = $"Type: {hfPermType.Value}, Date: {reqPermDate.Text}, Reason: {reason}, From: {reqPermFrom.Text}, To: {reqPermTo.Text}, Notes: {reqPermDetails.Text}"
                    Case "Leave"
                        detailText = $"Leave From: {reqLeaveFromDate.Text} To: {reqLeaveToDate.Text}, Days: {reqLeaveDaysHidden.Value}, Reason: {reqLeaveReason.SelectedValue}, Notes: {reqLeaveDetails.Text}"
                    Case "Onduty"
                        detailText = $"Onduty From: {reqOnDutyFromDate.Text} To: {reqOnDutyToDate.Text}, Days: {reqOnDutyDaysHidden.Value}, Reason: {reqOnDutyReason.SelectedValue}, Notes: {reqOnDutyDetails.Text}"
                    Case "Late Arrival"
                        detailText = $"Late Date: {reqLateDate.Text}, Arrival Time: {reqLateTime.Text}, Reason: {reqLateReason.SelectedValue}"
                    Case "OT Reg"
                        Dim otHrsVal As Integer = 0
                        Dim otMinsVal As Integer = 0
                        If reqOTHours IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(reqOTHours.Text) Then Integer.TryParse(reqOTHours.Text, otHrsVal)
                        If reqOTMinutes IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(reqOTMinutes.Text) Then Integer.TryParse(reqOTMinutes.Text, otMinsVal)
                        Dim totalOtDec As Double = otHrsVal + (otMinsVal / 60.0)
                        detailText = $"OT Date: {reqOTDate.Text}, Total Hours: {Math.Round(totalOtDec, 2)}, Reason: {reqOTReason.SelectedValue}"
                    Case "Time Change"
                        detailText = $"Date: {reqTCDate.Text}, Type: {reqTCAttType.SelectedValue}, New In: {reqTCNewIn.Text}, New Out: {reqTCNewOut.Text}, Reason: {reqTCReason.SelectedValue}"
                    Case "Advance Request"
                        detailText = $"Amount: ₹{reqAdvAmount.Text}, Repay in: {reqAdvRepayMonths.SelectedValue} Month(s), Reason: {reqAdvReason.Text}"
                    Case "Others"
                        detailText = reqOtherText.Text
                End Select

                Dim newReq As New EmpRequest()
                newReq.RequestNo = reqNo.Text
                newReq.EmployeeId = reqEmpId.Text
                newReq.EmployeeName = reqEmpName.Text
                newReq.Branch = reqBranch.Text
                newReq.RequestDateTime = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")
                newReq.RequestType = reqDetails.SelectedValue
                newReq.Details = detailText
                newReq.Status = "Pending"
                newReq.Stage1Status = "Pending"
                newReq.Stage2Status = "Pending"
                newReq.Stage3Status = "Pending"
                newReq.Stage4Status = "Pending"
                newReq.Stage5Status = "Pending"

                EmpRequests.Add(newReq)
                SaveRequestsToFile()

            ' Close modal and show success popup
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "reqSuccess", "alert('Request submitted successfully!'); document.getElementById('applyReqOverlay').style.display='none';", True)

            ' Clear form
            reqDetails.SelectedIndex = 0
                reqNo.Text = GenerateRequestNo()



                upRequest.Update()

            Catch ex As Exception
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "Error", $"alert('Error submitting request: {ex.Message.Replace("'", "\'")}');", True)
            End Try
        End Sub



        Protected Function GetTypeClass(ByVal type As Object) As String
            If type Is Nothing Then Return ""
            Dim t = type.ToString().ToLower()
            Select Case t

                Case "leave" : Return "type-leave"
                Case "onduty" : Return "type-onduty"
                Case "late arrival" : Return "type-late"
                Case "ot reg" : Return "type-ot"
                Case "time change" : Return "type-time"
                Case "advance request" : Return "type-advance"
                Case Else : Return "type-others"
            End Select
        End Function

        Protected Function GetStatusDotClass(ByVal status As Object) As String
            If status Is Nothing Then Return ""
            Dim s = status.ToString().ToLower()
            Select Case s
                Case "pending" : Return "dot-pending"
                Case "approved" : Return "dot-approved"
                Case "rejected" : Return "dot-rejected"
                Case Else : Return ""
            End Select
        End Function

        Protected Function GetStatusTextClass(ByVal status As Object) As String
            If status Is Nothing Then Return ""
            Dim s = status.ToString().ToLower()
            Select Case s
                Case "pending" : Return "text-pending"
                Case "approved" : Return "text-approved"
                Case "rejected" : Return "text-rejected"
                Case Else : Return ""
            End Select
        End Function

        Protected Sub NotificationBellBtn_Click(sender As Object, e As EventArgs) Handles NotificationBellBtn.Click
            ' TODO: Implement notification bell click logic
        End Sub

        Protected Sub PrevMonthButton_Click(sender As Object, e As EventArgs) Handles PrevMonthButton.Click
            CurrentDate = CurrentDate.AddMonths(-1)
            LoadEmployeeData()
        End Sub

        Protected Sub NextMonthButton_Click(sender As Object, e As EventArgs) Handles NextMonthButton.Click
            CurrentDate = CurrentDate.AddMonths(1)
            LoadEmployeeData()
        End Sub

End Class




