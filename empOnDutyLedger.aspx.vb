Option Strict Off
Option Explicit On

Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Linq
Imports System.Collections.Generic
Imports System.Text
Imports System.Globalization

Partial Public Class empOnDutyLedger
    Inherits System.Web.UI.Page



    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        ' Check login
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            ' If it's a regular user logged in, hide administration filters
            If Session("AdminId") Is Nothing Then
                If PhAdminFilter IsNot Nothing Then PhAdminFilter.Visible = False
            End If
            LoadEmployees()
            LoadLedgerData()
        End If
    End Sub

    Private Sub LoadEmployees()
        Attendance.LoadDataFromFile()
        DdlFilterEmployees.Items.Clear()
        DdlFilterEmployees.Items.Add(New ListItem("All Employees", ""))
        
        DdlModalEmpSelect.Items.Clear()
        DdlModalEmpSelect.Items.Add(New ListItem("Select Employee", ""))
        
        For Each emp In Attendance.Employees.OrderBy(Function(e) e.Name)
            DdlFilterEmployees.Items.Add(New ListItem(emp.Name, emp.Id))
            DdlModalEmpSelect.Items.Add(New ListItem(emp.Name, emp.Id))
        Next
    End Sub

    Private Sub LoadLedgerData()
        ' Ensure data is loaded from file
        Attendance.LoadDataFromFile()
        Attendance.InitializeData() ' To load Employees list
        
        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        Dim isAdmin As Boolean = Session("AdminId") IsNot Nothing
        Dim selectedEmployeeId As String = If(DdlFilterEmployees IsNot Nothing, DdlFilterEmployees.SelectedValue, "")
        Dim dateFrom As DateTime? = ParseFilterDate(If(TxtFilterDateFrom IsNot Nothing, TxtFilterDateFrom.Text, ""))
        Dim dateTo As DateTime? = ParseFilterDate(If(TxtFilterDateTo IsNot Nothing, TxtFilterDateTo.Text, ""))
        
        ' 1. Finalized records from AttendanceData
        Dim finalizedOnDuty = (From r In Attendance.AttendanceData
                               Where (isAdmin OrElse r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase)) AndAlso
                                     (String.IsNullOrEmpty(selectedEmployeeId) OrElse r.EmployeeId.Equals(selectedEmployeeId, StringComparison.OrdinalIgnoreCase)) AndAlso
                                     r.Status.ToLower() = "onduty" AndAlso
                                     IsDateInFilterRange(r.AttendanceDate, dateFrom, dateTo)
                               Select r, emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(r.EmployeeId, StringComparison.OrdinalIgnoreCase))
                               Select New With {
                                   .RequestNo = If(String.IsNullOrEmpty(r.RequestNo), "-", r.RequestNo),
                                   .EmployeeId = r.EmployeeId,
                                   .EmployeeName = If(emp IsNot Nothing, emp.Name, "User"),
                                   .ApprovedByDesignation = If(emp IsNot Nothing, emp.Role, "Employee"),
                                   .AttendanceDate = r.AttendanceDate,
                                   .OnDutyPurpose = r.OnDutyPurpose,
                                   .Details = If(String.IsNullOrEmpty(r.OnDutyFromPlace), "", r.OnDutyFromPlace) & If(Not String.IsNullOrEmpty(r.OnDutyToPlace), " to " & r.OnDutyToPlace, ""),
                                   .TotalDays = "1 Day",
                                   .RequestedOn = FormatRequestedOn(r.RequestedOn),
                                   .Status = "Approved",
                                   .StatusClass = "status-approved"
                               }).ToList()

        ' 2. Pending requests from EmpRequests
        empAttendance.InitializeData()
        Dim pendingOnDuty = (From r In empAttendance.EmpRequests
                               Let requestDate = GetRequestFilterDate(r.RequestDateTime)
                               Where (isAdmin OrElse r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase)) AndAlso
                                     (String.IsNullOrEmpty(selectedEmployeeId) OrElse r.EmployeeId.Equals(selectedEmployeeId, StringComparison.OrdinalIgnoreCase)) AndAlso
                                     (r.RequestType = "Onduty" OrElse r.RequestType = "On Duty") AndAlso
                                     IsDateInFilterRange(requestDate, dateFrom, dateTo)
                               Select New With {
                                   .RequestNo = r.RequestNo,
                                   .EmployeeId = r.EmployeeId,
                                   .EmployeeName = r.EmployeeName,
                                   .ApprovedByDesignation = "Employee",
                                   .AttendanceDate = requestDate,
                                   .OnDutyPurpose = r.Details,
                                   .Details = "Pending Approval",
                                   .TotalDays = "-",
                                   .RequestedOn = r.RequestDateTime,
                                   .Status = r.Status,
                                   .StatusClass = "status-" & r.Status.ToLower()
                               }).ToList()

        ' Combine both
        Dim combined = finalizedOnDuty.Cast(Of Object)().Union(pendingOnDuty.Cast(Of Object)()).ToList()

        rptOnDutyLedger.DataSource = combined
        rptOnDutyLedger.DataBind()
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        LoadLedgerData()
    End Sub

    Private Function ParseFilterDate(value As String) As DateTime?
        If String.IsNullOrWhiteSpace(value) Then Return Nothing

        Dim parsed As DateTime
        Dim formats As String() = {"yyyy-MM-dd", "dd-MM-yyyy", "dd/MM/yyyy", "MM/dd/yyyy", "MMM dd, yyyy"}
        If DateTime.TryParseExact(value.Trim(), formats, CultureInfo.InvariantCulture, DateTimeStyles.None, parsed) Then
            Return parsed.Date
        End If

        If DateTime.TryParse(value.Trim(), parsed) Then
            Return parsed.Date
        End If

        Return Nothing
    End Function

    Private Function IsDateInFilterRange(value As DateTime, fromDate As DateTime?, toDate As DateTime?) As Boolean
        Dim d As DateTime = value.Date
        If fromDate.HasValue AndAlso d < fromDate.Value.Date Then Return False
        If toDate.HasValue AndAlso d > toDate.Value.Date Then Return False
        Return True
    End Function

    Private Function GetRequestFilterDate(value As String) As DateTime
        Dim parsed = ParseFilterDate(value)
        If parsed.HasValue Then Return parsed.Value
        Return DateTime.Now.Date
    End Function

    ' --- Helper methods for Repeater Binding ---

    Protected Function GetEmployeeInitials(nameObj As Object) As String
        Dim name As String = If(nameObj IsNot Nothing, nameObj.ToString(), "")
        If String.IsNullOrWhiteSpace(name) Then
            ' Fallback to Session UserName if the record name is empty
            name = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "User")
        End If
        
        Dim parts = name.Trim().Split(New Char() {" "c}, StringSplitOptions.RemoveEmptyEntries)
        If parts.Length >= 2 Then
            Return (parts(0)(0) & parts(parts.Length - 1)(0)).ToString().ToUpper()
        ElseIf parts.Length = 1 Then
            Return parts(0)(0).ToString().ToUpper()
        End If
        Return "U"
    End Function

    Protected Function GetAvatarStyle(nameObj As Object) As String
        Return "background: #f1f5f9; color: #1e293b; border: 1px solid #e2e8f0;"
    End Function

    Protected Function GetDateRange(fromObj As Object, toObj As Object) As String
        Try
            Dim dFrom As DateTime = DirectCast(fromObj, DateTime)
            Return dFrom.ToString("dd-MM-yyyy")
        Catch
            Return "N/A"
        End Try
    End Function

    Protected Function GetBalanceDisplay(receivedObj As Object, transportObj As Object, foodObj As Object) As String
        Dim received As Decimal = If(receivedObj IsNot Nothing, Convert.ToDecimal(receivedObj), 0D)
        Dim transport As Decimal = If(transportObj IsNot Nothing, Convert.ToDecimal(transportObj), 0D)
        Dim food As Decimal = If(foodObj IsNot Nothing, Convert.ToDecimal(foodObj), 0D)
        
        Dim totalExp = transport + food
        Dim balance = received - totalExp
        Dim prefix = If(balance > 0, "+", "")
        Return prefix & "₹" & Math.Abs(balance).ToString("N2")
    End Function

    Protected Function GetBalanceClass(receivedObj As Object, transportObj As Object, foodObj As Object) As String
        Dim received As Decimal = If(receivedObj IsNot Nothing, Convert.ToDecimal(receivedObj), 0D)
        Dim transport As Decimal = If(transportObj IsNot Nothing, Convert.ToDecimal(transportObj), 0D)
        Dim food As Decimal = If(foodObj IsNot Nothing, Convert.ToDecimal(foodObj), 0D)
        
        Dim totalExp = transport + food
        Dim balance = received - totalExp
        If balance > 0 Then Return "money-cell balance-pos"
        If balance < 0 Then Return "money-cell balance-neg"
        Return "money-cell balance-neutral"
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

    ' Modal Save Logic
    Protected Sub BtnModalSaveEntry_Click(ByVal sender As Object, ByVal e As EventArgs) Handles BtnModalSaveEntry.Click
        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        
        Dim dateRange As String = TxtModalDateRange.Text
        Dim fromPlace As String = TxtModalFromPlace.Text
        Dim toPlace As String = TxtModalToPlace.Text
        Dim purpose As String = TxtModalPurpose.Text
        Dim transportAmount As Decimal = 0
        Dim foodAmount As Decimal = 0
        Dim amountReceived As Decimal = 0
        
        Decimal.TryParse(TxtModalExpTransportAmount.Text, transportAmount)
        Decimal.TryParse(TxtModalExpFoodAmount.Text, foodAmount)
        Decimal.TryParse(TxtModalAmtReceived.Text, amountReceived)

        ' Create record
        Attendance.LoadDataFromFile()
        
        Dim recordDate As DateTime = DateTime.Now.Date
        If Not String.IsNullOrEmpty(dateRange) Then
            If dateRange.Contains("-") Then
                DateTime.TryParse(dateRange.Split("-"c)(0).Trim(), recordDate)
            Else
                DateTime.TryParse(dateRange.Trim(), recordDate)
            End If
        End If

        Dim newRec As New AttendanceRecord With {
            .EmployeeId = userId,
            .AttendanceDate = recordDate,
            .Status = "onduty",
            .OnDutyPurpose = purpose,
            .OnDutyFromPlace = fromPlace,
            .OnDutyToPlace = toPlace,
            .ExpenseTransportAmount = transportAmount,
            .ExpenseFoodAmount = foodAmount,
            .ReimbursementAmount = amountReceived,
            .InTime = "09:00",
            .OutTime = "18:00"
        }

        Attendance.AttendanceData.Add(newRec)
        Attendance.SaveDataToFile()
        
        LoadLedgerData()
        
        ' Reset fields and close modal
        TxtModalDateRange.Text = ""
        TxtModalFromPlace.Text = ""
        TxtModalToPlace.Text = ""
        TxtModalPurpose.Text = ""
        TxtModalExpTransportAmount.Text = ""
        TxtModalExpFoodAmount.Text = ""
        TxtModalAmtReceived.Text = "0.00"
        
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "closeModal", "closeModal(); alert('On Duty entry saved!');", True)
    End Sub

    Protected Sub BtnViewRow_Click(sender As Object, e As EventArgs)
        Dim btn As Button = CType(sender, Button)
        Dim args As String() = btn.CommandArgument.Split(";"c)
        If args.Length = 2 Then
            Dim empId As String = args(0)
            Dim dateStr As String = args(1)

            Attendance.LoadDataFromFile()
            If Attendance.AttendanceData IsNot Nothing Then
                Dim record = Attendance.AttendanceData.FirstOrDefault(Function(a) a.EmployeeId = empId AndAlso a.AttendanceDate.ToString("yyyy-MM-dd") = dateStr AndAlso a.Status.ToLower() = "onduty")

                If record IsNot Nothing Then
                    DdlModalEmpSelect.ClearSelection()
                    Dim empItem As ListItem = DdlModalEmpSelect.Items.FindByValue(record.EmployeeId)
                    If empItem IsNot Nothing Then
                        empItem.Selected = True
                    Else
                        DdlModalEmpSelect.Items.Add(New ListItem(record.EmployeeId, record.EmployeeId))
                        DdlModalEmpSelect.SelectedValue = record.EmployeeId
                    End If
                    TxtModalDateRange.Text = record.AttendanceDate.ToString("yyyy-MM-dd")
                    TxtModalFromPlace.Text = record.OnDutyFromPlace
                    TxtModalToPlace.Text = record.OnDutyToPlace
                    TxtModalPurpose.Text = record.OnDutyPurpose
                    TxtModalExpTransportAmount.Text = record.ExpenseTransportAmount.ToString("0.00")
                    TxtModalExpFoodAmount.Text = record.ExpenseFoodAmount.ToString("0.00")
                    TxtModalAmtReceived.Text = record.ReimbursementAmount.ToString("0.00")

                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenModalScript", "openModal();", True)
                End If
            End If
        End If
    End Sub
    End Class


