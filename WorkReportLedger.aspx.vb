Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Collections.Generic
Imports System.Web.Script.Serialization
Imports System.IO
Imports System.Linq
Imports System.Data

' Unique name for this page to avoid namespace conflicts

Partial Public Class WorkReportLedger
    Inherits System.Web.UI.Page

    Protected WithEvents hfSelectedEmpName As Global.System.Web.UI.WebControls.HiddenField

    <System.Web.Services.WebMethod()>
    Public Shared Function GetEmployeeSuggestions(query As String) As List(Of EmployeeSummary)
        Dim results As New List(Of EmployeeSummary)()
        Try
            ' Ensure data is loaded (WebMethod doesn't trigger Page_Load)
            LoadDataFromFile()

            ' Get unique employees from the current work entries
            ' Use a more explicit approach to avoid LINQ overload issues
            Dim filtered = New List(Of AdminWorkReportData)()
            For Each entry In WorkEntries
                If entry.EmployeeName IsNot Nothing AndAlso entry.EmployeeName.IndexOf(query, StringComparison.OrdinalIgnoreCase) >= 0 Then
                    filtered.Add(entry)
                End If
            Next

            ' Group by name and pick the one with most complete data
            Dim uniqueEmps = filtered.GroupBy(Function(x) x.EmployeeName.Trim().ToLower()) _
                                     .Select(Function(g)
                                                 ' Try to find a record that has designation or department
                                                 Dim best = g.OrderByDescending(Function(x)
                                                                                    Dim score = 0
                                                                                    If Not String.IsNullOrEmpty(x.Designation) Then score += 2
                                                                                    If Not String.IsNullOrEmpty(x.Department) Then score += 1
                                                                                    Return score
                                                                                End Function).First()
                                                 Return best
                                             End Function) _
                                     .Take(10).ToList()

            For Each emp In uniqueEmps
                results.Add(New EmployeeSummary() With {
                    .Name = emp.EmployeeName,
                    .Branch = If(emp.Branch, ""),
                    .Designation = If(emp.Designation, ""),
                    .Department = If(emp.Department, "")
                })
            Next
        Catch
        End Try
        Return results
    End Function

    Public Class EmployeeSummary
        Public Property Name As String
        Public Property Branch As String
        Public Property Designation As String
        Public Property Department As String
    End Class

    ' Static list to hold data
    Public Shared Property WorkEntries As New List(Of AdminWorkReportData)
    Private Const DATA_FILE As String = "WorkEntries.json"

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        LoadDataFromFile()

        If Not IsPostBack Then
            PopulateFilters()
            BindGrid()
        End If
    End Sub

    Private Sub PopulateFilters()
        ' Populate Branch Filter
        Dim branches = WorkEntries.Select(Function(x) x.Branch).Where(Function(b) Not String.IsNullOrEmpty(b)).Distinct().OrderBy(Function(b) b).ToList()
        ddlFilterBranch.Items.Clear()
        ddlFilterBranch.Items.Add(New ListItem("All Branches", ""))
        For Each b In branches
            ddlFilterBranch.Items.Add(New ListItem(b, b))
        Next

        ' If branch is in QueryString, select it
        Dim currentBranch As String = BranchHelper.GetBranch(Request)
        If Not String.IsNullOrEmpty(currentBranch) AndAlso currentBranch <> "All Branches" Then
            Dim matchedItem = ddlFilterBranch.Items.Cast(Of ListItem)().FirstOrDefault(Function(i) i.Value.IndexOf(currentBranch, StringComparison.OrdinalIgnoreCase) >= 0 OrElse currentBranch.IndexOf(i.Value, StringComparison.OrdinalIgnoreCase) >= 0)
            If matchedItem IsNot Nothing Then
                ddlFilterBranch.SelectedValue = matchedItem.Value
            End If
        End If

        Dim db As New SqlCn()
        Try
            db.connect()

            ' Populate Designation Filter from settings
            Dim dtDesignations = db.GETDATA("SELECT DISTINCT Designation FROM DepartmentInfo WHERE Designation IS NOT NULL AND Designation <> '' ORDER BY Designation")
            ddlFilterDesignation.Items.Clear()
            ddlFilterDesignation.Items.Add(New ListItem("All Designations", ""))
            For Each row As DataRow In dtDesignations.Rows
                Dim d = row("Designation").ToString()
                ddlFilterDesignation.Items.Add(New ListItem(d, d))
            Next

            ' Populate Dept Filter from settings
            Dim dtDepts = db.GETDATA("SELECT DISTINCT DepartmentName FROM DepartmentInfo WHERE DepartmentName IS NOT NULL AND DepartmentName <> '' ORDER BY DepartmentName")
            ddlFilterDepartment.Items.Clear()
            ddlFilterDepartment.Items.Add(New ListItem("All Departments", ""))
            For Each row As DataRow In dtDepts.Rows
                Dim d = row("DepartmentName").ToString()
                ddlFilterDepartment.Items.Add(New ListItem(d, d))
            Next
        Catch ex As Exception
            ' Fallback to distinct values from current data if DB fails
            Dim designations = WorkEntries.Select(Function(x) x.Designation).Where(Function(d) Not String.IsNullOrEmpty(d)).Distinct().OrderBy(Function(d) d).ToList()
            ddlFilterDesignation.Items.Clear()
            ddlFilterDesignation.Items.Add(New ListItem("All Designations", ""))
            For Each d In designations
                ddlFilterDesignation.Items.Add(New ListItem(d, d))
            Next

            Dim depts = WorkEntries.Select(Function(x) x.Department).Where(Function(d) Not String.IsNullOrEmpty(d)).Distinct().OrderBy(Function(d) d).ToList()
            ddlFilterDepartment.Items.Clear()
            ddlFilterDepartment.Items.Add(New ListItem("All Departments", ""))
            For Each d In depts
                ddlFilterDepartment.Items.Add(New ListItem(d, d))
            Next
        End Try
    End Sub

    Private Sub BindGrid()
        Dim allEntries = WorkEntries.OrderByDescending(Function(x) x.CreatedAt).ToList()

        Dim fromDateStr As String = txtFilterFromDate.Text.Trim()
        Dim toDateStr As String = txtFilterToDate.Text.Trim()

        Dim dFrom As DateTime = DateTime.MinValue
        Dim dTo As DateTime = DateTime.MaxValue
        Dim isDateFiltered As Boolean = False

        If Not String.IsNullOrEmpty(fromDateStr) AndAlso Not String.IsNullOrEmpty(toDateStr) Then
            dFrom = ParseDateRobust(fromDateStr)
            dTo = ParseDateRobust(toDateStr)
            isDateFiltered = True
        ElseIf Not String.IsNullOrEmpty(fromDateStr) Then
            dFrom = ParseDateRobust(fromDateStr)
            dTo = dFrom
            isDateFiltered = True
        ElseIf Not String.IsNullOrEmpty(toDateStr) Then
            dTo = ParseDateRobust(toDateStr)
            dFrom = dTo
            isDateFiltered = True
        End If

        If isDateFiltered Then
            allEntries = allEntries.Where(Function(x)
                                              Dim entryDate = ParseDateRobust(x.EntryDate)
                                              Return entryDate <> DateTime.MinValue AndAlso entryDate.Date >= dFrom.Date AndAlso entryDate.Date <= dTo.Date
                                          End Function).ToList()
        End If

        Dim branch = ddlFilterBranch.SelectedValue
        If Not String.IsNullOrEmpty(branch) Then
            allEntries = allEntries.Where(Function(x) x.Branch IsNot Nothing AndAlso (x.Branch.IndexOf(branch, StringComparison.OrdinalIgnoreCase) >= 0 OrElse branch.IndexOf(x.Branch, StringComparison.OrdinalIgnoreCase) >= 0)).ToList()
        End If

        Dim designation = ddlFilterDesignation.SelectedValue
        If Not String.IsNullOrEmpty(designation) Then
            allEntries = allEntries.Where(Function(x) Not String.IsNullOrEmpty(x.Designation) AndAlso x.Designation.Equals(designation, StringComparison.OrdinalIgnoreCase)).ToList()
        End If

        Dim dept = ddlFilterDepartment.SelectedValue
        If Not String.IsNullOrEmpty(dept) Then
            allEntries = allEntries.Where(Function(x) Not String.IsNullOrEmpty(x.Department) AndAlso x.Department.Equals(dept, StringComparison.OrdinalIgnoreCase)).ToList()
        End If

        Dim empName = hfSelectedEmpName.Value.Trim()
        If String.IsNullOrEmpty(empName) Then empName = txtFilterEmployeeName.Text.Trim()
        If Not String.IsNullOrEmpty(empName) Then
            Dim filteredList As New List(Of AdminWorkReportData)()
            For Each x In allEntries
                If x.EmployeeName IsNot Nothing AndAlso x.EmployeeName.IndexOf(empName, StringComparison.OrdinalIgnoreCase) >= 0 Then
                    filteredList.Add(x)
                End If
            Next
            allEntries = filteredList
        End If

        If ddlPageSize IsNot Nothing AndAlso Not String.IsNullOrEmpty(ddlPageSize.SelectedValue) Then
            gvWorkReports.PageSize = Convert.ToInt32(ddlPageSize.SelectedValue)
        End If

        gvWorkReports.DataSource = allEntries
        gvWorkReports.DataBind()

        ' Update custom pager outside the grid
        If lblPageIndex IsNot Nothing AndAlso btnPrev IsNot Nothing AndAlso btnNext IsNot Nothing AndAlso pnlPager IsNot Nothing Then
            lblPageIndex.Text = (gvWorkReports.PageIndex + 1).ToString()
            btnPrev.Enabled = (gvWorkReports.PageIndex > 0)
            btnNext.Enabled = (gvWorkReports.PageIndex < (gvWorkReports.PageCount - 1))
            pnlPager.Visible = (gvWorkReports.PageCount > 1)
        End If

        ' Fetch Presents from Attendance System for the filtered period and employee filters
        Dim attData = LoadAttendanceData()
        Dim allEmps = EmployeeHelper.Load(True)

        If Not String.IsNullOrEmpty(branch) Then
            allEmps = allEmps.Where(Function(e) e IsNot Nothing AndAlso e.Branch IsNot Nothing AndAlso (e.Branch.IndexOf(branch, StringComparison.OrdinalIgnoreCase) >= 0 OrElse branch.IndexOf(e.Branch, StringComparison.OrdinalIgnoreCase) >= 0)).ToList()
        End If
        If Not String.IsNullOrEmpty(designation) Then
            allEmps = allEmps.Where(Function(e) e IsNot Nothing AndAlso e.Designation IsNot Nothing AndAlso e.Designation.Equals(designation, StringComparison.OrdinalIgnoreCase)).ToList()
        End If
        If Not String.IsNullOrEmpty(dept) Then
            allEmps = allEmps.Where(Function(e) e IsNot Nothing AndAlso e.Dept IsNot Nothing AndAlso e.Dept.Equals(dept, StringComparison.OrdinalIgnoreCase)).ToList()
        End If
        If Not String.IsNullOrEmpty(empName) Then
            allEmps = allEmps.Where(Function(e) e.Name IsNot Nothing AndAlso e.Name.IndexOf(empName, StringComparison.OrdinalIgnoreCase) >= 0).ToList()
        End If

        Dim validEmpIds = allEmps.Select(Function(e) e.Id).ToHashSet()

        Dim dFrom_att As DateTime = If(isDateFiltered, dFrom, DateTime.Now.Date)
        Dim dTo_att As DateTime = If(isDateFiltered, dTo, DateTime.Now.Date)

        Dim presentsCount = attData.Where(Function(r)
Dim rDate = r.AttendanceDate.ToLocalTime().Date
                                              Dim s = If(r.Status, "").Trim().ToLower()
                                              Return rDate >= dFrom_att.Date AndAlso rDate <= dTo_att.Date AndAlso
                                                     validEmpIds.Contains(r.EmployeeId) AndAlso
                                                     (s = "present" OrElse s = "onduty" OrElse s = "halfday")
                                          End Function).Select(Function(r) r.EmployeeId).Distinct().Count()

        ' Work Report Count (Unique employees who submitted reports in the filtered period)
        Dim reportCount As Integer = 0
        Dim validEmpIdsLower = validEmpIds.Select(Function(id) id.ToLower().Trim()).ToHashSet()
        If isDateFiltered Then
            reportCount = allEntries.Where(Function(x) Not String.IsNullOrEmpty(x.EmployeeNo) AndAlso validEmpIdsLower.Contains(x.EmployeeNo.ToLower().Trim())) _
                                    .Select(Function(x) x.EmployeeNo.ToLower().Trim()).Distinct().Count()
        Else
            Dim todayDate = DateTime.Now.Date
            reportCount = allEntries.Where(Function(x)
                                               Dim eDate = ParseDateRobust(x.EntryDate)
                                               Return eDate <> DateTime.MinValue AndAlso eDate.Date = todayDate AndAlso
                                                      Not String.IsNullOrEmpty(x.EmployeeNo) AndAlso validEmpIdsLower.Contains(x.EmployeeNo.ToLower().Trim())
                                           End Function).Select(Function(x) x.EmployeeNo.ToLower().Trim()).Distinct().Count()
        End If

        ' Calculate Total Reports (Filtered by branch/dept, but NOT date)
        Dim totalUnfilteredReportsCount = WorkEntries.Where(Function(x) validEmpIds.Contains(x.EmployeeNo)).Count()
        lblTotalReports.Text = totalUnfilteredReportsCount.ToString()
        lblTotalStaff.Text = validEmpIds.Count.ToString()
        lblPresents.Text = presentsCount.ToString()
        lblTodayWorkReports.Text = reportCount.ToString()

        ' Calculate missing reports specifically for the target date (dTo_att)
        Dim targetDate As DateTime = dTo_att.Date
        Dim targetPresentEmps = attData.Where(Function(r)
Dim rDate = r.AttendanceDate.ToLocalTime().Date
                                                  Dim s = If(r.Status, "").Trim().ToLower()
                                                  Return rDate = targetDate AndAlso
                                                         validEmpIds.Contains(r.EmployeeId) AndAlso
                                                         (s = "present" OrElse s = "onduty" OrElse s = "halfday")
                                              End Function).ToList()

        Dim targetReportEmps = allEntries.Where(Function(x)
                                                    Dim eDate = ParseDateRobust(x.EntryDate)
                                                    Return eDate <> DateTime.MinValue AndAlso eDate.Date = targetDate AndAlso Not String.IsNullOrEmpty(x.EmployeeNo)
                                                End Function).Select(Function(x) x.EmployeeNo.ToLower().Trim()).Distinct().ToHashSet()

        Dim missingCount = targetPresentEmps.Where(Function(p) Not String.IsNullOrEmpty(p.EmployeeId) AndAlso Not targetReportEmps.Contains(p.EmployeeId.ToLower().Trim())).Count()
        Dim lblMissingReports As Label = CType(FindControlRecursive(Me, "lblMissingReports"), Label)
        If lblMissingReports IsNot Nothing Then
            lblMissingReports.Text = missingCount.ToString()
        End If
    End Sub

    Private Function GetTargetDateForStats() As DateTime
        Dim dFromStr As String = txtFilterFromDate.Text.Trim()
        Dim dToStr As String = txtFilterToDate.Text.Trim()
        Dim targetDate As DateTime = DateTime.Now.Date

        If Not String.IsNullOrEmpty(dFromStr) Then
            targetDate = ParseDateRobust(dFromStr).Date
        ElseIf Not String.IsNullOrEmpty(dToStr) Then
            targetDate = ParseDateRobust(dToStr).Date
        End If
        Return targetDate
    End Function

    
    Private Function GetFilteredEmployees() As List(Of Employee)
        Dim allEmps = EmployeeHelper.Load(True)
        Dim branch = ddlFilterBranch.SelectedValue
        Dim designation = ddlFilterDesignation.SelectedValue
        Dim dept = ddlFilterDepartment.SelectedValue
        Dim empName = txtFilterEmployeeName.Text.Trim()

        If Not String.IsNullOrEmpty(branch) Then allEmps = allEmps.Where(Function(emp) emp.Branch IsNot Nothing AndAlso (emp.Branch.IndexOf(branch, StringComparison.OrdinalIgnoreCase) >= 0 OrElse branch.IndexOf(emp.Branch, StringComparison.OrdinalIgnoreCase) >= 0)).ToList()
        If Not String.IsNullOrEmpty(designation) Then allEmps = allEmps.Where(Function(emp) emp.Designation IsNot Nothing AndAlso emp.Designation.Equals(designation, StringComparison.OrdinalIgnoreCase)).ToList()
        If Not String.IsNullOrEmpty(dept) Then allEmps = allEmps.Where(Function(emp) emp.Dept IsNot Nothing AndAlso emp.Dept.Equals(dept, StringComparison.OrdinalIgnoreCase)).ToList()
        If Not String.IsNullOrEmpty(empName) Then allEmps = allEmps.Where(Function(em) em.Name IsNot Nothing AndAlso em.Name.IndexOf(empName, StringComparison.OrdinalIgnoreCase) >= 0).ToList()
        Return allEmps
    End Function

    Private Sub ConfigureStatsModal(title As String, icon As String, bgColor As String, desc As String, emptyText As String)
        Dim statsModalHeader As HtmlGenericControl = CType(FindControlRecursive(Me, "statsModalHeader"), HtmlGenericControl)
        Dim statsModalTitle As HtmlGenericControl = CType(FindControlRecursive(Me, "statsModalTitle"), HtmlGenericControl)
        Dim statsModalIcon As HtmlGenericControl = CType(FindControlRecursive(Me, "statsModalIcon"), HtmlGenericControl)
        Dim statsModalDesc As HtmlGenericControl = CType(FindControlRecursive(Me, "statsModalDesc"), HtmlGenericControl)
        Dim statsEmptyText As HtmlGenericControl = CType(FindControlRecursive(Me, "statsEmptyText"), HtmlGenericControl)
        Dim statsEmptyIcon As HtmlGenericControl = CType(FindControlRecursive(Me, "statsEmptyIcon"), HtmlGenericControl)

        If statsModalHeader IsNot Nothing Then statsModalHeader.Style("background") = bgColor
        If statsModalTitle IsNot Nothing Then statsModalTitle.InnerHtml = $"<i class=""{icon}"" style=""margin-right:8px;""></i> " & title
        If statsModalDesc IsNot Nothing Then statsModalDesc.InnerText = desc
        If statsEmptyText IsNot Nothing Then statsEmptyText.InnerText = emptyText
    End Sub

    
    Protected Sub btnTotalStaff_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim allEmps = GetFilteredEmployees()
        Dim staffList = allEmps.Select(Function(p) New With {
            .EmpNo = p.Id,
            .Name = p.Name,
            .Designation = If(p.Designation, ""),
            .Dept = If(p.Dept, ""),
            .Branch = p.Branch
        }).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal("Total Staff", "fas fa-users", "#475569", "Staff List:", "No staff found.")
        ShowStatsModal(staffList)
    End Sub

