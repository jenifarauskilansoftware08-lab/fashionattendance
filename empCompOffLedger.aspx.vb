Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI.WebControls
Imports AttendanceHRSoftware
Imports System.Globalization

Partial Public Class empCompOffLedger
    Inherits System.Web.UI.Page

    ' ── Manual Control Declarations (no designer file) ─────────────────────
    Protected WithEvents txtStartDate As TextBox
    Protected WithEvents txtEndDate As TextBox
    Protected WithEvents ddlPageSize As DropDownList
    Protected WithEvents litTotal As Literal
    Protected WithEvents litApproved As Literal
    Protected WithEvents litPending As Literal
    Protected WithEvents litRejected As Literal
    Protected WithEvents rptCompOffLedger As Repeater
    Protected WithEvents pnlEmpty As Panel
    Protected WithEvents pnlPager As Panel
    Protected WithEvents lblPageIndex As Label
    Protected WithEvents lblPageCount As Label
    Protected WithEvents btnPrev As Button
    Protected WithEvents btnNext As Button
    Protected WithEvents lblShowingRecords As Label

    ' ── Data record class ───────────────────────────────────────────────────
    Public Class CompOffLedgerRecord
        Public Property RequestNo As String
        Public Property EmployeeName As String
        Public Property EmployeeRole As String
        Public Property Initials As String
        Public Property CompOffDate As String
        Public Property WorkedDays As String
        Public Property Reason As String
        Public Property RequestedOn As String
        Public Property Status As String
        Public Property ProcessedByInfo As String
        Public Property SortDate As DateTime
    End Class

    ' ── ViewState-backed pager state ────────────────────────────────────────
    Private Property PageIndex As Integer
        Get
            Return If(ViewState("COL_PageIndex") Is Nothing, 0, CInt(ViewState("COL_PageIndex")))
        End Get
        Set(value As Integer)
            ViewState("COL_PageIndex") = value
        End Set
    End Property

    Private Property PageSize As Integer
        Get
            If ddlPageSize IsNot Nothing AndAlso Not String.IsNullOrEmpty(ddlPageSize.SelectedValue) Then
                Return Convert.ToInt32(ddlPageSize.SelectedValue)
            End If
            Return If(ViewState("COL_PageSize") Is Nothing, 10, CInt(ViewState("COL_PageSize")))
        End Get
        Set(value As Integer)
            ViewState("COL_PageSize") = value
        End Set
    End Property

    ' ── Page events ─────────────────────────────────────────────────────────
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            Dim now As DateTime = DateTime.Now
            txtStartDate.Text = New DateTime(now.Year, now.Month, 1).ToString("yyyy-MM-dd")
            txtEndDate.Text = New DateTime(now.Year, now.Month, DateTime.DaysInMonth(now.Year, now.Month)).ToString("yyyy-MM-dd")
            LoadLedgerData()
        End If
    End Sub

    Protected Sub Filter_Changed(ByVal sender As Object, ByVal e As EventArgs)
        PageIndex = 0
        LoadLedgerData()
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

    ' ── Core data loader ────────────────────────────────────────────────────
    Private Sub LoadLedgerData()
        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().Trim(), "")

        ' Date filter bounds
        Dim startDate As DateTime = DateTime.MinValue
        Dim endDate As DateTime = DateTime.MaxValue
        Dim dtFormats As String() = {"yyyy-MM-dd", "dd-MM-yyyy", "dd/MM/yyyy", "MM/dd/yyyy"}

        If Not String.IsNullOrWhiteSpace(txtStartDate.Text) Then
            Dim d As DateTime
            If DateTime.TryParseExact(txtStartDate.Text.Trim(), dtFormats, CultureInfo.InvariantCulture, DateTimeStyles.None, d) Then
                startDate = d.Date
            End If
        End If

        If Not String.IsNullOrWhiteSpace(txtEndDate.Text) Then
            Dim d As DateTime
            If DateTime.TryParseExact(txtEndDate.Text.Trim(), dtFormats, CultureInfo.InvariantCulture, DateTimeStyles.None, d) Then
                endDate = d.Date.AddDays(1).AddSeconds(-1)
            End If
        End If

        ' Load data sources
        empAttendance.InitializeData()
        Attendance.InitializeData()

        Dim empInfo = Attendance.Employees.FirstOrDefault(Function(e) e IsNot Nothing AndAlso
                                                          String.Equals(e.Id, userId, StringComparison.OrdinalIgnoreCase))
        Dim empName As String = If(empInfo IsNot Nothing, empInfo.Name, "")
        Dim empRole As String = If(empInfo IsNot Nothing, If(empInfo.Role, If(empInfo.Designation, "Staff Member")), "Staff Member")

        Dim records As New List(Of CompOffLedgerRecord)()

        ' ── 1. Approved comp offs from AttendanceData ───────────────────────
        For Each r In Attendance.AttendanceData
            If r Is Nothing Then Continue For
            If Not String.Equals(r.EmployeeId, userId, StringComparison.OrdinalIgnoreCase) Then Continue For
            If Not String.Equals(r.Status, "compoff", StringComparison.OrdinalIgnoreCase) Then Continue For
            If r.AttendanceDate < startDate OrElse r.AttendanceDate > endDate Then Continue For

            Dim compOffDate As String = r.AttendanceDate.ToString("dd-MM-yyyy")
            Dim workedDays As String = "1 Day"
            Dim reason As String = "Comp Off"
            Dim requestedOn As String = ""
            Dim reqNo As String = If(String.IsNullOrEmpty(r.RequestNo), "CO-" & r.AttendanceDate.ToString("ddMMyy"), r.RequestNo)

            If Not String.IsNullOrEmpty(r.compoffReason) Then
                If r.compoffReason.Contains("Days: ") Then
                    workedDays = r.compoffReason.Split(New String() {"Days: "}, StringSplitOptions.None)(1).Split(","c)(0).Trim() & " Days"
                End If
                If r.compoffReason.Contains("Reason: ") Then
                    reason = r.compoffReason.Split(New String() {"Reason: "}, StringSplitOptions.None)(1).Split(","c)(0).Trim()
                End If
            End If

            Dim matchReq = empAttendance.EmpRequests.FirstOrDefault(Function(rq) rq IsNot Nothing AndAlso rq.RequestNo = reqNo)
            If matchReq IsNot Nothing Then requestedOn = matchReq.RequestDateTime

            Dim processedInfo As String = ""
            If Not String.IsNullOrEmpty(r.ApprovedBy) Then
                processedInfo = "<strong>" & Server.HtmlEncode(r.ApprovedBy) & "</strong>"
                If Not String.IsNullOrEmpty(r.ApprovedAt) Then
                    processedInfo &= "<br/><span style='color:#94a3b8;font-size:0.75rem;'>" & Server.HtmlEncode(r.ApprovedAt) & "</span>"
                End If
            End If

            records.Add(New CompOffLedgerRecord With {
                .RequestNo = reqNo,
                .EmployeeName = If(Not String.IsNullOrEmpty(empName), empName, r.EmployeeId),
                .EmployeeRole = empRole,
                .Initials = GetInitials(empName),
                .CompOffDate = compOffDate,
                .WorkedDays = workedDays,
                .Reason = reason,
                .RequestedOn = FormatDateTimeStr(requestedOn),
                .Status = "Approved",
                .ProcessedByInfo = processedInfo,
                .SortDate = r.AttendanceDate
            })
        Next

        ' ── 2. Pending / Rejected requests from EmpRequests ────────────────
        For Each r In empAttendance.EmpRequests
            If r Is Nothing Then Continue For
            If Not String.Equals(r.EmployeeId, userId, StringComparison.OrdinalIgnoreCase) Then Continue For
            If Not String.Equals(r.RequestType, "Comp Off", StringComparison.OrdinalIgnoreCase) Then Continue For

            Dim coDate As DateTime = DateTime.MinValue
            Dim coDateStr As String = "---"
            If r.Details.Contains("Leave From: ") Then
                Dim raw = r.Details.Split(New String() {"Leave From: "}, StringSplitOptions.None)(1).Split(","c)(0).Trim()
                coDateStr = raw
                DateTime.TryParse(raw, coDate)
            End If

            If coDate <> DateTime.MinValue Then
                If coDate.Date < startDate OrElse coDate.Date > endDate Then Continue For
            End If

            ' Skip already loaded as Approved
            Dim alreadyLoaded = records.Any(Function(x) String.Equals(x.RequestNo, r.RequestNo, StringComparison.OrdinalIgnoreCase))
            If alreadyLoaded Then Continue For

            Dim workedDays As String = "---"
            Dim reason As String = "Comp Off"
            If r.Details.Contains("Days: ") Then
                workedDays = r.Details.Split(New String() {"Days: "}, StringSplitOptions.None)(1).Split(","c)(0).Trim() & " Days"
            End If
            If r.Details.Contains("Reason: ") Then
                reason = r.Details.Split(New String() {"Reason: "}, StringSplitOptions.None)(1).Split(","c)(0).Trim()
            End If

            Dim reqStatus As String = If(String.IsNullOrEmpty(r.Status), "Pending", r.Status)

            Dim processedInfo As String = ""
            If reqStatus <> "Pending" AndAlso Not String.IsNullOrEmpty(r.ApprovedBy) Then
                processedInfo = "<strong>" & Server.HtmlEncode(r.ApprovedBy) & "</strong>"
                If Not String.IsNullOrEmpty(r.ApprovedAt) Then
                    processedInfo &= "<br/><span style='color:#94a3b8;font-size:0.75rem;'>" & Server.HtmlEncode(r.ApprovedAt) & "</span>"
                End If
            End If

            Dim dispName As String = If(Not String.IsNullOrEmpty(r.EmployeeName), r.EmployeeName, empName)
            records.Add(New CompOffLedgerRecord With {
                .RequestNo = r.RequestNo,
                .EmployeeName = dispName,
                .EmployeeRole = empRole,
                .Initials = GetInitials(dispName),
                .CompOffDate = coDateStr,
                .WorkedDays = workedDays,
                .Reason = reason,
                .RequestedOn = FormatDateTimeStr(r.RequestDateTime),
                .Status = reqStatus,
                .ProcessedByInfo = processedInfo,
                .SortDate = If(coDate <> DateTime.MinValue, coDate, DateTime.MinValue)
            })
        Next

        ' Sort newest first
        Dim sorted = records.OrderByDescending(Function(x) x.SortDate).ToList()

        ' Metrics — use Where().Count to avoid VB ambiguity with Count property
        Dim totalCount As Integer = sorted.Count
        litTotal.Text = totalCount.ToString()
        litApproved.Text = sorted.Where(Function(x) x.Status = "Approved").Count.ToString()
        litPending.Text = sorted.Where(Function(x) x.Status = "Pending" OrElse x.Status = "Waiting for Manager Approval").Count.ToString()
        litRejected.Text = sorted.Where(Function(x) x.Status = "Rejected").Count.ToString()

        ' Pagination
        Dim pageSizeVal As Integer = PageSize
        Dim totalPages As Integer = CInt(Math.Ceiling(totalCount / CDbl(pageSizeVal)))
        If totalPages = 0 Then totalPages = 1
        If PageIndex >= totalPages Then PageIndex = totalPages - 1
        If PageIndex < 0 Then PageIndex = 0

        Dim pagedData = sorted.Skip(PageIndex * pageSizeVal).Take(pageSizeVal).ToList()
        rptCompOffLedger.DataSource = pagedData
        rptCompOffLedger.DataBind()

        pnlEmpty.Visible = (totalCount = 0)

        If pnlPager IsNot Nothing Then
            pnlPager.Visible = True
            If lblPageIndex IsNot Nothing Then lblPageIndex.Text = (PageIndex + 1).ToString()
            If lblPageCount IsNot Nothing Then lblPageCount.Text = totalPages.ToString()
            If btnPrev IsNot Nothing Then btnPrev.Enabled = (PageIndex > 0)
            If btnNext IsNot Nothing Then btnNext.Enabled = (PageIndex < totalPages - 1)
        End If

        If lblShowingRecords IsNot Nothing Then
            Dim fromRec As Integer = If(totalCount = 0, 0, PageIndex * pageSizeVal + 1)
            Dim toRec As Integer = Math.Min((PageIndex + 1) * pageSizeVal, totalCount)
            lblShowingRecords.Text = String.Format("Showing {0} to {1} of {2} records", fromRec, toRec, totalCount)
        End If
    End Sub

    ' ── Helper functions ─────────────────────────────────────────────────────

    Private Function GetInitials(name As String) As String
        If String.IsNullOrWhiteSpace(name) Then Return "?"
        Dim parts = name.Trim().Split(New Char() {" "c}, StringSplitOptions.RemoveEmptyEntries)
        If parts.Length >= 2 Then
            Return (parts(0)(0).ToString() & parts(parts.Length - 1)(0).ToString()).ToUpper()
        ElseIf parts.Length = 1 Then
            Return parts(0)(0).ToString().ToUpper()
        End If
        Return "?"
    End Function

    Private Function FormatDateTimeStr(raw As String) As String
        If String.IsNullOrWhiteSpace(raw) OrElse raw = "---" Then Return "---"
        Try
            Dim dt As DateTime
            If DateTime.TryParse(raw, dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If
        Catch
        End Try
        Return raw
    End Function

End Class
