import re

with open('GlobalModels.vb', 'r', encoding='utf-8') as f:
    text = f.read()

replacement = '''    Public Shared Function GetEffectivePermissionHours(empId As String, targetDate As DateTime, Optional permHours As String = "") As String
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
                Dim match = System.Text.RegularExpressions.Regex.Match(shiftText, "(\\d{1,2}:\\d{2}\\s*(?:AM|PM|am|pm))")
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
    End Function'''

# Use string replace to avoid re.sub escape issues
match = re.search(r'Public Shared Function IsLateWithShift.*?End Function', text, re.DOTALL)
if match:
    text = text[:match.start()] + replacement + text[match.end():]

with open('GlobalModels.vb', 'w', encoding='utf-8') as f:
    f.write(text)

print("Updated GlobalModels.vb")

def patch_caller(file_path, old_call, new_call):
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    content = content.replace(old_call, new_call)
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"Patched {file_path}")

patch_caller('empAttendance.aspx.vb', 'IsLateWithShift(record.InTime, ActiveShiftText, targetDate)', 'IsLateWithShift(record.InTime, ActiveShiftText, targetDate, "", ActiveEmployeeId)')
patch_caller('Attendance.aspx.vb', 'IsLateWithShift(record.InTime, If(emp IsNot Nothing, emp.Shift, ""), attendanceDate)', 'IsLateWithShift(record.InTime, If(emp IsNot Nothing, emp.Shift, ""), attendanceDate, record.PermissionHours, record.EmployeeId)')
patch_caller('Dashboard.aspx.vb', 'IsLateWithShift(a.InTime, If(emp IsNot Nothing, emp.Shift, ""), a.AttendanceDate)', 'IsLateWithShift(a.InTime, If(emp IsNot Nothing, emp.Shift, ""), a.AttendanceDate, a.PermissionHours, a.EmployeeId)')
