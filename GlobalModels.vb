Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Data
Imports System.Globalization

<Serializable()>
Public Class Employee
    Public Property Id As String
    Public Property OfficialId As String
    Public Property Name As String
    Public Property Role As String
    Public Property Initials As String
    Public Property AvatarCssClass As String
    Public Property Branch As String
    Public Property Dept As String
    Public Property Designation As String
    Public Property OfficialNo As String
    Public Property JoinedDate As String
    Public Property PhotoPath As String
    Public Property Shift As String
    Public Property BaseSalary As Decimal
    Public Property PerDay As Decimal
    Public Property PerHour As Decimal
    Public Property IsESIEligible As Boolean
    Public Property IsPFEligible As Boolean
    Public Property IsActive As Boolean
    Public Property RelievedDate As Nullable(Of DateTime)
    Public Property ProbationMonths As Integer
End Class

Public Class TimeHelper
    Public Shared Function GetISTNow() As DateTime
        ' India is consistently UTC + 5:30
        Return DateTime.UtcNow.AddHours(5).AddMinutes(30)
    End Function

    Public Shared Function FormatTime12h(t As String) As String
        If String.IsNullOrEmpty(t) OrElse t = "-" Then Return t
        ' If already contains AM/PM, return as-is
        If t.ToUpper().Contains("AM") OrElse t.ToUpper().Contains("PM") Then Return t
        Try
            Dim parts = t.Split(":"c)
            If parts.Length < 2 Then Return t
            Dim h As Integer = Integer.Parse(parts(0))
            Dim m As String = parts(1).Substring(0, Math.Min(2, parts(1).Length))
            Dim ampm As String = If(h >= 12, "PM", "AM")
            h = h Mod 12
            If h = 0 Then h = 12
            Return h.ToString("D2") & ":" & m & " " & ampm
        Catch
            Return t
        End Try
    End Function

    ''' <summary>Converts any date/time string to dd-MM-yyyy hh:mm tt format.</summary>
    Public Shared Function FormatDateTime12h(val As String) As String
        If String.IsNullOrEmpty(val) OrElse val = "-" Then Return val
        Try
            Dim dt As DateTime
            Dim formats As String() = {"dd-MM-yyyy hh:mm:ss tt", "dd-MM-yyyy hh:mm tt", "dd-MM-yyyy HH:mm:ss", "dd-MM-yyyy HH:mm", "dd/MM/yyyy hh:mm:ss tt", "dd/MM/yyyy hh:mm tt", "dd/MM/yyyy HH:mm:ss", "dd/MM/yyyy HH:mm"}
            
            If DateTime.TryParseExact(val, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If
            
            Dim cleanVal = val.Replace(" AM", "").Replace(" PM", "").Replace(" am", "").Replace(" pm", "").Trim()
            If DateTime.TryParseExact(cleanVal, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If

            If DateTime.TryParse(val, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If
            
            If DateTime.TryParse(cleanVal, dt) OrElse DateTime.TryParse(val, dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If
            
            Return val
        Catch
            Return val
        End Try
    End Function

    Public Shared Function FormatDateTime12h(dt As DateTime) As String
        If dt = DateTime.MinValue Then Return "---"
        Return dt.ToString("dd-MM-yyyy hh:mm tt")
    End Function

    Public Shared Function IsLate(timeStr As String, limitH As Integer, limitM As Integer) As Boolean
        If String.IsNullOrEmpty(timeStr) OrElse timeStr = "-" Then Return False
        Try
            Dim t As DateTime = DateTime.Parse(timeStr)
            Return t.TimeOfDay > New TimeSpan(limitH, limitM, 0)
        Catch
            Return False
        End Try
    End Function

        Public Shared Function GetEffectivePermissionHours(empId As String, targetDate As DateTime, Optional permHours As String = "") As String
        If Not String.IsNullOrEmpty(permHours) Then Return permHours
        If String.IsNullOrEmpty(empId) Then Return ""

        Try
            ' Load EmpRequests if possible, using reflection to avoid circular dependency
            Dim tType As Type = Type.GetType("AttendanceHRSoftware.empAttendance")
            If tType Is Nothing Then tType = Type.GetType("empAttendance")
            If tType IsNot Nothing Then
                Dim loadMethod = tType.GetMethod("LoadRequestsFromFile", System.Reflection.BindingFlags.Public Or System.Reflection.BindingFlags.Static)
                If loadMethod IsNot Nothing Then loadMethod.Invoke(Nothing, Nothing)
                
                Dim propInfo = tType.GetProperty("EmpRequests", System.Reflection.BindingFlags.Public Or System.Reflection.BindingFlags.Static)
                If propInfo IsNot Nothing Then
                    Dim reqs As List(Of EmpRequest) = CType(propInfo.GetValue(Nothing, Nothing), List(Of EmpRequest))
                    If reqs IsNot Nothing Then
                        Dim dateStrs As String() = { targetDate.ToString("dd-MM-yyyy"), targetDate.ToString("yyyy-MM-dd"), targetDate.ToString("MM/dd/yyyy"), targetDate.ToString("d-M-yyyy"), targetDate.ToString("d/M/yyyy") }
                        
                        Dim req = reqs.FirstOrDefault(Function(r) _
                            r IsNot Nothing AndAlso _
                            r.EmployeeId = empId AndAlso _
                            r.RequestType.Equals("Permission", StringComparison.OrdinalIgnoreCase) AndAlso _
                            dateStrs.Any(Function(ds) r.Details.Contains(ds)) AndAlso _
                            Not r.Status.Equals("Rejected", StringComparison.OrdinalIgnoreCase))
                        
                        If req IsNot Nothing Then
                            If req.Details.Contains("From: ") AndAlso req.Details.Contains("To: ") Then
                                Dim startIdx = req.Details.IndexOf("From: ") + 6
                                Dim endIdx = req.Details.IndexOf(",", startIdx)
                                If endIdx = -1 Then endIdx = req.Details.Length
                                Dim fromTime = req.Details.Substring(startIdx, endIdx - startIdx).Trim()
                                
                                Dim startIdx2 = req.Details.IndexOf("To: ") + 4
                                Dim endIdx2 = req.Details.IndexOf(",", startIdx2)
                                If endIdx2 = -1 Then endIdx2 = req.Details.Length
                                Dim toTime = req.Details.Substring(startIdx2, endIdx2 - startIdx2).Trim()
                                
                                Return fromTime & " to " & toTime
                            End If
                        End If
                    End If
                End If
            End If
        Catch
        End Try
        Return ""
    End Function

    Public Shared Function IsLateWithShift(inTimeStr As String, shiftText As String, Optional dayDate As Nullable(Of DateTime) = Nothing, Optional permHours As String = "", Optional empId As String = "") As Boolean
        If String.IsNullOrEmpty(inTimeStr) OrElse inTimeStr = "-" Then Return False
        Try
            Dim inTime As DateTime
            If Not DateTime.TryParse(inTimeStr, inTime) Then Return False

            Dim targetDate As DateTime = If(dayDate.HasValue, dayDate.Value.Date, DateTime.Now.Date)
            Dim dow As DayOfWeek = targetDate.DayOfWeek

            ' Special threshold for Sunday: 10:12 AM
            If dow = DayOfWeek.Sunday Then
                Return inTime.TimeOfDay > New TimeSpan(10, 12, 0)
            End If

            ' Default threshold: 9:30 AM (as per user requirement: shift time is 9:30am to 6:30pm)
            Dim shiftStart As New TimeSpan(9, 30, 0)
            Dim hasParsedShift As Boolean = False

            If Not String.IsNullOrEmpty(shiftText) Then
                ' Try to parse shift like "General (09:30 AM - 06:30 PM)"
                Dim match = System.Text.RegularExpressions.Regex.Match(shiftText, "(\d{1,2}:\d{2}\s*(?:AM|PM|am|pm))")
                If match.Success Then
                    Dim parsedStart As DateTime
                    If DateTime.TryParse(match.Groups(1).Value, parsedStart) Then
                        shiftStart = parsedStart.TimeOfDay
                        hasParsedShift = True
                    End If
                End If

                If Not hasParsedShift Then
                    ' Fallback keyword matching
                    Dim sLower = shiftText.ToLower()
                    If sLower.Contains("10") AndAlso sLower.Contains("7") Then
                        shiftStart = New TimeSpan(10, 0, 0)
                    ElseIf sLower.Contains("9:30") OrElse sLower.Contains("09:30") Then
                        shiftStart = New TimeSpan(9, 30, 0)
                    ElseIf sLower.Contains("9:00") OrElse sLower.Contains("09:00") Then
                        shiftStart = New TimeSpan(9, 0, 0)
                    End If
                End If
            End If

            ' Final Cutoff calculation
            Dim finalCutoff = shiftStart.Add(New TimeSpan(0, 10, 0)) ' Default 10 mins grace

            ' Fetch pending/approved permission hours if not explicitly provided
            Dim effectivePermHours As String = GetEffectivePermissionHours(empId, targetDate, permHours)

            ' Check for Approved/Pending Permission (Late Arrival)
            If Not String.IsNullOrEmpty(effectivePermHours) Then
                Try
                    Dim separator As String = If(effectivePermHours.Contains("-"), "-", " to ")
                    If effectivePermHours.Contains(separator) Then
                        Dim parts = effectivePermHours.Split(New String() {separator}, StringSplitOptions.None)
                        Dim endStr = parts(1).Trim()
                        Dim endTime As DateTime
                        If DateTime.TryParse(endStr, endTime) Then
                            ' Only apply if it's a morning permission (ends before 1 PM)
                            If endTime.Hour < 13 Then
                                ' User requirement: "2min thandi in vecha matum tha late"
                                finalCutoff = endTime.TimeOfDay.Add(New TimeSpan(0, 2, 0))
                            End If
                        End If
                    End If
                Catch
                End Try
            End If

            Return inTime.TimeOfDay > finalCutoff
        Catch
            Return False
        End Try
    End Function

    Public Shared Function IsEarlyDeparture(outTimeStr As String, shiftText As String) As Boolean
        If String.IsNullOrEmpty(outTimeStr) OrElse outTimeStr = "-" Then Return False
        Try
            Dim outTime As DateTime
            If Not DateTime.TryParse(outTimeStr, outTime) Then Return False

            Dim shiftEnd As New TimeSpan(18, 30, 0) ' Default: 06:30 PM
            Dim hasParsedShift As Boolean = False

            If Not String.IsNullOrEmpty(shiftText) Then
                ' Format: General Shift (09:00 AM - 06:00 PM) or 09:00 AM - 04:30 PM
                Dim matches = System.Text.RegularExpressions.Regex.Matches(shiftText, "(\d{1,2}:\d{2}\s*(?:AM|PM|am|pm))")
                If matches.Count >= 2 Then
                    Dim parsedEnd As DateTime
                    If DateTime.TryParse(matches(1).Value, parsedEnd) Then
                        shiftEnd = parsedEnd.TimeOfDay
                        hasParsedShift = True
                    End If
                End If

                If Not hasParsedShift Then
                    ' Fallback keyword matching
                    Dim sLower = shiftText.ToLower()
                    If sLower.Contains("4:30") OrElse sLower.Contains("04:30") Then
                        shiftEnd = New TimeSpan(16, 30, 0)
                    ElseIf sLower.Contains("6:30") OrElse sLower.Contains("06:30") Then
                        shiftEnd = New TimeSpan(18, 30, 0)
                    ElseIf sLower.Contains("6:00") OrElse sLower.Contains("06:00") Then
                        shiftEnd = New TimeSpan(18, 0, 0)
                    End If
                End If
            End If

            ' Grace period of 15 minutes before shift end time.
            ' E.g., if shift end is 04:30 PM (16:30), they can punch out from 04:15 PM onwards without auto half day.
            Dim graceTime = shiftEnd.Subtract(New TimeSpan(0, 15, 0))
            
            ' Only trigger early departure if leaving between 12:00 PM (noon) and the grace time
            If outTime.TimeOfDay >= New TimeSpan(12, 0, 0) AndAlso outTime.TimeOfDay < graceTime Then
                Return True
            End If
        Catch
        End Try
        Return False
    End Function

    Public Shared Function FormatHours(hrs As Double) As String
        If hrs <= 0 Then Return "0"
        Dim totalMinutes As Integer = CInt(Math.Round(hrs * 60))
        Dim h As Integer = totalMinutes \ 60
        Dim m As Integer = totalMinutes Mod 60
        If h = 0 Then Return m.ToString() & " mins"
        Return h.ToString() & "." & m.ToString("00") & " hrs"
    End Function
End Class

Public Class ApprovalDateHelper
    Private Shared ReadOnly DateFormats As String() = {
        "dd/MM/yyyy", "d/M/yyyy", "dd-MM-yyyy", "d-M-yyyy",
        "yyyy-MM-dd", "yyyy/M/d", "MM/dd/yyyy", "M/d/yyyy"
    }

    Public Shared Function TryParseDateToken(value As String, ByRef parsedDate As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(value) Then Return False

        Dim cleanValue As String = value.Trim().Trim(","c, "."c)
        Dim match = System.Text.RegularExpressions.Regex.Match(cleanValue, "\b(?:\d{1,2}[/-]\d{1,2}[/-]\d{2,4}|\d{4}[/-]\d{1,2}[/-]\d{1,2})\b")
        If match.Success Then cleanValue = match.Value

        If DateTime.TryParseExact(cleanValue, DateFormats, CultureInfo.InvariantCulture, DateTimeStyles.None, parsedDate) Then
            parsedDate = parsedDate.Date
            Return True
        End If

        If DateTime.TryParse(cleanValue, New CultureInfo("en-IN"), DateTimeStyles.None, parsedDate) OrElse _
           DateTime.TryParse(cleanValue, CultureInfo.InvariantCulture, DateTimeStyles.None, parsedDate) Then
            parsedDate = parsedDate.Date
            Return True
        End If

        Return False
    End Function

    Public Shared Function TryExtractDateAfterLabel(details As String, label As String, ByRef parsedDate As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(details) OrElse String.IsNullOrWhiteSpace(label) Then Return False

        Dim idx As Integer = details.IndexOf(label, StringComparison.OrdinalIgnoreCase)
        If idx < 0 Then Return False

        Dim segment As String = details.Substring(idx + label.Length)
        Return TryParseDateToken(segment, parsedDate)
    End Function

    Public Shared Function TryExtractDateRangeAfterLabel(details As String, label As String, ByRef fromDate As DateTime, ByRef toDate As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(details) OrElse String.IsNullOrWhiteSpace(label) Then Return False

        Dim idx As Integer = details.IndexOf(label, StringComparison.OrdinalIgnoreCase)
        If idx < 0 Then Return False

        Dim segment As String = details.Substring(idx + label.Length)

        Dim matches = System.Text.RegularExpressions.Regex.Matches(segment, "\b(?:\d{1,2}[/-]\d{1,2}[/-]\d{2,4}|\d{4}[/-]\d{1,2}[/-]\d{1,2})\b")
        If matches.Count = 0 Then Return False

        If Not TryParseDateToken(matches(0).Value, fromDate) Then Return False
        toDate = fromDate

        If matches.Count > 1 Then
            Dim parsedTo As DateTime
            If TryParseDateToken(matches(1).Value, parsedTo) Then toDate = parsedTo
        End If

        Return True
    End Function
End Class

Public Class RequestLookupHelper
    Public Shared Function FindRequest(requests As IEnumerable(Of EmpRequest), reqNo As String, requestType As String, Optional preferPending As Boolean = True) As EmpRequest
        If requests Is Nothing OrElse String.IsNullOrWhiteSpace(reqNo) Then Return Nothing

        Dim matches = requests.Where(Function(r) r IsNot Nothing AndAlso _
                                             String.Equals(If(r.RequestNo, "").Trim(), reqNo.Trim(), StringComparison.OrdinalIgnoreCase) AndAlso _
                                             (String.IsNullOrEmpty(requestType) OrElse String.Equals(If(r.RequestType, "").Trim(), requestType.Trim(), StringComparison.OrdinalIgnoreCase))) _
                              .OrderByDescending(Function(r) ParseRequestDate(r.RequestDateTime)) _
                              .ToList()

        If matches.Count = 0 Then Return Nothing

        If preferPending Then
            Dim pendingReq = matches.FirstOrDefault(Function(r) r IsNot Nothing AndAlso String.Equals(If(r.Status, "Pending"), "Pending", StringComparison.OrdinalIgnoreCase))
            If pendingReq IsNot Nothing Then Return pendingReq
        End If

        Return matches.First()
    End Function

    Private Shared Function ParseRequestDate(value As String) As DateTime
        Dim parsed As DateTime
        Dim formats() As String = {"dd-MM-yyyy hh:mm:ss tt", "dd-MM-yyyy hh:mm tt", "dd/MM/yyyy hh:mm:ss tt", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd HH:mm", "dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd"}
        If DateTime.TryParseExact(If(value, ""), formats, CultureInfo.InvariantCulture, DateTimeStyles.None, parsed) OrElse DateTime.TryParse(If(value, ""), parsed) Then
            Return parsed
        End If
        Return DateTime.MinValue
    End Function
End Class

<Serializable()>
Public Class TaskItem
    Public Property TaskId As String
    Public Property EmployeeId As String
    Public Property EmployeeName As String
    Public Property PhotoPath As String
    Public Property Initials As String
    Public Property Branch As String
    Public Property Dept As String
    Public Property Designation As String
    Public Property TaskTitle As String
    Public Property Priority As String
    Public Property Status As String
    Public Property StartDate As String
    Public Property Deadline As String
    Public Property Instructions As String
    Public Property AssignedBy As String
    Public Property AssignedByName As String
    Public Property CompletedAt As String
    Public Property StartedAt As String

    ' Transfer Request Fields
    Public Property IsTransferPending As Boolean = False
    Public Property RequestedToId As String
    Public Property RequestedToName As String
    Public Property RequestedDept As String
    Public Property RequestedDesignation As String
    Public Property TransferReason As String
    Public Property ProgressHistory As New List(Of ProgressLog)
End Class

<Serializable()>
Public Class ProgressLog
    Public Property LogId As String
    Public Property LogDate As DateTime
    Public Property ProgressPercentage As Integer
    Public Property Remarks As String
    Public Property CreatedBy As String
    Public Property AttachmentPath As String
End Class



<Serializable()>
Public Class EmployeeDoc
    Public Property Id As Integer
    Public Property DocName As String
    Public Property FilePath As String
End Class

<Serializable()>
Public Class AttendanceRecord
    Public Property EmployeeId As String
    Public Property AttendanceDate As Date
    Public Property Status As String ' e.g., "present", "absent", "leave", "halfday", "onduty", "late"
    Public Property InTime As String
    Public Property OutTime As String
    Public Property LeaveReason As String
    Public Property LeaveFromDate As Nullable(Of Date)
    Public Property LeaveToDate As Nullable(Of Date)
    Public Property LeaveIsDeduction As Boolean = False
    Public Property HalfDayReason As String
    Public Property CompOffReason As String
    Public Property OnDutyPurpose As String
    Public Property OnDutyReason As String
    Public Property OnDutyFromPlace As String
    Public Property OnDutyToPlace As String
    Public Property ExpenseTransportDetails As String
    Public Property ExpenseTransportAmount As Decimal
    Public Property ExpenseAccommodationDetails As String
    Public Property ExpenseAccommodationAmount As Decimal
    Public Property ExpenseFoodDetails As String
    Public Property ExpenseFoodAmount As Decimal
    Public Property ExpenseMiscellaneousDetails As String
    Public Property ExpenseMiscellaneousAmount As Decimal
    Public Property ReimbursementAmount As Decimal
    Public Property ReimbursementReceivedFrom As String
    Public Property ReimbursementPaymentDate As Nullable(Of Date)
    Public Property ReimbursementPaymentMode As String

    ' Lunch data
    Public Property IsLunchTaken As Boolean
    Public Property LunchStartTime As String
    Public Property LunchEndTime As String

    ' Permission / Official data
    Public Property PermissionHours As String
    Public Property PermissionReason As String
    Public Property RequestNo As String
    Public Property RequestedOn As String
    Public Property PermissionNotes As String
    Public Property PermissionIsDeduction As Boolean
    Public Property ApprovedBy As String
    Public Property ApprovedByDesignation As String
    Public Property ApprovedAt As String
    Public Property FaceDescriptor As String ' JSON array of 128 floats
    Public Property InLocation As String ' Captured geolocation (address or lat/long)
    Public Property LunchInLocation As String
    Public Property LunchOutLocation As String
    Public Property OutLocation As String
    Public Property IsWorkFromHome As Boolean ' Work From Home flag
End Class

<Serializable()>
Public Class EmpRequest
    Public Property RequestNo As String
    Public Property EmployeeId As String
    Public Property EmployeeName As String
    Public Property Branch As String
    Public Property RequestDateTime As String
    Public Property RequestType As String
    Public Property Details As String
    Public Property Status As String ' Pending, Approved, Rejected
    Public Property QueryReason As String

    ' Multi-stage approval
    Public Property Stage1Status As String ' Pending, Approved, Rejected
    Public Property Stage1By As String
    Public Property Stage1At As String

    Public Property Stage2Status As String
    Public Property Stage2By As String
    Public Property Stage2At As String

    Public Property Stage3Status As String
    Public Property Stage3By As String
    Public Property Stage3At As String

    Public Property Stage4Status As String
    Public Property Stage4By As String
    Public Property Stage4At As String

    Public Property Stage5Status As String
    Public Property Stage5By As String
    Public Property Stage5At As String

    Public Property ApprovedBy As String
    Public Property ApprovedByDesignation As String
    Public Property ApprovedAt As String
End Class

<Serializable()>
Public Class MissedLogRequest
    Public Property Id As String
    Public Property RequestNo As String
    Public Property EmployeeId As String
    Public Property AttendanceDate As Date
    Public Property CurrentInTime As String
    Public Property MissedOutTime As String
    Public Property Reason As String
    Public Property RequestDate As Date
    Public Property Status As String ' Pending, Approved, Rejected
    Public Property QueryReason As String

    ' Multi-stage approval
    Public Property Stage1Status As String
    Public Property Stage1By As String
    Public Property Stage1At As String

    Public Property Stage2Status As String
    Public Property Stage2By As String
    Public Property Stage2At As String

    Public Property Stage3Status As String
    Public Property Stage3By As String
    Public Property Stage3At As String

    Public Property Stage4Status As String
    Public Property Stage4By As String
    Public Property Stage4At As String

    Public Property Stage5Status As String
    Public Property Stage5By As String
    Public Property Stage5At As String

    Public Property ApprovedBy As String
    Public Property ApprovedByDesignation As String
    Public Property ApprovedAt As String
End Class

<Serializable()>
Public Class CalendarDay
    Public Property DayNumber As Integer
    Public Property FullDate As Date
    Public Property IsCurrentMonth As Boolean
    Public Property Status As String
    Public Property InTime As String
    Public Property OutTime As String
    Public Property LunchStartTime As String
    Public Property LunchEndTime As String
    Public Property IsToday As Boolean
    Public Property EmployeeId As String
    Public Property InLocation As String
End Class


<Serializable()>
Public Class WorkEntryRecord
    Public Property Id As String
    Public Property EntryDate As String
    Public Property EntryTime As String
    Public Property CNo As String
    Public Property Branch As String
    Public Property EmployeeNo As String
    Public Property EmployeeName As String
    Public Property VoiceBase64 As String
    Public Property Summary As String
    Public Property CreatedAt As DateTime
End Class

Public Class UserHelper
    Private Shared ReadOnly HardcodedAdminIds As New HashSet(Of String) From {
        "hrfdyl",
        "divya28k",
        "gopal28k",
        "rajafdyl",
        "manager"
    }

    Public Shared Function IsAdmin(userId As String) As Boolean
        If String.IsNullOrEmpty(userId) Then Return False
        Dim uid = userId.ToLower()
        
        ' 1. Check hardcoded list
        If HardcodedAdminIds.Contains(uid) Then Return True
        
        ' 2. Check Database
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt = db.GETDATA($"SELECT Username FROM AdminLogins WHERE Username = '{uid.Replace("'", "''")}'")
            Return dt IsNot Nothing AndAlso dt.Rows.Count > 0
        Catch
            Return False
        End Try
    End Function

    Public Shared Function GetAdminDisplayName(userId As String) As String
        If String.IsNullOrEmpty(userId) Then Return "Admin"
        Dim uid = userId.ToLower()

        ' 1. Try get from Database first
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt = db.GETDATA($"SELECT DisplayName FROM AdminLogins WHERE Username = '{uid.Replace("'", "''")}'")
            If dt IsNot Nothing AndAlso dt.Rows.Count > 0 AndAlso Not IsDBNull(dt.Rows(0)("DisplayName")) AndAlso dt.Rows(0)("DisplayName").ToString() <> "" Then
                Return dt.Rows(0)("DisplayName").ToString()
            End If

            ' 1.5 Try get from Employees table (for Sub-Admins)
            Dim dtEmp = db.GETDATA($"SELECT FullName FROM Employees WHERE EmploymentID = '{uid.Replace("'", "''")}' OR CreateID = '{uid.Replace("'", "''")}'")
            If dtEmp IsNot Nothing AndAlso dtEmp.Rows.Count > 0 AndAlso Not IsDBNull(dtEmp.Rows(0)("FullName")) AndAlso dtEmp.Rows(0)("FullName").ToString() <> "" Then
                Return dtEmp.Rows(0)("FullName").ToString()
            End If
        Catch
        End Try

        ' 2. Fallback to hardcoded names
        Select Case uid
            Case "hrfdyl" : Return "HRFDYL"
            Case "divya28k" : Return "divya28k (MD)"
            Case "gopal28k" : Return "Gopal28k (MD)"
            Case "rajafdyl" : Return "Rajafdyl (Department Head)"
            Case "manager" : Return "Manager"
            Case Else : Return userId
        End Select
    End Function
End Class

<Serializable()>
Public Class ActivityLog
    Public Property LogId As String
    Public Property Timestamp As DateTime
    Public Property EmployeeId As String
    Public Property EmployeeName As String
    Public Property ActionType As String
    Public Property Description As String
End Class

Public Class ActivityLogger
    Public Shared Sub Log(empId As String, empName As String, action As String, desc As String)
        Try
            Dim context = System.Web.HttpContext.Current
            If context Is Nothing Then Return
            Dim filePath = context.Server.MapPath("~/App_Data/ActivityLogs.json")
            Dim logs As New List(Of ActivityLog)
            If System.IO.File.Exists(filePath) Then
                Dim jsonStr = System.IO.File.ReadAllText(filePath)
                Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
                logs = js.Deserialize(Of List(Of ActivityLog))(jsonStr)
                If logs Is Nothing Then logs = New List(Of ActivityLog)()
            End If

            logs.Add(New ActivityLog With {
                .LogId = Guid.NewGuid().ToString("N"),
                .Timestamp = DateTime.Now,
                .EmployeeId = empId,
                .EmployeeName = empName,
                .ActionType = action,
                .Description = desc
            })

            ' Keep only last 2000 logs to prevent bloat
            If logs.Count > 2000 Then
                logs = logs.OrderByDescending(Function(x) x.Timestamp).Take(2000).ToList()
            End If

            Dim jsOut As New System.Web.Script.Serialization.JavaScriptSerializer()
            jsOut.MaxJsonLength = Integer.MaxValue
            System.IO.File.WriteAllText(filePath, jsOut.Serialize(logs))
        Catch ex As Exception
            ' Silent fail for logs
        End Try
    End Sub
End Class

<Serializable()>
Public Class StatutoryRules
    Public Property EsiEmployeeRate As Decimal = 0.75D
    Public Property EsiEmployerRate As Decimal = 3.25D
    Public Property PfEmployeeRate As Decimal = 12D
    Public Property PfEmployerRate As Decimal = 12D
    Public Property CorporateUan As String = "COMP/UAN/12345"
End Class

Public Class StatutoryRulesHelper
    Private Shared ReadOnly FilePath As String = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/StatutoryRules.json")

    Public Shared Function Load() As StatutoryRules
        Try
            If System.IO.File.Exists(FilePath) Then
                Dim json = System.IO.File.ReadAllText(FilePath)
                Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
                Return js.Deserialize(Of StatutoryRules)(json)
            End If
        Catch
        End Try
        Return New StatutoryRules()
    End Function

    Public Shared Sub Save(rules As StatutoryRules)
        Try
            Dim dir = System.IO.Path.GetDirectoryName(FilePath)
            If Not System.IO.Directory.Exists(dir) Then System.IO.Directory.CreateDirectory(dir)
            Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
            System.IO.File.WriteAllText(FilePath, js.Serialize(rules))
        Catch
        End Try
    End Sub
End Class

<Serializable()>
Public Class PayrollOverride
    Public Property OverrideId As String = Guid.NewGuid().ToString("N")
    Public Property EmployeeId As String
    Public Property Year As Integer
    Public Property Month As Integer
    Public Property Bonus As Decimal = 0
    Public Property OtherDeductions As Decimal = 0
    Public Property AdvanceOverride As Decimal = 0
    Public Property OTHoursOverride As Decimal? = Nothing
    Public Property WorkedDaysOverride As Decimal? = Nothing
    Public Property WorkSundaysOverride As Decimal? = Nothing
    Public Property CasualLeaveOverride As Decimal? = Nothing
End Class

Public Class PayrollOverrideHelper
    Private Shared ReadOnly FilePath As String = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/PayrollOverrides.json")

    Public Shared Function LoadAll() As List(Of PayrollOverride)
        Try
            If System.IO.File.Exists(FilePath) Then
                Dim json = System.IO.File.ReadAllText(FilePath)
                Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
                Return js.Deserialize(Of List(Of PayrollOverride))(json)
            End If
        Catch
        End Try
        Return New List(Of PayrollOverride)()
    End Function

    Public Shared Sub SaveAll(ByVal overrideList As List(Of PayrollOverride))
        Try
            Dim dir = System.IO.Path.GetDirectoryName(FilePath)
            If Not System.IO.Directory.Exists(dir) Then System.IO.Directory.CreateDirectory(dir)
            Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
            System.IO.File.WriteAllText(FilePath, js.Serialize(overrideList))
        Catch
        End Try
    End Sub

    Public Shared Function GetForEmployee(empId As String, year As Integer, month As Integer) As PayrollOverride
        Dim all = LoadAll()
        Return all.FirstOrDefault(Function(o) o.EmployeeId = empId AndAlso o.Year = year AndAlso o.Month = month)
    End Function

    Public Shared Sub UpdateOverride(ByVal ov As PayrollOverride)
        Dim all = LoadAll()
        all.RemoveAll(Function(o) o.EmployeeId = ov.EmployeeId AndAlso o.Year = ov.Year AndAlso o.Month = ov.Month)
        all.Add(ov)
        SaveAll(all)
    End Sub
End Class

<Serializable()>
Public Class MonthlyPayrollStatus
    Public Property EmployeeId As String ' New: Empty means whole month
    Public Property Year As Integer
    Public Property Month As Integer
    Public Property IsFinalized As Boolean = False
    Public Property FinalizedAt As DateTime
    Public Property FinalizedBy As String
End Class

Public Class PayrollStatusHelper
    Private Shared ReadOnly FilePath As String = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/PayrollStatus.json")

    Public Shared Function GetStatus(year As Integer, month As Integer, Optional empId As String = "") As MonthlyPayrollStatus
        Try
            If System.IO.File.Exists(FilePath) Then
                Dim json = System.IO.File.ReadAllText(FilePath)
                Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
                Dim all = js.Deserialize(Of List(Of MonthlyPayrollStatus))(json)
                If all IsNot Nothing Then
                    ' Check if whole month is locked
                    Dim globalStatus = all.FirstOrDefault(Function(s) s.Year = year AndAlso s.Month = month AndAlso String.IsNullOrEmpty(s.EmployeeId))
                    If globalStatus IsNot Nothing AndAlso globalStatus.IsFinalized Then Return globalStatus

                    ' Check if specific employee is locked
                    If Not String.IsNullOrEmpty(empId) Then
                        Dim empStatus = all.FirstOrDefault(Function(s) s.Year = year AndAlso s.Month = month AndAlso s.EmployeeId = empId)
                        If empStatus IsNot Nothing Then Return empStatus
                    End If
                End If
            End If
        Catch
        End Try
        Return New MonthlyPayrollStatus With {.Year = year, .Month = month, .EmployeeId = empId}
    End Function

    Public Shared Sub Finalize(year As Integer, month As Integer, userName As String, Optional empId As String = "")
        Try
            Dim all As New List(Of MonthlyPayrollStatus)()
            If System.IO.File.Exists(FilePath) Then
                Dim json = System.IO.File.ReadAllText(FilePath)
                Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
                all = js.Deserialize(Of List(Of MonthlyPayrollStatus))(json)
                If all Is Nothing Then all = New List(Of MonthlyPayrollStatus)()
            End If

            all.RemoveAll(Function(s) s.Year = year AndAlso s.Month = month AndAlso s.EmployeeId = empId)
            all.Add(New MonthlyPayrollStatus With {
                .EmployeeId = empId,
                .Year = year,
                .Month = month,
                .IsFinalized = True,
                .FinalizedAt = DateTime.Now,
                .FinalizedBy = userName
            })

            Dim jsOut As New System.Web.Script.Serialization.JavaScriptSerializer()
            System.IO.File.WriteAllText(FilePath, jsOut.Serialize(all))
        Catch
        End Try
    End Sub
End Class

<Serializable()>
Public Class SalaryPayment
    Public Property PaymentId As String = Guid.NewGuid().ToString("N")
    Public Property EmployeeId As String
    Public Property Year As Integer
    Public Property Month As Integer
    Public Property Amount As Decimal
    Public Property PaymentDate As DateTime
    Public Property PaymentChannel As String
    Public Property CreatedBy As String
End Class

Public Class SalaryPaymentHelper
    Private Shared ReadOnly FilePath As String = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/SalaryPayments.json")

    Public Shared Function LoadAll() As List(Of SalaryPayment)
        Try
            If System.IO.File.Exists(FilePath) Then
                Dim json = System.IO.File.ReadAllText(FilePath)
                Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
                Return js.Deserialize(Of List(Of SalaryPayment))(json)
            End If
        Catch
        End Try
        Return New List(Of SalaryPayment)()
    End Function

    Public Shared Sub Save(ByVal p As SalaryPayment)
        Try
            Dim all = LoadAll()
            all.Add(p)
            Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
            System.IO.File.WriteAllText(FilePath, js.Serialize(all))
        Catch
        End Try
    End Sub

    Public Shared Function GetTotalPaid(empId As String, year As Integer, month As Integer) As Decimal
        Dim all = LoadAll()
        Return all.Where(Function(p) p.EmployeeId = empId AndAlso p.Year = year AndAlso p.Month = month).Sum(Function(p) p.Amount)
    End Function
End Class

<Serializable()>
Public Class PayrollResult
    Public Property EmployeeId As String
    Public Property Name As String
    Public Property Role As String
    Public Property Initials As String
    Public Property PeriodDisplay As String
    Public Property WorkedDays As Integer
    Public Property EligibleDays As Integer
    Public Property WorkSundays As Integer
    Public Property SundaysCount As Integer
    Public Property CasualLeave As Integer
    Public Property BaseSalaryVal As Decimal
    Public Property GrossPay As Decimal
    Public Property Bonus As Decimal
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
    Public Property IsLocked As Boolean
    Public Property PhotoPath As String
    Public Property Branch As String
    Public Property Department As String
    Public Property DailyRate As Decimal
    Public Property HourlyRate As Decimal
    Public Property SystemAbsentDays As Integer
End Class

Public Class PayrollCalculator
    Public Shared Function Calculate(emp As Employee, year As Integer, month As Integer,
                                  attendanceRecords As List(Of AttendanceRecord),
                                  rules As StatutoryRules,
                                  holidaysList As List(Of Holidays.HolidayLedgerRecord)) As PayrollResult

        Dim daysInMonth As Integer = DateTime.DaysInMonth(year, month)
        Dim workedDays As Integer = 0
        Dim workedSundays As Integer = 0
        Dim totalSundaysInMonth As Integer = 0
        Dim absentDays As Integer = 0
        Dim casualLeaveDays As Integer = 0
        
        ' Calculate working days in month (excluding Sundays and Unpaid Holidays)
        Dim eligibleDaysCount As Integer = 0
        For d As Integer = 1 To daysInMonth
            Dim dDate As New DateTime(year, month, d)
            Dim isSunday As Boolean = (dDate.DayOfWeek = DayOfWeek.Sunday)
            If isSunday Then totalSundaysInMonth += 1
            
            Dim empBranch = If(emp.Branch IsNot Nothing, emp.Branch.Trim(), "")
            Dim holiday = Holidays.CheckIsHoliday(dDate, empBranch)

            If Not isSunday Then
                If holiday Is Nothing OrElse holiday.IsPaid Then
                    eligibleDaysCount += 1
                End If
            End If

            ' Attendance logic
            Dim rec = attendanceRecords.FirstOrDefault(Function(a) a.AttendanceDate.Date = dDate)
            If rec IsNot Nothing Then
                Dim status = rec.Status.ToLower()
                If status = "present" OrElse status = "onduty" OrElse status = "on duty" Then
                    If isSunday Then workedSundays += 1 Else workedDays += 1
                ElseIf status = "halfday" OrElse status = "half day" Then
                    If Not isSunday Then workedDays += 1
                ElseIf status = "absent" Then
                    ' If it's a holiday, don't count as absent day (LOP)
                    If holiday Is Nothing Then
                        absentDays += 1
                    End If
                ElseIf status = "leave" Then
                    casualLeaveDays += 1
                End If
            ElseIf dDate < DateTime.Today.Date Then
                If Not isSunday AndAlso (holiday Is Nothing OrElse Not holiday.IsPaid) Then
                    absentDays += 1
                End If
            End If
        Next

        ' Overrides
        Dim ov = PayrollOverrideHelper.GetForEmployee(emp.Id, year, month)
        Dim bonusVal As Decimal = If(ov IsNot Nothing, ov.Bonus, 0)
        Dim otherDedVal As Decimal = 0
        Dim otherDeductionDetails As New List(Of String)()
        Dim advanceOverride As Decimal = If(ov IsNot Nothing, ov.AdvanceOverride, 0)
        Dim otHoursOverride As Decimal? = If(ov IsNot Nothing, ov.OTHoursOverride, Nothing)
        
        ' Attendance Overrides
        If ov IsNot Nothing Then
            If ov.WorkedDaysOverride.HasValue Then workedDays = ov.WorkedDaysOverride.Value
            If ov.WorkSundaysOverride.HasValue Then workedSundays = ov.WorkSundaysOverride.Value
            If ov.CasualLeaveOverride.HasValue Then casualLeaveDays = ov.CasualLeaveOverride.Value
            
            ' Re-calculate absent days based on overrides to keep LOP accurate
            ' eligibleDaysCount = workedDays + absentDays + casualLeaveDays
            absentDays = eligibleDaysCount - workedDays - casualLeaveDays
            If absentDays < 0 Then absentDays = 0
        End If

        ' Rates Calculation
        Dim baseSalary As Decimal = If(emp.BaseSalary > 0, emp.BaseSalary, 20000D)
        Dim dailyRate As Decimal = If(emp.PerDay > 0, emp.PerDay, baseSalary / 30D)
        Dim hourlyRate As Decimal = If(emp.PerHour > 0, emp.PerHour, dailyRate / 8D)
        Dim otRate As Decimal = hourlyRate
        Dim otPayVal As Decimal = 0

        ' Tenure check for CL eligibility (6 months after joining)
        Dim doj As DateTime
        Dim isCLEligible As Boolean = False
        Dim dojFormats As String() = {"dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy"}
        
        If Not String.IsNullOrEmpty(emp.JoinedDate) AndAlso (DateTime.TryParseExact(emp.JoinedDate, dojFormats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, doj) OrElse DateTime.TryParse(emp.JoinedDate, doj)) Then
            Dim targetMonthDate As New DateTime(year, month, 1)
            Dim totalMonths = ((targetMonthDate.Year - doj.Year) * 12) + targetMonthDate.Month - doj.Month
            If totalMonths > 6 Then isCLEligible = True
        End If

        ' Late Deduction Calculation
        Dim lateDeductionVal As Decimal = 0
        Try
            empAttendance.InitializeData()
            Dim approvedLate = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "Late Arrival" AndAlso r.Status = "Approved" AndAlso r.EmployeeId.Equals(emp.Id, StringComparison.OrdinalIgnoreCase)).ToList()

            For Each rec In attendanceRecords.Where(Function(a) Not String.IsNullOrEmpty(a.InTime) AndAlso a.InTime <> "-")
                If TimeHelper.IsLateWithShift(rec.InTime, If(emp IsNot Nothing, emp.Shift, ""), rec.AttendanceDate) Then
                    Dim dtStr1 = rec.AttendanceDate.ToString("yyyy-MM-dd")
                    Dim dtStr2 = rec.AttendanceDate.ToString("dd/MM/yyyy")
                    Dim matchingReq = approvedLate.FirstOrDefault(Function(r) r IsNot Nothing AndAlso Not String.IsNullOrEmpty(r.Details) AndAlso (r.Details.Contains("Late Date: " & dtStr1) OrElse r.Details.Contains("Late Date: " & dtStr2)))
                    If matchingReq IsNot Nothing Then
                        ' In the Late Ledger, only approved lates have deductions as per new workflow.
                        Dim cutoff As New TimeSpan(9, 40, 0)
                        If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.Shift) Then
                            Dim shiftText = emp.Shift
                            Dim m = System.Text.RegularExpressions.Regex.Match(shiftText, "(\d{1,2}[:.]\d{2}\s*(?:AM|PM|am|pm)?)")
                            If m.Success Then
                                Dim parsedStart As DateTime
                                If DateTime.TryParse(m.Groups(1).Value.Replace(".", ":"), parsedStart) Then
                                    cutoff = parsedStart.TimeOfDay.Add(New TimeSpan(0, 10, 0))
                                End If
                            Else
                                Dim sLower = shiftText.ToLower()
                                If sLower.Contains("10") AndAlso sLower.Contains("7") Then
                                    cutoff = New TimeSpan(10, 10, 0)
                                ElseIf sLower.Contains("9:00") OrElse sLower.Contains("09:00") Then
                                    cutoff = New TimeSpan(9, 10, 0)
                                ElseIf sLower.Contains("9:30") OrElse sLower.Contains("09:30") Then
                                    cutoff = New TimeSpan(9, 40, 0)
                                End If
                            End If
                        End If

                        If rec.AttendanceDate.DayOfWeek = DayOfWeek.Sunday Then
                            cutoff = New TimeSpan(10, 12, 0)
                        End If
                        
                        Dim actualTime As DateTime
                        If DateTime.TryParse(rec.InTime, actualTime) Then
                            actualTime = rec.AttendanceDate.Date.Add(actualTime.TimeOfDay)
                            Dim lateCutoff As New DateTime(rec.AttendanceDate.Year, rec.AttendanceDate.Month, rec.AttendanceDate.Day, cutoff.Hours, cutoff.Minutes, cutoff.Seconds)
                            If actualTime > lateCutoff Then
                                Dim lateMinsCount = CInt((actualTime - lateCutoff).TotalMinutes)
                                
                                Dim minRate As Decimal = 100D / 60D
                                If emp IsNot Nothing AndAlso emp.BaseSalary > 0 Then
                                    ' Calculate based on 8 working hours per day as per Late Ledger
                                    Dim perDay As Decimal = emp.BaseSalary / 30D
                                    Dim perHour As Decimal = perDay / 8D
                                    minRate = perHour / 60D
                                ElseIf emp IsNot Nothing AndAlso emp.PerHour > 0 Then
                                    minRate = emp.PerHour / 60D
                                End If
                                
                                Dim lateAmount = Math.Round(CDec(Math.Max(0, lateMinsCount) * minRate), 2)
                                lateDeductionVal += lateAmount
                                If lateAmount > 0 Then
                                    otherDeductionDetails.Add(String.Format("Late Arrival - {0}: {1} mins, Rs.{2}",
                                        rec.AttendanceDate.ToString("dd-MM-yyyy"),
                                        lateMinsCount,
                                        lateAmount.ToString("N2")))
                                End If
                            End If
                        End If
                    End If
                End If
            Next
        Catch
        End Try
        
        otherDedVal += lateDeductionVal
        
        ' Permission (Half-Day) Deduction Calculation
        Dim permissionDedVal As Decimal = 0
        Try
            Dim approvedPermissionReqNos = empAttendance.EmpRequests.
                Where(Function(r) r IsNot Nothing AndAlso r.Status = "Approved" AndAlso r.EmployeeId.Equals(emp.Id, StringComparison.OrdinalIgnoreCase) AndAlso
                      (r.RequestType.Equals("Permission", StringComparison.OrdinalIgnoreCase) OrElse r.RequestType.Equals("Half Day", StringComparison.OrdinalIgnoreCase))).
                Select(Function(r) r.RequestNo).
                ToList()

            ' Rule: 1.5 hours free per month if > 6 months seniority
            Dim clUsedThisMonth As Boolean = False
            
            ' Re-sort attendance to ensure we apply CL to the earliest permission
            For Each rec In attendanceRecords.Where(Function(a) a.Status.ToLower() = "halfday" AndAlso Not String.IsNullOrEmpty(a.RequestNo) AndAlso approvedPermissionReqNos.Contains(a.RequestNo)).OrderBy(Function(a) a.AttendanceDate)
                Dim calcDur As Double = 0
                Dim displayHours As String = rec.PermissionHours
                
                ' Duration Parsing (Matches PermissionLedger.aspx.vb)
                If Not String.IsNullOrEmpty(displayHours) AndAlso displayHours.Contains(" to ") Then
                    Dim timeParts = displayHours.Split(New String() {" to "}, StringSplitOptions.None)
                    If timeParts.Length = 2 Then
                        Dim t1, t2 As DateTime
                        If DateTime.TryParse(timeParts(0), t1) AndAlso DateTime.TryParse(timeParts(1), t2) Then
                            Dim dur = (t2 - t1).TotalHours
                            If dur < 0 Then dur += 24
                            calcDur = dur
                        End If
                    End If
                End If
                
                If calcDur = 0 Then
                    If Not String.IsNullOrEmpty(displayHours) Then
                        Double.TryParse(displayHours.Replace(" Hours", "").Trim(), calcDur)
                    End If
                    If calcDur = 0 Then
                        Dim dtIn, dtOut As DateTime
                        If DateTime.TryParse(rec.InTime, dtIn) AndAlso DateTime.TryParse(rec.OutTime, dtOut) Then
                            calcDur = (dtOut.TimeOfDay - dtIn.TimeOfDay).TotalHours
                        End If
                    End If
                    
                    ' Fallback for Half Day requests (which usually don't have explicit hours)
                    If calcDur = 0 AndAlso Not String.IsNullOrEmpty(rec.HalfDayReason) Then
                        calcDur = 4.0 ' Standard Half Day
                    End If
                End If

                Dim deductionHours As Double = calcDur
                ' Apply CL Logic (1.5 hrs free for first permission of month if senior)
                If isCLEligible AndAlso Not clUsedThisMonth Then
                    Dim freeApplied = Math.Min(calcDur, 1.5)
                    deductionHours = calcDur - freeApplied
                    clUsedThisMonth = True
                End If

                If deductionHours > 0 Then
                    Dim permissionHourlyRate As Decimal = (baseSalary / 30D) / 8D
                    Dim permissionAmount = Math.Round(CDec(deductionHours) * permissionHourlyRate, 2)
                    permissionDedVal += permissionAmount
                    If permissionAmount > 0 Then
                        Dim requestLabel As String = "Permission / Half Day"
                        If Not String.IsNullOrWhiteSpace(rec.PermissionReason) Then
                            requestLabel = rec.PermissionReason.Trim()
                        ElseIf Not String.IsNullOrWhiteSpace(rec.HalfDayReason) Then
                            requestLabel = rec.HalfDayReason.Trim()
                        End If

                        otherDeductionDetails.Add(String.Format("{0} - {1}: {2} hrs, Rs.{3}",
                            requestLabel,
                            rec.AttendanceDate.ToString("dd-MM-yyyy"),
                            Math.Round(deductionHours, 2).ToString("0.##"),
                            permissionAmount.ToString("N2")))
                    End If
                End If
            Next
        Catch
        End Try
        
        otherDedVal += Math.Round(permissionDedVal, 2)


        ' OT Calculation - Strict Approval Workflow
        Dim otTotalMinutes As Integer = 0
        Try
            Dim approvedOTRequests = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "OT Reg" AndAlso r.Status = "Approved" AndAlso r.EmployeeId.Equals(emp.Id, StringComparison.OrdinalIgnoreCase)).ToList()

            For Each rec In attendanceRecords.Where(Function(a) Not String.IsNullOrEmpty(a.OutTime) AndAlso a.OutTime <> "-")
                Dim dtStr1 = rec.AttendanceDate.ToString("yyyy-MM-dd")
                Dim dtStr2 = rec.AttendanceDate.ToString("dd/MM/yyyy")
                
                Dim matchingReq = approvedOTRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.Details.Contains("OT Date: " & dtStr1) OrElse r.Details.Contains("OT Date: " & dtStr2))
                
                If matchingReq IsNot Nothing Then
                    ' Skip OT calculation if status is On Duty as per user requirement
                    If rec.Status.Equals("onduty", StringComparison.OrdinalIgnoreCase) OrElse rec.Status.Equals("on duty", StringComparison.OrdinalIgnoreCase) Then
                        Continue For
                    End If

                    Dim expectedOutTime As New TimeSpan(18, 0, 0) ' Default 6 PM
                    
                    If Not String.IsNullOrEmpty(emp.Shift) Then
                        Dim shiftText = emp.Shift.ToUpper()
                        Dim m = System.Text.RegularExpressions.Regex.Matches(shiftText, "(\d{1,2}[:.]\d{2}\s*(?:AM|PM)?)")
                        If m.Count >= 2 Then
                            Dim dtEnd As DateTime
                            If DateTime.TryParse(m(1).Value.Replace(".", ":"), dtEnd) Then expectedOutTime = dtEnd.TimeOfDay
                        End If
                    End If

                    Dim dtActualOut As DateTime
                    If DateTime.TryParse(rec.OutTime, dtActualOut) Then
                        Dim outTimeOfDay = dtActualOut.TimeOfDay
                        Dim extraMin As Double = 0
                        If outTimeOfDay < New TimeSpan(6, 0, 0) Then outTimeOfDay = outTimeOfDay.Add(New TimeSpan(24, 0, 0))
                        If outTimeOfDay > expectedOutTime Then
                            extraMin = (outTimeOfDay - expectedOutTime).TotalMinutes
                        End If
                        If extraMin >= 45 Then
                            ' Use full extra time if it meets the 45-min threshold ("thani 45 min" means threshold only)
                            Dim otMin = extraMin
                            Dim hourlyRateLocal As Decimal = If(emp.PerHour > 0, emp.PerHour, (If(emp.BaseSalary > 0, emp.BaseSalary, 20000D) / 30D) / 8D)
                            Dim minRateLocal As Decimal = Math.Round(hourlyRateLocal / 60D, 2)
                            otPayVal += CDec(Math.Round(otMin) * minRateLocal)
                            otTotalMinutes += CInt(Math.Round(otMin))
                        End If
                    End If
                End If
            Next
        Catch
        End Try
        
        Dim otHoursTotal As Decimal = CDec(otTotalMinutes / 60.0)
        If otHoursOverride.HasValue Then 
            otHoursTotal = otHoursOverride.Value
            otTotalMinutes = CInt(Math.Round(otHoursTotal * 60))
        End If

        ' Apply CL rules: 
        ' 1. If not eligible, all leave becomes LOP (absent)
        ' 2. If eligible, max 1 check per month, excess becomes LOP
        Dim clEncashmentVal As Decimal = 0
        If Not isCLEligible Then
            absentDays += casualLeaveDays
            casualLeaveDays = 0
        Else
            If casualLeaveDays > 1 Then
                Dim excessLeave = casualLeaveDays - 1
                absentDays += excessLeave
                casualLeaveDays = 1
            ElseIf casualLeaveDays = 0 AndAlso absentDays = 0 Then
                ' User came for full month without leave, give them 1 day extra salary
                clEncashmentVal = Math.Round(dailyRate, 2)
            End If
        End If

        Dim otMinRate As Decimal = Math.Round(otRate / 60D, 2)
        ' otPayVal is already calculated above in the loop
        Dim lossOfPayVal As Decimal = Math.Round(absentDays * dailyRate, 2)
        Dim sundayWorkedPayVal As Decimal = Math.Round(workedSundays * dailyRate, 2)

        Dim gross As Decimal = baseSalary + sundayWorkedPayVal + otPayVal - lossOfPayVal + clEncashmentVal
        Dim esiAmountVal As Decimal = 0
        If emp.IsESIEligible Then
            esiAmountVal = Math.Round(gross * (rules.EsiEmployeeRate / 100D), 2)
        End If
        Dim pfAmountVal As Decimal = 0 ' As requested, do not deduct PF for anyone

        ' Advance from reimbursement proxy
        Dim advanceTotal As Decimal = attendanceRecords.Sum(Function(r) r IsNot Nothing AndAlso r.ReimbursementAmount)
        If advanceOverride > 0 Then advanceTotal = advanceOverride

        Dim netSal As Decimal = gross + bonusVal - esiAmountVal - pfAmountVal - advanceTotal - otherDedVal
        If netSal < 0 Then netSal = 0

        Dim statusRecord = PayrollStatusHelper.GetStatus(year, month, emp.Id)

        Return New PayrollResult With {
            .EmployeeId = emp.Id,
            .Name = emp.Name,
            .Role = emp.Designation,
            .Initials = emp.Initials,
            .PeriodDisplay = New DateTime(year, month, 1).ToString("MMM yyyy").ToUpper(),
            .EligibleDays = eligibleDaysCount,
            .WorkedDays = workedDays,
            .WorkSundays = workedSundays,
            .SundaysCount = totalSundaysInMonth,
            .CasualLeave = casualLeaveDays,
            .BaseSalaryVal = baseSalary,
            .GrossPay = gross + bonusVal,
            .Bonus = bonusVal,
            .OTHours = otHoursTotal,
            .OTPay = otPayVal,
            .SundayWorkedPay = sundayWorkedPayVal,
            .EsiAmount = esiAmountVal,
            .PFAmount = pfAmountVal,
            .OtherDeduction = otherDedVal,
            .OtherDeductionDetails = If(otherDeductionDetails.Count > 0,
                String.Join("||", otherDeductionDetails),
                "No approved late / permission / half-day deduction"),
            .Advance = advanceTotal,
            .LossOfPay = lossOfPayVal,
            .CLEncashment = clEncashmentVal,
            .NetSalary = netSal,
            .ESIEnabled = emp.IsESIEligible,
            .PFEnabled = False, ' As requested, PF Not Eligible for everyone
            .IsLocked = statusRecord.IsFinalized,
            .PhotoPath = emp.PhotoPath,
            .Branch = emp.Branch,
            .Department = emp.Dept,
            .DailyRate = dailyRate,
            .HourlyRate = hourlyRate,
            .SystemAbsentDays = absentDays
        }
    End Function
End Class

Public Class EmployeeHelper
    Public Shared Function Load(Optional activeOnly As Boolean = True) As List(Of Employee)
        Dim list As New List(Of Employee)()
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim sql As String = "SELECT CreateID, EmploymentID, FullName, Designation, Department, Branch, PhotoPath, Shift, BaseSalary, PerDay, PerHour, IsESIEligible, IsPFEligible, DateOfJoining, RelievedDate, IsActive, ProbationMonths FROM Employees"
            If activeOnly Then
                sql &= " WHERE IsActive = 1 OR IsActive IS NULL"
            Else
                sql &= " WHERE IsActive = 0"
            End If
            sql &= " ORDER BY FullName"
            
            Dim dt As System.Data.DataTable = db.GETDATA(sql)
            If dt IsNot Nothing Then
                For Each row As System.Data.DataRow In dt.Rows
                    Dim empId As String = If(IsDBNull(row("CreateID")), row("EmploymentID").ToString(), row("CreateID").ToString()).Trim()
                    If String.IsNullOrEmpty(empId) Then empId = row("EmploymentID").ToString().Trim()
                    
                    Dim name As String = row("FullName").ToString()
                    Dim initials As String = ""
                    Dim parts As String() = name.Trim().Split(New Char() {" "c}, StringSplitOptions.RemoveEmptyEntries)
                    If parts.Length >= 2 Then
                        initials = parts(0).Substring(0, 1).ToUpper() & parts(parts.Length - 1).Substring(0, 1).ToUpper()
                    ElseIf parts.Length = 1 AndAlso parts(0).Length > 0 Then
                        initials = parts(0).Substring(0, 1).ToUpper()
                    End If

                    list.Add(New Employee With {
                        .Id = If(String.IsNullOrEmpty(empId), "EMP", empId),
                        .OfficialId = row("EmploymentID").ToString().Trim(),
                        .Name = name,
                        .Role = row("Designation").ToString(),
                        .Designation = row("Designation").ToString(),
                        .Dept = If(IsDBNull(row("Department")), "", row("Department").ToString()),
                        .Initials = initials,
                        .Branch = If(IsDBNull(row("Branch")), "", row("Branch").ToString()),
                        .PhotoPath = If(IsDBNull(row("PhotoPath")), "", row("PhotoPath").ToString()),
                        .Shift = If(IsDBNull(row("Shift")), "", row("Shift").ToString()),
                        .BaseSalary = If(IsDBNull(row("BaseSalary")), 0, Convert.ToDecimal(row("BaseSalary"))),
                        .PerDay = If(IsDBNull(row("PerDay")), 0, Convert.ToDecimal(row("PerDay"))),
                        .PerHour = If(IsDBNull(row("PerHour")), 0, Convert.ToDecimal(row("PerHour"))),
                        .IsESIEligible = If(IsDBNull(row("IsESIEligible")), False, Convert.ToBoolean(row("IsESIEligible"))),
                        .IsPFEligible = If(IsDBNull(row("IsPFEligible")), False, Convert.ToBoolean(row("IsPFEligible"))),
                        .IsActive = If(IsDBNull(row("IsActive")), True, Convert.ToBoolean(row("IsActive"))),
                        .JoinedDate = If(IsDBNull(row("DateOfJoining")), "", Convert.ToDateTime(row("DateOfJoining")).ToString("dd-MM-yyyy")),
                        .RelievedDate = If(IsDBNull(row("RelievedDate")), Nothing, Convert.ToDateTime(row("RelievedDate"))),
                        .ProbationMonths = If(IsDBNull(row("ProbationMonths")), 0, Convert.ToInt32(row("ProbationMonths")))
                    })
                Next
            End If
        Catch
        End Try
        Return list
    End Function
End Class


