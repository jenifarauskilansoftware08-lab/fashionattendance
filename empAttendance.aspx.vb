Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Data
Imports System.Linq
Imports System.Collections.Generic
Imports System.Web.Script.Serialization
Imports System.IO

' Use the global models from GlobalModels.vb
' Note: In ASP.NET WebForms, if GlobalModels.vb is in the same project, 
' these classes are available automatically.

Partial Public Class empAttendance
    Inherits System.Web.UI.Page

    Protected hfReqLeaveType As HiddenField
    Protected hfHalfDayShift As HiddenField
    Protected reqHalfDayFrom As TextBox
    Protected reqHalfDayTo As TextBox
    Protected reqHalfDayDate As TextBox
    Protected WithEvents btnStatusWFH As Global.System.Web.UI.WebControls.LinkButton
    Protected pnlSectionWFH As Panel
    Protected txtWFHInTime As TextBox
    Protected txtWFHOutTime As TextBox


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

    Public Property ActiveDay As Integer
        Get
            Return If(ViewState("ActiveDay"), 1)
        End Get
        Set(ByVal value As Integer)
            ViewState("ActiveDay") = value
        End Set
    End Property

    Private Property ActiveShiftText As String
        Get
            Dim s = ViewState("ActiveShiftText")
            Return If(s IsNot Nothing, s.ToString(), "General Shift (10:00 AM - 07:00 PM)")
        End Get
        Set(ByVal value As String)
            ViewState("ActiveShiftText") = value
        End Set
    End Property

    Private Property JoinedDate As Date
        Get
            Return If(ViewState("JoinedDate") Is Nothing, Date.MinValue, CDate(ViewState("JoinedDate")))
        End Get
        Set(value As Date)
            ViewState("JoinedDate") = value
        End Set
    End Property

    Private Property ProbationMonths As Integer
        Get
            Return If(ViewState("ProbationMonths") Is Nothing, 0, CInt(ViewState("ProbationMonths")))
        End Get
        Set(value As Integer)
            ViewState("ProbationMonths") = value
        End Set
    End Property

    ' Shared members used by Dashboard and other pages
    ' Point to centralized data stores to avoid sync issues
    Public Shared Property EmpRequests As List(Of EmpRequest)
        Get
            Dim list = CType(HttpContext.Current.Application("EmpRequests"), List(Of EmpRequest))
            If list Is Nothing Then
                list = New List(Of EmpRequest)
                HttpContext.Current.Application("EmpRequests") = list
            End If
            Return list
        End Get
        Set(value As List(Of EmpRequest))
            HttpContext.Current.Application("EmpRequests") = value
        End Set
    End Property

    Private Shared _lastRequestsFileTime As DateTime = DateTime.MinValue

    Public Shared Property MissedLogRequests As List(Of MissedLogRequest)
        Get
            Dim list = CType(HttpContext.Current.Application("MissedLogRequests"), List(Of MissedLogRequest))
            If list Is Nothing Then
                list = New List(Of MissedLogRequest)
                HttpContext.Current.Application("MissedLogRequests") = list
            End If
            Return list
        End Get
        Set(value As List(Of MissedLogRequest))
            HttpContext.Current.Application("MissedLogRequests") = value
        End Set
    End Property

    Public Shared Property AttendanceData As List(Of AttendanceRecord)
        Get
            Return Attendance.AttendanceData
        End Get
        Set(value As List(Of AttendanceRecord))
            Attendance.AttendanceData = value
        End Set
    End Property

    Public Shared Sub InitializeData()
        Attendance.InitializeData()
        LoadDataFromFile()
        LoadRequestsFromFile()
    End Sub

    Protected Overrides Sub OnInit(e As EventArgs)
        MyBase.OnInit(e)
        PopulatePermissionTimeOptions()
    End Sub

    Private Sub PopulatePermissionTimeOptions()
    End Sub

    Private Sub PopulatePermissionTimeOptions(ddl As DropDownList)
        If ddl Is Nothing OrElse ddl.Items.Count > 0 Then Return

        ddl.Items.Add(New ListItem("Select Time", ""))
        For totalMinutes As Integer = 8 * 60 To 20 * 60 Step 15
            Dim timeValue As TimeSpan = TimeSpan.FromMinutes(totalMinutes)
            Dim displayText As String = DateTime.Today.Add(timeValue).ToString("hh:mm tt")
            ddl.Items.Add(New ListItem(displayText, timeValue.ToString("hh\:mm")))
        Next
    End Sub

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        InitializeData()

        ' Enforce authentication for employee page
        If Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        Dim empId As String = Session("UserId").ToString()
        ActiveEmployeeId = empId

        If Not IsPostBack Then
            ' Reset date to current month if not specified
            CurrentDate = New Date(Date.Today.Year, Date.Today.Month, 1)
            UpdateMonthDisplay()
            BindEmployeeInfo(empId)
            BindCalendar()
            LoadCustomReasons()
            ' Check for incomplete logs immediately on load for the current month view
            CheckForIncompleteLogs(Date.Today)
        End If

    End Sub

    ''' <summary>Checks for any past attendance record with missing OUT time and triggers the MLE popup if found.</summary>
    Private Function CheckForIncompleteLogs(targetDate As Date) As Boolean
        ' Safety check for AttendanceData
        Dim currentData = AttendanceData
        If currentData Is Nothing Then Return False

        Dim incompleteRecord = currentData.Where(Function(r) r IsNot Nothing AndAlso r IsNot Nothing).OrderBy(Function(r) r.AttendanceDate).FirstOrDefault(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso
                                                        r.AttendanceDate.Date < targetDate.Date AndAlso
                                                        (r.Status.Equals("present", StringComparison.OrdinalIgnoreCase) OrElse r.Status.Equals("onduty", StringComparison.OrdinalIgnoreCase) OrElse r.Status.Equals("halfday", StringComparison.OrdinalIgnoreCase)) AndAlso
                                                        Not String.IsNullOrEmpty(r.InTime) AndAlso r.InTime <> "-" AndAlso
                                                        (String.IsNullOrEmpty(r.OutTime) OrElse r.OutTime = "-"))


        If incompleteRecord IsNot Nothing AndAlso targetDate.Date > incompleteRecord.AttendanceDate.Date Then
            ' Check if a request for this date is already pending
            ' Safety check for MissedLogRequests
            Dim mReqs = MissedLogRequests
            Dim isPending = If(mReqs IsNot Nothing, mReqs.Any(Function(ml) ml IsNot Nothing AndAlso ml.EmployeeId = ActiveEmployeeId AndAlso
                                                             ml.AttendanceDate.Date = incompleteRecord.AttendanceDate.Date AndAlso
                                                             ml.Status = "Pending"), False)

            ' If there's an incomplete log, show the MLE overlay
            hfMissedDate.Value = incompleteRecord.AttendanceDate.ToString("yyyy-MM-dd")
            hfMissedInTime.Value = incompleteRecord.InTime

            Dim dateStr = incompleteRecord.AttendanceDate.ToString("dd MMM yyyy")
            Dim inTimeStr = incompleteRecord.InTime

            ' Small delay for Page_Load to ensure JS is ready
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowMLE",
                "setTimeout(function(){ mleShowOverlay('" & dateStr & "', '" & inTimeStr & "', " & isPending.ToString().ToLower() & "); }, 300);", True)
            Return True
        End If
        Return False
    End Function

    Private Function GetEmployeePhotoUrl(photoPathValue As Object) As String
        If photoPathValue Is Nothing OrElse photoPathValue Is DBNull.Value Then Return ""

        Dim photoPath As String = photoPathValue.ToString().Trim()
        If String.IsNullOrEmpty(photoPath) Then Return ""
        If photoPath.StartsWith("http://", StringComparison.OrdinalIgnoreCase) OrElse
           photoPath.StartsWith("https://", StringComparison.OrdinalIgnoreCase) Then
            Return photoPath
        End If

        photoPath = photoPath.Replace("\"c, "/"c)
        If photoPath.StartsWith("~/") OrElse photoPath.StartsWith("/") Then
            Return ResolveUrl(photoPath)
        End If

        If Not photoPath.Contains("/") Then
            Dim employeePhotoPath As String = Server.MapPath("~/EmployeePhotos/" & photoPath)
            If File.Exists(employeePhotoPath) Then
                photoPath = "EmployeePhotos/" & photoPath
            Else
                Dim staffPhotoPath As String = Server.MapPath("~/Uploads/StaffPhotos/" & photoPath)
                If File.Exists(staffPhotoPath) Then
                    photoPath = "Uploads/StaffPhotos/" & photoPath
                End If
            End If
        End If

        Return ResolveUrl("~/" & photoPath.TrimStart("/"c))
    End Function

    Private Sub BindEmployeeInfo(empId As String)
        ' Load employee details from Database
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt As DataTable = db.GETDATA("SELECT FullName, ID, CreateID, Designation, Branch, FaceDescriptor, PhotoPath, DateOfJoining, ProbationMonths FROM Employees WHERE CreateID = '" & empId.Replace("'", "''") & "'")

            If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                Dim row = dt.Rows(0)
                If litEmpName IsNot Nothing Then litEmpName.Text = If(row("FullName") IsNot DBNull.Value, row("FullName").ToString(), "Employee")
                If litEmpId IsNot Nothing Then litEmpId.Text = If(row("CreateID") IsNot DBNull.Value, row("CreateID").ToString(), empId)
                If litEmpRole IsNot Nothing Then litEmpRole.Text = If(row("Designation") IsNot DBNull.Value, row("Designation").ToString(), "-")
                If litEmpBranch IsNot Nothing Then litEmpBranch.Text = If(row("Branch") IsNot DBNull.Value, row("Branch").ToString(), "Coimbatore")

                ' Store face descriptor and info for client-side matching
                If hfStoredFaceDescriptor IsNot Nothing Then hfStoredFaceDescriptor.Value = If(row("FaceDescriptor") IsNot DBNull.Value, row("FaceDescriptor").ToString(), "")
                If hfEmployeeName IsNot Nothing Then hfEmployeeName.Value = If(row("FullName") IsNot DBNull.Value, row("FullName").ToString(), "")
                If hfEmployeeId IsNot Nothing Then hfEmployeeId.Value = If(row("CreateID") IsNot DBNull.Value, row("CreateID").ToString(), empId)
                If hfEmpPhotoPath IsNot Nothing Then hfEmpPhotoPath.Value = GetEmployeePhotoUrl(row("PhotoPath"))

                ' Store joining and probation for auto-CL logic
                If Not IsDBNull(row("DateOfJoining")) Then JoinedDate = Convert.ToDateTime(row("DateOfJoining"))
                If Not IsDBNull(row("ProbationMonths")) Then ProbationMonths = Convert.ToInt32(row("ProbationMonths"))
            Else
                ' Fallback to session if database record not found
                If litEmpName IsNot Nothing Then litEmpName.Text = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Employee Name")
                If litEmpId IsNot Nothing Then litEmpId.Text = empId
                If litEmpRole IsNot Nothing Then litEmpRole.Text = If(Session("Designation") IsNot Nothing, Session("Designation").ToString(), "Staff")
                If litEmpBranch IsNot Nothing Then litEmpBranch.Text = If(Session("Branch") IsNot Nothing, Session("Branch").ToString(), "Coimbatore")

                If hfEmployeeName IsNot Nothing Then hfEmployeeName.Value = If(litEmpName IsNot Nothing, litEmpName.Text, "")
                If hfEmployeeId IsNot Nothing Then hfEmployeeId.Value = empId
            End If
        Catch ex As Exception
            ' On error, fallback to basic session info
            If litEmpName IsNot Nothing Then litEmpName.Text = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Employee Name")
            If litEmpId IsNot Nothing Then litEmpId.Text = empId
            If hfEmployeeName IsNot Nothing Then hfEmployeeName.Value = If(litEmpName IsNot Nothing, litEmpName.Text, "")
            If hfEmployeeId IsNot Nothing Then hfEmployeeId.Value = empId
        End Try

        ' Initials logic
        Dim initials As String = "EE"
        If litEmpName IsNot Nothing AndAlso Not String.IsNullOrEmpty(litEmpName.Text) Then
            Dim parts = litEmpName.Text.Trim().Split(New Char() {" "c}, StringSplitOptions.RemoveEmptyEntries)
            If parts.Length >= 2 Then
                initials = parts(0).Substring(0, 1).ToUpper() & parts(parts.Length - 1).Substring(0, 1).ToUpper()
            ElseIf parts.Length = 1 AndAlso parts(0).Length > 0 Then
                initials = parts(0).Substring(0, 1).ToUpper()
            End If
        End If
        If litEmpInitials IsNot Nothing Then litEmpInitials.Text = initials

        ' Set request form defaults
        If reqEmpName IsNot Nothing AndAlso litEmpName IsNot Nothing Then reqEmpName.Text = litEmpName.Text
        If reqEmpId IsNot Nothing Then reqEmpId.Text = If(empId, "")
        If reqBranch IsNot Nothing AndAlso litEmpBranch IsNot Nothing Then reqBranch.Text = litEmpBranch.Text
        If reqDateTime IsNot Nothing Then reqDateTime.Text = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")
        Dim rand As New Random()
        If reqNo IsNot Nothing Then
            reqNo.Text = GetNextRequestNo()
        End If

        ' Fetch Shift Time
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt = db.GETDATA("SELECT Shift FROM Employees WHERE CreateID = '" & empId.Replace("'", "''") & "'")
            If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                Dim shiftText = dt.Rows(0)("Shift").ToString()
                ActiveShiftText = shiftText
                ' Format: General Shift (09:00 AM - 06:00 PM)
                If shiftText.Contains("(") AndAlso shiftText.Contains(" - ") Then
                    ' Extract the part inside parentheses
                    Dim startIndex = shiftText.IndexOf("(") + 1
                    Dim endIndex = shiftText.IndexOf(")")
                    If startIndex > 0 AndAlso endIndex > startIndex Then
                        Dim timesPart = shiftText.Substring(startIndex, endIndex - startIndex)
                        Dim times = timesPart.Split(New String() {" - "}, StringSplitOptions.None)
                        If times.Length = 2 Then
                            hfShiftInTime.Value = ConvertTo24h(times(0).Trim())
                            hfShiftOutTime.Value = ConvertTo24h(times(1).Trim())
                        End If
                    End If
                End If
            End If
        Catch
        End Try
    End Sub

    Private Function ConvertTo24h(time12h As String) As String
        Try
            Dim dt As DateTime = DateTime.Parse(time12h)
            Return dt.ToString("HH:mm")
        Catch
            Return ""
        End Try
    End Function

    Private Sub BindCalendar()
        Dim daysInMonth As Integer = DateTime.DaysInMonth(CurrentDate.Year, CurrentDate.Month)
        Dim firstDayOfMonth As DayOfWeek = New Date(CurrentDate.Year, CurrentDate.Month, 1).DayOfWeek

        ' Calculate how many blank boxes before the first day
        Dim offset As Integer = CInt(firstDayOfMonth)

        ' Prepare list of days
        Dim calendarDays As New List(Of CalendarDay)()

        ' Leading blank days
        For i As Integer = 1 To offset
            calendarDays.Add(New CalendarDay With {.DayNumber = 0, .IsCurrentMonth = False})
        Next

        ' Actual days of the month
        For i As Integer = 1 To daysInMonth
            calendarDays.Add(New CalendarDay With {
                .DayNumber = i,
                .IsCurrentMonth = True,
                .IsToday = (CurrentDate.Year = Date.Today.Year AndAlso CurrentDate.Month = Date.Today.Month AndAlso i = Date.Today.Day)
            })
        Next

        rptCalendar.DataSource = calendarDays
        rptCalendar.DataBind()
    End Sub

    Private Sub UpdateMonthDisplay()
        lblMonthDisplay.Text = CurrentDate.ToString("MMMM yyyy")
    End Sub

    Protected Sub ChangeMonth_Command(sender As Object, e As CommandEventArgs) Handles btnPrevMonth.Command, btnNextMonth.Command
        Dim delta As Integer = CInt(e.CommandArgument)
        CurrentDate = CurrentDate.AddMonths(delta)
        UpdateMonthDisplay()
        BindCalendar()
    End Sub

    Protected Sub OpenModal_Calendar_Command(sender As Object, e As CommandEventArgs)
        Dim dayNum As Integer = CInt(e.CommandArgument)
        ActiveDay = dayNum
        lblModalSubtitle.Text = $"For {litEmpName.Text} on {dayNum} {CurrentDate:MMMM yyyy}"

        Dim clickedDate As New Date(CurrentDate.Year, CurrentDate.Month, dayNum)

        ' ── 1. Check for Incomplete Logs from Previous Days First (Flow preserved) ──
        If CheckForIncompleteLogs(clickedDate) Then Return

        ' ── 2. Only allow current date for attendance entry ──
        If clickedDate.Date <> Date.Today Then
            Dim msg As String = If(clickedDate.Date < Date.Today, "Attendance entry is not allowed for previous dates.", "Attendance entry is not allowed for future dates.")
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "DateAlert", $"showCustomPopup('{msg}');", True)
            Return
        End If

        ' Load existing record if any
        Dim record = AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso r.AttendanceDate.Date = New Date(CurrentDate.Year, CurrentDate.Month, dayNum).Date)

        ' Reset form
        ResetModalForm()

        If record IsNot Nothing Then
            hfHasRecord.Value = "true"
            SetStatusActive(record.Status)
            txtInTime.Text = record.InTime
            txtOutTime.Text = record.OutTime
            txtLunchStartTime.Text = record.LunchStartTime
            txtLunchEndTime.Text = record.LunchEndTime
            hfInLocation.Value = record.InLocation
            hfLunchInLocation.Value = record.LunchInLocation
            hfLunchOutLocation.Value = record.LunchOutLocation
            hfOutLocation.Value = record.OutLocation
            txtLeaveFromDate.Text = If(record.LeaveFromDate.HasValue, record.LeaveFromDate.Value.ToString("yyyy-MM-dd"), "")
            txtLeaveToDate.Text = If(record.LeaveToDate.HasValue, record.LeaveToDate.Value.ToString("yyyy-MM-dd"), "")
            txtLeaveReason.Text = record.LeaveReason
            txtHalfDayReason.Text = record.HalfDayReason

            If Not String.IsNullOrEmpty(record.OnDutyPurpose) AndAlso ddlOnDutyPurpose.Items.FindByValue(record.OnDutyPurpose) IsNot Nothing Then
                ddlOnDutyPurpose.SelectedValue = record.OnDutyPurpose
            End If
            txtOnDutyInTime.Text = record.InTime
            txtOnDutyOutTime.Text = record.OutTime

            txtFromPlace.Text = record.OnDutyFromPlace
            txtToPlace.Text = record.OnDutyToPlace

            ' Pre-fill WFH time fields if this is a WFH record
            If record.IsWorkFromHome Then
                SetStatusActive("wfh")
                If txtWFHInTime IsNot Nothing Then txtWFHInTime.Text = ConvertTo24h(record.InTime)
                If txtWFHOutTime IsNot Nothing Then txtWFHOutTime.Text = ConvertTo24h(record.OutTime)
            End If
        Else
            hfHasRecord.Value = "false"
            SetStatusActive("present") ' Default
        End If

        ' Show WFH button only if admin has enabled it for this employee
        Dim targetDate As New Date(CurrentDate.Year, CurrentDate.Month, ActiveDay)
        Dim isWFHAllowed As Boolean = Attendance.IsEmployeeWFHPermitted(ActiveEmployeeId, targetDate)
        If btnStatusWFH IsNot Nothing Then btnStatusWFH.Visible = isWFHAllowed

        ' Set CssClass directly so modal is always centered (no JS dependency)
        pnlModalOverlay.Visible = True
        pnlModalOverlay.CssClass = "modal-overlay show"

        ' Call initFaceCapture via JS (which handles camera and button freezing)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowEmpModal",
            "setTimeout(function(){" &
            "  if(typeof initFaceCapture==='function') initFaceCapture();" &
            "}, 50);",
            True)
    End Sub

    Private Sub ResetModalForm()
        txtInTime.Text = ""
        txtOutTime.Text = ""
        txtLunchStartTime.Text = ""
        txtLunchEndTime.Text = ""
        txtLeaveFromDate.Text = ""
        txtLeaveToDate.Text = ""
        txtLeaveReason.Text = ""
        txtHalfDayReason.Text = ""
        Try
            ddlOnDutyPurpose.SelectedIndex = 0
            txtNewOnDutyPurpose.Text = ""
            txtOnDutyInTime.Text = ""
            txtOnDutyOutTime.Text = ""
        Catch
        End Try
        txtFromPlace.Text = ""
        txtToPlace.Text = ""
        'txtExpenseTransportAmount.Text = "0.00"
        'txtExpenseAccommodationAmount.Text = "0.00"
        'txtExpenseFoodAmount.Text = "0.00"
        'txtExpenseMiscellaneousAmount.Text = "0.00"
        'txtReimbursementAmount.Text = "0.00"

        hfInLocation.Value = ""
        hfLunchInLocation.Value = ""
        hfLunchOutLocation.Value = ""
        hfOutLocation.Value = ""

        pnlCameraSection.Visible = True
        pnlSectionTime.Visible = True
        pnlSectionLeave.Visible = False
        pnlSectionHalfDay.Visible = False
        pnlSectionOnDuty.Visible = False
        pnlSectionWFH.Visible = False
        pnlModalFooter.Visible = False
        ' Clear WFH time fields
        If txtWFHInTime IsNot Nothing Then txtWFHInTime.Text = ""
        If txtWFHOutTime IsNot Nothing Then txtWFHOutTime.Text = ""
    End Sub

    Protected Sub SetStatus_Click(sender As Object, e As CommandEventArgs) Handles btnStatusPresent.Command, btnStatusAbsent.Command, btnStatusLeave.Command, btnStatusHalfDay.Command, btnStatusOnDuty.Command, btnStatusWFH.Command
        Dim status As String = e.CommandArgument.ToString()
        SetStatusActive(status)

        ' For automated "Present" punch, trigger the save immediately
        If status = "present" Then
            btnSaveAttendance_Click(Nothing, Nothing)
        Else
            ' Keep modal for other manual statuses if they were still visible
            pnlModalOverlay.CssClass = "modal-overlay show"
            If status = "halfday" Then
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "KeepEmpModal",
                    "setTimeout(function(){ if(typeof initFaceCapture==='function') initFaceCapture(); }, 50);",
                    True)
            End If
        End If
    End Sub

    Private Sub SetStatusActive(status As String)
        btnStatusPresent.CssClass = "status-opt" + If(status = "present", " active", "")
        btnStatusAbsent.CssClass = "status-opt" + If(status = "absent", " active", "")
        btnStatusLeave.CssClass = "status-opt" + If(status = "leave", " active", "")
        btnStatusHalfDay.CssClass = "status-opt" + If(status = "halfday", " active", "")
        btnStatusOnDuty.CssClass = "status-opt" + If(status = "onduty", " active", "")
        If btnStatusWFH IsNot Nothing Then btnStatusWFH.CssClass = "status-opt" + If(status = "wfh", " active", "")

        ' Camera only for Present and Half Day (time capture required)
        pnlCameraSection.Visible = (status = "present" Or status = "halfday")

        ' Hidden time inputs (camera-captured) only for Present and Half Day
        pnlSectionTime.Visible = (status = "present" Or status = "halfday")

        ' Conditional form sections
        pnlSectionLeave.Visible = (status = "leave")
        pnlSectionHalfDay.Visible = (status = "halfday")
        pnlSectionOnDuty.Visible = (status = "onduty")
        pnlSectionWFH.Visible = (status = "wfh")

        ' Show footer for manual statuses that don't save automatically
        pnlModalFooter.Visible = (status <> "present")
    End Sub

    Protected Sub btnSaveAttendance_Click(sender As Object, e As EventArgs) Handles btnSaveAttendance.Click
        Dim status As String = "present"
        If btnStatusAbsent.CssClass.Contains("active") Then
            status = "absent"
        ElseIf btnStatusLeave.CssClass.Contains("active") Then
            status = "leave"
        ElseIf btnStatusHalfDay.CssClass.Contains("active") Then
            status = "halfday"
        ElseIf btnStatusOnDuty.CssClass.Contains("active") Then
            status = "onduty"
        ElseIf btnStatusWFH IsNot Nothing AndAlso btnStatusWFH.CssClass.Contains("active") Then
            status = "wfh"
        End If

        Dim attDate As New Date(CurrentDate.Year, CurrentDate.Month, ActiveDay)
        attDate = attDate.Date ' Ensure strictly midnight

        ' Load existing record if any to preserve other fields
        Dim rec = AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso r.AttendanceDate.Date = attDate.Date)

        ' Remove any existing records to avoid duplicates
        AttendanceData.RemoveAll(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso r.AttendanceDate.Date = attDate.Date)

        ' If no existing record, create a new one
        If rec Is Nothing Then
            rec = New AttendanceRecord With {
                .EmployeeId = ActiveEmployeeId,
                .AttendanceDate = attDate
            }
        End If

        ' Update properties from form
        rec.Status = status

        ' AUTO STATUS OVERRIDE LOGIC
        ' If the employee came to work (has InTime), automatically convert 'leave', 'absent', etc to 'present'
        If Not String.IsNullOrEmpty(txtInTime.Text) AndAlso (status = "leave" OrElse status = "absent" OrElse status = "cl" OrElse status = "compoff" OrElse status = "compoffleave" OrElse status = "na") Then
            status = "present"
            rec.Status = "present"
            rec.LeaveReason = ""
            rec.LeaveFromDate = Nothing
            rec.LeaveToDate = Nothing
        End If

        ' Only update InTime if the input has a value, otherwise keep existing
        If Not String.IsNullOrEmpty(txtInTime.Text) Then
            rec.InTime = TimeHelper.FormatTime12h(txtInTime.Text)
        End If

        ' Only update OutTime if the input has a value, otherwise keep existing
        If Not String.IsNullOrEmpty(txtOutTime.Text) Then
            rec.OutTime = TimeHelper.FormatTime12h(txtOutTime.Text)
            
            ' Automatic Half Day Calculation for afternoon early departure
            Try
                If TimeHelper.IsEarlyDeparture(rec.OutTime, ActiveShiftText) Then
                    rec.Status = "halfday"
                    rec.HalfDayReason = "Early Departure (Auto)"
                    rec.ApprovedBy = "System"
                    rec.ApprovedAt = DateTime.Now.ToString("dd-MM-yyyy HH:mm")
                    status = "halfday" ' Update local variable so it matches below
                End If
            Catch
            End Try
        End If
        ' Only update LunchStartTime if the input has a value, otherwise keep existing
        If Not String.IsNullOrEmpty(txtLunchStartTime.Text) Then
            rec.LunchStartTime = TimeHelper.FormatTime12h(txtLunchStartTime.Text)
        End If

        ' Only update LunchEndTime if the input has a value, otherwise keep existing
        If Not String.IsNullOrEmpty(txtLunchEndTime.Text) Then
            rec.LunchEndTime = TimeHelper.FormatTime12h(txtLunchEndTime.Text)
        End If

        rec.LeaveReason = txtLeaveReason.Text
        rec.HalfDayReason = txtHalfDayReason.Text
        rec.OnDutyPurpose = ddlOnDutyPurpose.SelectedValue

        ' For On Duty, specifically use the OnDuty-labeled time textboxes
        If status = "onduty" Then
            If Not String.IsNullOrEmpty(txtOnDutyInTime.Text) Then
                rec.InTime = TimeHelper.FormatTime12h(txtOnDutyInTime.Text)
            End If
            If Not String.IsNullOrEmpty(txtOnDutyOutTime.Text) Then
                rec.OutTime = TimeHelper.FormatTime12h(txtOnDutyOutTime.Text)
            End If
        End If

        ' Save WFH times from the dedicated WFH panel
        If status = "wfh" Then
            If txtWFHInTime IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtWFHInTime.Text) Then
                rec.InTime = TimeHelper.FormatTime12h(txtWFHInTime.Text)
            End If
            If txtWFHOutTime IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtWFHOutTime.Text) Then
                rec.OutTime = TimeHelper.FormatTime12h(txtWFHOutTime.Text)
            End If
        End If

        rec.OnDutyFromPlace = txtFromPlace.Text
        rec.OnDutyToPlace = txtToPlace.Text

        ' Save WFH flag
        rec.IsWorkFromHome = (status = "wfh")
        ' Treat WFH as present for payroll
        If status = "wfh" Then rec.Status = "present"

        If Not String.IsNullOrEmpty(hfFaceDescriptor.Value) Then
            rec.FaceDescriptor = hfFaceDescriptor.Value
        End If

        If Not String.IsNullOrEmpty(hfInLocation.Value) Then rec.InLocation = hfInLocation.Value
        If Not String.IsNullOrEmpty(hfLunchInLocation.Value) Then rec.LunchInLocation = hfLunchInLocation.Value
        If Not String.IsNullOrEmpty(hfLunchOutLocation.Value) Then rec.LunchOutLocation = hfLunchOutLocation.Value
        If Not String.IsNullOrEmpty(hfOutLocation.Value) Then rec.OutLocation = hfOutLocation.Value

        ' Parse dates
        If Not String.IsNullOrEmpty(txtLeaveFromDate.Text) Then rec.LeaveFromDate = DateTime.Parse(txtLeaveFromDate.Text)
        If Not String.IsNullOrEmpty(txtLeaveToDate.Text) Then rec.LeaveToDate = DateTime.Parse(txtLeaveToDate.Text)

        ' Parse amounts safely
        'Decimal.TryParse(txtExpenseTransportAmount.Text, rec.ExpenseTransportAmount)
        'Decimal.TryParse(txtExpenseAccommodationAmount.Text, rec.ExpenseAccommodationAmount)
        'Decimal.TryParse(txtExpenseFoodAmount.Text, rec.ExpenseFoodAmount)
        'Decimal.TryParse(txtExpenseMiscellaneousAmount.Text, rec.ExpenseMiscellaneousAmount)
        'Decimal.TryParse(txtReimbursementAmount.Text, rec.ReimbursementAmount)

        AttendanceData.Add(rec)
        SaveDataToFile()

        pnlModalOverlay.Visible = False
        BindCalendar()
    End Sub

    Protected Sub btnCancelModal_Click(sender As Object, e As EventArgs) Handles btnCancelModal.Click
        pnlModalOverlay.Visible = False
    End Sub

    Protected Sub btnAddOnDutyPurpose_Click(sender As Object, e As EventArgs)
        Dim newVal As String = txtNewOnDutyPurpose.Text.Trim()
        If Not String.IsNullOrEmpty(newVal) Then
            SaveToCustomReasons("Onduty", newVal)
            LoadCustomReasons()
            If ddlOnDutyPurpose.Items.FindByValue(newVal) IsNot Nothing Then
                ddlOnDutyPurpose.SelectedValue = newVal
            End If
            txtNewOnDutyPurpose.Text = ""
        End If
    End Sub

    Protected Sub btnSubmitRequest_Click(sender As Object, e As EventArgs) Handles btnSubmitRequest.Click
        Try
            ' Safety check for required controls
            If reqDetails Is Nothing OrElse btnSubmitRequest Is Nothing Then Return

            ' Logic to save the request to global list
            Dim detailText As String = ""
            Dim rTypeSelected = reqDetails.SelectedValue

            If rTypeSelected = "Advance Request" Then
                Dim reason = reqAdvReason.SelectedValue
                Dim newText = If(txtNewAdvReason IsNot Nothing, txtNewAdvReason.Text.Trim(), "")
                If String.IsNullOrEmpty(reason) AndAlso Not String.IsNullOrEmpty(newText) Then
                    reason = newText
                    SaveToCustomReasons("Advance Request", reason)
                End If
                detailText = $"Amount: ₹{If(reqAdvAmount IsNot Nothing, reqAdvAmount.Text, "0")}, Repay in: {If(reqAdvRepayMonths IsNot Nothing, reqAdvRepayMonths.SelectedValue, "1")} Month(s), Mode: {If(reqAdvRepayMode IsNot Nothing, reqAdvRepayMode.SelectedValue, "Salary")}, Reason: {reason}, Details: {If(reqAdvDetails IsNot Nothing, reqAdvDetails.Text, "")}"
            ElseIf rTypeSelected = "Permission" Then
                Dim reason = reqPermReason.SelectedValue
                Dim newText = If(txtNewPersonalReason IsNot Nothing, txtNewPersonalReason.Text.Trim(), "")
                If String.IsNullOrEmpty(reason) AndAlso Not String.IsNullOrEmpty(newText) Then
                    reason = newText
                    SaveToCustomReasons(If(hfPermType.Value = "Personal", "PermissionPersonal", "PermissionDuty"), reason)
                End If
                If String.IsNullOrEmpty(reason) AndAlso hfPermType IsNot Nothing AndAlso Not String.IsNullOrEmpty(hfPermType.Value) Then
                    reason = hfPermType.Value
                End If
                detailText = $"Type: {If(hfPermType IsNot Nothing, hfPermType.Value, "Duty")}, Date: {FormatDateDisplay(If(reqPermDate IsNot Nothing, reqPermDate.Text, ""))}, Reason: {reason}, From: {TimeHelper.FormatTime12h(If(reqPermFrom IsNot Nothing, reqPermFrom.Text, ""))}, To: {TimeHelper.FormatTime12h(If(reqPermTo IsNot Nothing, reqPermTo.Text, ""))}, Notes: {If(reqPermDetails IsNot Nothing, reqPermDetails.Text, "")}"
            ElseIf rTypeSelected = "Leave" Then
                Dim reason = reqLeaveReason.SelectedValue
                Dim newText = If(txtNewLeaveReason IsNot Nothing, txtNewLeaveReason.Text.Trim(), "")
                If String.IsNullOrEmpty(reason) AndAlso Not String.IsNullOrEmpty(newText) Then
                    reason = newText
                    SaveToCustomReasons("Leave", reason)
                End If
                Dim lType = "Full Day"
                If hfReqLeaveType IsNot Nothing AndAlso Not String.IsNullOrEmpty(hfReqLeaveType.Value) Then
                    lType = hfReqLeaveType.Value
                Else
                    ' Fallback if control is not linked by designer
                    For Each k In Request.Form.AllKeys
                        If k IsNot Nothing AndAlso k.EndsWith("$hfReqLeaveType") Then
                            lType = Request.Form(k)
                            Exit For
                        End If
                    Next
                End If

                ' Set precise request type for tracking
                If lType = "Half Day" Then
                    rTypeSelected = "Half Day"
                End If

                Dim leaveFrom = If(reqLeaveFromDate IsNot Nothing, reqLeaveFromDate.Text, "")
                Dim leaveTo = If(reqLeaveToDate IsNot Nothing, reqLeaveToDate.Text, "")
                Dim leaveDate = If(lType = "Half Day", If(reqHalfDayDate IsNot Nothing, reqHalfDayDate.Text, ""), leaveFrom)
                
                ' Fallback for Half Day date
                if lType = "Half Day" AndAlso String.IsNullOrEmpty(leaveDate) Then
                    For Each k In Request.Form.AllKeys
                        If k IsNot Nothing AndAlso k.EndsWith("$reqHalfDayDate") Then
                            leaveDate = Request.Form(k)
                            Exit For
                        End If
                    Next
                End If

                detailText = $"Type: {lType}"
                If lType = "Half Day" Then
                    Dim fromTime = If(reqHalfDayFrom IsNot Nothing, reqHalfDayFrom.Text, "")
                    Dim toTime = If(reqHalfDayTo IsNot Nothing, reqHalfDayTo.Text, "")
                    
                    ' Fallback to Request.Form if controls not linked
                    If String.IsNullOrEmpty(fromTime) Then
                        For Each k In Request.Form.AllKeys
                            If k IsNot Nothing AndAlso k.EndsWith("$reqHalfDayFrom") Then
                                fromTime = Request.Form(k)
                                Exit For
                            End If
                        Next
                    End If
                    If String.IsNullOrEmpty(toTime) Then
                        For Each k In Request.Form.AllKeys
                            If k IsNot Nothing AndAlso k.EndsWith("$reqHalfDayTo") Then
                                toTime = Request.Form(k)
                                Exit For
                            End If
                        Next
                    End If

                    Dim halfShift = If(hfHalfDayShift IsNot Nothing, hfHalfDayShift.Value, "")
                    If String.IsNullOrEmpty(fromTime) OrElse String.IsNullOrEmpty(toTime) Then
                        If halfShift = "Second Half" Then
                            fromTime = "14:00"
                            toTime = "18:00"
                        ElseIf halfShift = "First Half" OrElse String.IsNullOrEmpty(halfShift) Then
                            fromTime = "09:30"
                            toTime = "13:30"
                        End If
                    End If
                    
                    Dim timingText = If(Not String.IsNullOrEmpty(fromTime) AndAlso Not String.IsNullOrEmpty(toTime), 
                                        TimeHelper.FormatTime12h(fromTime) & " - " & TimeHelper.FormatTime12h(toTime), 
                                        "Not Specified")
                    detailText &= $", Timing: {timingText}"
                End If
                detailText &= $", Leave From: {FormatDateDisplay(leaveDate)} To: {FormatDateDisplay(If(lType = "Half Day", leaveDate, leaveTo))}, Days: {If(reqLeaveDaysHidden IsNot Nothing, reqLeaveDaysHidden.Value, "1")}, Reason: {reason}, Notes: {If(reqLeaveDetails IsNot Nothing, reqLeaveDetails.Text, "")}"
            ElseIf rTypeSelected = "Onduty" Then
                Dim reason = reqOnDutyReason.SelectedValue
                Dim newText = If(txtNewOnDutyReason IsNot Nothing, txtNewOnDutyReason.Text.Trim(), "")
                If String.IsNullOrEmpty(reason) AndAlso Not String.IsNullOrEmpty(newText) Then
                    reason = newText
                    SaveToCustomReasons("Onduty", reason)
                End If
                detailText = $"Onduty From: {FormatDateDisplay(If(reqOnDutyFromDate IsNot Nothing, reqOnDutyFromDate.Text, ""))} To: {FormatDateDisplay(If(reqOnDutyToDate IsNot Nothing, reqOnDutyToDate.Text, ""))}, Days: {If(reqOnDutyDaysHidden IsNot Nothing, reqOnDutyDaysHidden.Value, "1")}, Reason: {reason}, Notes: {If(reqOnDutyDetails IsNot Nothing, reqOnDutyDetails.Text, "")}"
            ElseIf rTypeSelected = "Late Arrival" Then
                Dim reason = reqLateReason.SelectedValue
                Dim newText = If(txtNewLateReason IsNot Nothing, txtNewLateReason.Text.Trim(), "")
                If String.IsNullOrEmpty(reason) AndAlso Not String.IsNullOrEmpty(newText) Then
                    reason = newText
                    SaveToCustomReasons("Late Arrival", reason)
                End If
                detailText = $"Late Date: {FormatDateDisplay(If(reqLateDate IsNot Nothing, reqLateDate.Text, ""))}, Arrival Time: {TimeHelper.FormatTime12h(If(reqLateTime IsNot Nothing, reqLateTime.Text, ""))}, Reason: {reason}, Notes: {If(reqLateDetails IsNot Nothing, reqLateDetails.Text, "")}"
            ElseIf rTypeSelected = "OT Reg" Then
                Dim reason = reqOTReason.SelectedValue
                Dim newText = If(txtNewOTReason IsNot Nothing, txtNewOTReason.Text.Trim(), "")
                If String.IsNullOrEmpty(reason) AndAlso Not String.IsNullOrEmpty(newText) Then
                    reason = newText
                    SaveToCustomReasons("OT Reg", reason)
                End If
                Dim otHrsVal As Integer = 0
                Dim otMinsVal As Integer = 0
                If reqOTHours IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(reqOTHours.Text) Then Integer.TryParse(reqOTHours.Text, otHrsVal)
                If reqOTMinutes IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(reqOTMinutes.Text) Then Integer.TryParse(reqOTMinutes.Text, otMinsVal)
                Dim totalOtDec As Double = otHrsVal + (otMinsVal / 60.0)

                detailText = $"OT Date: {FormatDateDisplay(If(reqOTDate IsNot Nothing, reqOTDate.Text, ""))}, Total Hours: {Math.Round(totalOtDec, 2)}, Reason: {reason}, Notes: {If(reqOTDetails IsNot Nothing, reqOTDetails.Text, "")}"
            ElseIf rTypeSelected = "Time Change" Then
                Dim reason = reqTCReason.SelectedValue
                Dim newText = If(txtNewTCReason IsNot Nothing, txtNewTCReason.Text.Trim(), "")
                If String.IsNullOrEmpty(reason) AndAlso Not String.IsNullOrEmpty(newText) Then
                    reason = newText
                    SaveToCustomReasons("Time Change", reason)
                End If
                Dim inVal = Request.Form(reqTCCurrentIn.UniqueID)
                Dim outVal = Request.Form(reqTCCurrentOut.UniqueID)
                detailText = $"Date: {FormatDateDisplay(If(reqTCDate IsNot Nothing, reqTCDate.Text, ""))}, Type: {If(reqTCAttType IsNot Nothing, reqTCAttType.SelectedValue, "")}, Current: {TimeHelper.FormatTime12h(inVal)}-{TimeHelper.FormatTime12h(outVal)}, New In: {TimeHelper.FormatTime12h(If(reqTCNewIn IsNot Nothing, reqTCNewIn.Text, ""))}, New Out: {TimeHelper.FormatTime12h(If(reqTCNewOut IsNot Nothing, reqTCNewOut.Text, ""))}, Reason: {reason}"
            ElseIf rTypeSelected = "Comp Off" Then
                Dim reason = reqCompOffReason.SelectedValue
                Dim newText = If(txtNewCompOffReason IsNot Nothing, txtNewCompOffReason.Text.Trim(), "")
                If String.IsNullOrEmpty(reason) AndAlso Not String.IsNullOrEmpty(newText) Then
                    reason = newText
                    SaveToCustomReasons("CompOff", reason)
                End If
                detailText = $"Worked Date: {FormatDateDisplay(If(reqCompOffWorkedDate IsNot Nothing, reqCompOffWorkedDate.Text, ""))}, Leave From: {FormatDateDisplay(If(reqCompOffFromDate IsNot Nothing, reqCompOffFromDate.Text, ""))} To: {FormatDateDisplay(If(reqCompOffToDate IsNot Nothing, reqCompOffToDate.Text, ""))}, Days: {If(reqCompOffDaysHidden IsNot Nothing, reqCompOffDaysHidden.Value, "1")}, Reason: {reason}, Notes: {If(reqCompOffDetails IsNot Nothing, reqCompOffDetails.Text, "")}"
            Else
                detailText = If(reqOtherText IsNot Nothing, reqOtherText.Text, "")
            End If

            Dim req As New EmpRequest With {
                .RequestNo = GetNextRequestNo(),
                .EmployeeId = ActiveEmployeeId,
                .EmployeeName = If(litEmpName IsNot Nothing, litEmpName.Text, ""),
                .Branch = If(litEmpBranch IsNot Nothing, litEmpBranch.Text, ""),
                .RequestDateTime = If(reqDateTime IsNot Nothing, reqDateTime.Text, DateTime.Now.ToString("yyyy-MM-dd HH:mm")),
                .RequestType = rTypeSelected,
                .Details = detailText,
                .Status = "Pending",
                .Stage1Status = "Pending",
                .Stage2Status = "Pending",
                .Stage3Status = "Pending",
                .Stage4Status = "Pending",
                .Stage5Status = "Pending"
            }

            ' Automatically update Attendance Ledger for Half Day requests so they show as "Pending"
            If rTypeSelected = "Half Day" Then
                Try
                    Attendance.LoadDataFromFile()
                    Dim hdDate As DateTime = DateTime.MinValue
                    Dim formats() As String = {"dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "MM/dd/yyyy"}
                    
                    ' Extract date from details or controls
                    Dim dateStr As String = If(reqHalfDayDate IsNot Nothing, reqHalfDayDate.Text, "")
                    
                    ' Fallback 1: Request.Form
                    If String.IsNullOrEmpty(dateStr) Then
                        For Each k In Request.Form.AllKeys
                            If k IsNot Nothing AndAlso k.EndsWith("$reqHalfDayDate") Then
                                dateStr = Request.Form(k)
                                Exit For
                            End If
                        Next
                    End If

                    ' Fallback 2: detailText extraction
                    If String.IsNullOrEmpty(dateStr) Then
                        If detailText.Contains("Leave From: ") Then
                            dateStr = detailText.Split(New String() {"Leave From: "}, StringSplitOptions.None)(1).Split(" "c)(0).Trim()
                            If dateStr.EndsWith(",") Then dateStr = dateStr.Substring(0, dateStr.Length - 1)
                        End If
                    End If

                    If Not String.IsNullOrEmpty(dateStr) AndAlso DateTime.TryParseExact(dateStr, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, hdDate) Then
                        Dim empIdToUse As String = If(Not String.IsNullOrEmpty(ActiveEmployeeId), ActiveEmployeeId, Session("UserId").ToString())
                        
                        Dim record = Attendance.AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = empIdToUse AndAlso r.AttendanceDate.Date = hdDate.Date)
                        If record Is Nothing Then
                            record = New AttendanceRecord With {.EmployeeId = empIdToUse, .AttendanceDate = hdDate.Date}
                            Attendance.AttendanceData.Add(record)
                        End If
                        
                        ' Only update if not already approved/rejected to avoid overwriting final states
                        If String.IsNullOrEmpty(record.ApprovedBy) OrElse record.ApprovedBy = "-" Then
                            record.Status = "halfday"
                            record.HalfDayReason = If(reqLeaveReason IsNot Nothing AndAlso Not String.IsNullOrEmpty(reqLeaveReason.SelectedValue), reqLeaveReason.SelectedValue, "Half Day Request")
                            record.RequestNo = req.RequestNo
                            record.PermissionHours = "Standard Half Day"
                            record.ApprovedBy = "-" ' To show as Pending
                            record.ApprovedAt = "-"
                            Attendance.SaveDataToFile()
                        End If
                    End If
                Catch
                    ' Silent fail for ledger update, main request is already saved
                End Try
            End If

            EmpRequests.Add(req)
            SaveRequestsToFile()

            ' Reset the form for next time
            ResetRequestForm()

            ' Close modal and show success popup
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "reqSuccess", "alert('Request submitted successfully!'); document.getElementById('applyReqOverlay').style.display='none'; window.userClosedModal=true;", True)
        Catch ex As Exception
            Response.Redirect("ErrorHandler.aspx?msg=" & Server.UrlEncode("Submission Error: " & ex.Message))
        End Try
    End Sub

    Private Sub ResetRequestForm()
        Try
            If reqDetails IsNot Nothing Then reqDetails.SelectedIndex = 0
            If reqNo IsNot Nothing Then reqNo.Text = GetNextRequestNo()
            If reqOtherText IsNot Nothing Then reqOtherText.Text = ""

            ' Permission
            If reqPermDate IsNot Nothing Then reqPermDate.Text = ""
            If reqPermReason IsNot Nothing Then reqPermReason.SelectedIndex = 0
            If txtNewPersonalReason IsNot Nothing Then txtNewPersonalReason.Text = ""
            If reqPermFrom IsNot Nothing Then reqPermFrom.Text = ""
            If reqPermTo IsNot Nothing Then reqPermTo.Text = ""
            If reqPermDetails IsNot Nothing Then reqPermDetails.Text = ""

            ' Leave
            If reqLeaveFromDate IsNot Nothing Then reqLeaveFromDate.Text = ""
            If reqLeaveToDate IsNot Nothing Then reqLeaveToDate.Text = ""
            If reqLeaveReason IsNot Nothing Then reqLeaveReason.SelectedIndex = 0
            If txtNewLeaveReason IsNot Nothing Then txtNewLeaveReason.Text = ""
            If reqHalfDayDate IsNot Nothing Then reqHalfDayDate.Text = ""
            If reqHalfDayFrom IsNot Nothing Then reqHalfDayFrom.Text = ""
            If reqHalfDayTo IsNot Nothing Then reqHalfDayTo.Text = ""
            If hfHalfDayShift IsNot Nothing Then hfHalfDayShift.Value = "First Half"
            If reqLeaveDetails IsNot Nothing Then reqLeaveDetails.Text = ""

            ' Onduty
            If reqOnDutyFromDate IsNot Nothing Then reqOnDutyFromDate.Text = ""
            If reqOnDutyToDate IsNot Nothing Then reqOnDutyToDate.Text = ""
            If reqOnDutyReason IsNot Nothing Then reqOnDutyReason.SelectedIndex = 0
            If txtNewOnDutyReason IsNot Nothing Then txtNewOnDutyReason.Text = ""
            If reqOnDutyDetails IsNot Nothing Then reqOnDutyDetails.Text = ""

            ' Late Arrival
            If reqLateDate IsNot Nothing Then reqLateDate.Text = ""
            If reqLateTime IsNot Nothing Then reqLateTime.Text = ""
            If reqLateReason IsNot Nothing Then reqLateReason.SelectedIndex = 0
            If txtNewLateReason IsNot Nothing Then txtNewLateReason.Text = ""
            If reqLateDetails IsNot Nothing Then reqLateDetails.Text = ""

            ' OT
            If reqOTDate IsNot Nothing Then reqOTDate.Text = ""
            If reqOTHours IsNot Nothing Then reqOTHours.Text = ""
            If reqOTMinutes IsNot Nothing Then reqOTMinutes.Text = ""
            If reqOTReason IsNot Nothing Then reqOTReason.SelectedIndex = 0
            If txtNewOTReason IsNot Nothing Then txtNewOTReason.Text = ""
            If reqOTDetails IsNot Nothing Then reqOTDetails.Text = ""

            ' Time Change
            If reqTCDate IsNot Nothing Then reqTCDate.Text = ""
            If reqTCAttType IsNot Nothing Then reqTCAttType.SelectedIndex = 0
            If reqTCCurrentIn IsNot Nothing Then reqTCCurrentIn.Text = ""
            If reqTCCurrentOut IsNot Nothing Then reqTCCurrentOut.Text = ""
            If reqTCNewIn IsNot Nothing Then reqTCNewIn.Text = ""
            If reqTCNewOut IsNot Nothing Then reqTCNewOut.Text = ""
            If reqTCReason IsNot Nothing Then reqTCReason.SelectedIndex = 0
            If txtNewTCReason IsNot Nothing Then txtNewTCReason.Text = ""

            ' Advance
            If reqAdvAmount IsNot Nothing Then reqAdvAmount.Text = ""
            If reqAdvRepayMonths IsNot Nothing Then reqAdvRepayMonths.SelectedIndex = 0
            If reqAdvRepayMode IsNot Nothing Then reqAdvRepayMode.SelectedIndex = 0
            If reqAdvReason IsNot Nothing Then reqAdvReason.SelectedIndex = 0
            If txtNewAdvReason IsNot Nothing Then txtNewAdvReason.Text = ""
            If reqAdvDetails IsNot Nothing Then reqAdvDetails.Text = ""

            ' Comp Off
            If reqCompOffWorkedDate IsNot Nothing Then reqCompOffWorkedDate.Text = ""
            If reqCompOffFromDate IsNot Nothing Then reqCompOffFromDate.Text = ""
            If reqCompOffToDate IsNot Nothing Then reqCompOffToDate.Text = ""
            If reqCompOffReason IsNot Nothing Then reqCompOffReason.SelectedIndex = 0
            If txtNewCompOffReason IsNot Nothing Then txtNewCompOffReason.Text = ""
            If reqCompOffDetails IsNot Nothing Then reqCompOffDetails.Text = ""

            ' Update hfNewReasonText as well
            If hfNewReasonText IsNot Nothing Then hfNewReasonText.Value = ""
            If hfNewReasonCategory IsNot Nothing Then hfNewReasonCategory.Value = ""

        Catch
        End Try
    End Sub

    Protected Sub btnSaveMissedLog_Click(sender As Object, e As EventArgs) Handles btnSaveMissedLog.Click
        ' Save missed log request
        ' Generate a unique Request No
        Dim reqNoStr = GetNextRequestNo()

        Dim ml As New MissedLogRequest With {
            .Id = Guid.NewGuid().ToString(),
            .RequestNo = reqNoStr,
            .EmployeeId = ActiveEmployeeId,
            .AttendanceDate = DateTime.Parse(hfMissedDate.Value),
            .CurrentInTime = TimeHelper.FormatTime12h(hfMissedInTime.Value),
            .MissedOutTime = TimeHelper.FormatTime12h(hfMissedOutTime.Value),
            .Reason = hfMissedReason.Value,
            .RequestDate = DateTime.Now,
            .Status = "Pending",
            .Stage1Status = "Pending",
            .Stage2Status = "Pending",
            .Stage3Status = "Pending",
            .Stage4Status = "Pending",
            .Stage5Status = "Pending"
        }

        MissedLogRequests.Add(ml)
        SaveRequestsToFile()

        BindCalendar()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "mleSuccessHide", "mleCloseOverlay();", True)
    End Sub

    ' Helper methods for Repeater bindings
    Protected Function GetCalendarDayCss(dataItem As Object) As String
        Dim day = DirectCast(dataItem, CalendarDay)
        If Not day.IsCurrentMonth Then Return "cal-day-box not-current"

        Dim css = "cal-day-box"
        If day.IsToday Then css += " is-today"

        ' Safety check for AttendanceData
        Dim currentData = AttendanceData
        If currentData Is Nothing OrElse day Is Nothing Then Return css

        Dim targetDate As New Date(CurrentDate.Year, CurrentDate.Month, If(day.DayNumber > 0, day.DayNumber, 1))
        Dim record = currentData.FirstOrDefault(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso r.AttendanceDate.Date = targetDate.Date)

        If record IsNot Nothing Then
            Dim displayStatus = NormalizeCalendarStatusCss(record.Status)

            ' Detect Incomplete Logs (Missed Log)
            ' Defined as: Has InTime, No OutTime, and it is a past date.
            ' But if there is a pending missed log request, we still show as absent (pending).
            Dim hasIn = Not String.IsNullOrEmpty(record.InTime) AndAlso record.InTime <> "-"
            Dim hasOut = Not String.IsNullOrEmpty(record.OutTime) AndAlso record.OutTime <> "-"
            Dim isMissedLog = (hasIn AndAlso Not hasOut AndAlso targetDate.Date < DateTime.Today.Date)

            ' Safety check for MissedLogRequests
            Dim mReqs = MissedLogRequests
            Dim isPendingMissedLog = If(mReqs IsNot Nothing, mReqs.Any(Function(ml) ml IsNot Nothing AndAlso ml.EmployeeId = ActiveEmployeeId AndAlso
                                                             ml.AttendanceDate.Date = record.AttendanceDate.Date AndAlso
                                                             ml.Status = "Pending"), False)

            If isPendingMissedLog Then
                displayStatus = "absent"
            ElseIf isMissedLog Then
                displayStatus = "missedlog"
            Else
                ' Check if there is an approved or pending Permission request for this day
                Dim targetDateStr = targetDate.ToString("dd/MM/yyyy")
                Dim targetDateStrISO = targetDate.ToString("yyyy-MM-dd")
                Dim eReqs = EmpRequests
                Dim hasPermission = If(eReqs IsNot Nothing, eReqs.Any(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso String.Equals(r.RequestType, "Permission", StringComparison.OrdinalIgnoreCase) AndAlso r.Details IsNot Nothing AndAlso (r.Details.Contains(targetDateStr) OrElse r.Details.Contains(targetDateStrISO))), False)

                ' Also check record itself
                If Not hasPermission AndAlso record IsNot Nothing AndAlso Not String.IsNullOrEmpty(record.PermissionHours) Then
                    hasPermission = True
                End If

                If record.IsWorkFromHome Then
                    displayStatus = "wfh"
                ElseIf hasPermission Then
                    displayStatus = "permission"
                End If
            End If

            css += " box-" + displayStatus
        Else
            ' No record found: Check for Holiday or Auto-Absent
            Dim holiday = Holidays.CheckIsHoliday(targetDate, If(litEmpBranch IsNot Nothing, litEmpBranch.Text.Trim(), ""))
            Dim isHoliday As Boolean = (targetDate.DayOfWeek = DayOfWeek.Sunday OrElse holiday IsNot Nothing)

            If isHoliday Then
                css += " box-holiday"
            ElseIf JoinedDate <> Date.MinValue AndAlso targetDate.Date < JoinedDate.Date Then
                css += " box-na"
            ElseIf targetDate.Date < DateTime.Today.Date Then
                If IsEligibleForAutoCL(targetDate) Then
                    css += " box-cl"
                Else
                    css += " box-absent"
                End If
            ElseIf (targetDate.Date = DateTime.Today.Date) Then
                ' User requirement: Cutoff at 10:30 AM
                Dim cutoffH As Integer = 10
                Dim cutoffM As Integer = 30

                If DateTime.Now.TimeOfDay > New TimeSpan(cutoffH, cutoffM, 0) Then
                    If IsEligibleForAutoCL(targetDate) Then
                        css += " box-cl"
                    Else
                        css += " box-absent"
                    End If
                End If
            End If
        End If
        Return css
    End Function

    Private Shared Function NormalizeCalendarStatusCss(status As String) As String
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

    Private Function IsEligibleForAutoCL(targetDate As Date) As Boolean
        If JoinedDate = Date.MinValue Then Return False

        ' 1. Check if probation is over (at the end of the probation month)
        ' If ProbationMonths is 6, they start getting CL in the 7th month
        Dim probationEndDate = JoinedDate.AddMonths(ProbationMonths)
        If targetDate.Date < probationEndDate.Date Then Return False

        ' Common variables for holiday/branch checks
        Dim empBranch = If(litEmpBranch IsNot Nothing, litEmpBranch.Text.Trim(), "")
        Dim holidaysList = Holidays.GetSharedHolidays()

        ' 2. Check if this is a Sunday or Holiday (shouldn't consume CL)
        If targetDate.DayOfWeek = DayOfWeek.Sunday Then Return False
        If Holidays.CheckIsHoliday(targetDate, empBranch) IsNot Nothing Then
            Return False
        End If

        ' 3. "Month la onnu" - Check if there is already an absence in this month before this day
        ' Only count absences that are NOT holidays or Sundays
        Dim currentData = AttendanceData
        If currentData Is Nothing Then Return True

        ' Count how many days in this month BEFORE targetDate were absent (and thus would have been CL)
        ' We have to simulate the logic for all previous days of the month
        For d As Integer = 1 To targetDate.Day - 1
            Dim prevDate As New Date(targetDate.Year, targetDate.Month, d)
            ' Skip weekends/holidays
            If prevDate.DayOfWeek = DayOfWeek.Sunday Then Continue For
            If Holidays.CheckIsHoliday(prevDate, empBranch) IsNot Nothing Then Continue For

            ' Check if they were absent on this day
            Dim hasRecord = currentData.Any(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso r.AttendanceDate.Date = prevDate.Date)
            If Not hasRecord Then
                ' This was an absence. Since it's before the current targetDate, the VERY FIRST one must have consumed the CL.
                ' So current day is NOT eligible.
                Return False
            End If

            Dim rec = currentData.FirstOrDefault(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso r.AttendanceDate.Date = prevDate.Date)
            If rec IsNot Nothing AndAlso (rec.Status.ToLower() = "absent" Or rec.Status.ToLower() = "cl") Then
                Return False
            End If
        Next

        Return True
    End Function

    Protected Function GetCalendarStatusHtml(dataItem As Object) As String
        Dim day = DirectCast(dataItem, CalendarDay)
        If Not day.IsCurrentMonth Then Return ""

        Dim targetDate As New Date(CurrentDate.Year, CurrentDate.Month, If(day.DayNumber > 0, day.DayNumber, 1))
        ' Safety check for AttendanceData
        Dim currentData = AttendanceData
        Dim record = If(currentData IsNot Nothing, currentData.FirstOrDefault(Function(r) r.EmployeeId = ActiveEmployeeId AndAlso r.AttendanceDate.Date = targetDate.Date), Nothing)

        ' Look for any request (Permission, Leave, etc.) for this day
        Dim reqNum As String = ""
        Dim summaryHtml As String = ""
        If record IsNot Nothing AndAlso Not String.IsNullOrEmpty(record.RequestNo) Then
            reqNum = record.RequestNo
        End If

        ' Check active requests list to fetch Request No and calculate Metrics
        Dim targetDateStr = targetDate.ToString("dd/MM/yyyy")
        ' Also check for YYYY-MM-DD format as some records might use it
        Dim targetDateStrISO = targetDate.ToString("yyyy-MM-dd")

        ' Filter requests using safe, null-aware logic
        Dim eReqs = EmpRequests
        Dim allMatchingReqs = If(eReqs IsNot Nothing, eReqs.Where(Function(r)
Return r IsNot Nothing AndAlso r.EmployeeId = ActiveEmployeeId AndAlso
                                                                            r.Details IsNot Nothing AndAlso
                                                                            (r.Details.Contains(targetDateStr) OrElse r.Details.Contains(targetDateStrISO))
                                                                  End Function).ToList(), New List(Of EmpRequest))

        ' Prioritize Permission requests for display if multiple exist, otherwise take the latest
        Dim matchedReq = allMatchingReqs.LastOrDefault(Function(r) r IsNot Nothing AndAlso r.RequestType = "Permission")
        If matchedReq Is Nothing Then matchedReq = allMatchingReqs.LastOrDefault()

        If matchedReq IsNot Nothing Then
            If String.IsNullOrEmpty(reqNum) Then reqNum = If(matchedReq.RequestNo, "")

            Dim rType = DirectCast(If(matchedReq.RequestType, ""), String).Trim()
            Dim details = If(matchedReq.Details, "")

            ' If we have no details, we can't show a summary, but we can't crash either
            If String.IsNullOrEmpty(details) Then
                Select Case rType
                    Case "Permission", "Leave", "Onduty", "OT Reg", "Late Arrival", "Advance Request"
                        summaryHtml = "<div class='cal-time-info' style='font-size:0.55rem; color:#94a3b8;'>Summary not available</div>"
                End Select
            Else
                Select Case rType
                    Case "Permission"
                        Dim hTaken As String = "0.0"
                        If details.Contains("Time: ") OrElse (details.Contains("From: ") AndAlso details.Contains("To: ")) Then
                            Try
                                Dim fromTime As String = ""
                                Dim toTime As String = ""
                                If details.Contains("Time: ") Then
                                    Dim timePart = details.Split({"Time: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                                    Dim times = timePart.Split({" to "}, StringSplitOptions.None)
                                    If times.Length = 2 Then
                                        fromTime = times(0).Trim()
                                        toTime = times(1).Trim()
                                    End If
                                Else
                                    fromTime = details.Split({"From: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                                    toTime = details.Split({"To: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                                End If

                                If Not String.IsNullOrEmpty(fromTime) AndAlso Not String.IsNullOrEmpty(toTime) Then
                                    Dim t1 As DateTime, t2 As DateTime
                                    If DateTime.TryParse(fromTime, t1) AndAlso DateTime.TryParse(toTime, t2) Then
                                        Dim diff = t2 - t1
                                        If diff.TotalMinutes < 0 Then diff = diff.Add(TimeSpan.FromDays(1))
                                        hTaken = diff.TotalHours.ToString("F1")
                                    End If
                                End If
                            Catch
                            End Try
                        End If
                        summaryHtml = $"<div class='cal-time-info' style='font-size:0.58rem; color:#475569;'><b>Allowed:</b> 1.5 Hr</div>" &
                                 $"<div class='cal-time-info' style='font-size:0.58rem; color:#475569;'><b>Taken:</b> {hTaken} Hr</div>"

                    Case "Leave"
                        Dim dTaken As String = "1"
                        If details.Contains("Days: ") Then
                            dTaken = details.Split({"Days: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                        End If
                        summaryHtml = $"<div class='cal-time-info' style='font-size:0.58rem; color:#475569;'><b>Allowed:</b> 1.5 Days</div>" &
                                 $"<div class='cal-time-info' style='font-size:0.58rem; color:#475569;'><b>Taken:</b> {dTaken} Day(s)</div>"

                    Case "Half Day"
                        Dim hdTaken As String = "0.5"
                        Dim hdTiming As String = "Standard"
                        If details.Contains("Days: ") Then
                            hdTaken = details.Split({"Days: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                        End If
                        If details.Contains("Timing: ") Then
                            hdTiming = details.Split({"Timing: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                        End If
                        summaryHtml = $"<div class='cal-time-info' style='font-size:0.58rem; color:#475569;'><b>Shift:</b> {hdTiming}</div>" &
                                 $"<div class='cal-time-info' style='font-size:0.58rem; color:#475569;'><b>Taken:</b> {hdTaken} Day</div>"

                    Case "Onduty"
                        Dim odDays As String = "1"
                        If details.Contains("Days: ") Then
                            odDays = details.Split({"Days: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                        End If
                        summaryHtml = $"<div class='cal-time-info' style='font-size:0.58rem; color:#475569;'><b>Duration:</b> {odDays} Day(s)</div>"

                    Case "OT Reg"
                        Dim otHrs As String = "0"
                        If details.Contains("Total Hours: ") Then
                            otHrs = details.Split({"Total Hours: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                        End If
                        summaryHtml = $"<div class='cal-time-info' style='font-size:0.58rem; color:#475569;'><b>Requested:</b> {otHrs} Hr</div>"

                    Case "Late Arrival"
                        Dim lTime As String = "-"
                        If details.Contains("Time: ") Then
                            lTime = details.Split({"Time: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                        End If
                        summaryHtml = $"<div class='cal-time-info' style='font-size:0.58rem; color:#475569;'><b>Arrival:</b> {TimeHelper.FormatTime12h(lTime)}</div>"

                    Case "Advance Request"
                        Dim amt As String = "0"
                        If details.Contains("Amount: ") Then
                            amt = details.Split({"Amount: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                        End If
                        summaryHtml = $"<div class='cal-time-info' style='font-size:0.58rem; color:#475569;'><b>Amount:</b> {amt}</div>"

                    Case "Time Change"
                        summaryHtml = "<div class='cal-time-info' style='font-size:0.58rem; color:#475569;'><b>Type:</b> Time Correction</div>"
                End Select
            End If
        End If

        Dim html As String = ""

        ' Show Request No at the VERY TOP
        If Not String.IsNullOrEmpty(reqNum) Then
            html += $"<div class='cal-time-info' style='color:#6366f1; font-weight:800; margin-bottom:2px; font-size:0.72rem;'>{reqNum}</div>"

            ' Add Summary Row if available
            If Not String.IsNullOrEmpty(summaryHtml) Then
                html += "<div class='cal-time-row' style='justify-content:center; gap:6px; margin-bottom:5px; opacity:0.95; flex-wrap:wrap;'>" & summaryHtml & "</div>"
            End If
        End If

        If record IsNot Nothing Then
            ' Check if this day is also a holiday, even if there's an attendance record
            Dim holiday = Holidays.CheckIsHoliday(targetDate, If(litEmpBranch IsNot Nothing, litEmpBranch.Text.Trim(), ""))
            Dim isSunday As Boolean = (targetDate.DayOfWeek = DayOfWeek.Sunday)
            Dim holidayName As String = ""
            If isSunday Then holidayName = "SUNDAY" Else If holiday IsNot Nothing Then holidayName = holiday.Name.ToUpper()

            Dim displayStatus = NormalizeCalendarStatusCss(record.Status)
            Dim isPendingMissedLog As Boolean = False
            ' Show pending missed log indicator and force ABSENT style if pending
            isPendingMissedLog = MissedLogRequests.Any(Function(ml) ml IsNot Nothing AndAlso ml.EmployeeId = ActiveEmployeeId AndAlso
                                                                 ml.AttendanceDate.Date = record.AttendanceDate.Date AndAlso
                                                                 ml.Status = "Pending")

            Dim hasIn = Not String.IsNullOrEmpty(record.InTime) AndAlso record.InTime <> "-"
            Dim hasOut = Not String.IsNullOrEmpty(record.OutTime) AndAlso record.OutTime <> "-"

            Dim isMissedLog = (hasIn AndAlso Not hasOut AndAlso targetDate.Date < DateTime.Today.Date)

            If isPendingMissedLog Then
                displayStatus = "absent"
            ElseIf isMissedLog Then
                displayStatus = "missedlog"
            ElseIf record.IsWorkFromHome Then
                displayStatus = "wfh"
            End If

            Dim statusText = displayStatus.ToUpper()
            If displayStatus = "onduty" Then statusText = "ON DUTY"
            If displayStatus = "missedlog" Then statusText = "MISSED LOG"
            If displayStatus = "compoff" Then statusText = "COMP OFF"
            If displayStatus = "wfh" Then statusText = "WFH"

            ' If there's an approved or pending Permission request, show it as PERMISSION
            Dim isPermission = (matchedReq IsNot Nothing AndAlso String.Equals(matchedReq.RequestType, "Permission", StringComparison.OrdinalIgnoreCase))

            ' Also check if the record itself has permission data as a fallback
            If Not isPermission AndAlso record IsNot Nothing AndAlso Not String.IsNullOrEmpty(record.PermissionHours) Then
                If displayStatus <> "compoff" Then
                    isPermission = True
                End If
            End If

            If isPermission AndAlso displayStatus <> "wfh" Then
                statusText = "PERMISSION"
                displayStatus = "permission"
            End If

            ' PRIORITY: If it's a holiday, show the holiday name as the main tag, 
            ' but keep the background color of the actual status (e.g. purple for On Duty)
            If Not String.IsNullOrEmpty(holidayName) Then
                html += $"<div class='cal-status-tag text-{displayStatus}'>{holidayName}</div>"
                ' If they actually worked/recorded something, show that record status as a sub-text
                If displayStatus <> "absent" Then
                    html += $"<div class='cal-time-info' style='color:#6366f1; font-size:9px; font-weight:bold; margin-top:2px;'>{statusText}</div>"
                End If
            Else
                html += $"<div class='cal-status-tag text-{displayStatus}'>{statusText}</div>"
            End If

            ' Display Permission Window if applicable
            If displayStatus = "permission" Then
                Dim windowText As String = ""
                If record IsNot Nothing AndAlso Not String.IsNullOrEmpty(record.PermissionHours) Then
                    windowText = record.PermissionHours
                ElseIf matchedReq IsNot Nothing AndAlso matchedReq.Details IsNot Nothing Then
                    Dim det = matchedReq.Details
                    If det.Contains("From: ") AndAlso det.Contains("To: ") Then
                        Dim fTime = det.Split({"From: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                        Dim tTime = det.Split({"To: "}, StringSplitOptions.None)(1).Split({","}, StringSplitOptions.None)(0)
                        windowText = $"{fTime} to {tTime}"
                    End If
                End If

                If Not String.IsNullOrEmpty(windowText) Then
                    If windowText.Contains(" to ") Then
                        Dim pts = windowText.Split(New String() {" to "}, StringSplitOptions.None)
                        If pts.Length = 2 Then windowText = $"{TimeHelper.FormatTime12h(pts(0))} - {TimeHelper.FormatTime12h(pts(1))}"
                    End If
                    html += $"<div class='cal-time-info' style='color:#6366f1; font-size:10px; font-weight:800; margin-top:2px;'>{windowText}</div>"
                End If
            End If

            If isPendingMissedLog Then
                html += $"<div class='cal-time-info' style='color:#ef4444; font-size:9px; font-weight:bold;'>PENDING APPROVAL</div>"
            End If

            ' Only show times if it's NOT a pending absent display (unless user wants to see their In-Time still)
            Dim normalizedRecordStatus = NormalizeCalendarStatusCss(record.Status)
            If normalizedRecordStatus = "present" OrElse normalizedRecordStatus = "halfday" OrElse displayStatus = "wfh" Then
                Dim inStyle As String = ""

                ' Threshold detection based on Employee Shift and 10-minute grace period
                If TimeHelper.IsLateWithShift(record.InTime, ActiveShiftText, targetDate, "", ActiveEmployeeId) Then
                    inStyle = "style='color:#ef4444; font-weight:bold;'"
                End If

                ' Row 1: IN & OUT
                html += "<div class='cal-time-row'>"
                If Not String.IsNullOrEmpty(record.InTime) AndAlso record.InTime <> "-" Then
                    html += $"<div class='cal-time-info' {inStyle}><b>IN:</b> {TimeHelper.FormatTime12h(record.InTime)}</div>"
                End If
                If Not String.IsNullOrEmpty(record.OutTime) AndAlso record.OutTime <> "-" Then
                    html += $"<div class='cal-time-info'><b>OUT:</b> {TimeHelper.FormatTime12h(record.OutTime)}</div>"
                End If
                html += "</div>"

                ' Row 2: LUNCH IN & LUNCH OUT
                If (Not String.IsNullOrEmpty(record.LunchStartTime) AndAlso record.LunchStartTime <> "-") OrElse (Not String.IsNullOrEmpty(record.LunchEndTime) AndAlso record.LunchEndTime <> "-") Then
                    html += "<div class='cal-time-row'>"
                    If Not String.IsNullOrEmpty(record.LunchStartTime) AndAlso record.LunchStartTime <> "-" Then
                        html += $"<div class='cal-time-info'><b>L.IN:</b> {TimeHelper.FormatTime12h(record.LunchStartTime)}</div>"
                    End If
                    If Not String.IsNullOrEmpty(record.LunchEndTime) AndAlso record.LunchEndTime <> "-" Then
                        html += $"<div class='cal-time-info'><b>L.OUT:</b> {TimeHelper.FormatTime12h(record.LunchEndTime)}</div>"
                    End If
                    html += "</div>"
                End If
            End If
            Return html
        Else
            ' No record: Check for Holiday or Auto-Absent
            Dim holiday = Holidays.CheckIsHoliday(targetDate, If(litEmpBranch IsNot Nothing, litEmpBranch.Text.Trim(), ""))
            Dim isHoliday As Boolean = (targetDate.DayOfWeek = DayOfWeek.Sunday OrElse holiday IsNot Nothing)

            If isHoliday Then
                Dim holidayName As String = "HOLIDAY"
                If targetDate.DayOfWeek = DayOfWeek.Sunday Then
                    holidayName = "SUNDAY"
                ElseIf holiday IsNot Nothing Then
                    holidayName = holiday.Name.ToUpper()
                End If
                Return $"<div class='cal-status-tag text-holiday'>{holidayName}</div>"
            ElseIf JoinedDate <> Date.MinValue AndAlso targetDate.Date < JoinedDate.Date Then
                Return "<div class='cal-status-tag text-na'>N/A</div>"
            ElseIf targetDate.Date < DateTime.Today.Date Then
                If IsEligibleForAutoCL(targetDate) Then
                    Return "<div class='cal-status-tag text-cl'>CL</div>"
                Else
                    Return "<div class='cal-status-tag text-absent'>ABSENT</div>"
                End If
            ElseIf (targetDate.Date = DateTime.Today.Date) Then
                ' User requirement: Cutoff at 10:30 AM
                Dim cutoffH As Integer = 10
                Dim cutoffM As Integer = 30
                
                If DateTime.Now.TimeOfDay > New TimeSpan(cutoffH, cutoffM, 0) Then
                    If IsEligibleForAutoCL(targetDate) Then
                        Return "<div class='cal-status-tag text-cl'>CL</div>"
                    Else
                        Return "<div class='cal-status-tag text-absent'>ABSENT</div>"
                    End If
                End If
            End If
        End If
        Return ""
    End Function

    Private Function GetNextRequestNo() As String
        Dim maxNo As Integer = 0

        If EmpRequests IsNot Nothing Then
            For Each req In EmpRequests
                Dim n As Integer
                If req IsNot Nothing AndAlso Integer.TryParse(If(req.RequestNo, "").Trim(), n) Then
                    maxNo = Math.Max(maxNo, n)
                End If
            Next
        End If

        If MissedLogRequests IsNot Nothing Then
            For Each req In MissedLogRequests
                Dim n As Integer
                If req IsNot Nothing AndAlso Integer.TryParse(If(req.RequestNo, "").Trim(), n) Then
                    maxNo = Math.Max(maxNo, n)
                End If
            Next
        End If

        Return (maxNo + 1).ToString("D4")
    End Function

    ''' <summary>Converts HH:mm (24h) to hh:mm AM/PM. Returns original if already 12h.</summary>
    Private Function FormatDateDisplay(isoDate As String) As String
        If String.IsNullOrEmpty(isoDate) Then Return ""
        Dim dt As DateTime
        If DateTime.TryParse(isoDate, dt) Then
            Return dt.ToString("dd/MM/yyyy")
        End If
        Return isoDate
    End Function

    Private Sub LoadCustomReasons()
        Try
            Dim empId = ActiveEmployeeId
            Dim path = Server.MapPath("~/App_Data/CustomReasons.json")
            Dim json = "{}"
            If File.Exists(path) Then
                json = File.ReadAllText(path)
            End If

            Dim serializer As New JavaScriptSerializer()
            Dim rawReasons = serializer.Deserialize(Of Dictionary(Of String, List(Of String)))(json)
            If rawReasons Is Nothing Then rawReasons = New Dictionary(Of String, List(Of String))()

            ' Prepare a combined dictionary for the UI (JS and DDLs)
            Dim combinedReasons As New Dictionary(Of String, List(Of String))()
            Dim categories = New String() {"PermissionPersonal", "PermissionDuty", "Leave", "Onduty", "Late Arrival", "OT Reg", "Time Change", "Advance Request", "CompOff"}

            For Each cat In categories
                Dim list As New List(Of String)()

                ' 1. Load from Global (original key)
                If rawReasons.ContainsKey(cat) Then
                    list.AddRange(rawReasons(cat))
                End If

                ' 2. Load from User-specific key
                Dim userKey = cat & "_" & empId
                If Not String.IsNullOrEmpty(empId) AndAlso rawReasons.ContainsKey(userKey) Then
                    For Each r In rawReasons(userKey)
                        If Not list.Any(Function(x) x.Equals(r, StringComparison.OrdinalIgnoreCase)) Then
                            list.Add(r)
                        End If
                    Next
                End If

                combinedReasons(cat) = list.OrderBy(Function(x) x).ToList()
            Next

            ' Update hfCustomReasonsJson with the COMBINED (but filtered for this user) data
            hfCustomReasonsJson.Value = serializer.Serialize(combinedReasons)

            ' Helper to populate DDL
            Dim populate = Sub(ddl As DropDownList, category As String)
                               If ddl Is Nothing Then Return
                               ddl.Items.Clear()
                               ddl.Items.Add(New ListItem("-- Select Reason --", ""))
                               If combinedReasons.ContainsKey(category) Then
                                   For Each r In combinedReasons(category)
                                       ddl.Items.Add(New ListItem(r, r))
                                   Next
                               End If
                           End Sub

            ' Note: Permission DDL is handled via JS on toggle, but we set initial state
            Dim pType = If(hfPermType IsNot Nothing AndAlso hfPermType.Value = "Personal", "PermissionPersonal", "PermissionDuty")
            populate(reqPermReason, pType)
            populate(reqLeaveReason, "Leave")
            populate(reqOnDutyReason, "Onduty")
            populate(reqLateReason, "Late Arrival")
            populate(reqOTReason, "OT Reg")
            populate(reqTCReason, "Time Change")
            populate(reqAdvReason, "Advance Request")
            populate(reqCompOffReason, "CompOff")
            populate(ddlOnDutyPurpose, "Onduty")
        Catch ex As Exception
            ' Log or ignore
        End Try
    End Sub

    Private Sub SaveToCustomReasons(category As String, reason As String)
        If String.IsNullOrEmpty(category) Or String.IsNullOrEmpty(reason) Then Return

        Dim empId = ActiveEmployeeId
        If String.IsNullOrEmpty(empId) Then Return

        ' Use a user-specific key for saving new reasons
        Dim storageKey = category & "_" & empId

        Dim path = Server.MapPath("~/App_Data/CustomReasons.json")
        Dim json = "{}"
        If File.Exists(path) Then
            json = File.ReadAllText(path)
        End If

        Dim serializer As New JavaScriptSerializer()
        Dim reasons = serializer.Deserialize(Of Dictionary(Of String, List(Of String)))(json)
        If reasons Is Nothing Then reasons = New Dictionary(Of String, List(Of String))()

        If Not reasons.ContainsKey(storageKey) Then
            reasons(storageKey) = New List(Of String)()
        End If

        If Not reasons(storageKey).Any(Function(r) r IsNot Nothing AndAlso r.Equals(reason, StringComparison.OrdinalIgnoreCase)) Then
            reasons(storageKey).Add(reason)
            File.WriteAllText(path, serializer.Serialize(reasons))
        End If
    End Sub


    Protected Sub btnAddCustomReason_Click(sender As Object, e As EventArgs)
        Try
            Dim category = hfNewReasonCategory.Value
            Dim reason = hfNewReasonText.Value.Trim()

            If String.IsNullOrEmpty(category) Or String.IsNullOrEmpty(reason) Then Return

            ' Rename shorthand categories to match JSON keys if needed
            Select Case category
                Case "Late" : category = "Late Arrival"
                Case "OT" : category = "OT Reg"
                Case "TC" : category = "Time Change"
                Case "Advance" : category = "Advance Request"
            End Select

            SaveToCustomReasons(category, reason)

            ' Reload UI
            LoadCustomReasons()

            ' Set the newly added reason as selected
            Dim ddlToUpdate As DropDownList = Nothing
            Select Case category
                Case "PermissionPersonal", "PermissionDuty" : ddlToUpdate = reqPermReason
                Case "Leave" : ddlToUpdate = reqLeaveReason
                Case "Onduty" : ddlToUpdate = reqOnDutyReason
                Case "Late Arrival" : ddlToUpdate = reqLateReason
                Case "OT Reg" : ddlToUpdate = reqOTReason
                Case "Time Change" : ddlToUpdate = reqTCReason
                Case "Advance Request" : ddlToUpdate = reqAdvReason
                Case "CompOff" : ddlToUpdate = reqCompOffReason
            End Select

            If ddlToUpdate IsNot Nothing Then
                Dim item = ddlToUpdate.Items.FindByValue(reason)
                If item IsNot Nothing Then
                    ddlToUpdate.SelectedValue = reason
                End If
            End If

            ' Clear inputs
            If category = "PermissionPersonal" Or category = "PermissionDuty" Then
                txtNewPersonalReason.Text = ""
            ElseIf category = "Leave" Then
                txtNewLeaveReason.Text = ""
            ElseIf category = "Onduty" Then
                txtNewOnDutyReason.Text = ""
            ElseIf category = "Late Arrival" Then
                txtNewLateReason.Text = ""
            ElseIf category = "OT Reg" Then
                txtNewOTReason.Text = ""
            ElseIf category = "Time Change" Then
                txtNewTCReason.Text = ""
            ElseIf category = "Advance Request" Then
                txtNewAdvReason.Text = ""
            ElseIf category = "CompOff" Then
                txtNewCompOffReason.Text = ""
            End If
            hfNewReasonText.Value = ""

            ' RE-OPEN MODAL AND SYNC UI
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "reopenModal",
                $"document.getElementById('applyReqOverlay').style.display='flex'; " &
                $"reqCheckOther(document.getElementById('{reqDetails.ClientID}'));", True)

            ' If it's permission, we need to trigger the JS toggle to ensure UI stays in sync 
            If category.StartsWith("Permission") Then
                Dim typeName = If(category = "PermissionPersonal", "personal", "duty")
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "togglePermAfterAdd", $"setTimeout(function(){{ togglePermType('{typeName}'); }}, 50);", True)
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "selectNewReason", $"setTimeout(function(){{ var ddl = document.getElementById('{reqPermReason.ClientID}'); if(ddl) ddl.value = '{reason.Replace("'", "\'")}'; }}, 100);", True)
            End If

        Catch ex As Exception
            ' Handle error
        End Try
    End Sub



    ' JSON Persistence helpers
    Public Shared Sub SaveRequestsToFile()
        Try
            Dim ctx = HttpContext.Current
            If ctx Is Nothing Then Return
            Dim path As String = ctx.Server.MapPath("~/App_Data/RequestsRecords.json")
            Dim js As New JavaScriptSerializer()
            Dim data As New Dictionary(Of String, Object) From {
                {"EmpRequests", EmpRequests},
                {"MissedLogRequests", MissedLogRequests}
            }
            File.WriteAllText(path, js.Serialize(data))
        Catch
        End Try
    End Sub

    Public Class RequestsRoot
        Public Property EmpRequests As List(Of EmpRequest)
        Public Property MissedLogRequests As List(Of MissedLogRequest)
    End Class

    Public Shared Sub LoadRequestsFromFile()
        Try
            Dim ctx = HttpContext.Current
            If ctx Is Nothing Then Return
            Dim path As String = ctx.Server.MapPath("~/App_Data/RequestsRecords.json")
            If File.Exists(path) Then
                ' Cache check
                Dim currentFileTime = File.GetLastWriteTime(path)
                If EmpRequests IsNot Nothing AndAlso EmpRequests.Count > 0 AndAlso currentFileTime <= _lastRequestsFileTime Then
                    Return
                End If

                Dim js As New JavaScriptSerializer()
                Dim json = File.ReadAllText(path)
                Dim root As RequestsRoot = js.Deserialize(Of RequestsRoot)(json)
                
                If root IsNot Nothing Then
                    If root.EmpRequests IsNot Nothing Then 
                        EmpRequests = root.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r IsNot Nothing).ToList()
                        Dim empList = Attendance.Employees
                        For Each r In EmpRequests
                            If String.IsNullOrEmpty(r.Status) Then r.Status = "Pending"
                            If String.IsNullOrEmpty(r.Stage1Status) Then r.Stage1Status = "Pending"
                            If String.IsNullOrEmpty(r.Stage2Status) Then r.Stage2Status = "Pending"
                            If String.IsNullOrEmpty(r.Stage3Status) Then r.Stage3Status = "Pending"
                            If String.IsNullOrEmpty(r.Stage4Status) Then r.Stage4Status = "Pending"
                            If String.IsNullOrEmpty(r.Stage5Status) Then r.Stage5Status = "Pending"

                            If empList IsNot Nothing AndAlso empList.Count > 0 Then
                                Dim matchingEmp = empList.FirstOrDefault(Function(e) e.OfficialId.Equals(r.EmployeeId, StringComparison.OrdinalIgnoreCase) OrElse e.Id.Equals(r.EmployeeId, StringComparison.OrdinalIgnoreCase))
                                If matchingEmp IsNot Nothing AndAlso Not String.IsNullOrEmpty(matchingEmp.Id) Then
                                    r.EmployeeId = matchingEmp.Id
                                End If
                            End If
                        Next
                    End If
                    If root.MissedLogRequests IsNot Nothing Then
                        MissedLogRequests = root.MissedLogRequests.Where(Function(ml) ml IsNot Nothing).ToList()
                        Dim empList = Attendance.Employees
                        For Each ml In MissedLogRequests
                            If String.IsNullOrEmpty(ml.Status) Then ml.Status = "Pending"
                            If String.IsNullOrEmpty(ml.Stage1Status) Then ml.Stage1Status = "Pending"
                            If String.IsNullOrEmpty(ml.Stage2Status) Then ml.Stage2Status = "Pending"
                            If String.IsNullOrEmpty(ml.Stage3Status) Then ml.Stage3Status = "Pending"
                            If String.IsNullOrEmpty(ml.Stage4Status) Then ml.Stage4Status = "Pending"
                            If String.IsNullOrEmpty(ml.Stage5Status) Then ml.Stage5Status = "Pending"
                            ml.AttendanceDate = ml.AttendanceDate.ToLocalTime().Date
                            ml.RequestDate = ml.RequestDate.ToLocalTime()

                            If empList IsNot Nothing AndAlso empList.Count > 0 Then
                                Dim matchingEmp = empList.FirstOrDefault(Function(e) e.OfficialId.Equals(ml.EmployeeId, StringComparison.OrdinalIgnoreCase) OrElse e.Id.Equals(ml.EmployeeId, StringComparison.OrdinalIgnoreCase))
                                If matchingEmp IsNot Nothing AndAlso Not String.IsNullOrEmpty(matchingEmp.Id) Then
                                    ml.EmployeeId = matchingEmp.Id
                                End If
                            End If
                        Next
                    End If
                    _lastRequestsFileTime = currentFileTime
                End If
            End If
        Catch
        End Try
    End Sub

    Public Shared Sub LoadDataFromFile()
        Attendance.LoadDataFromFile()
    End Sub

    Public Shared Sub SaveDataToFile()
        Attendance.SaveDataToFile()
    End Sub
End Class


