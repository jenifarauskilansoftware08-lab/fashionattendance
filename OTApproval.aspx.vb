Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.UI
Imports System.Web.UI.WebControls

Partial Public Class OTApproval
    Inherits System.Web.UI.Page

    Protected lblHistoryTotalCount As Label
    Protected txtHistoryMonthFilter As TextBox
    Protected txtGlobalDateFilter As TextBox
    Protected txtGlobalMonthFilter As TextBox
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        ' Check admin login
        If Session("AdminId") Is Nothing AndAlso Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
        End If

        If txtHistoryMonthFilter IsNot Nothing Then txtHistoryMonthFilter.Attributes("type") = "month"
        If txtGlobalMonthFilter IsNot Nothing Then txtGlobalMonthFilter.Attributes("type") = "month"

        If Not IsPostBack Then
            BindGrid()
        End If
    End Sub

    Private Sub ConfigureDateFilter(input As TextBox)
        If input Is Nothing Then Return

        input.Attributes("type") = "text"
        input.Attributes("placeholder") = "dd/mm/yyyy"
        input.Attributes("inputmode") = "numeric"
        input.Attributes("maxlength") = "10"
        input.Attributes("pattern") = "\d{2}/\d{2}/\d{4}"
    End Sub

    Private Function TryParseDateFilter(value As String, ByRef parsedDate As DateTime) As Boolean
        If String.IsNullOrWhiteSpace(value) Then Return False

        Dim formats = New String() {"dd/MM/yyyy", "d/M/yyyy", "dd-MM-yyyy", "d-M-yyyy", "yyyy-MM-dd", "dd-MM-yyyy hh:mm tt", "dd/MM/yyyy hh:mm tt", "dd-MM-yyyy HH:mm", "dd/MM/yyyy HH:mm", "yyyy-MM-dd HH:mm"}
        Return DateTime.TryParseExact(value.Trim(), formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, parsedDate)
    End Function

    Private Sub NormalizeDateFilterText(input As TextBox)
        If input Is Nothing OrElse String.IsNullOrWhiteSpace(input.Text) Then Return

        Dim parsedDate As DateTime
        If TryParseDateFilter(input.Text, parsedDate) Then
            input.Text = parsedDate.ToString("dd/MM/yyyy")
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        ConfigureDateFilter(txtGlobalDateFilter)
        ConfigureDateFilter(txtDateFilter)
        NormalizeDateFilterText(txtGlobalDateFilter)
        NormalizeDateFilterText(txtDateFilter)
    End Sub
    Protected Function GetAvatarHtml(photoPath As Object, employeeName As Object) As String
        Dim path As String = If(photoPath IsNot Nothing, photoPath.ToString(), "")
        Dim name As String = If(employeeName IsNot Nothing, employeeName.ToString(), "")
        Dim initials As String = If(Not String.IsNullOrEmpty(name), name.Substring(0, 1).ToUpper(), "E")

        If Not String.IsNullOrEmpty(path) Then
            Try
                Dim physicalPath As String = Server.MapPath(path)
                If IO.File.Exists(physicalPath) Then
                    Return String.Format("<img src='{0}' class='avatar-img' />", path)
                End If
            Catch
            End Try
        End If
        Return initials
    End Function

    Private Sub BindGrid()
        ' Fetch latest attendance and requests
        Attendance.InitializeData()
        empAttendance.InitializeData()

        Dim isModified As Boolean = False
        Dim currentMonthStart As New DateTime(DateTime.Now.Year, DateTime.Now.Month, 1)
        
        ' Purge old OT requests from previous months OR pending system-detected OT to force recalculation
        Dim removedCount = empAttendance.EmpRequests.RemoveAll(Function(r)
If r IsNot Nothing AndAlso r.RequestType IsNot Nothing AndAlso r.RequestType.Trim().StartsWith("OT Reg", StringComparison.OrdinalIgnoreCase) Then
                                                                        Dim datePart As String = ""
                                                                        If Not String.IsNullOrEmpty(r.Details) AndAlso r.Details.IndexOf("OT Date:", StringComparison.OrdinalIgnoreCase) >= 0 Then
                                                                            Try
                                                                                Dim parts = r.Details.Split(","c)
                                                                                For Each p In parts
                                                                                    Dim part = p.Trim()
                                                                                    If part.StartsWith("OT Date:", StringComparison.OrdinalIgnoreCase) Then
                                                                                        datePart = part.Substring(8).Trim()
                                                                                        Exit For
                                                                                    End If
                                                                                Next
                                                                            Catch
                                                                            End Try
                                                                        End If
                                                                        
                                                                        Dim d As DateTime
                                                                        Dim isOld = False
                                                                        Dim formats() As String = {"dd/MM/yyyy", "yyyy-MM-dd", "dd-MM-yyyy", "MM/dd/yyyy"}
                                                                        If Not String.IsNullOrEmpty(datePart) AndAlso (DateTime.TryParseExact(datePart, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, d) OrElse DateTime.TryParse(datePart, d)) Then
                                                                            isOld = (d < currentMonthStart)
                                                                        End If

                                                                        Dim isPendingSystemOT = (r.Status = "Pending" AndAlso Not String.IsNullOrEmpty(r.Details) AndAlso r.Details.IndexOf("System Auto-Detected OT", StringComparison.OrdinalIgnoreCase) >= 0)

                                                                        Return isOld OrElse isPendingSystemOT
                                                                    End If
                                                                    Return False
                                                                End Function)
        If removedCount > 0 Then isModified = True
        
        ' Fetch all OT requests after purge
        Dim allOT_All = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType IsNot Nothing AndAlso r.RequestType.Trim().StartsWith("OT Reg", StringComparison.OrdinalIgnoreCase)).ToList()

        ' Auto-generate pending requests for any OT > 45 mins (Scan current month only)
        Dim loopIdx As Integer = 0

        For Each rec In Attendance.AttendanceData
            ' Only scan current month records
            If rec.AttendanceDate < currentMonthStart Then Continue For
            
            If String.IsNullOrEmpty(rec.OutTime) OrElse rec.OutTime = "-" Then Continue For
            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = rec.EmployeeId)
            If emp Is Nothing Then Continue For
            
            Dim endH As Integer = 18
            Dim endM As Integer = 0

            If Not String.IsNullOrEmpty(emp.Shift) Then
                Dim shiftText = emp.Shift.ToUpper()
                Dim matches = System.Text.RegularExpressions.Regex.Matches(shiftText, "(\d{1,2}[:.]\d{2}\s*(?:AM|PM)?)")
                If matches.Count >= 2 Then
                    Dim endTimeStr = matches(1).Value.Replace(".", ":")
                    Dim dtEnd As DateTime
                    If DateTime.TryParse(endTimeStr, dtEnd) Then
                        endH = dtEnd.Hour
                        endM = dtEnd.Minute
                    End If
                Else
                    If shiftText.Contains("10") AndAlso shiftText.Contains("7") Then
                        endH = 19
                        endM = 0
                    ElseIf shiftText.Contains("9:30") OrElse shiftText.Contains("09:30") OrElse shiftText.Contains("6:30") Then
                        endH = 18
                        endM = 30
                    End If
                End If
            End If

            Dim expectedOutTime As TimeSpan = New TimeSpan(endH, endM, 0)
            Dim dtActualOut As DateTime
            If DateTime.TryParse(rec.OutTime, dtActualOut) Then
                Dim outTimeOfDay = dtActualOut.TimeOfDay
                If outTimeOfDay < New TimeSpan(6, 0, 0) Then outTimeOfDay = outTimeOfDay.Add(New TimeSpan(24, 0, 0))
                
                ' Threshold check: 45 minutes past shift end
                Dim extraMinutes = (outTimeOfDay - expectedOutTime).TotalMinutes
                If extraMinutes >= 45 Then
                    Dim dtStr1 = rec.AttendanceDate.ToString("yyyy-MM-dd")
                    Dim dtStr2 = rec.AttendanceDate.ToString("dd/MM/yyyy")
                    Dim dtStr3 = rec.AttendanceDate.ToString("dd-MM-yyyy")
                    Dim matchingReq = allOT_All.FirstOrDefault(Function(r) r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Trim().Equals(emp.Id.Trim(), StringComparison.OrdinalIgnoreCase) AndAlso r.Details IsNot Nothing AndAlso (r.Details.IndexOf("OT Date: " & dtStr1, StringComparison.OrdinalIgnoreCase) >= 0 OrElse r.Details.IndexOf("OT Date: " & dtStr2, StringComparison.OrdinalIgnoreCase) >= 0 OrElse r.Details.IndexOf("OT Date: " & dtStr3, StringComparison.OrdinalIgnoreCase) >= 0 OrElse r.Details.IndexOf("OT Date:" & dtStr1, StringComparison.OrdinalIgnoreCase) >= 0 OrElse r.Details.IndexOf("OT Date:" & dtStr2, StringComparison.OrdinalIgnoreCase) >= 0 OrElse r.Details.IndexOf("OT Date:" & dtStr3, StringComparison.OrdinalIgnoreCase) >= 0))
                    
                    If matchingReq Is Nothing Then
                        Dim otMinutes = extraMinutes
                        Dim hrsDisplay As String = TimeHelper.FormatHours(otMinutes / 60.0)
                        Dim punchTimeRange As String = $"{DateTime.Parse(rec.InTime).ToString("hh:mm tt")} - {dtActualOut.ToString("hh:mm tt")}"
                        
                        ' Generate sequential RequestNo (e.g., OT001, OT002...)
                        Dim nextNum As Integer = allOT_All.Count + 1
                        Dim reqNo As String = "OT" & nextNum.ToString("D3")
                        
                        While allOT_All.Any(Function(r) r.RequestNo = reqNo)
                            nextNum += 1
                            reqNo = "OT" & nextNum.ToString("D3")
                        End While

                        Dim newReq As New EmpRequest With {
                            .RequestNo = reqNo,
                            .EmployeeId = emp.Id,
                            .EmployeeName = emp.Name,
                            .Branch = emp.Branch,
                            .RequestType = "OT Reg",
                            .RequestDateTime = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt"),
                            .Status = "Pending",
                            .Details = $"OT Date: {dtStr2}, Time: {punchTimeRange}, Total Hours: {hrsDisplay}, Reason: System Auto-Detected OT"
                        }
                        empAttendance.EmpRequests.Add(newReq)
                        allOT_All.Add(newReq)
                        isModified = True
                        loopIdx += 1
                    End If
                End If
            End If
        Next
        
        If isModified Then
            empAttendance.SaveRequestsToFile()
        End If

        ' Only display OT requests for the current month onwards
        Dim allOT = allOT_All.Where(Function(r)
If r IsNot Nothing AndAlso Not String.IsNullOrEmpty(r.Details) AndAlso r.Details.IndexOf("OT Date:", StringComparison.OrdinalIgnoreCase) >= 0 Then
                                            Try
                                                Dim parts = r.Details.Split(","c)
                                                For Each p In parts
                                                    Dim part = p.Trim()
                                                    If part.StartsWith("OT Date:", StringComparison.OrdinalIgnoreCase) Then
                                                        Dim datePart = part.Substring(8).Trim()
                                                        Dim d As DateTime
                                                        Dim formats() As String = {"dd/MM/yyyy", "yyyy-MM-dd", "dd-MM-yyyy", "MM/dd/yyyy"}
                                                        If DateTime.TryParseExact(datePart, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, d) OrElse DateTime.TryParse(datePart, d) Then
                                                            Return d >= currentMonthStart
                                                        End If
                                                    End If
                                                Next
                                            Catch
                                            End Try
                                        End If
                                        Return True
                                    End Function).ToList()

        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(),
                                      If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))
        Dim isAdmin As Boolean = UserHelper.IsAdmin(currentUserId)

        ' Join with employee data to get photo
        Dim displayList = (From r In allOT
                           Join emp In Attendance.Employees On r.EmployeeId Equals emp.Id
                           Select r, emp).ToList().Select(Function(x)
                                                              Dim otDate As String = ""
                                                              Dim otTime As String = ""
                                                              Dim otHours As String = ""
                                                              Dim otReason As String = ""
                                                              Dim otNotes As String = ""

                                                              Dim userStatus As String = "Pending"
                                                              Dim processedAtStr As String = "---"
                                                              Dim processedAtRaw As DateTime = DateTime.MinValue
                                                              Dim processedBy As String = "---"

                                                              Dim stages = {
                                                                  New With {.Status = x.r.Stage1Status, .By = x.r.Stage1By, .At = x.r.Stage1At},
                                                                  New With {.Status = x.r.Stage2Status, .By = x.r.Stage2By, .At = x.r.Stage2At},
                                                                  New With {.Status = x.r.Stage3Status, .By = x.r.Stage3By, .At = x.r.Stage3At},
                                                                  New With {.Status = x.r.Stage4Status, .By = x.r.Stage4By, .At = x.r.Stage4At},
                                                                  New With {.Status = x.r.Stage5Status, .By = x.r.Stage5By, .At = x.r.Stage5At}
                                                              }
                                                              
                                                              If x.r.Status IsNot Nothing AndAlso x.r.Status <> "Pending" Then
                                                                  userStatus = x.r.Status
                                                                  processedAtStr = If(String.IsNullOrEmpty(x.r.ApprovedAt), "---", x.r.ApprovedAt)
                                                                  processedBy = If(String.IsNullOrEmpty(x.r.ApprovedBy), "---", x.r.ApprovedBy)
                                                                  If Not String.IsNullOrEmpty(x.r.ApprovedAt) Then
                                                                      DateTime.TryParseExact(x.r.ApprovedAt, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                                                                  End If
                                                              Else
                                                                  Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
                                                                  If actStage IsNot Nothing Then
                                                                      userStatus = actStage.Status
                                                                      processedAtStr = actStage.At
                                                                      processedBy = actStage.By
                                                                      DateTime.TryParseExact(actStage.At, "dd-MM-yyyy hh:mm tt", Nothing, Globalization.DateTimeStyles.None, processedAtRaw)
                                                                  End If
                                                              End If

                                                              If Not String.IsNullOrEmpty(x.r.Details) AndAlso x.r.Details.IndexOf("OT Date:", StringComparison.OrdinalIgnoreCase) >= 0 Then
                                                                  Try
                                                                      Dim parts = x.r.Details.Split(","c)
                                                                      For Each p In parts
                                                                          Dim part = p.Trim()
                                                                          If part.StartsWith("OT Date:", StringComparison.OrdinalIgnoreCase) Then otDate = part.Substring(8).Trim()
                                                                          If part.StartsWith("Time:", StringComparison.OrdinalIgnoreCase) Then otTime = part.Substring(5).Trim()
                                                                          If part.StartsWith("Total Hours:", StringComparison.OrdinalIgnoreCase) Then otHours = part.Substring(12).Trim()
                                                                          If part.StartsWith("Reason:", StringComparison.OrdinalIgnoreCase) Then otReason = part.Substring(7).Trim()
                                                                          If part.StartsWith("Notes:", StringComparison.OrdinalIgnoreCase) Then otNotes = part.Substring(6).Trim()
                                                                      Next
                                                                  Catch
                                                                      otNotes = x.r.Details
                                                                  End Try
                                                              Else
                                                                  otNotes = x.r.Details
                                                              End If
                                                              Dim isDeletable As Boolean = False
                                                              Dim reqDtObj As DateTime
                                                              Dim dtFormats() As String = {"dd-MM-yyyy hh:mm tt", "dd-MM-yyyy HH:mm", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm", "dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "MM/dd/yyyy"}
                                                              If DateTime.TryParseExact(x.r.RequestDateTime, dtFormats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, reqDtObj) OrElse DateTime.TryParse(x.r.RequestDateTime, reqDtObj) Then
                                                                  If (DateTime.Now - reqDtObj).TotalDays <= 3.0 Then
                                                                      isDeletable = True
                                                                  End If
                                                              Else
                                                                  isDeletable = True
                                                              End If

                                                              Dim otDtObj As DateTime
                                                              If DateTime.TryParseExact(otDate, dtFormats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, otDtObj) OrElse DateTime.TryParse(otDate, otDtObj) Then
                                                                  If (DateTime.Now - otDtObj).TotalDays <= 3.0 Then
                                                                      isDeletable = True
                                                                  End If
                                                              End If

                                                              Return New With {
                                                                  .QueryReason = x.r.QueryReason,
                                                                  .RequestNo = x.r.RequestNo,
                                                                  .EmployeeId = x.r.EmployeeId,
                                                                  .EmployeeName = x.r.EmployeeName,
                                                                  .Branch = x.r.Branch,
                                                                  .PhotoPath = If(String.IsNullOrEmpty(x.emp.PhotoPath), "", ResolveUrl("~/" & x.emp.PhotoPath)),
                                                                  .RequestDateTime = x.r.RequestDateTime,
                                                                  .OTDate = otDate,
                                                                  .OTTime = otTime,
                                                                  .OTHours = otHours,
                                                                  .Reason = otReason,
                                                                  .Details = otNotes,
                                                                  .UserStatus = userStatus,
                                                                  .ProcessedAt = TimeHelper.FormatDateTime12h(processedAtStr),
                                                                  .ProcessedAtRaw = processedAtRaw,
                                                                  .ProcessedBy = processedBy,
                                                                  .IsDeletable = isDeletable
                                                              }
                                                          End Function).ToList()

        ' Sort lists: Pending (Newest Request), Processed (Newest Action)
        Dim pendingList = displayList.Where(Function(x) x.UserStatus = "Pending") _
            .OrderByDescending(Function(x)
                                   Dim d As DateTime
                                   Return If(DateTime.TryParse(x.RequestDateTime, d), d, DateTime.MinValue)
                               End Function).ToList()

        Dim processedList = displayList.Where(Function(x) x.UserStatus <> "Pending") _
            .OrderByDescending(Function(x) x.ProcessedAtRaw).ToList()
        Dim selectedGlobalDate As DateTime
        If txtGlobalDateFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtGlobalDateFilter.Text) AndAlso TryParseDateFilter(txtGlobalDateFilter.Text, selectedGlobalDate) Then
            pendingList = pendingList.Where(Function(x)
                                                Dim gd As DateTime
                                                If TryParseDateFilter(x.OTDate, gd) Then
                                                    Return gd.Date = selectedGlobalDate.Date
                                                End If
                                                Return False
                                            End Function).ToList()
            processedList = processedList.Where(Function(x)
                                                    Dim gd As DateTime
                                                    If TryParseDateFilter(x.OTDate, gd) Then
                                                        Return gd.Date = selectedGlobalDate.Date
                                                    End If
                                                    Return False
                                                End Function).ToList()
        ElseIf txtGlobalMonthFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtGlobalMonthFilter.Text) Then
            Dim selectedGlobalMonth As DateTime
            If DateTime.TryParseExact(txtGlobalMonthFilter.Text.Trim(), "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, selectedGlobalMonth) Then
                pendingList = pendingList.Where(Function(x)
                                                    Dim gm As DateTime
                                                    If TryParseDateFilter(x.OTDate, gm) Then
                                                        Return gm.Year = selectedGlobalMonth.Year AndAlso gm.Month = selectedGlobalMonth.Month
                                                    End If
                                                    Return False
                                                End Function).ToList()
                processedList = processedList.Where(Function(x)
                                                        Dim gm As DateTime
                                                        If TryParseDateFilter(x.OTDate, gm) Then
                                                            Return gm.Year = selectedGlobalMonth.Year AndAlso gm.Month = selectedGlobalMonth.Month
                                                        End If
                                                        Return False
                                                    End Function).ToList()
            End If
        End If

        ' Apply History Filters
        If txtSearchHistory IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtSearchHistory.Text.Trim()) Then
            Dim search = txtSearchHistory.Text.Trim().ToLower()
            processedList = processedList.Where(Function(x) x.EmployeeName.ToLower().Contains(search) OrElse x.EmployeeId.ToLower().Contains(search) OrElse x.RequestNo.ToLower().Contains(search)).ToList()
        End If

        If txtDateFilter IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtDateFilter.Text) Then
            Dim d As DateTime
            If TryParseDateFilter(txtDateFilter.Text, d) Then
                processedList = processedList.Where(Function(x)
                                                        Dim pd As DateTime
                                                        If TryParseDateFilter(x.OTDate, pd) Then
                                                            Return pd.Date = d.Date
                                                        End If
                                                        Return False
                                                    End Function).ToList()
            End If
        ElseIf txtHistoryMonthFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtHistoryMonthFilter.Text) Then
            Dim historyMonth As DateTime
            If DateTime.TryParseExact(txtHistoryMonthFilter.Text.Trim(), "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, historyMonth) Then
                processedList = processedList.Where(Function(x)
                                                        Dim pm As DateTime
                                                        If TryParseDateFilter(x.OTDate, pm) Then
                                                            Return pm.Year = historyMonth.Year AndAlso pm.Month = historyMonth.Month
                                                        End If
                                                        Return False
                                                    End Function).ToList()
            End If
        End If

        If txtProcessedByFilter IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtProcessedByFilter.Text.Trim()) Then
            Dim pSearch = txtProcessedByFilter.Text.Trim().ToLower()
            processedList = processedList.Where(Function(x) x.ProcessedBy.ToLower().Contains(pSearch)).ToList()
        End If

        ' Update Stats
        litTotalRequests.Text = pendingList.Count.ToString()
        If lblHistoryTotalCount IsNot Nothing Then lblHistoryTotalCount.Text = processedList.Count.ToString()
        upStats.Update()

        rpApprovals.DataSource = pendingList
        rpApprovals.DataBind()

        rpApprovalHistory.DataSource = processedList
        rpApprovalHistory.DataBind()

        pnlEmptyApprovals.Visible = (pendingList.Count = 0)
        tableApprovalWrapper.Visible = True

        pnlEmptyHistory.Visible = (processedList.Count = 0)
        tableHistoryWrapper.Visible = (processedList.Count > 0)

        upApprovals.Update()
        If upHistory IsNot Nothing Then upHistory.Update()
    End Sub
    Protected Sub GlobalDateFilter_Changed(sender As Object, e As EventArgs)
        BindGrid()
        If upApprovals IsNot Nothing Then upApprovals.Update()
        If upHistory IsNot Nothing Then upHistory.Update()
    End Sub

    Protected Sub btnClearGlobalDateFilter_Click(sender As Object, e As EventArgs)
        If txtGlobalDateFilter IsNot Nothing Then txtGlobalDateFilter.Text = ""
        If txtGlobalMonthFilter IsNot Nothing Then txtGlobalMonthFilter.Text = ""
        BindGrid()
        If upApprovals IsNot Nothing Then upApprovals.Update()
        If upHistory IsNot Nothing Then upHistory.Update()
    End Sub

    Protected Sub FilterHistory_Changed(sender As Object, e As EventArgs)
        BindGrid()
        If upHistory IsNot Nothing Then upHistory.Update()
    End Sub

    Protected Sub btnClearFilter_Click(sender As Object, e As EventArgs)
        If txtSearchHistory IsNot Nothing Then txtSearchHistory.Text = ""
        If txtDateFilter IsNot Nothing Then txtDateFilter.Text = ""
        If txtHistoryMonthFilter IsNot Nothing Then txtHistoryMonthFilter.Text = ""
        If txtProcessedByFilter IsNot Nothing Then txtProcessedByFilter.Text = ""
        BindGrid()
        If upHistory IsNot Nothing Then upHistory.Update()
        upHistoryFilters.Update()
    End Sub

    Protected Sub Repeater_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        If e.CommandName = "ShowModal" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            hfSelectedReqNo.Value = reqNo
            PopulateModal(reqNo)
            upModal.Update()

            ' Show modal via JS
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenModal", "showApprovalModal();", True)
        ElseIf e.CommandName = "ApproveReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            ProcessApproval(reqNo)
        ElseIf e.CommandName = "RejectReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            ProcessRejection(reqNo)
        ElseIf e.CommandName = "DeleteReq" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            ProcessDeletion(reqNo)
        End If
    End Sub

    Private Sub PopulateModal(reqNo As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo IsNot Nothing AndAlso r.RequestNo.Trim().Equals(reqNo.Trim(), StringComparison.OrdinalIgnoreCase) AndAlso r.RequestType IsNot Nothing AndAlso r.RequestType.Trim().StartsWith("OT Reg", StringComparison.OrdinalIgnoreCase))
        If req Is Nothing Then Return

        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(),
                                      If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

        ' Populate Request Info Card
        Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = req.EmployeeId)
        If emp IsNot Nothing Then
            litModalAvatar.Text = GetAvatarHtml(If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)), emp.Name)
            lblModalEmpName.Text = emp.Name
            lblModalEmpIdBranch.Text = req.EmployeeId & " | " & req.Branch
        End If

        lblModalReqNo.Text = req.RequestNo
        lblModalRequestedOn.Text = req.RequestDateTime

        ' Parse Details
        Dim otDate As String = "---"
        Dim otHours As String = "---"
        Dim otReason As String = "---"
        Dim otNotes As String = "---"

        If Not String.IsNullOrEmpty(req.Details) AndAlso req.Details.IndexOf("OT Date:", StringComparison.OrdinalIgnoreCase) >= 0 Then
            Try
                Dim parts = req.Details.Split(","c)
                For Each p In parts
                    Dim part = p.Trim()
                    If part.StartsWith("OT Date:", StringComparison.OrdinalIgnoreCase) Then otDate = part.Substring(8).Trim()
                    If part.StartsWith("Total Hours:", StringComparison.OrdinalIgnoreCase) Then otHours = part.Substring(12).Trim()
                    If part.StartsWith("Reason:", StringComparison.OrdinalIgnoreCase) Then otReason = part.Substring(7).Trim()
                    If part.StartsWith("Notes:", StringComparison.OrdinalIgnoreCase) Then otNotes = part.Substring(6).Trim()
                Next
            Catch
                otNotes = req.Details
            End Try
        Else
            otNotes = req.Details
        End If

        lblModalOTDate.Text = otDate
        lblModalOTHours.Text = otHours
        lblModalReason.Text = otReason
        lblModalDetails.Text = otNotes

        ' Processed By Info
        Dim userStatus As String = "Pending"
        Dim processedAt As String = ""
        Dim processedBy As String = ""

        Dim stages = {
            New With {.Status = req.Stage1Status, .By = req.Stage1By, .At = req.Stage1At},
            New With {.Status = req.Stage2Status, .By = req.Stage2By, .At = req.Stage2At},
            New With {.Status = req.Stage3Status, .By = req.Stage3By, .At = req.Stage3At},
            New With {.Status = req.Stage4Status, .By = req.Stage4By, .At = req.Stage4At},
            New With {.Status = req.Stage5Status, .By = req.Stage5By, .At = req.Stage5At}
        }

        If req.Status <> "Pending" Then
            userStatus = req.Status
            processedAt = If(String.IsNullOrEmpty(req.ApprovedAt), "---", req.ApprovedAt)
            processedBy = If(String.IsNullOrEmpty(req.ApprovedBy), "---", req.ApprovedBy)
        Else
            Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
            If actStage IsNot Nothing Then
                userStatus = actStage.Status
                processedAt = actStage.At
                processedBy = actStage.By
            End If
        End If

        If userStatus <> "Pending" Then
            divProcessedBy.Visible = True
            lblModalProcessedBy.Text = processedBy & " (" & userStatus & ")"
            lblModalProcessedAt.Text = TimeHelper.FormatDateTime12h(processedAt)

            btnModalApprove.Visible = False
            btnModalReject.Visible = False
        Else
            divProcessedBy.Visible = False
            btnModalApprove.Visible = True
            btnModalReject.Visible = True
        End If

        upModal.Update()
    End Sub

    Protected Sub StageApproval_Command(sender As Object, e As CommandEventArgs)
        Dim reqNo As String = hfSelectedReqNo.Value
        Dim cmd As String = e.CommandName ' AcceptL1, RejectL1, etc.
        Dim level As Integer = Integer.Parse(cmd.Substring(cmd.Length - 1))
        Dim isAccept As Boolean = cmd.StartsWith("Accept")

        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo IsNot Nothing AndAlso r.RequestNo.Trim().Equals(reqNo.Trim(), StringComparison.OrdinalIgnoreCase) AndAlso r.RequestType IsNot Nothing AndAlso r.RequestType.Trim().StartsWith("OT Reg", StringComparison.OrdinalIgnoreCase))
        If req IsNot Nothing Then
            Dim status As String = If(isAccept, "Approved", "Rejected")
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "HRFDYL")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")

            Select Case level
                Case 1 : req.Stage1Status = status : req.Stage1By = adminName : req.Stage1At = timeNow
                Case 2 : req.Stage2Status = status : req.Stage2By = adminName : req.Stage2At = timeNow
                Case 3 : req.Stage3Status = status : req.Stage3By = adminName : req.Stage3At = timeNow
                Case 4 : req.Stage4Status = status : req.Stage4By = adminName : req.Stage4At = timeNow
                Case 5 : req.Stage5Status = status : req.Stage5By = adminName : req.Stage5At = timeNow
            End Select

            ' If rejected at any stage, the whole request is rejected
            If Not isAccept Then
                req.Status = "Rejected"
            Else
                ' Immediate finalization for any authorized approver

                req.Status = "Approved"
                req.ApprovedBy = adminName
                req.ApprovedAt = timeNow
                FinalizeApproval(req)
                
                ' Close modal on approval
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
            End If

            empAttendance.SaveRequestsToFile()
            
            Dim master = CType(Me.Master, SiteMaster)
            if master IsNot Nothing Then master.UpdateNotificationBadge()
            
            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
        End If
    End Sub

    Private Sub FinalizeApproval(req As EmpRequest)
        Dim parsedDt As String = Date.Now.ToString("yyyy-MM-dd")
        Dim lHours As String = ""
        Dim lReason As String = ""

        If Not String.IsNullOrEmpty(req.Details) AndAlso req.Details.IndexOf("OT Date:", StringComparison.OrdinalIgnoreCase) >= 0 Then
            Try
                Dim detailsParts = req.Details.Split(","c)
                For Each p In detailsParts
                    Dim part = p.Trim()
                    If part.StartsWith("OT Date:", StringComparison.OrdinalIgnoreCase) Then parsedDt = part.Substring(8).Trim()
                    If part.StartsWith("Total Hours:", StringComparison.OrdinalIgnoreCase) Then lHours = part.Substring(12).Trim()
                    If part.StartsWith("Reason:", StringComparison.OrdinalIgnoreCase) Then lReason = part.Substring(7).Trim()
                Next
            Catch
            End Try
        End If

        Attendance.LoadDataFromFile()
        Dim recordDate As DateTime
        Dim formats() As String = {"dd/MM/yyyy", "yyyy-MM-dd", "dd-MM-yyyy", "MM/dd/yyyy"}
        If DateTime.TryParseExact(parsedDt, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, recordDate) OrElse DateTime.TryParse(parsedDt, recordDate) Then
            Dim existingIndex As Integer = Attendance.AttendanceData.FindIndex(Function(r) r IsNot Nothing AndAlso (r.EmployeeId IsNot Nothing AndAlso r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = recordDate.Date))
            
            Dim record As AttendanceRecord
            If existingIndex >= 0 Then
                record = Attendance.AttendanceData(existingIndex)
            Else
                record = New AttendanceRecord With {
                    .EmployeeId = req.EmployeeId,
                    .AttendanceDate = recordDate.Date,
                    .Status = "present"
                }
                Attendance.AttendanceData.Add(record)
            End If

            record.HalfDayReason &= If(String.IsNullOrEmpty(record.HalfDayReason), "", " | ") & "OT Approved: " & lHours & " hrs (" & lReason & ")"
            record.RequestNo = req.RequestNo
            record.RequestedOn = req.RequestDateTime
            record.ApprovedBy = req.ApprovedBy
            record.ApprovedByDesignation = "Management/HOD"
            record.ApprovedAt = req.ApprovedAt
            
            If String.IsNullOrEmpty(record.InTime) Then record.InTime = "09:00"
            If String.IsNullOrEmpty(record.OutTime) Then record.OutTime = "18:00"
        End If
        Attendance.SaveDataToFile()
    End Sub

    Private Sub ProcessApproval(reqNo As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo IsNot Nothing AndAlso r.RequestNo.Trim().Equals(reqNo.Trim(), StringComparison.OrdinalIgnoreCase) AndAlso r.RequestType IsNot Nothing AndAlso r.RequestType.Trim().StartsWith("OT Reg", StringComparison.OrdinalIgnoreCase))
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")

            ' Record in first stage for trace if no stages approved yet
            If String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending" Then
                req.Stage1Status = "Approved" : req.Stage1By = adminName : req.Stage1At = timeNow
            ElseIf String.IsNullOrEmpty(req.Stage2Status) OrElse req.Stage2Status = "Pending" Then
                req.Stage2Status = "Approved" : req.Stage2By = adminName : req.Stage2At = timeNow
            End If


            req.Status = "Approved"
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow

            FinalizeApproval(req)
            empAttendance.SaveRequestsToFile()

            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()
            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
        End If
    End Sub

    Private Sub ProcessRejection(reqNo As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo IsNot Nothing AndAlso r.RequestNo.Trim().Equals(reqNo.Trim(), StringComparison.OrdinalIgnoreCase) AndAlso r.RequestType IsNot Nothing AndAlso r.RequestType.Trim().StartsWith("OT Reg", StringComparison.OrdinalIgnoreCase))
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")

            req.Status = "Rejected"
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow

            If String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending" Then
                req.Stage1Status = "Rejected" : req.Stage1By = adminName : req.Stage1At = timeNow
            End If

            empAttendance.SaveRequestsToFile()
            
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()
            
            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
        End If
    End Sub

    Private Sub ProcessDeletion(reqNo As String)
        empAttendance.InitializeData()
        Dim req = empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo IsNot Nothing AndAlso r.RequestNo.Trim().Equals(reqNo.Trim(), StringComparison.OrdinalIgnoreCase) AndAlso r.RequestType IsNot Nothing AndAlso r.RequestType.Trim().StartsWith("OT Reg", StringComparison.OrdinalIgnoreCase))
        If req IsNot Nothing Then
            empAttendance.EmpRequests.Remove(req)
            empAttendance.SaveRequestsToFile()

            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "DelSuccess", "alert('Request deleted successfully.');", True)
        End If
    End Sub

    Protected Sub btnCloseModal_Click(sender As Object, e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
    End Sub

    Protected Sub btnModalApprove_Click(sender As Object, e As EventArgs)
        ProcessApproval(hfSelectedReqNo.Value)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
    End Sub

    Protected Sub btnModalReject_Click(sender As Object, e As EventArgs)
        ProcessRejection(hfSelectedReqNo.Value)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
    End Sub
End Class












