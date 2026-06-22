Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI
Imports System.Web.UI.WebControls
Partial Public Class PermissionLedger
    Inherits System.Web.UI.Page

    ' Explicitly declare controls since designer might not update
    Protected WithEvents litTotalCL As Global.System.Web.UI.WebControls.Literal

    ' Define a class to hold permission entry data for data binding
    Public Class PermissionLedgerRecord
        Public Property RequestNo As String
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property EmployeeRole As String
        Public Property Initials As String
        Public Property PermissionDate As String
        Public Property PermissionDateRaw As DateTime
        Public Property Reason As String
        Public Property Details As String
        Public Property Hours As String
        Public Property RequestedOn As String
        Public Property ApprovedBy As String
        Public Property ApprovedByDesignation As String
        Public Property ApprovedAt As String
        Public Property PhotoPath As String
        Public Property IsDeduction As Boolean
        Public Property TotalHoursDuration As String
        Public Property DeductionAmount As String
        Public Property CLApplied As String = ""
    End Class

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        Attendance.InitializeData()
        If Not IsPostBack Then
            Dim now As DateTime = DateTime.Now
            Dim firstDay As New DateTime(now.Year, now.Month, 1)
            Dim lastDay As New DateTime(now.Year, now.Month, DateTime.DaysInMonth(now.Year, now.Month))

            ddlEmployeesFilter.DataSource = Attendance.Employees
            ddlEmployeesFilter.DataTextField = "Name"
            ddlEmployeesFilter.DataValueField = "Name"
            ddlEmployeesFilter.DataBind()
            ddlEmployeesFilter.Items.Insert(0, New ListItem("All Employees", "All"))

            employeeSelect.DataSource = Attendance.Employees
            employeeSelect.DataTextField = "Name"
            employeeSelect.DataValueField = "Name"
            employeeSelect.DataBind()
            employeeSelect.Items.Insert(0, New ListItem("Select Employee", ""))

            ' Do not prefill dates to allow placeholder dd/mm/yyyy to display
            txtStartDateFilter.Text = ""
            txtEndDateFilter.Text = ""

            BindPermissionRepeater()
        End If
    End Sub

    Private Sub BindPermissionRepeater()
        Dim permissions As New List(Of PermissionLedgerRecord)()
        Dim selectedEmp = ddlEmployeesFilter.SelectedValue
        Dim startDate As DateTime = DateTime.MinValue
        Dim endDate As DateTime = DateTime.MaxValue

        If Not String.IsNullOrEmpty(txtStartDateFilter.Text) Then
            TryParseFilterDate(txtStartDateFilter.Text, startDate)
        End If
        If Not String.IsNullOrEmpty(txtEndDateFilter.Text) Then
            TryParseFilterDate(txtEndDateFilter.Text, endDate)
            ' Adjust end date to include the full day
            endDate = endDate.Date.AddDays(1).AddTicks(-1)
        End If

        If Attendance.AttendanceData IsNot Nothing Then
            ' Filter logic: Exclude "Standard Half Day" records (which go to Half Day Ledger).
            ' Include only short permissions (e.g. time ranges or specific hour counts like 1hr, 2hr).
            Dim query = Attendance.AttendanceData.Where(Function(a) a.Status.ToLower() = "halfday" AndAlso 
                                                       Not (String.IsNullOrEmpty(a.PermissionHours) OrElse 
                                                            a.PermissionHours.ToLower().Contains("standard") OrElse 
                                                            a.PermissionHours = "4"))
            ' Apply Date Filters
            query = query.Where(Function(a) a.AttendanceDate >= startDate AndAlso a.AttendanceDate <= endDate)

            ' Track CL Usage for the month (only for eligible employees)
            ' Sort by date to apply CL on first-come-first-serve basis
            Dim queryList = query.OrderBy(Function(a) a.AttendanceDate).ToList()
            Dim clUsageTracker As New Dictionary(Of String, Double)() ' Key: EmpId + MonthYear

            For Each record In queryList
                ' Case-insensitive ID lookup
                Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(record.EmployeeId, StringComparison.OrdinalIgnoreCase))
                Dim empName = If(emp IsNot Nothing, emp.Name, record.EmployeeId) ' Use ID as fallback if name not found
                Dim empRole = If(emp IsNot Nothing, emp.Role, "Employee")

                Dim dtIn As DateTime
                Dim dtOut As DateTime
                Dim hoursOut As Integer = 4 ' default half day
                If DateTime.TryParse(record.InTime, dtIn) AndAlso DateTime.TryParse(record.OutTime, dtOut) Then
                    hoursOut = CInt(Math.Ceiling((dtOut.TimeOfDay - dtIn.TimeOfDay).TotalHours))
                End If

                ' Apply Employee Filter
                If selectedEmp <> "All" AndAlso Not String.Equals(empName, selectedEmp, StringComparison.OrdinalIgnoreCase) Then
                    Continue For
                End If

                ' Get hours: Use saved PermissionHours string if available, else use hoursOut
                Dim displayHours As String = record.PermissionHours
                If String.IsNullOrEmpty(displayHours) OrElse displayHours = "0" Then
                    displayHours = hoursOut.ToString()
                End If

                Dim calcDur As Double = 0
                If Not String.IsNullOrEmpty(displayHours) AndAlso displayHours.Contains(" to ") Then
                    Dim timeParts = displayHours.Split(New String() {" to "}, StringSplitOptions.None)
                    If timeParts.Length = 2 Then
                        Dim t1, t2 As DateTime
                        If DateTime.TryParse(timeParts(0), t1) AndAlso DateTime.TryParse(timeParts(1), t2) Then
                            Dim dur = (t2 - t1).TotalHours
                            If dur < 0 Then dur += 24
                            calcDur = dur
                        End If
                    End If
                End If
                If calcDur = 0 Then
                    If Not Double.TryParse(displayHours.Replace(" Hours", "").Trim(), calcDur) Then
                        If displayHours.Contains(":") AndAlso Not displayHours.ToLower().Contains("m") Then
                            Dim parts = displayHours.Split(":"c)
                            If parts.Length = 2 Then
                                Dim h, m As Integer
                                If Integer.TryParse(parts(0), h) AndAlso Integer.TryParse(parts(1), m) Then
                                    calcDur = h + (m / 60.0)
                                End If
                            End If
                        End If
                        If calcDur = 0 Then calcDur = hoursOut
                    End If
                End If

                Dim entry As New PermissionLedgerRecord With {
                    .RequestNo = If(String.IsNullOrEmpty(record.RequestNo), "-", record.RequestNo),
                    .EmployeeId = record.EmployeeId,
                    .EmployeeName = empName,
                    .EmployeeRole = empRole,
                    .Initials = If(emp IsNot Nothing, emp.Initials, "U"),
                    .PermissionDate = record.AttendanceDate.ToString("dd-MM-yyyy"),
                    .PermissionDateRaw = record.AttendanceDate,
                    .Reason = If(Not String.IsNullOrEmpty(record.PermissionReason), record.PermissionReason, If(Not String.IsNullOrEmpty(record.HalfDayReason), record.HalfDayReason, "Permission")),
                    .Details = If(Not String.IsNullOrEmpty(record.PermissionNotes), record.PermissionNotes, "-"),
                    .Hours = displayHours,
                    .TotalHoursDuration = Math.Round(calcDur, 1).ToString(),
                    .RequestedOn = If(String.IsNullOrEmpty(record.RequestedOn) OrElse record.RequestedOn = "-", record.AttendanceDate.ToString("dd-MM-yyyy"), FormatRequestedOn(record.RequestedOn)),
                    .ApprovedBy = If(String.IsNullOrEmpty(record.ApprovedBy), "-", record.ApprovedBy),
                    .ApprovedByDesignation = If(String.IsNullOrEmpty(record.ApprovedByDesignation), "", record.ApprovedByDesignation),
                    .ApprovedAt = FormatRequestedOn(record.ApprovedAt),
                    .PhotoPath = If(emp IsNot Nothing, ResolveUrl("~/" & emp.PhotoPath), ""),
                    .IsDeduction = record.PermissionIsDeduction,
                    .CLApplied = "0",
                    .DeductionAmount = "0.00"
                }

                ' --- CL Policy Logic ---
                ' 1. Check if employee has completed 6 months
                Dim isEligibleForCL As Boolean = False
                If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.JoinedDate) Then
                    Dim jDate As DateTime
                    ' Support multiple common date formats
                    Dim formats As String() = {"dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy"}
                    If DateTime.TryParseExact(emp.JoinedDate, formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, jDate) OrElse
                       DateTime.TryParse(emp.JoinedDate, jDate) Then

                        ' Rule: After 6 months completed
                        If record.AttendanceDate >= jDate.AddMonths(6) Then
                            isEligibleForCL = True
                        End If
                    End If
                End If

                Dim deductionHours As Double = calcDur
                ' Note: We apply CL logic even if IsDeduction is not checked yet, 
                ' to determine if it SHOULD be a deduction or CL.
                If isEligibleForCL Then
                    Dim monthKey = record.EmployeeId.ToLower() & record.AttendanceDate.ToString("yyyyMM")
                    Dim accumulatedCL As Double = 0
                    If clUsageTracker.ContainsKey(monthKey) Then
                        accumulatedCL = clUsageTracker(monthKey)
                    End If

                    Dim remainingCL = Math.Max(0.0, 1.5 - accumulatedCL)
                    If remainingCL > 0 Then
                        Dim freeApplied = Math.Min(calcDur, remainingCL)
                        deductionHours = calcDur - freeApplied
                        clUsageTracker(monthKey) = accumulatedCL + freeApplied
                        entry.CLApplied = Math.Round(freeApplied, 1).ToString()
                    Else
                        entry.CLApplied = "0"
                    End If
                Else
                    entry.CLApplied = "0"
                End If

                ' Calculate Deduction Amount based on salary (using deductionHours)
                If emp IsNot Nothing AndAlso emp.BaseSalary > 0 Then
                    Dim hourlyRate As Decimal = (emp.BaseSalary / 30D) / 8D
                    Dim amount As Decimal = CDec(deductionHours) * hourlyRate
                    entry.DeductionAmount = amount.ToString("N2")
                Else
                    entry.DeductionAmount = (deductionHours * 100).ToString("N2")
                End If

                permissions.Add(entry)
            Next
        End If

        ' Bind the data to the Repeater
        permissions = permissions.OrderByDescending(Function(x) x.PermissionDate).ThenByDescending(Function(x) x.RequestNo).ToList()
        rpPermissions.DataSource = permissions
        rpPermissions.DataBind()

        ' Metrics Calculation
        litTotalRecords.Text = permissions.Count.ToString()

        Dim totalHoursNum As Double = 0
        Dim totalCLHoursNum As Double = 0
        Dim totalDeductionAmount As Decimal = 0
        For Each p In permissions
            Dim pVal As Double
            If Double.TryParse(p.TotalHoursDuration, pVal) Then
                totalHoursNum += pVal
            End If

            ' Sum CL hours
            If Not String.IsNullOrEmpty(p.CLApplied) Then
                Dim clVal As Double
                If Double.TryParse(p.CLApplied, clVal) Then
                    totalCLHoursNum += clVal
                End If
            End If

            ' Sum Deduction Amount
            Dim pAmt As Decimal
            If Decimal.TryParse(p.DeductionAmount, pAmt) Then
                totalDeductionAmount += pAmt
            End If
        Next

        litTotalHours.Text = Math.Round(totalHoursNum, 1).ToString()
        litTableTotalHours.Text = litTotalHours.Text
        litTotalCL.Text = Math.Round(totalCLHoursNum, 1).ToString()
        litTotalDeduction.Text = "&#8377; " & totalDeductionAmount.ToString("N2")
        litTableTotalDeduction.Text = litTotalDeduction.Text

        If permissions.Count > 0 Then
            litAvgHours.Text = Math.Round(totalHoursNum / permissions.Count, 1).ToString()
        Else
            litAvgHours.Text = "0"
        End If

        litApprovedCount.Text = permissions.Where(Function(x) x.ApprovedBy <> "-").Count().ToString()

        ' Date Calculation for Metrics
        Dim minDate = DateTime.Today
        Dim maxDate = DateTime.Today
        Dim hasFilterStart = Not String.IsNullOrEmpty(txtStartDateFilter.Text) AndAlso TryParseFilterDate(txtStartDateFilter.Text, minDate)
        Dim hasFilterEnd = Not String.IsNullOrEmpty(txtEndDateFilter.Text) AndAlso TryParseFilterDate(txtEndDateFilter.Text, maxDate)

        If permissions.Count > 0 Then
            If Not hasFilterStart Then
                minDate = permissions.Min(Function(x) x.PermissionDateRaw)
            End If
            If Not hasFilterEnd Then
                maxDate = permissions.Max(Function(x) x.PermissionDateRaw)
            End If
        End If

        Dim diffDays = (maxDate.Date - minDate.Date).Days + 1
        If diffDays < 0 Then diffDays = 0
        litDateRange.Text = diffDays.ToString() & " Days"
        If litDateRangeSub IsNot Nothing Then
            litDateRangeSub.Text = minDate.ToString("dd MMM") & " - " & maxDate.ToString("dd MMM yyyy")
        End If
    End Sub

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

    Protected Sub btnSaveEntry_Click(sender As Object, e As EventArgs) Handles btnSaveEntry.Click
        ' Get data from the modal form controls
        Dim employeeName As String = employeeSelect.SelectedValue
        Dim permDateValue As String = permDate.Text
        Dim permHoursValue As Integer
        Integer.TryParse(permHours.Text, permHoursValue)
        Dim permReasonValue As String = permReason.Text
        Dim isDeduct As Boolean = chkDeductSalary.Checked

        ' Basic server-side validation
        If String.IsNullOrEmpty(employeeName) OrElse employeeName = "Select Employee" OrElse
           String.IsNullOrEmpty(permDateValue) OrElse
           permHoursValue <= 0 OrElse
           String.IsNullOrEmpty(permReasonValue) Then
            ' Display an alert and return if validation fails
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "alert", "alert('Please fill all fields');", True)
            Return
        End If

        ' Find employee ID
        Dim empId As String = "EMP001" ' Default
        Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em.Name.Equals(employeeName, StringComparison.OrdinalIgnoreCase))
        If emp IsNot Nothing Then empId = emp.Id

        Dim fromDate As DateTime
        DateTime.TryParse(permDateValue, fromDate)

        ' Add to AttendanceData as HalfDay
        Dim newRecord As New AttendanceRecord With {
            .EmployeeId = empId,
            .AttendanceDate = fromDate,
            .Status = "halfday",
            .InTime = "09:00",
            .OutTime = New DateTime(2000, 1, 1).AddHours(9 + permHoursValue).ToString("HH:mm"),
            .HalfDayReason = permReasonValue,
            .PermissionReason = permReasonValue,
            .PermissionNotes = "Manual Entry",
            .PermissionHours = permHoursValue.ToString(),
            .PermissionIsDeduction = isDeduct,
            .RequestedOn = DateTime.Now.ToString("yyyy-MM-dd HH:mm")
        }
        Attendance.AttendanceData.Add(newRecord)
        Attendance.SaveDataToFile()

        ' Rebind
        BindPermissionRepeater()

        ' Use ScriptManager to call the client-side closeModal function after save
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "closeModalScript", "closeModal();", True)
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindPermissionRepeater()
    End Sub

    Protected Sub BtnViewRow_Click(sender As Object, e As EventArgs)
        Dim btn As Button = CType(sender, Button)
        Dim args As String() = btn.CommandArgument.Split(";"c)
        If args.Length = 2 Then
            Dim empId As String = args(0)
            Dim dateStr As String = args(1)

            If Attendance.AttendanceData IsNot Nothing Then
                Dim record = Attendance.AttendanceData.FirstOrDefault(Function(a) a.EmployeeId = empId AndAlso a.AttendanceDate.ToString("dd-MM-yyyy") = dateStr AndAlso a.Status.ToLower() = "halfday")

                If record IsNot Nothing Then
                    Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em.Id = record.EmployeeId)
                    If emp IsNot Nothing AndAlso employeeSelect.Items.FindByValue(emp.Name) IsNot Nothing Then
                        employeeSelect.SelectedValue = emp.Name
                    End If

                    permDate.Text = record.AttendanceDate.ToString("yyyy-MM-dd")
                    permHours.Text = If(String.IsNullOrEmpty(record.PermissionHours), "4", record.PermissionHours)
                    permReason.Text = If(Not String.IsNullOrEmpty(record.PermissionReason), record.PermissionReason, record.HalfDayReason)
                    chkDeductSalary.Checked = record.PermissionIsDeduction

                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenModalScript", "openModal(true);", True)
                End If
            End If
        End If
    End Sub

    Protected Sub chkDeduction_CheckedChanged(sender As Object, e As EventArgs)
        Dim chk As CheckBox = CType(sender, CheckBox)
        Dim item As RepeaterItem = CType(chk.NamingContainer, RepeaterItem)
        Dim hfEmpId As HiddenField = CType(item.FindControl("hfEmpId"), HiddenField)
        Dim hfAttDate As HiddenField = CType(item.FindControl("hfAttDate"), HiddenField)

        If hfEmpId IsNot Nothing AndAlso hfAttDate IsNot Nothing Then
            Dim empId As String = hfEmpId.Value
            Dim dateStr As String = hfAttDate.Value
            Dim isDeduct As Boolean = chk.Checked

            Attendance.InitializeData()
            If Attendance.AttendanceData IsNot Nothing Then
                Dim record = Attendance.AttendanceData.FirstOrDefault(Function(a) a.EmployeeId = empId AndAlso a.AttendanceDate.ToString("dd-MM-yyyy") = dateStr AndAlso a.Status.ToLower() = "halfday")
                If record IsNot Nothing Then
                    record.PermissionIsDeduction = isDeduct
                    Attendance.SaveDataToFile()
                End If
            End If

            BindPermissionRepeater()
        End If
    End Sub
    Protected Function GetAvatarMarkup(photoPath As Object, empName As Object) As String
        Dim pPath As String = If(photoPath IsNot Nothing, photoPath.ToString(), "")
        Dim name As String = If(empName IsNot Nothing, empName.ToString(), "")

        If Not String.IsNullOrEmpty(pPath) Then
            Return String.Format("<img src='{0}' class='avatar-img' />", If(pPath.StartsWith("http"), pPath, ResolveUrl(pPath)))
        End If

        Dim initials As String = "E"
        If Not String.IsNullOrEmpty(name) Then
            initials = name.Substring(0, 1).ToUpper()
        End If
        Return initials
    End Function

    Private Function TryParseFilterDate(value As String, ByRef parsed As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(value) Then Return False

        Dim formats As String() = {"yyyy-MM-dd", "dd-MM-yyyy", "dd/MM/yyyy", "MM/dd/yyyy", "MMM dd, yyyy"}
        If DateTime.TryParseExact(value.Trim(), formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, parsed) Then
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



