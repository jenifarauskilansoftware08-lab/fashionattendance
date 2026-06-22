Imports MySql.Data.MySqlClient

Partial Public Class Department
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not IsPostBack Then
            CreateAndBindDepartments()
            SetNextSNo()
            BindDesignationDropdowns()
        End If
    End Sub

    Private Sub SetNextSNo()
        Dim db As New SqlCn()
        Try
            db.connect()
            Dim query As String = "SELECT COUNT(*) FROM DepartmentInfo"
            Dim count As Integer = Convert.ToInt32(db.GETDATA(query).Rows(0)(0))
            txtSno.Text = (count + 1).ToString()
        Catch ex As Exception
            txtSno.Text = "1"
        End Try
    End Sub

    Private Sub CreateAndBindDepartments()
        Dim db As New SqlCn()
        Try
            db.connect()
            ' Ensure table exists
            Dim createQuery As String = "CREATE TABLE IF NOT EXISTS DepartmentInfo (Id INT AUTO_INCREMENT PRIMARY KEY, DepartmentName VARCHAR(255), Designation VARCHAR(255), PrimaryReport VARCHAR(255), SecondaryReport VARCHAR(255))"
            db.idu(createQuery)

            ' Select and bind data
            Dim selectQuery As String = "SELECT d.Id, d.DepartmentName, d.Designation, d.PrimaryReport, d.SecondaryReport, " &
                                         "(SELECT COUNT(*) FROM Employees e WHERE e.Department = d.DepartmentName AND e.Designation = d.Designation AND e.IsActive = 1) AS TotalCount " &
                                         "FROM DepartmentInfo d ORDER BY d.Id ASC"
            Dim dt As Data.DataTable = db.GETDATA(selectQuery)
            
            rptDepartments.DataSource = dt
            rptDepartments.DataBind()

            ' Re-bind dropdowns as well since list might have changed
            BindDesignationDropdowns()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "err", $"alert('Error loading departments: {ex.Message.Replace("'", "\'")}');", True)
        End Try
    End Sub

    Private Sub BindDesignationDropdowns()
        Dim db As New SqlCn()
        Try
            db.connect()
            ' Fetch distinct designations from DepartmentInfo
            Dim query1 As String = "SELECT DISTINCT Designation FROM DepartmentInfo WHERE Designation IS NOT NULL AND Designation <> ''"
            ' Also fetch distinct designations from Employees table
            Dim query2 As String = "SELECT DISTINCT Designation FROM Employees WHERE Designation IS NOT NULL AND Designation <> '' AND IsActive = 1"
            
            Dim dt1 As Data.DataTable = db.GETDATA(query1)
            Dim dt2 As Data.DataTable = db.GETDATA(query2)

            Dim designList As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)
            
            For Each row As Data.DataRow In dt1.Rows
                designList.Add(row("Designation").ToString().Trim())
            Next
            For Each row As Data.DataRow In dt2.Rows
                designList.Add(row("Designation").ToString().Trim())
            Next

            Dim sortedList = designList.OrderBy(Function(x) x).ToList()

            ddlPrimaryReport.Items.Clear()

            ddlPrimaryReport.Items.Add(New WebControls.ListItem("-- Select Designation --", ""))

            For Each desigText In sortedList
                ddlPrimaryReport.Items.Add(New WebControls.ListItem(desigText, desigText))
            Next
        Catch ex As Exception
            ' Silent fail for dropdowns
        End Try
    End Sub

    Protected Sub btnSaveDepartmentForm_Click(ByVal sender As Object, ByVal e As EventArgs)
        Dim deptName As String = txtDepartment.Text.Trim()
        Dim desig As String = txtDesignation.Text.Trim()
        Dim primaryRep As String = ddlPrimaryReport.SelectedValue
        Dim secRep As String = txtSecondaryReport.Text.Trim()
        
        ' Need to get the Value from hfEditDeptId which is inside Department.aspx
        Dim hfEditDeptId As HiddenField = CType(Me.FindControl("hfEditDeptId"), HiddenField)
        If hfEditDeptId Is Nothing Then
            hfEditDeptId = TryCast(rptDepartments.Parent.FindControl("hfEditDeptId"), HiddenField)
        End If
        ' Trying to get the hidden field directly since it's in the form container
        Dim editId As String = ""
        If hfEditDeptId IsNot Nothing Then
            editId = hfEditDeptId.Value
        Else
            ' Fallback lookup
            Dim hf As HiddenField = TryCast(FindControlRecursive(Me, "hfEditDeptId"), HiddenField)
            If hf IsNot Nothing Then editId = hf.Value
        End If

        If String.IsNullOrEmpty(deptName) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "alert", "alert('Please enter a department name.'); showForm();", True)
            Return
        End If

        Dim db As New SqlCn()
        Try
            db.connect()
            Dim query As String = ""
            If Not String.IsNullOrEmpty(editId) Then
                ' Fetch old details to cascade update to Employees table
                Dim oldDt As Data.DataTable = db.GETDATA($"SELECT DepartmentName, Designation FROM DepartmentInfo WHERE Id={editId}")
                Dim oldDept As String = ""
                Dim oldDesig As String = ""
                If oldDt.Rows.Count > 0 Then
                    oldDept = oldDt.Rows(0)("DepartmentName").ToString()
                    oldDesig = oldDt.Rows(0)("Designation").ToString()
                End If

                ' Update existing in DepartmentInfo
                query = $"UPDATE DepartmentInfo SET DepartmentName='{deptName.Replace("'", "''")}', Designation='{desig.Replace("'", "''")}', PrimaryReport='{primaryRep.Replace("'", "''")}', SecondaryReport='{secRep.Replace("'", "''")}' WHERE Id={editId}"
                db.idu(query)

                ' Cascade update to Employees if there is a change
                If Not String.IsNullOrEmpty(oldDept) AndAlso (oldDept <> deptName OrElse oldDesig <> desig) Then
                    Dim updateEmpQuery As String = $"UPDATE Employees SET Department='{deptName.Replace("'", "''")}', Designation='{desig.Replace("'", "''")}' WHERE Department='{oldDept.Replace("'", "''")}' AND Designation='{oldDesig.Replace("'", "''")}'"
                    db.idu(updateEmpQuery)
                End If

                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "success", "alert('Department updated successfully. Employee records have also been synced!');", True)
            Else
                ' Insert new
                query = $"INSERT INTO DepartmentInfo (DepartmentName, Designation, PrimaryReport, SecondaryReport) VALUES ('{deptName.Replace("'", "''")}', '{desig.Replace("'", "''")}', '{primaryRep.Replace("'", "''")}', '{secRep.Replace("'", "''")}')"
                db.idu(query)
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "success", "alert('Department saved successfully.');", True)
            End If
            
            ' Clear form
            txtDepartment.Text = ""
            txtDesignation.Text = ""
            ddlPrimaryReport.SelectedIndex = 0
            txtSecondaryReport.Text = ""
            Dim hfv As HiddenField = TryCast(FindControlRecursive(Me, "hfEditDeptId"), HiddenField)
            If hfv IsNot Nothing Then hfv.Value = ""

            CreateAndBindDepartments()
            SetNextSNo()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "err", $"alert('Error saving department: {ex.Message.Replace("'", "\'")}'); showForm();", True)
        End Try
    End Sub

    Protected Sub rptDepartments_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        If e.CommandName = "EditDept" Then
            Dim deptId As String = e.CommandArgument.ToString()
            Dim db As New SqlCn()
            Try
                db.connect()
                Dim dt As Data.DataTable = db.GETDATA($"SELECT * FROM DepartmentInfo WHERE Id = {deptId}")
                If dt.Rows.Count > 0 Then
                    Dim row As Data.DataRow = dt.Rows(0)
                    txtSno.Text = row("Id").ToString()
                    txtDepartment.Text = row("DepartmentName").ToString()
                    txtDesignation.Text = row("Designation").ToString()
                    
                    ' Try to set dropdown value safely
                    Dim primaryRep As String = row("PrimaryReport").ToString()
                    If Not String.IsNullOrEmpty(primaryRep) AndAlso ddlPrimaryReport.Items.FindByValue(primaryRep) IsNot Nothing Then
                        ddlPrimaryReport.SelectedValue = primaryRep
                    Else
                        ddlPrimaryReport.SelectedIndex = 0
                    End If
                    
                    txtSecondaryReport.Text = row("SecondaryReport").ToString()

                    Dim hfv As HiddenField = TryCast(FindControlRecursive(Me, "hfEditDeptId"), HiddenField)
                    If hfv IsNot Nothing Then hfv.Value = deptId
                    
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "showForm", "showForm();", True)
                End If
            Catch ex As Exception
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "err", $"alert('Error retrieving department details: {ex.Message.Replace("'", "\'")}');", True)
            End Try
        ElseIf e.CommandName = "DeleteDept" Then
            Dim deptId As String = e.CommandArgument.ToString()
            Dim db As New SqlCn()
            Try
                db.connect()
                db.idu($"DELETE FROM DepartmentInfo WHERE Id = {deptId}")
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "success", "alert('Department deleted successfully.');", True)
                CreateAndBindDepartments()
                SetNextSNo()
                
                ' Clear form if deleting the currently edited item
                Dim hfv As HiddenField = TryCast(FindControlRecursive(Me, "hfEditDeptId"), HiddenField)
                If hfv IsNot Nothing AndAlso hfv.Value = deptId Then
                    hfv.Value = ""
                    txtDepartment.Text = ""
                    txtDesignation.Text = ""
                    ddlPrimaryReport.SelectedIndex = 0
                    txtSecondaryReport.Text = ""
                End If
            Catch ex As Exception
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "err", $"alert('Error deleting department: {ex.Message.Replace("'", "\'")}');", True)
            End Try
        End If
    End Sub

    Private Function FindControlRecursive(ByVal root As Control, ByVal id As String) As Control
        If root.ID = id Then Return root
        For Each c As Control In root.Controls
            Dim t As Control = FindControlRecursive(c, id)
            If t IsNot Nothing Then Return t
        Next
        Return Nothing
    End Function

    Protected Sub lbtnAddDepartment_Click(sender As Object, e As EventArgs)
        ' Clear hidden field
        Dim hfEditDeptId As HiddenField = CType(FindControlRecursive(Me, "hfEditDeptId"), HiddenField)
        If hfEditDeptId IsNot Nothing Then hfEditDeptId.Value = ""

        ' Clear form fields
        txtDepartment.Text = ""
        txtDesignation.Text = ""
        ddlPrimaryReport.SelectedIndex = 0
        txtSecondaryReport.Text = ""
        
        SetNextSNo()

        ' Show form
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "showForm", "showForm();", True)
    End Sub

    Protected Sub btnAddDesignation_Click(sender As Object, e As EventArgs)
        Dim txtNewDesignation As TextBox = TryCast(FindControlRecursive(Me, "txtNewDesignation"), TextBox)
        If txtNewDesignation IsNot Nothing Then
            Dim newDesig As String = txtNewDesignation.Text.Trim()
            If Not String.IsNullOrEmpty(newDesig) Then
                Dim exists As Boolean = False
                For Each item As WebControls.ListItem In ddlPrimaryReport.Items
                    If item.Value.Equals(newDesig, StringComparison.OrdinalIgnoreCase) Then
                        exists = True
                        Exit For
                    End If
                Next
                If Not exists Then
                    ddlPrimaryReport.Items.Add(New WebControls.ListItem(newDesig, newDesig))
                End If
                ddlPrimaryReport.SelectedValue = newDesig
                txtNewDesignation.Text = ""
            End If
        End If
        ' Keep the form opened
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "showForm", "showForm();", True)
    End Sub

End Class
