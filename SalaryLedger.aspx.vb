Partial Public Class SalaryLedger
    Inherits System.Web.UI.Page

    ' UI Controls (Only those not in designer)
    Protected WithEvents TxtStaffSearch As Global.System.Web.UI.WebControls.TextBox

    Public Class LedgerRow
        Public Property EmployeeId As String
        Public Property Initials As String
        Public Property AvatarStyle As String
        Public Property Name As String
        Public Property Period As String
        Public Property NetPayableFormatted As String
        Public Property TotalPaidFormatted As String
        Public Property CurrentBalanceFormatted As String
        Public Property Status As String
        Public Property PhotoUrl As String
        Public Property FullResult As PayrollResult
    End Class

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            DisburseModalOverlay.Style("display") = "none"
            Attendance.InitializeData()
            
            ' Populate Dropdowns
            DdlStaffMember.DataSource = Attendance.Employees
            DdlStaffMember.DataTextField = "Name"
            DdlStaffMember.DataValueField = "Id"
            DdlStaffMember.DataBind()
            DdlStaffMember.Items.Insert(0, New ListItem("All Staff", ""))

            DdlMonthYear.Items.Clear()
            Dim currentMonth As DateTime = DateTime.Now
            DdlMonthYear.Items.Add(New ListItem(currentMonth.ToString("MMMM yyyy"), currentMonth.ToString("yyyy-MM")))
            DdlMonthYear.Items.Add(New ListItem(currentMonth.AddMonths(-1).ToString("MMMM yyyy"), currentMonth.AddMonths(-1).ToString("yyyy-MM")))

            BindSalaryLedger()
        End If
    End Sub

    Protected Sub BindSalaryLedger()
        Dim targetYear As Integer = DateTime.Now.Year
        Dim targetMonth As Integer = DateTime.Now.Month

        If Not String.IsNullOrEmpty(DdlMonthYear.SelectedValue) Then
            Dim selectedDate As DateTime
            If DateTime.TryParseExact(DdlMonthYear.SelectedValue, "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, selectedDate) Then
                targetYear = selectedDate.Year
                targetMonth = selectedDate.Month
            End If
        End If

        Dim ledgerData As New List(Of LedgerRow)()
        Dim totalObligations As Decimal = 0D
        Dim totalPaidAmt As Decimal = 0D
        Dim statusFilter As String = DdlRecordStatus.SelectedValue

        Dim holidaysList = Holidays.GetSharedHolidays()
        Dim rules = StatutoryRulesHelper.Load()
        Dim allPayments = SalaryPaymentHelper.LoadAll()

        Dim isExitTab As Boolean = (HdnCurrentTab.Value = "exit")
        Dim baseEmployees = EmployeeHelper.Load(Not isExitTab)

        For Each emp In baseEmployees
            If Not String.IsNullOrEmpty(DdlStaffMember.SelectedValue) AndAlso emp.Id <> DdlStaffMember.SelectedValue Then
                Continue For
            End If

            If Not String.IsNullOrEmpty(TxtStaffSearch.Text) Then
                Dim searchVal = TxtStaffSearch.Text.ToLower().Trim()
                If Not emp.Name.ToLower().Contains(searchVal) AndAlso Not emp.Id.ToLower().Contains(searchVal) Then
                    Continue For
                End If
            End If

            Dim monthlyRecords = Attendance.AttendanceData.Where(Function(a) a IsNot Nothing AndAlso
                a.EmployeeId = emp.Id AndAlso 
                a.AttendanceDate.Year = targetYear AndAlso 
                a.AttendanceDate.Month = targetMonth).ToList()

            ' Use centralized calculator
            Dim result = PayrollCalculator.Calculate(emp, targetYear, targetMonth, monthlyRecords, rules, holidaysList)

            ' Only show in Salary Ledger if Payroll is Processed/Locked
            If Not result.IsLocked Then
                Continue For
            End If

            ' Get actual paid amount from records
            Dim paidVal As Decimal = allPayments.Where(Function(p) p.EmployeeId = emp.Id AndAlso p.Year = targetYear AndAlso p.Month = targetMonth).Sum(Function(p) p.Amount)
            Dim currentBal As Decimal = result.NetSalary - paidVal

            Dim currentStatus As String = "Pending"
            If paidVal > result.NetSalary Then
                currentStatus = "Excess"
            ElseIf currentBal = 0 AndAlso result.NetSalary > 0 Then
                currentStatus = "Full"
            ElseIf paidVal > 0 AndAlso currentBal > 0 Then
                currentStatus = "Partial"
            End If

            ' Filter by status if not "All"
            If statusFilter <> "All" AndAlso statusFilter <> currentStatus Then Continue For

            totalObligations += result.NetSalary
            totalPaidAmt += paidVal

            Dim periodText As String = result.PeriodDisplay
            If isExitTab AndAlso emp.RelievedDate.HasValue Then
                periodText &= " (Relieved: " & emp.RelievedDate.Value.ToString("dd-MMM-yyyy") & ")"
            End If

            Dim validPhotoUrl As String = ""
            If Not String.IsNullOrEmpty(emp.PhotoPath) Then
                Try
                    Dim photoLocalPath = Server.MapPath("~/EmployeePhotos/" & emp.PhotoPath)
                    If System.IO.File.Exists(photoLocalPath) Then
                        validPhotoUrl = "EmployeePhotos/" & emp.PhotoPath
                    End If
                Catch
                    validPhotoUrl = ""
                End Try
            End If

            ledgerData.Add(New LedgerRow With {
                .EmployeeId = result.EmployeeId,
                .Initials = result.Initials,
                .AvatarStyle = String.Format("background: {0}; color: {1};", GetAvatarBgColor(result.Initials), GetAvatarTextColor(result.Initials)),
                .Name = result.Name,
                .Period = periodText,
                .NetPayableFormatted = result.NetSalary.ToString("N2", New Globalization.CultureInfo("en-IN")),
                .TotalPaidFormatted = paidVal.ToString("N2", New Globalization.CultureInfo("en-IN")),
                .CurrentBalanceFormatted = currentBal.ToString("N2", New Globalization.CultureInfo("en-IN")),
                .Status = If(currentStatus = "Full", "Completely Paid", 
                          If(currentStatus = "Partial", "Partially Paid", 
                          If(currentStatus = "Excess", "Excess Paid", "Pending"))),
                .PhotoUrl = validPhotoUrl,
                .FullResult = result
            })
        Next

        RptLedger.DataSource = ledgerData
        RptLedger.DataBind()

        ' Update summary stats
        LblObligationsValue.Text = "&#8377;" & totalObligations.ToString("N2", New Globalization.CultureInfo("en-IN"))
        LblTotalDisbursedValue.Text = "&#8377;" & totalPaidAmt.ToString("N2", New Globalization.CultureInfo("en-IN"))
        LblOutstandingBalanceValue.Text = "&#8377;" & (totalObligations - totalPaidAmt).ToString("N2", New Globalization.CultureInfo("en-IN"))
    End Sub

    Protected Sub BtnLiveStaff_Click(ByVal sender As Object, ByVal e As EventArgs)
        HdnCurrentTab.Value = "live"
        BtnLiveStaff.CssClass = "toggle-btn active"
        BtnExitStaff.CssClass = "toggle-btn"
        LblPageTitle.Text = "Salary Management Ledger - Live Staff"
        LitObligationsLabel.Text = "Obligations (Live)"
        BindSalaryLedger()
    End Sub

    Protected Sub BtnExitStaff_Click(ByVal sender As Object, ByVal e As EventArgs)
        HdnCurrentTab.Value = "exit"
        BtnLiveStaff.CssClass = "toggle-btn"
        BtnExitStaff.CssClass = "toggle-btn active"
        LblPageTitle.Text = "Salary Management Ledger - Exit Staff"
        LitObligationsLabel.Text = "Obligations (Exit)"
        BindSalaryLedger()
    End Sub

    Protected Function GetAvatarBgColor(ByVal initials As String) As String
        Select Case initials
            Case "HF"
                Return "#eff6ff"
            Case "JD"
                Return "#fdf2f2"
            Case "JS"
                Return "#f0fdf4"
            Case "PJ"
                Return "#fffbeb"
            Case "MJ"
                Return "#faf5ff"
            Case Else
                Return "#f1f5f9"
        End Select
    End Function

    Protected Function GetAvatarStyle(ByVal styleItem As Object) As String
        Return If(styleItem IsNot Nothing, styleItem.ToString(), "")
    End Function

    Protected Function GetDisburseCall(ByVal empId As Object, ByVal pendingAmt As Object) As String
        If empId Is Nothing OrElse pendingAmt Is Nothing Then Return "return false;"
        Return String.Format("openDisburseModal(""{0}"", ""{1}""); return false;", empId.ToString().Replace("""", "\"""), pendingAmt.ToString().Replace("""", "\"""))
    End Function


    Protected Function GetAvatarTextColor(ByVal initials As String) As String
        Select Case initials
            Case "HF"
                Return "#3b82f6"
            Case "JD"
                Return "#ef4444"
            Case "JS"
                Return "#10b981"
            Case "PJ"
                Return "#f59e0b"
            Case "MJ"
                Return "#8b5cf6"
            Case Else
                Return "#64748b"
        End Select
    End Function

    Protected Function GetStaffAvatar(ByVal photoUrl As Object, ByVal avatarStyle As Object, ByVal initials As Object) As String
        Dim url As String = Convert.ToString(photoUrl)
        Dim style As String = If(avatarStyle IsNot Nothing, avatarStyle.ToString(), "")
        Dim init As String = If(initials IsNot Nothing, initials.ToString(), "")
        
        If Not String.IsNullOrEmpty(url) Then
            ' Using onerror to show the initials avatar if the image fails to load
            Return String.Format("<img src='{0}' class='staff-photo' alt='Staff Photo' onerror=""this.style.display='none'; this.nextElementSibling.style.display='flex';"" /><div class='avatar' style='{1}; display:none;'>{2}</div>", url, style, init)
        Else
            Return String.Format("<div class='avatar' style='{0}'>{1}</div>", style, init)
        End If
    End Function

    Protected Sub DdlStaffMember_SelectedIndexChanged(sender As Object, e As EventArgs) Handles DdlStaffMember.SelectedIndexChanged
        BindSalaryLedger()
    End Sub

    Protected Sub DdlMonthYear_SelectedIndexChanged(sender As Object, e As EventArgs) Handles DdlMonthYear.SelectedIndexChanged
        BindSalaryLedger()
    End Sub

    Protected Sub DdlRecordStatus_SelectedIndexChanged(sender As Object, e As EventArgs) Handles DdlRecordStatus.SelectedIndexChanged
        BindSalaryLedger()
    End Sub

    Protected Sub FilterChanged(sender As Object, e As EventArgs)
        BindSalaryLedger()
    End Sub

    Protected Sub BtnModalConfirm_Click(ByVal sender As Object, ByVal e As EventArgs) Handles BtnModalConfirm.Click
        Try
            Dim empId As String = HdnModalEmployeeId.Value
            Dim amount As Decimal = Decimal.Parse(TxtDisburseAmount.Text)
            Dim payDate As DateTime = DateTime.Parse(TxtDisburseDate.Text)
            
            Dim targetYear As Integer = DateTime.Now.Year
            Dim targetMonth As Integer = DateTime.Now.Month
            
            If Not String.IsNullOrEmpty(DdlMonthYear.SelectedValue) Then
                Dim selectedDate As DateTime
                If DateTime.TryParseExact(DdlMonthYear.SelectedValue, "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, selectedDate) Then
                    targetYear = selectedDate.Year
                    targetMonth = selectedDate.Month
                End If
            End If

            Dim payment As New SalaryPayment With {
                .EmployeeId = empId,
                .Amount = amount,
                .PaymentDate = payDate,
                .PaymentChannel = DdlPaymentChannel.SelectedValue,
                .Year = targetYear,
                .Month = targetMonth,
                .CreatedBy = "Admin"
            }

            SalaryPaymentHelper.Save(payment)

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "PaymentConfirmation", "alert('Payment recorded successfully!');", True)
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "PaymentError", "alert('Error: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try

        ' Hide the modal after confirmation
        DisburseModalOverlay.Style("display") = "none"
        BindSalaryLedger()
    End Sub

    <System.Web.Services.WebMethod()>
    Public Shared Function GetPaymentHistory(empId As String, year As Integer, month As Integer) As Object
        Try
            Dim all = SalaryPaymentHelper.LoadAll()
            Dim history = all.Where(Function(p) p.EmployeeId = empId AndAlso p.Year = year AndAlso p.Month = month).
                             OrderBy(Function(p) p.PaymentDate).
                             Select(Function(p) New With {
                                 .date = p.PaymentDate.ToString("dd/MM/yy"),
                                 .amount = p.Amount.ToString("N2", New Globalization.CultureInfo("en-IN")),
                                 .channel = p.PaymentChannel
                             }).ToList()
            Return history
        Catch ex As Exception
            Return New List(Of Object)()
        End Try
    End Function

End Class
