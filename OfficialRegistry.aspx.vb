Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Data

Partial Public Class OfficialRegistry
    Inherits System.Web.UI.Page

    ' State management via HiddenFields (hfEditingAssetType, hfEditingAssetId, hfActiveHwType)
    ' Private Shared variables removed to prevent multi-user session conflicts.

    Dim db As New SqlCn()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            ' Set initial UI state
            UpdateTabUI(TabMobile, "mobile")

            ' Bind initial data for all repeaters
            BindAllRegistries()
            PopulateEmployeeDropdown()
            PopulateFilterDropdowns()
        End If
    End Sub

    ' Helper function to generate CSS class for roles
    Public Function GetRoleCssClass(role As Object) As String
        If role Is Nothing OrElse IsDBNull(role) Then Return ""
        Dim roleStr = role.ToString().ToUpper()
        Select Case roleStr
            Case "UI/UX DESIGNER"
                Return "role-designer"
            Case "PROJECT MANAGER"
                Return "role-pm"
            Case "BACKEND DEVELOPER"
                Return "role-dev"
            Case "FRONTEND DEVELOPER"
                Return "role-frontend"
            Case "HRFDYL"
                Return "role-admin"
            Case "SYSTEM ADMINISTRATOR"
                Return "role-admin role-system-administrator"
            Case Else
                Return ""
        End Select
    End Function

    ' Helper function to generate CSS class for status
    Public Function GetStatusCssClass(status As String) As String
        Select Case status.ToUpper()
            Case "AVAILABLE"
                Return "status-available"
            Case "ASSIGNED"
                Return "status-assigned"
            Case Else
                Return ""
        End Select
    End Function

    ' --- UI Update Methods ---
    Private Sub UpdateTabUI(clickedTab As LinkButton, tabType As String)
        ' Reset all tab classes
        TabMobile.CssClass = "tab-item"
        TabSystems.CssClass = "tab-item"
        TabInventory.CssClass = "tab-item"

        ' Set active tab class
        clickedTab.CssClass = "tab-item active"

        ' Update header and search input
        Select Case tabType
            Case "mobile"
                PageTitle.Text = "Official Mobile Registry"
                PageSubtitle.Text = "Manage Ownership, Transfers & Hardware History"
                BtnAssignText.Text = "Assign Number"
                SearchInput.Attributes("placeholder") = "Search mobile numbers..."
                MobileRegistryPanel.Visible = True
                SystemRegistryPanel.Visible = False
                InventoryRegistryPanel.Visible = False
                BtnAssignSystem.Visible = False
                BtnBulkAssign.Visible = False
            Case "systems"
                PageTitle.Text = "Official Systems Registry"
                PageSubtitle.Text = "Manage Laptops, Desktops & System Assignments"
                BtnAssignText.Text = "CREATE INVENTORY"
                SearchInput.Attributes("placeholder") = "Search systems..."
                MobileRegistryPanel.Visible = False
                SystemRegistryPanel.Visible = True
                InventoryRegistryPanel.Visible = False
                BtnAssignSystem.Visible = True
            Case "inventory"
                PageTitle.Text = "Storage Inventory Registry"
                PageSubtitle.Text = "Manage Available Assets & Inventory"
                BtnAssignText.Text = "Add Asset"
                SearchInput.Attributes("placeholder") = "Search inventory..."
                MobileRegistryPanel.Visible = False
                SystemRegistryPanel.Visible = False
                InventoryRegistryPanel.Visible = True
                BtnAssignSystem.Visible = False
                BtnBulkAssign.Visible = False
        End Select

        ' Re-bind data for active tab (with potential search filter)
        BindAllRegistries()
    End Sub

    Protected Sub BindAllRegistries(Optional searchTerm As String = "")
        ' Ensure necessary columns exist in SystemRegistry
        Try
            db.idu("ALTER TABLE SystemRegistry ADD Status VARCHAR(20) DEFAULT 'Active'")
        Catch ex As Exception
        End Try
        Try
            db.idu("ALTER TABLE SystemRegistry ADD ReturnDate DATE")
        Catch ex As Exception
        End Try
        Try
            db.idu("ALTER TABLE SystemRegistry ADD ReturnReason TEXT")
        Catch ex As Exception
        End Try
        Try
            db.idu("ALTER TABLE SystemRegistry ADD SerialNumber VARCHAR(100)")
        Catch ex As Exception
        End Try

        ' Robust AutoId addition for SystemRegistry
        Try
            Dim dtCheckSys = db.GETDATA("SHOW COLUMNS FROM SystemRegistry LIKE 'AutoId'")
            If dtCheckSys.Rows.Count = 0 Then
                Try
                    ' Try full primary key addition first
                    db.idu("ALTER TABLE SystemRegistry ADD AutoId INT NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST")
                Catch ex As Exception
                    Try
                        ' Fallback 1: Add as simple column first
                        db.idu("ALTER TABLE SystemRegistry ADD AutoId INT DEFAULT 0")
                        ' Fallback 2: Try to make it auto-increment if possible
                        db.idu("ALTER TABLE SystemRegistry ADD UNIQUE (AutoId)")
                        db.idu("ALTER TABLE SystemRegistry MODIFY AutoId INT NOT NULL AUTO_INCREMENT")
                    Catch ex2 As Exception
                    End Try
                End Try
            Else
                ' Check if AutoId is actually auto_increment
                Dim isAutoInc As Boolean = dtCheckSys.Rows(0)("Extra").ToString().IndexOf("auto_increment", StringComparison.OrdinalIgnoreCase) >= 0
                If Not isAutoInc Then
                    Try
                        ' The column exists but isn't auto_increment. This means all rows have AutoId=0!
                        ' We must drop and recreate it so every row gets a unique ID.
                        db.idu("ALTER TABLE SystemRegistry DROP COLUMN AutoId")
                        Try
                            db.idu("ALTER TABLE SystemRegistry DROP PRIMARY KEY")
                        Catch
                        End Try
                        db.idu("ALTER TABLE SystemRegistry ADD AutoId INT NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST")
                    Catch ex As Exception
                        Try
                            db.idu("ALTER TABLE SystemRegistry ADD AutoId INT DEFAULT 0")
                            db.idu("ALTER TABLE SystemRegistry ADD UNIQUE (AutoId)")
                            db.idu("ALTER TABLE SystemRegistry MODIFY AutoId INT NOT NULL AUTO_INCREMENT")
                        Catch ex2 As Exception
                        End Try
                    End Try
                End If
            End If
        Catch ex As Exception
        End Try

        ' Robust AutoId addition for MobileRegistry
        Try
            Dim dtCheckMob = db.GETDATA("SHOW COLUMNS FROM MobileRegistry LIKE 'AutoId'")
            If dtCheckMob.Rows.Count = 0 Then
                Try
                    db.idu("ALTER TABLE MobileRegistry ADD AutoId INT NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST")
                Catch ex As Exception
                    Try
                        db.idu("ALTER TABLE MobileRegistry ADD AutoId INT DEFAULT 0")
                        db.idu("ALTER TABLE MobileRegistry ADD UNIQUE (AutoId)")
                        db.idu("ALTER TABLE MobileRegistry MODIFY AutoId INT NOT NULL AUTO_INCREMENT")
                    Catch ex2 As Exception
                    End Try
                End Try
            Else
                Dim isAutoInc As Boolean = dtCheckMob.Rows(0)("Extra").ToString().IndexOf("auto_increment", StringComparison.OrdinalIgnoreCase) >= 0
                If Not isAutoInc Then
                    Try
                        db.idu("ALTER TABLE MobileRegistry DROP COLUMN AutoId")
                        Try
                            db.idu("ALTER TABLE MobileRegistry DROP PRIMARY KEY")
                        Catch
                        End Try
                        db.idu("ALTER TABLE MobileRegistry ADD AutoId INT NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST")
                    Catch ex As Exception
                        Try
                            db.idu("ALTER TABLE MobileRegistry ADD AutoId INT DEFAULT 0")
                            db.idu("ALTER TABLE MobileRegistry ADD UNIQUE (AutoId)")
                            db.idu("ALTER TABLE MobileRegistry MODIFY AutoId INT NOT NULL AUTO_INCREMENT")
                        Catch ex2 As Exception
                        End Try
                    End Try
                End If
            End If

            ' Also add Status column if missing
            db.idu("ALTER TABLE MobileRegistry ADD Status VARCHAR(20) DEFAULT 'Active'")
        Catch ex As Exception
        End Try

        Try
            db.idu("ALTER TABLE InventoryRegistry ADD Brand VARCHAR(100)")
        Catch ex As Exception
        End Try

        Try
            db.idu("ALTER TABLE InventoryRegistry ADD Model VARCHAR(255)")
        Catch ex As Exception
        End Try

        Attendance.InitializeData() ' Ensure fresh data

        Dim filters As New List(Of String)()

        ' Global Search
        If Not String.IsNullOrWhiteSpace(searchTerm) Then
            filters.Add("R.SearchString LIKE '%" & searchTerm.Replace("'", "''") & "%'")
        End If

        ' Designation Filter
        If ddlFilterDesignation.SelectedIndex > 0 Then
            filters.Add("E.Designation = '" & ddlFilterDesignation.SelectedValue.Replace("'", "''") & "'")
        End If

        ' Branch Filter
        If ddlFilterBranch.SelectedIndex > 0 Then
            filters.Add("E.Branch = '" & ddlFilterBranch.SelectedValue.Replace("'", "''") & "'")
        End If

        Dim baseWhere As String = ""
        If filters.Count > 0 Then
            baseWhere = " AND " & String.Join(" AND ", filters)
        End If

        ' Name Filter (Specific to this new search box)
        If Not String.IsNullOrWhiteSpace(txtFilterName.Text) Then
            baseWhere &= " AND E.FullName LIKE '%" & txtFilterName.Text.Replace("'", "''") & "%'"
        End If

        ' Status Filter logic
        Dim statusFilter As String = ""
        If ddlGlobalStatusFilter.SelectedIndex > 0 Then
            statusFilter = " AND COALESCE(R.Status, 'Active') = '" & ddlGlobalStatusFilter.SelectedValue.Replace("'", "''") & "'"
        End If

        ' Bind Mobile
        Dim mobileNumFilter As String = If(Not String.IsNullOrWhiteSpace(txtFilterNumber.Text), " AND (E.OfficialNumber LIKE '%" & txtFilterNumber.Text.Replace("'", "''") & "%' OR R.RecordId LIKE '%" & txtFilterNumber.Text.Replace("'", "''") & "%' OR E.EmploymentID LIKE '%" & txtFilterNumber.Text.Replace("'", "''") & "%')", "")
        Dim dtMobile = db.GETDATA("SELECT COALESCE(R.AutoId, 0) AS AutoId, COALESCE(E.OfficialNumber, R.RecordId, '---') AS Number, E.FullName AS Name, E.EmploymentID AS Id, E.PhotoPath AS RawAvatar, E.Designation, E.Branch, COALESCE(R.HandsetInfo, 'No Details') AS Info, COALESCE(R.Status, 'Active') AS Status, COALESCE(DATE_FORMAT(R.DateIssued, '%d-%m-%Y'), DATE_FORMAT(E.DateOfJoining, '%d-%m-%Y')) AS DateIssued, CONCAT(E.FullName, ' ', E.EmploymentID, ' ', COALESCE(E.OfficialNumber, '')) AS SearchString " &
                                  "FROM Employees E LEFT JOIN MobileRegistry R ON E.EmploymentID = R.EmployeeId WHERE E.IsActive = 1" & baseWhere.Replace("E.", "E.") & mobileNumFilter & statusFilter)
        AddStatusAndAvatar(dtMobile)

        ' Create Assignment History Table
        Try
            db.idu("CREATE TABLE IF NOT EXISTS AssetAssignmentHistory (" &
                   "AssignmentID INT NOT NULL AUTO_INCREMENT PRIMARY KEY, " &
                   "AssetID INT, " &
                   "EmployeeID VARCHAR(50), " &
                   "AssignedDate DATETIME, " &
                   "ReturnedDate DATETIME, " &
                   "Description TEXT, " &
                   "DocumentPath VARCHAR(255), " &
                   "Status VARCHAR(20))")
        Catch ex As Exception
        End Try

        Try
            db.idu("ALTER TABLE SystemRegistry MODIFY AutoId INT AUTO_INCREMENT")
            db.idu("ALTER TABLE SystemRegistry ADD PurchaseDate DATE")
        Catch ex As Exception
        End Try

        ' --- EMERGENCY DATA PATCH FOR DUPLICATE AUTOIDS & SERIAL NUMBERS ---
        Try
            Dim dtCheck = db.GETDATA("SELECT AutoId FROM SystemRegistry GROUP BY AutoId HAVING COUNT(*) > 1")
            Dim dtCheckSN = db.GETDATA("SELECT AutoId FROM SystemRegistry WHERE CAST(SerialNumber AS CHAR) <> CAST(AutoId AS CHAR)")
            If (dtCheck IsNot Nothing AndAlso dtCheck.Rows.Count > 0) OrElse (dtCheckSN IsNot Nothing AndAlso dtCheckSN.Rows.Count > 0) Then
                ' Temporarily bump all IDs high to prevent primary key collision
                Dim dtAll = db.GETDATA("SELECT AutoId FROM SystemRegistry ORDER BY AutoId ASC")
                If dtAll IsNot Nothing Then
                    Dim tempId As Integer = 5000
                    For Each row As DataRow In dtAll.Rows
                        db.idu("UPDATE SystemRegistry SET AutoId = " & tempId & " WHERE AutoId = " & row("AutoId") & " LIMIT 1")
                        tempId += 1
                    Next
                    
                    ' Renumber cleanly from 1 and sync SerialNumber
                    Dim dtTemp = db.GETDATA("SELECT AutoId FROM SystemRegistry ORDER BY AutoId ASC")
                    Dim realId As Integer = 1
                    For Each row As DataRow In dtTemp.Rows
                        db.idu("UPDATE SystemRegistry SET AutoId = " & realId & ", SerialNumber = '" & realId & "' WHERE AutoId = " & row("AutoId") & " LIMIT 1")
                        realId += 1
                    Next
                End If
            End If
        Catch ex As Exception
        End Try
        ' -----------------------------------------------------

        ' Bind Systems
        Dim systemNumFilter As String = If(Not String.IsNullOrWhiteSpace(txtFilterNumber.Text), " AND (R.Model LIKE '%" & txtFilterNumber.Text.Replace("'", "''") & "%' OR R.SerialNumber LIKE '%" & txtFilterNumber.Text.Replace("'", "''") & "%')", "")
        Dim dtSystems = db.GETDATA("SELECT R.AutoId, E.FullName AS Name, E.EmploymentID AS Id, E.PhotoPath AS RawAvatar, E.Designation, E.Branch, COALESCE(R.Brand, '---') AS Brand, COALESCE(R.Model, '---') AS Model, COALESCE(R.SerialNumber, '---') AS SerialNumber, COALESCE(R.HardwareType, 'SYSTEM') AS HwType, COALESCE(R.Addons, '---') AS Addons, COALESCE(R.Status, 'Available') AS Status, COALESCE(DATE_FORMAT(R.PurchaseDate, '%d-%m-%Y'), '') AS PurchaseDate " &
                                   "FROM SystemRegistry R LEFT JOIN Employees E ON R.EmployeeId = E.EmploymentID WHERE 1=1" & systemNumFilter & statusFilter)
        AddStatusAndAvatar(dtSystems)


        ' Update Stats Dashboard Counts
        lblCountMobile.Text = dtMobile.Rows.Count.ToString()
        lblCountSystems.Text = dtSystems.Rows.Count.ToString()

        ' For inventory, get the full count separately if needed or just use current
        Dim dtInv = db.GETDATA("SELECT COUNT(*) FROM InventoryRegistry")
        lblCountInventory.Text = If(dtInv.Rows.Count > 0, dtInv.Rows(0)(0).ToString(), "0")

        ' Stock Available count from InventoryRegistry
        Dim dtAvailable = db.GETDATA("SELECT COUNT(*) FROM InventoryRegistry WHERE Status = 'AVAILABLE'")
        lblCountAvailable.Text = If(dtAvailable.Rows.Count > 0, dtAvailable.Rows(0)(0).ToString(), "0")

        MobileRegistryRepeater.DataSource = dtMobile
        MobileRegistryRepeater.DataBind()

        SystemRegistryRepeater.DataSource = dtSystems
        SystemRegistryRepeater.DataBind()

        ' Bind Inventory
        Dim invNumFilter As String = If(Not String.IsNullOrWhiteSpace(txtFilterNumber.Text), " AND R.AssetNumber LIKE '%" & txtFilterNumber.Text.Replace("'", "''") & "%'", "")
        Dim dtInvBound = db.GETDATA("SELECT R.AssetNumber AS Number, R.Status, R.CurrentUser, COALESCE(E.Designation, '') AS Designation, COALESCE(E.Branch, '') AS Branch, R.HistoryEmployee, R.HistoryAssignedDate, R.HistorySurrenderedDate, R.HistoryStatus, R.SearchString " &
                                     "FROM InventoryRegistry R LEFT JOIN Employees E ON R.CurrentUser = E.FullName WHERE 1=1" & baseWhere & invNumFilter)
        InventoryRegistryRepeater.DataSource = dtInvBound
        InventoryRegistryRepeater.DataBind()
    End Sub

    Private Sub AddStatusAndAvatar(ByRef dt As DataTable)
        If dt Is Nothing Then Return
        If Not dt.Columns.Contains("StatusDotClass") Then dt.Columns.Add("StatusDotClass", GetType(String))
        If Not dt.Columns.Contains("Avatar") Then dt.Columns.Add("Avatar", GetType(String))

        Dim today = DateTime.Today.Date
        Dim attData = Attendance.AttendanceData

        For Each row As DataRow In dt.Rows
            Dim empId = row("Id").ToString()
            ' Status Dot
            Dim isPunch = attData.Any(Function(r) r.EmployeeId = empId AndAlso r.AttendanceDate.Date = today AndAlso (r.Status = "present" Or r.Status = "onduty"))
            row("StatusDotClass") = If(isPunch, "status-dot active", "status-dot")

            ' Avatar Path Formatting
            row("Avatar") = FormatPhotoPath(row("RawAvatar").ToString())
        Next
    End Sub

    Private Function FormatPhotoPath(rawPath As String) As String
        If String.IsNullOrWhiteSpace(rawPath) Then Return ""

        ' If it's an absolute disk path, convert it to a relative web path
        ' Assuming photos are in /Employees/Photos/
        If rawPath.Contains(":") OrElse rawPath.StartsWith("\\") Then
            Dim fileName = System.IO.Path.GetFileName(rawPath)
            Return ResolveUrl("~/EmployeePhotos/" & fileName)
        End If

        ' If it's already a relative path but needs ResolveUrl
        If rawPath.StartsWith("~") Then
            Return ResolveUrl(rawPath)
        End If

        Return rawPath
    End Function

    Private Sub PopulateFilterDropdowns()
        ' Designations
        ddlFilterDesignation.Items.Clear()
        ddlFilterDesignation.Items.Add(New ListItem("All Designations", String.Empty))
        Dim dtDesig = db.GETDATA("SELECT DISTINCT Designation FROM Employees WHERE Designation IS NOT NULL AND Designation <> '' ORDER BY Designation")
        If dtDesig IsNot Nothing Then
            For Each row As DataRow In dtDesig.Rows
                ddlFilterDesignation.Items.Add(New ListItem(row("Designation").ToString(), row("Designation").ToString()))
            Next
        End If

        ' Branches
        ddlFilterBranch.Items.Clear()
        ddlFilterBranch.Items.Add(New ListItem("All Branches", String.Empty))

        ' 1. Fetch from BranchInfo table
        Dim dtBranch = db.GETDATA("SELECT DISTINCT BranchName FROM BranchInfo WHERE BranchName IS NOT NULL AND BranchName <> '' ORDER BY BranchName")
        If dtBranch IsNot Nothing Then
            For Each row As DataRow In dtBranch.Rows
                Dim bName = row("BranchName").ToString()
                If ddlFilterBranch.Items.FindByValue(bName) Is Nothing Then
                    ddlFilterBranch.Items.Add(New ListItem(bName, bName))
                End If
            Next
        End If

        ' 2. Add defaults if not present (including Pune)
        Dim defaultBranches As String() = {"Coimbatore (Head office)", "Chennai", "Hyderabad", "Bengaluru", "Pune"}
        For Each b In defaultBranches
            If ddlFilterBranch.Items.FindByValue(b) Is Nothing Then
                ddlFilterBranch.Items.Add(New ListItem(b, b))
            End If
        Next
    End Sub

    Private Sub PopulateEmployeeDropdown()
        EmployeeSelect.Items.Clear()
        EmployeeSelect.Items.Add(New ListItem("Select Employee...", String.Empty))

        Dim dtEmployees = db.GETDATA("SELECT EmploymentID AS EmpId, FullName AS Name, Designation AS UserRole FROM Employees WHERE IsActive = 1 ORDER BY FullName")
        If dtEmployees IsNot Nothing AndAlso dtEmployees.Rows.Count > 0 Then
            For Each row As DataRow In dtEmployees.Rows
                EmployeeSelect.Items.Add(New ListItem(row("Name").ToString() & " (" & row("EmpId").ToString() & ")", row("EmpId").ToString()))
            Next
        End If

        EditTransferRecipient.Items.Clear()
        EditTransferRecipient.Items.Add(New ListItem("-- Stay with Current Owner --", String.Empty))

        If dtEmployees IsNot Nothing AndAlso dtEmployees.Rows.Count > 0 Then
            For Each row As DataRow In dtEmployees.Rows
                Dim text = row("Name").ToString() & " - " & row("UserRole").ToString()
                EditTransferRecipient.Items.Add(New ListItem(text, row("EmpId").ToString()))
            Next
        End If
    End Sub

    ' --- Event Handlers ---

    Protected Sub Tab_Click(sender As Object, e As EventArgs) Handles TabMobile.Click, TabSystems.Click, TabInventory.Click
        Dim clickedTab As LinkButton = DirectCast(sender, LinkButton)
        UpdateTabUI(clickedTab, clickedTab.CommandArgument)
    End Sub

    Protected Sub SearchInput_TextChanged(sender As Object, e As EventArgs) Handles SearchInput.TextChanged
        BindAllRegistries(SearchInput.Text)
    End Sub

    Protected Sub Filter_Changed(sender As Object, e As EventArgs)
        BindAllRegistries(SearchInput.Text)
    End Sub

    Protected Sub BtnResetFilters_Click(sender As Object, e As EventArgs)
        ddlFilterDesignation.SelectedIndex = 0
        ddlFilterBranch.SelectedIndex = 0
        txtFilterNumber.Text = String.Empty
        txtFilterName.Text = String.Empty
        SearchInput.Text = String.Empty
        BindAllRegistries()
    End Sub

    Protected Sub EmployeeSelect_SelectedIndexChanged(sender As Object, e As EventArgs) Handles EmployeeSelect.SelectedIndexChanged
        Dim selectedEmpId As String = EmployeeSelect.SelectedValue
        If String.IsNullOrEmpty(selectedEmpId) Then Return

        ' Fetch employee details (Official Mobile Number and Join Date)
        Dim query As String = "SELECT OfficialNumber, DATE_FORMAT(DateOfJoining, '%Y-%m-%d') as JoinDate FROM Employees WHERE EmploymentID = '" & selectedEmpId.Replace("'", "''") & "'"
        Dim dtEmp = db.GETDATA(query)

        If dtEmp IsNot Nothing AndAlso dtEmp.Rows.Count > 0 Then
            Dim row = dtEmp.Rows(0)
            MobileNumberInput.Text = If(row("OfficialNumber") Is DBNull.Value, "", row("OfficialNumber").ToString())
            MobileDateInput.Text = If(row("JoinDate") Is DBNull.Value, "", row("JoinDate").ToString())
        End If
    End Sub

    Protected Sub txtEmployeeQuickSearch_TextChanged(sender As Object, e As EventArgs)
        Dim searchName As String = txtEmployeeQuickSearch.Text.Trim()
        If String.IsNullOrEmpty(searchName) Then Return

        ' Find best match in dropdown (using partial match)
        Dim matchedItem = EmployeeSelect.Items.Cast(Of ListItem)().FirstOrDefault(Function(i) i.Text.ToLower().Contains(searchName.ToLower()))

        If matchedItem IsNot Nothing Then
            EmployeeSelect.SelectedValue = matchedItem.Value
            ' Trigger the existing change logic to fetch details
            EmployeeSelect_SelectedIndexChanged(Nothing, Nothing)
            ' Hide the search box after success as requested
            divQuickSearch.Visible = False
            txtEmployeeQuickSearch.Text = ""
        End If
    End Sub

    Protected Sub EditTransferRecipient_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim targetEmpId = EditTransferRecipient.SelectedValue
        If Not String.IsNullOrEmpty(targetEmpId) Then
            ' Fetch and preview new owner information (Target Employee)
            Dim dt = db.GETDATA("SELECT FullName, PhotoPath, Designation, Branch FROM Employees WHERE EmploymentID = '" & targetEmpId.Replace("'", "''") & "'")
            If dt.Rows.Count > 0 Then
                Dim row = dt.Rows(0)
                TargetEmployeeName.Text = row("FullName").ToString()
                TargetEmployeeRole.Text = row("Designation").ToString()
                TargetEmployeeBranch.Text = row("Branch").ToString()

                Dim photoUrl = FormatPhotoPath(row("PhotoPath").ToString())
                If String.IsNullOrEmpty(photoUrl) Then photoUrl = "https://ui-avatars.com/api/?name=" & HttpUtility.UrlEncode(row("FullName").ToString()) & "&background=random"
                TargetEmployeeAvatar.ImageUrl = photoUrl
                TargetEmployeeCard.Visible = True
            End If
        Else
            TargetEmployeeCard.Visible = False
        End If
    End Sub

    Protected Sub BtnAssign_Click(sender As Object, e As EventArgs) Handles BtnAssign.Click
        ClearAssignModalFields()
        AssignModalTitle.Text = "Link Official Record"
        EmployeeSelectContainer.Visible = True

        If MobileRegistryPanel.Visible Then
            ModalTabMobile.CssClass = "modal-tab active"
            ModalTabSystem.CssClass = "modal-tab"
            MobileFields.Visible = True
            SystemFields.Visible = False
            BulkAssignFields.Visible = False
            ReturnFields.Visible = False
            BtnAssignAsset.Text = "Assign Asset"
            EmployeeSectionLabel.Text = "CURRENT EMPLOYEE"
        ElseIf SystemRegistryPanel.Visible Then
            ModalTabMobile.CssClass = "modal-tab"
            ModalTabSystem.CssClass = "modal-tab active"
            MobileFields.Visible = False
            SystemFields.Visible = True
            BulkAssignFields.Visible = False
            ReturnFields.Visible = False
            EmployeeSelectContainer.Visible = False
            
            BtnAssignAsset.Text = "Save Asset"
            AssignModalTitle.Text = "Create Asset Master"
            SystemTypeDropdown.SelectedValue = "System"
            SystemStatusDropdown.SelectedValue = "Active"
            Dim nextId As String = "1"
            Dim dtMaxId = db.GETDATA("SELECT MAX(AutoId) AS NextId FROM SystemRegistry")
            If dtMaxId IsNot Nothing AndAlso dtMaxId.Rows.Count > 0 AndAlso Not IsDBNull(dtMaxId.Rows(0)("NextId")) Then
                nextId = (Convert.ToInt32(dtMaxId.Rows(0)("NextId")) + 1).ToString()
            End If
            SerialNumberInput.Text = nextId
            hfEditingAssetType.Value = "create_asset_master"
        End If

        AssignModal.Visible = True
        hfEditingAssetId.Value = String.Empty
        pnlModalTabs.Visible = False
    End Sub

    Protected Sub BtnBulkAssign_Click(sender As Object, e As EventArgs)
        ' Check if any item is selected
        Dim selectedIds As New List(Of String)
        For Each item As RepeaterItem In SystemRegistryRepeater.Items
            Dim chkSelect As CheckBox = CType(item.FindControl("chkSelect"), CheckBox)
            Dim hfAssetAutoId As HiddenField = CType(item.FindControl("hfAssetAutoId"), HiddenField)
            If chkSelect IsNot Nothing AndAlso chkSelect.Checked AndAlso hfAssetAutoId IsNot Nothing Then
                selectedIds.Add(hfAssetAutoId.Value)
            End If
        Next
        
        If selectedIds.Count = 0 Then
            ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Please select at least one asset to assign.');", True)
            Return
        End If
        
        Dim assetNames As New List(Of String)
        Dim dtNames = db.GETDATA("SELECT Model, SerialNumber FROM SystemRegistry WHERE AutoId IN (" & String.Join(",", selectedIds) & ")")
        If dtNames IsNot Nothing Then
            For Each row As DataRow In dtNames.Rows
                assetNames.Add("<i class='fas fa-laptop' style='margin-right: 8px; color: #6366f1;'></i><strong>" & row("Model").ToString() & "</strong> (SN: " & row("SerialNumber").ToString() & ")")
            Next
        End If
        lblSelectedAssets.Text = "<div style='margin-bottom: 8px; font-weight: 600; color: #1e293b;'>ASSETS TO BE ASSIGNED:</div>" & String.Join("<br/>", assetNames)
        
        ClearAssignModalFields()
        AssignModalTitle.Text = "Bulk Assign Assets"
        EmployeeSelectContainer.Visible = True
        EmployeeSectionLabel.Text = "ASSIGN TO EMPLOYEE"
        
        ModalTabMobile.CssClass = "modal-tab"
        ModalTabSystem.CssClass = "modal-tab active"
        MobileFields.Visible = False
        SystemFields.Visible = False
        BulkAssignFields.Visible = True
        ReturnFields.Visible = False
        
        BtnAssignAsset.Text = "Confirm Assignment"
        hfEditingAssetType.Value = "bulk_assign"
        hfEditingAssetId.Value = String.Join(",", selectedIds)
        
        AssignModal.Visible = True
        pnlModalTabs.Visible = False
    End Sub



    Protected Sub ModalTab_Click(sender As Object, e As EventArgs) Handles ModalTabMobile.Click, ModalTabSystem.Click
        Dim clickedTab As LinkButton = DirectCast(sender, LinkButton)
        ModalTabMobile.CssClass = "modal-tab"
        ModalTabSystem.CssClass = "modal-tab"
        clickedTab.CssClass = "modal-tab active"

        If clickedTab.CommandArgument = "mobile" Then
            MobileFields.Visible = True
            SystemFields.Visible = False
        Else
            MobileFields.Visible = False
            SystemFields.Visible = True
        End If
    End Sub

    Protected Sub ToggleHardwareType_Click(sender As Object, e As EventArgs)
        ' Logic removed as we use dropdown now
    End Sub

    Protected Sub BtnSaveNewType_Click(sender As Object, e As EventArgs)
        Dim newType = txtNewSystemType.Text.Trim()
        If Not String.IsNullOrEmpty(newType) AndAlso SystemTypeDropdown.Items.FindByValue(newType) Is Nothing Then
            SystemTypeDropdown.Items.Add(New ListItem(newType, newType))
            SystemTypeDropdown.SelectedValue = newType
            txtNewSystemType.Text = String.Empty
        End If
        ' Keep modal open and hide the add container via JS if needed, but postback will hide it naturally because display:none is inline
    End Sub

    Protected Sub BtnSaveNewBrand_Click(sender As Object, e As EventArgs)
        Dim newBrand = txtNewBrand.Text.Trim()
        If Not String.IsNullOrEmpty(newBrand) AndAlso SystemBrandDropdown.Items.FindByValue(newBrand) Is Nothing Then
            SystemBrandDropdown.Items.Add(New ListItem(newBrand, newBrand))
            SystemBrandDropdown.SelectedValue = newBrand
            txtNewBrand.Text = String.Empty
        End If
    End Sub

    Protected Sub CloseModal_Click(sender As Object, e As EventArgs) Handles CloseAssignModal.Click, CloseAssignModalTop.Click, BtnCancelDelete.Click, CloseTransferModal.Click, CloseSurrenderModal.Click
        AssignModal.Visible = False
        DeleteModal.Visible = False
        TransferModal.Visible = False
        SurrenderModal.Visible = False
        hfEditingAssetId.Value = String.Empty
        hfEditingAssetType.Value = String.Empty
    End Sub

    Private Sub ClearAssignModalFields()
        MobileNumberInput.Text = String.Empty
        MobileDateInput.Text = String.Empty
        MobileDeviceInput.Text = String.Empty
        SystemBrandDropdown.SelectedIndex = 0
        SystemNumberInput.Text = String.Empty
        SerialNumberInput.Text = String.Empty
        SystemStatusDropdown.SelectedValue = "Active"
        EmployeeSelect.SelectedIndex = 0
        divQuickSearch.Visible = True
        txtEmployeeQuickSearch.Text = String.Empty
        SystemTypeDropdown.SelectedIndex = 0
        hfActiveHwType.Value = "Laptop"
        TargetEmployeeCard.Visible = False

        ' Clear bulk assign fields
        BulkAssignedDateInput.Text = DateTime.Now.ToString("yyyy-MM-ddTHH:mm")
        BulkDescriptionInput.Text = String.Empty

        ' Clear return fields
        ReturnDateInput.Text = DateTime.Now.ToString("yyyy-MM-ddTHH:mm")
        ReturnRemarksInput.Text = String.Empty
    End Sub

    Protected Sub BtnAssignAsset_Click(sender As Object, e As EventArgs) Handles BtnAssignAsset.Click
        If hfEditingAssetType.Value = "create_asset_master" OrElse hfEditingAssetType.Value = "edit_asset_master" Then
            If String.IsNullOrWhiteSpace(SystemTypeDropdown.SelectedValue) OrElse String.IsNullOrWhiteSpace(SystemNumberInput.Text) Then
                ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Asset Type and System Number are required.');", True)
                Return
            End If
            
            Dim typeVal = SystemTypeDropdown.SelectedValue.Replace("'", "''")
            Dim brandVal = SystemBrandDropdown.SelectedValue.Replace("'", "''")
            Dim modelVal = SystemNumberInput.Text.Replace("'", "''")
            Dim snVal = SerialNumberInput.Text.Replace("'", "''")
            Dim purDate = "NULL"
            Dim statusVal = SystemStatusDropdown.SelectedValue.Replace("'", "''")
            
            If hfEditingAssetType.Value = "create_asset_master" Then
                Dim newId As Integer = 1
                Dim dtMax = db.GETDATA("SELECT MAX(AutoId) AS NextId FROM SystemRegistry")
                If dtMax IsNot Nothing AndAlso dtMax.Rows.Count > 0 AndAlso Not IsDBNull(dtMax.Rows(0)("NextId")) Then
                    newId = Convert.ToInt32(dtMax.Rows(0)("NextId")) + 1
                End If
                db.idu("INSERT INTO SystemRegistry (AutoId, HardwareType, Brand, Model, SerialNumber, PurchaseDate, Status) VALUES (" & newId & ", " &
                       "'" & typeVal & "', '" & brandVal & "', '" & modelVal & "', '" & snVal & "', " & purDate & ", '" & statusVal & "')")
            Else
                db.idu("UPDATE SystemRegistry SET HardwareType='" & typeVal & "', Brand='" & brandVal & "', Model='" & modelVal & "', SerialNumber='" & snVal & "', PurchaseDate=" & purDate & ", Status='" & statusVal & "' WHERE AutoId = " & hfEditingAssetId.Value)
            End If
            
        ElseIf hfEditingAssetType.Value = "bulk_assign" Then
            If String.IsNullOrWhiteSpace(EmployeeSelect.SelectedValue) Then
                ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Please select an employee.');", True)
                Return
            End If
            
            Dim empName = EmployeeSelect.SelectedItem.Text.Replace("'", "''")
            Dim empId = EmployeeSelect.SelectedValue.Replace("'", "''")
            Dim dtEmp = db.GETDATA("SELECT FullName, Designation, PhotoPath FROM Employees WHERE EmploymentID = '" & empId & "'")
            Dim empFullName = If(dtEmp.Rows.Count > 0, dtEmp.Rows(0)("FullName").ToString().Replace("'", "''"), empName)
            Dim empRole = If(dtEmp.Rows.Count > 0, dtEmp.Rows(0)("Designation").ToString().Replace("'", "''"), "")
            Dim avatar = If(dtEmp.Rows.Count > 0, dtEmp.Rows(0)("PhotoPath").ToString().Replace("'", "''"), "")
            
            Dim assignDate = If(String.IsNullOrWhiteSpace(BulkAssignedDateInput.Text), DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"), BulkAssignedDateInput.Text.Replace("T", " "))
            Dim desc = BulkDescriptionInput.Text.Replace("'", "''")
            
            Dim assetIds = hfEditingAssetId.Value.Split(","c)
            For Each assetId In assetIds
                If Not String.IsNullOrEmpty(assetId) Then
                    db.idu("UPDATE SystemRegistry SET Status = 'Active', EmployeeId = '" & empId & "', EmployeeName = '" & empFullName & "', AvatarUrl = '" & avatar & "', UserRole = '" & empRole & "', DateIssued = '" & assignDate & "' WHERE AutoId = " & assetId)
                    db.idu("INSERT INTO AssetAssignmentHistory (AssetID, EmployeeID, AssignedDate, Description, Status) VALUES (" & assetId & ", '" & empId & "', '" & assignDate & "', '" & desc & "', 'Assigned')")
                End If
            Next
            
        ElseIf hfEditingAssetType.Value = "return_asset" Then
            If String.IsNullOrWhiteSpace(ReturnRemarksInput.Text) Then
                ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Please enter a reason for returning the asset.');", True)
                Return
            End If
            Dim retDate = If(String.IsNullOrWhiteSpace(ReturnDateInput.Text), DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"), ReturnDateInput.Text.Replace("T", " "))
            Dim remarks = ReturnRemarksInput.Text.Replace("'", "''")
            Dim assetId = hfEditingAssetId.Value
            
            Dim dtAsset = db.GETDATA("SELECT EmployeeId FROM SystemRegistry WHERE AutoId = " & assetId)
            Dim empId = If(dtAsset.Rows.Count > 0, dtAsset.Rows(0)("EmployeeId").ToString(), "")
            
            db.idu("UPDATE SystemRegistry SET Status = 'Active', EmployeeId = NULL, EmployeeName = NULL, AvatarUrl = NULL, UserRole = NULL WHERE AutoId = " & assetId)
            db.idu("UPDATE AssetAssignmentHistory SET ReturnedDate = '" & retDate & "', Status = 'Returned', Description = CONCAT(COALESCE(Description,''), ' | Return: ', '" & remarks & "') WHERE AssetID = " & assetId & " AND ReturnedDate IS NULL")
            db.idu("INSERT INTO AssetAssignmentHistory (AssetID, EmployeeID, ReturnedDate, Description, Status) VALUES (" & assetId & ", '" & empId & "', '" & retDate & "', 'Returned: " & remarks & "', 'Returned')")
        End If

        AssignModal.Visible = False
        BindAllRegistries(SearchInput.Text)
    End Sub

    Protected Sub RegistryRepeater_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        If e.CommandName = "Edit" Then
            Dim id As String = e.CommandArgument.ToString()
            hfEditingAssetId.Value = id
            AssignModal.Visible = True
            If SystemRegistryPanel.Visible Then
                hfEditingAssetType.Value = "edit_asset_master"
                AssignModalTitle.Text = "Edit Asset"
                BtnAssignAsset.Text = "Update Asset"
                EmployeeSelectContainer.Visible = False
                MobileFields.Visible = False
                SystemFields.Visible = True
                BulkAssignFields.Visible = False
                ReturnFields.Visible = False
                pnlModalTabs.Visible = False
                
                Dim dt = db.GETDATA("SELECT * FROM SystemRegistry WHERE AutoId = " & id)
                If dt.Rows.Count > 0 Then
                    Dim row = dt.Rows(0)
                    SystemTypeDropdown.SelectedValue = If(row("HardwareType") IsNot DBNull.Value, row("HardwareType").ToString(), "")
                    SystemBrandDropdown.SelectedValue = If(row("Brand") IsNot DBNull.Value, row("Brand").ToString(), "")
                    SystemNumberInput.Text = If(row("Model") IsNot DBNull.Value, row("Model").ToString(), "")
                    SerialNumberInput.Text = If(row("SerialNumber") IsNot DBNull.Value, row("SerialNumber").ToString(), "")
                    SystemStatusDropdown.SelectedValue = If(row("Status") IsNot DBNull.Value, row("Status").ToString(), "Active")
                End If
            End If
        ElseIf e.CommandName = "Delete" Then
            Dim repeater As Repeater = CType(source, Repeater)
            If repeater.ID = "MobileRegistryRepeater" Then
                hfEditingAssetType.Value = "mobile"
            ElseIf repeater.ID = "SystemRegistryRepeater" Then
                hfEditingAssetType.Value = "system"
            ElseIf repeater.ID = "InventoryRegistryRepeater" Then
                hfEditingAssetType.Value = "inventory"
            End If
            
            hfEditingAssetId.Value = e.CommandArgument.ToString()
            DeleteModal.Visible = True
        ElseIf e.CommandName = "ReturnAsset" Then
            hfEditingAssetId.Value = e.CommandArgument.ToString()
            hfEditingAssetType.Value = "return_asset"
            AssignModalTitle.Text = "Return Asset"
            BtnAssignAsset.Text = "Confirm Return"
            
            EmployeeSelectContainer.Visible = False
            MobileFields.Visible = False
            SystemFields.Visible = False
            BulkAssignFields.Visible = False
            ReturnFields.Visible = True
            pnlModalTabs.Visible = False
            
            ReturnDateInput.Text = DateTime.Now.ToString("yyyy-MM-ddTHH:mm")
            AssignModal.Visible = True
        ElseIf e.CommandName = "TransferAsset" Then
            TransferAssetId.Text = e.CommandArgument.ToString()
            hfEditingAssetId.Value = e.CommandArgument.ToString()
            EditTransferRecipient.SelectedIndex = 0
            TargetEmployeeCard.Visible = False
            TransferModal.Visible = True
        End If
    End Sub

    Private Sub PopulateMobileModal(autoId As String)
        MobileFields.Visible = True
        SystemFields.Visible = False
        ModalTabMobile.CssClass = "modal-tab active"
        ModalTabSystem.CssClass = "modal-tab"

        Dim dt = db.GETDATA("SELECT R.*, E.PhotoPath, E.FullName, E.Designation, E.Branch, E.OfficialNumber, E.DateOfJoining FROM MobileRegistry R INNER JOIN Employees E ON R.EmployeeId = E.EmploymentID WHERE R.AutoId = " & autoId)
        If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
            Dim row = dt.Rows(0)

            ' Prioritize Employee Photo and Format Path correctly
            Dim photoUrlRaw = row("PhotoPath").ToString()
            If String.IsNullOrEmpty(photoUrlRaw) Then photoUrlRaw = If(row("AvatarUrl") Is DBNull.Value, "", row("AvatarUrl").ToString())

            Dim photoUrl = FormatPhotoPath(photoUrlRaw)
            If String.IsNullOrEmpty(photoUrl) Then photoUrl = "https://ui-avatars.com/api/?name=" & HttpUtility.UrlEncode(row("FullName").ToString()) & "&background=random"
            ModalEmployeeAvatar.ImageUrl = photoUrl

            ModalEmployeeName.Text = row("FullName").ToString()
            ModalEmployeeRole.Text = row("Designation").ToString()
            ModalEmployeeBranch.Text = row("Branch").ToString()

            ' Fallback to Employee OfficialNumber if Registry record is empty
            Dim officialNum = If(row("RecordId") Is DBNull.Value, "", row("RecordId").ToString())
            If String.IsNullOrEmpty(officialNum) Then officialNum = row("OfficialNumber").ToString()
            MobileNumberInput.Text = officialNum

            MobileDeviceInput.Text = If(IsDBNull(row("HandsetInfo")), "", row("HandsetInfo").ToString())

            ' Date Handling with Fallback to DateOfJoining
            Dim finalDate As Object = row("DateIssued")
            If IsDBNull(finalDate) OrElse String.IsNullOrEmpty(finalDate.ToString()) Then finalDate = row("DateOfJoining")

            If Not IsDBNull(finalDate) AndAlso Not String.IsNullOrEmpty(finalDate.ToString()) Then
                MobileDateInput.Text = Convert.ToDateTime(finalDate).ToString("yyyy-MM-dd")
            End If
        End If
    End Sub

    Private Sub PopulateSystemModal(autoId As String)
        MobileFields.Visible = False
        SystemFields.Visible = True
        ModalTabMobile.CssClass = "modal-tab"
        ModalTabSystem.CssClass = "modal-tab active"

        Dim dt = db.GETDATA("SELECT R.*, E.PhotoPath, E.FullName, E.Designation, E.Branch, E.DateOfJoining FROM SystemRegistry R LEFT JOIN Employees E ON R.EmployeeId = E.EmploymentID WHERE R.AutoId = " & autoId)
        If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
            Dim row = dt.Rows(0)

            ' Prioritize Employee Photo and Format Path correctly
            Dim photoUrlRaw = row("PhotoPath").ToString()
            If String.IsNullOrEmpty(photoUrlRaw) Then photoUrlRaw = If(row("AvatarUrl") Is DBNull.Value, "", row("AvatarUrl").ToString())

            Dim photoUrl = FormatPhotoPath(photoUrlRaw)
            If String.IsNullOrEmpty(photoUrl) Then photoUrl = "https://ui-avatars.com/api/?name=" & HttpUtility.UrlEncode(row("FullName").ToString()) & "&background=random"
            ModalEmployeeAvatar.ImageUrl = photoUrl

            ModalEmployeeName.Text = row("FullName").ToString()
            ModalEmployeeRole.Text = row("Designation").ToString()
            ModalEmployeeBranch.Text = row("Branch").ToString()

            Dim brandVal = If(IsDBNull(row("Brand")), "", row("Brand").ToString())
            If Not String.IsNullOrEmpty(brandVal) Then
                If SystemBrandDropdown.Items.FindByValue(brandVal) Is Nothing Then SystemBrandDropdown.Items.Add(New ListItem(brandVal, brandVal))
                SystemBrandDropdown.SelectedValue = brandVal
            Else
                SystemBrandDropdown.SelectedIndex = 0
            End If

            SystemNumberInput.Text = If(IsDBNull(row("Model")), "", row("Model").ToString())

            Dim serialVal As String = If(dt.Columns.Contains("SerialNumber") AndAlso Not IsDBNull(row("SerialNumber")), row("SerialNumber").ToString(), "")
            Dim rawModel As String = If(IsDBNull(row("Model")), "", row("Model").ToString())

            SystemNumberInput.TextMode = TextBoxMode.SingleLine
            SystemNumberInput.ReadOnly = False
            SerialNumberInput.ReadOnly = False
            If Not String.IsNullOrEmpty(serialVal) Then
                SerialNumberInput.Text = serialVal
                If rawModel.Contains(" | SN: ") Then
                    SystemNumberInput.Text = rawModel.Split(New String() {" | SN: "}, StringSplitOptions.None)(0)
                Else
                    SystemNumberInput.Text = rawModel
                End If
            ElseIf rawModel.Contains(" | SN: ") Then
                Dim parts = rawModel.Split(New String() {" | SN: "}, StringSplitOptions.None)
                SystemNumberInput.Text = parts(0)
                SerialNumberInput.Text = parts(1)
            Else
                SystemNumberInput.Text = rawModel
                SerialNumberInput.Text = ""
            End If

            Dim statusVal = If(IsDBNull(row("Status")), "Active", row("Status").ToString())
            If SystemStatusDropdown.Items.FindByValue(statusVal) IsNot Nothing Then
                SystemStatusDropdown.SelectedValue = statusVal
            Else
                SystemStatusDropdown.SelectedValue = "Active"
            End If

            Dim hwType = row("HardwareType").ToString()
            If Not String.IsNullOrEmpty(hwType) Then
                If SystemTypeDropdown.Items.FindByValue(hwType) Is Nothing Then SystemTypeDropdown.Items.Add(New ListItem(hwType, hwType))
                SystemTypeDropdown.SelectedValue = hwType
            Else
                SystemTypeDropdown.SelectedIndex = 0
            End If
        End If
    End Sub

    Private Sub SetModalReadOnly(isReadOnly As Boolean)
        MobileNumberInput.Enabled = Not isReadOnly
        MobileDeviceInput.Enabled = Not isReadOnly
        MobileDateInput.Enabled = Not isReadOnly
        SystemBrandDropdown.Enabled = Not isReadOnly
        SystemNumberInput.Enabled = Not isReadOnly
        SerialNumberInput.Enabled = Not isReadOnly
        SystemTypeDropdown.Enabled = Not isReadOnly
        SystemStatusDropdown.Enabled = Not isReadOnly

    End Sub

    Protected Sub BtnConfirmDelete_Click(sender As Object, e As EventArgs) Handles BtnConfirmDelete.Click
        If Not String.IsNullOrEmpty(hfEditingAssetId.Value) Then
            Dim sql = ""
            If hfEditingAssetType.Value = "mobile" Then
                sql = "DELETE FROM MobileRegistry WHERE AutoId = " & hfEditingAssetId.Value
            ElseIf hfEditingAssetType.Value = "system" Then
                sql = "DELETE FROM SystemRegistry WHERE AutoId = " & hfEditingAssetId.Value
            ElseIf hfEditingAssetType.Value = "inventory" Then
                sql = "DELETE FROM InventoryRegistry WHERE AssetNumber = '" & hfEditingAssetId.Value.Replace("'", "''") & "'"
            End If

            If sql <> "" Then db.idu(sql)
        End If
        DeleteModal.Visible = False
        BindAllRegistries(SearchInput.Text)
    End Sub

    Protected Sub BtnConfirmTransfer_Click(sender As Object, e As EventArgs) Handles BtnConfirmTransfer.Click
        Dim assetId As String = hfEditingAssetId.Value
        Dim newEmpId As String = EditTransferRecipient.SelectedValue
        If String.IsNullOrEmpty(newEmpId) Then
            ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Please select a new owner.');", True)
            Return
        End If

        Dim dtAsset = db.GETDATA("SELECT EmployeeId, HardwareType FROM SystemRegistry WHERE AutoId = " & assetId)
        If dtAsset.Rows.Count > 0 Then
            Dim prevEmpId = If(dtAsset.Rows(0)("EmployeeId") IsNot DBNull.Value, dtAsset.Rows(0)("EmployeeId").ToString(), "")
            Dim assignDate = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss")
            
            Dim dtEmp = db.GETDATA("SELECT FullName, Designation, PhotoPath FROM Employees WHERE EmploymentID = '" & newEmpId.Replace("'", "''") & "'")
            If dtEmp.Rows.Count > 0 Then
                Dim empFullName = dtEmp.Rows(0)("FullName").ToString().Replace("'", "''")
                Dim empRole = dtEmp.Rows(0)("Designation").ToString().Replace("'", "''")
                Dim avatar = dtEmp.Rows(0)("PhotoPath").ToString().Replace("'", "''")

                db.idu("UPDATE AssetAssignmentHistory SET ReturnedDate = '" & assignDate & "', Status = 'Transferred', Description = CONCAT(COALESCE(Description,''), ' | Transferred to ', '" & empFullName & "') WHERE AssetID = " & assetId & " AND ReturnedDate IS NULL")
                db.idu("UPDATE SystemRegistry SET Status = 'Active', EmployeeId = '" & newEmpId & "', EmployeeName = '" & empFullName & "', AvatarUrl = '" & avatar & "', UserRole = '" & empRole & "', DateIssued = '" & assignDate & "' WHERE AutoId = " & assetId)
                db.idu("INSERT INTO AssetAssignmentHistory (AssetID, EmployeeID, AssignedDate, Description, Status) VALUES (" & assetId & ", '" & newEmpId & "', '" & assignDate & "', 'Transferred from previous owner', 'Assigned')")
            End If
        End If

        TransferModal.Visible = False
        BindAllRegistries(SearchInput.Text)
    End Sub

    Protected Sub BtnConfirmSurrender_Click(sender As Object, e As EventArgs) Handles BtnConfirmSurrender.Click
        ' TODO: Implement surrender logic
        ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Surrender functionality to be implemented.');", True)
        SurrenderModal.Visible = False
        BindAllRegistries(SearchInput.Text)
    End Sub

    Protected Sub lnkTimeline_Click(sender As Object, e As EventArgs)
        ' Ensure table exists before querying
        Try
            db.idu("CREATE TABLE IF NOT EXISTS AssetLogs (LogId INT AUTO_INCREMENT PRIMARY KEY, AssetType VARCHAR(50), AssetId VARCHAR(100), Action VARCHAR(100), EmployeeName VARCHAR(200), Details TEXT, LogDate DATETIME DEFAULT CURRENT_TIMESTAMP)")
        Catch ex As Exception
        End Try

        ' Toggle Timeline Panel
        If pnlTimelineView.Visible Then
            ' Hide timeline, show relevant fields
            pnlTimelineView.Visible = False
            If hfEditingAssetType.Value = "mobile" Then
                MobileFields.Visible = True
                SystemFields.Visible = False
            Else
                MobileFields.Visible = False
                SystemFields.Visible = True
            End If
        Else
            ' Show timeline, hide fields
            pnlTimelineView.Visible = True
            MobileFields.Visible = False
            SystemFields.Visible = False

            ' Fetch Logs
            Dim assetId = hfEditingAssetId.Value
            Dim type = hfEditingAssetType.Value
            Dim dt = db.GETDATA("SELECT * FROM AssetLogs WHERE AssetId = '" & assetId.Replace("'", "''") & "' AND AssetType = '" & type.Replace("'", "''") & "' ORDER BY LogDate DESC")

            If dt.Rows.Count > 0 Then
                TimelineRepeater.DataSource = dt
                TimelineRepeater.DataBind()
                pnlNoHistory.Visible = False
            Else
                TimelineRepeater.DataSource = Nothing
                TimelineRepeater.DataBind()
                pnlNoHistory.Visible = True
            End If
        End If
    End Sub

    Private Sub LogAssetActivity(assetType As String, assetId As String, action As String, details As String)
        Try
            ' Table check (can be done once, but safe here)
            db.idu("CREATE TABLE IF NOT EXISTS AssetLogs (LogId INT AUTO_INCREMENT PRIMARY KEY, AssetType VARCHAR(50), AssetId VARCHAR(100), Action VARCHAR(100), EmployeeName VARCHAR(200), Details TEXT, LogDate DATETIME DEFAULT CURRENT_TIMESTAMP)")

            Dim actorName = ModalEmployeeName.Text
            If String.IsNullOrEmpty(actorName) Then actorName = "Admin"

            Dim sql = "INSERT INTO AssetLogs (AssetType, AssetId, Action, EmployeeName, Details) VALUES ('" &
                      assetType.Replace("'", "''") & "', '" &
                      assetId.Replace("'", "''") & "', '" &
                      action.Replace("'", "''") & "', '" &
                      actorName.Replace("'", "''") & "', '" &
                      details.Replace("'", "''") & "')"
            db.idu(sql)
        Catch ex As Exception
        End Try
    End Sub
    Protected Sub BtnBulkUpload_Click(sender As Object, e As EventArgs)
        BulkUploadModal.Visible = True
        If MobileRegistryPanel.Visible Then
            ddlBulkUploadType.SelectedValue = "mobile"
        ElseIf SystemRegistryPanel.Visible Then
            ddlBulkUploadType.SelectedValue = "systems"
        Else
            ddlBulkUploadType.SelectedValue = "inventory"
        End If
        UpdateCsvTemplateLabel()
    End Sub

    Protected Sub CloseBulkUploadModal_Click(sender As Object, e As EventArgs)
        BulkUploadModal.Visible = False
    End Sub

    Protected Sub ddlBulkUploadType_SelectedIndexChanged(sender As Object, e As EventArgs)
        UpdateCsvTemplateLabel()
    End Sub

    Private Sub UpdateCsvTemplateLabel()
        If ddlBulkUploadType.SelectedValue = "mobile" Then
            lblCsvTemplateFormat.Text = "RecordId, EmployeeId, HandsetInfo, DateIssued, Status"
        ElseIf ddlBulkUploadType.SelectedValue = "systems" Then
            lblCsvTemplateFormat.Text = "HardwareType, Brand, Model, SerialNumber, PurchaseDate, Status, EmployeeId"
        Else
            lblCsvTemplateFormat.Text = "AssetNumber, Status, CurrentUser, Brand, Model"
        End If
    End Sub

    Protected Sub BtnSubmitBulkUpload_Click(sender As Object, e As EventArgs)
        If Not fileCsvUpload.HasFile Then
            ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Please select a CSV file to upload.');", True)
            Return
        End If

        Dim fileExtension As String = System.IO.Path.GetExtension(fileCsvUpload.FileName).ToLower()
        If fileExtension <> ".csv" Then
            ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Please upload a valid CSV file (.csv extension).');", True)
            Return
        End If

        Dim uploadType As String = ddlBulkUploadType.SelectedValue
        Dim successCount As Integer = 0
        Dim totalCount As Integer = 0

        Try
            Using reader As New System.IO.StreamReader(fileCsvUpload.FileContent)
                Dim headerLine As String = reader.ReadLine()
                If headerLine Is Nothing Then
                    ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('The uploaded file is empty.');", True)
                    Return
                End If

                Dim headers As List(Of String) = ParseCsvLine(headerLine)

                If uploadType = "mobile" Then
                    Dim colRecordId As Integer = -1
                    Dim colEmployeeId As Integer = -1
                    Dim colHandsetInfo As Integer = -1
                    Dim colDateIssued As Integer = -1
                    Dim colStatus As Integer = -1

                    For i As Integer = 0 To headers.Count - 1
                        Dim h As String = headers(i).ToLower().Replace(" ", "").Replace("_", "")
                        If h = "recordid" OrElse h = "number" OrElse h = "officialnumber" Then
                            colRecordId = i
                        ElseIf h = "employeeid" OrElse h = "empid" Then
                            colEmployeeId = i
                        ElseIf h = "handsetinfo" OrElse h = "info" OrElse h = "handset" Then
                            colHandsetInfo = i
                        ElseIf h = "dateissued" OrElse h = "issueddate" OrElse h = "date" Then
                            colDateIssued = i
                        ElseIf h = "status" Then
                            colStatus = i
                        End If
                    Next

                    If colRecordId = -1 Then
                        ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Required header \'RecordId\' or \'Number\' was not found.');", True)
                        Return
                    End If

                    While Not reader.EndOfStream
                        Dim line As String = reader.ReadLine()
                        totalCount += 1
                        If String.IsNullOrWhiteSpace(line) Then Continue While
                        Dim rowData As List(Of String) = ParseCsvLine(line)

                        Dim recordIdVal As String = If(colRecordId >= 0 AndAlso colRecordId < rowData.Count, rowData(colRecordId), "").Trim()
                        Dim empIdVal As String = If(colEmployeeId >= 0 AndAlso colEmployeeId < rowData.Count, rowData(colEmployeeId), "").Trim()
                        Dim handsetVal As String = If(colHandsetInfo >= 0 AndAlso colHandsetInfo < rowData.Count, rowData(colHandsetInfo), "").Trim()
                        Dim dateVal As String = If(colDateIssued >= 0 AndAlso colDateIssued < rowData.Count, rowData(colDateIssued), "").Trim()
                        Dim statusVal As String = If(colStatus >= 0 AndAlso colStatus < rowData.Count, rowData(colStatus), "").Trim()

                        If String.IsNullOrEmpty(recordIdVal) Then Continue While

                        ' Look up employee
                        Dim empName As String = ""
                        Dim empRole As String = ""
                        Dim avatarUrl As String = ""
                        If Not String.IsNullOrEmpty(empIdVal) Then
                            Dim dtEmp = db.GETDATA("SELECT FullName, Designation, PhotoPath FROM Employees WHERE EmploymentID = '" & empIdVal.Replace("'", "''") & "'")
                            If dtEmp IsNot Nothing AndAlso dtEmp.Rows.Count > 0 Then
                                empName = dtEmp.Rows(0)("FullName").ToString()
                                empRole = dtEmp.Rows(0)("Designation").ToString()
                                avatarUrl = dtEmp.Rows(0)("PhotoPath").ToString()
                            End If
                        End If

                        Dim finalDateVal As String = "'" & DateTime.Today.ToString("yyyy-MM-dd") & "'"
                        Dim parsedDate As DateTime
                        If Not String.IsNullOrEmpty(dateVal) AndAlso DateTime.TryParse(dateVal, parsedDate) Then
                            finalDateVal = "'" & parsedDate.ToString("yyyy-MM-dd") & "'"
                        End If

                        If String.IsNullOrEmpty(statusVal) Then statusVal = "Active"

                        Dim searchStr As String = empName & " " & empIdVal & " " & recordIdVal & " " & handsetVal

                        Dim insertSql As String = "INSERT INTO MobileRegistry (RecordId, EmployeeId, EmployeeName, AvatarUrl, UserRole, HandsetInfo, DateIssued, SearchString, Status) VALUES (" &
                                                  "'" & recordIdVal.Replace("'", "''") & "', " &
                                                  "'" & empIdVal.Replace("'", "''") & "', " &
                                                  "'" & empName.Replace("'", "''") & "', " &
                                                  "'" & avatarUrl.Replace("'", "''") & "', " &
                                                  "'" & empRole.Replace("'", "''") & "', " &
                                                  "'" & handsetVal.Replace("'", "''") & "', " &
                                                  finalDateVal & ", " &
                                                  "'" & searchStr.Replace("'", "''") & "', " &
                                                  "'" & statusVal.Replace("'", "''") & "')"
                        db.idu(insertSql)
                        successCount += 1
                    End While

                ElseIf uploadType = "systems" Then
                    Dim colHwType As Integer = -1
                    Dim colBrand As Integer = -1
                    Dim colModel As Integer = -1
                    Dim colSerialNumber As Integer = -1
                    Dim colPurchaseDate As Integer = -1
                    Dim colStatus As Integer = -1
                    Dim colEmployeeId As Integer = -1

                    For i As Integer = 0 To headers.Count - 1
                        Dim h As String = headers(i).ToLower().Replace(" ", "").Replace("_", "")
                        If h = "hardwaretype" OrElse h = "assettype" OrElse h = "type" OrElse h = "hwtype" Then
                            colHwType = i
                        ElseIf h = "brand" OrElse h = "brandname" Then
                            colBrand = i
                        ElseIf h = "model" OrElse h = "systemnumber" OrElse h = "systemname" Then
                            colModel = i
                        ElseIf h = "serialnumber" OrElse h = "serialno" OrElse h = "sn" Then
                            colSerialNumber = i
                        ElseIf h = "purchasedate" Then
                            colPurchaseDate = i
                        ElseIf h = "status" Then
                            colStatus = i
                        ElseIf h = "employeeid" OrElse h = "empid" Then
                            colEmployeeId = i
                        End If
                    Next

                    If colHwType = -1 OrElse colModel = -1 Then
                        ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Required headers \'HardwareType\' and \'Model\' (System Number) were not found.');", True)
                        Return
                    End If

                    While Not reader.EndOfStream
                        Dim line As String = reader.ReadLine()
                        totalCount += 1
                        If String.IsNullOrWhiteSpace(line) Then Continue While
                        Dim rowData As List(Of String) = ParseCsvLine(line)

                        Dim hwTypeVal As String = If(colHwType >= 0 AndAlso colHwType < rowData.Count, rowData(colHwType), "").Trim()
                        Dim brandVal As String = If(colBrand >= 0 AndAlso colBrand < rowData.Count, rowData(colBrand), "").Trim()
                        Dim modelVal As String = If(colModel >= 0 AndAlso colModel < rowData.Count, rowData(colModel), "").Trim()
                        Dim snVal As String = If(colSerialNumber >= 0 AndAlso colSerialNumber < rowData.Count, rowData(colSerialNumber), "").Trim()
                        Dim purDateVal As String = If(colPurchaseDate >= 0 AndAlso colPurchaseDate < rowData.Count, rowData(colPurchaseDate), "").Trim()
                        Dim statusVal As String = If(colStatus >= 0 AndAlso colStatus < rowData.Count, rowData(colStatus), "").Trim()
                        Dim empIdVal As String = If(colEmployeeId >= 0 AndAlso colEmployeeId < rowData.Count, rowData(colEmployeeId), "").Trim()

                        If String.IsNullOrEmpty(hwTypeVal) OrElse String.IsNullOrEmpty(modelVal) Then Continue While

                        ' Look up employee
                        Dim empName As String = ""
                        Dim empRole As String = ""
                        Dim avatarUrl As String = ""
                        If Not String.IsNullOrEmpty(empIdVal) Then
                            Dim dtEmp = db.GETDATA("SELECT FullName, Designation, PhotoPath FROM Employees WHERE EmploymentID = '" & empIdVal.Replace("'", "''") & "'")
                            If dtEmp IsNot Nothing AndAlso dtEmp.Rows.Count > 0 Then
                                empName = dtEmp.Rows(0)("FullName").ToString()
                                empRole = dtEmp.Rows(0)("Designation").ToString()
                                avatarUrl = dtEmp.Rows(0)("PhotoPath").ToString()
                            End If
                        End If

                        Dim finalPurDateVal As String = "NULL"
                        Dim parsedPurDate As DateTime
                        If Not String.IsNullOrEmpty(purDateVal) AndAlso DateTime.TryParse(purDateVal, parsedPurDate) Then
                            finalPurDateVal = "'" & parsedPurDate.ToString("yyyy-MM-dd") & "'"
                        End If

                        Dim dateIssuedVal As String = "NULL"
                        If Not String.IsNullOrEmpty(empIdVal) Then
                            dateIssuedVal = "'" & DateTime.Today.ToString("yyyy-MM-dd") & "'"
                        End If

                        If String.IsNullOrEmpty(statusVal) Then
                            statusVal = If(String.IsNullOrEmpty(empIdVal), "Available", "Active")
                        End If

                        Dim searchStr As String = empName & " " & empIdVal & " " & brandVal & " " & modelVal & " " & snVal & " " & hwTypeVal

                        Dim insertSql As String = "INSERT INTO SystemRegistry (HardwareType, Brand, Model, SerialNumber, PurchaseDate, Status, EmployeeId, EmployeeName, AvatarUrl, UserRole, DateIssued, SearchString) VALUES (" &
                                                  "'" & hwTypeVal.Replace("'", "''") & "', " &
                                                  "'" & brandVal.Replace("'", "''") & "', " &
                                                  "'" & modelVal.Replace("'", "''") & "', " &
                                                  "'" & snVal.Replace("'", "''") & "', " &
                                                  finalPurDateVal & ", " &
                                                  "'" & statusVal.Replace("'", "''") & "', " &
                                                  "'" & empIdVal.Replace("'", "''") & "', " &
                                                  "'" & empName.Replace("'", "''") & "', " &
                                                  "'" & avatarUrl.Replace("'", "''") & "', " &
                                                  "'" & empRole.Replace("'", "''") & "', " &
                                                  dateIssuedVal & ", " &
                                                  "'" & searchStr.Replace("'", "''") & "')"
                        db.idu(insertSql)
                        successCount += 1
                    End While

                ElseIf uploadType = "inventory" Then
                    Dim colAssetNumber As Integer = -1
                    Dim colStatus As Integer = -1
                    Dim colCurrentUser As Integer = -1
                    Dim colBrand As Integer = -1
                    Dim colModel As Integer = -1

                    For i As Integer = 0 To headers.Count - 1
                        Dim h As String = headers(i).ToLower().Replace(" ", "").Replace("_", "")
                        If h = "assetnumber" OrElse h = "number" OrElse h = "inventorynumber" OrElse h = "id" Then
                            colAssetNumber = i
                        ElseIf h = "status" Then
                            colStatus = i
                        ElseIf h = "currentuser" OrElse h = "user" OrElse h = "employee" Then
                            colCurrentUser = i
                        ElseIf h = "brand" Then
                            colBrand = i
                        ElseIf h = "model" Then
                            colModel = i
                        End If
                    Next

                    If colAssetNumber = -1 Then
                        ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Required header \'AssetNumber\' or \'Number\' was not found.');", True)
                        Return
                    End If

                    While Not reader.EndOfStream
                        Dim line As String = reader.ReadLine()
                        totalCount += 1
                        If String.IsNullOrWhiteSpace(line) Then Continue While
                        Dim rowData As List(Of String) = ParseCsvLine(line)

                        Dim assetNumVal As String = If(colAssetNumber >= 0 AndAlso colAssetNumber < rowData.Count, rowData(colAssetNumber), "").Trim()
                        Dim statusVal As String = If(colStatus >= 0 AndAlso colStatus < rowData.Count, rowData(colStatus), "").Trim()
                        Dim currentUserVal As String = If(colCurrentUser >= 0 AndAlso colCurrentUser < rowData.Count, rowData(colCurrentUser), "").Trim()
                        Dim brandVal As String = If(colBrand >= 0 AndAlso colBrand < rowData.Count, rowData(colBrand), "").Trim()
                        Dim modelVal As String = If(colModel >= 0 AndAlso colModel < rowData.Count, rowData(colModel), "").Trim()

                        If String.IsNullOrEmpty(assetNumVal) Then Continue While

                        If String.IsNullOrEmpty(statusVal) Then statusVal = "AVAILABLE"
                        If String.IsNullOrEmpty(currentUserVal) Then currentUserVal = "Unassigned"

                        Dim empRole As String = "---"
                        If currentUserVal <> "Unassigned" Then
                            Dim dtEmp = db.GETDATA("SELECT Designation FROM Employees WHERE FullName = '" & currentUserVal.Replace("'", "''") & "'")
                            If dtEmp IsNot Nothing AndAlso dtEmp.Rows.Count > 0 Then
                                empRole = dtEmp.Rows(0)("Designation").ToString()
                            End If
                        End If

                        Dim searchStr As String = assetNumVal & " " & statusVal & " " & currentUserVal & " " & empRole & " " & brandVal & " " & modelVal

                        Dim insertSql As String = "INSERT INTO InventoryRegistry (AssetNumber, Status, CurrentUser, UserRole, SearchString, Brand, Model) VALUES (" &
                                                  "'" & assetNumVal.Replace("'", "''") & "', " &
                                                  "'" & statusVal.Replace("'", "''") & "', " &
                                                  "'" & currentUserVal.Replace("'", "''") & "', " &
                                                  "'" & empRole.Replace("'", "''") & "', " &
                                                  "'" & searchStr.Replace("'", "''") & "', " &
                                                  "'" & brandVal.Replace("'", "''") & "', " &
                                                  "'" & modelVal.Replace("'", "''") & "')"
                        db.idu(insertSql)
                        successCount += 1
                    End While
                End If

            End Using

            BulkUploadModal.Visible = False
            BindAllRegistries(SearchInput.Text)
            ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Bulk upload completed successfully! Imported " & successCount & " records.');", True)

        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Error processing CSV file: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Public Shared Function ParseCsvLine(csvLine As String) As List(Of String)
        Dim fields As New List(Of String)()
        Dim inQuotes As Boolean = False
        Dim field As New System.Text.StringBuilder()
        For i As Integer = 0 To csvLine.Length - 1
            Dim c As Char = csvLine(i)
            If c = """"c Then
                inQuotes = Not inQuotes
            ElseIf c = ","c AndAlso Not inQuotes Then
                fields.Add(field.ToString().Trim().Replace("""""", """"))
                field.Clear()
            Else
                field.Append(c)
            End If
        Next
        fields.Add(field.ToString().Trim().Replace("""""", """"))
        Return fields
    End Function

    Protected Sub BtnFixDb_Click(sender As Object, e As EventArgs)
        Try
            db.idu("ALTER TABLE SystemRegistry DROP COLUMN AutoId")
            Try
                db.idu("ALTER TABLE SystemRegistry DROP PRIMARY KEY")
            Catch
            End Try
            db.idu("ALTER TABLE SystemRegistry ADD AutoId INT NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST")

            db.idu("ALTER TABLE MobileRegistry DROP COLUMN AutoId")
            Try
                db.idu("ALTER TABLE MobileRegistry DROP PRIMARY KEY")
            Catch
            End Try
            db.idu("ALTER TABLE MobileRegistry ADD AutoId INT NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST")

            ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('DATABASE FIXED SUCCESSFULLY! AutoIds regenerated.');", True)
            BindAllRegistries()
        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('ERROR FIXING DB: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

End Class



