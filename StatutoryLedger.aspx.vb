Imports System
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Linq

Public Class StatutoryLedger
    Inherits System.Web.UI.Page

    Public Class StatutoryRow
        Public Property EmployeeName As String
        Public Property ReferenceNumber As String
        Public Property EmployeeShareFormatted As String
        Public Property EmployerShareFormatted As String
        Public Property TotalFormatted As String
        Public Property EmployeeShare As Decimal
        Public Property EmployerShare As Decimal
        Public Property Total As Decimal
    End Class

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            Attendance.InitializeData()
            
            ddlMonth.Items.Clear()
            Dim currentMonth As DateTime = DateTime.Now
            ddlMonth.Items.Add(New ListItem(currentMonth.ToString("MMMM yyyy"), currentMonth.ToString("yyyy-MM")))
            ddlMonth.Items.Add(New ListItem(currentMonth.AddMonths(-1).ToString("MMMM yyyy"), currentMonth.AddMonths(-1).ToString("yyyy-MM")))
            
            UpdateDateRange()
            BindData()
        End If
    End Sub

    Protected Sub ddlMonth_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlMonth.SelectedIndexChanged
        UpdateDateRange()
        BindData()
    End Sub

    Private Sub UpdateDateRange()
        Dim targetYear As Integer = DateTime.Now.Year
        Dim targetMonth As Integer = DateTime.Now.Month

        If ddlMonth.SelectedIndex > -1 Then
            Dim dt As DateTime
            If DateTime.TryParseExact(ddlMonth.SelectedValue, "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                targetYear = dt.Year
                targetMonth = dt.Month
            End If
        End If

        Dim firstDayDate As New Date(targetYear, targetMonth, 1)
        txtFromDate.Text = firstDayDate.ToString("dd-MM-yyyy")

        Dim lastDayDate As New Date(targetYear, targetMonth, Date.DaysInMonth(targetYear, targetMonth))
        txtToDate.Text = lastDayDate.ToString("dd-MM-yyyy")
    End Sub

    Private Sub BindData()
        Dim targetYear As Integer = DateTime.Now.Year
        Dim targetMonth As Integer = DateTime.Now.Month

        If ddlMonth.SelectedIndex > -1 Then
            Dim dt As DateTime
            If DateTime.TryParseExact(ddlMonth.SelectedValue, "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                targetYear = dt.Year
                targetMonth = dt.Month
            End If
        End If
        
        Dim daysInMonth As Integer = Date.DaysInMonth(targetYear, targetMonth)

        Dim esiData As New List(Of StatutoryRow)()
        Dim pfData As New List(Of StatutoryRow)()

        Dim totalEsiEmployee As Decimal = 0D
        Dim totalEsiEmployer As Decimal = 0D
        Dim totalPfEmployee As Decimal = 0D
        Dim totalPfEmployer As Decimal = 0D

        Dim allEmployees = EmployeeHelper.Load()
        Dim rules = StatutoryRulesHelper.Load()
        Dim holidaysList = Holidays.GetSharedHolidays()

        For Each emp In allEmployees
            If Not emp.IsESIEligible AndAlso Not emp.IsPFEligible Then Continue For

            Dim monthlyRecords = Attendance.AttendanceData.Where(Function(a) _
                a.EmployeeId = emp.Id AndAlso 
                a.AttendanceDate.Year = targetYear AndAlso 
                a.AttendanceDate.Month = targetMonth).ToList()

            Dim payResult = PayrollCalculator.Calculate(emp, targetYear, targetMonth, monthlyRecords, rules, holidaysList)
            Dim grossForStatutory As Decimal = payResult.GrossPay - payResult.Bonus
            If grossForStatutory < 0 Then grossForStatutory = 0

            If emp.IsESIEligible Then
                Dim esiEmpShare As Decimal = payResult.EsiAmount
                Dim esiEmprShare As Decimal = Math.Round(grossForStatutory * (rules.EsiEmployerRate / 100D), 2)
                Dim esiTotal As Decimal = esiEmpShare + esiEmprShare
                
                totalEsiEmployee += esiEmpShare
                totalEsiEmployer += esiEmprShare
                
                esiData.Add(New StatutoryRow With {
                    .EmployeeName = emp.Name,
                    .ReferenceNumber = "3300" & emp.OfficialId,
                    .EmployeeShareFormatted = esiEmpShare.ToString("N2", New Globalization.CultureInfo("en-IN")),
                    .EmployerShareFormatted = esiEmprShare.ToString("N2", New Globalization.CultureInfo("en-IN")),
                    .TotalFormatted = esiTotal.ToString("N2", New Globalization.CultureInfo("en-IN"))
                })
            End If

            If emp.IsPFEligible Then
                Dim pfEmpShare As Decimal = payResult.PFAmount
                Dim pfEmprShare As Decimal = Math.Round(grossForStatutory * (rules.PfEmployerRate / 100D), 2)
                Dim pfTotal As Decimal = pfEmpShare + pfEmprShare
                
                totalPfEmployee += pfEmpShare
                totalPfEmployer += pfEmprShare
                
                pfData.Add(New StatutoryRow With {
                    .EmployeeName = emp.Name,
                    .ReferenceNumber = "GN/" & emp.OfficialId,
                    .EmployeeShareFormatted = pfEmpShare.ToString("N2", New Globalization.CultureInfo("en-IN")),
                    .EmployerShareFormatted = pfEmprShare.ToString("N2", New Globalization.CultureInfo("en-IN")),
                    .TotalFormatted = pfTotal.ToString("N2", New Globalization.CultureInfo("en-IN"))
                })
            End If
        Next
        
        rptEsi.DataSource = esiData
        rptEsi.DataBind()

        rptPf.DataSource = pfData
        rptPf.DataBind()
        
        lblTotalEsiEmployee.Text = totalEsiEmployee.ToString("N2", New Globalization.CultureInfo("en-IN"))
        lblTotalEsiEmployer.Text = totalEsiEmployer.ToString("N2", New Globalization.CultureInfo("en-IN"))
        lblTotalEsiCombined.Text = (totalEsiEmployee + totalEsiEmployer).ToString("N2", New Globalization.CultureInfo("en-IN"))

        lblTotalPfEmployee.Text = totalPfEmployee.ToString("N2", New Globalization.CultureInfo("en-IN"))
        lblTotalPfEmployer.Text = totalPfEmployer.ToString("N2", New Globalization.CultureInfo("en-IN"))
        lblTotalPfCombined.Text = (totalPfEmployee + totalPfEmployer).ToString("N2", New Globalization.CultureInfo("en-IN"))
    End Sub
End Class
