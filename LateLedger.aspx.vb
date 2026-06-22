Imports System
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Linq
Imports System.Collections.Generic

Partial Public Class LateLedger
    Inherits System.Web.UI.Page

    ' Helper class for Late Comers data
    Public Class LateLedgerRecord
        Public Property RequestNo As String
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property Role As String
        Public Property Initials As String
        Public Property AvatarCssClass As String
        Public Property DateStr As String
        Public Property ActualInTime As String
        Public Property ActualOutTime As String
        Public Property LateMins As Integer
        Public Property Deduction As Decimal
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
            AvatarBgColor = String.Format("hsl({0}, 90%, 95%)", hue)
            AvatarTextColor = String.Format("hsl({0}, 70%, 40%)", hue)
            AvatarBorderColor = String.Format("hsl({0}, 80%, 90%)", hue)
        End Sub
    End Class

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        Attendance.InitializeData()
        If Not IsPostBack Then
            Dim now As DateTime = DateTime.Now
            Dim firstDay As New DateTime(now.Year, now.Month, 1)
            Dim lastDay As New DateTime(now.Year, now.Month, DateTime.DaysInMonth(now.Year, now.Month))

            ddlEmployees.DataSource = Attendance.Employees
            ddlEmployees.DataTextField = "Name"
            ddlEmployees.DataValueField = "Name"
            ddlEmployees.DataBind()
            ddlEmployees.Items.Insert(0, New ListItem("All Employees", ""))

            txtStartDate.Text = firstDay.ToString("yyyy-MM-dd")
            txtEndDate.Text = lastDay.ToString("yyyy-MM-dd")

            BindLateLedger()
        End If
    End Sub

    Private Sub BindLateLedger()
        ' Always start with fresh data from file
        empAttendance.InitializeData()
        Dim emps = Attendance.Employees

        Dim approvedLate = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "Late Arrival" AndAlso r.Status = "Approved").ToList()
        Dim allLates As New List(Of LateLedgerRecord)

        For Each rec In Attendance.AttendanceData
            If String.IsNullOrEmpty(rec.InTime) OrElse rec.InTime = "-" Then Continue For

            Dim emp = emps.FirstOrDefault(Function(e) e.Id = rec.EmployeeId)
            If emp Is Nothing Then Continue For

            If TimeHelper.IsLateWithShift(rec.InTime, If(emp IsNot Nothing, emp.Shift, ""), rec.AttendanceDate, rec.PermissionHours) Then
                ' Check if there is already an Approved request for this exact day
                Dim dtStr1 = rec.AttendanceDate.ToString("yyyy-MM-dd")
                Dim dtStr2 = rec.AttendanceDate.ToString("dd/MM/yyyy")
                
                Dim matchingReq = approvedLate.FirstOrDefault(Function(r) r.EmployeeId = emp.Id AndAlso (r.Details.Contains("Late Date: " & dtStr1) OrElse r.Details.Contains("Late Date: " & dtStr2)))

                If matchingReq IsNot Nothing Then
                    allLates.Add(BuildRecordFromRequest(matchingReq, emp, rec))
                    approvedLate.Remove(matchingReq)
                End If
            End If
        Next

        ' Add remaining requests
        For Each req In approvedLate
            Dim emp = emps.FirstOrDefault(Function(e) e.Id = req.EmployeeId)
            allLates.Add(BuildRecordFromRequest(req, emp, Nothing))
        Next

        ' Filter by employee if selected
        If ddlEmployees.SelectedIndex > 0 Then
            Dim selectedEmp = ddlEmployees.SelectedValue.ToLower()
            allLates = allLates.Where(Function(r) r IsNot Nothing AndAlso r.EmployeeName.ToLower() = selectedEmp).ToList()
        End If

        ' Filter by dates if selected
        Dim formats() As String = {"dd/MM/yyyy", "yyyy-MM-dd", "dd-MM-yyyy"}
        If Not String.IsNullOrEmpty(txtStartDate.Text) Then
            Dim sDate As DateTime
            If DateTime.TryParse(txtStartDate.Text, sDate) Then
                allLates = allLates.Where(Function(r)
Dim rDate As DateTime
                                              If DateTime.TryParseExact(r.DateStr, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, rDate) OrElse DateTime.TryParse(r.DateStr, rDate) Then
                                                  Return rDate.Date >= sDate.Date
                                              End If
                                              Return False
                                          End Function).ToList()
            End If
        End If

        If Not String.IsNullOrEmpty(txtEndDate.Text) Then
            Dim eDate As DateTime
            If DateTime.TryParse(txtEndDate.Text, eDate) Then
                allLates = allLates.Where(Function(r)
Dim rDate As DateTime
                                              If DateTime.TryParseExact(r.DateStr, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, rDate) OrElse DateTime.TryParse(r.DateStr, rDate) Then
                                                  Return rDate.Date <= eDate.Date
                                              End If
                                              Return False
                                          End Function).ToList()
            End If
        End If

        Dim displayList = allLates.OrderByDescending(Function(x) x.DateStr).ThenByDescending(Function(x) x.RequestNo).ToList()

        rptLateLedger.DataSource = displayList
        rptLateLedger.DataBind()

        ' Metrics Calculation
        litTotalRecords.Text = displayList.Count.ToString()
        litTotalDeductions.Text = "&#8377;" & displayList.Sum(Function(x) x.Deduction).ToString("N2")
        
        Dim actualLatesForAvg = displayList.Where(Function(x) x.LateMins > 0).ToList()
        If actualLatesForAvg.Count > 0 Then
            litAvgLate.Text = Math.Round(actualLatesForAvg.Average(Function(x) x.LateMins), 0).ToString() & " mins"
        Else
            litAvgLate.Text = "0 mins"
        End If
        
        litApprovedCount.Text = displayList.Where(Function(x) x.ApprovedBy <> "System Detected" AndAlso x.ApprovedBy <> "-").Count().ToString()
        
        ' Exact Date Calculation
        Dim minDate = DateTime.Today
        Dim maxDate = DateTime.Today
        
        If Not String.IsNullOrEmpty(txtStartDate.Text) Then DateTime.TryParse(txtStartDate.Text, minDate)
        If Not String.IsNullOrEmpty(txtEndDate.Text) Then DateTime.TryParse(txtEndDate.Text, maxDate)
        
        Dim diffDays = (maxDate.Date - minDate.Date).Days + 1
        litDateRange.Text = diffDays.ToString() & " Days"
        If litDateRangeSub IsNot Nothing Then
            litDateRangeSub.Text = minDate.ToString("dd MMM") & " - " & maxDate.ToString("dd MMM yyyy")
        End If
    End Sub

    Private Function BuildRecordFromRequest(req As EmpRequest, emp As Global.AttendanceHRSoftware.Employee, rec As Global.AttendanceHRSoftware.AttendanceRecord) As LateLedgerRecord
        Dim lRec As New LateLedgerRecord()
        lRec.RequestNo = req.RequestNo
        lRec.EmployeeId = req.EmployeeId
        lRec.EmployeeName = req.EmployeeName
        lRec.RequestedOn = req.RequestDateTime
        lRec.ApprovedBy = req.ApprovedBy
        lRec.ApprovedAt = req.ApprovedAt
        lRec.ApprovedByDesignation = "Management"
        lRec.SetAvatar(req.EmployeeName)
        
        Dim shiftH As Integer = 9
        Dim shiftM As Integer = 30

        If emp IsNot Nothing Then
            lRec.Role = emp.Designation
            lRec.PhotoPath = If(Not String.IsNullOrEmpty(emp.PhotoPath), ResolveUrl("~/" & emp.PhotoPath), "")
            Dim shiftText = emp.Shift.ToLower()
            If shiftText.Contains("10") AndAlso shiftText.Contains("7") Then
                shiftH = 10 : shiftM = 0
            End If
        Else
            lRec.Role = "Staff"
            lRec.PhotoPath = ""
        End If
        
        lRec.DateStr = "-"
        lRec.ActualInTime = If(rec IsNot Nothing AndAlso Not String.IsNullOrEmpty(rec.InTime), rec.InTime, "-")
        lRec.ActualOutTime = If(rec IsNot Nothing AndAlso Not String.IsNullOrEmpty(rec.OutTime), rec.OutTime, "-")
        lRec.LateMins = 0
        lRec.Deduction = 0

        If Not String.IsNullOrEmpty(req.Details) Then
            Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
            For Each part In parts
                If part.StartsWith("Late Date: ") Then lRec.DateStr = part.Replace("Late Date: ", "").Trim()
                If part.StartsWith("Arrival Time: ") AndAlso lRec.ActualInTime = "-" Then lRec.ActualInTime = part.Replace("Arrival Time: ", "").Trim()
            Next
            CalculateLateMins(lRec, shiftH, shiftM, emp, If(rec IsNot Nothing, rec.PermissionHours, ""))
        End If
        
        Return lRec
    End Function

    Private Function BuildRecordFromAttendance(rec As Global.AttendanceHRSoftware.AttendanceRecord, emp As Global.AttendanceHRSoftware.Employee, lateH As Integer, lateM As Integer) As LateLedgerRecord
        Dim lRec As New LateLedgerRecord()
        lRec.RequestNo = "AUTO-LOG"
        lRec.EmployeeId = rec.EmployeeId
        lRec.EmployeeName = emp.Name
        lRec.RequestedOn = rec.AttendanceDate.ToString("yyyy-MM-dd")
        lRec.ApprovedBy = "System Detected"
        lRec.ApprovedAt = "-"
        lRec.ApprovedByDesignation = "Auto"
        lRec.SetAvatar(emp.Name)
        
        Dim shiftH As Integer = 9
        Dim shiftM As Integer = 30
        lRec.Role = emp.Designation
        lRec.PhotoPath = If(Not String.IsNullOrEmpty(emp.PhotoPath), ResolveUrl("~/" & emp.PhotoPath), "")
        Dim shiftText = emp.Shift.ToLower()
        If shiftText.Contains("10") AndAlso shiftText.Contains("7") Then
            shiftH = 10 : shiftM = 0
        End If
        
        lRec.DateStr = rec.AttendanceDate.ToString("yyyy-MM-dd")
        lRec.ActualInTime = rec.InTime
        lRec.ActualOutTime = If(String.IsNullOrEmpty(rec.OutTime), "-", rec.OutTime)
        lRec.LateMins = 0
        lRec.Deduction = 0

        CalculateLateMins(lRec, shiftH, shiftM, emp, rec.PermissionHours)
        Return lRec
    End Function

    Private Function GetLateCutoff(actualTime As DateTime, shiftH As Integer, shiftM As Integer, emp As Global.AttendanceHRSoftware.Employee, Optional permHours As String = "") As DateTime
        If actualTime.DayOfWeek = DayOfWeek.Sunday Then
            Return New DateTime(actualTime.Year, actualTime.Month, actualTime.Day, 10, 12, 0)
        End If

        Dim shiftStart As New TimeSpan(shiftH, shiftM, 0)

        If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.Shift) Then
            Dim shiftText = emp.Shift
            Dim match = System.Text.RegularExpressions.Regex.Match(shiftText, "(\d{1,2}[:.]\d{2}\s*(?:AM|PM|am|pm)?)")
            If match.Success Then
                Dim parsedStart As DateTime
                Dim timeText = match.Groups(1).Value.Replace(".", ":")
                If DateTime.TryParse(timeText, parsedStart) Then
                    shiftStart = parsedStart.TimeOfDay
                End If
            Else
                Dim sLower = shiftText.ToLower()
                If sLower.Contains("10") AndAlso sLower.Contains("7") Then
                    shiftStart = New TimeSpan(10, 0, 0)
                ElseIf sLower.Contains("9:00") OrElse sLower.Contains("09:00") Then
                    shiftStart = New TimeSpan(9, 0, 0)
                ElseIf sLower.Contains("9:30") OrElse sLower.Contains("09:30") Then
                    shiftStart = New TimeSpan(9, 30, 0)
                End If
            End If
        End If

        Dim cutoff = shiftStart.Add(New TimeSpan(0, 10, 0))

        If Not String.IsNullOrEmpty(permHours) Then
            Try
                Dim separator As String = If(permHours.Contains("-"), "-", " to ")
                If permHours.Contains(separator) Then
                    Dim parts = permHours.Split(New String() {separator}, StringSplitOptions.None)
                    Dim endTime As DateTime
                    If parts.Length > 1 AndAlso DateTime.TryParse(parts(1).Trim(), endTime) AndAlso endTime.Hour < 13 Then
                        cutoff = endTime.TimeOfDay.Add(New TimeSpan(0, 2, 0))
                    End If
                End If
            Catch
            End Try
        End If

        Return New DateTime(actualTime.Year, actualTime.Month, actualTime.Day, cutoff.Hours, cutoff.Minutes, cutoff.Seconds)
    End Function

    Private Sub CalculateLateMins(lRec As LateLedgerRecord, shiftH As Integer, shiftM As Integer, emp As Global.AttendanceHRSoftware.Employee, Optional permHours As String = "")
        If Not String.IsNullOrEmpty(lRec.ActualInTime) AndAlso lRec.ActualInTime <> "-" Then
            Try
                Dim actualTime As DateTime
                If DateTime.TryParse(lRec.ActualInTime, actualTime) Then
                    Dim lateDate As DateTime
                    Dim dateFormats() As String = {"yyyy-MM-dd", "dd/MM/yyyy", "dd-MM-yyyy"}
                    If DateTime.TryParseExact(lRec.DateStr, dateFormats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, lateDate) OrElse DateTime.TryParse(lRec.DateStr, lateDate) Then
                        actualTime = lateDate.Date.Add(actualTime.TimeOfDay)
                    End If

                    Dim lateCutoff = GetLateCutoff(actualTime, shiftH, shiftM, emp, permHours)

                    If actualTime > lateCutoff Then
                        lRec.LateMins = CInt((actualTime - lateCutoff).TotalMinutes)
                        
                        Dim minRate As Decimal = 100D / 60D
                        If emp IsNot Nothing AndAlso emp.BaseSalary > 0 Then
                            ' Salary / 30 days / 8 hrs / 60 mins
                            Dim perDay As Decimal = emp.BaseSalary / 30D
                            Dim perHour As Decimal = perDay / 8D
                            minRate = perHour / 60D
                        ElseIf emp IsNot Nothing AndAlso emp.PerHour > 0 Then
                            minRate = emp.PerHour / 60D
                        End If
                        
                        lRec.Deduction = Math.Round(CDec(Math.Max(0, lRec.LateMins) * minRate), 2)
                    End If
                End If
            Catch
            End Try
        End If
    End Sub

    Protected Function FormatRequestedOn(reqOn As Object) As String
        If reqOn Is Nothing OrElse String.IsNullOrEmpty(reqOn.ToString()) OrElse reqOn.ToString() = "-" Then Return "-"
        Return TimeHelper.FormatDateTime12h(reqOn.ToString())
    End Function

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindLateLedger()
    End Sub
    Protected Function GetAvatarMarkup(photoPath As Object, empName As Object) As String
        Dim pPath As String = If(photoPath IsNot Nothing, photoPath.ToString(), "")
        Dim eName As String = If(empName IsNot Nothing, empName.ToString(), "")

        If Not String.IsNullOrEmpty(pPath) Then
            Return String.Format("<img src='{0}' class='avatar-img' style='width:100%;height:100%;object-fit:cover;' />", pPath)
        Else
            Dim initial As String = If(eName.Length > 0, eName.Substring(0, 1).ToUpper(), "E")
            Return String.Format("<div style='width:100%;height:100%;display:flex;align-items:center;justify-content:center;background:#f1f5f9;color:#475569;font-weight:bold;font-size:1.1rem;'>{0}</div>", initial)
        End If
    End Function

    Protected Sub BtnViewRow_Click(sender As Object, e As EventArgs)
        Dim btn As Button = CType(sender, Button)
        Dim args As String() = btn.CommandArgument.Split(";"c)
        If args.Length = 2 Then
            Dim empId As String = args(0)
            Dim dateStr As String = args(1)

            empAttendance.InitializeData()
            Attendance.InitializeData()
            Dim emps = Attendance.Employees

            Dim emp = emps.FirstOrDefault(Function(em) em.Id.Equals(empId, StringComparison.OrdinalIgnoreCase))
            Dim recordDate As DateTime
            Dim formats() As String = {"dd/MM/yyyy", "yyyy-MM-dd", "dd-MM-yyyy"}
            Dim rec As Global.AttendanceHRSoftware.AttendanceRecord = Nothing
            
            If DateTime.TryParseExact(dateStr, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, recordDate) OrElse DateTime.TryParse(dateStr, recordDate) Then
                rec = Attendance.AttendanceData.FirstOrDefault(Function(r) r.EmployeeId.Equals(empId, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = recordDate.Date)
            End If

            Dim approvedLate = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "Late Arrival" AndAlso r.Status = "Approved" AndAlso r.EmployeeId.Equals(empId, StringComparison.OrdinalIgnoreCase)).ToList()
            Dim matchingReq As EmpRequest = Nothing
            If rec IsNot Nothing Then
                Dim dtStr1 = rec.AttendanceDate.ToString("yyyy-MM-dd")
                Dim dtStr2 = rec.AttendanceDate.ToString("dd/MM/yyyy")
                matchingReq = approvedLate.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.Details.Contains("Late Date: " & dtStr1) OrElse r.Details.Contains("Late Date: " & dtStr2))
            End If

            Dim lRec As LateLedgerRecord = Nothing
            If matchingReq IsNot Nothing Then
                lRec = BuildRecordFromRequest(matchingReq, emp, rec)
            ElseIf rec IsNot Nothing AndAlso emp IsNot Nothing Then
                lRec = BuildRecordFromAttendance(rec, emp, 9, 30)
            End If

            If lRec IsNot Nothing Then
                lblModalEmpName.Text = lRec.EmployeeName
                lblModalEmpRole.Text = lRec.Role
                lblModalReqNo.Text = lRec.RequestNo
                lblModalLateDate.Text = lRec.DateStr
                lblModalInTime.Text = lRec.ActualInTime
                lblModalOutTime.Text = lRec.ActualOutTime
                lblModalTotalLate.Text = lRec.LateMins & " mins"
                lblModalDeduction.Text = "₹" & lRec.Deduction.ToString("N2")
                lblModalRequestedOn.Text = FormatRequestedOn(lRec.RequestedOn)
                lblModalApprovedBy.Text = lRec.ApprovedBy
                lblModalApprovedDesignation.Text = lRec.ApprovedByDesignation
                lblModalApprovedAt.Text = FormatRequestedOn(lRec.ApprovedAt)
                
                litModalAvatar.Text = GetAvatarMarkup(lRec.PhotoPath, lRec.EmployeeName)
                
                If lRec.ApprovedBy <> "-" AndAlso Not String.IsNullOrEmpty(lRec.ApprovedBy) Then
                    lblModalApproverInitials.Text = Left(lRec.ApprovedBy, 1).ToUpper()
                Else
                    lblModalApproverInitials.Text = "-"
                End If

                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenViewModalScript", "openViewModal();", True)
            End If
        End If
    End Sub
End Class