Protected Sub btnPresents_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim targetDate = GetTargetDateForStats()
        Dim allEmps = GetFilteredEmployees()
        Dim validEmpIds = allEmps.Select(Function(emp) emp.Id).ToHashSet()

        Dim presentEmps = LoadAttendanceData().Where(Function(r)
                                                         Dim rDate = r.AttendanceDate.ToLocalTime().Date
                                                         Dim s = If(r.Status, "").Trim().ToLower()
                                                         Return rDate = targetDate AndAlso validEmpIds.Contains(r.EmployeeId) AndAlso (s = "present" OrElse s = "onduty" OrElse s = "halfday")
                                                     End Function).Select(Function(p)
                                                                              Dim empDetails = allEmps.FirstOrDefault(Function(emp) emp.Id = p.EmployeeId)
                                                                              Return New With {
                                                                                  .EmpNo = p.EmployeeId,
                                                                                  .Name = If(empDetails IsNot Nothing, empDetails.Name, p.EmployeeId),
                                                                                  .Designation = If(empDetails IsNot Nothing, empDetails.Designation, ""),
                                                                                  .Dept = If(empDetails IsNot Nothing, empDetails.Dept, ""),
                                                                                  .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                              }
                                                                          End Function).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal($"Presents on {targetDate:dd MMM yyyy}", "fas fa-user-check", "#166534", "Staff marked as present:", "No presents found for this date.")
        ShowStatsModal(presentEmps)
    End Sub

    Protected Sub btnWorkReports_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim targetDate = GetTargetDateForStats()
        Dim allEmps = GetFilteredEmployees()
        Dim validEmpIds = allEmps.Select(Function(emp) emp.Id).ToHashSet()

        Dim reportEmps = WorkEntries.Where(Function(x)
                                               Dim eDate = ParseDateRobust(x.EntryDate)
                                               Return eDate <> DateTime.MinValue AndAlso eDate.Date = targetDate AndAlso validEmpIds.Contains(x.EmployeeNo)
                                           End Function).Select(Function(x) x.EmployeeNo).Distinct().Select(Function(empId)
                                                                                                                Dim empDetails = allEmps.FirstOrDefault(Function(emp) emp.Id = empId)
                                                                                                                Return New With {
                                                                                                                    .EmpNo = empId,
                                                                                                                    .Name = If(empDetails IsNot Nothing, empDetails.Name, empId),
                                                                                                                    .Designation = If(empDetails IsNot Nothing, empDetails.Designation, ""),
                                                                                                                    .Dept = If(empDetails IsNot Nothing, empDetails.Dept, ""),
                                                                                                                    .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                                                                }
                                                                                                            End Function).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal($"Work Reports on {targetDate:dd MMM yyyy}", "fas fa-file-alt", "#0369a1", "Staff who submitted reports:", "No reports submitted for this date.")
        ShowStatsModal(reportEmps)
    End Sub

    Protected Sub btnTotalReports_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim allEmps = GetFilteredEmployees()
        Dim validEmpIds = allEmps.Select(Function(emp) emp.Id).ToHashSet()

        ' Total Reports should NOT filter by date!
        Dim allReportsList = WorkEntries.Where(Function(x) validEmpIds.Contains(x.EmployeeNo)) _
                                        .Select(Function(x)
                                                    Dim empDetails = allEmps.FirstOrDefault(Function(emp) emp.Id = x.EmployeeNo)
                                                    Return New With {
                                                        .EmpNo = x.EmployeeNo,
                                                        .Name = If(empDetails IsNot Nothing, empDetails.Name, x.EmployeeName),
                                                        .Designation = If(empDetails IsNot Nothing, empDetails.Designation, x.Designation),
                                                        .Dept = If(empDetails IsNot Nothing, empDetails.Dept, x.Department),
                                                        .Branch = $"Req: {x.RequestNo} | {x.EntryDate}"
                                                    }
                                                End Function).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal("Total Reports", "fas fa-copy", "#3730a3", "All reports submitted (All time):", "No reports submitted.")
        ShowStatsModal(allReportsList)
    End Sub

    Protected Sub btnMissingReports_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim targetDate = GetTargetDateForStats()
        Dim allEmps = GetFilteredEmployees()
        Dim validEmpIds = allEmps.Select(Function(emp) emp.Id).ToHashSet()

        Dim presentEmps = LoadAttendanceData().Where(Function(r)
                                                         Dim rDate = r.AttendanceDate.ToLocalTime().Date
                                                         Dim s = If(r.Status, "").Trim().ToLower()
                                                         Return rDate = targetDate AndAlso validEmpIds.Contains(r.EmployeeId) AndAlso (s = "present" OrElse s = "onduty" OrElse s = "halfday")
                                                     End Function).ToList()

        Dim reportEmps = WorkEntries.Where(Function(x)
                                               Dim eDate = ParseDateRobust(x.EntryDate)
                                               Return eDate <> DateTime.MinValue AndAlso eDate.Date = targetDate AndAlso validEmpIds.Contains(x.EmployeeNo)
                                           End Function).Select(Function(x) x.EmployeeNo).Distinct().ToHashSet()

        Dim missingList = presentEmps.Where(Function(p) Not reportEmps.Contains(p.EmployeeId)).Select(Function(p)
                                                                                                          Dim empDetails = allEmps.FirstOrDefault(Function(emp) emp.Id = p.EmployeeId)
                                                                                                          Return New With {
                                                                                                              .EmpNo = p.EmployeeId,
                                                                                                              .Name = If(empDetails IsNot Nothing, empDetails.Name, p.EmployeeId),
                                                                                                              .Designation = If(empDetails IsNot Nothing, empDetails.Designation, ""),
                                                                                                              .Dept = If(empDetails IsNot Nothing, empDetails.Dept, ""),
                                                                                                              .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                                                          }
                                                                                                      End Function).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal($"Missing Reports on {targetDate:dd MMM yyyy}", "fas fa-exclamation-circle", "#be123c", "Staff present but no report submitted:", "All present staff have submitted reports!")
        ShowStatsModal(missingList)
    End Sub

    Private Sub ShowStatsModal(dataList As Object)
        Dim rptMissingReports As Repeater = CType(FindControlRecursive(Me, "rptMissingReports"), Repeater)
        Dim phNoMissing As PlaceHolder = CType(FindControlRecursive(Me, "phNoMissing"), PlaceHolder)
        Dim upMissing As UpdatePanel = CType(FindControlRecursive(Me, "upMissing"), UpdatePanel)

        If rptMissingReports IsNot Nothing Then
            rptMissingReports.DataSource = dataList
            rptMissingReports.DataBind()
            
            Dim count As Integer = 0
            If TypeOf dataList Is IEnumerable Then
                For Each itm In DirectCast(dataList, IEnumerable)
                    count += 1
                Next
            End If
            
            rptMissingReports.Visible = (count > 0)
            If phNoMissing IsNot Nothing Then phNoMissing.Visible = (count = 0)
        End If

        If upMissing IsNot Nothing Then upMissing.Update()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowStats", "showStatsModal();", True)
    End Sub

    Private Function LoadAttendanceData() As List(Of AttendanceRecord)
        Try
            Dim filePath As String = HttpContext.Current.Server.MapPath("~/App_Data/AttendanceData.json")
            If File.Exists(filePath) Then
                Dim json As String = File.ReadAllText(filePath)
                Dim serializer As New JavaScriptSerializer()
                serializer.MaxJsonLength = Integer.MaxValue
                Return serializer.Deserialize(Of List(Of AttendanceRecord))(json)
            End If
        Catch
        End Try
        Return New List(Of AttendanceRecord)()
    End Function

    Protected Sub FilterChanged(sender As Object, e As EventArgs)
        gvWorkReports.PageIndex = 0
        BindGrid()
        Dim upStats As UpdatePanel = CType(FindControlRecursive(Me, "upStats"), UpdatePanel)
        If upStats IsNot Nothing Then upStats.Update()
    End Sub

    Protected Sub btnResetFilters_Click(sender As Object, e As EventArgs)
        txtFilterFromDate.Text = ""
        txtFilterToDate.Text = ""
        ddlFilterBranch.SelectedIndex = 0
        ddlFilterDesignation.SelectedIndex = 0
        ddlFilterDepartment.SelectedIndex = 0
        txtFilterEmployeeName.Text = ""
        hfSelectedEmpName.Value = ""
        gvWorkReports.PageIndex = 0
        BindGrid()
        Dim upStats As UpdatePanel = CType(FindControlRecursive(Me, "upStats"), UpdatePanel)
        If upStats IsNot Nothing Then upStats.Update()
    End Sub

    Protected Sub gvWorkReports_PageIndexChanging(sender As Object, e As GridViewPageEventArgs) Handles gvWorkReports.PageIndexChanging
        gvWorkReports.PageIndex = e.NewPageIndex
        BindGrid()
    End Sub

    Protected Sub ddlPageSize_SelectedIndexChanged(sender As Object, e As EventArgs)
        gvWorkReports.PageIndex = 0
        BindGrid()
    End Sub

    Protected Sub btnPrev_Click(sender As Object, e As EventArgs)
        If gvWorkReports.PageIndex > 0 Then
            gvWorkReports.PageIndex -= 1
            BindGrid()
        End If
    End Sub

    Protected Sub btnNext_Click(sender As Object, e As EventArgs)
        If gvWorkReports.PageIndex < (gvWorkReports.PageCount - 1) Then
            gvWorkReports.PageIndex += 1
            BindGrid()
        End If
    End Sub

    Protected Sub gvWorkReports_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles gvWorkReports.RowCommand
        If e.CommandName = "SendQuery" Then
            Dim id As String = e.CommandArgument.ToString()
            Dim entry = WorkEntries.FirstOrDefault(Function(x) x.Id = id)
            If entry IsNot Nothing Then
                entry.Status = "Query Raised"
                SaveDataToFile()
                BindGrid()
            End If
        End If
    End Sub

    Public Function FormatDate(dateStr As Object) As String
        If dateStr Is Nothing OrElse String.IsNullOrEmpty(dateStr.ToString()) Then Return ""
        Dim d As DateTime
        If DateTime.TryParse(dateStr.ToString(), d) Then
            Return d.ToString("dd-MM-yyyy")
        End If
        Return dateStr.ToString()
    End Function

    Public Function FormatTime(timeStr As Object) As String
        If timeStr Is Nothing OrElse String.IsNullOrEmpty(timeStr.ToString()) Then Return "-"
        Try
            Dim val As String = timeStr.ToString()
            Dim d As DateTime
            If DateTime.TryParse(val, d) Then
                Return d.ToString("hh:mm tt")
            End If

            ' Fallback for 24h strings like "15:51"
            Dim parts = val.Split(":"c)
            If parts.Length >= 2 Then
                Dim h As Integer, m As Integer
                If Integer.TryParse(parts(0), h) AndAlso Integer.TryParse(parts(1).Substring(0, 2), m) Then
                    Dim ampm = If(h >= 12, "PM", "AM")
                    h = If(h Mod 12 = 0, 12, h Mod 12)
                    Return h.ToString("D2") & ":" & m.ToString("D2") & " " & ampm
                End If
            End If
        Catch
        End Try
        Return timeStr.ToString()
    End Function

    Private Shared Sub LoadDataFromFile()
        Try
            Dim filePath As String = HttpContext.Current.Server.MapPath("~/App_Data/" & DATA_FILE)
            If File.Exists(filePath) Then
                Dim json As String = File.ReadAllText(filePath)
                Dim serializer As New JavaScriptSerializer()
                serializer.MaxJsonLength = Integer.MaxValue
                WorkEntries = serializer.Deserialize(Of List(Of AdminWorkReportData))(json)

                ' Migration: If Designation is empty but Department has a value, 
                ' it means it's an old record where designation was stored in the Department field.
                Dim needsSaving As Boolean = False
                For Each entry In WorkEntries
                    If String.IsNullOrEmpty(entry.Designation) AndAlso Not String.IsNullOrEmpty(entry.Department) Then
                        ' Assume existing Department values were actually Designations
                        entry.Designation = entry.Department
                        entry.Department = "" ' Clear it so it can be filled correctly later
                        needsSaving = True
                    End If
                Next
                If needsSaving Then SaveDataToFile()
            End If
        Catch ex As Exception
        End Try
        If WorkEntries Is Nothing Then WorkEntries = New List(Of AdminWorkReportData)()
    End Sub

    Private Shared Sub SaveDataToFile()
        Try
            Dim filePath As String = HttpContext.Current.Server.MapPath("~/App_Data/" & DATA_FILE)
            Dim serializer As New JavaScriptSerializer()
            serializer.MaxJsonLength = Integer.MaxValue
            Dim json As String = serializer.Serialize(WorkEntries)
            File.WriteAllText(filePath, json)
        Catch ex As Exception
        End Try
    End Sub
    Private Shared Function ParseDateRobust(dateStr As String) As DateTime
        If String.IsNullOrEmpty(dateStr) Then Return DateTime.MinValue
        Dim d As DateTime
        Dim formats = {"dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "MM/dd/yyyy", "d-M-yyyy", "M/d/yyyy"}
        If DateTime.TryParseExact(dateStr, formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, d) Then
            Return d
        End If
        If DateTime.TryParse(dateStr, d) Then
            Return d
        End If
        Return DateTime.MinValue
    End Function

    Private Function FindControlRecursive(root As Control, id As String) As Control
        If root.ID = id Then Return root
        For Each c As Control In root.Controls
            Dim t = FindControlRecursive(c, id)
            If t IsNot Nothing Then Return t
        Next
        Return Nothing
    End Function

End Class

<Serializable()>
Public Class AdminWorkReportData
    Public Property Id As String
    Public Property RequestNo As String
    Public Property EntryDate As String
    Public Property EntryTime As String
    Public Property SNo As String
    Public Property Branch As String
    Public Property Designation As String
    Public Property Department As String
    Public Property EmployeeNo As String
    Public Property EmployeeName As String
    Public Property VoiceBase64 As String
    Public Property Summary As String
    Public Property Status As String
    Public Property CreatedAt As DateTime

    

End Class




