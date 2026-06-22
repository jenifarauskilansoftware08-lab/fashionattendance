Option Strict Off
Option Explicit On

Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Linq ' For .Select in initials calculation
Imports System.Text ' For StringBuilder
    Partial Public Class OnDutyLedger
        Inherits System.Web.UI.Page

        '' Header Controls
        'Protected WithEvents LblPageTitle As Label
        'Protected WithEvents LblPageDescription As Label
        'Protected WithEvents DdlFilterEmployees As DropDownList
        'Protected WithEvents TxtFilterDateFrom As TextBox
        'Protected WithEvents TxtFilterDateTo As TextBox
        'Protected WithEvents BtnAddOnDuty As Button

        '' Table Controls
        'Protected WithEvents LedgerTable As HtmlTable ' Represents the <table> tag
        Protected WithEvents TBodyLedger As HtmlGenericControl ' Represents the <tbody> tag

        '' View Action Buttons (example for static rows, in a real app these might be in a Repeater/GridView template)
        'Protected WithEvents BtnViewRow1 As Button
        'Protected WithEvents BtnViewRow2 As Button
        'Protected WithEvents BtnViewRow3 As Button
        'Protected WithEvents BtnViewRow4 As Button
        'Protected WithEvents BtnViewRow5 As Button

        '' Modal Controls
        'Protected WithEvents DdlModalEmpSelect As DropDownList
        'Protected WithEvents TxtModalDateRange As TextBox
        'Protected WithEvents TxtModalFromPlace As TextBox
        'Protected WithEvents TxtModalToPlace As TextBox
        'Protected WithEvents TxtModalPurpose As TextBox
        'Protected WithEvents TxtModalExpTransportDetails As TextBox
        'Protected WithEvents TxtModalExpTransportAmount As TextBox
        'Protected WithEvents TxtModalExpFoodDetails As TextBox
        'Protected WithEvents TxtModalExpFoodAmount As TextBox
        'Protected WithEvents TxtModalAmtReceived As TextBox
        'Protected WithEvents DdlModalPaymentMode As DropDownList
        'Protected WithEvents BtnModalCancel As Button
        'Protected WithEvents BtnModalSaveEntry As Button

    ' Helper class for On Duty Entry data
    Public Class OnDutyLedgerRecord
        Public Property RequestNo As String
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property Role As String
        Public Property Initials As String
        Public Property AvatarCssClass As String
        Public Property DateStr As String
        Public Property DateRange As String
        Public Property Purpose As String
        Public Property Details As String
        Public Property TotalDays As String
        Public Property Expenses As Decimal
        Public Property Received As Decimal
        Public Property BalanceClass As String
        Public Property BalanceText As String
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

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        Attendance.InitializeData()
        If Not IsPostBack Then
            Dim now As DateTime = DateTime.Now
            Dim firstDay As New DateTime(now.Year, now.Month, 1)
            Dim lastDay As New DateTime(now.Year, now.Month, DateTime.DaysInMonth(now.Year, now.Month))

            DdlFilterEmployees.DataSource = Attendance.Employees
            DdlFilterEmployees.DataTextField = "Name"
            DdlFilterEmployees.DataValueField = "Name"
            DdlFilterEmployees.DataBind()
            DdlFilterEmployees.Items.Insert(0, New ListItem("All Employees", ""))

            DdlModalEmpSelect.DataSource = Attendance.Employees
            DdlModalEmpSelect.DataTextField = "Name"
            DdlModalEmpSelect.DataValueField = "Name"
            DdlModalEmpSelect.DataBind()
            DdlModalEmpSelect.Items.Insert(0, New ListItem("Select Employee", ""))

            TxtFilterDateFrom.Text = firstDay.ToString("yyyy-MM-dd")
            TxtFilterDateTo.Text = lastDay.ToString("yyyy-MM-dd")

            BindOnDutyLedger()
        End If
    End Sub

    Private Sub BindOnDutyLedger()
        If Attendance.AttendanceData Is Nothing Then Return

        Dim onDutyRecords = Attendance.AttendanceData.Where(Function(a) a.Status.ToLower() = "onduty").ToList()

        Dim filterEmp As String = DdlFilterEmployees.SelectedValue
        If Not String.IsNullOrEmpty(filterEmp) Then
            Dim selectedEmp = Attendance.Employees.FirstOrDefault(Function(em) em.Name.Equals(filterEmp, StringComparison.OrdinalIgnoreCase))
            if selectedEmp IsNot Nothing Then
                onDutyRecords = onDutyRecords.Where(Function(a) a.EmployeeId = selectedEmp.Id).ToList()
            End If
        End If

        Dim fromDate As Date
        If Date.TryParse(TxtFilterDateFrom.Text, fromDate) Then
            onDutyRecords = onDutyRecords.Where(Function(a) a.AttendanceDate.Date >= fromDate.Date).ToList()
        End If

        Dim toDate As Date
        If Date.TryParse(TxtFilterDateTo.Text, toDate) Then
            onDutyRecords = onDutyRecords.Where(Function(a) a.AttendanceDate.Date <= toDate.Date).ToList()
        End If

        Dim displayData = onDutyRecords.Select(Function(r)
Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em.Id = r.EmployeeId)
                                                   Dim expTotal = r.ExpenseTransportAmount + r.ExpenseAccommodationAmount + r.ExpenseFoodAmount + r.ExpenseMiscellaneousAmount
                                                   Dim received = r.ReimbursementAmount
                                                   Dim bal = received - expTotal
                                                   Dim balClass = If(bal > 0, "balance-pos", If(bal < 0, "balance-neg", "balance-neutral"))
                                                   Dim balText = If(bal > 0, "+", "") & "&#8377;" & Math.Abs(bal).ToString("N2")
                                                   Dim empName = If(emp IsNot Nothing, emp.Name, r.EmployeeId)
                                                   
                                                   Dim entry As New OnDutyLedgerRecord() With {
                                                            .RequestNo = If(String.IsNullOrEmpty(r.RequestNo), "-", r.RequestNo),
                                                            .EmployeeId = r.EmployeeId,
                                                            .DateStr = r.AttendanceDate.ToString("dd-MM-yyyy"),
                                                            .EmployeeName = empName,
                                                            .Role = If(emp IsNot Nothing, emp.Role, "Employee"),
                                                            .AvatarCssClass = If(emp IsNot Nothing, emp.AvatarCssClass, ""),
                                                            .DateRange = r.AttendanceDate.ToString("dd-MM-yyyy"),
                                                            .Purpose = r.OnDutyPurpose,
                                                            .Details = String.Format("{0} to {1}", If(String.IsNullOrEmpty(r.OnDutyFromPlace), "Field", r.OnDutyFromPlace), If(String.IsNullOrEmpty(r.OnDutyToPlace), "Site", r.OnDutyToPlace)),
                                                            .TotalDays = "1 Day",
                                                            .Expenses = expTotal,
                                                            .Received = received,
                                                            .BalanceClass = balClass,
                                                            .BalanceText = balText,
                                                            .RequestedOn = If(String.IsNullOrEmpty(r.RequestedOn) OrElse r.RequestedOn = "-", r.AttendanceDate.ToString("dd-MM-yyyy"), FormatRequestedOn(r.RequestedOn)),
                                                            .ApprovedBy = If(String.IsNullOrEmpty(r.ApprovedBy), "-", r.ApprovedBy),
                                                            .ApprovedByDesignation = If(String.IsNullOrEmpty(r.ApprovedByDesignation), "", r.ApprovedByDesignation),
                                                            .ApprovedAt = If(String.IsNullOrEmpty(r.ApprovedAt), "", r.ApprovedAt),
                                                            .PhotoPath = If(emp IsNot Nothing, ResolveUrl("~/" & emp.PhotoPath), "")
                                                        }
                                                   entry.SetAvatar(empName)
                                                   Return entry
                                               End Function).OrderByDescending(Function(x) x.DateRange).ToList()
        rptOnDutyLedger.DataSource = displayData
        rptOnDutyLedger.DataBind()

        ' Calculate Validation Metrics
        litTotalRecords.Text = displayData.Count.ToString()
        litTotalExpenses.Text = "&#8377;" & displayData.Sum(Function(x) x.Expenses).ToString("N2")
        litTotalReceived.Text = "&#8377;" & displayData.Sum(Function(x) x.Received).ToString("N2")
        litApprovedCount.Text = displayData.Where(Function(x) x.ApprovedBy <> "-").Count().ToString()

        ' Calculate Days logic
        Dim activeStartDate = if(fromDate = Date.MinValue, (If(onDutyRecords.Any(), onDutyRecords.Min(Function(d) d.AttendanceDate), DateTime.Today)), fromDate)
        Dim activeEndDate = if(toDate = Date.MinValue, (If(onDutyRecords.Any(), onDutyRecords.Max(Function(d) d.AttendanceDate), DateTime.Today)), toDate)
        
        Dim diffDays = (activeEndDate.Date - activeStartDate.Date).Days + 1
        litDateRange.Text = diffDays.ToString() & " Days"
        
        If litDateRangeSub IsNot Nothing Then
            litDateRangeSub.Text = activeStartDate.ToString("dd MMM") & " - " & activeEndDate.ToString("dd MMM yyyy")
        End If
    End Sub

    Public Function GetAvatarStyle(bgColor As Object, textColor As Object, borderColor As Object) As String
        Return ""
    End Function

    Protected Function FormatRequestedOn(reqOn As Object) As String
        Dim s As String = If(reqOn IsNot Nothing, reqOn.ToString(), "")
        If String.IsNullOrEmpty(s) OrElse s = "-" Then Return "-"
        
        Dim dt As DateTime
        If DateTime.TryParse(s, dt) Then
            Return dt.ToString("dd-MM-yyyy hh:mm tt")
        End If
        Return s
    End Function

    Protected Sub BtnAddOnDuty_Click(ByVal sender As Object, ByVal e As EventArgs) Handles BtnAddOnDuty.Click
    End Sub
    Protected Sub BtnModalSaveEntry_Click(ByVal sender As Object, ByVal e As EventArgs) Handles BtnModalSaveEntry.Click
        ' Retrieve values from modal inputs
        Dim employee As String = DdlModalEmpSelect.SelectedValue
        Dim dateRange As String = TxtModalDateRange.Text
        Dim fromPlace As String = TxtModalFromPlace.Text
        Dim toPlace As String = TxtModalToPlace.Text
        Dim purpose As String = TxtModalPurpose.Text
        Dim transportDetails As String = TxtModalExpTransportDetails.Text
        Dim transportAmount As Decimal = If(Decimal.TryParse(TxtModalExpTransportAmount.Text, Nothing), Decimal.Parse(TxtModalExpTransportAmount.Text), 0D)
        Dim foodDetails As String = TxtModalExpFoodDetails.Text
        Dim foodAmount As Decimal = If(Decimal.TryParse(TxtModalExpFoodAmount.Text, Nothing), Decimal.Parse(TxtModalExpFoodAmount.Text), 0D)
        Dim amountReceived As Decimal = If(Decimal.TryParse(TxtModalAmtReceived.Text, Nothing), Decimal.Parse(TxtModalAmtReceived.Text), 0D)
        Dim paymentMode As String = DdlModalPaymentMode.SelectedValue

        ' Find employee ID
        Dim empId As String = "EMP001" ' Default
        Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em.Name.Equals(employee, StringComparison.OrdinalIgnoreCase))
        If emp IsNot Nothing Then empId = emp.Id

        Dim attendanceDate As DateTime
        DateTime.TryParse(dateRange, attendanceDate)

        ' Get current admin info
        Dim approvedByName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "HRFDYL")
        Dim approvedByDesignation As String = If(Session("Designation") IsNot Nothing, Session("Designation").ToString(), "HRFDYL")
        Dim approvedAt As String = DateTime.Now.ToString("dd-MM-yyyy HH:mm")

        ' Create new record
        Dim newRecord As New AttendanceRecord With {
                .EmployeeId = empId,
                .attendanceDate = attendanceDate,
                .Status = "onduty",
                .OnDutyPurpose = purpose,
                .OnDutyFromPlace = fromPlace,
                .OnDutyToPlace = toPlace,
                .ExpenseTransportDetails = transportDetails,
                .ExpenseTransportAmount = transportAmount,
                .ExpenseFoodDetails = foodDetails,
                .ExpenseFoodAmount = foodAmount,
                .ReimbursementAmount = amountReceived,
                .ReimbursementPaymentMode = paymentMode,
                .RequestNo = "MANUAL",
                .RequestedOn = DateTime.Now.ToString("dd-MM-yyyy HH:mm"),
                .ApprovedBy = approvedByName,
                .approvedByDesignation = approvedByDesignation,
                .approvedAt = approvedAt
            }

        ' Save to AttendanceData
        Attendance.AttendanceData.Add(newRecord)
        Attendance.SaveDataToFile()

        ' Rebind repeater
        BindOnDutyLedger()

        ' Use ScriptManager to call the client-side closeModal function after save
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "closeModalScript", "closeModal();", True)
        ' Note: Resetting form fields would also be a good practice here.
    End Sub
    Protected Sub BtnViewRow_Click(sender As Object, e As EventArgs)
        Dim btn As Button = CType(sender, Button)
        Dim args As String() = btn.CommandArgument.Split(";"c)
        If args.Length = 2 Then
            Dim empId As String = args(0)
            Dim dateStr As String = args(1)

            If Attendance.AttendanceData IsNot Nothing Then
                Dim record = Attendance.AttendanceData.FirstOrDefault(Function(a) a.EmployeeId = empId AndAlso a.AttendanceDate.ToString("yyyy-MM-dd") = dateStr AndAlso a.Status.ToLower() = "onduty")

                If record IsNot Nothing Then
                    Dim emp = Attendance.Employees.FirstOrDefault(Function(em) em.Id = record.EmployeeId)
                    If emp IsNot Nothing AndAlso DdlModalEmpSelect.Items.FindByValue(emp.Name) IsNot Nothing Then
                        DdlModalEmpSelect.SelectedValue = emp.Name
                    End If

                    TxtModalDateRange.Text = record.AttendanceDate.ToString("dd-MM-yyyy")
                    TxtModalFromPlace.Text = record.OnDutyFromPlace
                    TxtModalToPlace.Text = record.OnDutyToPlace
                    TxtModalPurpose.Text = record.OnDutyPurpose
                    TxtModalExpTransportDetails.Text = record.ExpenseTransportDetails
                    TxtModalExpTransportAmount.Text = record.ExpenseTransportAmount.ToString("0.00")
                    TxtModalExpFoodDetails.Text = record.ExpenseFoodDetails
                    TxtModalExpFoodAmount.Text = record.ExpenseFoodAmount.ToString("0.00")
                    TxtModalAmtReceived.Text = record.ReimbursementAmount.ToString("0.00")

                    If Not String.IsNullOrEmpty(record.ReimbursementPaymentMode) AndAlso DdlModalPaymentMode.Items.FindByValue(record.ReimbursementPaymentMode) IsNot Nothing Then
                        DdlModalPaymentMode.SelectedValue = record.ReimbursementPaymentMode
                    End If

                    ClientScript.RegisterStartupScript(Me.GetType(), "OpenModalScript", "setTimeout(function() { openModal(); }, 100);", True)
                End If
            End If
        End If
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindOnDutyLedger()
    End Sub

End Class



