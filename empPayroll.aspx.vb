Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI
Imports System.Web.Script.Serialization
Imports System.IO
Imports System.Web.UI.WebControls
Imports System.Web.UI.HtmlControls
Imports AttendanceHRSoftware

Partial Public Class empPayroll
    Inherits System.Web.UI.Page

    Protected Property IsESIEligible As Boolean = False
    Protected Property IsPFEligible As Boolean = False

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        ' Wire up event manually if btnRefresh is found
        Dim btnRefresh = FindControlRecursive(Me, "btnRefresh")
        if btnRefresh IsNot Nothing Then
            AddHandler DirectCast(btnRefresh, LinkButton).Click, AddressOf btnRefresh_Click
        End If

        If Not IsPostBack Then
            LoadPayrollData()
        End If
    End Sub

    Private Function FindControlRecursive(ByVal root As Control, ByVal id As String) As Control
        If root.ID = id Then Return root
        For Each child As Control In root.Controls
            Dim found = FindControlRecursive(child, id)
            If found IsNot Nothing Then Return found
        Next
        Return Nothing
    End Function

    Private Sub LoadPayrollData()
        Try
            Attendance.InitializeData()
            Dim userId As String = Session("UserId").ToString()
            Dim emp = Attendance.Employees.FirstOrDefault(Function(x) x.Id.Equals(userId, StringComparison.OrdinalIgnoreCase))

            If emp IsNot Nothing Then
                ' Load History
                LoadHistory(userId)
            End If
        Catch ex As Exception
            ' Log error
        End Try
    End Sub

    Private Sub LoadHistory(userId As String)
        Try
            Dim emp = Attendance.Employees.FirstOrDefault(Function(x) x.Id.Equals(userId, StringComparison.OrdinalIgnoreCase))
            If emp Is Nothing Then Return

            IsESIEligible = emp.IsESIEligible
            IsPFEligible = emp.IsPFEligible

            Dim rules = StatutoryRulesHelper.Load()
            Dim holidaysList = Holidays.GetSharedHolidays()
            Dim historyList As New List(Of PayrollResult)()

            ' Load history for the last 6 months (including current)
            For i As Integer = 0 To 5
                Dim targetDate = DateTime.Now.AddMonths(-i)
                Dim targetYear = targetDate.Year
                Dim targetMonth = targetDate.Month

                Dim monthlyRecords = Attendance.AttendanceData.Where(Function(a) _
                a.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase) AndAlso
                a.AttendanceDate.Year = targetYear AndAlso
                a.AttendanceDate.Month = targetMonth).ToList()

                Dim result = PayrollCalculator.Calculate(emp, targetYear, targetMonth, monthlyRecords, rules, holidaysList)

                ' Add to history only if it is finalized (generated) by admin
                If result.IsLocked Then
                    historyList.Add(result)
                End If
            Next

            Dim rptSalaryHistory = TryCast(FindControlRecursive(Me, "rptSalaryHistory"), Repeater)
            Dim divNoData = TryCast(FindControlRecursive(Me, "divNoData"), HtmlControl)

            If historyList.Any() Then
                if rptSalaryHistory IsNot Nothing Then
                    rptSalaryHistory.DataSource = historyList
                    rptSalaryHistory.DataBind()
                End If
                If divNoData IsNot Nothing Then divNoData.Visible = False
            Else
                If divNoData IsNot Nothing Then divNoData.Visible = True
            End If
        Catch ex As Exception
            Dim divNoData = TryCast(FindControlRecursive(Me, "divNoData"), HtmlControl)
            If divNoData IsNot Nothing Then divNoData.Visible = True
        End Try
    End Sub

    Protected Sub btnRefresh_Click(sender As Object, e As EventArgs)
        LoadPayrollData()
    End Sub

    Protected Function GetViewScript(ByVal rowObj As Object) As String
        Dim row = TryCast(rowObj, PayrollResult)
        If row Is Nothing Then Return ""
        Return String.Format("showPayslip(this, '{0}', '{1}', '{2}', '{3}', '{4}', '{5}', '{6}', '{7}', '{8}', '{9}', '{10}', '{11}', '{12}', '{13}', '{14}', '{15}', '{16}')",
        row.Name.Replace("'", "\'"),
        row.Role.Replace("'", "\'"),
        row.PeriodDisplay.Replace("'", "\'"),
        row.BaseSalaryVal.ToString("N2"),
        row.OTPay.ToString("N2"),
        row.SundayWorkedPay.ToString("N2"),
        row.GrossPay.ToString("N2"),
        row.LossOfPay.ToString("N2"),
        If(row.ESIEnabled, row.EsiAmount.ToString("N2"), "Not Eligible"),
        If(row.PFEnabled, row.PFAmount.ToString("N2"), "Not Eligible"),
        row.Advance.ToString("N2"),
        row.OtherDeduction.ToString("N2"),
        row.NetSalary.ToString("N2"),
        row.Branch.Replace("'", "\'"),
        row.Department.Replace("'", "\'"),
        row.Bonus.ToString("N2"),
        row.CLEncashment.ToString("N2"))
    End Function

    Public Class PaymentRecord
        Public Property PaymentId As String
        Public Property EmployeeId As String
        Public Property Year As Integer
        Public Property Month As Integer
        Public Property Amount As Decimal
        Public Property PaymentDate As String
        Public Property PaymentChannel As String
        Public Property CreatedBy As String
    End Class
End Class
