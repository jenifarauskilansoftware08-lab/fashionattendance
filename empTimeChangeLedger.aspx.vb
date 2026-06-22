Imports System
Imports System.Collections.Generic
Imports System.Globalization
Imports System.Linq
Imports System.Web.UI.WebControls

Partial Public Class empTimeChangeLedger
    Inherits System.Web.UI.Page

    Public Class TCLedgerRecord
        Public Property RequestNo As String
        Public Property EmployeeId As String
        Public Property EmployeeName As String
        Public Property TCDate As String
        Public Property AttType As String
        Public Property CurrentTimes As String
        Public Property NewTimes As String
        Public Property Reason As String
        Public Property RequestedOn As String
        Public Property ApprovedBy As String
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
        Dim userId As String = Session("UserId").ToString()

        ' Filter requests for current employee and type "Time Change"
        Dim query = empAttendance.EmpRequests.Where(Function(r) r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase) AndAlso
                                                    r.RequestType.Equals("Time Change", StringComparison.OrdinalIgnoreCase))

        Dim startDate As DateTime = DateTime.MinValue
        Dim endDate As DateTime = DateTime.MaxValue

        If Not String.IsNullOrEmpty(txtFilterFromDate.Text) Then
            TryParseFilterDate(txtFilterFromDate.Text, startDate)
        End If
        If Not String.IsNullOrEmpty(txtFilterToDate.Text) Then
            If TryParseFilterDate(txtFilterToDate.Text, endDate) Then
                endDate = endDate.Date.AddDays(1).AddTicks(-1)
            End If
        End If

        For Each req In query
            Dim reqDate As DateTime
            DateTime.TryParse(req.RequestDateTime, reqDate)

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

            Dim ledgerDate As DateTime
            If Not TryParseFilterDate(tcDate, ledgerDate) Then
                ledgerDate = reqDate
            End If

            If ledgerDate >= startDate AndAlso ledgerDate <= endDate Then
                Dim currentStr As String = currentIn
                If Not String.IsNullOrEmpty(currentOut) AndAlso currentOut <> "-" Then currentStr &= " - " & currentOut

                Dim newStr As String = newIn
                If Not String.IsNullOrEmpty(newOut) AndAlso newOut <> "-" Then newStr &= " - " & newOut

                Dim entry As New TCLedgerRecord() With {
                    .RequestNo = req.RequestNo,
                    .EmployeeId = req.EmployeeId,
                    .EmployeeName = req.EmployeeName,
                    .TCDate = tcDate,
                    .AttType = attType,
                    .CurrentTimes = currentStr,
                    .NewTimes = newStr,
                    .Reason = reason,
                    .RequestedOn = FormatRequestedOn(req.RequestDateTime),
                    .ApprovedBy = If(String.IsNullOrEmpty(req.ApprovedBy), "-", req.ApprovedBy),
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
        litTotalRequests.Text = sorted.Count().ToString()
        litApprovedCount.Text = sorted.Where(Function(r) r IsNot Nothing AndAlso r.Status.Equals("Approved", StringComparison.OrdinalIgnoreCase)).Count().ToString()
        litPendingCount.Text = sorted.Where(Function(r) r IsNot Nothing AndAlso r.Status.Equals("Pending", StringComparison.OrdinalIgnoreCase)).Count().ToString()
        litRejectedCount.Text = sorted.Where(Function(r) r IsNot Nothing AndAlso r.Status.Equals("Rejected", StringComparison.OrdinalIgnoreCase)).Count().ToString()
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindLedger()
    End Sub

    Private Function TryParseFilterDate(value As String, ByRef parsed As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(value) Then Return False

        Dim formats As String() = {"yyyy-MM-dd", "dd-MM-yyyy", "dd/MM/yyyy", "MM/dd/yyyy", "MMM dd, yyyy", "MMM d, yyyy"}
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

    Protected Function FormatRequestedOn(reqOn As Object) As String
        Dim s As String = If(reqOn IsNot Nothing, reqOn.ToString(), "")
        If String.IsNullOrEmpty(s) OrElse s = "-" Then Return "-"

        Dim dt As DateTime
        If DateTime.TryParse(s, dt) Then
            Return dt.ToString("dd-MM-yyyy hh:mm tt")
        End If
        Return s
    End Function
End Class

