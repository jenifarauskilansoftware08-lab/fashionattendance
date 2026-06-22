Imports System
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Linq
Imports System.Collections.Generic
Imports AttendanceHRSoftware
Imports System.Globalization

Partial Public Class empOTLedger
    Inherits System.Web.UI.Page




    Private Property PageIndex As Integer
        Get
            Return If(ViewState("PageIndex") Is Nothing, 0, CInt(ViewState("PageIndex")))
        End Get
        Set(value As Integer)
            ViewState("PageIndex") = value
        End Set
    End Property

    Private Property PageSize As Integer
        Get
            If ddlPageSize IsNot Nothing AndAlso Not String.IsNullOrEmpty(ddlPageSize.SelectedValue) Then
                Return Convert.ToInt32(ddlPageSize.SelectedValue)
            End If
            Return If(ViewState("PageSize") Is Nothing, 10, CInt(ViewState("PageSize")))
        End Get
        Set(value As Integer)
            ViewState("PageSize") = value
            If ddlPageSize IsNot Nothing Then
                Dim item = ddlPageSize.Items.FindByValue(value.ToString())
                If item IsNot Nothing Then
                    ddlPageSize.ClearSelection()
                    item.Selected = True
                End If
            End If
        End Set
    End Property

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            If Session("AdminId") Is Nothing Then
                If phAdminFilter IsNot Nothing Then phAdminFilter.Visible = False
            End If

            Dim now As DateTime = DateTime.Now
            If txtFilterStartDate IsNot Nothing AndAlso String.IsNullOrEmpty(txtFilterStartDate.Text) Then
                txtFilterStartDate.Text = New DateTime(now.Year, now.Month, 1).ToString("yyyy-MM-dd")
            End If
            If txtFilterEndDate IsNot Nothing AndAlso String.IsNullOrEmpty(txtFilterEndDate.Text) Then
                txtFilterEndDate.Text = New DateTime(now.Year, now.Month, DateTime.DaysInMonth(now.Year, now.Month)).ToString("yyyy-MM-dd")
            End If

            LoadLedgerData()
        End If
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        PageIndex = 0
        LoadLedgerData()
    End Sub

    Private Sub LoadLedgerData()
        Attendance.LoadDataFromFile()
        Attendance.InitializeData()
        empAttendance.LoadRequestsFromFile()

        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")

        Dim startDate As DateTime = DateTime.MinValue
        Dim endDate As DateTime = DateTime.MaxValue

        If txtFilterStartDate IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtFilterStartDate.Text) Then
            TryParseFilterDate(txtFilterStartDate.Text, startDate)
        End If
        If txtFilterEndDate IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtFilterEndDate.Text) Then
            TryParseFilterDate(txtFilterEndDate.Text, endDate)
            endDate = endDate.Date.AddDays(1).AddTicks(-1)
        End If

        Dim otRequests = (From r In empAttendance.EmpRequests
                          Where r IsNot Nothing AndAlso
                                r.EmployeeId IsNot Nothing AndAlso
                                r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase) AndAlso
                                r.RequestType IsNot Nothing AndAlso
                                r.RequestType.Trim().StartsWith("OT Reg", StringComparison.OrdinalIgnoreCase)
                          Select r).ToList()

        Dim requestOT = otRequests.Select(Function(req)
                                              Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) OrElse e.OfficialId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) OrElse e.Name.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase))
                                              Dim workDateRaw = ParseOTDateRawSafe(req.Details)
                                              Dim att = Attendance.AttendanceData.FirstOrDefault(Function(a) a IsNot Nothing AndAlso a.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso workDateRaw <> DateTime.MinValue AndAlso a.AttendanceDate.Date = workDateRaw.Date)
                                              Dim statusText = If(String.IsNullOrEmpty(req.Status), "Pending", req.Status)
                                              Dim isApproved = statusText.Equals("Approved", StringComparison.OrdinalIgnoreCase)
                                              Dim totalHoursText = If(att IsNot Nothing AndAlso IsOT(att.OutTime, att.Status, emp), TimeHelper.FormatHours(GetActualOTHours(att.InTime, att.OutTime, att.Status, emp)), ParseOTHoursSafe(req.Details))
                                              Dim payText = "-"
                                              If isApproved Then
                                                  If att IsNot Nothing AndAlso IsOT(att.OutTime, att.Status, emp) Then
                                                      payText = "?" & GetActualOTPay(att.InTime, att.OutTime, att.Status, emp)
                                                  Else
                                                      payText = "?" & GetOTPayFromHours(totalHoursText, emp)
                                                  End If
                                              End If

                                              Return New With {
                                                  .RequestNo = If(String.IsNullOrEmpty(req.RequestNo), "-", req.RequestNo),
                                                  .EmployeeId = req.EmployeeId,
                                                  .EmployeeName = If(Not String.IsNullOrEmpty(req.EmployeeName), req.EmployeeName, If(emp IsNot Nothing, emp.Name, "User")),
                                                  .EmployeeRole = If(emp IsNot Nothing, emp.Role, "Employee"),
                                                  .Initials = GetInitials(If(Not String.IsNullOrEmpty(req.EmployeeName), req.EmployeeName, If(emp IsNot Nothing, emp.Name, "User"))),
                                                  .WorkDate = If(workDateRaw = DateTime.MinValue, ParseOTDateSafe(req.Details), workDateRaw.ToString("dd-MM-yyyy")),
                                                  .WorkDateRaw = workDateRaw,
                                                  .InTime = If(att IsNot Nothing, FormatTime(att.InTime), "-"),
                                                  .OutTime = If(att IsNot Nothing, FormatTime(att.OutTime), "-"),
                                                  .TotalHours = totalHoursText,
                                                  .OTPay = payText,
                                                  .Status = statusText,
                                                  .ApprovedBy = If(isApproved AndAlso Not String.IsNullOrEmpty(req.ApprovedBy), req.ApprovedBy, "-"),
                                                  .ApprovedAt = If(isApproved AndAlso Not String.IsNullOrEmpty(req.ApprovedAt), FormatRequestedOn(req.ApprovedAt), "")
                                              }
                                          End Function).Where(Function(p)
                                                                 Dim d = CType(p.GetType().GetProperty("WorkDateRaw").GetValue(p, Nothing), DateTime)
                                                                 If d = DateTime.MinValue Then Return True
                                                                 Return d >= startDate AndAlso d <= endDate
                                                             End Function).ToList()

        Dim combined = requestOT.Cast(Of Object)().ToList()
        
        Dim sorted = combined.OrderByDescending(Function(o)
                                                   Dim pDate = o.GetType().GetProperty("WorkDateRaw").GetValue(o, Nothing)
                                                   Return If(pDate IsNot Nothing, CType(pDate, DateTime), DateTime.MinValue)
                                               End Function).ToList()

        ' Date filtering already applied above for pendingOT, and approvedOT was filtered in the query.

        Dim totalCount As Integer = sorted.Count
        Dim pageSizeVal As Integer = PageSize
        Dim totalPages As Integer = CInt(Math.Ceiling(totalCount / pageSizeVal))
        If totalPages = 0 Then totalPages = 1

        If PageIndex >= totalPages Then PageIndex = totalPages - 1
        If PageIndex < 0 Then PageIndex = 0

        Dim pagedData = sorted.Skip(PageIndex * pageSizeVal).Take(pageSizeVal).ToList()

        If rptOTEntries IsNot Nothing Then
            rptOTEntries.DataSource = pagedData
            rptOTEntries.DataBind()
        End If

        ' Update custom pager
        If lblPageIndex IsNot Nothing AndAlso btnPrev IsNot Nothing AndAlso btnNext IsNot Nothing AndAlso pnlPager IsNot Nothing Then
            lblPageIndex.Text = (PageIndex + 1).ToString()
            btnPrev.Enabled = (PageIndex > 0)
            btnNext.Enabled = (PageIndex < totalPages - 1)
            pnlPager.Visible = True
        End If

        ' Showing text
        If lblShowingRecords IsNot Nothing Then
            lblShowingRecords.Text = $"Showing {If(totalCount = 0, 0, PageIndex * pageSizeVal + 1)} to {Math.Min((PageIndex + 1) * pageSizeVal, totalCount)} of {totalCount} records"
        End If

        ' Metrics Calculation
        If litTotalRecords IsNot Nothing Then litTotalRecords.Text = sorted.Count.ToString()

        Dim totalHoursNum As Double = 0
        Dim totalPayAmount As Decimal = 0

        For Each p In sorted
            Dim hoursStr As String = If(p.GetType().GetProperty("TotalHours").GetValue(p, Nothing), "0").ToString()
            Dim payStr As String = If(p.GetType().GetProperty("OTPay").GetValue(p, Nothing), "0").ToString()

            If hoursStr.Contains("hrs") OrElse hoursStr.Contains("hr") Then
                Dim hrsVal As Double
                If Double.TryParse(hoursStr.Replace("hrs", "").Replace("hr", "").Trim(), hrsVal) Then
                    totalHoursNum += hrsVal
                End If
            ElseIf hoursStr.Contains("mins") OrElse hoursStr.Contains("min") Then
                Dim minVal As Double
                If Double.TryParse(hoursStr.Replace("mins", "").Replace("min", "").Trim(), minVal) Then
                    totalHoursNum += (minVal / 60.0)
                End If
            Else
                Dim rawVal As Double
                If Double.TryParse(hoursStr.Trim(), rawVal) Then
                    totalHoursNum += rawVal
                End If
            End If

            Dim pAmt As Decimal
            If Not String.IsNullOrEmpty(payStr) AndAlso Decimal.TryParse(payStr.Replace("₹", "").Trim(), pAmt) Then
                totalPayAmount += pAmt
            End If
        Next

        If litTotalHours IsNot Nothing Then litTotalHours.Text = Math.Round(totalHoursNum, 1).ToString()
        If litTotalPay IsNot Nothing Then litTotalPay.Text = "&#8377; " & totalPayAmount.ToString("N2")

        If litApprovedCount IsNot Nothing Then litApprovedCount.Text = sorted.Where(Function(x) x.GetType().GetProperty("Status").GetValue(x, Nothing).ToString() = "Approved").Count().ToString()

        ' Date Calculation for Metrics
        Dim diffDays = (endDate.Date - startDate.Date).Days + 1
        If startDate = DateTime.MinValue Then diffDays = 0
        If litDateRange IsNot Nothing Then litDateRange.Text = diffDays.ToString() & " Days"
        If litDateRangeSub IsNot Nothing AndAlso startDate > DateTime.MinValue AndAlso endDate < DateTime.MaxValue Then 
            litDateRangeSub.Text = startDate.ToString("dd MMM") & " - " & endDate.ToString("dd MMM yyyy")
        End If
    End Sub

    Private Function TryParseFilterDate(value As String, ByRef parsed As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(value) Then Return False

        Dim formats As String() = {"yyyy-MM-dd", "dd-MM-yyyy", "dd/MM/yyyy", "MM/dd/yyyy", "MMM dd, yyyy"}
        If DateTime.TryParseExact(value.Trim(), formats, CultureInfo.InvariantCulture, DateTimeStyles.None, parsed) Then
            parsed = parsed.Date
            Return True
        End If

        If DateTime.TryParse(value.Trim(), parsed) Then
            parsed = parsed.Date
            Return True
        End If

        Return False
    End Function

    ' Safe parsing helpers for OT Requests
    Private Function ParseOTDateSafe(details As String) As String
        Try
            If details.Contains("OT Date: ") Then
                Dim startIdx = details.IndexOf("OT Date: ") + 9
                Dim endIdx = details.IndexOf(",", startIdx)
                If endIdx = -1 Then endIdx = details.Length
                Return details.Substring(startIdx, endIdx - startIdx).Trim()
            End If
        Catch
        End Try
        Return "-"
    End Function

    Private Function ParseOTDateRawSafe(details As String) As DateTime
        Try
            If details.Contains("OT Date: ") Then
                Dim startIdx = details.IndexOf("OT Date: ") + 9
                Dim endIdx = details.IndexOf(",", startIdx)
                If endIdx = -1 Then endIdx = details.Length
                Dim dateStr = details.Substring(startIdx, endIdx - startIdx).Trim()
                Dim dt As DateTime
                Dim formats As String() = {"dd/MM/yyyy", "dd-MM-yyyy", "yyyy-MM-dd", "MM/dd/yyyy"}
                If DateTime.TryParseExact(dateStr, formats, CultureInfo.InvariantCulture, DateTimeStyles.None, dt) OrElse DateTime.TryParse(dateStr, dt) Then
                    Return dt
                End If
            End If
        Catch
        End Try
        Return DateTime.MinValue
    End Function

    Private Function ParseOTHoursSafe(details As String) As String
        Try
            If details.Contains("Total Hours: ") Then
                Dim startIdx = details.IndexOf("Total Hours: ") + 13
                Dim endIdx = details.IndexOf(",", startIdx)
                If endIdx = -1 Then endIdx = details.Length
                Return details.Substring(startIdx, endIdx - startIdx).Trim()
            End If
        Catch
        End Try
        Return "0.00"
    End Function

    Protected Function FormatTime(timeObj As Object) As String
        If timeObj Is Nothing OrElse String.IsNullOrEmpty(timeObj.ToString()) Then Return "-"
        Try
            Dim dt As DateTime
            If DateTime.TryParse(timeObj.ToString(), dt) Then
                Return dt.ToString("hh:mm tt")
            End If
        Catch
        End Try
        Return timeObj.ToString()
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

    Private Function IsOT(outTimeStr As String, emp As Global.AttendanceHRSoftware.Employee) As Boolean
        ' Status check handled in LINQ but added here for safety
        Return False
    End Function

    Private Function IsOT(outTimeStr As String, status As String, emp As Global.AttendanceHRSoftware.Employee) As Boolean
        If String.IsNullOrEmpty(outTimeStr) Then Return False
        If Not String.IsNullOrEmpty(status) AndAlso (status.ToLower() = "onduty" OrElse status.ToLower() = "on duty") Then Return False
        Try
            Dim outTime As DateTime
            If DateTime.TryParse(outTimeStr, outTime) Then
                ' Determine shift end
                Dim endH As Integer = 18
                Dim endM As Integer = 0
                If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.Shift) Then
                    Dim matches = System.Text.RegularExpressions.Regex.Matches(emp.Shift.ToUpper(), "(\d{1,2}[:.]\d{2}\s*(?:AM|PM)?)")
                    If matches.Count >= 2 Then
                        Dim dtEnd As DateTime
                        If DateTime.TryParse(matches(1).Value.Replace(".", ":"), dtEnd) Then
                            endH = dtEnd.Hour
                            endM = dtEnd.Minute
                        End If
                    End If
                End If

                Dim shiftEnd = New TimeSpan(endH, endM, 0)
                Dim outTimeOfDay = outTime.TimeOfDay
                If outTimeOfDay < New TimeSpan(6, 0, 0) Then outTimeOfDay = outTimeOfDay.Add(New TimeSpan(24, 0, 0))

                Dim diff = (outTimeOfDay - shiftEnd).TotalMinutes
                Return diff >= 45
            End If
        Catch
        End Try
        Return False
    End Function

    Private Function GetActualOTHours(inTimeStr As String, outTimeStr As String, status As String, emp As Global.AttendanceHRSoftware.Employee) As Double
        If String.IsNullOrEmpty(outTimeStr) OrElse outTimeStr = "-" Then Return 0
        If Not String.IsNullOrEmpty(status) AndAlso (status.ToLower() = "onduty" OrElse status.ToLower() = "on duty") Then Return 0
        Try
            Dim outTime As DateTime
            If DateTime.TryParse(outTimeStr, outTime) Then
                Dim endH As Integer = 18
                Dim endM As Integer = 0
                If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.Shift) Then
                    Dim matches = System.Text.RegularExpressions.Regex.Matches(emp.Shift.ToUpper(), "(\d{1,2}[:.]\d{2}\s*(?:AM|PM)?)")
                    If matches.Count >= 2 Then
                        Dim dtEnd As DateTime
                        If DateTime.TryParse(matches(1).Value.Replace(".", ":"), dtEnd) Then
                            endH = dtEnd.Hour
                            endM = dtEnd.Minute
                        End If
                    End If
                End If

                Dim shiftEnd = New TimeSpan(endH, endM, 0)
                Dim outTimeOfDay = outTime.TimeOfDay
                If outTimeOfDay < New TimeSpan(6, 0, 0) Then outTimeOfDay = outTimeOfDay.Add(New TimeSpan(24, 0, 0))

                Dim extraMinutes = (outTimeOfDay - shiftEnd).TotalMinutes
                If extraMinutes >= 45 Then 
                    ' Use full extra time if it meets the 45-min threshold ("thani 45 min" means threshold only)
                    Return extraMinutes / 60.0
                End If
            End If
        Catch
        End Try
        Return 0
    End Function

    Private Function FormatDuration(hrs As Double) As String
        If hrs <= 0 Then Return "0"
        Dim totalMinutes As Integer = CInt(Math.Round(hrs * 60))
        If totalMinutes < 60 Then
            Return totalMinutes.ToString() & " mins"
        Else
            Dim h As Integer = totalMinutes \ 60
            Dim m As Integer = totalMinutes Mod 60
            Return h.ToString() & "." & m.ToString("00") & " hrs"
        End If
    End Function

    Private Function GetActualOTPay(inTimeStr As String, outTimeStr As String, status As String, emp As Global.AttendanceHRSoftware.Employee) As String
        Dim hrs = GetActualOTHours(inTimeStr, outTimeStr, status, emp)
        Dim hrRate As Decimal = 83.33D ' Fallback for 20k salary
        If emp IsNot Nothing Then
            If emp.PerHour > 0 Then
                hrRate = emp.PerHour
            ElseIf emp.BaseSalary > 0 Then
                hrRate = (emp.BaseSalary / 30D) / 8D
            End If
        End If
        Dim totalMinutes As Integer = CInt(Math.Round(hrs * 60))
        Dim minRate As Decimal = Math.Round(hrRate / 60D, 2)
        Return (totalMinutes * minRate).ToString("N2")
    End Function

    Private Function GetOTPayFromHours(hoursText As String, emp As Global.AttendanceHRSoftware.Employee) As String
        Dim hrs As Double = 0
        If Not String.IsNullOrWhiteSpace(hoursText) Then
            Dim cleaned = hoursText.Replace("hrs", "").Replace("hr", "").Replace("hours", "").Trim()
            Double.TryParse(cleaned, hrs)
        End If

        Dim hrRate As Decimal = 83.33D
        If emp IsNot Nothing Then
            If emp.PerHour > 0 Then
                hrRate = emp.PerHour
            ElseIf emp.BaseSalary > 0 Then
                hrRate = (emp.BaseSalary / 30D) / 8D
            End If
        End If

        Return (CDec(hrs) * hrRate).ToString("N2")
    End Function

    Private Function GetInitials(name As String) As String
        If String.IsNullOrWhiteSpace(name) Then Return "U"
        Dim parts = name.Trim().Split(New Char() {" "c}, StringSplitOptions.RemoveEmptyEntries)
        If parts.Length >= 2 Then
            Return (parts(0)(0) & parts(parts.Length - 1)(0)).ToString().ToUpper()
        ElseIf parts.Length = 1 Then
            Return parts(0)(0).ToString().ToUpper()
        End If
        Return "U"
    End Function

    ' Modal Save Logic
    Protected Sub btnModalSave_Click(sender As Object, e As EventArgs) Handles btnModalSave.Click
        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        
        Dim otDateValue As String = txtModalDate.Text
        Dim otInTime As String = txtModalInTime.Text
        Dim otOutTime As String = txtModalOutTime.Text

        If String.IsNullOrEmpty(otDateValue) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "alert", "alert('Please enter a date');", True)
            Return
        End If

        Attendance.LoadDataFromFile()
        
        Dim dDate As DateTime
        DateTime.TryParse(otDateValue, dDate)

        Dim newRec As New AttendanceRecord With {
            .EmployeeId = userId,
            .AttendanceDate = dDate,
            .Status = "present",
            .InTime = otInTime,
            .OutTime = otOutTime
        }

        Attendance.AttendanceData.Add(newRec)
        Attendance.SaveDataToFile()

        LoadLedgerData()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeModal(); alert('OT Entry saved!');", True)
    End Sub

    Protected Sub ddlPageSize_SelectedIndexChanged(sender As Object, e As EventArgs)
        PageIndex = 0
        PageSize = Convert.ToInt32(ddlPageSize.SelectedValue)
        LoadLedgerData()
    End Sub

    Protected Sub btnPrev_Click(sender As Object, e As EventArgs)
        If PageIndex > 0 Then
            PageIndex -= 1
            LoadLedgerData()
        End If
    End Sub

    Protected Sub btnNext_Click(sender As Object, e As EventArgs)
        PageIndex += 1
        LoadLedgerData()
    End Sub

    End Class


