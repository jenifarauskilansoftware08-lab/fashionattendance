import re
import os

aspx_file = "OfficialRegistry.aspx"
vb_file = "OfficialRegistry.aspx.vb"

with open(aspx_file, "r", encoding="utf-8") as f:
    aspx_content = f.read()

with open(vb_file, "r", encoding="utf-8") as f:
    vb_content = f.read()

# 1. Update system-grid CSS class definition in the inline styles
aspx_content = aspx_content.replace(
    ".system-grid {\n                grid-template-columns: 2fr 1.2fr 1fr 2.2fr 1.2fr 1.2fr 1fr 0.8fr !important;\n            }",
    ".system-grid {\n                grid-template-columns: 0.5fr 1fr 1fr 1.5fr 1.5fr 1fr 0.8fr !important;\n            }"
)

# 2. Add Bulk Assign Button next to BtnAssign
aspx_content = aspx_content.replace(
    '<asp:LinkButton ID="BtnAssign" CssClass="btn-assign" runat="server" OnClick="BtnAssign_Click">',
    '<asp:LinkButton ID="BtnBulkAssign" CssClass="btn-assign" runat="server" OnClick="BtnBulkAssign_Click" Visible="false" style="background:#10b981; margin-right: 10px;">\n                            <i class="fas fa-tasks"></i> Bulk Assign\n                        </asp:LinkButton>\n                        <asp:LinkButton ID="BtnAssign" CssClass="btn-assign" runat="server" OnClick="BtnAssign_Click">'
)

