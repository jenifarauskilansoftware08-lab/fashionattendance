Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Data

Partial Public Class CompOffApproval
    Inherits System.Web.UI.Page

    ' Control Declarations (Manual)
    Protected txtSearchHistory As TextBox
    Protected txtDateFilter As TextBox
    Protected txtHistoryMonthFilter As TextBox
    Protected txtGlobalDateFilter As TextBox
    Protected txtGlobalMonthFilter As TextBox
    Protected txtProcessedByFilter As TextBox
    
    Protected btnClearFilter As LinkButton
    Protected upHistoryFilters As UpdatePanel
    Protected upStats As UpdatePanel
    Protected litTotalRequests As Literal

    ' Manual declarations for controls to ensure they are recognized if the designer file fails to link
    Protected WithEvents upApprovals As Global.System.Web.UI.UpdatePanel
    Protected WithEvents rpApprovals As Global.System.Web.UI.WebControls.Repeater
    Protected WithEvents rpApprovalHistory As Global.System.Web.UI.WebControls.Repeater
    Protected WithEvents pnlEmptyApprovals As Global.System.Web.UI.WebControls.Panel
    Protected WithEvents tableApprovalWrapper As Global.System.Web.UI.WebControls.Panel
    Protected WithEvents pnlEmptyHistory As Global.System.Web.UI.WebControls.Panel
    Protected WithEvents tableHistoryWrapper As Global.System.Web.UI.WebControls.Panel
    Protected WithEvents upModal As Global.System.Web.UI.UpdatePanel
    Protected WithEvents upHistory As Global.System.Web.UI.UpdatePanel
    Protected WithEvents hfSelectedReqNo As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents pnlApprovalModal As Global.System.Web.UI.WebControls.Panel
    Protected WithEvents btnCloseModal As Global.System.Web.UI.WebControls.LinkButton

    ' Modal Controls
    Protected WithEvents litModalAvatar As Literal
    Protected WithEvents lblModalEmpName As Label
    Protected WithEvents lblModalEmpIdBranch As Label
    Protected WithEvents lblModalReqNo As Label
    Protected WithEvents lblModalDate As Label
    Protected WithEvents lblModalReason As Label
    Protected WithEvents lblModalTiming As Label
    Protected WithEvents lblModalRequestedOn As Label
    Protected WithEvents divProcessedBy As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents lblModalProcessedBy As Label
    Protected WithEvents lblModalProcessedAt As Label
    Protected WithEvents btnModalApprove As LinkButton
    Protected WithEvents btnModalReject As LinkButton

    Protected lblHistoryTotalCount As Label
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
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
        Attendance.InitializeData()
        empAttendance.InitializeData()
        ' Fetch all Comp Off requests
        Dim allcompoffs = empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "Comp Off").ToList()
        Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(),
                                      If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

        ' Pre-load all employee dept info from DB as fast lookup dict (covers all branches)
        Dim dbEmpDict As Dictionary(Of String, Employee) = New Dictionary(Of String, Employee)(StringComparer.OrdinalIgnoreCase)
        Try
            For Each e In EmployeeHelper.Load(activeOnly:=False)
                If Not dbEmpDict.ContainsKey(e.Id) Then dbEmpDict(e.Id) = e
            Next
        Catch
        End Try

        Dim displayList = (From r In allcompoffs
                           Group Join emp In Attendance.Employees.Where(Function(e) e IsNot Nothing AndAlso e IsNot Nothing) On r.EmployeeId Equals emp.Id Into empGroup = Group
                           Let emp = empGroup.FirstOrDefault()
                           Select r, emp).ToList().Select(Function(x)
                                                              ' Determine status based on any stage being processed (as per user request: hide if anyone accepts)
                                                              Dim formats() As String = {"dd-MM-yyyy hh:mm:ss tt", "dd-MM-yyyy hh:mm tt", "dd-MM-yyyy h:mm:ss tt", "dd-MM-yyyy h:mm tt", "dd/MM/yyyy hh:mm:ss tt", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm:ss", "dd-MM-yyyy HH:mm:ss", "dd-MM-yyyy HH:mm"}
                                                              Dim userStatus As String = "Pending"
                                                              Dim processedAtStr As String = "---"
                                                              Dim processedAtRaw As DateTime = DateTime.MinValue
                                                              Dim processedBy As String = "---"

                                                              Dim dbCoEmp As Employee = Nothing
                                                              dbEmpDict.TryGetValue(x.r.EmployeeId, dbCoEmp)
                                                              Dim empDept As String = If(x.emp IsNot Nothing AndAlso x.emp.Dept IsNot Nothing, x.emp.Dept.Trim(), If(dbCoEmp IsNot Nothing AndAlso dbCoEmp.Dept IsNot Nothing, dbCoEmp.Dept.Trim(), ""))
                                                              Dim empBranchStr As String = If(x.emp IsNot Nothing AndAlso x.emp.Branch IsNot Nothing, x.emp.Branch.Trim(), If(dbCoEmp IsNot Nothing AndAlso dbCoEmp.Branch IsNot Nothing, dbCoEmp.Branch.Trim(), If(x.r.Branch IsNot Nothing, x.r.Branch.Trim(), "")))
                                                              Dim reqEmpId As String = If(x.r.EmployeeId, "").Trim()

                                                              Dim isManagerApplying As Boolean = (reqEmpId = "2026260301" OrElse reqEmpId = "2026010402" OrElse reqEmpId = "2025240301" OrElse reqEmpId = "2026060501")

                                                              Dim isHydPuneBranch As Boolean = empBranchStr.IndexOf("Hyderabad", StringComparison.OrdinalIgnoreCase) >= 0 OrElse empBranchStr.IndexOf("Pune", StringComparison.OrdinalIgnoreCase) >= 0
                                                              Dim isSalesMainEmp As Boolean = String.Equals(empDept, "Sales", StringComparison.OrdinalIgnoreCase) AndAlso Not isHydPuneBranch
                                                              Dim isSalesHydPuneEmp As Boolean = String.Equals(empDept, "Sales", StringComparison.OrdinalIgnoreCase) AndAlso isHydPuneBranch
                                                              Dim isSalesBranchEmp As Boolean = False
                                                              Dim isSoftwareEmp As Boolean = String.Equals(empDept, "Software", StringComparison.OrdinalIgnoreCase)
                                                              Dim isServiceMainEmp As Boolean = String.Equals(empDept, "Service Engineer", StringComparison.OrdinalIgnoreCase) AndAlso Not isHydPuneBranch
                                                              Dim isServiceHydPuneEmp As Boolean = String.Equals(empDept, "Service Engineer", StringComparison.OrdinalIgnoreCase) AndAlso isHydPuneBranch
                                                              Dim isServiceBranchEmp As Boolean = False

                                                              Dim stages = {
                                                                  New With {.Status = x.r.Stage1Status, .By = x.r.Stage1By, .At = x.r.Stage1At},
                                                                  New With {.Status = x.r.Stage2Status, .By = x.r.Stage2By, .At = x.r.Stage2At},
                                                                  New With {.Status = x.r.Stage3Status, .By = x.r.Stage3By, .At = x.r.Stage3At},
                                                                  New With {.Status = x.r.Stage4Status, .By = x.r.Stage4By, .At = x.r.Stage4At},
                                                                  New With {.Status = x.r.Stage5Status, .By = x.r.Stage5By, .At = x.r.Stage5At}
                                                              }

                                                              If isManagerApplying Then
                                                                  If currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501" Then
                                                                      userStatus = "Hidden"
                                                                  ElseIf x.r.Status IsNot Nothing AndAlso x.r.Status <> "Pending" Then
                                                                      userStatus = x.r.Status
                                                                      processedAtStr = If(String.IsNullOrEmpty(x.r.ApprovedAt), "---", x.r.ApprovedAt)
                                                                      processedBy = If(String.IsNullOrEmpty(x.r.ApprovedBy), "---", x.r.ApprovedBy)
                                                                      If Not String.IsNullOrEmpty(x.r.ApprovedAt) Then
                                                                          If Not DateTime.TryParseExact(x.r.ApprovedAt, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                                                              DateTime.TryParse(x.r.ApprovedAt, processedAtRaw)
                                                                          End If
                                                                      End If
                                                                  Else
                                                                      If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                          userStatus = "Pending"
                                                                      Else
                                                                          Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
                                                                          If actStage IsNot Nothing Then
                                                                              userStatus = actStage.Status
                                                                              processedAtStr = actStage.At
                                                                              processedBy = actStage.By
                                                                              If Not DateTime.TryParseExact(actStage.At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                                                                  DateTime.TryParse(actStage.At, processedAtRaw)
                                                                              End If
                                                                          Else
                                                                              userStatus = "Pending"
                                                                          End If
                                                                      End If
                                                                  End If
                                                              ElseIf isSalesMainEmp AndAlso (currentUserId = "2026010402" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501") Then
                                                                  userStatus = "Hidden"
                                                              ElseIf isSalesHydPuneEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501") Then
                                                                  userStatus = "Hidden"
                                                              ElseIf isSalesBranchEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501") Then
                                                                  userStatus = "Hidden"
                                                              ElseIf isSoftwareEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2026060501") Then
                                                                  userStatus = "Hidden"
                                                              ElseIf isServiceMainEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2025240301") Then
                                                                  userStatus = "Hidden"
                                                              ElseIf isServiceHydPuneEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501") Then
                                                                  userStatus = "Hidden"
                                                              ElseIf isServiceBranchEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2026060501" OrElse currentUserId = "2025240301") Then
                                                                  userStatus = "Hidden"
                                                              ElseIf Not isSalesMainEmp AndAlso Not isSalesHydPuneEmp AndAlso Not isSalesBranchEmp AndAlso Not isSoftwareEmp AndAlso Not isServiceMainEmp AndAlso Not isServiceHydPuneEmp AndAlso Not isServiceBranchEmp AndAlso (currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501") Then
                                                                  userStatus = "Hidden"
                                                              ElseIf x.r.Status IsNot Nothing AndAlso x.r.Status <> "Pending" Then
                                                                  userStatus = x.r.Status
                                                                  processedAtStr = If(String.IsNullOrEmpty(x.r.ApprovedAt), "---", x.r.ApprovedAt)
                                                                  processedBy = If(String.IsNullOrEmpty(x.r.ApprovedBy), "---", x.r.ApprovedBy)
                                                                  If Not String.IsNullOrEmpty(x.r.ApprovedAt) Then
                                                                      If Not DateTime.TryParseExact(x.r.ApprovedAt, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                                                          DateTime.TryParse(x.r.ApprovedAt, processedAtRaw)
                                                                      End If
                                                                  End If
                                                              Else
                                                                  If isSalesMainEmp Then
                                                                      If currentUserId = "2026260301" Then
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Pending"
                                                                          Else
                                                                              userStatus = x.r.Stage1Status
                                                                              processedAtStr = x.r.Stage1At
                                                                              processedBy = x.r.Stage1By
                                                                              If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                                                                  DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                                                                              End If
                                                                          End If
                                                                      ElseIf currentUserId = "2026010402" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501" Then
                                                                          userStatus = "Hidden"
                                                                      Else
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Waiting for Manager Approval"
                                                                          Else
                                                                              userStatus = "Pending"
                                                                          End If
                                                                      End If
                                                                  ElseIf isSalesHydPuneEmp Then
                                                                      If currentUserId = "2026010402" Then
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Pending"
                                                                          Else
                                                                              userStatus = x.r.Stage1Status
                                                                              processedAtStr = x.r.Stage1At
                                                                              processedBy = x.r.Stage1By
                                                                          End If
                                                                      Else
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Waiting for Manager Approval"
                                                                          Else
                                                                              userStatus = "Pending"
                                                                          End If
                                                                      End If
                                                                  ElseIf isSalesBranchEmp Then
                                                                      If currentUserId = "2026010402" Then
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Pending"
                                                                          Else
                                                                              userStatus = x.r.Stage1Status
                                                                              processedAtStr = x.r.Stage1At
                                                                              processedBy = x.r.Stage1By
                                                                              If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                                                                  DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                                                                              End If
                                                                          End If
                                                                      ElseIf currentUserId = "2026260301" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501" Then
                                                                          userStatus = "Hidden"
                                                                      Else
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Waiting for Manager Approval"
                                                                          Else
                                                                              userStatus = "Pending"
                                                                          End If
                                                                      End If
                                                                  ElseIf isSoftwareEmp Then
                                                                      If currentUserId = "2025240301" Then
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Pending"
                                                                          Else
                                                                              userStatus = x.r.Stage1Status
                                                                              processedAtStr = x.r.Stage1At
                                                                              processedBy = x.r.Stage1By
                                                                              If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                                                                  DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                                                                              End If
                                                                          End If
                                                                      ElseIf currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2026060501" Then
                                                                          userStatus = "Hidden"
                                                                      Else
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Waiting for Manager Approval"
                                                                          Else
                                                                              userStatus = "Pending"
                                                                          End If
                                                                      End If
                                                                  ElseIf isServiceMainEmp Then
                                                                      If currentUserId = "2026060501" Then
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Pending"
                                                                          Else
                                                                              userStatus = x.r.Stage1Status
                                                                              processedAtStr = x.r.Stage1At
                                                                              processedBy = x.r.Stage1By
                                                                              If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                                                                  DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                                                                              End If
                                                                          End If
                                                                      ElseIf currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2025240301" Then
                                                                          userStatus = "Hidden"
                                                                      Else
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Waiting for Manager Approval"
                                                                          Else
                                                                              userStatus = "Pending"
                                                                          End If
                                                                      End If
                                                                  ElseIf isServiceHydPuneEmp Then
                                                                      If currentUserId = "2026010402" Then
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Pending"
                                                                          Else
                                                                              userStatus = x.r.Stage1Status
                                                                              processedAtStr = x.r.Stage1At
                                                                              processedBy = x.r.Stage1By
                                                                          End If
                                                                      Else
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Waiting for Manager Approval"
                                                                          Else
                                                                              userStatus = "Pending"
                                                                          End If
                                                                      End If
                                                                  ElseIf isServiceBranchEmp Then
                                                                      If currentUserId = "2026010402" Then
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Pending"
                                                                          Else
                                                                              userStatus = x.r.Stage1Status
                                                                              processedAtStr = x.r.Stage1At
                                                                              processedBy = x.r.Stage1By
                                                                              If Not DateTime.TryParseExact(x.r.Stage1At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                                                                  DateTime.TryParse(x.r.Stage1At, processedAtRaw)
                                                                              End If
                                                                          End If
                                                                      ElseIf currentUserId = "2026260301" OrElse currentUserId = "2026060501" OrElse currentUserId = "2025240301" Then
                                                                          userStatus = "Hidden"
                                                                      Else
                                                                          If String.IsNullOrEmpty(x.r.Stage1Status) OrElse x.r.Stage1Status = "Pending" Then
                                                                              userStatus = "Waiting for Manager Approval"
                                                                          Else
                                                                              userStatus = "Pending"
                                                                          End If
                                                                      End If
                                                                  Else
                                                                      If currentUserId = "2026260301" OrElse currentUserId = "2026010402" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501" Then
                                                                          userStatus = "Hidden"
                                                                      Else
                                                                          Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
                                                                          If actStage IsNot Nothing Then
                                                                              userStatus = actStage.Status
                                                                              processedAtStr = actStage.At
                                                                              processedBy = actStage.By
                                                                              If Not DateTime.TryParseExact(actStage.At, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, processedAtRaw) Then
                                                                                  DateTime.TryParse(actStage.At, processedAtRaw)
                                                                              End If
                                                                          End If
                                                                      End If
                                                                  End If
                                                              End If

                                                              Dim isDeletable As Boolean = False
                                                              Dim reqDtObj As DateTime
                                                              Dim dtFormats() As String = {"dd-MM-yyyy hh:mm tt", "dd-MM-yyyy HH:mm", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm", "dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd"}
                                                              If DateTime.TryParseExact(x.r.RequestDateTime, dtFormats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, reqDtObj) OrElse DateTime.TryParse(x.r.RequestDateTime, reqDtObj) Then
                                                                  If (DateTime.Now - reqDtObj).TotalDays <= 3.0 Then
                                                                      isDeletable = True
                                                                  End If
                                                              Else
                                                                  isDeletable = True
                                                              End If

                                                              Dim detailsStr As String = If(x.r.Details, "")

                                                              Dim lDuration As String = If(detailsStr.Contains("Leave From: "), detailsStr.Split(New String() {"Leave From: "}, StringSplitOptions.None)(1).Split(","c)(0), "---")
                                                              Dim hdDtObj As DateTime
                                                              If DateTime.TryParseExact(lDuration, dtFormats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, hdDtObj) OrElse DateTime.TryParse(lDuration, hdDtObj) Then
                                                                  If (DateTime.Now - hdDtObj).TotalDays <= 3.0 Then
                                                                      isDeletable = True
                                                                  End If
                                                              End If

                                                              Return New With {
                        .Id = x.r.RequestNo,
                        .QueryReason = x.r.QueryReason,
                        .RequestNo = x.r.RequestNo,
                        .EmployeeId = x.r.EmployeeId,
                        .EmployeeName = x.r.EmployeeName,
                        .Branch = x.r.Branch,
                        .PhotoPath = If(x.emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(x.emp.PhotoPath), ResolveUrl("~/" & x.emp.PhotoPath), ""),
                        .RequestDateTime = x.r.RequestDateTime,
                        .CompOffDate = lDuration,
                        .WorkedHours = If(detailsStr.Contains("Days: "), detailsStr.Split(New String() {"Days: "}, StringSplitOptions.None)(1).Split(","c)(0) & " Days", "---"),
                        .Duration = lDuration,
                        .Reason = If(detailsStr.Contains("Reason: "), detailsStr.Split(New String() {"Reason: "}, StringSplitOptions.None)(1).Split(","c)(0), "Comp Off"),
                        .Details = If(detailsStr.Contains("Days: "), detailsStr.Split(New String() {"Days: "}, StringSplitOptions.None)(1).Split(","c)(0) & " Days", "---"),
                        .UserStatus = userStatus,
                        .ProcessedAt = TimeHelper.FormatDateTime12h(processedAtStr),
                        .ProcessedAtRaw = processedAtRaw,
                        .ProcessedBy = processedBy,
                        .IsDeletable = isDeletable
                    }
                                                          End Function).ToList()

        ' Sort lists: Pending (Newest Request), Processed (Newest Action)
        Dim pendingList = displayList.Where(Function(x) x.UserStatus = "Pending" OrElse x.UserStatus = "Waiting for Manager Approval") _
            .OrderByDescending(Function(x)
                                   Dim d As DateTime
                                   Return If(DateTime.TryParse(x.RequestDateTime, d), d, DateTime.MinValue)
                               End Function).ToList()

        Dim processedList = displayList.Where(Function(x) x.UserStatus <> "Pending" AndAlso x.UserStatus <> "Waiting for Manager Approval" AndAlso x.UserStatus <> "Hidden").OrderByDescending(Function(x) x.ProcessedAtRaw).ThenByDescending(Function(x)
                                                                                                                                                                                                                                                  Dim reqDt As DateTime
                                                                                                                                                                                                                                                  Dim dtFormats() As String = {"dd-MM-yyyy hh:mm tt", "dd-MM-yyyy HH:mm", "dd/MM/yyyy hh:mm tt", "yyyy-MM-dd HH:mm", "dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd"}
                                                                                                                                                                                                                                                  If DateTime.TryParseExact(x.RequestDateTime, dtFormats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, reqDt) OrElse DateTime.TryParse(x.RequestDateTime, reqDt) Then
                                                                                                                                                                                                                                                      Return reqDt
                                                                                                                                                                                                                                                  End If
                                                                                                                                                                                                                                                  Return DateTime.MinValue
                                                                                                                                                                                                                                              End Function).ToList()
        Dim selectedGlobalDate As DateTime
        If txtGlobalDateFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtGlobalDateFilter.Text) AndAlso TryParseDateFilter(txtGlobalDateFilter.Text, selectedGlobalDate) Then
            pendingList = pendingList.Where(Function(x)
                                                Dim gd As DateTime
                                                If TryParseDateFilter(x.RequestDateTime, gd) Then
                                                    Return gd.Date = selectedGlobalDate.Date
                                                End If
                                                Return False
                                            End Function).ToList()
            processedList = processedList.Where(Function(x)
                                                    Dim gd As DateTime
                                                    If TryParseDateFilter(x.RequestDateTime, gd) Then
                                                        Return gd.Date = selectedGlobalDate.Date
                                                    End If
                                                    Return False
                                                End Function).ToList()
        ElseIf txtGlobalMonthFilter IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtGlobalMonthFilter.Text) Then
            Dim selectedGlobalMonth As DateTime
            If DateTime.TryParseExact(txtGlobalMonthFilter.Text.Trim(), "yyyy-MM", Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, selectedGlobalMonth) Then
                pendingList = pendingList.Where(Function(x)
                                                    Dim gm As DateTime
                                                    If TryParseDateFilter(x.RequestDateTime, gm) Then
                                                        Return gm.Year = selectedGlobalMonth.Year AndAlso gm.Month = selectedGlobalMonth.Month
                                                    End If
                                                    Return False
                                                End Function).ToList()
                processedList = processedList.Where(Function(x)
                                                        Dim gm As DateTime
                                                        If TryParseDateFilter(x.RequestDateTime, gm) Then
                                                            Return gm.Year = selectedGlobalMonth.Year AndAlso gm.Month = selectedGlobalMonth.Month
                                                        End If
                                                        Return False
                                                    End Function).ToList()
            End If
        End If

        ' Apply History Filters
        If txtSearchHistory IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtSearchHistory.Text.Trim()) Then
            Dim search = txtSearchHistory.Text.Trim().ToLower()
            processedList = processedList.Where(Function(x) (x.EmployeeName IsNot Nothing AndAlso x.EmployeeName.ToLower().Contains(search)) OrElse (x.EmployeeId IsNot Nothing AndAlso x.EmployeeId.ToLower().Contains(search)) OrElse (x.RequestNo IsNot Nothing AndAlso x.RequestNo.ToLower().Contains(search))).ToList()
        End If

        If txtDateFilter IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtDateFilter.Text) Then
            Dim d As DateTime
            If TryParseDateFilter(txtDateFilter.Text, d) Then
                processedList = processedList.Where(Function(x)
                                                        Dim pd As DateTime
                                                        If TryParseDateFilter(x.RequestDateTime, pd) Then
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
                                                        If TryParseDateFilter(x.RequestDateTime, pm) Then
                                                            Return pm.Year = historyMonth.Year AndAlso pm.Month = historyMonth.Month
                                                        End If
                                                        Return False
                                                    End Function).ToList()
            End If
        End If

        If txtProcessedByFilter IsNot Nothing AndAlso Not String.IsNullOrEmpty(txtProcessedByFilter.Text.Trim()) Then
            Dim pSearch = txtProcessedByFilter.Text.Trim().ToLower()
            processedList = processedList.Where(Function(x) (x.ProcessedBy IsNot Nothing AndAlso x.ProcessedBy.ToLower().Contains(pSearch))).ToList()
        End If

        ' Update Stats
        litTotalRequests.Text = pendingList.Count.ToString()
        If lblHistoryTotalCount IsNot Nothing Then lblHistoryTotalCount.Text = processedList.Count.ToString()
        upStats.Update()

        ' Active Approvals Panel Visibility
        rpApprovals.DataSource = pendingList
        rpApprovals.DataBind()
        pnlEmptyApprovals.Visible = (pendingList.Count = 0)
        tableApprovalWrapper.Visible = True

        ' History Panel Visibility
        If processedList.Count = 0 Then
            pnlEmptyHistory.Visible = True
            tableHistoryWrapper.Visible = False
        Else
            pnlEmptyHistory.Visible = False
            tableHistoryWrapper.Visible = True
            rpApprovalHistory.DataSource = processedList
            rpApprovalHistory.DataBind()
        End If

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
        If e.CommandName = "ShowModal" OrElse e.CommandName = "ShowHistoryModal" Then
            Dim reqNo As String = e.CommandArgument.ToString()
            hfSelectedReqNo.Value = reqNo
            PopulateModal(reqNo)
            upModal.Update()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "OpenModal", "showApprovalModal();", True)
        ElseIf e.CommandName = "ApproveLog" OrElse e.CommandName = "ApproveReq" Then
            Dim reqId As String = e.CommandArgument.ToString()
            empAttendance.InitializeData()
            Dim reqA = empAttendance.EmpRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.RequestNo = reqId)
            If reqA IsNot Nothing Then ProcessApproval(reqA.RequestNo)
        ElseIf e.CommandName = "RejectLog" OrElse e.CommandName = "RejectReq" Then
            Dim reqId As String = e.CommandArgument.ToString()
            empAttendance.InitializeData()
            Dim reqR = empAttendance.EmpRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.RequestNo = reqId)
            If reqR IsNot Nothing Then ProcessRejection(reqR.RequestNo)
        ElseIf e.CommandName = "DeleteLog" OrElse e.CommandName = "DeleteReq" Then
            Dim reqId As String = e.CommandArgument.ToString()
            empAttendance.InitializeData()
            Dim reqD = empAttendance.EmpRequests.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.RequestNo = reqId)
            If reqD IsNot Nothing Then ProcessDeletion(reqD.RequestNo)
        End If
    End Sub

    Private Sub ProcessDeletion(reqNo As String)
        empAttendance.InitializeData()
        Dim req = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Comp Off")
        If req IsNot Nothing Then
            RemoveAttendanceRecord(req)
            empAttendance.EmpRequests.Remove(req)
            empAttendance.SaveRequestsToFile()

            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
            If upHistory IsNot Nothing Then upHistory.Update()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "DelSuccess", "alert('Request deleted successfully.');", True)
        End If
    End Sub

    Private Sub PopulateModal(reqNo As String)
        empAttendance.InitializeData()
        Dim req = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Comp Off")
        If req Is Nothing Then Return

        lblModalReqNo.Text = req.RequestNo
        lblModalEmpName.Text = req.EmployeeName
        lblModalEmpIdBranch.Text = req.EmployeeId & " | " & req.Branch
        lblModalRequestedOn.Text = req.RequestDateTime

        ' Parse Details (Date, Reason, Timing)
        Dim hdDate As String = "---"
        Dim hdReason As String = "Comp Off"
        Dim hdTiming As String = "---"

        If req.Details.Contains("Leave From: ") Then hdDate = req.Details.Split(New String() {"Leave From: "}, StringSplitOptions.None)(1).Split(","c)(0)
        If req.Details.Contains("Reason: ") Then hdReason = req.Details.Split(New String() {"Reason: "}, StringSplitOptions.None)(1).Split(","c)(0)
        If req.Details.Contains("Days: ") Then hdTiming = req.Details.Split(New String() {"Days: "}, StringSplitOptions.None)(1).Split(","c)(0) & " Days"

        lblModalDate.Text = hdDate
        lblModalReason.Text = hdReason
        lblModalTiming.Text = hdTiming

        ' Avatar
        Attendance.LoadDataFromFile()
        Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id = req.EmployeeId)
        If emp IsNot Nothing Then
            litModalAvatar.Text = GetAvatarHtml(If(String.IsNullOrEmpty(emp.PhotoPath), "", ResolveUrl("~/" & emp.PhotoPath)), emp.Name)
        Else
            litModalAvatar.Text = GetAvatarHtml("", req.EmployeeName)
        End If

        ' Processed By Info
        Dim userStatus As String = "Pending"
        Dim processedAt As String = ""
        Dim processedBy As String = ""

        ' Priority order: Stage 5 down to 1
        Dim stages = {
            New With {.Status = req.Stage1Status, .By = req.Stage1By, .At = req.Stage1At},
            New With {.Status = req.Stage2Status, .By = req.Stage2By, .At = req.Stage2At},
            New With {.Status = req.Stage3Status, .By = req.Stage3By, .At = req.Stage3At},
            New With {.Status = req.Stage4Status, .By = req.Stage4By, .At = req.Stage4At},
            New With {.Status = req.Stage5Status, .By = req.Stage5By, .At = req.Stage5At}
        }

        Dim actStage = stages.LastOrDefault(Function(s) Not String.IsNullOrEmpty(s.Status) AndAlso s.Status <> "Pending")
        If actStage IsNot Nothing Then
            userStatus = actStage.Status
            processedAt = actStage.At
            processedBy = actStage.By
        ElseIf req.Status <> "Pending" Then
            userStatus = req.Status
            processedAt = If(String.IsNullOrEmpty(req.ApprovedAt), "---", req.ApprovedAt)
            processedBy = If(String.IsNullOrEmpty(req.ApprovedBy), "---", req.ApprovedBy)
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
        Dim cmd As String = e.CommandName
        Dim level As Integer = Integer.Parse(cmd.Substring(cmd.Length - 1))
        Dim isAccept As Boolean = cmd.StartsWith("Accept")

        empAttendance.InitializeData()
        Dim req = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Comp Off")
        If req IsNot Nothing Then
            Dim status As String = If(isAccept, "Approved", "Rejected")
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm:ss tt")

            Select Case level
                Case 1 : req.Stage1Status = status : req.Stage1By = adminName : req.Stage1At = timeNow
                Case 2 : req.Stage2Status = status : req.Stage2By = adminName : req.Stage2At = timeNow
                Case 3 : req.Stage3Status = status : req.Stage3By = adminName : req.Stage3At = timeNow
                Case 4 : req.Stage4Status = status : req.Stage4By = adminName : req.Stage4At = timeNow
                Case 5 : req.Stage5Status = status : req.Stage5By = adminName : req.Stage5At = timeNow
            End Select

            ' Immediate finalization for any authorized approver
            If isAccept Then
                req.Status = "Approved" : req.ApprovedBy = adminName : req.ApprovedAt = timeNow
                FinalizeCompOff(req)
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "CloseModal", "closeApprovalModal();", True)
            Else
                ' If it's a final rejection or if you want to show it as rejected in ledger immediately
                req.Status = "Rejected" : req.ApprovedBy = adminName : req.ApprovedAt = timeNow
                FinalizeRejection(req)
                PopulateModal(reqNo)
            End If

            empAttendance.SaveRequestsToFile()
            BindGrid()
        End If
    End Sub

    Private Sub FinalizeRejection(req As EmpRequest)
        Attendance.LoadDataFromFile()
        Dim lDate As DateTime = DateTime.MinValue
        If req.Details.Contains("Leave From: ") Then
            Try
                ApprovalDateHelper.TryExtractDateAfterLabel(req.Details, "Leave From:", lDate)
            Catch
            End Try
        End If

        Dim dataChanged As Boolean = RemoveAttendanceRecordFromMemory(req, lDate)
        If dataChanged Then
            Attendance.SaveDataToFile()
        End If
    End Sub

    Private Sub FinalizeCompOff(req As EmpRequest)
        Attendance.LoadDataFromFile()
        Dim lDate As DateTime = DateTime.MinValue

        ' Robust date extraction from details
        If req.Details.Contains("Leave From: ") Then
            Try
                ApprovalDateHelper.TryExtractDateAfterLabel(req.Details, "Leave From:", lDate)
            Catch
            End Try
        End If
        If lDate = DateTime.MinValue Then lDate = DateTime.Now.Date

        Dim record = Attendance.AttendanceData.FirstOrDefault(Function(r) r IsNot Nothing AndAlso r.EmployeeId = req.EmployeeId AndAlso r.AttendanceDate.Date = lDate.Date)
        If record Is Nothing Then
            record = New AttendanceRecord With {.EmployeeId = req.EmployeeId, .AttendanceDate = lDate.Date}
            Attendance.AttendanceData.Add(record)
        End If

        record.Status = "compoff"
        record.compoffReason = req.Details
        record.RequestNo = req.RequestNo
        record.ApprovedBy = req.ApprovedBy
        record.ApprovedAt = req.ApprovedAt

        ' Ensure it passes the ledger filter
        record.PermissionHours = "Standard Comp Off"

        ' Check if employee already took Casual Leave (CL) or an earlier Comp Off in this month
        Dim hasEarlierLeave = Attendance.AttendanceData.Any(Function(r) r IsNot Nothing AndAlso r.EmployeeId = req.EmployeeId AndAlso
                                                                        r.AttendanceDate.Year = lDate.Year AndAlso
                                                                        r.AttendanceDate.Month = lDate.Month AndAlso
                                                                        r.AttendanceDate.Date < lDate.Date AndAlso
                                                                        (r.Status IsNot Nothing AndAlso (r.Status.ToLower() = "leave" OrElse r.Status.ToLower() = "compoff")))

        Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e IsNot Nothing AndAlso (e.Id IsNot Nothing AndAlso e.Id IsNot Nothing AndAlso e.Id.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase)))
        Dim isProbation As Boolean = False
        If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.JoinedDate) Then
            Dim doj As DateTime
            Dim dateFormats As String() = {"dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy"}
            If DateTime.TryParseExact(emp.JoinedDate, dateFormats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, doj) OrElse DateTime.TryParse(emp.JoinedDate, doj) Then
                Dim targetMonthDate As New DateTime(lDate.Year, lDate.Month, 1)
                Dim totalMonths = ((targetMonthDate.Year - doj.Year) * 12) + targetMonthDate.Month - doj.Month
                Dim probationCutoff = If(emp.ProbationMonths > 0, emp.ProbationMonths, 6)
                If totalMonths < probationCutoff Then
                    isProbation = True
                End If
            End If
        End If

        record.PermissionIsDeduction = (hasEarlierLeave OrElse isProbation)

        Attendance.SaveDataToFile()
    End Sub

    Private Sub ProcessApproval(reqNo As String)
        empAttendance.InitializeData()
        Dim req = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Comp Off")
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm:ss tt")
            Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

            If currentUserId = "2026260301" OrElse currentUserId = "2025240301" OrElse currentUserId = "2026060501" OrElse currentUserId = "2026010402" Then
                req.Stage1Status = "Approved"
                req.Stage1By = adminName
                req.Stage1At = timeNow
                empAttendance.SaveRequestsToFile()
            Else
                req.Status = "Approved"
                req.ApprovedBy = adminName
                req.ApprovedAt = timeNow
                If String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending" Then
                    req.Stage1Status = "Approved" : req.Stage1By = adminName : req.Stage1At = timeNow
                End If
                FinalizeCompOff(req)
                empAttendance.SaveRequestsToFile()
            End If

            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
        End If
    End Sub

    Private Sub ProcessRejection(reqNo As String)
        empAttendance.InitializeData()
        Dim req = RequestLookupHelper.FindRequest(empAttendance.EmpRequests, reqNo, "Comp Off")
        If req IsNot Nothing Then
            Dim adminName As String = If(Session("UserName") IsNot Nothing, Session("UserName").ToString(), "Admin")
            Dim timeNow As String = DateTime.Now.ToString("dd-MM-yyyy hh:mm:ss tt")
            Dim currentUserId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))

            req.Status = "Rejected"
            req.ApprovedBy = adminName
            req.ApprovedAt = timeNow
            If String.IsNullOrEmpty(req.Stage1Status) OrElse req.Stage1Status = "Pending" Then
                req.Stage1Status = "Rejected" : req.Stage1By = adminName : req.Stage1At = timeNow
            End If
            FinalizeRejection(req)
            empAttendance.SaveRequestsToFile()

            ' Update Master Page Badge
            Dim master = CType(Me.Master, SiteMaster)
            If master IsNot Nothing Then master.UpdateNotificationBadge()

            BindGrid()
        End If
    End Sub

    Private Sub RemoveAttendanceRecord(req As EmpRequest)
        If req Is Nothing Then Return
        Attendance.LoadDataFromFile()

        Dim lDate As DateTime = DateTime.MinValue
        ApprovalDateHelper.TryExtractDateAfterLabel(req.Details, "Leave From:", lDate)

        If RemoveAttendanceRecordFromMemory(req, lDate) Then
            Attendance.SaveDataToFile()
        End If
    End Sub

    Private Function RemoveAttendanceRecordFromMemory(req As EmpRequest, lDate As DateTime) As Boolean
        Dim existingIndex As Integer = -1
        If Not String.IsNullOrEmpty(req.RequestNo) Then
            existingIndex = Attendance.AttendanceData.FindIndex(Function(r) r IsNot Nothing AndAlso (r.EmployeeId IsNot Nothing AndAlso r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso r.RequestNo = req.RequestNo))
        End If

        If existingIndex = -1 AndAlso lDate <> DateTime.MinValue Then
            existingIndex = Attendance.AttendanceData.FindIndex(Function(r) r IsNot Nothing AndAlso (r.EmployeeId IsNot Nothing AndAlso r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase) AndAlso r.AttendanceDate.Date = lDate.Date AndAlso If(r.Status, "").Equals("compoff", StringComparison.OrdinalIgnoreCase)))
        End If

        If existingIndex >= 0 Then
            Attendance.AttendanceData.RemoveAt(existingIndex)
            Return True
        End If

        Return False
    End Function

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











