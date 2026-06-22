<%@ Page Title="Missed Log Approvals" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false"
    CodeBehind="MissedApproval.aspx.vb" Inherits="AttendanceHRSoftware.MissedApproval" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="MainContent" Runat="Server">
        <style>
            .approval-container {
                padding: 0;
            }

            .approval-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 24px;
            }

            .approval-title {
                font-size: 1.5rem;
                font-weight: 700;
                color: #1e293b;
            }

            .card-table {
                background: #fff;
                border-radius: 12px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
                overflow: hidden;
                border: 1px solid #e2e8f0;
            }

            .table-custom {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
            }

            .table-custom th {
                background: #f8fafc;
                padding: 16px;
                font-size: 0.85rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #64748b;
                font-weight: 600;
                border-bottom: 1px solid #e2e8f0;
            }

            .table-custom td {
                padding: 16px;
                font-size: 0.95rem;
                color: #334155;
                border-bottom: 1px solid #e2e8f0;
                vertical-align: middle;
            }

            .table-custom tbody tr:hover {
                background: #f1f5f9;
            }

            .table-custom tbody tr:last-child td {
                border-bottom: none;
            }

            .emp-cell {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .avatar {
                width: 56px;
                height: 56px;
                border-radius: 50%;
                background: #f1f5f9;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: 700;
                color: #64748b;
                font-size: 1rem;
                overflow: hidden;
                border: 2px solid #fff;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
                flex-shrink: 0;
            }

            .avatar-img {
                width: 100%;
                height: 100%;
                object-fit: cover;
            }

            .emp-name {
                font-weight: 600;
                color: #0f172a;
            }

            .emp-id {
                font-size: 0.8rem;
                color: #64748b;
            }

            .btn-action {
                display: inline-flex;
                align-items: center;
                gap: 6px;
                padding: 6px 14px;
                border-radius: 6px;
                font-size: 0.85rem;
                font-weight: 600;
                border: none;
                cursor: pointer;
                transition: all 0.2s;
                text-decoration: none;
            }

            .btn-approve {
                background: #fff7ed;
                color: #ea580c;
                border: 1px solid #ffedd5;
            }

            .btn-approve:hover {
                background: #f97316;
                color: white;
                border-color: #f97316;
            }

            .btn-reject {
                background: #fef2f2;
                color: #dc2626;
                border: 1px solid #fecaca;
            }

            .btn-reject:hover {
                background: #ef4444;
                color: white;
                border-color: #ef4444;
            }

            .empty-state {
                padding: 48px 24px;
                text-align: center;
                color: #64748b;
            }

            .empty-state i {
                font-size: 3rem;
                color: #cbd5e1;
                margin-bottom: 16px;
            }

            .status-badge {
                display: inline-flex;
                align-items: center;
                gap: 6px;
                padding: 6px 12px;
                border-radius: 9999px;
                font-size: 0.75rem;
                font-weight: 700;
                text-transform: uppercase;
            }

            .status-pending {
                background: #fef3c7;
                color: #92400e;
            }

            .status-approved {
                background: #dcfce7;
                color: #166534;
            }

            .status-rejected {
                background: #fee2e2;
                color: #991b1b;
            }

            /* Multi-Level Modal Styles */
            .modal-overlay {
                position: fixed;
                inset: 0;
                background: rgba(15, 23, 42, 0.6);
                backdrop-filter: blur(8px);
                z-index: 9999;
                display: none;
                align-items: center;
                justify-content: center;
                padding: 20px;
                opacity: 0;
                transition: opacity 0.3s ease;
            }

            .modal-overlay.show {
                display: flex;
                opacity: 1;
            }

            .modal-content {
                background: rgba(255, 255, 255, 0.95);
                width: 100%;
                max-width: 500px;
                border-radius: 24px;
                box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
                overflow: hidden;
                border: 1px solid rgba(255, 255, 255, 0.3);
                transform: translateY(20px);
                transition: transform 0.3s ease;
            }

            .modal-overlay.show .modal-content {
                transform: translateY(0);
            }

            .summary-card {
                background: #f8fafc;
                border-radius: 16px;
                padding: 20px;
                border: 1px solid #f1f5f9;
                display: flex;
                flex-direction: column;
                gap: 15px;
            }

            .summary-item {
                display: flex;
                flex-direction: column;
                gap: 4px;
            }

            .summary-label {
                font-size: 0.75rem;
                font-weight: 700;
                color: #94a3b8;
                text-transform: uppercase;
                letter-spacing: 0.05em;
            }

            .summary-value {
                font-size: 0.95rem;
                font-weight: 600;
                color: #1e293b;
            }

            .status-banner {
                padding: 15px;
                border-radius: 12px;
                display: flex;
                align-items: center;
                gap: 12px;
                font-weight: 700;
                font-size: 1rem;
            }

            .status-banner-approved {
                background: #dcfce7;
                color: #166534;
            }

            .status-banner-rejected {
                background: #fee2e2;
                color: #991b1b;
            }

            .modal-head {
                padding: 24px;
                background: linear-gradient(135deg, #6366f1, #a855f7);
                color: white;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            .modal-head h3 {
                margin: 0;
                font-size: 1.1rem;
                font-weight: 700;
                letter-spacing: -0.01em;
            }

            .progress-badge {
                background: rgba(255, 255, 255, 0.2);
                padding: 4px 12px;
                border-radius: 99px;
                font-size: 0.75rem;
                font-weight: 700;
                backdrop-filter: blur(4px);
            }

            .modal-body {
                padding: 24px;
                display: flex;
                flex-direction: column;
                gap: 20px;
            }

            .approval-level {
                display: flex;
                align-items: center;
                justify-content: space-between;
                padding: 12px 16px;
                background: #f8fafc;
                border-radius: 16px;
                border: 1px solid #f1f5f9;
                transition: all 0.2s;
            }

            .approval-level:hover {
                background: #fff;
                border-color: #e2e8f0;
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.03);
            }

            .level-info {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .level-avatar {
                width: 52px;
                height: 52px;
                border-radius: 14px;
                display: flex;
                align-items: center;
                justify-content: center;
                color: white;
                font-weight: 700;
                font-size: 0.9rem;
            }

            .level-text {
                display: flex;
                flex-direction: column;
            }

            .level-label {
                font-size: 0.7rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #64748b;
                font-weight: 700;
                margin-bottom: 2px;
            }

            .level-name {
                font-size: 0.95rem;
                color: #1e293b;
                font-weight: 600;
            }

            .level-actions {
                display: flex;
                gap: 8px;
            }

            .btn-mini {
                padding: 6px 12px;
                border-radius: 8px;
                font-size: 0.75rem;
                font-weight: 700;
                border: none;
                cursor: pointer;
                transition: all 0.2s;
            }

            .btn-mini-accept {
                background: #dcfce7;
                color: #15803d;
            }

            .btn-mini-accept:hover {
                background: #15803d;
                color: white;
            }

            .btn-mini-reject {
                background: #fee2e2;
                color: #dc2626;
            }

            .btn-mini-reject:hover {
                background: #dc2626;
                color: white;
            }

            .modal-foot {
                padding: 16px 24px;
                background: #f8fafc;
                display: flex;
                justify-content: flex-end;
                border-top: 1px solid #f1f5f9;
            }

            .btn-mini-disabled {
                background: #f1f5f9;
                color: #94a3b8;
                cursor: not-allowed;
                opacity: 0.6;
            }

            .status-text {
                font-size: 0.75rem;
                font-weight: 500;
                margin-top: 4px;
                display: block;
            }

            .status-approved {
                color: #10b981;
            }

            .status-rejected {
                color: #ef4444;
            }

            .btn-close-modal {
                padding: 8px 20px;
                border-radius: 10px;
                background: white;
                border: 1px solid #e2e8f0;
                color: #64748b;
                font-weight: 600;
                font-size: 0.85rem;
                cursor: pointer;
            }

            /* Responsive Optimizations */
            .table-responsive {
                width: 100%;
                overflow-x: auto;
                -webkit-overflow-scrolling: touch;
            }

            @media (max-width: 768px) {
                .approval-container {
                    padding: 12px;
                }

                .approval-header {
                    flex-direction: column;
                    align-items: flex-start;
                    gap: 15px;
                    margin-bottom: 20px;
                    background: #fff;
                    padding: 20px;
                    border-radius: 12px;
                    box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
                }

                .approval-title {
                    font-size: 1.1rem;
                }

                .table-custom {
                    min-width: 850px;
                    /* Force scroll */
                }

                .table-custom th,
                .table-custom td {
                    padding: 12px 10px;
                    font-size: 0.85rem;
                }

                .emp-name {
                    font-size: 0.9rem;
                }

                .emp-id {
                    font-size: 0.75rem;
                }

                .modal-content {
                    width: 95%;
                    max-width: none;
                    margin: 0;
                    border-radius: 20px;
                }

                .modal-body {
                    padding: 15px;
                    gap: 12px;
                }

                .approval-level {
                    flex-direction: column;
                    align-items: flex-start;
                    gap: 12px;
                    padding: 15px;
                }

                .level-actions {
                    width: 100%;
                    justify-content: flex-end;
                }

                .btn-mini {
                    flex: 1;
                    text-align: center;
                    padding: 8px;
                }
            }

            /* Accordion Styles */
            .history-accordion {
                margin-top: 40px;
                border: 1px solid #e2e8f0;
                border-radius: 16px;
                overflow: hidden;
                background: #fff;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
            }

            .accordion-header {
                padding: 20px 24px;
                background: #f8fafc;
                display: flex;
                justify-content: space-between;
                align-items: center;
                cursor: pointer;
                transition: background 0.2s;
                user-select: none;
            }

            .accordion-header:hover {
                background: #f1f5f9;
            }

            .accordion-title-group {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .accordion-title-group i {
                color: #6366f1;
                font-size: 1.1rem;
            }

            .accordion-header h2 {
                margin: 0;
                font-size: 1.1rem;
                font-weight: 700;
                color: #1e293b;
            }

            .accordion-icon {
                transition: transform 0.3s ease;
                color: #94a3b8;
            }

            .history-accordion.open .accordion-icon {
                transform: rotate(180deg);
            }

            .accordion-content {
                display: none;
                border-top: 1px solid #f1f5f9;
            }

            .history-accordion.open .accordion-content {
                display: block;
            }

            .history-accordion.open .accordion-header {
                background: #fff;
            }

            /* Filter Bar Styling */
            .filter-card-custom {
                background: #fff;
                padding: 24px;
                border-radius: 16px;
                border: 1px solid #e2e8f0;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.02);
            }

            .filter-item {
                margin-bottom: 0;
            }

            .filter-item label {
                font-size: 0.7rem;
                font-weight: 800;
                color: #94a3b8;
                text-transform: uppercase;
                margin-bottom: 8px;
                display: block;
                letter-spacing: 0.5px;
            }

            .form-control-custom {
                width: 100%;
                padding: 10px 16px;
                border-radius: 10px;
                border: 1px solid #e2e8f0;
                font-size: 0.9rem;
                color: #1e293b;
                background: #f8fafc;
                transition: all 0.2s;
                height: 45px;
            }

            .form-control-custom:focus {
                border-color: #6366f1;
                outline: none;
                background: #fff;
                box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1);
            }

            .btn-reset-custom {
                height: 45px;
                border-radius: 10px;
                background: #f1f5f9;
                color: #64748b;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: 700;
                font-size: 0.85rem;
                border: none;
                transition: all 0.2s;
            }

            .btn-reset-custom:hover {
                background: #e2e8f0;
                color: #475569;
            }
        </style>

        <div class="container-fluid py-4">
            <div class="approval-header">
                <div style="display: flex; align-items: center; gap: 12px;">
                        <a href="Dashboard.aspx" style="color: #64748b; text-decoration: none; margin-right: 15px; font-size: 1.4rem; transition: color 0.2s;" onmouseover="this.style.color='#0f172a'" onmouseout="this.style.color='#64748b'" title="Go Back"><i class="fas fa-arrow-left"></i></a>
                    <h1 class="approval-title">Missed Log Approvals</h1>
                    </div>
            </div>

            <div class="card-table">
                <asp:UpdatePanel ID="upApprovals" runat="server" UpdateMode="Conditional">
                    <ContentTemplate>
                        <div class="table-responsive">
                            <asp:GridView ID="gvApprovals" runat="server" AutoGenerateColumns="False"
                                CssClass="table-custom" GridLines="None"
                                EmptyDataText="No pending missed log requests found." ShowHeaderWhenEmpty="True"
                                DataKeyNames="Id" OnRowCommand="gvApprovals_RowCommand">

                                <EmptyDataTemplate>
                                    <div class="empty-state">
                                        <i class="fas fa-check-circle"></i>
                                        <h3>All Caught Up!</h3>
                                        <p>There are no pending missed log entries to approve.</p>
                                    </div>
                                </EmptyDataTemplate>

                                <Columns>
                                    <asp:BoundField DataField="RequestNo" HeaderText="Req No"
                                        HeaderStyle-Width="120px" />
                                    <asp:TemplateField HeaderText="Employee">
                                        <ItemTemplate>
                                            <div class="emp-cell">
                                                <div class="avatar">
                                                    <%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not
                                                        String.IsNullOrEmpty(Eval("PhotoPath").ToString()), "<img src='"
                                                        & Eval("PhotoPath").ToString() & "' class='avatar-img' />" ,
                                                        If(Eval("EmployeeName") IsNot Nothing AndAlso
                                                        Eval("EmployeeName").ToString().Length> 0,
                                                        Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>
                                                </div>
                                                <div>
                                                    <div class="emp-name">
                                                        <%# Eval("EmployeeName") %>
                                                    </div>
                                                    <div class="emp-id">
                                                        <%# Eval("EmployeeId") %> | <%# Eval("Branch") %>
                                                    </div>
                                                </div>
                                            </div>
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Attendance Date">
                                        <ItemTemplate>
                                            <strong>
                                                <%# Convert.ToDateTime(Eval("AttendanceDate")).ToString("dd MMM yyyy")
                                                    %>
                                            </strong>
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:BoundField DataField="CurrentInTime" HeaderText="In Time" />

                                    <asp:TemplateField HeaderText="Missed Out Time">
                                        <ItemTemplate>
                                            <span style="color:#059669; font-weight:600;">
                                                <%# Eval("MissedOutTime") %>
                                            </span>
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:BoundField DataField="Reason" HeaderText="Reason" />

                                    <asp:TemplateField HeaderText="Requested On">
                                        <ItemTemplate>
                                            <span style="font-size: 0.85rem; color:#64748b;">
                                                <%# Convert.ToDateTime(Eval("RequestDate")).ToString("dd MMM yyyy hh:mm tt") %>
                                            </span>
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Action">
                                        <ItemTemplate>
                                            <div style="display:flex; gap:8px;">
                                                <asp:PlaceHolder ID="phButtons" runat="server"
                                                    Visible='<%# Eval("UserStatus").ToString() = "Pending" %>'>
                                                    <asp:LinkButton ID="btnApprove" runat="server"
                                                        CssClass="btn-action btn-approve" CommandName="ShowModal"
                                                        CommandArgument='<%# Eval("Id") %>'>
                                                        <i class="fas fa-check"></i> Approve
                                                    </asp:LinkButton>
                                                </asp:PlaceHolder>

                                                <asp:PlaceHolder ID="phStatus" runat="server"
                                                    Visible='<%# Eval("UserStatus").ToString() <> "Pending" %>'>
                                                    <div
                                                        class='status-badge status-<%# Eval("UserStatus").ToString().ToLower() %>'>
                                                        <i
                                                            class='fas <%# If(Eval("UserStatus").ToString() = "Approved", "fa-check-circle", "fa-times-circle") %>'></i>
                                                        <%# Eval("UserStatus") %>
                                                    </div>
                                                </asp:PlaceHolder>
                                            </div>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>

                        <div id="pag_approval_nav" style="display: flex; justify-content: flex-end; align-items: center; margin-top: 10px; margin-bottom: 20px;">
                <div style="display: flex; align-items: center; gap: 16px;">
                    <button onclick="changePage('approval', -1); return false;" id="btnPrev_approval" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #94a3b8; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-left"></i></button>
                    <span id="lblPage_approval" style="font-size: 0.95rem; font-weight: 600; color: #0f172a;">1 of 1</span>
                    <button onclick="changePage('approval', 1); return false;" id="btnNext_approval" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #0f172a; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-right"></i></button>
                </div>
            </div>
            <!-- Approval History Filters -->
            <div class="filter-card-custom mt-4 mb-3">
                <asp:UpdatePanel ID="upHistoryFilters" runat="server">
                    <ContentTemplate>
                        <div class="row g-3 align-items-end">
                            <div class="col-12 col-md-4">
                                <div class="filter-item">
                                    <label><i class="fas fa-search me-1"></i> Search Employee</label>
                                    <asp:TextBox ID="txtSearchHistory" runat="server" CssClass="form-control-custom"
                                        placeholder="Search name, ID or req..." AutoPostBack="true"
                                        OnTextChanged="FilterHistory_Changed"></asp:TextBox>
                                </div>
                            </div>
                            <div class="col-12 col-md-3">
                                <div class="filter-item">
                                    <label><i class="fas fa-calendar-alt me-1"></i> Attendance Date</label>
                                    <asp:TextBox ID="txtDateFilter" runat="server" TextMode="Date"
                                        CssClass="form-control-custom" AutoPostBack="true"
                                        OnTextChanged="FilterHistory_Changed"></asp:TextBox>
                                </div>
                            </div>
                            <div class="col-12 col-md-3">
                                <div class="filter-item">
                                    <label><i class="fas fa-filter me-1"></i> Status</label>
                                    <asp:DropDownList ID="ddlStatusFilter" runat="server" CssClass="form-control-custom"
                                        AutoPostBack="true" OnSelectedIndexChanged="FilterHistory_Changed">
                                        <asp:ListItem Text="All History" Value="" />
                                        <asp:ListItem Text="Approved" Value="Approved" />
                                        <asp:ListItem Text="Rejected" Value="Rejected" />
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="col-12 col-md-2">
                                <div class="filter-item">
                                    <asp:LinkButton ID="btnClearFilter" runat="server" CssClass="btn-reset-custom w-100"
                                        OnClick="btnClearFilter_Click">
                                        <i class="fas fa-undo me-2"></i> Reset
                                    </asp:LinkButton>
                                </div>
                            </div>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>

            <div style="display: flex; justify-content: flex-end; margin-bottom: 15px;">
                <div class="d-flex gap-3" style="align-items: stretch;">
                    <div id="pag_history_rows" style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 4px 12px;">
                            <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                            <select onchange="changeRowsPerPage('history', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                                <option value="5">5</option>
                                <option value="10" selected>10</option>
                                <option value="25">25</option>
                                <option value="50">50</option>
                            </select>
                        </div>
                    <div class="stat-item" style="background: #eef2ff; border: 1px solid #c7d2fe; padding: 4px 12px; border-radius: 8px; text-align: center; min-width: 120px; display: flex; flex-direction: column; justify-content: center;">
                            <div style="font-size: 0.65rem; font-weight: 800; color: #3730a3; text-transform: uppercase;">Total Approved</div>
                            <div style="font-size: 1.1rem; font-weight: 800; color: #312e81;" id="lblHistoryTotalCount">0</div>
                        </div>
                </div>
            </div>
            <div class="history-accordion" id="historyAccordion">
                <div class="accordion-header" onclick="toggleHistory()">
                    <div class="accordion-title-group">
                        <i class="fas fa-history"></i>
                        <h2>Approval History</h2>
                    </div>
                    
                    <i class="fas fa-chevron-down accordion-icon"></i>
                </div>
                <div class="accordion-content">
                    <div class="card-table" style="border: none; box-shadow: none; border-radius: 0;">
                        <asp:UpdatePanel ID="upHistory" runat="server" UpdateMode="Conditional">
                            <Triggers>
                                <asp:AsyncPostBackTrigger ControlID="txtSearchHistory" EventName="TextChanged" />
                                <asp:AsyncPostBackTrigger ControlID="txtDateFilter" EventName="TextChanged" />
                                <asp:AsyncPostBackTrigger ControlID="ddlStatusFilter"
                                    EventName="SelectedIndexChanged" />
                                <asp:AsyncPostBackTrigger ControlID="btnClearFilter" EventName="Click" />
                            </Triggers>
                            <ContentTemplate>
                                <div class="table-responsive">
                                    <asp:GridView ID="gvApprovalHistory" runat="server" AutoGenerateColumns="False"
                                        CssClass="table-custom" GridLines="None"
                                        EmptyDataText="No processed requests found." ShowHeaderWhenEmpty="True"
                                        DataKeyNames="Id" OnRowCommand="gvApprovals_RowCommand">

                                        <EmptyDataTemplate>
                                            <div class="empty-state">
                                                <i class="fas fa-history"></i>
                                                <h3>No History Yet</h3>
                                                <p>Your processed requests will appear here once you approve or reject
                                                    them.</p>
                                            </div>
                                        </EmptyDataTemplate>

                                        <Columns>
                                            <asp:BoundField DataField="RequestNo" HeaderText="Req No"
                                                HeaderStyle-Width="120px" />
                                            <asp:TemplateField HeaderText="Employee">
                                                <ItemTemplate>
                                                    <div class="emp-cell">
                                                        <div class="avatar">
                                                            <%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not
                                                                String.IsNullOrEmpty(Eval("PhotoPath").ToString()), "<img src='"
                                                                & Eval("PhotoPath").ToString()
                                                                & "' class='avatar-img' />" , If(Eval("EmployeeName")
                                                                IsNot Nothing AndAlso
                                                                Eval("EmployeeName").ToString().Length> 0,
                                                                Eval("EmployeeName").ToString().Substring(0, 1), "E"))
                                                                %>
                                                        </div>
                                                        <div>
                                                            <div class="emp-name">
                                                                <%# Eval("EmployeeName") %>
                                                            </div>
                                                            <div class="emp-id">
                                                                <%# Eval("EmployeeId") %> | <%# Eval("Branch") %>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </ItemTemplate>
                                            </asp:TemplateField>

                                            <asp:TemplateField HeaderText="Attendance Date">
                                                <ItemTemplate>
                                                    <strong>
                                                        <%# Convert.ToDateTime(Eval("AttendanceDate")).ToString("dd MMM yyyy") %>
                                                    </strong>
                                                </ItemTemplate>
                                            </asp:TemplateField>

                                            <asp:BoundField DataField="CurrentInTime" HeaderText="In Time" />

                                            <asp:TemplateField HeaderText="Missed Out Time">
                                                <ItemTemplate>
                                                    <span style="color:#059669; font-weight:600;">
                                                        <%# Eval("MissedOutTime") %>
                                                    </span>
                                                </ItemTemplate>
                                            </asp:TemplateField>

                                            <asp:BoundField DataField="Reason" HeaderText="Reason" />

                                            <asp:TemplateField HeaderText="Requested On">
                                                <ItemTemplate>
                                                    <span style="font-size: 0.85rem; color:#64748b;">
                                                        <%# Convert.ToDateTime(Eval("RequestDate")).ToString("dd MMM yyyy hh:mm tt") %>
                                                    </span>
                                                </ItemTemplate>
                                            </asp:TemplateField>

                                            <asp:TemplateField HeaderText="Processed by">
                                                <ItemTemplate>
                                                    <div style="font-size: 0.85rem; color:#0f172a; font-weight:600;">
                                                        <%# Eval("ProcessedBy") %>
                                                    </div>
                                                    <div style="font-size: 0.75rem; color:#64748b;">
                                                        <%# Eval("ProcessedAt") %>
                                                    </div>
                                                </ItemTemplate>
                                            </asp:TemplateField>

                                            <asp:TemplateField HeaderText="Status">
                                                <ItemTemplate>
                                                    <div
                                                        class='status-badge status-<%# Eval("UserStatus").ToString().ToLower() %>'>
                                                        <i
                                                            class='fas <%# If(Eval("UserStatus").ToString() = "Approved", "fa-check-circle", "fa-times-circle") %>'></i>
                                                        <%# Eval("UserStatus") %>
                                                    </div>
                                                </ItemTemplate>
                                            </asp:TemplateField>

                                            <asp:TemplateField HeaderText="Action">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="btnViewDetails" runat="server"
                                                        CssClass="btn-action"
                                                        style="background:#f8fafc; color:#64748b; border:1px solid #e2e8f0;"
                                                        CommandName="ShowModal" CommandArgument='<%# Eval("Id") %>'>
                                                        <i class="fas fa-eye"></i> View
                                                    </asp:LinkButton>
                                                </ItemTemplate>
                                            </asp:TemplateField>
                                        </Columns>
                                    </asp:GridView>
                                </div>
                            </ContentTemplate>
                        </asp:UpdatePanel>
                    </div>
                </div>
            </div>

        </div>

        <!-- Multi-Level Approval Modal -->
        <asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Conditional">
            <ContentTemplate>
                <asp:HiddenField ID="hfSelectedLogId" runat="server" />
                <asp:Panel ID="pnlApprovalModal" runat="server" CssClass="modal-overlay" style="display:none;">
                    <div class="modal-content">
                        <div class="modal-head">
                            <asp:Label ID="lblModalTitle" runat="server" Text="Request Details"
                                style="font-size: 1.1rem; font-weight: 700;" />
                            <asp:Label ID="lblProgress" runat="server" CssClass="progress-badge"
                                Text="0 / 5 STEPS COMPLETED" />
                        </div>
                        <div class="modal-body">
                            <!-- SUMMARY VIEW (For processed logs) -->
                            <asp:Panel ID="pnlSummaryView" runat="server" Visible="false">
                                <div class="summary-card">
                                    <div class="status-banner" id="divStatusBanner" runat="server">
                                        <i class="fas fa-check-circle" id="iStatusIcon" runat="server"></i>
                                        <asp:Label ID="lblFinalStatusText" runat="server" Text="APPROVED" />
                                    </div>

                                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                                        <div class="summary-item">
                                            <span class="summary-label">Attendance Date</span>
                                            <asp:Label ID="lblSummaryDate" runat="server" CssClass="summary-value" />
                                        </div>
                                        <div class="summary-item">
                                            <span class="summary-label">Request No</span>
                                            <asp:Label ID="lblSummaryReqNo" runat="server" CssClass="summary-value" />
                                        </div>
                                    </div>

                                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                                        <div class="summary-item">
                                            <span class="summary-label">Original In Time</span>
                                            <asp:Label ID="lblSummaryIn" runat="server" CssClass="summary-value" />
                                        </div>
                                        <div class="summary-item">
                                            <span class="summary-label">Missed Out Time</span>
                                            <asp:Label ID="lblSummaryOut" runat="server" CssClass="summary-value"
                                                style="color:#059669;" />
                                        </div>
                                    </div>

                                    <div class="summary-item">
                                        <span class="summary-label">Reason for Missed Log</span>
                                        <asp:Label ID="lblSummaryReason" runat="server" CssClass="summary-value"
                                            style="font-weight:500;" />
                                    </div>

                                    <div class="summary-item" style="border-top:1px dashed #e2e8f0; padding-top:15px;">
                                        <span class="summary-label">Processed By</span>
                                        <asp:Label ID="lblSummaryProcessedBy" runat="server" CssClass="summary-value" />
                                        <asp:Label ID="lblSummaryProcessedAt" runat="server"
                                            style="font-size:0.8rem; color:#64748b;" />
                                    </div>
                                </div>
                            </asp:Panel>

                            <!-- INTERACTIVE APPROVAL VIEW (For pending logs) -->
                            <asp:Panel ID="pnlApprovalFlow" runat="server">
                                <!-- Level 1: Peter -->
                                <div class="approval-level">
                                    <div class="level-info">
                                        <asp:Panel ID="pnlLevel1Status" runat="server" CssClass="level-avatar"
                                            style="background: #3b82f6;">M</asp:Panel>
                                        <div class="level-text">
                                            <span class="level-label">Primary Report</span>
                                            <span class="level-name">manager</span>
                                            <asp:Label ID="lblStatusL1" runat="server" CssClass="status-text"
                                                Visible="false" />
                                        </div>
                                    </div>
                                    <div class="level-actions">
                                        <asp:LinkButton ID="btnAcceptL1" runat="server" CommandName="AcceptL1"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-accept">Accept
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnRejectL1" runat="server" CommandName="RejectL1"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-reject">Reject
                                        </asp:LinkButton>
                                    </div>
                                </div>

                                <!-- Level 2: HR Manager -->
                                <div class="approval-level">
                                    <div class="level-info">
                                        <asp:Panel ID="pnlLevel2Status" runat="server" CssClass="level-avatar"
                                            style="background: #ec4899;">H</asp:Panel>
                                        <div class="level-text">
                                            <span class="level-label">Secondary Report</span>
                                            <span class="level-name">HRFDYL</span>
                                            <asp:Label ID="lblStatusL2" runat="server" CssClass="status-text"
                                                Visible="false" />
                                        </div>
                                    </div>
                                    <div class="level-actions">
                                        <asp:LinkButton ID="btnAcceptL2" runat="server" CommandName="AcceptL2"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-accept">Accept
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnRejectL2" runat="server" CommandName="RejectL2"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-reject">Reject
                                        </asp:LinkButton>
                                    </div>
                                </div>

                                <!-- Level 3: Divya (MD) -->
                                <div class="approval-level">
                                    <div class="level-info">
                                        <asp:Panel ID="pnlLevel3Status" runat="server" CssClass="level-avatar"
                                            style="background: #8b5cf6;">D</asp:Panel>
                                        <div class="level-text">
                                            <span class="level-label">Management Approval</span>
                                            <span class="level-name">divya28k (MD)</span>
                                            <asp:Label ID="lblStatusL3" runat="server" CssClass="status-text"
                                                Visible="false" />
                                        </div>
                                    </div>
                                    <div class="level-actions">
                                        <asp:LinkButton ID="btnAcceptL3" runat="server" CommandName="AcceptL3"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-accept">Accept
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnRejectL3" runat="server" CommandName="RejectL3"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-reject">Reject
                                        </asp:LinkButton>
                                    </div>
                                </div>

                                <!-- Level 4: Gopal (MD) -->
                                <div class="approval-level">
                                    <div class="level-info">
                                        <asp:Panel ID="pnlLevel4Status" runat="server" CssClass="level-avatar"
                                            style="background: #f59e0b;">G</asp:Panel>
                                        <div class="level-text">
                                            <span class="level-label">Executive Approval</span>
                                            <span class="level-name">Gopal28k (MD)</span>
                                            <asp:Label ID="lblStatusL4" runat="server" CssClass="status-text"
                                                Visible="false" />
                                        </div>
                                    </div>
                                    <div class="level-actions">
                                        <asp:LinkButton ID="btnAcceptL4" runat="server" CommandName="AcceptL4"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-accept">Accept
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnRejectL4" runat="server" CommandName="RejectL4"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-reject">Reject
                                        </asp:LinkButton>
                                    </div>
                                </div>

                                <!-- Level 5: Raja (Department Head) -->
                                <div class="approval-level">
                                    <div class="level-info">
                                        <asp:Panel ID="pnlLevel5Status" runat="server" CssClass="level-avatar"
                                            style="background: #10b981;">R</asp:Panel>
                                        <div class="level-text">
                                            <span class="level-label">HOD Approval</span>
                                            <span class="level-name">Rajafdyl (Department Head)</span>
                                            <asp:Label ID="lblStatusL5" runat="server" CssClass="status-text"
                                                Visible="false" />
                                        </div>
                                    </div>
                                    <div class="level-actions">
                                        <asp:LinkButton ID="btnAcceptL5" runat="server" CommandName="AcceptL5"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-accept">Accept
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnRejectL5" runat="server" CommandName="RejectL5"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-reject">Reject
                                        </asp:LinkButton>
                                    </div>
                                </div>
                            </asp:Panel>
                        </div>
                        <div class="modal-foot">
                            <asp:LinkButton ID="btnCloseModal" runat="server" CssClass="btn-close-modal"
                                OnClick="btnCloseModal_Click">Close</asp:LinkButton>
                        </div>

                    </div>
                </asp:Panel>
            </ContentTemplate>
        </asp:UpdatePanel>

        <script>
            function showApprovalModal() {
                const modal = document.getElementById('<%= pnlApprovalModal.ClientID %>');
                if (!modal) return;
                modal.style.display = 'flex';
                setTimeout(() => {
                    modal.classList.add('show');
                }, 10);
            }

            function closeApprovalModal() {
                const modal = document.getElementById('<%= pnlApprovalModal.ClientID %>');
                if (!modal) return;
                modal.classList.remove('show');
                setTimeout(() => {
                    modal.style.display = 'none';
                }, 300);
            }
            function toggleHistory() {
                const acc = document.getElementById('historyAccordion');
                acc.classList.toggle('open');
                
            }
        </script>
    </asp:Content>