# 3. Re-write SystemRegistryPanel
system_panel_new = """<asp:Panel ID="SystemRegistryPanel" runat="server">
                            <div class="table-header system-grid">
                                <div id="th_sys_chk" style="display: flex; justify-content: center; align-items: center;">
                                    <input type="checkbox" id="chkSelectAllSystem" onclick="toggleAllSystemCheckboxes(this)" />
                                </div>
                                <div id="th_sys_0">
                                    <div class="col-filter-container">
                                        <span>Asset Type</span>
                                    </div>
                                </div>
                                <div id="th_sys_1">
                                    <div class="col-filter-container">
                                        <span>Brand Name</span>
                                    </div>
                                </div>
                                <div id="th_sys_2">
                                    <div class="col-filter-container">
                                        <span>System Number</span>
                                    </div>
                                </div>
                                <div id="th_sys_3">
                                    <div class="col-filter-container">
                                        <span>Current User</span>
                                    </div>
                                </div>
                                <div id="th_sys_4">
                                    <div class="col-filter-container">
                                        <span>Status</span>
                                    </div>
                                </div>
                                <div id="th_sys_5" style="display: flex; justify-content: flex-end; align-items: center; width: 100%;">
                                    <div class="col-filter-container" style="justify-content: flex-end;">
                                        <span>Actions</span>
                                    </div>
                                </div>
                            </div>
                            <asp:Repeater ID="SystemRegistryRepeater" runat="server" OnItemCommand="RegistryRepeater_ItemCommand">
                                <ItemTemplate>
                                    <div class='<%# "inventory-row system-grid " & If(Eval("Status").ToString().Trim().ToLower() = "inactive" Or Eval("Status").ToString().Trim().ToLower() = "scrap", "row-inactive", "") %>' data-type="system">
                                        <div style="display: flex; justify-content: center; align-items: center;">
                                            <asp:CheckBox ID="chkSelect" runat="server" CssClass="system-checkbox" />
                                            <asp:HiddenField ID="hfAssetAutoId" runat="server" Value='<%# Eval("AutoId") %>' />
                                        </div>
                                        <div>
                                            <span class="hw-type-badge"><%# Eval("HwType") %></span>
                                        </div>
                                        <div style="font-weight: 600; color: #475569;">
                                            <%# Eval("Brand") %>
                                        </div>
                                        <div class="system-details-col" style="white-space: normal; line-height: 1.4;">
                                            <asp:Label ID="SystemName" Text='<%# Eval("Model") %>' CssClass="user-name" runat="server" style="white-space: normal; display: block;"></asp:Label>
                                            <asp:Panel ID="pnlSN" runat="server" Visible='<%# Eval("SerialNumber").ToString() <> "---" %>'>
                                                <span class="sn-text" style="display: block; font-size: 0.75rem; color: #6366f1; font-weight: 600; margin-top: 2px;">
                                                    SN: <%# Eval("SerialNumber") %>
                                                </span>
                                            </asp:Panel>
                                        </div>
                                        <div class="user-cell">
                                            <asp:Panel ID="pnlAssignedUser" runat="server" Visible='<%# Not String.IsNullOrEmpty(Eval("Id").ToString()) %>'>
                                                <div class="avatar-wrapper">
                                                    <asp:Image ID="UserAvatar" ImageUrl='<%# If(String.IsNullOrEmpty(Eval("Avatar").ToString()), "https://ui-avatars.com/api/?name=" & HttpUtility.UrlEncode(Eval("Name").ToString()) & "&background=random", Eval("Avatar")) %>' AlternateText='<%# Eval("Name") %>' CssClass="user-avatar" runat="server" />
                                                    <div class="status-dot"></div>
                                                </div>
                                                <div class="user-details">
                                                    <asp:Label ID="UserName" Text='<%# Eval("Name") %>' CssClass="user-name" runat="server"></asp:Label>
                                                    <asp:Label ID="UserId" Text='<%# Eval("Id") %>' CssClass="user-id" runat="server"></asp:Label>
                                                </div>
                                            </asp:Panel>
                                            <asp:Label ID="lblUnassigned" runat="server" Text="Unassigned" Visible='<%# String.IsNullOrEmpty(Eval("Id").ToString()) %>' style="font-style:italic; color:#94a3b8;"></asp:Label>
                                        </div>
                                        <div style="display: flex; align-items: center;">
                                            <span class='<%# "status-tag " & If(Eval("Status").ToString().ToLower() = "assigned", "status-assigned", If(Eval("Status").ToString().ToLower() = "available", "status-available", "status-inactive")) %>'>
                                                <%# Eval("Status") %>
                                            </span>
                                        </div>
                                        <div class="action-buttons" style="justify-content: flex-end !important; padding-right: 15px !important;">
                                            <asp:LinkButton ID="BtnReturnSystem" CssClass="btn-action-text btn-surrender" runat="server" CommandName="ReturnAsset" CommandArgument='<%# Eval("AutoId") %>' Visible='<%# Eval("Status").ToString().ToLower() = "assigned" %>'>RETURN</asp:LinkButton>
                                            <asp:LinkButton ID="BtnEditSystem" CssClass="btn-action btn-edit" runat="server" CommandName="Edit" CommandArgument='<%# Eval("AutoId") %>'><i class="fas fa-edit"></i></asp:LinkButton>
                                            <asp:LinkButton ID="BtnDeleteSystem" CssClass="btn-action btn-delete" runat="server" CommandName="Delete" CommandArgument='<%# Eval("AutoId") %>'><i class="fas fa-trash-alt"></i></asp:LinkButton>
                                        </div>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                        </asp:Panel>"""

aspx_content = re.sub(r'<asp:Panel ID="SystemRegistryPanel" runat="server">.*?</asp:Panel>\s*<asp:Panel ID="InventoryRegistryPanel"', system_panel_new + '\n                        <asp:Panel ID="InventoryRegistryPanel"', aspx_content, flags=re.DOTALL)

