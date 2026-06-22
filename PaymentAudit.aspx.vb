Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
    Partial Public Class PaymentAudit
        Inherits System.Web.UI.Page

        '' Declare server controls as Protected WithEvents
        'Protected WithEvents lblPageTitle As Label
        'Protected WithEvents lblPageDescription As Label
        'Protected WithEvents lblFilterFrom As Label
        'Protected WithEvents txtFromDate As TextBox
        'Protected WithEvents lblFilterTo As Label
        'Protected WithEvents txtToDate As TextBox
        'Protected WithEvents lblFooterLabel As Label
        'Protected WithEvents lblFooterValue As Label

        Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
            If Not IsPostBack Then
                txtFromDate.Text = DateTime.Now.AddMonths(-1).ToString("dd-MM-yyyy")
                txtToDate.Text = DateTime.Now.ToString("dd-MM-yyyy")
                BindData()
            End If
        End Sub

        Protected Sub DateChanged(sender As Object, e As EventArgs)
            BindData()
        End Sub

        Private Sub BindData()
            Attendance.InitializeData()
            Dim allPayments = SalaryPaymentHelper.LoadAll()
            Dim fromDate As DateTime
            Dim toDate As DateTime

            If Not DateTime.TryParseExact(txtFromDate.Text, "dd-MM-yyyy", Nothing, Nothing, fromDate) Then fromDate = DateTime.MinValue
            If Not DateTime.TryParseExact(txtToDate.Text, "dd-MM-yyyy", Nothing, Nothing, toDate) Then toDate = DateTime.MaxValue

            Dim rules = StatutoryRulesHelper.Load()
            Dim holidaysList = Holidays.GetSharedHolidays()

            Dim auditList As New List(Of Object)()
            Dim grandTotal As Decimal = 0

            ' Filter based on payment date
            Dim filteredPayments = allPayments.Where(Function(p) p.PaymentDate.Date >= fromDate.Date AndAlso p.PaymentDate.Date <= toDate.Date).ToList()

            For Each p In filteredPayments
                Dim emp = Attendance.Employees.FirstOrDefault(Function(x) x.Id = p.EmployeeId)
                If emp IsNot Nothing Then
                    ' Calculate payroll details for that specific year/month
                    Dim monthlyRecords = Attendance.AttendanceData.Where(Function(a) a.EmployeeId = emp.Id AndAlso a.AttendanceDate.Year = p.Year AndAlso a.AttendanceDate.Month = p.Month).ToList()
                    Dim res = PayrollCalculator.Calculate(emp, p.Year, p.Month, monthlyRecords, rules, holidaysList)

                    auditList.Add(New With {
                        .EmployeeId = emp.Id,
                        .Name = emp.Name,
                        .Initials = emp.Initials,
                        .PhotoUrl = FormatPhotoPath(emp.PhotoPath),
                        .AvatarStyle = String.Format("background: {0}; color: {1};", GetAvatarBgColor(emp.Initials), GetAvatarTextColor(emp.Initials)),
                        .PaymentDate = p.PaymentDate,
                        .WorkedDays = res.WorkedDays,
                        .GrossPay = res.GrossPay,
                        .Deductions = res.EsiAmount + res.PFAmount + res.OtherDeduction + res.LossOfPay,
                        .Advance = res.Advance,
                        .Mode = p.PaymentChannel,
                        .Amount = p.Amount
                    })
                    grandTotal += p.Amount
                End If
            Next

            rptPayments.DataSource = auditList.OrderByDescending(Function(x) x.PaymentDate).ToList()
            rptPayments.DataBind()

            lblFooterValue.Text = "&#8377;" & grandTotal.ToString("N2", New Globalization.CultureInfo("en-IN"))
        End Sub

    Protected Function GetStaffAvatar(ByVal photoUrl As Object, ByVal avatarStyle As Object, ByVal initials As Object) As String
        Dim url As String = Convert.ToString(photoUrl)
        Dim style As String = If(avatarStyle IsNot Nothing, avatarStyle.ToString(), "")
        Dim init As String = If(initials IsNot Nothing, initials.ToString(), "")
        
        If Not String.IsNullOrEmpty(url) Then
            ' If it starts with EmployeePhotos, it's relative to root
            Dim checkPath As String = url
            If checkPath.StartsWith("/") Then checkPath = checkPath.Substring(1)
            
            Dim physicalPath As String = Server.MapPath("~/" & checkPath)
            If System.IO.File.Exists(physicalPath) Then
                Return String.Format("<img src='{0}' class='staff-photo' alt='Staff' onerror=""this.style.display='none'; this.nextElementSibling.style.display='flex';"" /><div class='avatar' style='{1}; display:none;'>{2}</div>", ResolveUrl("~/" & checkPath), style, init)
            End If
        End If

        ' Fallback to avatar div
        Return String.Format("<div class='avatar' style='{0}'>{1}</div>", style, init)
    End Function

    Private Function FormatPhotoPath(rawPath As String) As String
        If String.IsNullOrWhiteSpace(rawPath) Then Return ""

        ' If it's an absolute disk path, convert it to a relative web path filename
        If rawPath.Contains(":") OrElse rawPath.StartsWith("\\") Then
            Return "EmployeePhotos/" & System.IO.Path.GetFileName(rawPath)
        End If

        ' If it's already a relative path but needs adjustment
        If rawPath.StartsWith("~/") Then
            Return rawPath.Substring(2)
        End If

        If Not rawPath.StartsWith("EmployeePhotos/") AndAlso Not rawPath.StartsWith("/") Then
            Return "EmployeePhotos/" & rawPath
        End If

        Return rawPath
    End Function

    Protected Function GetAvatarBgColor(ByVal initials As String) As String
            If String.IsNullOrEmpty(initials) Then Return "#f1f5f9"
            Dim colors As String() = {"#eff6ff", "#fdf2f2", "#f0fdf4", "#fffbeb", "#faf5ff"}
            Dim index As Integer = Math.Abs(initials.GetHashCode()) Mod colors.Length
            Return colors(index)
        End Function

        Protected Function GetAvatarTextColor(ByVal initials As String) As String
            If String.IsNullOrEmpty(initials) Then Return "#64748b"
            Dim colors As String() = {"#3b82f6", "#ef4444", "#10b981", "#f59e0b", "#8b5cf6"}
            Dim index As Integer = Math.Abs(initials.GetHashCode()) Mod colors.Length
            Return colors(index)
        End Function

    End Class
