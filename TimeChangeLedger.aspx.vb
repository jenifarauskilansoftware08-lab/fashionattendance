Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI.WebControls

Partial Public Class TimeChangeLedger
    Inherits System.Web.UI.Page

    Public Class TCLedgerRecord
        Public Property RequestNo As String
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property EmployeeRole As String
        Public Property PhotoPath As String
        Public Property TCDate As String
        Public Property AttType As String
        Public Property CurrentTimes As String
        Public Property NewTimes As String
        Public Property Reason As String
        Public Property RequestedOn As String
        Public Property ApprovedBy As String
        Public Property ApprovedByDesignation As String
        Public Property ApprovedAt As String
        Public Property Status As String
        Public Property RequestDateTime As DateTime
    End Class

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        empAttendance.LoadRequestsFromFile()

        If Not IsPostBack Then
            BindLedger()
        End If
    End Sub

    Private Sub BindLedger()
        Dim records As New List(Of TCLedgerRecord)()
        Dim allEmployees = EmployeeHelper.Load()

        ' Filter requests of type "Time Change"
        Dim query = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType.Equals("Time Change", StringComparison.OrdinalIgnoreCase))

        ' Apply Employee Filter
        If ddlFilterEmployee.SelectedValue <> "All Employees" Then
            query = query.Where(Function(r) r.EmployeeId = ddlFilterEmployee.SelectedValue)
        End If

        Dim startDate As DateTime = DateTime.MinValue
        Dim endDate As DateTime = DateTime.MaxValue

        If Not String.IsNullOrEmpty(txtFilterFromDate.Text) Then
            DateTime.TryParse(txtFilterFromDate.Text, startDate)
        End If
        If Not String.IsNullOrEmpty(txtFilterToDate.Text) Then
            DateTime.TryParse(txtFilterToDate.Text, endDate)
            endDate = endDate.Date.AddDays(1).AddTicks(-1)
        End If

        For Each req In query
            Dim reqDate As DateTime
            DateTime.TryParse(req.RequestDateTime, reqDate)

            If reqDate >= startDate AndAlso reqDate <= endDate Then
                Dim emp = allEmployees.FirstOrDefault(Function(e) e.Id = req.EmployeeId)
                
                Dim tcDate As String = "-"
                Dim attType As String = "-"
                Dim currentIn As String = "-"
                Dim currentOut As String = "-"
                Dim newIn As String = "-"
                Dim newOut As String = "-"
                Dim reason As String = "-"

                If Not String.IsNullOrEmpty(req.Details) Then
                    Try
                        Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                        For Each part In parts
                            Dim trimmedPart = part.Trim()
                            If trimmedPart.StartsWith("Date: ") Then tcDate = trimmedPart.Replace("Date: ", "").Trim()
                            If trimmedPart.StartsWith("Type: ") Then attType = trimmedPart.Replace("Type: ", "").Trim()
                            If trimmedPart.StartsWith("Current: ") Then
                                Dim curr = trimmedPart.Replace("Current: ", "").Trim()
                                If curr <> "-" Then
                                    Dim dashIdx = curr.IndexOf("-")
                                    If dashIdx > 0 Then
                                        currentIn = curr.Substring(0, dashIdx).Trim()
                                        currentOut = curr.Substring(dashIdx + 1).Trim()
                                    Else
                                        currentIn = curr
                                    End If
                                End If
                            End If
                            If part.StartsWith("New In: ") Then newIn = part.Replace("New In: ", "").Trim()
                            If part.StartsWith("New Out: ") Then newOut = part.Replace("New Out: ", "").Trim()
                            If part.StartsWith("Reason: ") Then reason = part.Replace("Reason: ", "").Trim()
                        Next
                    Catch
                        tcDate = req.Details
                    End Try
                End If

                Dim currentStr As String = currentIn
                If Not String.IsNullOrEmpty(currentOut) AndAlso currentOut <> "-" Then currentStr &= " - " & currentOut

                Dim newStr As String = newIn
                If Not String.IsNullOrEmpty(newOut) AndAlso newOut <> "-" Then newStr &= " - " & newOut

                Dim entry As New TCLedgerRecord() With {
                    .RequestNo = req.RequestNo,
                    .EmployeeId = req.EmployeeId,
                    .EmployeeName = If(emp IsNot Nothing, emp.Name, "Unknown"),
                    .EmployeeRole = If(emp IsNot Nothing, emp.Role, "-"),
                    .PhotoPath = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.PhotoPath), "https://via.placeholder.com/40", emp.PhotoPath), "https://via.placeholder.com/40"),
                    .TCDate = tcDate,
                    .AttType = attType,
                    .CurrentTimes = currentStr,
                    .NewTimes = newStr,
                    .Reason = reason,
                    .RequestedOn = FormatRequestedOn(req.RequestDateTime),
                    .ApprovedBy = If(String.IsNullOrEmpty(req.ApprovedBy), "-", req.ApprovedBy),
                    .ApprovedByDesignation = If(String.IsNullOrEmpty(req.ApprovedByDesignation), If(req.ApprovedBy <> "-", "System Admin", "-"), req.ApprovedByDesignation),
                    .ApprovedAt = FormatRequestedOn(req.ApprovedAt),
                    .Status = req.Status,
                    .RequestDateTime = reqDate
                }
                records.Add(entry)
            End If
        Next

        Dim sorted = records.OrderByDescending(Function(l) l.RequestDateTime).ToList()
        rptTimeChangeEntries.DataSource = sorted
        rptTimeChangeEntries.DataBind()

        ' Calculate Metrics
        CalculateMetrics(sorted)

        ' Update date range display
        If startDate = DateTime.MinValue AndAlso endDate = DateTime.MaxValue Then
            litDateRange.Text = "All Time"
            litDateRangeSub.Text = "Showing all records"
        Else
            Dim s = If(startDate = DateTime.MinValue, "Start", startDate.ToString("dd MMM yyyy"))
            Dim f = If(endDate = DateTime.MaxValue, "End", endDate.ToString("dd MMM yyyy"))
            litDateRange.Text = s & " - " & f
            litDateRangeSub.Text = "Filtered duration"
        End If
    End Sub

    Private Sub CalculateMetrics(data As List(Of TCLedgerRecord))
        litTotalRecords.Text = data.Count().ToString()
        litApprovedCount.Text = data.Where(Function(r) r IsNot Nothing AndAlso r.Status.Equals("Approved", StringComparison.OrdinalIgnoreCase)).Count().ToString()
        litPresentChanges.Text = data.Where(Function(r) r IsNot Nothing AndAlso r.AttType.Contains("Present")).Count().ToString()
        litAbsentChanges.Text = data.Where(Function(r) r IsNot Nothing AndAlso r.AttType.Contains("Absent")).Count().ToString()
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindLedger()
    End Sub

    Protected Sub BtnViewRow_Click(sender As Object, e As EventArgs)
        Dim btn As Button = CType(sender, Button)
        Dim args As String() = btn.CommandArgument.Split(";"c)
        If args.Length = 3 Then
            Dim empId As String = args(0)
            Dim tcDateStr As String = args(1)
            Dim reqNo As String = args(2)

            empAttendance.LoadRequestsFromFile()
            Dim emps = EmployeeHelper.Load()
            Dim emp = emps.FirstOrDefault(Function(em) em.Id = empId)
            Dim empName = If(emp IsNot Nothing, emp.Name, empId)
            Dim initials = If(emp IsNot Nothing, If(String.IsNullOrEmpty(emp.Initials), empName.Substring(0, 1).ToUpper(), emp.Initials), "E")

            Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo)
            If req IsNot Nothing Then
                Dim tcDate As String = "-"
                Dim attType As String = "-"
                Dim currentIn As String = "-"
                Dim currentOut As String = "-"
                Dim newIn As String = "-"
                Dim newOut As String = "-"
                Dim reason As String = "-"

                If Not String.IsNullOrEmpty(req.Details) Then
                    Try
                        Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                        For Each part In parts
                            Dim trimmedPart = part.Trim()
                            If trimmedPart.StartsWith("Date: ") Then tcDate = trimmedPart.Replace("Date: ", "").Trim()
                            If trimmedPart.StartsWith("Type: ") Then attType = trimmedPart.Replace("Type: ", "").Trim()
                            If trimmedPart.StartsWith("Current: ") Then
                                Dim curr = trimmedPart.Replace("Current: ", "").Trim()
                                If curr <> "-" Then
                                    Dim dashIdx = curr.IndexOf("-")
                                    If dashIdx > 0 Then
                                        currentIn = curr.Substring(0, dashIdx).Trim()
                                        currentOut = curr.Substring(dashIdx + 1).Trim()
                                    Else
                                        currentIn = curr
                                    End If
                                End If
                            End If
                            If part.StartsWith("New In: ") Then newIn = part.Replace("New In: ", "").Trim()
                            If part.StartsWith("New Out: ") Then newOut = part.Replace("New Out: ", "").Trim()
                            If part.StartsWith("Reason: ") Then reason = part.Replace("Reason: ", "").Trim()
                        Next
                    Catch
                        tcDate = req.Details
                    End Try
                End If

                Dim currentStr As String = currentIn
                If Not String.IsNullOrEmpty(currentOut) AndAlso currentOut <> "-" Then currentStr &= " - " & currentOut

                Dim newStr As String = newIn
                If Not String.IsNullOrEmpty(newOut) AndAlso newOut <> "-" Then newStr &= " - " & newOut

                litModalAvatar.Text = initials
                lblModalEmpName.Text = empName
                lblModalEmpId.Text = empId
                lblModalReqNo.Text = req.RequestNo
                lblModalDate.Text = tcDate
                lblModalType.Text = attType
                lblModalRequestedOn.Text = FormatRequestedOn(req.RequestDateTime)
                lblModalCurrentTimes.Text = currentStr
                lblModalNewTimes.Text = newStr
                
                Dim approvedByStr As String = If(String.IsNullOrEmpty(req.ApprovedBy), "-", req.ApprovedBy)
                If req.ApprovedByDesignation IsNot Nothing AndAlso req.ApprovedByDesignation <> "-" Then
                    approvedByStr &= " (" & req.ApprovedByDesignation & ")"
                ElseIf req.ApprovedBy <> "-" Then
                    approvedByStr &= " (System Admin)"
                End If
                If req.ApprovedAt IsNot Nothing AndAlso req.ApprovedAt <> "-" Then
                    approvedByStr &= " at " & FormatRequestedOn(req.ApprovedAt)
                End If
                lblModalApprovedBy.Text = approvedByStr
                lblModalReason.Text = reason

                viewModalOverlay.Style("display") = "flex"
            End If
        End If
    End Sub

    Protected Function FormatRequestedOn(reqOn As Object) As String
        Dim s As String = If(reqOn IsNot Nothing, reqOn.ToString(), "")
        If String.IsNullOrEmpty(s) OrElse s = "-" Then Return "-"
        
        Dim dt As DateTime
        If DateTime.TryParse(s, dt) Then
            Return dt.ToString("dd-MM-yyyy hh:mm tt")
        End If
        Return s
    End Function

    Private Sub LoadEmployees()
        Dim employees = EmployeeHelper.Load()
        ddlFilterEmployee.Items.Clear()
        ddlFilterEmployee.Items.Add(New ListItem("All Employees", "All Employees"))
        For Each emp In employees
            ddlFilterEmployee.Items.Add(New ListItem(emp.Name, emp.Id))
        Next
    End Sub

    Protected Sub Page_Init(sender As Object, e As EventArgs) Handles Me.Init
        If Not IsPostBack Then
            LoadEmployees()
        End If
    End Sub
End Class