# 4. Remove MultipleAssetFields and adjust SystemFields for Master Creation
# We'll just replace the entire AssignModal modal-form content
modal_form_new = """<div class="modal-form" style="overflow-y: auto; flex: 1; min-height: 0;">
                            <asp:Panel ID="EmployeeSelectContainer" runat="server">
                                <div class="form-group">
                                    <asp:Label ID="EmployeeSectionLabel" runat="server" style="font-weight: 800; font-size: 0.75rem; color: #64748b; letter-spacing: 0.05em; margin-bottom: 8px; display: block;">ASSIGN TO EMPLOYEE</asp:Label>
                                    <div class="quick-search-wrapper" id="divQuickSearch" runat="server">
                                        <label style="font-size: 0.65rem; color: #94a3b8; margin-bottom: 4px;">SEARCH EMPLOYEE NAME</label>
                                        <asp:TextBox ID="txtEmployeeQuickSearch" CssClass="form-input" placeholder="Type name and press Enter..." runat="server" AutoPostBack="true" OnTextChanged="txtEmployeeQuickSearch_TextChanged"></asp:TextBox>
                                    </div>
                                    <asp:DropDownList ID="EmployeeSelect" CssClass="form-select" runat="server" style="margin-top: 10px;" AutoPostBack="true" OnSelectedIndexChanged="EmployeeSelect_SelectedIndexChanged">
                                        <asp:ListItem Text="Select Employee..." Value=""></asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                            </asp:Panel>

                            <asp:Panel ID="MobileFields" runat="server">
                                <div class="form-group">
                                    <label>OFFICIAL MOBILE NUMBER</label>
                                    <asp:TextBox ID="MobileNumberInput" placeholder="e.g., FYL-MOBILE-01" CssClass="form-input" runat="server"></asp:TextBox>
                                </div>
                                <div class="form-group" style="margin-top: 1.5rem;">
                                    <label>NUMBER ISSUED DATE</label>
                                    <asp:TextBox ID="MobileDateInput" TextMode="Date" CssClass="form-input" runat="server"></asp:TextBox>
                                </div>
                                <div class="form-group" style="margin-top: 1.5rem;">
                                    <label>HANDSET DETAILS</label>
                                    <asp:TextBox ID="MobileDeviceInput" placeholder="e.g., Samsung A54, Black" CssClass="form-input" runat="server"></asp:TextBox>
                                </div>
                            </asp:Panel>

                            <asp:Panel ID="SystemFields" runat="server">
                                <div class="form-row">
                                    <div class="form-group"><label>ASSET TYPE</label>
                                        <asp:DropDownList ID="SystemTypeDropdown" CssClass="form-select" runat="server">
                                            <asp:ListItem Text="Select Type..." Value=""></asp:ListItem>
                                            <asp:ListItem Text="System" Value="System"></asp:ListItem>
                                            <asp:ListItem Text="Laptop" Value="Laptop"></asp:ListItem>
                                            <asp:ListItem Text="Monitor" Value="Monitor"></asp:ListItem>
                                            <asp:ListItem Text="Keyboard" Value="Keyboard"></asp:ListItem>
                                            <asp:ListItem Text="Mouse" Value="Mouse"></asp:ListItem>
                                            <asp:ListItem Text="Others" Value="Others"></asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                    <div class="form-group"><label>BRAND NAME</label>
                                        <asp:DropDownList ID="SystemBrandDropdown" CssClass="form-select" runat="server">
                                            <asp:ListItem Text="Select Brand..." Value=""></asp:ListItem>
                                            <asp:ListItem Text="Dell" Value="Dell"></asp:ListItem>
                                            <asp:ListItem Text="HP" Value="HP"></asp:ListItem>
                                            <asp:ListItem Text="Lenovo" Value="Lenovo"></asp:ListItem>
                                            <asp:ListItem Text="Apple" Value="Apple"></asp:ListItem>
                                            <asp:ListItem Text="Others" Value="Others"></asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                </div>
                                <div class="form-row" style="margin-top: 1.5rem;">
                                    <div class="form-group"><label>SYSTEM NUMBER (MODEL)</label>
                                        <asp:TextBox ID="SystemNumberInput" placeholder="e.g., FYL-PC-101" CssClass="form-input" runat="server"></asp:TextBox>
                                    </div>
                                    <div class="form-group"><label>SERIAL NO</label>
                                        <asp:TextBox ID="SerialNumberInput" placeholder="e.g., SN12345678" CssClass="form-input" runat="server"></asp:TextBox>
                                    </div>
                                </div>
                                <div class="form-row" style="margin-top: 1.5rem;">
                                    <div class="form-group"><label>PURCHASE DATE (OPTIONAL)</label>
                                        <asp:TextBox ID="PurchaseDateInput" TextMode="Date" CssClass="form-input" runat="server"></asp:TextBox>
                                    </div>
                                    <div class="form-group"><label>STATUS</label>
                                        <asp:DropDownList ID="SystemStatusDropdown" CssClass="form-select" runat="server">
                                            <asp:ListItem Text="Available" Value="Available"></asp:ListItem>
                                            <asp:ListItem Text="Assigned" Value="Assigned"></asp:ListItem>
                                            <asp:ListItem Text="Repair" Value="Repair"></asp:ListItem>
                                            <asp:ListItem Text="Scrap" Value="Scrap"></asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                </div>
                            </asp:Panel>

                            <asp:Panel ID="BulkAssignFields" runat="server" Visible="false">
                                <div class="form-group" style="margin-bottom: 1.5rem;">
                                    <label>ASSIGNED DATE</label>
                                    <asp:TextBox ID="BulkAssignedDateInput" TextMode="DateTimeLocal" CssClass="form-input" runat="server"></asp:TextBox>
                                </div>
                                <div class="form-group" style="margin-bottom: 1.5rem;">
                                    <label>DESCRIPTION / REMARKS</label>
                                    <asp:TextBox ID="BulkDescriptionInput" placeholder="Enter details..." CssClass="form-input" runat="server" TextMode="MultiLine" Rows="3"></asp:TextBox>
                                </div>
                                <div class="form-group">
                                    <label>UPLOAD DOCUMENT (OPTIONAL)</label>
                                    <asp:FileUpload ID="BulkUploadCV" CssClass="form-input" runat="server" style="padding: 0.65rem 1rem; line-height: 1.2;" />
                                </div>
                            </asp:Panel>
                            
                            <asp:Panel ID="ReturnFields" runat="server" Visible="false">
                                <div class="form-group" style="margin-bottom: 1.5rem;">
                                    <label>RETURN DATE</label>
                                    <asp:TextBox ID="ReturnDateInput" TextMode="DateTimeLocal" CssClass="form-input" runat="server"></asp:TextBox>
                                </div>
                                <div class="form-group" style="margin-bottom: 1.5rem;">
                                    <label>REMARKS / REASON</label>
                                    <asp:TextBox ID="ReturnRemarksInput" placeholder="Enter reason for return..." CssClass="form-input" runat="server" TextMode="MultiLine" Rows="3"></asp:TextBox>
                                </div>
                            </asp:Panel>
                        </div>"""

