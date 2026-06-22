<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Department.aspx.vb"
    Inherits="AttendanceHRSoftware.Department" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/BranchManagement.css">
        <link rel="stylesheet" href="Content/RegisterNewBranch.css">
        <style>
            .dept-table-container {
                overflow-x: auto;
                background-color: white;
                border-radius: 12px;
                border: 1px solid #f1f5f9;
                margin-top: 10px;
            }

            .dept-table {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
            }

            .dept-table th {
                background-color: #f8fafc;
                color: #475569;
                font-weight: 700;
                padding: 16px 24px;
                border-bottom: 2px solid #e2e8f0;
                font-size: 0.85rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
            }

            .dept-table td {
                padding: 16px 24px;
                border-bottom: 1px solid #f1f5f9;
                color: #1e293b;
                font-size: 0.95rem;
            }

            .dept-table tbody tr {
                transition: background-color 0.2s ease;
            }

            .dept-table tbody tr:hover {
                background-color: #f8fafc;
            }

            .dept-table .font-bold {
                font-weight: 700;
            }

            .dept-table .text-muted {
                color: #64748b;
            }

            .count-badge {
                background-color: #e0e7ff;
                color: #4f46e5;
                padding: 4px 12px;
                border-radius: 20px;
                font-weight: 700;
                font-size: 0.85rem;
                display: inline-block;
            }

            /* Modal Styles */
            .dept-modal-overlay {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(0, 0, 0, 0.5);
                display: none;
                align-items: center;
                justify-content: center;
                z-index: 1000;
                backdrop-filter: blur(4px);
            }

            .dept-modal-content {
                background: white;
                border-radius: 16px;
                width: 500px;
                max-width: 90%;
                box-shadow: 0 10px 25px rgba(0, 0, 0, 0.2);
                overflow: hidden;
                animation: slideDown 0.3s ease-out forwards;
            }

            @keyframes slideDown {
                from {
                    opacity: 0;
                    transform: translateY(-20px);
                }

                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }

            .dept-modal-header {
                padding: 20px 24px;
                border-bottom: 1px solid #f1f5f9;
                display: flex;
                justify-content: space-between;
                align-items: center;
                background-color: #f8fafc;
            }

            .dept-modal-header h3 {
                margin: 0;
                font-size: 1.25rem;
                color: #1e293b;
                font-weight: 800;
            }

            .btn-close-modal {
                background: none;
                border: none;
                font-size: 1.25rem;
                color: #94a3b8;
                cursor: pointer;
                transition: color 0.2s;
            }

            .btn-close-modal:hover {
                color: #ef4444;
            }

            .dept-modal-body {
                padding: 24px;
                display: flex;
                flex-direction: column;
                gap: 16px;
            }

            .dept-form-row {
                display: flex;
                gap: 16px;
            }

            .dept-form-col {
                flex: 1;
                display: flex;
                flex-direction: column;
                gap: 8px;
            }

            .dept-form-label {
                font-size: 0.85rem;
                font-weight: 700;
                color: #475569;
                text-transform: uppercase;
            }

            .dept-form-control {
                padding: 10px 14px;
                border: 1px solid #cbd5e1;
                border-radius: 8px;
                font-size: 0.95rem;
                outline: none;
                transition: border-color 0.2s;
                width: 100%;
                box-sizing: border-box;
            }

            .dept-form-control:focus {
                border-color: #4f46e5;
                box-shadow: 0 0 0 3px rgba(79, 70, 229, 0.1);
            }

            .dept-modal-footer {
                padding: 16px 24px;
                border-top: 1px solid #f1f5f9;
                background: #f8fafc;
                display: flex;
                justify-content: flex-end;
                gap: 12px;
            }

            .btn-save-modal {
                background: #4f46e5;
                color: white;
                border: none;
                padding: 10px 24px;
                border-radius: 8px;
                font-weight: 700;
                cursor: pointer;
                transition: background 0.2s;
            }

            .btn-save-modal:hover {
                background: #4338ca;
            }

            .btn-cancel-modal {
                background: white;
                color: #64748b;
                border: 1px solid #cbd5e1;
                padding: 10px 24px;
                border-radius: 8px;
                font-weight: 700;
                cursor: pointer;
                transition: background 0.2s;
            }

            .btn-cancel-modal:hover {
                background: #f1f5f9;
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <asp:Panel ID="pnlPageHeader" runat="server" CssClass="page-header-inner">
            <div class="header-info">
                <h1 runat="server" id="h1SettingsHeader">Settings</h1>
                <p runat="server" id="pSettingsDescription">Manage company settings, locations, and rules.</p>
            </div>
            <div class="branch-select-wrapper">
                <asp:DropDownList ID="ddlBranches" CssClass="branch-select" runat="server">
                    <asp:ListItem Text="All Branches" Value="All"></asp:ListItem>
                    <asp:ListItem Text="Coimbatore (Head office)" Value="Coimbatore (Head office)"></asp:ListItem>
                    <asp:ListItem Text="Chennai" Value="Chennai"></asp:ListItem>
                    <asp:ListItem Text="Hyderabad" Value="Hyderabad"></asp:ListItem>
                    <asp:ListItem Text="Bengaluru" Value="Bengaluru"></asp:ListItem>
                    <asp:ListItem Text="Pune" Value="Pune"></asp:ListItem>
                </asp:DropDownList>
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlManagementContainer" runat="server" CssClass="management-container">
            <div class="section-header">
                <div class="section-title">
                    <div class="title-icon">
                        <i class="fas fa-sitemap"></i>
                    </div>
                    <h2 runat="server" id="h2DepartmentManagementTitle">DEPARTMENT</h2>
                </div>
                <div style="display: flex; gap: 12px; align-items: center;">
                    <asp:LinkButton ID="lbtnAddDepartment" runat="server" OnClick="lbtnAddDepartment_Click"
                        CssClass="add-btn"
                        style="background-color: #2f65e0; color: white; padding: 10px 20px; border-radius: 10px; text-decoration: none; font-weight: 700; font-size: 0.9rem; display: flex; align-items: center; gap: 8px;">
                        <i class="fas fa-plus"></i> Add Department
                    </asp:LinkButton>
                    <asp:HyperLink ID="hlClose" NavigateUrl="Settings.aspx" CssClass="btn-close" runat="server">
                        <i class="fas fa-times"></i>
                    </asp:HyperLink>
                    <a href="#" id="btnCloseForm" onclick="closeForm(); return false;" class="btn-close"
                        style="display:none;">
                        <i class="fas fa-times"></i>
                    </a>
                </div>
            </div>

            <asp:Panel ID="pnlDepartmentBody" runat="server" CssClass="department-body" style="padding: 20px 0;">
                <div id="divTable">
                    <div class="dept-table-container">
                        <table class="dept-table">
                            <thead>
                                <tr>
                                    <th>S.No</th>
                                    <th>Department</th>
                                    <th>Designation</th>
                                    <th>Primary Report</th>
                                    <th>Secondary Report</th>
                                    <th>Total Count</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater ID="rptDepartments" runat="server"
                                    OnItemCommand="rptDepartments_ItemCommand">
                                    <ItemTemplate>
                                        <tr>
                                            <td>
                                                <%# Container.ItemIndex + 1 %>
                                            </td>
                                            <td class="font-bold">
                                                <%# Eval("DepartmentName") %>
                                            </td>
                                            <td>
                                                <%# Eval("Designation") %>
                                            </td>
                                            <td>
                                                <%# Eval("PrimaryReport") %>
                                            </td>
                                            <td>
                                                <%# Eval("SecondaryReport") %>
                                            </td>
                                            <td><span class="count-badge">
                                                    <%# If(IsDBNull(Eval("TotalCount")) OrElse
                                                        Trim(Eval("TotalCount").ToString())="" , "0" ,
                                                        Eval("TotalCount")) %>
                                                </span></td>
                                            <td
                                                style="display: flex; gap: 12px; align-items: center; border-bottom: none;">
                                                <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditDept"
                                                    CommandArgument='<%# Eval("Id") %>'
                                                    style="color: #4f46e5; text-decoration: none; font-weight: bold;">
                                                    <i class="fas fa-edit"></i> Edit
                                                </asp:LinkButton>
                                                <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteDept"
                                                    CommandArgument='<%# Eval("Id") %>'
                                                    Visible='<%# Convert.ToInt32(If(IsDBNull(Eval("TotalCount")) OrElse Trim(Eval("TotalCount").ToString())="", "0", Eval("TotalCount"))) = 0 %>'
                                                    style="color: #ef4444; text-decoration: none; font-weight: bold;"
                                                    OnClientClick="return confirm('Are you sure you want to delete this department?');">
                                                    <i class="fas fa-trash"></i> Delete
                                                </asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div id="divForm" class="form-container"
                    style="display:none; margin-top: 10px; width: 100%; box-sizing: border-box;">
                    <asp:HiddenField ID="hfEditDeptId" runat="server" Value="" />

                    <div class="registration-form">
                        <div class="form-group">
                            <asp:Label runat="server" Text="S.NO" CssClass="form-label"></asp:Label>
                            <asp:TextBox runat="server" ID="txtSno" CssClass="form-input" ReadOnly="true" />
                        </div>
                        <div class="form-group">
                            <asp:Label runat="server" Text="DEPARTMENT" CssClass="form-label"></asp:Label>
                            <asp:TextBox runat="server" ID="txtDepartment" CssClass="form-input"
                                placeholder="e.g. Finance" />
                        </div>

                        <div class="form-group full-width">
                            <asp:Label runat="server" Text="DESIGNATION" CssClass="form-label"></asp:Label>
                            <asp:TextBox runat="server" ID="txtDesignation" CssClass="form-input"
                                placeholder="e.g. Manager" />
                        </div>

                        <div class="form-group">
                            <asp:Label runat="server" Text="PRIMARY REPORT" CssClass="form-label"></asp:Label>
                            <asp:DropDownList runat="server" ID="ddlPrimaryReport" CssClass="form-input" />
                            <div style="display: flex; gap: 8px; margin-top: 8px;">
                                <asp:TextBox runat="server" ID="txtNewDesignation" CssClass="form-input"
                                    placeholder="Custom report..."
                                    style="flex: 1; padding: 6px 10px; font-size: 0.85rem;" />
                                <asp:LinkButton ID="btnAddDesignation" runat="server" OnClick="btnAddDesignation_Click"
                                    CssClass="btn-submit"
                                    style="padding: 6px 12px; border-radius: 6px; font-size: 0.85rem; display: flex; align-items: center; gap: 4px; width: auto; flex: none;">
                                    <i class="fas fa-plus"></i> Add
                                </asp:LinkButton>
                            </div>
                        </div>
                        <div class="form-group">
                            <asp:Label runat="server" Text="SECONDARY REPORT" CssClass="form-label"></asp:Label>
                            <asp:TextBox runat="server" ID="txtSecondaryReport" CssClass="form-input"
                                placeholder="e.g. Director" />
                        </div>
                    </div>

                    <div class="form-footer">
                        <asp:LinkButton ID="btnSaveDepartmentForm" runat="server" CssClass="btn-submit"
                            OnClick="btnSaveDepartmentForm_Click">
                            <i class="fas fa-save"></i> Save Department
                        </asp:LinkButton>
                    </div>
                </div>
            </asp:Panel>
        </asp:Panel>

        <script type="text/javascript">
            function showForm() {
                document.getElementById('divTable').style.display = 'none';
                document.getElementById('divForm').style.display = 'block';

                // Clear hidden field when adding new
                var hf = document.getElementById('<%= hfEditDeptId.ClientID %>');
                if (hf && !hf.value) {
                    // if it has value, we might be showing it from code-behind for Edit
                    // Wait, maybe we just want to clear it if called from the "Add Department" button directly.
                }

                // Hide Add Department and Settings Close buttons
                var btnAdd = document.getElementById('<%= lbtnAddDepartment.ClientID %>') || document.getElementById('MainContent_lbtnAddDepartment');
                if (btnAdd) btnAdd.style.display = 'none';

                var hlClose = document.getElementById('<%= hlClose.ClientID %>');
                if (hlClose) hlClose.style.display = 'none';

                // Show Form Close button
                document.getElementById('btnCloseForm').style.display = 'flex';
            }
            function closeForm() {
                document.getElementById('divTable').style.display = 'block';
                document.getElementById('divForm').style.display = 'none';

                // Show Add Department and Settings Close buttons again
                var btnAdd = document.getElementById('<%= lbtnAddDepartment.ClientID %>') || document.getElementById('MainContent_lbtnAddDepartment');
                if (btnAdd) btnAdd.style.display = 'flex';

                var hlClose = document.getElementById('<%= hlClose.ClientID %>');
                if (hlClose) hlClose.style.display = 'flex';

                // Hide Form Close button
                document.getElementById('btnCloseForm').style.display = 'none';
            }
        </script>
    </asp:Content>