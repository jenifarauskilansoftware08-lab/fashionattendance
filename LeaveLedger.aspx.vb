Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Collections.Generic
Imports System.Linq
    Partial Public Class LeaveLedger
        Inherits System.Web.UI.Page

    ' Protected WithEvents declarations for server controls
    'Protected WithEvents ddlFilterEmployee As DropDownList
    'Protected WithEvents txtFilterFromDate As TextBox
    'Protected WithEvents txtFilterToDate As TextBox
    'Protected WithEvents btnAddLeaveEntry As LinkButton
    'Protected WithEvents rptLeaveEntries As Repeater
    'Protected WithEvents modalOverlay As Panel
    'Protected WithEvents ddlEmployee As DropDownList
    'Protected WithEvents ddlLeaveType As DropDownList
    'Protected WithEvents txtFromDate As TextBox
    'Protected WithEvents txtToDate As TextBox
    'Protected WithEvents txtReason As TextBox
    Protected WithEvents litTableTotalCL As Literal
    Protected WithEvents viewModalOverlay As Panel
    Protected WithEvents txtViewEmployee As TextBox
    Protected WithEvents txtViewLeaveType As TextBox
    Protected WithEvents txtViewFromDate As TextBox
    Protected WithEvents txtViewToDate As TextBox
    Protected WithEvents txtViewReason As TextBox
    Protected WithEvents litViewTotalDays As Literal
    Protected WithEvents litViewCL As Literal
    'Protected WithEvents btnSaveEntry As Button

    ' Helper class for Leave Entry data
    Public Class LeaveLedgerRecord
        Public Property RequestNo As String
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property EmployeeRole As String
        Public Property Initials As String
        Public Property FromDate As Date
        Public Property ToDate As Date
        Public Property Reason As String
        Public Property Details As String
        Public Property RequestedOn As String
        Public Property ApprovedBy As String
        Public Property ApprovedByDesignation As String
        Public Property ApprovedAt As String
        Public Property AvatarBgColor As String
        Public Property AvatarTextColor As String
        Public Property AvatarBorderColor As String
        Public Property PhotoPath As String
        Public Property IsDeduction As Boolean
        Public Property LossOfPayDisplay As String = "-"
        Public Property RawLossOfPay As Decimal = 0
        Public Property CLDisplay As String = ""
        Public Property RawCLDays As Integer = 0

        Public ReadOnly Property DateRange As String
            Get
                If ToDate = Date.MinValue OrElse FromDate.Date = ToDate.Date Then
                    Return FromDate.ToString("dd-MM-yyyy")
                Else
                    Return $"{FromDate.ToString("dd-MM-yyyy")} to {ToDate.ToString("dd-MM-yyyy")}"
                End If
            End Get
        End Property

        Public ReadOnly Property DaysCount As String
            Get
                If ToDate = Date.MinValue OrElse FromDate.Date = ToDate.Date Then
                    Return "1 Day"
                Else
                    Dim days As Integer = 0
                    Dim tempDate As DateTime = FromDate.Date
                    While tempDate <= ToDate.Date
                        If tempDate.DayOfWeek <> DayOfWeek.Sunday Then
                            days += 1
                        End If
                        tempDate = tempDate.AddDays(1)
                    End While
                    Return $"{days} Days"
                End If
            End Get
        End Property

        Public Sub New()
        End Sub

        ' Constructor with avatar generation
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

    Protected ReadOnly Property LeaveEntriesList As List(Of LeaveLedgerRecord)
        Get
            If Session("LeaveEntries") Is Nothing Then
                Session("LeaveEntries") = New List(Of LeaveLedgerRecord)()
            End If
            Return DirectCast(Session("LeaveEntries"), List(Of LeaveLedgerRecord))
        End Get
    End Property

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        Attendance.InitializeData()
        If Not IsPostBack Then
            Dim now As DateTime = DateTime.Now
            Dim firstDay As New DateTime(now.Year, now.Month, 1)
            Dim lastDay As New DateTime(now.Year, now.Month, DateTime.DaysInMonth(now.Year, now.Month))

            ddlFilterEmployee.DataSource = Attendance.Employees
            ddlFilterEmployee.DataTextField = "Name"
            ddlFilterEmployee.DataValueField = "Name"
            ddlFilterEmployee.DataBind()
            ddlFilterEmployee.Items.Insert(0, New ListItem("All Employees", ""))

            ddlEmployee.DataSource = Attendance.Employees
            ddlEmployee.DataTextField = "Name"
            ddlEmployee.DataValueField = "Name"
            ddlEmployee.DataBind()
            ddlEmployee.Items.Insert(0, New ListItem("Select Employee", ""))

            txtFilterFromDate.Text = firstDay.ToString("yyyy-MM-dd")
            txtFilterToDate.Text = lastDay.ToString("yyyy-MM-dd")

            BindLeaveRepeater()
        End If
    End Sub

    Private Sub BindLeaveRepeater()
        Dim leaveEntries = New List(Of LeaveLedgerRecord)()

        Dim selectedEmp = ddlFilterEmployee.SelectedValue
        Dim startDate As DateTime = DateTime.MinValue
        Dim endDate As DateTime = DateTime.MaxValue

        If Not String.IsNullOrEmpty(txtFilterFromDate.Text) Then
            DateTime.TryParse(txtFilterFromDate.Text, startDate)
        End If
        If Not String.IsNullOrEmpty(txtFilterToDate.Text) Then
            DateTime.TryParse(txtFilterToDate.Text, endDate)
            endDate = endDate.Date.AddDays(1).AddTicks(-1)
        End If

        If Attendance.AttendanceData IsNot Nothing Then
            ' Group by RequestNo OR Date Range to show as single entry in Ledger
            ' For leaves, multiple attendance records might exist for one request (multiple days)
            ' We should group by RequestNo if it exists, otherwise by Employee/Reason/Dates

            Dim query = Attendance.AttendanceData.Where(Function(a) a.Status.ToLower() = "leave")

            ' Apply Employee Filter
            If Not String.IsNullOrEmpty(selectedEmp) Then
                Dim empObj = Attendance.Employees.FirstOrDefault(Function(em) em.Name.Equals(selectedEmp, StringComparison.OrdinalIgnoreCase))
                If empObj IsNot Nothing Then
                    query = query.Where(Function(a) a.EmployeeId.Equals(empObj.Id, StringComparison.OrdinalIgnoreCase))
                End If
            End If

            ' Apply Date Filters
            query = query.Where(Function(a) a.AttendanceDate >= startDate AndAlso a.AttendanceDate <= endDate)

            ' Grouping logic to avoid showing same leave multiple times
            Dim grouped = query.GroupBy(Function(a) If(Not String.IsNullOrEmpty(a.RequestNo), a.RequestNo, a.EmployeeId & a.LeaveFromDate.ToString() & a.LeaveToDate.ToString()))

            For Each group In grouped
                Dim record = group.First()
                Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em.Id.Equals(record.EmployeeId, StringComparison.OrdinalIgnoreCase))
                Dim empName = If(emp IsNot Nothing, emp.Name, record.EmployeeId)
                Dim empRole = If(emp IsNot Nothing, emp.Role, "Employee")

                Dim fD = If(record.LeaveFromDate.HasValue, record.LeaveFromDate.Value, record.AttendanceDate)
                Dim tD = If(record.LeaveToDate.HasValue, record.LeaveToDate.Value, record.AttendanceDate)
                
                Dim rawDays As Integer = 0
                Dim currDate As DateTime = fD.Date
                While currDate <= tD.Date
                    If currDate.DayOfWeek <> DayOfWeek.Sunday Then
                        rawDays += 1
                    End If
                    currDate = currDate.AddDays(1)
                End While

                Dim perDay As Decimal = 666.67D
                If emp IsNot Nothing AndAlso emp.BaseSalary > 0 Then
                    perDay = emp.BaseSalary / 30D
                ElseIf emp IsNot Nothing AndAlso emp.PerDay > 0 Then
                    perDay = emp.PerDay
                End If
                ' CL Logic: 1 day per month if > 6 months seniority
                Dim clDaysThisEntry As Integer = 0
                Dim doj As DateTime
                Dim dateFormats As String() = {"dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy"}
                If emp IsNot Nothing AndAlso (DateTime.TryParseExact(emp.JoinedDate, dateFormats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, doj) OrElse DateTime.TryParse(emp.JoinedDate, doj)) Then
                    Dim targetMonthDate As New DateTime(fD.Year, fD.Month, 1)
                    Dim totalMonths = ((targetMonthDate.Year - doj.Year) * 12) + targetMonthDate.Month - doj.Month
                    Dim probationCutoff = If(emp.ProbationMonths > 0, emp.ProbationMonths, 6)
                    If totalMonths >= probationCutoff Then
                        ' Check how many CLs used this month already in this list
                        Dim usedThisMonth = leaveEntries.Where(Function(le) le.EmployeeId = record.EmployeeId AndAlso le.FromDate.Month = fD.Month AndAlso le.FromDate.Year = fD.Year).Sum(Function(le) le.RawCLDays)
                        If usedThisMonth < 1 Then
                            clDaysThisEntry = Math.Min(rawDays, 1) ' Max 1 CL per month
                        End If
                    End If
                End If

                Dim lopDays = rawDays - clDaysThisEntry
                Dim totalDeduction As Decimal = CDec(lopDays * perDay)
                Dim lopDisplay As String = "₹" & totalDeduction.ToString("N2")

                Dim entry As New LeaveLedgerRecord() With {
                        .RequestNo = If(String.IsNullOrEmpty(record.RequestNo), "-", record.RequestNo),
                        .EmployeeId = record.EmployeeId,
                        .EmployeeName = empName,
                        .EmployeeRole = empRole,
                        .FromDate = fD,
                        .ToDate = tD,
                        .Reason = record.LeaveReason,
                        .Details = "Leave Request",
                        .RequestedOn = If(String.IsNullOrEmpty(record.RequestedOn) OrElse record.RequestedOn = "-", fD.ToString("dd-MM-yyyy"), FormatRequestedOn(record.RequestedOn)),
                        .ApprovedBy = If(String.IsNullOrEmpty(record.ApprovedBy), "-", record.ApprovedBy),
                        .ApprovedByDesignation = If(String.IsNullOrEmpty(record.ApprovedByDesignation), "", record.ApprovedByDesignation),
                        .ApprovedAt = FormatRequestedOn(record.ApprovedAt),
                        .PhotoPath = If(emp IsNot Nothing, ResolveUrl("~/" & emp.PhotoPath), ""),
                        .IsDeduction = record.LeaveIsDeduction,
                        .LossOfPayDisplay = lopDisplay,
                        .RawLossOfPay = totalDeduction,
                        .RawCLDays = clDaysThisEntry,
                        .CLDisplay = If(clDaysThisEntry > 0, clDaysThisEntry & " Day", "")
                    }
                entry.SetAvatar(empName)
                leaveEntries.Add(entry)
            Next
        End If

        Dim displayList = leaveEntries.OrderByDescending(Function(l) l.FromDate).ToList()
        rptLeaveEntries.DataSource = displayList
        rptLeaveEntries.DataBind()

        ' Metrics Calculation
        litTotalRecords.Text = displayList.Count.ToString()

        Dim totalDaysNum As Integer = 0
        Dim totalCLNum As Integer = 0
        Dim totalLopNum As Decimal = 0
        For Each l In displayList
            Dim rDays As Integer = 0
            Dim tDateLoop As DateTime = l.FromDate.Date
            While tDateLoop <= l.ToDate.Date
                If tDateLoop.DayOfWeek <> DayOfWeek.Sunday Then
                    rDays += 1
                End If
                tDateLoop = tDateLoop.AddDays(1)
            End While
            totalDaysNum += rDays
            totalCLNum += l.RawCLDays
            totalLopNum += l.RawLossOfPay
        Next

        litTotalDays.Text = totalDaysNum.ToString() & " Days"
        litTableTotalDays.Text = totalDaysNum.ToString()
        litTableTotalCL.Text = totalCLNum.ToString()
        litTableTotalLossOfPay.Text = "₹" & totalLopNum.ToString("N2")

        If displayList.Count > 0 Then
            litAvgDays.Text = Math.Round(totalDaysNum / displayList.Count, 1).ToString() & " Days"
        Else
            litAvgDays.Text = "0 Days"
        End If

        litApprovedCount.Text = displayList.Where(Function(x) x.ApprovedBy <> "-").Count().ToString()

        ' Date Calculation for Metrics
        Dim minDate = DateTime.Today
        Dim maxDate = DateTime.Today
        If Not String.IsNullOrEmpty(txtFilterFromDate.Text) Then DateTime.TryParse(txtFilterFromDate.Text, minDate)
        If Not String.IsNullOrEmpty(txtFilterToDate.Text) Then DateTime.TryParse(txtFilterToDate.Text, maxDate)

        Dim diffDays = (maxDate.Date - minDate.Date).Days + 1
        If diffDays < 0 Then diffDays = 0
        litDateRange.Text = diffDays.ToString() & " Days"
        If litDateRangeSub IsNot Nothing Then
            litDateRangeSub.Text = minDate.ToString("dd MMM") & " - " & maxDate.ToString("dd MMM yyyy")
        End If
    End Sub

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
        Try
            Dim dt As DateTime
            If DateTime.TryParse(reqOn.ToString(), dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If
        Catch
        End Try
        Return reqOn.ToString()
    End Function

    Protected Sub btnAddLeaveEntry_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnAddLeaveEntry.Click
    End Sub

    Protected Sub btnSaveEntry_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnSaveEntry.Click
        ' Collect data from modal fields
        Dim employeeName As String = ddlEmployee.SelectedValue
        Dim leaveType As String = ddlLeaveType.SelectedValue ' Not used in table display, but good to collect
        Dim fromDate As Date
        Dim toDate As Date = Date.MinValue ' Initialize as min value for single day cases

        If Not Date.TryParse(txtFromDate.Text, fromDate) Then
            ' Handle error: Invalid From Date
            ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Please enter a valid From Date.'); openModal();", True)
            Return
        End If

        If Not String.IsNullOrEmpty(txtToDate.Text) Then
            If Not Date.TryParse(txtToDate.Text, toDate) Then
                ' Handle error: Invalid To Date
                ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Please enter a valid To Date.'); openModal();", True)
                Return
            End If
        Else
            toDate = fromDate ' If ToDate is empty, treat as a single day leave
        End If

        Dim reason As String = txtReason.Text

        If String.IsNullOrEmpty(employeeName) OrElse String.IsNullOrEmpty(reason) Then
            ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Please fill in Employee and Reason fields.'); openModal();", True)
            Return
        End If

        ' Find employee ID
        Dim empId As String = "EMP001" ' Default
        Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em.Name.Equals(employeeName, StringComparison.OrdinalIgnoreCase))
        If emp IsNot Nothing Then empId = emp.Id

        ' Add to AttendanceData
        Dim approvedByName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "HRFDYL")
        Dim approvedByDesignation As String = If(Session("Designation") IsNot Nothing, Session("Designation").ToString(), "HRFDYL")
        Dim approvedAt As String = DateTime.Now.ToString("dd-MM-yyyy HH:mm")

        Dim newRecord As New AttendanceRecord With {
                .EmployeeId = empId,
                .AttendanceDate = fromDate,
                .Status = "leave",
                .LeaveFromDate = fromDate,
                .LeaveToDate = toDate,
                .LeaveReason = reason,
                .LeaveIsDeduction = chkIsDeduction.Checked,
                .RequestNo = "MANUAL",
                .RequestedOn = DateTime.Now.ToString("dd-MM-yyyy HH:mm"),
                .ApprovedBy = approvedByName,
                .ApprovedByDesignation = approvedByDesignation,
                .ApprovedAt = approvedAt
            }
        Attendance.AttendanceData.Add(newRecord)
        Attendance.SaveDataToFile()

        ' Rebind
        BindLeaveRepeater()

        ' Close modal and clear fields client-side after successful save
        Dim script As String = "closeModal();"
        ClientScript.RegisterStartupScript(Me.GetType(), "CloseModalScript", script, True)
    End Sub

    Public Function GetAvatarStyle(ByVal bgColor As Object, ByVal textColor As Object, ByVal borderColor As Object) As String
        If bgColor Is Nothing OrElse textColor Is Nothing OrElse borderColor Is Nothing Then
            Return String.Empty
        End If
        Return String.Format("background: {0}; color: {1}; border-color: {2};", bgColor, textColor, borderColor)
    End Function

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindLeaveRepeater()
    End Sub

    Protected Sub BtnViewRow_Click(sender As Object, e As EventArgs)
        Dim btn As LinkButton = CType(sender, LinkButton)
        Dim args As String() = btn.CommandArgument.Split(";"c)
        If args.Length = 2 Then
            Dim empId As String = args(0)
            Dim dateStr As String = args(1)

            If Attendance.AttendanceData IsNot Nothing Then
                Dim record = Attendance.AttendanceData.FirstOrDefault(Function(a) a.EmployeeId = empId AndAlso a.AttendanceDate.ToString("yyyy-MM-dd") = dateStr AndAlso a.Status.ToLower() = "leave")

                If record IsNot Nothing Then
                    Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em.Id = record.EmployeeId)

                    txtViewEmployee.Text = If(emp IsNot Nothing, emp.Name, record.EmployeeId)
                    txtViewLeaveType.Text = "Leave Request"

                    Dim fDate = If(record.LeaveFromDate.HasValue, record.LeaveFromDate.Value, record.AttendanceDate)
                    Dim tDate = If(record.LeaveToDate.HasValue, record.LeaveToDate.Value, record.AttendanceDate)

                    txtViewFromDate.Text = fDate.ToString("dd-MM-yyyy")
                    txtViewToDate.Text = tDate.ToString("dd-MM-yyyy")
                    txtViewReason.Text = record.LeaveReason

                    Dim rawDays As Integer = 0
                    Dim tempD As DateTime = fDate.Date
                    While tempD <= tDate.Date
                        If tempD.DayOfWeek <> DayOfWeek.Sunday Then
                            rawDays += 1
                        End If
                        tempD = tempD.AddDays(1)
                    End While

                    litViewTotalDays.Text = rawDays & " Days"

                    ' Calculate CL for this specific entry display
                    Dim clText As String = "0 Day"
                    Dim doj As DateTime
                    Dim dateFormats As String() = {"dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy"}
                    If emp IsNot Nothing AndAlso (DateTime.TryParseExact(emp.JoinedDate, dateFormats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, doj) OrElse DateTime.TryParse(emp.JoinedDate, doj)) Then
                        Dim targetMonthDate As New DateTime(fDate.Year, fDate.Month, 1)
                        Dim totalMonths = ((targetMonthDate.Year - doj.Year) * 12) + targetMonthDate.Month - doj.Month
                        Dim probationCutoff = If(emp.ProbationMonths > 0, emp.ProbationMonths, 6)
                        If totalMonths >= probationCutoff Then
                            clText = "1 Day"
                        End If
                    End If
                    litViewCL.Text = clText

                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenViewModalScript", "openViewModal();", True)
                End If
                End If
            End If
        End Sub
    End Class


