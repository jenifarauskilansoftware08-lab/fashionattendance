Imports System
Imports System.Web.UI
Imports System.Web.UI.WebControls



Partial Public Class OTLedger
    Inherits System.Web.UI.Page

    ' OT Entry Class
    Public Class OTLedgerEntry
        Public Property RequestNo As String
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property EmployeeRole As String
        Public Property Initials As String
        Public Property WorkDate As String
        Public Property InTime As String
        Public Property OutTime As String
        Public Property TotalHours As String
        Public Property RawHours As Double
        Public Property OTPay As String
        Public Property RequestedOn As String
        Public Property ApprovedBy As String
        Public Property ApprovedByDesignation As String
        Public Property ApprovedAt As String
        Public Property AvatarBgColor As String
        Public Property AvatarTextColor As String
        Public Property AvatarBorderColor As String
        Public Property PhotoPath As String

        Public Sub SetAvatar(name As String)
            Initials = New String(name.Split(" "c).Where(Function(s) Not String.IsNullOrWhiteSpace(s)).Select(Function(s) s(0)).ToArray())
            Dim hash As Integer = Initials.GetHashCode()
            Dim rand As New Random(hash)
            Dim hue As Double = rand.NextDouble() * 360
            AvatarBgColor = $"hsl({hue}, 90%, 95%)"
            AvatarTextColor = $"hsl({hue}, 70%, 40%)"
            AvatarBorderColor = $"hsl({hue}, 80%, 90%)"
        End Sub
    End Class

    ' Header Controls
    ' Controls are defined in OTLedger.aspx.designer.vb

    ' Mock Data
    Private Shared OTData As New List(Of OTLedgerEntry)

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        Attendance.InitializeData()
        If Not IsPostBack Then
            Dim now As DateTime = DateTime.Now
            Dim firstDay As New DateTime(now.Year, now.Month, 1)
            Dim lastDay As New DateTime(now.Year, now.Month, DateTime.DaysInMonth(now.Year, now.Month))

            ddlFilterEmployees.DataSource = Attendance.Employees
            ddlFilterEmployees.DataTextField = "Name"
            ddlFilterEmployees.DataValueField = "Name"
            ddlFilterEmployees.DataBind()
            ddlFilterEmployees.Items.Insert(0, New ListItem("All Employees", ""))

            txtFilterStartDate.Text = firstDay.ToString("yyyy-MM-dd")
            txtFilterEndDate.Text = lastDay.ToString("yyyy-MM-dd")

            ddlModalEmployees.DataSource = Attendance.Employees
            ddlModalEmployees.DataTextField = "Name"
            ddlModalEmployees.DataValueField = "Name"
            ddlModalEmployees.DataBind()
            ddlModalEmployees.Items.Insert(0, New ListItem("Select Employee", ""))

            BindRepeater()
        End If
    End Sub

    Private Sub BindRepeater()
        empAttendance.InitializeData()
        Dim emps = Attendance.Employees

        ' 1. Fetch approved OT from requests
        Dim approvedOT = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "OT Reg" AndAlso r.Status = "Approved").ToList()
        Dim displayList As New List(Of OTLedgerEntry)

        Dim formats() As String = {"dd-MM-yyyy hh:mm tt", "yyyy-MM-dd HH:mm", "dd/MM/yyyy", "yyyy-MM-dd", "dd-MM-yyyy", "d/M/yyyy", "M/d/yyyy"}
        
        ' Process requests first
        For Each req In approvedOT
            Dim emp = emps.FirstOrDefault(Function(em) em.Id = req.EmployeeId OrElse em.Name.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) OrElse em.Name.Equals(req.EmployeeName, StringComparison.OrdinalIgnoreCase))
            Dim empName = If(emp IsNot Nothing, emp.Name, req.EmployeeName)

            Dim reqDate As DateTime = DateTime.MinValue
            Dim otHoursFromDetails As Double = 0

            ' Try get from Details
            If Not String.IsNullOrEmpty(req.Details) AndAlso req.Details.Contains("OT Date: ") Then
                Try
                    Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                    For Each part In parts
                        If part.StartsWith("OT Date: ") Then
                            Dim dateString As String = part.Replace("OT Date: ", "").Trim()
                            DateTime.TryParseExact(dateString, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, reqDate)
                            If reqDate = DateTime.MinValue Then DateTime.TryParse(dateString, reqDate)
                        End If
                        If part.StartsWith("Total Hours: ") Then Double.TryParse(part.Replace("Total Hours: ", "").Trim(), otHoursFromDetails)
                    Next
                Catch
                End Try
            End If

            If reqDate = DateTime.MinValue Then
                Dim cleanStr = If(req.RequestDateTime IsNot Nothing, req.RequestDateTime.Replace(" PM", "").Replace(" AM", "").Replace(" pm", "").Replace(" am", "").Trim(), "")
                If Not DateTime.TryParseExact(cleanStr, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, reqDate) Then
                    If Not DateTime.TryParse(cleanStr, reqDate) Then
                        DateTime.TryParse(req.RequestDateTime, reqDate)
                    End If
                End If
            End If

            ' Fetch matching Attendance Record to get true In/Out Time
            Dim attDateStr = reqDate.ToString("yyyy-MM-dd")
            Dim attRec = Attendance.AttendanceData.FirstOrDefault(Function(a) a.EmployeeId = req.EmployeeId AndAlso a.AttendanceDate.ToString("yyyy-MM-dd") = attDateStr)

            Dim dtActualIn As DateTime
            Dim dtActualOut As DateTime
            Dim inTimeStr = "09:00 AM"
            Dim outTimeStr = "06:00 PM"

            If attRec IsNot Nothing Then
                If DateTime.TryParse(attRec.InTime, dtActualIn) Then inTimeStr = dtActualIn.ToString("hh:mm tt") Else inTimeStr = attRec.InTime
                If DateTime.TryParse(attRec.OutTime, dtActualOut) Then outTimeStr = dtActualOut.ToString("hh:mm tt") Else outTimeStr = attRec.OutTime
            End If

            Dim otHours As Double = 0
            If attRec IsNot Nothing Then
                otHours = CalculateOTHours(attRec, emp)
            End If

            ' If calculation returns 0 (threshold not met) but the request WAS approved, use the hours from the request
            If otHours <= 0 AndAlso otHoursFromDetails > 0 Then
                otHours = otHoursFromDetails
            End If

            If otHours <= 0 Then
                Continue For ' Skip if no hours detected in either actual punch or request details
            End If

            Dim hrRate As Decimal = 83.33D ' Default fallback
            If emp IsNot Nothing Then
                If emp.PerHour > 0 Then
                    hrRate = emp.PerHour
                ElseIf emp.BaseSalary > 0 Then
                    hrRate = (emp.BaseSalary / 30D) / 8D
                End If
            End If
            Dim totalMinutes As Integer = CInt(Math.Round(otHours * 60))
            Dim minRate As Decimal = Math.Round(hrRate / 60D, 2)
            Dim otPayAmt As Decimal = totalMinutes * minRate

            Dim entry As New OTLedgerEntry With {
                .RequestNo = req.RequestNo,
                .EmployeeId = req.EmployeeId,
                .EmployeeName = empName,
                .EmployeeRole = If(emp IsNot Nothing, emp.Designation, "Staff"),
                .WorkDate = reqDate.ToString("dd-MM-yyyy"),
                .InTime = inTimeStr,
                .OutTime = outTimeStr,
                .TotalHours = TimeHelper.FormatHours(otHours),
                .RawHours = otHours,
                .OTPay = "₹" & otPayAmt.ToString("N2"),
                .RequestedOn = FormatRequestedOn(req.RequestDateTime),
                .ApprovedBy = If(String.IsNullOrEmpty(req.ApprovedBy), "Management", req.ApprovedBy),
                .ApprovedByDesignation = "Management",
                .ApprovedAt = FormatRequestedOn(req.ApprovedAt),
                .PhotoPath = If(emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.PhotoPath), ResolveUrl("~/" & emp.PhotoPath), "")
            }
            entry.SetAvatar(empName)
            displayList.Add(entry)
        Next

        ' Filtering
        Dim selectedEmp = ddlFilterEmployees.SelectedValue
        If Not String.IsNullOrEmpty(selectedEmp) Then
            displayList = displayList.Where(Function(x) x.EmployeeName = selectedEmp).ToList()
        End If

        Dim startDate As DateTime = DateTime.MinValue
        Dim endDate As DateTime = DateTime.MaxValue
        If Not String.IsNullOrEmpty(txtFilterStartDate.Text) Then DateTime.TryParse(txtFilterStartDate.Text, startDate)
        If Not String.IsNullOrEmpty(txtFilterEndDate.Text) Then
            DateTime.TryParse(txtFilterEndDate.Text, endDate)
            endDate = endDate.Date.AddDays(1).AddTicks(-1)
        End If

        displayList = displayList.Where(Function(x)
                                            Dim d As DateTime
                                            If DateTime.TryParseExact(x.WorkDate, "dd-MM-yyyy", Nothing, Globalization.DateTimeStyles.None, d) Then
                                                Return d.Date >= startDate.Date AndAlso d.Date <= endDate.Date
                                            End If
                                            Return False
                                        End Function).ToList()

        displayList = displayList.OrderByDescending(Function(x)
                                                        Dim dt As DateTime
                                                        DateTime.TryParseExact(x.WorkDate, "dd-MM-yyyy", Nothing, Globalization.DateTimeStyles.None, dt)
                                                        Return dt
                                                    End Function).ThenByDescending(Function(x) x.RequestNo).ToList()

        rptOTEntries.DataSource = displayList
        rptOTEntries.DataBind()

        ' Metrics Calculation
        litTotalRecords.Text = displayList.Count.ToString()

        Dim totalHoursNum As Double = 0
        Dim totalPayNum As Decimal = 0

        For Each l In displayList
            totalHoursNum += l.RawHours

            Dim numericStr = New String(l.OTPay.Where(Function(c) Char.IsDigit(c) OrElse c = "."c).ToArray())
            Dim payVal As Decimal
            If Decimal.TryParse(numericStr, payVal) Then totalPayNum += payVal
        Next

        litTotalHours.Text = FormatTimeDuration(totalHoursNum)
        If displayList.Count > 0 Then
            litAvgHours.Text = FormatTimeDuration(totalHoursNum / displayList.Count)
        Else
            litAvgHours.Text = "0"
        End If
        litTotalPay.Text = "₹" & totalPayNum.ToString("N2")

        ' Date Calculation for Metrics
        Dim minDate = DateTime.Today
        Dim maxDate = DateTime.Today
        If Not String.IsNullOrEmpty(txtFilterStartDate.Text) Then DateTime.TryParse(txtFilterStartDate.Text, minDate)
        If Not String.IsNullOrEmpty(txtFilterEndDate.Text) Then DateTime.TryParse(txtFilterEndDate.Text, maxDate)

        Dim diffDays = (maxDate.Date - minDate.Date).Days + 1
        If diffDays < 0 Then diffDays = 0
        litDateRange.Text = diffDays.ToString() & " Days"
        If litDateRangeSub IsNot Nothing Then
            litDateRangeSub.Text = minDate.ToString("dd MMM") & " - " & maxDate.ToString("dd MMM yyyy")
        End If
    End Sub

    Private Function CalculateOTHours(rec As Global.AttendanceHRSoftware.AttendanceRecord, emp As Global.AttendanceHRSoftware.Employee) As Double
        If String.IsNullOrEmpty(rec.OutTime) OrElse rec.OutTime = "-" Then Return 0

        ' Skip OT if status is On Duty as per user requirement
        If rec.Status.Equals("onduty", StringComparison.OrdinalIgnoreCase) OrElse rec.Status.Equals("on duty", StringComparison.OrdinalIgnoreCase) Then
            Return 0
        End If

        Dim endH As Integer = 18
        Dim endM As Integer = 0

        If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.Shift) Then
            Dim shiftText = emp.Shift.ToUpper()
            Dim matches = System.Text.RegularExpressions.Regex.Matches(shiftText, "(\d{1,2}[:.]\d{2}\s*(?:AM|PM)?)")
            If matches.Count >= 2 Then
                Dim endTimeStr = matches(1).Value.Replace(".", ":")
                Dim dtEnd As DateTime
                If DateTime.TryParse(endTimeStr, dtEnd) Then
                    endH = dtEnd.Hour
                    endM = dtEnd.Minute
                End If
            Else
                If shiftText.Contains("10") AndAlso shiftText.Contains("7") Then
                    endH = 19
                    endM = 0
                ElseIf shiftText.Contains("9:30") OrElse shiftText.Contains("09:30") OrElse shiftText.Contains("6:30") Then
                    endH = 18
                    endM = 30
                End If
            End If
        End If

        Dim expectedOutTime As TimeSpan = New TimeSpan(endH, endM, 0)
        Dim dtActualOut As DateTime
        If DateTime.TryParse(rec.OutTime, dtActualOut) Then
            Dim outTimeOfDay = dtActualOut.TimeOfDay
            If outTimeOfDay < New TimeSpan(6, 0, 0) Then outTimeOfDay = outTimeOfDay.Add(New TimeSpan(24, 0, 0))
            Dim extraMinutes = (outTimeOfDay - expectedOutTime).TotalMinutes
            If extraMinutes >= 45 Then 
                ' Use full extra time if it meets the 45-min threshold ("thani 45 min" means threshold only)
                Return extraMinutes / 60.0
            End If
        End If
        Return 0
    End Function

    Private Function FormatTimeDuration(hrs As Double) As String
        If hrs <= 0 Then Return "0"
        Dim totalMinutes As Integer = CInt(Math.Round(hrs * 60))
        If totalMinutes < 60 Then
            Return totalMinutes.ToString() & " mins"
        Else
            Dim h As Integer = totalMinutes \ 60
            Dim m As Integer = totalMinutes Mod 60
            Return h.ToString() & "." & m.ToString("00") & " hrs"
        End If
    End Function

    Protected Function GetAvatarMarkup(photoPath As Object, employeeName As Object) As String
        Dim path As String = If(photoPath IsNot Nothing, photoPath.ToString(), "")
        Dim name As String = If(employeeName IsNot Nothing, employeeName.ToString(), "E")
        If Not String.IsNullOrEmpty(path) Then
            Return $"<img src='{path}' class='avatar-img' />"
        Else
            Dim initial As String = If(name.Length > 0, name.Substring(0, 1).ToUpper(), "E")
            Return initial
        End If
    End Function

    Protected Function FormatRequestedOn(reqOn As Object) As String
        If reqOn Is Nothing OrElse String.IsNullOrEmpty(reqOn.ToString()) OrElse reqOn.ToString() = "-" Then Return "-"
        Return TimeHelper.FormatDateTime12h(reqOn.ToString())
    End Function

    Protected Sub btnAddOtEntry_Click(sender As Object, e As EventArgs) Handles btnAddOtEntry.Click
    End Sub

    Protected Sub btnModalCancel_Click(sender As Object, e As EventArgs) Handles btnModalCancel.Click
    End Sub

    Protected Sub btnModalSave_Click(sender As Object, e As EventArgs) Handles btnModalSave.Click
        Dim employeeName As String = ddlModalEmployees.SelectedValue
        If String.IsNullOrEmpty(employeeName) Then Return

        Dim otDateStr As String = txtModalDate.Text
        Dim inTime As String = txtModalInTime.Text
        Dim outTime As String = txtModalOutTime.Text

        Dim otDate As DateTime
        If Not DateTime.TryParse(otDateStr, otDate) Then otDate = DateTime.Today

        Dim empId As String = "EMP001"
        Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em.Name.Equals(employeeName, StringComparison.OrdinalIgnoreCase))
        If emp IsNot Nothing Then empId = emp.Id

        Dim approvedByName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "HRFDYL")
        Dim approvedByDesignation As String = If(Session("Designation") IsNot Nothing, Session("Designation").ToString(), "HRFDYL")
        Dim approvedAt As String = DateTime.Now.ToString("dd-MM-yyyy HH:mm")

        Dim newRecord As New AttendanceRecord With {
            .EmployeeId = empId,
            .AttendanceDate = otDate,
            .Status = "Present",
            .InTime = inTime,
            .OutTime = outTime,
            .RequestNo = "MANUAL",
            .RequestedOn = DateTime.Now.ToString("dd-MM-yyyy HH:mm"),
            .ApprovedBy = approvedByName,
            .ApprovedByDesignation = approvedByDesignation,
            .ApprovedAt = approvedAt
        }

        Attendance.AttendanceData.Add(newRecord)
        Attendance.SaveDataToFile()
        BindRepeater()

        ddlModalEmployees.SelectedIndex = 0
        txtModalDate.Text = String.Empty
        txtModalInTime.Text = String.Empty
        txtModalOutTime.Text = String.Empty

        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeModal();", True)
    End Sub

    Protected Sub BtnViewRow_Click(sender As Object, e As EventArgs)
        Dim btn As Button = CType(sender, Button)
        Dim args As String() = btn.CommandArgument.Split(";"c)
        If args.Length = 3 Then
            Dim empId As String = args(0)
            Dim workDateStr As String = args(1)
            Dim reqNo As String = args(2)

            empAttendance.InitializeData()
            Attendance.LoadDataFromFile()

            Dim emps = Attendance.Employees
            Dim emp = emps.FirstOrDefault(Function(em) em.Id = empId)
            Dim empName = If(emp IsNot Nothing, emp.Name, empId)
            Dim initials = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.Initials), empName.Substring(0, 1).ToUpper(), emp.Initials), "E")

            Dim otHours As Double = 0
            Dim inTimeStr As String = "09:00 AM"
            Dim outTimeStr As String = "06:00 PM"
            Dim requestedOn As String = "-"
            Dim approvedBy As String = "Management"
            Dim reason As String = "Approved by Admin / Auto Calculated based on shift timing"

            Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo)
            If req IsNot Nothing Then
                Dim reqDate As DateTime = DateTime.MinValue
                Dim otHoursFromDetails As Double = 0
                Dim formats() As String = {"dd-MM-yyyy hh:mm tt", "yyyy-MM-dd HH:mm", "dd/MM/yyyy", "yyyy-MM-dd", "dd-MM-yyyy", "d/M/yyyy", "M/d/yyyy"}

                If Not String.IsNullOrEmpty(req.Details) AndAlso req.Details.Contains("OT Date: ") Then
                    Try
                        Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                        For Each part In parts
                            If part.StartsWith("OT Date: ") Then
                                Dim dateString As String = part.Replace("OT Date: ", "").Trim()
                                DateTime.TryParseExact(dateString, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, reqDate)
                                If reqDate = DateTime.MinValue Then DateTime.TryParse(dateString, reqDate)
                            End If
                            If part.StartsWith("Total Hours: ") Then Double.TryParse(part.Replace("Total Hours: ", "").Trim(), otHoursFromDetails)
                        Next
                    Catch
                    End Try
                End If

                If reqDate = DateTime.MinValue Then
                    Dim cleanStr = If(req.RequestDateTime IsNot Nothing, req.RequestDateTime.Replace(" PM", "").Replace(" AM", "").Replace(" pm", "").Replace(" am", "").Trim(), "")
                    If Not DateTime.TryParseExact(cleanStr, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, reqDate) Then
                        If Not DateTime.TryParse(cleanStr, reqDate) Then
                            DateTime.TryParse(req.RequestDateTime, reqDate)
                        End If
                    End If
                End If

                Dim attDate = reqDate
                Dim attRec = Attendance.AttendanceData.FirstOrDefault(Function(a) a.EmployeeId = req.EmployeeId AndAlso a.AttendanceDate.Date = attDate.Date)

                Dim dtActualIn As DateTime
                Dim dtActualOut As DateTime
                If attRec IsNot Nothing Then
                    If DateTime.TryParse(attRec.InTime, dtActualIn) Then inTimeStr = dtActualIn.ToString("hh:mm tt") Else inTimeStr = attRec.InTime
                    If DateTime.TryParse(attRec.OutTime, dtActualOut) Then outTimeStr = dtActualOut.ToString("hh:mm tt") Else outTimeStr = attRec.OutTime
                    otHours = CalculateOTHours(attRec, emp)
                End If

                If otHours <= 0 AndAlso otHoursFromDetails > 0 Then
                    otHours = otHoursFromDetails
                End If

                requestedOn = FormatRequestedOn(req.RequestDateTime)
                approvedBy = If(String.IsNullOrEmpty(req.ApprovedBy), "Management", req.ApprovedBy)
                reason = If(Not String.IsNullOrEmpty(req.Details), req.Details, "Approved by Admin / Auto Calculated based on shift timing")
            Else
                Dim dtWork As DateTime
                DateTime.TryParseExact(workDateStr, "dd-MM-yyyy", Nothing, Globalization.DateTimeStyles.None, dtWork)

                Dim record = Attendance.AttendanceData.FirstOrDefault(Function(a) a.EmployeeId = empId AndAlso a.AttendanceDate.Date = dtWork.Date)
                If record IsNot Nothing Then
                    Dim dtActualIn As DateTime
                    Dim dtActualOut As DateTime
                    If DateTime.TryParse(record.InTime, dtActualIn) Then inTimeStr = dtActualIn.ToString("hh:mm tt") Else inTimeStr = record.InTime
                    If DateTime.TryParse(record.OutTime, dtActualOut) Then outTimeStr = dtActualOut.ToString("hh:mm tt") Else outTimeStr = record.OutTime

                    otHours = CalculateOTHours(record, emp)
                    requestedOn = FormatRequestedOn(record.RequestedOn)
                    approvedBy = If(String.IsNullOrEmpty(record.ApprovedBy), "Management", record.ApprovedBy)
                    reason = "Direct Overtime entry added by administrator"
                End If
            End If

            Dim hrRate As Decimal = 83.33D
            If emp IsNot Nothing Then
                If emp.PerHour > 0 Then
                    hrRate = emp.PerHour
                ElseIf emp.BaseSalary > 0 Then
                    hrRate = (emp.BaseSalary / 30D) / 8D
                End If
            End If
            Dim totalMinutes As Integer = CInt(Math.Round(otHours * 60))
            Dim minRate As Decimal = Math.Round(hrRate / 60D, 2)
            Dim otPayAmt As Decimal = totalMinutes * minRate

            litModalAvatar.Text = initials
            lblModalEmpName.Text = empName
            lblModalEmpId.Text = empId
            lblModalReqNo.Text = reqNo
            lblModalDate.Text = workDateStr
            lblModalInTime.Text = inTimeStr
            lblModalOutTime.Text = outTimeStr
            lblModalTotalHours.Text = TimeHelper.FormatHours(otHours)
            lblModalOtPay.Text = "₹" & otPayAmt.ToString("N2")
            lblModalRequestedOn.Text = requestedOn
            lblModalApprovedBy.Text = approvedBy
            lblModalReason.Text = reason

            viewModalOverlay.Style("display") = "flex"
        End If
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindRepeater()
    End Sub
End Class




