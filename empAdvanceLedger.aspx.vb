Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI.WebControls

Partial Public Class empAdvanceLedger
    Inherits System.Web.UI.Page

    Public Class AdvanceLedgerRecord
        Public Property RequestNo As String
        Public Property Amount As String
        Public Property RepayPeriod As String
        Public Property Mode As String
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
        Dim records As New List(Of AdvanceLedgerRecord)()
        Dim userId As String = Session("UserId").ToString()

        ' Filter requests for current employee and type "Advance Request"
        Dim query = empAttendance.EmpRequests.Where(Function(r) r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase) AndAlso _
                                                    r.RequestType.Equals("Advance Request", StringComparison.OrdinalIgnoreCase))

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
                Dim amount As String = "-"
                Dim repay As String = "-"
                Dim mode As String = "-"
                Dim reason As String = "-"

                If Not String.IsNullOrEmpty(req.Details) Then
                    Try
                        Dim parts = req.Details.Split(New String() {", "}, StringSplitOptions.None)
                        For Each part In parts
                            Dim trimmedPart = part.Trim()
                            If trimmedPart.StartsWith("Amount: ") Then 
                                amount = trimmedPart.Replace("Amount: ", "").Trim()
                                If amount.StartsWith("?") Then amount = "₹" & amount.Substring(1)
                            End If
                            If trimmedPart.StartsWith("Repay in: ") Then repay = trimmedPart.Replace("Repay in: ", "").Trim()
                            If trimmedPart.StartsWith("Mode: ") Then mode = trimmedPart.Replace("Mode: ", "").Trim()
                            If trimmedPart.StartsWith("Reason: ") Then reason = trimmedPart.Replace("Reason: ", "").Trim()
                        Next
                    Catch
                        reason = req.Details
                    End Try
                End If

                Dim entry As New AdvanceLedgerRecord() With {
                    .RequestNo = req.RequestNo,
                    .Amount = amount,
                    .RepayPeriod = repay,
                    .Mode = mode,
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
        rptAdvanceEntries.DataSource = sorted
        rptAdvanceEntries.DataBind()

        ' Calculate Metrics
        CalculateMetrics(sorted)
    End Sub

    Private Sub CalculateMetrics(data As List(Of AdvanceLedgerRecord))
        litTotalRequests.Text = data.Count().ToString()
        
        Dim totalAmount As Decimal = 0
        Dim pendingCount As Integer = 0
        Dim rejectedCount As Integer = 0

        For Each r In data
            If r.Status.Equals("Approved", StringComparison.OrdinalIgnoreCase) Then
                Dim amtStr = r.Amount.Replace("₹", "").Replace(",", "").Trim()
                Dim amtVal As Decimal
                If Decimal.TryParse(amtStr, amtVal) Then totalAmount += amtVal
            ElseIf r.Status.Equals("Pending", StringComparison.OrdinalIgnoreCase) Then
                pendingCount += 1
            ElseIf r.Status.Equals("Rejected", StringComparison.OrdinalIgnoreCase) Then
                rejectedCount += 1
            End If
        Next

        litTotalAmount.Text = "&#8377;" & totalAmount.ToString("N2")
        litPendingCount.Text = pendingCount.ToString()
        litRejectedCount.Text = rejectedCount.ToString()
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindLedger()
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
End Class

