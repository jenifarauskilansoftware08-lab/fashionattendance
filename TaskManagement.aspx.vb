Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Collections.Generic
Imports System.Linq

Partial Public Class TaskManagement
    Inherits System.Web.UI.Page

    ' Global controls (from previous edits)
    Protected WithEvents btnCreateTask As Global.System.Web.UI.WebControls.LinkButton
    Protected WithEvents txtStaffFilter As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents ddlBranch As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents txtFilterStartDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents txtFilterDueDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents lblTaskCount As Global.System.Web.UI.WebControls.Label
    Protected WithEvents gvTasks As Global.System.Web.UI.WebControls.GridView
    Protected WithEvents upMain As Global.System.Web.UI.UpdatePanel
    Protected WithEvents upModal As Global.System.Web.UI.UpdatePanel
    Protected WithEvents upView As Global.System.Web.UI.UpdatePanel

    ' View Modal Details
    Protected WithEvents litViewID As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litViewSubject As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litViewStaff As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litViewDept As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litViewDue As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litViewStatus As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litViewDesc As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents rptTaskTimeline As Global.System.Web.UI.WebControls.Repeater

    ' Modal Controls (New)
    Protected WithEvents txtNewTaskNo As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents txtNewTaskTitle As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents txtNewTaskStartDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents txtNewTaskDueDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents ddlNewTaskPriority As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents ddlNewTaskDepartment As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents ddlNewTaskDesignation As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents ddlNewTaskAssignee As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents ddlNewTaskBranch As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents ddlNewTaskStatus As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents txtNewTaskDesc As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents txtSearchAssignee As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents dlAllStaff As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents btnCommitTask As Global.System.Web.UI.WebControls.LinkButton

    ' Transfer Modal Controls
    Protected WithEvents upTransfer As Global.System.Web.UI.UpdatePanel
    Protected WithEvents litTransferTaskId As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litTransferTaskNo As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litTransferTitle As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents rblTransferType As Global.System.Web.UI.WebControls.RadioButtonList
    Protected WithEvents ddlTransferDept As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents ddlTransferStaff As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents txtTransferReason As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents btnConfirmTransfer As Global.System.Web.UI.WebControls.LinkButton

    ' Dashboard Stat Labels
    Protected WithEvents lblStatTotal As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblStatProgress As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblStatCompleted As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblStatOverdue As Global.System.Web.UI.WebControls.Label
    Protected WithEvents upSummary As Global.System.Web.UI.UpdatePanel
    Protected WithEvents rptSummary As Global.System.Web.UI.WebControls.Repeater
    Protected WithEvents phEmptySummary As Global.System.Web.UI.WebControls.PlaceHolder
    Protected WithEvents summaryTitle As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents summaryHeader As Global.System.Web.UI.HtmlControls.HtmlGenericControl

    ' History Controls
    ' History Controls (deprecated)

    Public Function GetLatestProgress(dataItem As Object) As String
        Try
            Dim task = CType(dataItem, TaskItem)
            If task.ProgressHistory IsNot Nothing AndAlso task.ProgressHistory.Count > 0 Then
                Return task.ProgressHistory.OrderByDescending(Function(x) x.LogDate).First().ProgressPercentage.ToString()
            End If
        Catch
        End Try
        Return "0"
    End Function

    ' Sub-Admin Logic
    Public Class TaskSubAdminConfig
        Public Property SubAdminId As String
        Public Property AllowedDepts As List(Of String)
        Public Property AllowedBranches As List(Of String)
    End Class

    Private Function GetSubAdminConfig(userId As String) As TaskSubAdminConfig
        If String.IsNullOrEmpty(userId) Then Return Nothing
        Dim configs As New List(Of TaskSubAdminConfig) From {
            New TaskSubAdminConfig With {
                .SubAdminId = "2025240301",
                .AllowedDepts = New List(Of String) From {"software"},
                .AllowedBranches = New List(Of String) From {"coimbatore"}
            },
            New TaskSubAdminConfig With {
                .SubAdminId = "2026260301",
                .AllowedDepts = New List(Of String) From {"sales"},
                .AllowedBranches = New List(Of String) From {"chennai", "coimbatore"}
            },
            New TaskSubAdminConfig With {
                .SubAdminId = "2026060501",
                .AllowedDepts = New List(Of String) From {"service engineer"},
                .AllowedBranches = New List(Of String) From {"coimbatore", "chennai"}
            },
            New TaskSubAdminConfig With {
                .SubAdminId = "2026010402",
                .AllowedDepts = New List(Of String) From {"sales", "service engineer"},
                .AllowedBranches = New List(Of String) From {"hyderabad", "pune"}
            }
        }
        Return configs.FirstOrDefault(Function(c) c.SubAdminId = userId)
    End Function

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        ' Redirect employees to their simplified task management page
        Dim currentUserId = Session("UserId").ToString()
        Dim isAdmin = UserHelper.IsAdmin(currentUserId)
        Dim subAdminConfig = GetSubAdminConfig(currentUserId)

        If Not isAdmin AndAlso subAdminConfig Is Nothing Then
            Response.Redirect("empTaskManagement.aspx")
            Return
        End If

        If Not IsPostBack Then
            BindFilters()
            BindDepartments()
            BindDesignations()
            BindStaff()
            BindTasks()
            BindStats() ' Update dashboard numbers
            BindAllStaffDataList()

            ' Initialize New Task Form Defaults
            GenerateTaskNo()
            txtNewTaskStartDate.Text = Date.Today.ToString("yyyy-MM-dd")
            txtNewTaskDueDate.Text = Date.Today.AddDays(1).ToString("yyyy-MM-dd")
        End If
    End Sub

    Private Sub BindAllStaffDataList()
        Dim emps = Attendance.LoadEmployeesFromDb()
        
        Dim currentUserId = Session("UserId").ToString()
        Dim subAdminConfig = GetSubAdminConfig(currentUserId)
        Dim filteredEmps = emps.AsQueryable()
        
        If subAdminConfig IsNot Nothing Then
            filteredEmps = filteredEmps.Where(Function(x) subAdminConfig.AllowedDepts.Any(Function(d) Not String.IsNullOrEmpty(x.Dept) AndAlso x.Dept.ToLower().Contains(d)) AndAlso subAdminConfig.AllowedBranches.Any(Function(b) Not String.IsNullOrEmpty(x.Branch) AndAlso x.Branch.ToLower().Contains(b)))
        End If
        
        Dim options As New StringBuilder()
        For Each emp In filteredEmps.ToList()
            options.Append($"<option value=""{emp.Name} ({emp.Id})""></option>")
        Next
        dlAllStaff.InnerHtml = options.ToString()
    End Sub

    Protected Sub txtSearchAssignee_TextChanged(sender As Object, e As EventArgs)
        Dim searchVal = txtSearchAssignee.Text.Trim()
        If String.IsNullOrEmpty(searchVal) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowModal", "showCreateTaskModal();", True)
            Return
        End If

        Dim emps = Attendance.LoadEmployeesFromDb()
        Dim selectedEmp = emps.FirstOrDefault(Function(x) searchVal.Contains(x.Id))
        If selectedEmp Is Nothing Then selectedEmp = emps.FirstOrDefault(Function(x) x.Name.ToLower() = searchVal.ToLower())

        If selectedEmp IsNot Nothing Then
            If Not String.IsNullOrEmpty(selectedEmp.Dept) Then
                If ddlNewTaskDepartment.Items.FindByValue(selectedEmp.Dept) IsNot Nothing Then
                    ddlNewTaskDepartment.SelectedValue = selectedEmp.Dept
                End If
                BindDesignations()
            End If

            If Not String.IsNullOrEmpty(selectedEmp.Designation) Then
                If ddlNewTaskDesignation.Items.FindByValue(selectedEmp.Designation) IsNot Nothing Then
                    ddlNewTaskDesignation.SelectedValue = selectedEmp.Designation
                End If
                BindStaff()
            End If

            ' Make sure the staff is in the dropdown, else add temporarily
            If ddlNewTaskAssignee.Items.FindByValue(selectedEmp.Id) Is Nothing Then
                ddlNewTaskAssignee.Items.Add(New ListItem(selectedEmp.Name & " (" & selectedEmp.Id & ")", selectedEmp.Id))
            End If
            ddlNewTaskAssignee.SelectedValue = selectedEmp.Id

            If Not String.IsNullOrEmpty(selectedEmp.Branch) Then
                If ddlNewTaskBranch.Items.FindByValue(selectedEmp.Branch) IsNot Nothing Then
                    ddlNewTaskBranch.SelectedValue = selectedEmp.Branch
                End If
            End If

            ' Optionally clear the search box so value doesn't linger ambiguously
            txtSearchAssignee.Text = ""
        End If

        upModal.Update()
        ScriptManager.RegisterStartupScript(upModal, upModal.GetType(), "ShowModalSettings", "showCreateTaskModal();", True)
    End Sub

    Private Sub BindStats()
        Dim tasks = LoadTasksFromFile()

        Dim currentUserId = Session("UserId").ToString()
        Dim subAdminConfig = GetSubAdminConfig(currentUserId)

        Dim filtered = tasks.AsEnumerable()

        If subAdminConfig IsNot Nothing Then
            Dim subAdminEmps = Attendance.LoadEmployeesFromDb()
            Dim allowedEmps = subAdminEmps.Where(Function(x) subAdminConfig.AllowedDepts.Any(Function(d) Not String.IsNullOrEmpty(x.Dept) AndAlso x.Dept.ToLower().Contains(d)) AndAlso subAdminConfig.AllowedBranches.Any(Function(b) Not String.IsNullOrEmpty(x.Branch) AndAlso x.Branch.ToLower().Contains(b))).Select(Function(x) x.Id).ToList()
            filtered = filtered.Where(Function(x) allowedEmps.Contains(x.EmployeeId) OrElse (x.AssignedBy IsNot Nothing AndAlso x.AssignedBy = currentUserId))
        End If

        lblStatTotal.Text = filtered.Count().ToString()
        lblStatProgress.Text = filtered.Where(Function(x) Not String.IsNullOrEmpty(x.Status) AndAlso x.Status.Equals("In Progress", StringComparison.OrdinalIgnoreCase)).Count().ToString()
        lblStatCompleted.Text = filtered.Where(Function(x) Not String.IsNullOrEmpty(x.Status) AndAlso (x.Status.Equals("Completed", StringComparison.OrdinalIgnoreCase) Or x.Status.Equals("Done", StringComparison.OrdinalIgnoreCase))).Count().ToString()
        lblStatOverdue.Text = filtered.Where(Function(x)
                                                 Dim d As DateTime
                                                 If DateTime.TryParse(x.Deadline, d) Then
                                                     Return d.Date < Date.Today AndAlso Not String.IsNullOrEmpty(x.Status) AndAlso Not x.Status.Equals("Completed", StringComparison.OrdinalIgnoreCase)
                                                 End If
                                                 Return False
                                             End Function).Count().ToString()
    End Sub

    Private Sub GenerateTaskNo()
        Dim tasks = LoadTasksFromFile()
        Dim nextId = 1
        If tasks.Count > 0 Then
            ' Parse IDs like T001 to find max
            Try
                Dim maxId = tasks.Max(Function(x) Integer.Parse(x.TaskId.Substring(1)))
                nextId = maxId + 1
            Catch
                nextId = tasks.Count + 1
            End Try
        End If
        txtNewTaskNo.Text = "T" & nextId.ToString("D3")
    End Sub


    Private Sub BindFilters()
        ' Populate main branch filter from shared Attendance data
        Dim emps = Attendance.LoadEmployeesFromDb()

        Dim currentUserId = Session("UserId").ToString()
        Dim subAdminConfig = GetSubAdminConfig(currentUserId)
        Dim filteredEmps = emps.AsQueryable()

        If subAdminConfig IsNot Nothing Then
            filteredEmps = filteredEmps.Where(Function(x) subAdminConfig.AllowedDepts.Any(Function(d) Not String.IsNullOrEmpty(x.Dept) AndAlso x.Dept.ToLower().Contains(d)) AndAlso subAdminConfig.AllowedBranches.Any(Function(b) Not String.IsNullOrEmpty(x.Branch) AndAlso x.Branch.ToLower().Contains(b)))
        End If

        Dim branches = filteredEmps.Select(Function(x) x.Branch).Where(Function(x) Not String.IsNullOrEmpty(x)).Distinct().ToList()
        ddlBranch.Items.Clear()
        ddlBranch.Items.Add(New ListItem("All Branches", ""))
        ddlNewTaskBranch.Items.Clear()
        For Each b In branches
            ddlBranch.Items.Add(New ListItem(b, b))
            ddlNewTaskBranch.Items.Add(New ListItem(b, b))
        Next
    End Sub

    Private Sub BindDepartments()
        Dim emps = Attendance.LoadEmployeesFromDb()

        Dim currentUserId = Session("UserId").ToString()
        Dim subAdminConfig = GetSubAdminConfig(currentUserId)
        Dim filteredEmps = emps.AsQueryable()

        If subAdminConfig IsNot Nothing Then
            filteredEmps = filteredEmps.Where(Function(x) subAdminConfig.AllowedDepts.Any(Function(d) Not String.IsNullOrEmpty(x.Dept) AndAlso x.Dept.ToLower().Contains(d)) AndAlso subAdminConfig.AllowedBranches.Any(Function(b) Not String.IsNullOrEmpty(x.Branch) AndAlso x.Branch.ToLower().Contains(b)))
        End If

        Dim depts = filteredEmps.Select(Function(x) x.Dept).Where(Function(x) Not String.IsNullOrEmpty(x)).Distinct().ToList()
        ddlNewTaskDepartment.Items.Clear()
        ddlNewTaskDepartment.Items.Add(New ListItem("-- Select Dept --", ""))
        For Each d In depts
            ddlNewTaskDepartment.Items.Add(New ListItem(d, d))
        Next
    End Sub

    Private Sub BindDesignations()
        Dim emps = Attendance.LoadEmployeesFromDb()

        Dim currentUserId = Session("UserId").ToString()
        Dim subAdminConfig = GetSubAdminConfig(currentUserId)
        Dim filteredEmps = emps.AsQueryable()

        If subAdminConfig IsNot Nothing Then
            filteredEmps = filteredEmps.Where(Function(x) subAdminConfig.AllowedDepts.Any(Function(d) Not String.IsNullOrEmpty(x.Dept) AndAlso x.Dept.ToLower().Contains(d)) AndAlso subAdminConfig.AllowedBranches.Any(Function(b) Not String.IsNullOrEmpty(x.Branch) AndAlso x.Branch.ToLower().Contains(b)))
        End If

        ' Filter designations by selected department
        If ddlNewTaskDepartment.SelectedValue <> "" Then
            Dim dept = ddlNewTaskDepartment.SelectedValue
            filteredEmps = filteredEmps.Where(Function(x) x.Dept = dept)
        End If

        Dim desigs = filteredEmps.Select(Function(x) x.Designation).Where(Function(x) Not String.IsNullOrEmpty(x)).Distinct().OrderBy(Function(x) x).ToList()

        ' Save current selection if possible
        Dim currentSelection = ddlNewTaskDesignation.SelectedValue

        ddlNewTaskDesignation.Items.Clear()
        ddlNewTaskDesignation.Items.Add(New ListItem("-- Select Desig --", ""))
        For Each d In desigs
            ddlNewTaskDesignation.Items.Add(New ListItem(d, d))
        Next

        ' Restore selection if it still exists in the new filtered list
        If Not String.IsNullOrEmpty(currentSelection) AndAlso ddlNewTaskDesignation.Items.FindByValue(currentSelection) IsNot Nothing Then
            ddlNewTaskDesignation.SelectedValue = currentSelection
        End If
    End Sub

    Protected Sub FilterStaff(sender As Object, e As EventArgs)
        ' Check which dropdown triggered the postback
        Dim ddl = TryCast(sender, DropDownList)

        ' If Department changed, we need to refresh the Designation list FIRST
        If ddl IsNot Nothing AndAlso ddl.ID = "ddlNewTaskDepartment" Then
            BindDesignations()
        End If

        ' Always refresh the staff list based on both current selections
        BindStaff()

        ' Keep modal open after AJAX postback
        upModal.Update()
        ScriptManager.RegisterStartupScript(upModal, upModal.GetType(), "ShowModalPostBack", "showCreateTaskModal();", True)
    End Sub

    Private Sub BindStaff()
        Dim emps = Attendance.LoadEmployeesFromDb()

        Dim currentUserId = Session("UserId").ToString()
        Dim subAdminConfig = GetSubAdminConfig(currentUserId)
        Dim filtered = emps.AsQueryable()

        If subAdminConfig IsNot Nothing Then
            filtered = filtered.Where(Function(x) subAdminConfig.AllowedDepts.Any(Function(d) Not String.IsNullOrEmpty(x.Dept) AndAlso x.Dept.ToLower().Contains(d)) AndAlso subAdminConfig.AllowedBranches.Any(Function(b) Not String.IsNullOrEmpty(x.Branch) AndAlso x.Branch.ToLower().Contains(b)))
        End If

        ' Dynamic filtering logic based on user selections
        If ddlNewTaskDepartment.SelectedValue <> "" Then
            Dim dept = ddlNewTaskDepartment.SelectedValue
            filtered = filtered.Where(Function(x) x.Dept = dept)
        End If
        If ddlNewTaskDesignation.SelectedValue <> "" Then
            Dim desig = ddlNewTaskDesignation.SelectedValue
            filtered = filtered.Where(Function(x) x.Designation = desig)
        End If

        ddlNewTaskAssignee.Items.Clear()
        ddlNewTaskAssignee.Items.Add(New ListItem("-- Select Staff --", ""))
        For Each emp In filtered.ToList()
            ddlNewTaskAssignee.Items.Add(New ListItem(emp.Name & " (" & emp.Id & ")", emp.Id))
        Next
    End Sub

    Protected Sub btnCommitTask_Click(sender As Object, e As EventArgs)
        Try
            ' Mandatory field validation
            If String.IsNullOrWhiteSpace(txtNewTaskTitle.Text) Then
                upModal.Update()
                ScriptManager.RegisterStartupScript(upModal, upModal.GetType(), "ValTask1", "showCustomToast('Please enter the Task Subject!', true);", True)
                Return
            End If

            If String.IsNullOrWhiteSpace(txtNewTaskDesc.Text) Then
                upModal.Update()
                ScriptManager.RegisterStartupScript(upModal, upModal.GetType(), "ValTask2", "showCustomToast('Please provide Instruction / Goals!', true);", True)
                Return
            End If

            ' Collect data from modal
            Dim newTask As New TaskItem With {
                .TaskId = txtNewTaskNo.Text,
                .TaskTitle = txtNewTaskTitle.Text,
                .EmployeeName = ddlNewTaskAssignee.SelectedItem.Text,
                .EmployeeId = ddlNewTaskAssignee.SelectedValue,
                .Dept = ddlNewTaskDepartment.SelectedValue,
                .Designation = ddlNewTaskDesignation.SelectedValue,
                .Priority = ddlNewTaskPriority.SelectedValue,
                .Status = ddlNewTaskStatus.SelectedValue,
                .Deadline = ParseSafeDate(txtNewTaskDueDate.Text).ToString("yyyy-MM-dd"),
                .StartDate = ParseSafeDate(txtNewTaskStartDate.Text).ToString("yyyy-MM-dd"),
                .Instructions = txtNewTaskDesc.Text,
                .Initials = GetInitials(ddlNewTaskAssignee.SelectedItem.Text),
                .Branch = ddlNewTaskBranch.SelectedValue,
                .AssignedBy = Session("UserId").ToString(),
                .AssignedByName = UserHelper.GetAdminDisplayName(Session("UserId").ToString())
            }

            UpsertTask(newTask)
            BindTasks()
            GenerateTaskNo() ' Reset for next
            btnCommitTask.Text = "DELEGATE TASK" ' Reset button text
            BindStats() ' Update numbers

            ' Update both panels to ensure UI is in sync
            upMain.Update()
            upModal.Update()

            ScriptManager.RegisterStartupScript(upModal, upModal.GetType(), "ConfirmTask", "showCustomToast('Task successfully delegated!'); hideCreateTaskModal();", True)
        Catch ex As Exception
            upModal.Update()
            ScriptManager.RegisterStartupScript(upModal, upModal.GetType(), "ErrorTask", "showCustomToast('Error saving task: " & ex.Message.Replace("'", "") & "', true);", True)
        End Try
    End Sub

    Private Function GetInitials(name As String) As String
        If String.IsNullOrEmpty(name) Then Return "ET"
        Dim parts = name.Trim().Split(New Char() {" "c}, StringSplitOptions.RemoveEmptyEntries)
        If parts.Length >= 2 Then
            Return parts(0).Substring(0, 1).ToUpper() & parts(parts.Length - 1).Substring(0, 1).ToUpper()
        End If
        Return If(name.Length > 0, name.Trim().Substring(0, 1).ToUpper(), "ET")
    End Function

    Private Sub UpsertTask(task As TaskItem)
        Dim tasks = LoadTasksFromFile()
        Dim existing = tasks.FirstOrDefault(Function(x) x.TaskId = task.TaskId)

        If existing IsNot Nothing Then
            ' Update existing
            existing.TaskTitle = task.TaskTitle
            existing.EmployeeId = task.EmployeeId
            existing.EmployeeName = task.EmployeeName
            existing.Dept = task.Dept
            existing.Designation = task.Designation
            existing.Branch = task.Branch
            existing.Priority = task.Priority
            existing.Status = task.Status
            existing.Deadline = task.Deadline
            existing.StartedAt = task.StartedAt
            existing.Instructions = task.Instructions
            existing.Initials = task.Initials
            ' Update last assigner info if modified
            existing.AssignedBy = task.AssignedBy
            existing.AssignedByName = task.AssignedByName

            ' Update Transfer Fields
            existing.IsTransferPending = task.IsTransferPending
            existing.RequestedToId = task.RequestedToId
            existing.RequestedToName = task.RequestedToName
            existing.RequestedDept = task.RequestedDept
            existing.RequestedDesignation = task.RequestedDesignation
            existing.TransferReason = task.TransferReason
        Else
            ' Add new
            tasks.Add(task)
        End If

        Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
        Dim json = serializer.Serialize(tasks)
        System.IO.File.WriteAllText(Server.MapPath("~/App_Data/TaskData.json"), json)
    End Sub

    Private Function LoadTasksFromFile() As List(Of TaskItem)
        Dim path = Server.MapPath("~/App_Data/TaskData.json")
        If Not System.IO.File.Exists(path) Then Return New List(Of TaskItem)()
        Dim json = System.IO.File.ReadAllText(path)
        Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
        Return serializer.Deserialize(Of List(Of TaskItem))(json)
    End Function

    Private Sub BindTasks()
        Dim tasks = LoadTasksFromFile()

        Dim currentUserId = Session("UserId").ToString()
        Dim subAdminConfig = GetSubAdminConfig(currentUserId)

        ' Apply Main Page Filters
        Dim filtered = tasks.AsEnumerable()

        If subAdminConfig IsNot Nothing Then
            Dim subAdminEmps = Attendance.LoadEmployeesFromDb()
            Dim allowedEmps = subAdminEmps.Where(Function(x) subAdminConfig.AllowedDepts.Any(Function(d) Not String.IsNullOrEmpty(x.Dept) AndAlso x.Dept.ToLower().Contains(d)) AndAlso subAdminConfig.AllowedBranches.Any(Function(b) Not String.IsNullOrEmpty(x.Branch) AndAlso x.Branch.ToLower().Contains(b))).Select(Function(x) x.Id).ToList()
            filtered = filtered.Where(Function(x) allowedEmps.Contains(x.EmployeeId) OrElse (x.AssignedBy IsNot Nothing AndAlso x.AssignedBy = currentUserId))
        End If

        If Not String.IsNullOrEmpty(txtStaffFilter.Text) Then
            Dim query = txtStaffFilter.Text.ToLower()
            filtered = filtered.Where(Function(x) x.EmployeeName.ToLower().Contains(query) Or x.EmployeeId.ToLower().Contains(query))
        End If

        If ddlBranch.SelectedValue <> "" Then
            Dim branch = ddlBranch.SelectedValue.Trim().ToLower()
            filtered = filtered.Where(Function(x) x.Branch.Trim().ToLower() = branch)
        End If

        If Not String.IsNullOrEmpty(txtFilterStartDate.Text) Then
            Dim sDate As Date
            If Date.TryParse(txtFilterStartDate.Text, sDate) Then
                filtered = filtered.Where(Function(x) x.StartDate >= sDate)
            End If
        End If

        If Not String.IsNullOrEmpty(txtFilterDueDate.Text) Then
            Dim dDate As Date
            If Date.TryParse(txtFilterDueDate.Text, dDate) Then
                filtered = filtered.Where(Function(x)
                                              Dim d As DateTime
                                              Return DateTime.TryParse(x.Deadline, d) AndAlso d.Date <= dDate.Date
                                          End Function)
            End If
        End If

        Dim finalTasks = filtered.OrderByDescending(Function(x) x.TaskId).ToList()

        Dim emps = Attendance.LoadEmployeesFromDb()
        For Each t In finalTasks
            Dim emp = emps.FirstOrDefault(Function(e) e.Id = t.EmployeeId)
            If emp IsNot Nothing Then
                t.PhotoPath = emp.PhotoPath
            End If
        Next

        gvTasks.DataSource = finalTasks
        gvTasks.DataBind()

        ' Update Counter Label
        lblTaskCount.Text = finalTasks.Count.ToString()

        ' Re-sync stats on every bind
        If IsPostBack Then BindStats()
    End Sub

    Protected Sub ShowSummary_Click(sender As Object, e As EventArgs)
        Try
            Dim btn = CType(sender, LinkButton)
            Dim category = btn.CommandArgument
            Dim tasks = LoadTasksFromFile()
            Dim filtered As New List(Of TaskItem)

            summaryTitle.InnerText = category & " Tasks"

            Dim currentUserId = Session("UserId").ToString()
            Dim subAdminConfig = GetSubAdminConfig(currentUserId)
            Dim baseTasks = tasks.AsEnumerable()

            If subAdminConfig IsNot Nothing Then
                Dim subAdminEmps = Attendance.LoadEmployeesFromDb()
                Dim allowedEmps = subAdminEmps.Where(Function(x) subAdminConfig.AllowedDepts.Any(Function(d) Not String.IsNullOrEmpty(x.Dept) AndAlso x.Dept.ToLower().Contains(d)) AndAlso subAdminConfig.AllowedBranches.Any(Function(b) Not String.IsNullOrEmpty(x.Branch) AndAlso x.Branch.ToLower().Contains(b))).Select(Function(x) x.Id).ToList()
                baseTasks = baseTasks.Where(Function(x) allowedEmps.Contains(x.EmployeeId) OrElse (x.AssignedBy IsNot Nothing AndAlso x.AssignedBy = currentUserId))
            End If

            ' Set Header Color based on category
            Select Case category
                Case "Total"
                    summaryHeader.Style("background") = "#6366f1"
                    filtered = baseTasks.ToList()
                Case "In Progress"
                    summaryHeader.Style("background") = "#f59e0b"
                    filtered = baseTasks.Where(Function(x) Not String.IsNullOrEmpty(x.Status) AndAlso x.Status.Equals("In Progress", StringComparison.OrdinalIgnoreCase)).ToList()
                Case "Completed"
                    summaryHeader.Style("background") = "#10b981"
                    filtered = baseTasks.Where(Function(x) Not String.IsNullOrEmpty(x.Status) AndAlso (x.Status.Equals("Completed", StringComparison.OrdinalIgnoreCase) Or x.Status.Equals("Done", StringComparison.OrdinalIgnoreCase))).ToList()
                Case "Overdue"
                    summaryHeader.Style("background") = "#ef4444"
                    filtered = baseTasks.Where(Function(x)
                                                   Dim d As DateTime
                                                   Return DateTime.TryParse(x.Deadline, d) AndAlso d.Date < Date.Today AndAlso Not String.IsNullOrEmpty(x.Status) AndAlso Not x.Status.Equals("Completed", StringComparison.OrdinalIgnoreCase)
                                               End Function).ToList()
            End Select

            Dim emps = Attendance.LoadEmployeesFromDb()
            For Each t In filtered
                Dim emp = emps.FirstOrDefault(Function(ex) ex.Id = t.EmployeeId)
                If emp IsNot Nothing Then t.PhotoPath = emp.PhotoPath
            Next

            rptSummary.DataSource = filtered.OrderByDescending(Function(x) x.Deadline).ToList()
            rptSummary.DataBind()
            phEmptySummary.Visible = (filtered.Count = 0)

            upSummary.Update()
            ScriptManager.RegisterStartupScript(upSummary, upSummary.GetType(), "ShowSummary", "showSummaryModal();", True)
        Catch ex As Exception
            upSummary.Update()
            ScriptManager.RegisterStartupScript(upSummary, upSummary.GetType(), "ErrSumm", "alert('Error: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub

    Protected Sub FilterChanged(sender As Object, e As EventArgs)
        gvTasks.PageIndex = 0
        BindTasks()
        upMain.Update()
    End Sub

    Protected Sub gvTasks_PageIndexChanging(sender As Object, e As GridViewPageEventArgs) Handles gvTasks.PageIndexChanging
        gvTasks.PageIndex = e.NewPageIndex
        BindTasks()
        upMain.Update()
    End Sub

    Protected Sub gvTasks_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles gvTasks.RowCommand
        If e.CommandName = "ViewTask" Then
            Try
                Dim taskId = e.CommandArgument.ToString()
                Dim tasks = LoadTasksFromFile()
                Dim task = tasks.FirstOrDefault(Function(x) x.TaskId = taskId)

                If task IsNot Nothing Then
                    ' Set basic details
                    litViewID.Text = task.TaskId
                    litViewSubject.Text = If(task.TaskTitle, "")
                    litViewStaff.Text = If(task.EmployeeName, "")
                    litViewDept.Text = If(task.Dept, "")
                    Dim dDue As DateTime
                    If DateTime.TryParse(task.Deadline, dDue) Then
                        litViewDue.Text = dDue.ToString("dd MMM yyyy")
                    Else
                        litViewDue.Text = task.Deadline
                    End If
                    litViewStatus.Text = If(task.Status, "")
                    litViewDesc.Text = If(task.Instructions, "")

                    Dim timelineData As New List(Of Object)()

                    ' 1. Assignment Landmark
                    Dim dStart As DateTime
                    DateTime.TryParse(task.StartDate, dStart)
                    timelineData.Add(New With {
                        .IsMilestone = True,
                        .EventTitle = "TASK CREATED",
                        .EventDescription = "Task assigned to " & task.EmployeeName,
                        .Remarks = "",
                        .AttachmentPath = "",
                        .EventDate = dStart,
                        .PerformedBy = If(String.IsNullOrEmpty(task.AssignedByName), "Admin", task.AssignedByName)
                    })

                    ' 2. Started Milestone
                    If Not String.IsNullOrEmpty(task.StartedAt) Then
                        Dim dStarted As DateTime
                        DateTime.TryParse(task.StartedAt, dStarted)
                        timelineData.Add(New With {
                            .IsMilestone = True,
                            .EventTitle = "TASK STARTED",
                            .EventDescription = "Employee started working on this task",
                            .Remarks = "",
                            .AttachmentPath = "",
                            .EventDate = dStarted,
                            .PerformedBy = task.EmployeeName
                        })
                    End If

                    ' 3. Detailed Progress Updates
                    If task.ProgressHistory IsNot Nothing Then
                        For Each log In task.ProgressHistory
                            timelineData.Add(New With {
                                .IsMilestone = False,
                                .EventTitle = "PROGRESS UPDATE",
                                .EventDescription = "Progress level reached " & log.ProgressPercentage & "%",
                                .Remarks = log.Remarks,
                                .AttachmentPath = log.AttachmentPath,
                                .EventDate = log.LogDate,
                                .PerformedBy = If(String.IsNullOrEmpty(log.CreatedBy), task.EmployeeName, log.CreatedBy)
                            })
                        Next
                    End If

                    ' 4. Completion Milestone
                    If Not String.IsNullOrEmpty(task.CompletedAt) Then
                        Dim dComp As DateTime
                        DateTime.TryParse(task.CompletedAt, dComp)
                        timelineData.Add(New With {
                            .IsMilestone = True,
                            .EventTitle = "TASK COMPLETED",
                            .EventDescription = "Task officially marked as completed",
                            .Remarks = "",
                            .AttachmentPath = "",
                            .EventDate = dComp,
                            .PerformedBy = task.EmployeeName
                        })
                    End If

                    ' Bind to chronological timeline (Oldest first, Completed last)
                    rptTaskTimeline.DataSource = timelineData.OrderBy(Function(x) x.EventDate).ToList()
                    rptTaskTimeline.DataBind()

                    If upView IsNot Nothing Then
                        upView.Update()
                        ScriptManager.RegisterStartupScript(upView, upView.GetType(), "ShowViewPop" & taskId, "showViewTaskModal();", True)
                    End If
                End If
            Catch ex As Exception
                If upView IsNot Nothing Then upView.Update()
                ScriptManager.RegisterStartupScript(upView, upView.GetType(), "ErrView", "alert('Unable to view task: " & ex.Message.Replace("'", "") & "');", True)
            End Try
        ElseIf e.CommandName = "EditTask" Then
            Dim taskId = e.CommandArgument.ToString()
            Dim tasks = LoadTasksFromFile()
            Dim task = tasks.FirstOrDefault(Function(x) x.TaskId = taskId)

            If task IsNot Nothing Then
                txtNewTaskNo.Text = task.TaskId
                txtNewTaskTitle.Text = task.TaskTitle
                
                ' Populate DDLs
                If ddlNewTaskBranch.Items.FindByValue(task.Branch) IsNot Nothing Then ddlNewTaskBranch.SelectedValue = task.Branch
                If ddlNewTaskDepartment.Items.FindByValue(task.Dept) IsNot Nothing Then ddlNewTaskDepartment.SelectedValue = task.Dept
                
                ' Trigger cascading DDL updates
                BindDesignations()
                If ddlNewTaskDesignation.Items.FindByValue(task.Designation) IsNot Nothing Then ddlNewTaskDesignation.SelectedValue = task.Designation
                
                BindStaff()
                If ddlNewTaskAssignee.Items.FindByValue(task.EmployeeId) IsNot Nothing Then ddlNewTaskAssignee.SelectedValue = task.EmployeeId

                ddlNewTaskPriority.SelectedValue = task.Priority
                ddlNewTaskStatus.SelectedValue = task.Status
                
                Dim dDue As DateTime
                If DateTime.TryParse(task.Deadline, dDue) Then
                    txtNewTaskDueDate.Text = dDue.ToString("yyyy-MM-dd")
                Else
                    txtNewTaskDueDate.Text = task.Deadline
                End If

                Dim dStart As DateTime
                If DateTime.TryParse(task.StartDate, dStart) Then
                    txtNewTaskStartDate.Text = dStart.ToString("yyyy-MM-dd")
                Else
                    txtNewTaskStartDate.Text = task.StartDate
                End If

                txtNewTaskDesc.Text = task.Instructions
                
                btnCommitTask.Text = "UPDATE TASK"
                
                upModal.Update()
                ScriptManager.RegisterStartupScript(upModal, upModal.GetType(), "ShowEdit", "showCreateTaskModal();", True)
            End If
        ElseIf e.CommandName = "ReviewTransfer" Then
            Dim taskId = e.CommandArgument.ToString()
            Dim tasks = LoadTasksFromFile()
            Dim task = tasks.FirstOrDefault(Function(x) x.TaskId = taskId)

            If task IsNot Nothing Then
                litTransferTaskId.Text = task.TaskId
                litTransferTaskNo.Text = task.TaskId
                litTransferTitle.Text = task.TaskTitle
                txtTransferReason.Text = task.TransferReason
                
                ' Pre-populate based on request
                BindTransferDepartments()
                If ddlTransferDept.Items.FindByValue(task.RequestedDept) IsNot Nothing Then
                    ddlTransferDept.SelectedValue = task.RequestedDept
                End If
                
                BindTargetStaff(task.RequestedDept, "Staff")
                If ddlTransferStaff.Items.FindByValue(task.RequestedToId) IsNot Nothing Then
                    ddlTransferStaff.SelectedValue = task.RequestedToId
                End If

                upTransfer.Update()
                ScriptManager.RegisterStartupScript(upTransfer, upTransfer.GetType(), "ShowTransfer", "showTransferModal();", True)
            End If
        End If
    End Sub

    ' Transfer Logic Helper Methods
    Private Sub BindTransferDepartments()
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt = db.GETDATA("SELECT DISTINCT DepartmentName FROM DepartmentInfo ORDER BY DepartmentName")
            ddlTransferDept.Items.Clear()
            ddlTransferDept.Items.Add(New ListItem("All Departments", ""))
            If dt IsNot Nothing Then
                For Each row As DataRow In dt.Rows
                    ddlTransferDept.Items.Add(New ListItem(row("DepartmentName").ToString(), row("DepartmentName").ToString()))
                Next
            End If
        Catch
        End Try
    End Sub

    Private Sub BindTargetStaff(dept As String, type As String)
        Try
            ddlTransferStaff.Items.Clear()
            ddlTransferStaff.Items.Add(New ListItem("Select Recipient", ""))

            Dim db As New SqlCn()
            db.connect()
            Dim sql As String = ""
            If type = "Admin" Then
                sql = "SELECT DISTINCT FullName, EmploymentID FROM Employees WHERE (Rights LIKE '%Admin%' OR Rights LIKE '%HRFDYL%' OR CreateID IN ('hrfdyl', 'admin')) AND IsActive = 1"
            Else
                sql = "SELECT DISTINCT FullName, EmploymentID FROM Employees WHERE IsActive = 1"
                If Not String.IsNullOrEmpty(dept) Then
                    sql &= $" AND Department = '{dept.Replace("'", "''")}'"
                End If
            End If
            sql &= " ORDER BY FullName"

            Dim dt = db.GETDATA(sql)
            If dt IsNot Nothing Then
                For Each row As DataRow In dt.Rows
                    ddlTransferStaff.Items.Add(New ListItem(row("FullName").ToString(), row("EmploymentID").ToString()))
                Next
            End If
        Catch
        End Try
    End Sub

    Protected Sub DeptChanged(sender As Object, e As EventArgs)
        BindTargetStaff(ddlTransferDept.SelectedValue, rblTransferType.SelectedValue)
        upTransfer.Update()
    End Sub

    Protected Sub TransferTypeChanged(sender As Object, e As EventArgs)
        If rblTransferType.SelectedValue = "Admin" Then
            ddlTransferDept.Enabled = False
            BindTargetStaff("", "Admin")
        Else
            ddlTransferDept.Enabled = True
            BindTargetStaff(ddlTransferDept.SelectedValue, "Staff")
        End If
        upTransfer.Update()
    End Sub

    Protected Sub btnConfirmTransfer_Click(sender As Object, e As EventArgs)
        Try
            Dim taskId = litTransferTaskId.Text
            Dim targetId = ddlTransferStaff.SelectedValue
            
            If String.IsNullOrEmpty(targetId) Then
                upTransfer.Update()
                ScriptManager.RegisterStartupScript(upTransfer, upTransfer.GetType(), "Err", "showCustomToast('Please select a recipient.', true);", True)
                Return
            End If

            Dim tasks = LoadTasksFromFile()
            Dim task = tasks.FirstOrDefault(Function(x) x.TaskId = taskId)

            If task IsNot Nothing Then
                Dim db As New SqlCn()
                db.connect()
                Dim dt = db.GETDATA($"SELECT FullName, Department, Designation FROM Employees WHERE EmploymentID = '{targetId}'")
                
                If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                    ' Apply the transfer
                    task.EmployeeId = targetId
                    task.EmployeeName = dt.Rows(0)("FullName").ToString()
                    task.Dept = dt.Rows(0)("Department").ToString()
                    ' Clean up existing transfer logs with dates using RegEx
                    If Not String.IsNullOrEmpty(task.Instructions) Then
                        task.Instructions = System.Text.RegularExpressions.Regex.Replace(task.Instructions, "\[TRANSFER COMPLETED BY ADMIN\]:.*?(\r?\n|$)", "").Trim()
                        ' Also remove orphaned timestamps
                        task.Instructions = System.Text.RegularExpressions.Regex.Replace(task.Instructions, "\s*:\s*\d{1,2}\s+[A-Za-z]{3}\s+\d{4}\s+\d{2}:\d{2}", "").Trim()
                    End If
                    task.IsTransferPending = False
                    task.RequestedToId = Nothing
                    task.RequestedToName = Nothing
                    task.RequestedDept = Nothing
                    task.RequestedDesignation = Nothing
                    task.TransferReason = Nothing
                    
                    ' Reset Task Status for new owner
                    task.Status = "Not Started"
                    task.StartedAt = Nothing
                    
                    UpsertTask(task)
                    BindTasks()
                    BindStats()
                    upMain.Update()
                    ScriptManager.RegisterStartupScript(upMain, upMain.GetType(), "Succ", "showCustomToast('Task transfer completed successfully!'); hideTransferModal();", True)
                End If
            End If
        Catch ex As Exception
            upMain.Update()
            ScriptManager.RegisterStartupScript(upMain, upMain.GetType(), "Err", "showCustomToast('Final transfer failed: " & ex.Message.Replace("'", "") & "', true);", True)
        End Try
    End Sub

    Public Function GetDueDateStyle(deadlineObj As Object, status As Object) As String
        If deadlineObj Is Nothing OrElse IsDBNull(deadlineObj) Then Return "color: #1e293b; font-weight: 700;"
        Dim deadline As DateTime
        If DateTime.TryParse(deadlineObj.ToString(), deadline) Then
            If deadline.Date < Date.Today AndAlso status.ToString() <> "Completed" Then
                Return "color: #ef4444; font-weight: 800;"
            End If
        End If
        Return "color: #1e293b; font-weight: 700;"
    End Function

    Public Function GetStaffAvatar(photoPath As Object, employeeName As Object) As String
        Dim path = Convert.ToString(photoPath)
        Dim name = Convert.ToString(employeeName)
        Dim fallback = If(Not String.IsNullOrEmpty(name), name.Substring(0, 1).ToUpper(), "E")

        If Not String.IsNullOrEmpty(path) Then
            Try
                Dim physicalPath = Server.MapPath(path)
                If System.IO.File.Exists(physicalPath) Then
                    Return $"<img src='{path}' class='avatar-img' />"
                End If
            Catch ex As Exception
                ' Fallback if MapPath fails
            End Try
        End If
        
        Return fallback
    End Function

    Public Function GetStaffName(employeeName As Object) As String
        Dim name = Convert.ToString(employeeName)
        If String.IsNullOrEmpty(name) Then Return "Unknown"
        Return name.Split("("c)(0).Trim()
    End Function
    Public Function FormatTaskDate(ByVal dateObj As Object) As String
        If dateObj Is Nothing OrElse IsDBNull(dateObj) Then Return ""
        Dim dateStr = dateObj.ToString()
        If String.IsNullOrEmpty(dateStr) Then Return ""
        Dim d As DateTime
        If DateTime.TryParse(dateStr, d) Then
            Return d.ToString("dd MMM yyyy")
        End If
        Return dateStr
    End Function

    Private Function ParseSafeDate(ByVal dateStr As String) As DateTime
        If String.IsNullOrEmpty(dateStr) Then Return DateTime.Today
        Dim d As DateTime
        ' Handle standard HTML5 format (yyyy-MM-dd) and common user formats
        Dim formats As String() = {"yyyy-MM-dd", "dd-MM-yyyy", "dd/MM/yyyy", "MM-dd-yyyy", "MM/dd/yyyy"}
        If DateTime.TryParseExact(dateStr.Trim(), formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, d) Then
            Return d.Date ' Strip time to prevent TZ shifts
        End If
        If DateTime.TryParse(dateStr, d) Then
            Return d.Date
        End If
        Return DateTime.Today.Date
    End Function

End Class

