Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Collections.Generic
Imports System.Linq
Imports System.Data

Partial Public Class empTaskManagement
    Inherits System.Web.UI.Page

    ' Stats Labels
    Protected WithEvents lblStatTotal As System.Web.UI.WebControls.Label
    Protected WithEvents lblStatProgress As System.Web.UI.WebControls.Label
    Protected WithEvents lblStatCompleted As System.Web.UI.WebControls.Label
    Protected WithEvents lblStatOverdue As System.Web.UI.WebControls.Label

    ' Filters
    Protected WithEvents txtTaskSearch As System.Web.UI.WebControls.TextBox
    Protected WithEvents ddlFilterPriority As System.Web.UI.WebControls.DropDownList
    Protected WithEvents txtFilterStartDate As System.Web.UI.WebControls.TextBox
    Protected WithEvents txtFilterDueDate As System.Web.UI.WebControls.TextBox

    ' Task Displays
    Protected WithEvents rptPriorityTasks As System.Web.UI.WebControls.Repeater
    Protected WithEvents rptAllTasks As System.Web.UI.WebControls.Repeater
    Protected WithEvents litTaskCount As System.Web.UI.WebControls.Literal
    Protected WithEvents phEmpty As System.Web.UI.WebControls.PlaceHolder

    ' Panels
    Protected WithEvents upMain As System.Web.UI.UpdatePanel
    Protected WithEvents upUpdate As System.Web.UI.UpdatePanel
    Protected WithEvents upView As System.Web.UI.UpdatePanel

    ' Modal Controls
    Protected WithEvents litEditID As System.Web.UI.WebControls.Literal
    Protected WithEvents litEditTitle As System.Web.UI.WebControls.Literal
    Protected WithEvents litEditDesc As System.Web.UI.WebControls.Literal
    Protected WithEvents ddlEditStatus As System.Web.UI.WebControls.DropDownList

    ' View Modal Controls
    Protected WithEvents litViewTitle As System.Web.UI.WebControls.Literal
    Protected WithEvents litViewPriority As System.Web.UI.WebControls.Literal
    Protected WithEvents litViewStatus As System.Web.UI.WebControls.Literal
    Protected WithEvents litViewDesc As System.Web.UI.WebControls.Literal
    Protected WithEvents litViewStartedAt As System.Web.UI.WebControls.Literal
    Protected WithEvents litViewCompleted As System.Web.UI.WebControls.Literal

    ' Upload Modal Controls
    Protected WithEvents litUploadTaskID As System.Web.UI.WebControls.Literal
    Protected WithEvents fuTaskFile As System.Web.UI.WebControls.FileUpload

    ' Timeline/History Controls
    Protected WithEvents gvLogHistory As System.Web.UI.WebControls.GridView
    Protected WithEvents btnAddLog As System.Web.UI.WebControls.LinkButton
    Protected WithEvents upLog As System.Web.UI.UpdatePanel
    Protected WithEvents hfLogId As System.Web.UI.WebControls.HiddenField
    Protected WithEvents txtLogDateTime As System.Web.UI.WebControls.TextBox
    Protected WithEvents txtLogProgressValue As System.Web.UI.WebControls.TextBox
    Protected WithEvents txtLogDescription As System.Web.UI.WebControls.TextBox
    Protected WithEvents fuLogFile As System.Web.UI.WebControls.FileUpload
    Protected WithEvents btnSaveLog As System.Web.UI.WebControls.LinkButton

    ' Transfer Controls
    Protected WithEvents btnUploadFile As System.Web.UI.WebControls.Button

    ' Transfer Modal Controls
    Protected WithEvents litTransferTaskId As System.Web.UI.WebControls.Literal
    Protected WithEvents litTransferTitle As System.Web.UI.WebControls.Literal
    Protected WithEvents rblTransferType As System.Web.UI.WebControls.RadioButtonList
    Protected WithEvents ddlTransferDept As System.Web.UI.WebControls.DropDownList
    Protected WithEvents ddlTransferStaff As System.Web.UI.WebControls.DropDownList
    Protected WithEvents txtTransferReason As System.Web.UI.WebControls.TextBox
    Protected WithEvents upTransfer As System.Web.UI.UpdatePanel
    Protected WithEvents btnConfirmTransfer As System.Web.UI.WebControls.LinkButton

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserId") Is Nothing OrElse String.IsNullOrEmpty(Session("UserId").ToString()) Then
            Response.Redirect("Login.aspx")
            Return
        End If

        ' Redirect admins to the main task management if they end up here
        Dim userId As String = Session("UserId").ToString()
        If UserHelper.IsAdmin(userId) Then
            Response.Redirect("TaskManagement.aspx")
            Return
        End If


        If Not IsPostBack Then
            BindTasks()
            BindStats()
            BindDepartments()
        End If
    End Sub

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

    Private Function GetCurrentEmployeeID() As String
        Try
            If Session("UserId") Is Nothing Then Return ""
            Dim userId As String = Session("UserId").ToString()
            Dim db As New SqlCn()
            db.connect()
            Dim dt As DataTable = db.GETDATA($"SELECT EmploymentID FROM Employees WHERE (CreateID = '{userId}' OR EmploymentID = '{userId}') AND IsActive = 1")
            If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                If Not IsDBNull(dt.Rows(0)("EmploymentID")) Then
                    Return dt.Rows(0)("EmploymentID").ToString()
                End If
            End If
            Return userId ' Fallback to UserId itself
        Catch ex As Exception
            ' Log error if possible
        End Try
        Return Session("UserId").ToString()
    End Function

    Private Sub BindStats()
        Dim rawEmpId = GetCurrentEmployeeID()
        If String.IsNullOrEmpty(rawEmpId) Then Return
        Dim empId = rawEmpId.Trim().ToLower()

        Dim allTasks = LoadTasksFromFile()
        If allTasks Is Nothing Then allTasks = New List(Of TaskItem)()

        Dim tasks = allTasks.Where(Function(x) x IsNot Nothing AndAlso Not String.IsNullOrEmpty(x.EmployeeId) AndAlso x.EmployeeId.Trim().ToLower() = empId).ToList()

        lblStatTotal.Text = tasks.Count.ToString()
        lblStatProgress.Text = tasks.Where(Function(x) Not String.IsNullOrEmpty(x.Status) AndAlso x.Status = "In Progress").Count().ToString()
        lblStatCompleted.Text = tasks.Where(Function(x) Not String.IsNullOrEmpty(x.Status) AndAlso (x.Status = "Completed" Or x.Status = "Done")).Count().ToString()
        lblStatOverdue.Text = tasks.Where(Function(x)
                                             Dim d As DateTime
                                             Return DateTime.TryParse(x.Deadline, d) AndAlso d.Date < Date.Today AndAlso Not String.IsNullOrEmpty(x.Status) AndAlso x.Status <> "Completed" AndAlso x.Status <> "Done"
                                         End Function).Count().ToString()
    End Sub

    Private Sub BindTasks()
        Dim rawEmpId = GetCurrentEmployeeID()
        If String.IsNullOrEmpty(rawEmpId) Then
            phEmpty.Visible = True
            Return
        End If
        Dim empId = rawEmpId.Trim().ToLower()

        Dim allTasks = LoadTasksFromFile()
        If allTasks Is Nothing Then allTasks = New List(Of TaskItem)()

        Dim tasks = allTasks.Where(Function(x) x IsNot Nothing AndAlso Not String.IsNullOrEmpty(x.EmployeeId) AndAlso x.EmployeeId.Trim().ToLower() = empId).ToList()
        Dim filtered = tasks.AsEnumerable()

        ' Title Search
        If Not String.IsNullOrEmpty(txtTaskSearch.Text) Then
            Dim query = txtTaskSearch.Text.ToLower()
            filtered = filtered.Where(Function(x) Not String.IsNullOrEmpty(x.TaskTitle) AndAlso x.TaskTitle.ToLower().Contains(query))
        End If

        ' Priority Filter
        If ddlFilterPriority.SelectedIndex > 0 Then
            Dim p = ddlFilterPriority.SelectedValue
            filtered = filtered.Where(Function(x) x.Priority = p)
        End If

        ' Date Filters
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

        Dim finalTasks = filtered.OrderByDescending(Function(x) x.Priority = "High").ThenBy(Function(x) x.Deadline).ToList()

        ' Priority Repeater (All Active Tasks)
        rptPriorityTasks.DataSource = finalTasks.Where(Function(x) x IsNot Nothing AndAlso x.Status <> "Completed" AndAlso x.Status <> "Done").ToList()
        rptPriorityTasks.DataBind()

        ' Completed Tasks Repeater (The Archive)
        rptAllTasks.DataSource = finalTasks.Where(Function(x) x IsNot Nothing AndAlso (x.Status = "Completed" Or x.Status = "Done")).ToList()
        rptAllTasks.DataBind()

        litTaskCount.Text = finalTasks.Count.ToString()
        phEmpty.Visible = (finalTasks.Count = 0)

        If IsPostBack Then BindStats()
    End Sub

    Protected Sub FilterChanged(sender As Object, e As EventArgs)
        BindTasks()
        upMain.Update()
    End Sub

    Protected Sub rptTasks_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptAllTasks.ItemCommand, rptPriorityTasks.ItemCommand
        If e.CommandArgument Is Nothing Then Return
        Dim taskId = e.CommandArgument.ToString()
        Dim tasks = LoadTasksFromFile()
        Dim task = tasks.FirstOrDefault(Function(x) x.TaskId = taskId)

        If task IsNot Nothing Then
            If e.CommandName = "Update" Then
                litEditID.Text = task.TaskId
                litEditTitle.Text = task.TaskTitle

                Dim cleanDesc = If(task.Instructions, "")
                ' Remove the full log entry if present
                cleanDesc = System.Text.RegularExpressions.Regex.Replace(cleanDesc, "\[TRANSFER COMPLETED BY ADMIN\]:.*?(\r?\n|$)", "").Trim()
                ' Also remove orphaned timestamps (like : 21 Apr 2026 14:04) that might be left behind
                cleanDesc = System.Text.RegularExpressions.Regex.Replace(cleanDesc, "\s*:\s*\d{1,2}\s+[A-Za-z]{3}\s+\d{4}\s+\d{2}:\d{2}", "").Trim()
                litEditDesc.Text = cleanDesc

                ' Bind Log History
                If task.ProgressHistory IsNot Nothing Then
                    gvLogHistory.DataSource = task.ProgressHistory.OrderByDescending(Function(x) x.LogDate).ToList()
                Else
                    gvLogHistory.DataSource = New List(Of ProgressLog)()
                End If
                gvLogHistory.DataBind()

                If ddlEditStatus.Items.FindByText(task.Status) IsNot Nothing Then
                    ddlEditStatus.SelectedValue = task.Status
                End If
                upUpdate.Update()
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowEdit", "showUpdateTaskModal();", True)
            ElseIf e.CommandName = "View" Then
                If task IsNot Nothing Then
                    If litViewTitle IsNot Nothing Then litViewTitle.Text = If(task.TaskTitle, "")
                    If litViewPriority IsNot Nothing Then litViewPriority.Text = If(task.Priority, "")
                    If litViewStatus IsNot Nothing Then litViewStatus.Text = If(task.Status, "")

                    Dim cleanDesc = If(task.Instructions, "")
                    ' Remove the full log entry if present
                    cleanDesc = System.Text.RegularExpressions.Regex.Replace(cleanDesc, "\[TRANSFER COMPLETED BY ADMIN\]:.*?(\r?\n|$)", "").Trim()
                    ' Also remove orphaned timestamps (like : 21 Apr 2026 14:04)
                    cleanDesc = System.Text.RegularExpressions.Regex.Replace(cleanDesc, "\s*:\s*\d{1,2}\s+[A-Za-z]{3}\s+\d{4}\s+\d{2}:\d{2}", "").Trim()
                    If litViewDesc IsNot Nothing Then litViewDesc.Text = cleanDesc

                    If litViewStartedAt IsNot Nothing Then
                        Dim dStarted As DateTime
                        litViewStartedAt.Text = If(DateTime.TryParse(task.StartedAt, dStarted), dStarted.ToString("dd MMM yyyy hh:mm tt"), "Not Started")
                    End If
                    If litViewCompleted IsNot Nothing Then
                        Dim dComp As DateTime
                        litViewCompleted.Text = If(DateTime.TryParse(task.CompletedAt, dComp), dComp.ToString("dd MMM yyyy hh:mm tt"), "In Progress")
                    End If
                    If upView IsNot Nothing Then upView.Update()
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowView", "showViewTaskModal();", True)
                End If
            ElseIf e.CommandName = "Upload" Then
                litUploadTaskID.Text = task.TaskId
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowUpload", "showUploadModal();", True)
            ElseIf e.CommandName = "Submit" Then
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "SubmitAlert", "alert('Submit work for " & task.TaskId & "');", True)
            ElseIf e.CommandName = "Start" Then
                task.Status = "In Progress"
                task.StartedAt = TimeHelper.GetISTNow().ToString("yyyy-MM-dd HH:mm:ss")
                SaveAllTasks(tasks)
                BindTasks()
                BindStats()
                upMain.Update()
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "StartSuccess", "alert('Task Started! Your manager will now see that you have started this task.');", True)
            ElseIf e.CommandName = "Transfer" Then
                litTransferTaskId.Text = task.TaskId
                litTransferTitle.Text = task.TaskTitle
                rblTransferType.SelectedValue = "Staff"
                ddlTransferDept.SelectedIndex = 0
                txtTransferReason.Text = ""
                BindTargetStaff("", "Staff")
                upTransfer.Update()
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowTransfer", "showTransferModal();", True)
            End If
        End If
    End Sub

    Protected Sub btnUploadFile_Click(sender As Object, e As EventArgs)
        Try
            If fuTaskFile.HasFile Then
                Dim taskId = litUploadTaskID.Text
                Dim saveDir = Server.MapPath("~/Uploads/Tasks/" & taskId & "/")
                If Not System.IO.Directory.Exists(saveDir) Then
                    System.IO.Directory.CreateDirectory(saveDir)
                End If
                Dim savePath = saveDir & System.IO.Path.GetFileName(fuTaskFile.FileName)
                fuTaskFile.SaveAs(savePath)

                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "UploadSuccess", "alert('File uploaded successfully!'); hideUploadModal();", True)
            Else
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "UploadWarn", "alert('Please select a file first.');", True)
            End If
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "UploadError", "alert('Error: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub

    Protected Sub btnUpdateCommit_Click(sender As Object, e As EventArgs)
        Try
            Dim taskId = litEditID.Text
            Dim tasks = LoadTasksFromFile()
            Dim task = tasks.FirstOrDefault(Function(x) x.TaskId = taskId)

            If task IsNot Nothing Then
                task.Status = ddlEditStatus.SelectedValue
                If task.Status = "Completed" Or task.Status = "Done" Then
                    task.CompletedAt = TimeHelper.GetISTNow().ToString("yyyy-MM-dd HH:mm:ss")
                End If
                SaveAllTasks(tasks)

                BindTasks()
                BindStats()

                upMain.Update()
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "UpdateSuccess", "alert('Progress updated successfully!'); hideUpdateTaskModal();", True)
            End If
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "UpdateError", "alert('Error: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub

    ' UI Helper Functions
    Public Function GetPriorityBadgeClass(priority As Object) As String
        If priority Is Nothing Then Return "badge-status status-pill-indigo"
        Select Case priority.ToString().ToLower()
            Case "high" : Return "badge-status status-pill-rose"
            Case "medium" : Return "badge-status status-pill-amber"
            Case "low" : Return "badge-status status-pill-emerald"
            Case Else : Return "badge-status status-pill-indigo"
        End Select
    End Function

    Public Function GetStatusBadgeClass(status As Object) As String
        If status Is Nothing Then Return "badge-status status-pill-indigo"
        If status Is Nothing Then Return "badge-status status-pill-indigo"
        Dim s = status.ToString().ToLower().Replace(" ", "")
        Select Case s
            Case "completed", "done" : Return "badge-status status-pill-emerald"
            Case "inprogress" : Return "badge-status status-pill-amber"
            Case "onhold" : Return "badge-status status-pill-rose"
            Case Else : Return "badge-status status-pill-indigo"
        End Select
    End Function

    Public Function GetProgressStyle(status As Object) As String
        If status Is Nothing Then Return "width: 0%;"
        Dim s = status.ToString().ToLower().Replace(" ", "")
        Select Case s
            Case "completed", "done" : Return "width: 100%; background: #10b981;"
            Case "inprogress" : Return "width: 45%; background: #f59e0b;"
            Case "onhold" : Return "width: 20%; background: #f43f5e;"
            Case Else : Return "width: 5%; background: #6366f1;"
        End Select
    End Function

    Public Function GetStatusColorExpression(status As Object) As String
        If status Is Nothing Then Return "color: #64748b;"
        Dim s = status.ToString().ToLower().Replace(" ", "")
        Select Case s
            Case "completed", "done" : Return "color: #10b981;"
            Case "inprogress" : Return "color: #f59e0b;"
            Case "onhold" : Return "color: #f43f5e;"
            Case Else : Return "color: #6366f1;"
        End Select
    End Function

    Public Function GetDueDateStyleExpression(deadlineObj As Object, status As Object) As String
        If deadlineObj Is Nothing OrElse IsDBNull(deadlineObj) Then Return "color: #1e293b;"
        If status Is Nothing Then status = ""
        Dim deadline As DateTime
        If DateTime.TryParse(deadlineObj.ToString(), deadline) Then
            Dim s = status.ToString().ToLower()
            If deadline.Date < Date.Today AndAlso (s <> "completed" AndAlso s <> "done") Then
                Return "color: #f43f5e; font-weight: 800;"
            End If
        End If
        Return "color: #1e293b;"
    End Function

    ' Data Helpers
    Private Function LoadTasksFromFile() As List(Of TaskItem)
        Dim path = Server.MapPath("~/App_Data/TaskData.json")
        If Not System.IO.File.Exists(path) Then Return New List(Of TaskItem)()
        Dim json = System.IO.File.ReadAllText(path)
        If String.IsNullOrEmpty(json) Then Return New List(Of TaskItem)()
        Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
        Dim list = serializer.Deserialize(Of List(Of TaskItem))(json)
        Return If(list, New List(Of TaskItem)())
    End Function

    Private Sub SaveAllTasks(tasks As List(Of TaskItem))
        Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
        Dim json = serializer.Serialize(tasks)
        System.IO.File.WriteAllText(Server.MapPath("~/App_Data/TaskData.json"), json)
    End Sub

    Protected Sub TransferTypeChanged(sender As Object, e As EventArgs)
        BindTargetStaff(ddlTransferDept.SelectedValue, rblTransferType.SelectedValue)
        upTransfer.Update()
    End Sub

    Protected Sub DeptChanged(sender As Object, e As EventArgs)
        BindTargetStaff(ddlTransferDept.SelectedValue, rblTransferType.SelectedValue)
        upTransfer.Update()
    End Sub

    Private Sub BindDepartments()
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
                ' Logic for finding Admins - check for Rights or specific known IDs
                sql = "SELECT DISTINCT FullName, EmploymentID FROM Employees WHERE (Rights LIKE '%Admin%' OR Rights LIKE '%HRFDYL%' OR CreateID IN ('hrfdyl', 'admin')) AND IsActive = 1"
            Else
                ' Logic for finding Staff in Dept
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

    Protected Sub btnConfirmTransfer_Click(sender As Object, e As EventArgs)
        Try
            Dim taskId = litTransferTaskId.Text
            Dim targetId = ddlTransferStaff.SelectedValue
            Dim reason = txtTransferReason.Text

            If String.IsNullOrEmpty(targetId) Then
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "Err", "alert('Please select a recipient.');", True)
                Return
            End If

            Dim tasks = LoadTasksFromFile()
            Dim task = tasks.FirstOrDefault(Function(x) x.TaskId = taskId)

            If task IsNot Nothing Then
                ' Fetch Target Employee Info to store in request
                Dim db As New SqlCn()
                db.connect()
                Dim dt = db.GETDATA($"SELECT FullName, Department, Designation FROM Employees WHERE EmploymentID = '{targetId}'")

                If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                    ' Store as Pending Request
                    task.IsTransferPending = True
                    task.RequestedToId = targetId
                    task.RequestedToName = dt.Rows(0)("FullName").ToString()
                    task.RequestedDept = dt.Rows(0)("Department").ToString()
                    task.RequestedDesignation = dt.Rows(0)("Designation").ToString()
                    task.TransferReason = reason

                    SaveAllTasks(tasks)
                    BindTasks()
                    BindStats()
                    upMain.Update()
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "Succ", "alert('Transfer request submitted successfully. It will be reviewed by administration.'); hideTransferModal();", True)
                End If
            End If
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "Err", "alert('Transfer request failed: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub

    ' Progress Log Handlers
    Protected Sub btnAddLog_Click(sender As Object, e As EventArgs)
        hfLogId.Value = ""
        txtLogDateTime.Text = TimeHelper.GetISTNow().ToString("dd MMM yyyy hh:mm tt")
        txtLogProgressValue.Text = ""
        txtLogDescription.Text = ""
        upLog.Update()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowLog", "showLogModal();", True)
    End Sub

    Protected Sub btnSaveLog_Click(sender As Object, e As EventArgs)
        Try
            Dim taskId = litEditID.Text
            Dim tasks = LoadTasksFromFile()
            Dim task = tasks.FirstOrDefault(Function(x) x.TaskId = taskId)

            If task IsNot Nothing Then
                If task.ProgressHistory Is Nothing Then task.ProgressHistory = New List(Of ProgressLog)()

                Dim logId = hfLogId.Value
                Dim rawInput As String = txtLogProgressValue.Text
                ' Failover to Request.Form if Text is empty (sometimes happens with nested/dynamic panels)
                If String.IsNullOrEmpty(rawInput) Then rawInput = Request.Form(txtLogProgressValue.UniqueID)
                
                Dim progressInput = If(rawInput, "").Replace("%", "").Trim()
                Dim progressValue As Integer = 0
                Integer.TryParse(progressInput, progressValue)

                Dim log As ProgressLog
                Dim isNewRecord As Boolean = False
                If String.IsNullOrEmpty(logId) Then
                    ' New Log
                    log = New ProgressLog()
                    log.LogId = Guid.NewGuid().ToString()
                    log.LogDate = TimeHelper.GetISTNow()
                    isNewRecord = True
                Else
                    ' Edit Log
                    log = task.ProgressHistory.FirstOrDefault(Function(x) x.LogId = logId)
                End If

                If log IsNot Nothing Then
                    log.ProgressPercentage = progressValue
                    log.Remarks = txtLogDescription.Text
                    Dim creatorName As String = "Staff"
                    If Session("UserName") IsNot Nothing AndAlso Not String.IsNullOrEmpty(Session("UserName").ToString()) Then
                        creatorName = Session("UserName").ToString()
                    End If
                    log.CreatedBy = creatorName

                    ' File Upload Handling
                    If fuLogFile.HasFile Then
                        Try
                            Dim cleanTaskId = task.TaskId.Replace("/", "_").Replace("\", "_")
                            Dim folderPath = Server.MapPath($"~/Uploads/TaskLogs/{cleanTaskId}/")
                            If Not System.IO.Directory.Exists(folderPath) Then
                                System.IO.Directory.CreateDirectory(folderPath)
                            End If

                            Dim fileName = Guid.NewGuid().ToString("N") & System.IO.Path.GetExtension(fuLogFile.FileName)
                            Dim fullPath = folderPath & fileName
                            fuLogFile.SaveAs(fullPath)
                            log.AttachmentPath = $"/Uploads/TaskLogs/{cleanTaskId}/{fileName}"
                        Catch ex As Exception
                            ' Log error but don't stop the progress save
                        End Try
                    End If

                    If isNewRecord Then task.ProgressHistory.Add(log)
                End If

                SaveAllTasks(tasks)
                
                ' Refresh History Grid
                gvLogHistory.DataSource = task.ProgressHistory.OrderByDescending(Function(x) x.LogDate).ToList()
                gvLogHistory.DataBind()
                
                upUpdate.Update()
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "SuccLog", "hideLogModal();", True)
            End If
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ErrLog", "alert('Failed to save progress: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub

    Protected Sub gvLogHistory_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles gvLogHistory.RowCommand
        If e.CommandName = "EditLog" Then
            Dim logId = e.CommandArgument.ToString()
            Dim taskId = litEditID.Text
            Dim tasks = LoadTasksFromFile()
            Dim task = tasks.FirstOrDefault(Function(x) x.TaskId = taskId)

            If task IsNot Nothing AndAlso task.ProgressHistory IsNot Nothing Then
                Dim log = task.ProgressHistory.FirstOrDefault(Function(x) x.LogId = logId)
                If log IsNot Nothing Then
                    hfLogId.Value = log.LogId
                    txtLogDateTime.Text = log.LogDate.ToString("dd MMM yyyy hh:mm tt")
                    txtLogProgressValue.Text = log.ProgressPercentage.ToString()
                    txtLogDescription.Text = log.Remarks
                    upLog.Update()
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowEditLog", "showLogModal();", True)
                End If
            End If
        End If
    End Sub

End Class