aspx_content = re.sub(r'<div class="modal-form".*?</div>\s*<div class="modal-footer"', modal_form_new + '\n                        <div class="modal-footer"', aspx_content, flags=re.DOTALL)

# Also add the toggle function script for checkboxes
js_script = """<script type="text/javascript">
                                    function toggleAllSystemCheckboxes(source) {
                                        checkboxes = document.querySelectorAll('.system-checkbox input[type="checkbox"]');
                                        for(var i=0; i<checkboxes.length; i++) {
                                            checkboxes[i].checked = source.checked;
                                        }
                                    }
                                </script>
    </asp:Content>"""
aspx_content = aspx_content.replace("</asp:Content>", js_script)


# --- Now handle VB file ---

# Ensure AssetAssignmentHistory table exists and we use LEFT JOIN for systems
vb_bind_replacement = """        ' Create Assignment History Table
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
            db.idu("ALTER TABLE SystemRegistry ADD PurchaseDate DATE")
        Catch ex As Exception
        End Try

        ' Bind Systems
        Dim systemNumFilter As String = If(Not String.IsNullOrWhiteSpace(txtFilterNumber.Text), " AND (R.Model LIKE '%" & txtFilterNumber.Text.Replace("'", "''") & "%' OR R.SerialNumber LIKE '%" & txtFilterNumber.Text.Replace("'", "''") & "%')", "")
        Dim dtSystems = db.GETDATA("SELECT R.AutoId, E.FullName AS Name, E.EmploymentID AS Id, E.PhotoPath AS RawAvatar, E.Designation, E.Branch, COALESCE(R.Brand, '---') AS Brand, COALESCE(R.Model, '---') AS Model, COALESCE(R.SerialNumber, '---') AS SerialNumber, COALESCE(R.HardwareType, 'SYSTEM') AS HwType, COALESCE(R.Addons, '---') AS Addons, COALESCE(R.Status, 'Available') AS Status, COALESCE(DATE_FORMAT(R.PurchaseDate, '%d-%m-%Y'), '') AS PurchaseDate " &
                                   "FROM SystemRegistry R LEFT JOIN Employees E ON R.EmployeeId = E.EmploymentID WHERE 1=1" & systemNumFilter & statusFilter)
        AddStatusAndAvatar(dtSystems)
"""

