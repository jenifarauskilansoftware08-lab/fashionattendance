Imports System
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Collections.Generic
Imports System.Linq
Imports System.Globalization

Partial Public Class StaffFinancialReport
    Inherits System.Web.UI.Page

    ' Re-declare controls that are not being picked up by the designer
    Protected WithEvents rptFinancialReport As Global.System.Web.UI.WebControls.Repeater
    Protected WithEvents phEmptyState As Global.System.Web.UI.WebControls.PlaceHolder
    Protected WithEvents financialRegistryContainer As Global.System.Web.UI.HtmlControls.HtmlGenericControl

    Public Class FinancialReportRow
        Public Property MonthName As String
        Public Property NetSalary As Decimal
        Public Property AmountPaid As Decimal
        Public Property Deductions As Decimal
        Public Property PaymentDate As String
        Public Property PaymentMode As String

        Public Property NetSalaryFormatted As String
        Public Property AmountPaidFormatted As String
        Public Property DeductionsFormatted As String
        Public Property PaymentDateFormatted As String
    End Class

    Public Property TotalNetSalary As String = "₹0.00"
    Public Property TotalAmountPaid As String = "₹0.00"
    Public Property TotalDeductions As String = "₹0.00"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        Attendance.InitializeData()

        If Not IsPostBack Then
            PopulateEmployeeSelect()
            PopulateYearSelect()
            UpdateReportSummary()
        End If
    End Sub

    Protected Sub EmployeeSelect_SelectedIndexChanged(ByVal sender As Object, ByVal e As EventArgs)
        UpdateReportSummary()
    End Sub

    Protected Sub YearSelect_SelectedIndexChanged(ByVal sender As Object, ByVal e As EventArgs)
        UpdateReportSummary()
    End Sub

    Protected Sub PrintReportButton_Click(ByVal sender As Object, ByVal e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "PrintPage", "window.print();", True)
    End Sub

    Private Sub PopulateEmployeeSelect()
        Dim employees = EmployeeHelper.Load(True)
        EmployeeSelect.Items.Clear()
        For Each emp In employees
            EmployeeSelect.Items.Add(New ListItem(emp.Name, emp.Id))
        Next
        EmployeeSelect.Items.Insert(0, New ListItem("Select Employee", ""))
    End Sub

    Private Sub PopulateYearSelect()
        YearSelect.Items.Clear()
        Dim currentYear = DateTime.Now.Year
        ' Generate last 3 financial years
        For i As Integer = 0 To 2
            Dim startYear = currentYear - i
            Dim endYear = startYear + 1
            If DateTime.Now.Month < 4 AndAlso i = 0 Then
                startYear -= 1
                endYear -= 1
            End If
            YearSelect.Items.Add(New ListItem($"Apr {startYear} - Mar {endYear}", $"{startYear}-{endYear}"))
        Next
    End Sub

    Private Sub UpdateReportSummary()
        If EmployeeSelect Is Nothing OrElse String.IsNullOrEmpty(EmployeeSelect.SelectedValue) Then
            If rptFinancialReport IsNot Nothing Then
                rptFinancialReport.DataSource = Nothing
                rptFinancialReport.DataBind()
            End If
            If phEmptyState IsNot Nothing Then phEmptyState.Visible = True
            Return
        End If

        Dim empId = EmployeeSelect.SelectedValue
        Dim emp = EmployeeHelper.Load(True).FirstOrDefault(Function(e) e.Id = empId)
        If emp Is Nothing Then Return

        Dim yearRange = YearSelect.SelectedValue.Split("-"c)
        Dim startYear = Integer.Parse(yearRange(0))
        Dim endYear = Integer.Parse(yearRange(1))

        Dim rows As New List(Of FinancialReportRow)()
        Dim totalPayouts As Decimal = 0
        Dim totalObligations As Decimal = 0

        Dim rules = StatutoryRulesHelper.Load()
        Dim holidaysList = Holidays.GetSharedHolidays()
        Dim allPayments = SalaryPaymentHelper.LoadAll()
        Dim cultureInfo As New CultureInfo("en-IN")

        ' Financial year: April to March
        Dim months As Integer() = {4, 5, 6, 7, 8, 9, 10, 11, 12, 1, 2, 3}

        ' Access data with explicit typing to resolve LINQ ambiguity
        Dim attendanceDataList As List(Of AttendanceRecord) = Attendance.AttendanceData

        For Each m In months
            Dim targetYear = If(m >= 4, startYear, endYear)

            ' Only process months that have already occurred or are current
            Dim monthDate As New DateTime(targetYear, m, 1)
            If monthDate > DateTime.Now Then Continue For

            ' Use explicit LINQ with proper type inference
            Dim monthlyRecords = attendanceDataList.Where(Function(a) a.EmployeeId = empId AndAlso a.AttendanceDate.Year = targetYear AndAlso a.AttendanceDate.Month = m).ToList()
            Dim result = PayrollCalculator.Calculate(emp, targetYear, m, monthlyRecords, rules, holidaysList)

            Dim paidRecords = allPayments.Where(Function(p) p.EmployeeId = empId AndAlso p.Year = targetYear AndAlso p.Month = m).ToList()
            Dim amountPaid = paidRecords.Sum(Function(p) p.Amount)
            Dim lastPayment = paidRecords.OrderByDescending(Function(p) p.PaymentDate).FirstOrDefault()

            Dim row As New FinancialReportRow With {
                .MonthName = monthDate.ToString("MMM yyyy"),
                .NetSalary = result.NetSalary,
                .AmountPaid = amountPaid,
                .Deductions = result.EsiAmount + result.PFAmount + result.OtherDeduction + result.Advance + result.LossOfPay,
                .PaymentDate = If(lastPayment IsNot Nothing, lastPayment.PaymentDate.ToString("yyyy-MM-dd"), "-"),
                .PaymentMode = If(lastPayment IsNot Nothing, lastPayment.PaymentChannel, "-"),
                .NetSalaryFormatted = result.NetSalary.ToString("C", cultureInfo),
                .AmountPaidFormatted = amountPaid.ToString("C", cultureInfo),
                .DeductionsFormatted = (result.EsiAmount + result.PFAmount + result.OtherDeduction + result.Advance + result.LossOfPay).ToString("C", cultureInfo),
                .PaymentDateFormatted = If(lastPayment IsNot Nothing, lastPayment.PaymentDate.ToString("dd-MM-yyyy"), "-")
            }

            rows.Add(row)
            totalPayouts += amountPaid
            totalObligations += result.NetSalary
        Next

        ' Calculate report-wide totals
        Dim totalNet As Decimal = rows.Sum(Function(r) r IsNot Nothing AndAlso r.NetSalary)
        Dim totalPaid As Decimal = rows.Sum(Function(r) r IsNot Nothing AndAlso r.AmountPaid)
        Dim totalDeduct As Decimal = rows.Sum(Function(r) r IsNot Nothing AndAlso r.Deductions)

        TotalNetSalary = totalNet.ToString("C", cultureInfo)
        TotalAmountPaid = totalPaid.ToString("C", cultureInfo)
        TotalDeductions = totalDeduct.ToString("C", cultureInfo)

        If rptFinancialReport IsNot Nothing Then
            rptFinancialReport.DataSource = rows
            rptFinancialReport.DataBind()
        End If
        If phEmptyState IsNot Nothing Then phEmptyState.Visible = (rows.Count = 0)

        ' Update UI Labels
        If lblSummaryTitle IsNot Nothing Then lblSummaryTitle.Text = $"Financial Report for {emp.Name}"
        If lblSummarySubtitle IsNot Nothing Then lblSummarySubtitle.Text = $"Financial Year: {YearSelect.SelectedItem.Text}"

        If lblTotalPayoutsValue IsNot Nothing Then lblTotalPayoutsValue.Text = totalPayouts.ToString("C0", cultureInfo)

        ' Rough estimate of pending advances for the summary card (balance from this year)
        Dim pendingBalance = totalObligations - totalPayouts
        If lblPendingAdvancesValue IsNot Nothing Then lblPendingAdvancesValue.Text = If(pendingBalance > 0, pendingBalance.ToString("C0", cultureInfo), "₹0")

        If lblTotalPayoutsSub IsNot Nothing Then lblTotalPayoutsSub.Text = "TOTAL DISBURSED"
        If lblPayoutsStatus IsNot Nothing Then lblPayoutsStatus.Text = If(pendingBalance <= 0, "ALL CLEARED", "PARTIAL PENDING")

        If lblPendingAdvancesSub IsNot Nothing Then lblPendingAdvancesSub.Text = "PERIOD BALANCE"
        If lblPendingAdvancesStatus IsNot Nothing Then lblPendingAdvancesStatus.Text = If(pendingBalance > 0, "DUE TO EMP", "NO DUE")
    End Sub
End Class

