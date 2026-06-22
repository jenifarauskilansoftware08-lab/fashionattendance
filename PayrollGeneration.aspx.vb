Imports System.Collections.Generic
Imports System.Linq
Imports System.Globalization
Imports System.Web

Partial Public Class PayrollGeneration
    Inherits System.Web.UI.Page

        Public TotalGrossPay As Decimal = 0
    Public TotalNetPay As Decimal = 0

    ' Class to hold payroll row data
    Public Class PayrollRow
        Public Property EmployeeId As String
        Public Property Name As String
        Public Property Role As String
        Public Property Initials As String
        Public Property MonthPeriod As String
        Public Property WorkedDays As Integer
        Public Property EligibleDays As Integer
        Public Property WorkSundays As Integer
        Public Property SundaysCount As Integer
        Public Property CasualLeave As Integer
        Public Property GrossPay As Decimal
        Public Property OTHours As Decimal
        Public Property OTPay As Decimal
        Public Property SundayWorkedPay As Decimal
        Public Property EsiAmount As Decimal
        Public Property PFAmount As Decimal
        Public Property OtherDeduction As Decimal
        Public Property OtherDeductionDetails As String
        Public Property Advance As Decimal
        Public Property LossOfPay As Decimal
        Public Property CLEncashment As Decimal
        Public Property NetSalary As Decimal
        Public Property ESIEnabled As Boolean
        Public Property PFEnabled As Boolean
        Public Property HasAbsence As Boolean
        Public Property DateOfJoining As String
        Public Property BaseSalaryVal As Decimal
        Public Property Bonus As Decimal = 0
        Public Property PhotoPath As String
        Public Property IsLocked As Boolean = False
        Public Property Branch As String
        Public Property Dept As String
        Public Property DailyRate As Decimal
        Public Property HourlyRate As Decimal
        Public Property SystemAbsentDays As Integer

        Public ReadOnly Property BaseSalaryFormatted As String
            Get
                Return BaseSalaryVal.ToString("N2")
            End Get
        End Property

        Public ReadOnly Property OTHoursFormatted As String
            Get
                Return Math.Round(OTHours, 2).ToString("0.00")
            End Get
        End Property

        Public ReadOnly Property OTPayFormatted As String
            Get
                Return OTPay.ToString("N2")
            End Get
        End Property

        Public ReadOnly Property GrossPayFormatted As String
            Get
                Return GrossPay.ToString("N2")
            End Get
        End Property

        Public ReadOnly Property SundayWorkedPayFormatted As String
            Get
                Return SundayWorkedPay.ToString("N2")
            End Get
        End Property

        Public ReadOnly Property EsiAmountFormatted As String
            Get
                If Not ESIEnabled Then Return "Not Eligible"
                Return EsiAmount.ToString("N2")
            End Get
        End Property

        Public ReadOnly Property PFAmountFormatted As String
            Get
                If Not PFEnabled Then Return "Not Eligible"
                Return PFAmount.ToString("N2")
            End Get
        End Property

        Public ReadOnly Property OtherDeductionFormatted As String
            Get
                Return If(OtherDeduction > 0, OtherDeduction.ToString("N2"), "0.00")
            End Get
        End Property

        Public ReadOnly Property LossOfPayFormatted As String
            Get
                Return If(LossOfPay > 0, LossOfPay.ToString("N2"), "0.00")
            End Get
        End Property

        Public ReadOnly Property AdvanceFormatted As String
            Get
                Return If(Advance > 0, Advance.ToString("N2"), "0.00")
            End Get
        End Property

        Public ReadOnly Property NetSalaryFormatted As String
            Get
                Return NetSalary.ToString("N2")
            End Get
        End Property
    End Class

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            ' Set default month if not set
            If String.IsNullOrEmpty(txtMonthPeriod.Text) Then
                txtMonthPeriod.Text = DateTime.Now.ToString("yyyy-MM")
            End If
            BindPayrollData()
        End If
    End Sub

    Private Function TryParseJoiningDate(ByVal joinedDate As String, ByRef parsedDate As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(joinedDate) OrElse joinedDate.Trim() = "-" Then Return False

        Dim formats As String() = {
            "dd-MM-yyyy", "d-M-yyyy",
            "dd/MM/yyyy", "d/M/yyyy",
            "yyyy-MM-dd", "yyyy/MM/dd",
            "dd-MM-yyyy hh:mm tt", "dd/MM/yyyy hh:mm tt",
            "dd-MM-yyyy HH:mm", "dd/MM/yyyy HH:mm",
            "yyyy-MM-dd HH:mm"
        }

        Return DateTime.TryParseExact(joinedDate.Trim(), formats, CultureInfo.InvariantCulture, DateTimeStyles.None, parsedDate) OrElse
               DateTime.TryParse(joinedDate.Trim(), parsedDate)
    End Function

    Private Sub BindPayrollData()
        TotalGrossPay = 0
        TotalNetPay = 0
        ' Initialize data from database
        Attendance.InitializeData()

        Dim payrollList As New List(Of PayrollRow)()
        Dim selectedMonthVal As String = txtMonthPeriod.Text ' YYYY-MM
        Dim displayMonth As String = ""
        Dim targetYear As Integer = DateTime.Now.Year
        Dim targetMonth As Integer = DateTime.Now.Month

        If Not String.IsNullOrEmpty(selectedMonthVal) Then
            Dim dt As DateTime
            If DateTime.TryParseExact(selectedMonthVal, "yyyy-MM", CultureInfo.InvariantCulture, DateTimeStyles.None, dt) Then
                displayMonth = dt.ToString("MMM yyyy").ToUpper()
                targetYear = dt.Year
                targetMonth = dt.Month
            End If
        End If

        If String.IsNullOrEmpty(displayMonth) Then
            displayMonth = DateTime.Now.ToString("MMM yyyy").ToUpper()
        End If

        Dim daysInMonth As Integer = DateTime.DaysInMonth(targetYear, targetMonth)
        Dim holidaysList = Holidays.GetSharedHolidays()

        ' Calculate working days in month (excluding Sundays and Unpaid Holidays)
        Dim workingDaysInMonth As Integer = 0

        ' Note: We check month/emp status inside the loop now for individual locking
        For d As Integer = 1 To daysInMonth
            Dim dDate As New DateTime(targetYear, targetMonth, d)
            Dim isSunday As Boolean = (dDate.DayOfWeek = DayOfWeek.Sunday)
            Dim holiday = holidaysList.FirstOrDefault(Function(h) dDate >= h.StartDate.Date AndAlso dDate <= h.EndDate.Date)

            If Not isSunday Then
                If holiday Is Nothing OrElse holiday.IsPaid Then
                    workingDaysInMonth += 1
                End If
            End If
        Next

        ' Update display with actual working days count
        lblPageDescription.Text = "Auto-calculating based on " & workingDaysInMonth & " Eligible Working Days."

        ' Get branch filter from Site.Master (cookie)
        Dim branchFilter As String = BranchHelper.GetBranch(Request)
        Dim liveEmployees As List(Of Employee) = Attendance.Employees

        ' Filter by branch if needed
        liveEmployees = BranchHelper.FilterEmployeesByBranch(liveEmployees, branchFilter)

        Dim payrollMonthEnd As New DateTime(targetYear, targetMonth, daysInMonth)
        liveEmployees = liveEmployees.FindAll(Function(e)
                                                  Dim joinedDate As DateTime
                                                  If Not TryParseJoiningDate(e.JoinedDate, joinedDate) Then
                                                      Return True
                                                  End If

                                                  Return joinedDate.Date <= payrollMonthEnd.Date
                                              End Function)

        ' Apply search filter if present
        If txtSearch IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtSearch.Text) Then
            Dim searchVal = txtSearch.Text.ToLower().Trim()
            liveEmployees = liveEmployees.FindAll(Function(e)
Dim nameMatch = e.Name IsNot Nothing AndAlso e.Name.ToLower().Contains(searchVal)
                                                      Dim idMatch = e.OfficialId IsNot Nothing AndAlso e.OfficialId.ToLower().Contains(searchVal)
                                                      Return nameMatch OrElse idMatch
                                                  End Function)
        End If

        ' Load global statutory rules (ESI % and PF %)
        Dim rules = StatutoryRulesHelper.Load()

        ' Generate rows based on filtered employees
        For Each emp In liveEmployees
            ' Fetch relevant attendance records for the month
            Dim monthlyRecords = Attendance.AttendanceData.Where(Function(a) _
                a.EmployeeId = emp.Id AndAlso
                a.AttendanceDate.Year = targetYear AndAlso
                a.AttendanceDate.Month = targetMonth).ToList()

            Dim result = PayrollCalculator.Calculate(emp, targetYear, targetMonth, monthlyRecords, rules, holidaysList)

            ' Convert PayrollResult to PayrollRow (or use PayrollResult directly if possible)
            ' For now, keeping the PayrollRow local class for compatibility with the Repeater Eval if needed
            ' but I can actually just bind PayrollResult objects too.
            Dim row As New PayrollRow With {
                .EmployeeId = result.EmployeeId,
                .Name = result.Name,
                .Role = result.Role,
                .Initials = result.Initials,
                .MonthPeriod = result.PeriodDisplay,
                .EligibleDays = result.EligibleDays,
                .WorkedDays = result.WorkedDays,
                .WorkSundays = result.WorkSundays,
                .SundaysCount = result.SundaysCount,
                .CasualLeave = result.CasualLeave,
                .GrossPay = result.GrossPay,
                .Bonus = result.Bonus,
                .OTHours = result.OTHours,
                .OTPay = result.OTPay,
                .SundayWorkedPay = result.SundayWorkedPay,
                .EsiAmount = result.EsiAmount,
                .PFAmount = result.PFAmount,
                .OtherDeduction = result.OtherDeduction,
                .OtherDeductionDetails = result.OtherDeductionDetails,
                .Advance = result.Advance,
                .LossOfPay = result.LossOfPay,
                .CLEncashment = result.CLEncashment,
                .NetSalary = result.NetSalary,
                .ESIEnabled = result.ESIEnabled,
                .PFEnabled = result.PFEnabled,
                .HasAbsence = (result.LossOfPay > 0),
                .DateOfJoining = If(String.IsNullOrEmpty(emp.JoinedDate), "-", emp.JoinedDate),
                .BaseSalaryVal = result.BaseSalaryVal,
                .PhotoPath = GetValidPhotoPath(result.PhotoPath),
                .Branch = result.Branch,
                .Dept = result.Department,
                .DailyRate = result.DailyRate,
                .HourlyRate = result.HourlyRate,
                .SystemAbsentDays = result.SystemAbsentDays,
                .IsLocked = result.IsLocked
            }

            TotalGrossPay += row.GrossPay
            TotalNetPay += row.NetSalary
            payrollList.Add(row)
        Next

        rptPayroll.DataSource = payrollList
        rptPayroll.DataBind()
    End Sub

    ' Helper for Repeater: Avatar Background Color
    Protected Function GetAvatarBgColor(ByVal initials As String) As String
        If String.IsNullOrEmpty(initials) Then Return "#f1f5f9"
        Dim colors As String() = {"#eff6ff", "#fdf2f2", "#f0fdf4", "#fffbeb", "#faf5ff"}
        Dim index As Integer = Math.Abs(initials.GetHashCode()) Mod colors.Length
        Return colors(index)
    End Function

    ' Helper for Repeater: Avatar Text Color
    Protected Function GetAvatarTextColor(ByVal initials As String) As String
        If String.IsNullOrEmpty(initials) Then Return "#64748b"
        Dim colors As String() = {"#3b82f6", "#ef4444", "#10b981", "#f59e0b", "#8b5cf6"}
        Dim index As Integer = Math.Abs(initials.GetHashCode()) Mod colors.Length
        Return colors(index)
    End Function

    Private Function GetValidPhotoPath(ByVal path As String) As String
        If String.IsNullOrEmpty(path) Then Return ""
        Try
            Dim localPath = Server.MapPath("~/" & path)
            If System.IO.File.Exists(localPath) Then Return path
        Catch
        End Try
        Return ""
    End Function

    Protected Function GetAvatarStyle(ByVal initials As Object) As String
        If initials Is Nothing Then Return ""
        Dim initStr = initials.ToString()
        Return String.Format("background-color: {0}; color: {1}; font-weight: bold; display: flex; align-items: center; justify-content: center;", GetAvatarBgColor(initStr), GetAvatarTextColor(initStr))
    End Function

    Protected Function GetNetSalaryBadgeClass(ByVal netSal As Object) As String
        Dim val As Decimal = 0
        If netSal IsNot Nothing AndAlso Decimal.TryParse(netSal.ToString(), val) Then
            If val < 0 Then Return "net-amt-val negative"
            Return "net-amt-val"
        End If
        Return "net-amt-val"
    End Function

    ' Helper for Repeater: Deduction Badges
    Protected Function GetDeductionBadges(ByVal dataItem As Object) As String
        Dim row = TryCast(dataItem, PayrollRow)
        If row Is Nothing Then Return ""

        Dim badges As String = ""
        If row.ESIEnabled Then
            badges &= "<span class='badge badge-esi'>ESI</span>"
        End If
        If row.PFEnabled Then
            badges &= "<span class='badge badge-pf'>PF</span>"
        End If
        If row.HasAbsence Then
            badges &= "<span class='badge badge-abs'>ABS</span>"
        End If
        Return badges
    End Function

    Protected Sub btnExportCsv_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnExportCsv.Click
        ' Functional export logic
        Response.Clear()
        Response.Buffer = True
        Response.AddHeader("content-disposition", "attachment;filename=Payroll_" & txtMonthPeriod.Text & ".csv")
        Response.Charset = ""
        Response.ContentType = "text/csv"

        Dim sb As New System.Text.StringBuilder()
        sb.AppendLine("Employee ID,Name,Role,Base Salary,Worked Days/Eligible,Worked Sundays,Sundays Count,Casual Leave,Gross Pay,OT Pay,Sunday Worked Pay,ESI,PF,Other Deduction,Advances,Loss Of Pay,Net Salary")

        ' Need to recalculate or store list to export
        BindPayrollData() ' Refresh and rebinding list is needed if not stored in session

        Dim list = TryCast(rptPayroll.DataSource, List(Of PayrollRow))
        If list IsNot Nothing Then
            For Each row In list
                Dim csvRow = String.Format("{0},{1},{2},{3},{4},{5},{6},{7},{8},{9},{10},{11},{12},{13},{14},{15},{16}",
                    row.EmployeeId,
                    row.Name.Replace(",", ""),
                    row.Role,
                    row.BaseSalaryVal.ToString("F2"),
                    row.WorkedDays & " / " & row.EligibleDays,
                    row.WorkSundays,
                    row.SundaysCount,
                    row.CasualLeave,
                    row.GrossPay.ToString("F2"),
                    row.OTPay.ToString("F2"),
                    row.SundayWorkedPay.ToString("F2"),
                    row.EsiAmount.ToString("F2"),
                    row.PFAmount.ToString("F2"),
                    row.OtherDeduction.ToString("F2"),
                    row.Advance.ToString("F2"),
                    row.LossOfPay.ToString("F2"),
                    row.NetSalary.ToString("F2"))
                sb.AppendLine(csvRow)
            Next
        End If

        Response.Output.Write(sb.ToString())
        Response.Flush()
        Response.End()
    End Sub



    Protected Sub btnGenerateLedger_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnGenerateLedger.Click
        ' Check if it was a row-level click (individual) or top-level (all)
        Dim btn = TryCast(sender, LinkButton)
        Dim targetEmpId As String = ""
        If btn IsNot Nothing AndAlso Not String.IsNullOrEmpty(btn.CommandArgument) Then
            targetEmpId = btn.CommandArgument
        End If

        ' Finalize target
        Dim selectedMonthVal As String = txtMonthPeriod.Text
        Dim targetYear As Integer = DateTime.Now.Year
        Dim targetMonth As Integer = DateTime.Now.Month
        If Not String.IsNullOrEmpty(selectedMonthVal) Then
            Dim dt As DateTime
            If DateTime.TryParseExact(selectedMonthVal, "yyyy-MM", CultureInfo.InvariantCulture, DateTimeStyles.None, dt) Then
                targetYear = dt.Year
                targetMonth = dt.Month
            End If
        End If

        PayrollStatusHelper.Finalize(targetYear, targetMonth, "Admin", targetEmpId)

        BindPayrollData()
        ' Show success popup
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "success", "showSuccessModal();", True)
    End Sub

    Protected Sub txtMonthPeriod_TextChanged(ByVal sender As Object, ByVal e As EventArgs)
        BindPayrollData()
    End Sub

    Protected Function GetViewScript(ByVal rowObj As Object) As String
        Dim row = TryCast(rowObj, PayrollRow)
        If row Is Nothing Then Return ""
        Return String.Format("showPayslip(this, '{0}', '{1}', '{2}', '{3}', '{4}', '{5}', '{6}', '{7}', '{8}', '{9}', '{10}', '{11}', '{12}', '{13}', '{14}', '{15}', '{16}')",
            row.Name.Replace("'", "\'"),
            row.Role.Replace("'", "\'"),
            row.MonthPeriod.Replace("'", "\'"),
            row.BaseSalaryFormatted,
            row.OTPayFormatted,
            row.SundayWorkedPayFormatted,
            row.GrossPayFormatted,
            row.LossOfPayFormatted,
            row.EsiAmountFormatted,
            row.PFAmountFormatted,
            row.AdvanceFormatted,
            row.OtherDeductionFormatted,
            row.NetSalaryFormatted,
            row.Branch.Replace("'", "\'"),
            row.Dept.Replace("'", "\'"),
            row.Bonus.ToString("F2"),
            row.CLEncashment.ToString("F2"))
    End Function

    Protected Function GetEditScript(ByVal rowObj As Object) As String
        Dim row = TryCast(rowObj, PayrollRow)
        If row Is Nothing Then Return ""

        Dim rules = StatutoryRulesHelper.Load()

        Return String.Format("openEditModal('{0}', '{1}', '{2}', '{3}', '{4}', '{5}', '{6}', '{7}', '{8}', '{9}', '{10}', '{11}', '{12}', '{13}', '{14}', '{15}', '{16}', '{17}', '{18}', {19}, {20}, {21}, {22}, '{23}', '{24}', {25}, {26})",
            row.EmployeeId,
            row.Name.Replace("'", "\'"),
            row.Bonus.ToString("F2"),
            row.OtherDeduction.ToString("F2"),
            row.Advance.ToString("F2"),
            row.OTHours.ToString("F1"),
            row.WorkedDays,
            row.EligibleDays,
            row.WorkSundays,
            row.SundaysCount,
            row.CasualLeave,
            row.GrossPayFormatted,
            row.OTPayFormatted,
            row.SundayWorkedPayFormatted,
            row.EsiAmountFormatted,
            row.PFAmountFormatted,
            row.LossOfPayFormatted,
            row.NetSalaryFormatted,
            row.BaseSalaryVal.ToString("F2"),
            row.ESIEnabled.ToString().ToLower(),
            row.PFEnabled.ToString().ToLower(),
            rules.EsiEmployeeRate,
            rules.PfEmployeeRate,
            row.DailyRate.ToString("F2"),
            row.HourlyRate.ToString("F2"),
            row.SystemAbsentDays,
            row.CLEncashment.ToString("F2"))
    End Function

    Protected Function GetOtherDeductionDetailsAttr(ByVal detailsObj As Object) As String
        Dim details = If(detailsObj Is Nothing, "", Convert.ToString(detailsObj))
        If String.IsNullOrWhiteSpace(details) Then
            details = "No approved late / permission / half-day deduction"
        End If

        Return HttpUtility.HtmlAttributeEncode(details)
    End Function

    Protected Sub btnSaveEdit_Click(ByVal sender As Object, ByVal e As EventArgs)
        Dim empId = hfEditEmpId.Value
        
        Dim targetYear As Integer = DateTime.Now.Year
        Dim targetMonth As Integer = DateTime.Now.Month
        Dim selectedMonthStr As String = txtMonthPeriod.Text
        If Not String.IsNullOrEmpty(selectedMonthStr) Then
            Dim dt As DateTime
            If DateTime.TryParseExact(selectedMonthStr, "yyyy-MM", CultureInfo.InvariantCulture, DateTimeStyles.None, dt) Then
                targetYear = dt.Year
                targetMonth = dt.Month
            End If
        End If

        Dim ov As New PayrollOverride With {
            .EmployeeId = empId,
            .Year = targetYear,
            .Month = targetMonth
        }

        Dim valBonus, valOther, valAdvance, valOt, valWorked, valSun, valCL As Decimal
        If Decimal.TryParse(txtEditBonus.Text, valBonus) Then ov.Bonus = valBonus
        If Decimal.TryParse(txtEditOtherDed.Text, valOther) Then ov.OtherDeductions = valOther
        If Decimal.TryParse(txtEditAdvance.Text, valAdvance) Then ov.AdvanceOverride = valAdvance

        If Decimal.TryParse(txtEditOtHours.Text, valOt) Then ov.OTHoursOverride = valOt Else ov.OTHoursOverride = Nothing
        If Decimal.TryParse(txtEditWorkedDays.Text, valWorked) Then ov.WorkedDaysOverride = valWorked Else ov.WorkedDaysOverride = Nothing
        If Decimal.TryParse(txtEditWorkSundays.Text, valSun) Then ov.WorkSundaysOverride = valSun Else ov.WorkSundaysOverride = Nothing
        If Decimal.TryParse(txtEditCL.Text, valCL) Then ov.CasualLeaveOverride = valCL Else ov.CasualLeaveOverride = Nothing

        PayrollOverrideHelper.UpdateOverride(ov)
        
        BindPayrollData()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseEdit", "closeEditModal();", True)
    End Sub

    Protected Function GetNoRecordsRow() As String
        If rptPayroll.Items.Count = 0 Then
            Return "<tr><td colspan='18' style='text-align:center;padding:40px;color:#94a3b8;font-weight:500;background:#fcfcfc;'><i class='fas fa-search' style='display:block;font-size:2rem;margin-bottom:12px;opacity:0.3;'></i>No employees found matching your search.</td></tr>"
        End If
        Return ""
    End Function
End Class