vb_content = re.sub(r"        ' Bind Systems\s*Dim systemNumFilter As String = .*?AddStatusAndAvatar\(dtSystems\)", vb_bind_replacement, vb_content, flags=re.DOTALL)


# Update Tab UI for Bulk Assign button visibility
vb_content = vb_content.replace(
    "SystemRegistryPanel.Visible = True\n                BtnAssignSystem.Visible = True",
    "SystemRegistryPanel.Visible = True\n                BtnAssignSystem.Visible = True\n                BtnBulkAssign.Visible = True"
).replace(
    "MobileRegistryPanel.Visible = True\n                SystemRegistryPanel.Visible = False\n                InventoryRegistryPanel.Visible = False\n                BtnAssignSystem.Visible = False",
    "MobileRegistryPanel.Visible = True\n                SystemRegistryPanel.Visible = False\n                InventoryRegistryPanel.Visible = False\n                BtnAssignSystem.Visible = False\n                BtnBulkAssign.Visible = False"
).replace(
    "InventoryRegistryPanel.Visible = True\n                BtnAssignSystem.Visible = False",
    "InventoryRegistryPanel.Visible = True\n                BtnAssignSystem.Visible = False\n                BtnBulkAssign.Visible = False"
)

# Update BtnAssign_Click
btn_assign_new = """    Protected Sub BtnAssign_Click(sender As Object, e As EventArgs) Handles BtnAssign.Click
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
            SystemStatusDropdown.SelectedValue = "Available"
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
    End Sub"""

vb_content = re.sub(r'    Protected Sub BtnAssign_Click\(sender As Object, e As EventArgs\) Handles BtnAssign\.Click.*?End Sub', btn_assign_new, vb_content, flags=re.DOTALL)

# Add Return Button logic to RegistryRepeater_ItemCommand
item_command_replacement = """    Protected Sub RegistryRepeater_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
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
                    If row("PurchaseDate") IsNot DBNull.Value Then
                        PurchaseDateInput.Text = Convert.ToDateTime(row("PurchaseDate")).ToString("yyyy-MM-dd")
                    End If
                    SystemStatusDropdown.SelectedValue = If(row("Status") IsNot DBNull.Value, row("Status").ToString(), "Available")
                End If
            End If
        ElseIf e.CommandName = "Delete" Then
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
        End If
    End Sub"""
vb_content = re.sub(r'    Protected Sub RegistryRepeater_ItemCommand\(source As Object, e As RepeaterCommandEventArgs\).*?End Sub', item_command_replacement, vb_content, flags=re.DOTALL)

