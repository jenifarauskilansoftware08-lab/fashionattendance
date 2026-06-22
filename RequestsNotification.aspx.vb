Imports System
Imports System.Collections.Generic
Imports System.Linq

Partial Public Class RequestsNotification
    Inherits System.Web.UI.Page

    Protected litHalfDayCount As Literal
    Protected litCompOffCount As Literal

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        ' Check login - should be Admin
        Dim isAuthorized As Boolean = False
        
        If Session("AdminId") IsNot Nothing Then
            isAuthorized = True
        ElseIf Session("UserId") IsNot Nothing AndAlso UserHelper.IsAdmin(Session("UserId").ToString()) Then
            isAuthorized = True
        End If
        
        If Not isAuthorized Then
            Response.Redirect("Dashboard.aspx")
            Return
        End If

        If Not IsPostBack Then
            LoadCounts()
        End If
    End Sub

    Private Sub LoadCounts()
        Try
            ' Refresh data from files
            empAttendance.InitializeData()

            ' Get current user for stage-based filtering
            Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), 
                                          If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

            Dim missedPending = 0
            Dim permPending = 0
            Dim leavePending = 0
            Dim ondutyPending = 0
            Dim latePending = 0
            Dim otPending = 0
            Dim tcPending = 0 ' Time Change
            Dim advPending = 0 ' Advance Request
            Dim halfDayPending = 0
            Dim compOffPending = 0

            ' Check Missed Log Requests — use stage-level check, not overall status
            For Each r In empAttendance.MissedLogRequests
                If IsMissedLogPending(r, currentUserId) Then
                    missedPending += 1
                End If
            Next

            ' Check Other Requests
            For Each r In empAttendance.EmpRequests
                If IsUserActionPending(r, currentUserId) Then
                    Select Case r.RequestType
                        Case "Permission" : permPending += 1
                        Case "Leave"
                            If r.Details IsNot Nothing AndAlso r.Details.Contains("Type: Half Day") Then
                                halfDayPending += 1
                            Else
                                leavePending += 1
                            End If
                        Case "Onduty" : ondutyPending += 1
                        Case "Late Arrival" : latePending += 1
                        Case "OT Reg" : otPending += 1
                        Case "Time Change" : tcPending += 1
                        Case "Advance Request" : advPending += 1
                        Case "Half Day" : halfDayPending += 1
                        Case "Comp Off" : compOffPending += 1
                    End Select
                End If
            Next

            litMissedCount.Text = missedPending.ToString()
            litPermCount.Text = permPending.ToString()
            litLeaveCount.Text = leavePending.ToString()
            litOnDutyCount.Text = ondutyPending.ToString()
            litLateCount.Text = latePending.ToString()
            litOTCount.Text = otPending.ToString()
            litTCCount.Text = tcPending.ToString()
            litAdvCount.Text = advPending.ToString()
            litHalfDayCount.Text = halfDayPending.ToString()
            litCompOffCount.Text = compOffPending.ToString()

        Catch ex As Exception
            litMissedCount.Text = "0"
            litPermCount.Text = "0"
            litLeaveCount.Text = "0"
            litOnDutyCount.Text = "0"
            litLateCount.Text = "0"
            litOTCount.Text = "0"
            litTCCount.Text = "0"
            litAdvCount.Text = "0"
            litHalfDayCount.Text = "0"
            litCompOffCount.Text = "0"
        End Try
    End Sub

    ''' <summary>
    ''' Stage-aware pending check for MissedLogRequest only.
    ''' Unlike IsUserActionPending, this does NOT short-circuit on overall Status=Approved.
    ''' Instead it checks whether the current user's OWN stage is still pending.
    ''' </summary>
    Private Function IsMissedLogPending(r As MissedLogRequest, userId As String) As Boolean
        Try
            ' Already fully rejected or approved — no action possible
            If r.Status = "Rejected" OrElse r.Status = "Approved" Then Return False

            ' Map userId to their stage and check if that stage is still Pending
            Select Case userId.ToLower().Trim()
                Case "peter"
                    Return String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending"
                Case "hrfdyl"
                    Return String.IsNullOrEmpty(r.Stage2Status) OrElse r.Stage2Status = "Pending"
                Case "divya28k"
                    Return String.IsNullOrEmpty(r.Stage3Status) OrElse r.Stage3Status = "Pending"
                Case "gopal28k"
                    Return String.IsNullOrEmpty(r.Stage4Status) OrElse r.Stage4Status = "Pending"
                Case "rajafdyl"
                    Return String.IsNullOrEmpty(r.Stage5Status) OrElse r.Stage5Status = "Pending"
                Case Else
                    ' Generic admin — show if overall still Pending
                    Return r.Status = "Pending" OrElse String.IsNullOrEmpty(r.Status)
            End Select
        Catch
            Return False
        End Try
    End Function

    Private Function IsUserActionPending(r As Object, userId As String) As Boolean
        Try
            ' Ensure it's not rejected overall
            If r.Status = "Rejected" OrElse r.Status = "Approved" Then Return False

            Dim empId As String = r.EmployeeId
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = empId)
            Dim empDept As String = If(emp IsNot Nothing AndAlso emp.Dept IsNot Nothing, emp.Dept.Trim(), "")
            Dim empBranchStr As String = If(emp IsNot Nothing AndAlso emp.Branch IsNot Nothing, emp.Branch.Trim(), "")
            Dim reqEmpId As String = If(empId, "").Trim()

            Dim isManagerApplying As Boolean = (reqEmpId = "2026260301" OrElse reqEmpId = "2026010402" OrElse reqEmpId = "2025240301" OrElse reqEmpId = "2026060501")

            Dim isSalesMainEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Sales", StringComparison.OrdinalIgnoreCase) AndAlso (String.IsNullOrEmpty(empBranchStr) OrElse empBranchStr.IndexOf("Coimbatore", StringComparison.OrdinalIgnoreCase) >= 0 OrElse empBranchStr.IndexOf("Head office", StringComparison.OrdinalIgnoreCase) >= 0)
            Dim isSalesBranchEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Sales", StringComparison.OrdinalIgnoreCase) AndAlso Not (String.IsNullOrEmpty(empBranchStr) OrElse empBranchStr.IndexOf("Coimbatore", StringComparison.OrdinalIgnoreCase) >= 0 OrElse empBranchStr.IndexOf("Head office", StringComparison.OrdinalIgnoreCase) >= 0)
            Dim isSoftwareEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Software", StringComparison.OrdinalIgnoreCase)
            Dim isServiceMainEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Service Engineer", StringComparison.OrdinalIgnoreCase) AndAlso (String.IsNullOrEmpty(empBranchStr) OrElse empBranchStr.IndexOf("Coimbatore", StringComparison.OrdinalIgnoreCase) >= 0 OrElse empBranchStr.IndexOf("Head office", StringComparison.OrdinalIgnoreCase) >= 0)
            Dim isServiceBranchEmp As Boolean = emp IsNot Nothing AndAlso String.Equals(empDept, "Service Engineer", StringComparison.OrdinalIgnoreCase) AndAlso Not (String.IsNullOrEmpty(empBranchStr) OrElse empBranchStr.IndexOf("Coimbatore", StringComparison.OrdinalIgnoreCase) >= 0 OrElse empBranchStr.IndexOf("Head office", StringComparison.OrdinalIgnoreCase) >= 0)

            If isManagerApplying Then
                If userId = "2026260301" OrElse userId = "2026010402" OrElse userId = "2025240301" OrElse userId = "2026060501" Then
                    Return False
                Else
                    Return (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                End If
            ElseIf isSalesMainEmp Then
                If userId = "2026260301" Then
                    Return (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                Else
                    Return Not (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                End If
            ElseIf isSalesBranchEmp Then
                If userId = "2026010402" Then
                    Return (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                Else
                    Return Not (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                End If
            ElseIf isSoftwareEmp Then
                If userId = "2025240301" Then
                    Return (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                Else
                    Return Not (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                End If
            ElseIf isServiceMainEmp Then
                If userId = "2026060501" Then
                    Return (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                Else
                    Return Not (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                End If
            ElseIf isServiceBranchEmp Then
                If userId = "2026010402" Then
                    Return (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                Else
                    Return Not (String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending")
                End If
            Else
                If userId = "2026260301" OrElse userId = "2025240301" OrElse userId = "2026060501" OrElse userId = "2026010402" Then
                    Return False
                Else
                    Select Case userId
                        Case "peter"
                            Return String.IsNullOrEmpty(r.Stage1Status) OrElse r.Stage1Status = "Pending"
                        Case "hrfdyl"
                            Return String.IsNullOrEmpty(r.Stage2Status) OrElse r.Stage2Status = "Pending"
                        Case "divya28k"
                            Return String.IsNullOrEmpty(r.Stage3Status) OrElse r.Stage3Status = "Pending"
                        Case "gopal28k"
                            Return String.IsNullOrEmpty(r.Stage4Status) OrElse r.Stage4Status = "Pending"
                        Case "rajafdyl"
                            Return String.IsNullOrEmpty(r.Stage5Status) OrElse r.Stage5Status = "Pending"
                        Case Else
                            ' For general admins/others, show if overall status is Pending
                            Return True
                    End Select
                End If
            End If
        Catch
            Return False
        End Try
    End Function

End Class

