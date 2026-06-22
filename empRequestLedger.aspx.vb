Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI.WebControls

    Partial Public Class empRequestLedger
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        ' Check login
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If Not IsPostBack Then
            BindMyGrid()
        End If
    End Sub

    Private Sub BindMyGrid()
        ' Get the logged-in employee ID
        Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), Request.QueryString("empId"))
        If String.IsNullOrEmpty(userId) Then userId = "EMP001" ' Fallback for development/demo

        ' Refresh data from file
        empAttendance.LoadRequestsFromFile()

        ' 1. Fetch General Requests (Leave, Permission, etc.)
        Dim genRequests = empAttendance.EmpRequests.Where(Function(r) r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase)).Select(Function(r)
Dim statusText = GetDetailedStatus(r)
            Dim cssStatus = r.Status
            If r.Status = "Pending" AndAlso (r.Stage1Status = "Approved" OrElse r.Stage2Status = "Approved" OrElse r.Stage3Status = "Approved" OrElse r.Stage4Status = "Approved" OrElse r.Stage5Status = "Approved") Then
                cssStatus = "Approved"
            End If
            Return New With {
                .RequestNo = r.RequestNo,
                .RequestDateTime = FormatStatusDateTime(r.RequestDateTime),
                .RequestType = r.RequestType,
                .Details = r.Details,
                .Status = statusText,
                .RawStatus = cssStatus,
                .SortDate = ParseSafeDate(r.RequestDateTime)
            }
        End Function).ToList()

        ' 2. Fetch Missed Log Requests
        Dim missedRequests = empAttendance.MissedLogRequests.Where(Function(r) r.EmployeeId.Equals(userId, StringComparison.OrdinalIgnoreCase)).Select(Function(r)
Dim statusText = GetMissedDetailedStatus(r)
            Dim cssStatus = r.Status
            If r.Status = "Pending" AndAlso (r.Stage1Status = "Approved" OrElse r.Stage2Status = "Approved" OrElse r.Stage3Status = "Approved" OrElse r.Stage4Status = "Approved" OrElse r.Stage5Status = "Approved") Then
                cssStatus = "Approved"
            End If
            Return New With {
                .RequestNo = "MLE-" & r.AttendanceDate.ToString("ddMM"),
                .RequestDateTime = r.RequestDate.ToString("dd-MM-yyyy hh:mm tt"),
                .RequestType = "Missed Log",
                .Details = $"Date: {r.AttendanceDate:dd-MM-yyyy}, Out Time: {FormatTime(r.MissedOutTime)}, Reason: {r.Reason}",
                .Status = statusText,
                .RawStatus = cssStatus,
                .SortDate = r.RequestDate
            }
        End Function).ToList()

        ' 3. Combine both lists
        Dim allRequests = genRequests.Cast(Of Object)().Union(missedRequests.Cast(Of Object)()).ToList()

        ' Bind to Grid sorted by date descending
        gvMyRequests.DataSource = allRequests.OrderByDescending(Function(x) x.GetType().GetProperty("SortDate").GetValue(x, Nothing)).ToList()
        gvMyRequests.DataBind()
    End Sub

    Protected Function FormatDetails(details As String) As String
        If String.IsNullOrEmpty(details) Then Return "-"
        ' Replace commas followed by a space with a line break and bold labels
        Dim parts = details.Split(New String() {", "}, StringSplitOptions.None)
        Dim formatted As String = ""
        For Each part In parts
            If part.Contains(":") Then
                Dim colonIndex = part.IndexOf(":"c)
                Dim label = part.Substring(0, colonIndex).Trim()
                Dim value = part.Substring(colonIndex + 1).Trim()
                formatted &= "<b>" & label & ":</b> " & value & "<br/>"
            Else
                formatted &= part & "<br/>"
            End If
        Next
        Return formatted
    End Function

    Private Function ParseSafeDate(dateStr As String) As DateTime
        Dim dt As DateTime
        Dim formats() As String = {"dd-MM-yyyy HH:mm", "dd-MM-yyyy hh:mm tt", "yyyy-MM-dd HH:mm", "dd/MM/yyyy HH:mm", "MM-dd-yyyy HH:mm"}
        If DateTime.TryParseExact(dateStr, formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, dt) Then
            Return dt
        End If
        If DateTime.TryParse(dateStr, dt) Then Return dt
        Return DateTime.MinValue
    End Function

    Protected Function FormatTime(timeObj As Object) As String
        If timeObj Is Nothing OrElse String.IsNullOrEmpty(timeObj.ToString()) Then Return "-"
        Dim s As String = timeObj.ToString().Trim()
        Dim dt As DateTime
        
        ' Common time formats to try
        Dim formats() As String = {"HH:mm", "hh:mm tt", "H:mm", "HH:mm:ss", "dd-MM-yyyy HH:mm", "dd-MM-yyyy hh:mm tt", "yyyy-MM-dd HH:mm"}
        
        If DateTime.TryParseExact(s, formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, dt) Then
            Return dt.ToString("hh:mm tt")
        End If
        
        If DateTime.TryParse(s, dt) Then
            Return dt.ToString("hh:mm tt")
        End If
        Return s
    End Function

    Protected Function FormatStatusDateTime(val As Object) As String
        If val Is Nothing OrElse String.IsNullOrEmpty(val.ToString()) Then Return ""
        Dim s As String = val.ToString().Trim()
        Dim dt As DateTime
        
        ' Formats to try including typical railway time strings
        Dim formats() As String = {
            "dd-MM-yyyy HH:mm", 
            "dd-MM-yyyy hh:mm tt", 
            "dd-MM-yyyy HH:mm:ss",
            "yyyy-MM-dd HH:mm", 
            "yyyy-MM-dd HH:mm:ss",
            "MM-dd-yyyy HH:mm",
            "MM/dd/yyyy HH:mm:ss",
            "dd/MM/yyyy HH:mm:ss",
            "dd/MM/yyyy hh:mm tt"
        }
        
        If DateTime.TryParseExact(s, formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, dt) Then
            Return dt.ToString("dd-MM-yyyy hh:mm tt")
        End If
        
        ' Fallback to general TryParse
        If DateTime.TryParse(s, dt) Then
            Return dt.ToString("dd-MM-yyyy hh:mm tt")
        End If
        
        Return s
    End Function

    Private Function GetDetailedStatus(r As EmpRequest) As String
        If r.Status = "Rejected" Then Return "REJECTED"
        
        Dim lastApprovedBy As String = ""
        Dim lastApprovedAt As String = ""

        If r.Status = "Approved" Then
            lastApprovedBy = r.ApprovedBy
            lastApprovedAt = r.ApprovedAt
        Else
            ' Check stages in reverse to find the latest approval
            If r.Stage5Status = "Approved" Then
                lastApprovedBy = r.Stage5By : lastApprovedAt = r.Stage5At
            ElseIf r.Stage4Status = "Approved" Then
                lastApprovedBy = r.Stage4By : lastApprovedAt = r.Stage4At
            ElseIf r.Stage3Status = "Approved" Then
                lastApprovedBy = r.Stage3By : lastApprovedAt = r.Stage3At
            ElseIf r.Stage2Status = "Approved" Then
                lastApprovedBy = r.Stage2By : lastApprovedAt = r.Stage2At
            ElseIf r.Stage1Status = "Approved" Then
                lastApprovedBy = r.Stage1By : lastApprovedAt = r.Stage1At
            End If
        End If

        If Not String.IsNullOrEmpty(lastApprovedBy) Then
            Return "APPROVED BY<br/>" & lastApprovedBy.ToUpper() & "<br/>" & FormatStatusDateTime(lastApprovedAt)
        End If

        Return "PENDING"
    End Function

    Private Function GetMissedDetailedStatus(r As MissedLogRequest) As String
        If r.Status = "Rejected" Then Return "REJECTED"
        
        Dim lastApprovedBy As String = ""
        Dim lastApprovedAt As String = ""

        If r.Status = "Approved" Then
            lastApprovedBy = If(String.IsNullOrEmpty(r.ApprovedBy), "HRFDYL", r.ApprovedBy)
            lastApprovedAt = r.ApprovedAt
        Else
            ' Check stages in reverse to find the latest approval
            If r.Stage5Status = "Approved" Then
                lastApprovedBy = r.Stage5By : lastApprovedAt = r.Stage5At
            ElseIf r.Stage4Status = "Approved" Then
                lastApprovedBy = r.Stage4By : lastApprovedAt = r.Stage4At
            ElseIf r.Stage3Status = "Approved" Then
                lastApprovedBy = r.Stage3By : lastApprovedAt = r.Stage3At
            ElseIf r.Stage2Status = "Approved" Then
                lastApprovedBy = r.Stage2By : lastApprovedAt = r.Stage2At
            ElseIf r.Stage1Status = "Approved" Then
                lastApprovedBy = r.Stage1By : lastApprovedAt = r.Stage1At
            End If
        End If

        If Not String.IsNullOrEmpty(lastApprovedBy) Then
            Return "APPROVED BY<br/>" & lastApprovedBy.ToUpper() & "<br/>" & FormatStatusDateTime(lastApprovedAt)
        End If

        Return "PENDING"
    End Function

    End Class