# Update BtnAssignAsset_Click for saving Asset Master, Bulk Assign, Return
save_logic_replacement = """    Protected Sub BtnAssignAsset_Click(sender As Object, e As EventArgs) Handles BtnAssignAsset.Click
        If hfEditingAssetType.Value = "create_asset_master" OrElse hfEditingAssetType.Value = "edit_asset_master" Then
            If String.IsNullOrWhiteSpace(SystemTypeDropdown.SelectedValue) OrElse String.IsNullOrWhiteSpace(SystemNumberInput.Text) Then
                ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Asset Type and System Number are required.');", True)
                Return
            End If
            
            Dim typeVal = SystemTypeDropdown.SelectedValue.Replace("'", "''")
            Dim brandVal = SystemBrandDropdown.SelectedValue.Replace("'", "''")
            Dim modelVal = SystemNumberInput.Text.Replace("'", "''")
            Dim snVal = SerialNumberInput.Text.Replace("'", "''")
            Dim purDate = If(String.IsNullOrWhiteSpace(PurchaseDateInput.Text), "NULL", "'" & PurchaseDateInput.Text & "'")
            Dim statusVal = SystemStatusDropdown.SelectedValue.Replace("'", "''")
            
            If hfEditingAssetType.Value = "create_asset_master" Then
                db.idu("INSERT INTO SystemRegistry (HardwareType, Brand, Model, SerialNumber, PurchaseDate, Status) VALUES (" &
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
                    ' Update Asset Status
                    db.idu("UPDATE SystemRegistry SET Status = 'Assigned', EmployeeId = '" & empId & "', EmployeeName = '" & empFullName & "', AvatarUrl = '" & avatar & "', UserRole = '" & empRole & "', DateIssued = '" & assignDate & "' WHERE AutoId = " & assetId)
                    
                    ' Log History
                    db.idu("INSERT INTO AssetAssignmentHistory (AssetID, EmployeeID, AssignedDate, Description, Status) VALUES (" &
                           assetId & ", '" & empId & "', '" & assignDate & "', '" & desc & "', 'Assigned')")
                End If
            Next
            
        ElseIf hfEditingAssetType.Value = "return_asset" Then
            Dim retDate = If(String.IsNullOrWhiteSpace(ReturnDateInput.Text), DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"), ReturnDateInput.Text.Replace("T", " "))
            Dim remarks = ReturnRemarksInput.Text.Replace("'", "''")
            Dim assetId = hfEditingAssetId.Value
            
            ' Fetch current assignee
            Dim dtAsset = db.GETDATA("SELECT EmployeeId FROM SystemRegistry WHERE AutoId = " & assetId)
            Dim empId = If(dtAsset.Rows.Count > 0, dtAsset.Rows(0)("EmployeeId").ToString(), "")
            
            ' Mark Available and Unassign
            db.idu("UPDATE SystemRegistry SET Status = 'Available', EmployeeId = NULL, EmployeeName = NULL, AvatarUrl = NULL, UserRole = NULL WHERE AutoId = " & assetId)
            
            ' Update History (find the latest active assignment for this asset and close it)
            db.idu("UPDATE AssetAssignmentHistory SET ReturnedDate = '" & retDate & "', Status = 'Returned', Description = CONCAT(COALESCE(Description,''), ' | Return: ', '" & remarks & "') WHERE AssetID = " & assetId & " AND ReturnedDate IS NULL")
            
            ' Optionally insert a specific return log
            db.idu("INSERT INTO AssetAssignmentHistory (AssetID, EmployeeID, ReturnedDate, Description, Status) VALUES (" &
                   assetId & ", '" & empId & "', '" & retDate & "', 'Returned: " & remarks & "', 'Returned')")
        End If

        AssignModal.Visible = False
        BindAllRegistries()
    End Sub"""

vb_content = re.sub(r'    Protected Sub BtnAssignAsset_Click\(sender As Object, e As EventArgs\) Handles BtnAssignAsset\.Click.*?AssignModal\.Visible = False\n        BindAllRegistries\(\)\n    End Sub', save_logic_replacement, vb_content, flags=re.DOTALL)

with open(aspx_file, "w", encoding="utf-8") as f:
    f.write(aspx_content)

with open(vb_file, "w", encoding="utf-8") as f:
    f.write(vb_content)
print("Changes applied successfully.")
