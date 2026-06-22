<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="PermissionLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.PermissionLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        <link rel="stylesheet" href="Content/PermissionLedger.css?v=<%= DateTime.Now.Ticks %>">
        <style>
            .header-icon-container {
                width: 44px;
                height: 44px;
                background: #ede9fe;
                border-radius: 12px;
                display: flex;
                align-items: center;
                justify-content: center;
                color: #7c3aed;
            }

            .header-info-group {
                display: flex;
                align-items: flex-start;
                gap: 16px;
            }

            .metric-cards-row {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
                gap: 16px;
                margin-bottom: 24px;
            }

            .metric-card {
                background: white;
                border-radius: 20px;
                padding: 20px;
                border: 1px solid #f1f5f9;
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.02);
                display: flex;
                align-items: center;
                gap: 16px;
            }

            .metric-icon {
                width: 40px;
                height: 40px;
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.2rem;
            }

            .metric-data {
                display: flex;
                flex-direction: column;
            }

            .metric-label {
                font-size: 0.75rem;
                color: #64748b;
                font-weight: 600;
                margin-bottom: 4px;
            }

            .metric-value {
                font-size: 1.1rem;
                font-weight: 800;
                color: #1e293b;
            }

            .metric-sub {
                font-size: 0.7rem;
                color: #94a3b8;
                font-weight: 500;
            }

            /* Table Styling Updates */
            .ledger-card {
                background: white;
                border-radius: 16px;
                overflow: hidden;
            }

            .table-header-group {
                display: flex;
                justify-content: space-between;
                align-items: center;
                padding: 16px 24px;
                border-bottom: 1px solid #f1f5f9;
            }

            .search-box {
                position: relative;
                width: 300px;
            }

            .search-box input {
                width: 100%;
                padding: 10px 16px 10px 40px;
                border: 1px solid #e2e8f0;
                border-radius: 12px;
                font-size: 0.85rem;
                outline: none;
                transition: 0.2s;
            }

            .search-box input:focus {
                border-color: #7c3aed;
                box-shadow: 0 0 0 3px rgba(124, 58, 237, 0.1);
            }

            .search-box i {
                position: absolute;
                left: 14px;
                top: 50%;
                transform: translateY(-50%);
                color: #94a3b8;
                font-size: 0.9rem;
            }

            .table-actions {
                display: flex;
                gap: 10px;
            }

            .action-btn-styled {
                padding: 8px 16px;
                border-radius: 10px;
                font-size: 0.85rem;
                font-weight: 600;
                display: flex;
                align-items: center;
                gap: 8px;
                border: 1px solid #e2e8f0;
                background: white;
                color: #475569;
                transition: 0.2s;
                cursor: pointer;
            }

            .action-btn-styled:hover {
                background: #f8fafc;
                border-color: #cbd5e1;
            }

            .action-btn-styled.purple {
                background: #7c3aed;
                color: white;
                border: none;
            }

            .action-btn-styled.purple:hover {
                background: #6d28d9;
                text-decoration: none;
                color: white;
            }

            .badge-req {
                font-size: 0.75rem;
                padding: 2px 8px;
                border-radius: 9999px;
                font-weight: 600;
                background: #f1f5f9;
                color: #475569;
            }

            .table-custom th {
                white-space: nowrap;
            }

            .admin-avatar-sm {
                width: 24px;
                height: 24px;
                border-radius: 50%;
                background: #00a67d;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 11px;
                font-weight: bold;
                color: white;
            }

            .admin-name {
                font-weight: 600;
                font-size: 0.85rem;
                color: #1e293b;
                line-height: 1.2;
            }

            .admin-designation {
                font-size: 0.7rem;
                color: #64748b;
                font-weight: 500;
            }

            .approval-date {
                font-size: 0.75rem;
                color: #94a3b8;
                margin-left: 30px;
                display: block;
            }

            .custom-chk input {
                width: 1.2rem;
                height: 1.2rem;
                cursor: pointer;
            }

            .custom-chk label {
                cursor: pointer;
                font-weight: 600;
                color: #475569;
                font-size: 0.9rem;
            }

            /* Dark Slate Table Header Theme */
            #LedgerTable thead {
                background: #EEF2FF !important;
            }

            #LedgerTable th {
                position: relative;
                color: #1e293b !important;
                font-weight: 600 !important;
            }

            #LedgerTable th span {
                color: #1e293b !important;
            }

            #LedgerTable .filter-trigger {
                color: #64748b !important;
            }

            #LedgerTable .filter-trigger:hover {
                color: #1e293b !important;
                background: rgba(255, 255, 255, 0.15) !important;
            }

            /* Resizer Styles */
            .resizer {
                position: absolute;
                top: 25%;
                right: 0;
                width: 6px;
                cursor: col-resize;
                user-select: none;
                height: 50%;
                z-index: 10;
                border-right: 2px solid #cbd5e1;
                transition: border-color 0.2s, height 0.2s, top 0.2s;
            }

            .resizer:hover, .resizing {
                border-right: 3px solid #7c3aed;
                height: 100%;
                top: 0;
            }

            .noselect {
                user-select: none;
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4">
            <!-- Page Header -->
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                                        <a href="Attendance.aspx" style="color:#64748b; text-decoration:none; margin-right:12px; font-size:1.25rem; display:inline-flex; align-items:center; justify-content:center; width:36px; height:36px; border-radius:10px; transition:all .2s;" onmouseover="this.style.color='#0f172a';this.style.background='#f1f5f9';" onmouseout="this.style.color='#64748b';this.style.background='transparent';" title="Back to Attendance">
                        <i class="fas fa-arrow-left"></i>
                    </a><div class="header-icon-container">
                        <i class="fas fa-user-clock"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1">Permission Ledger</h1>
                        <p class="header-desc">Track short leaves and permissions.</p>
                    </div>
                </div>
                <div class="filter-group shadow-none border">
                    <div class="d-flex align-items-center gap-2">
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                            <asp:DropDownList ID="ddlEmployeesFilter" runat="server"
                                CssClass="filter-input py-2 border-0 bg-transparent" AutoPostBack="True"
                                OnSelectedIndexChanged="Filter_Changed">
                                <asp:ListItem Text="All Employees" Value="All"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                            <asp:TextBox ID="txtStartDateFilter" runat="server"
                                CssClass="filter-input date-filter py-2 border-0 bg-transparent" placeholder="From Date"
                                AutoPostBack="True" OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                            <asp:TextBox ID="txtEndDateFilter" runat="server"
                                CssClass="filter-input date-filter py-2 border-0 bg-transparent" placeholder="To Date"
                                AutoPostBack="True" OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <asp:LinkButton ID="btnAddPermission" runat="server" CssClass="action-btn-styled purple ms-2"
                            OnClientClick="openModal(false); return false;">
                            <i class="fas fa-plus"></i> Add Permission
                        </asp:LinkButton>
                    </div>
                </div>
            </div>

            <!-- Metric Cards Section -->
            <div class="metric-cards-row">
                <div class="metric-card">
                    <div class="metric-icon" style="background: #f1f0ff; color: #7c3aed;">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Records</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litTotalRecords" runat="server" Text="0"></asp:Literal>
                        </div>
                        <span class="metric-sub">Permissions found</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #e9fdf6; color: #10b981;">
                        <i class="fas fa-calendar-alt"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Date Range</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litDateRange" runat="server" Text="0 Days"></asp:Literal>
                        </div>
                        <span class="metric-sub">
                            <asp:Literal ID="litDateRangeSub" runat="server" Text="-"></asp:Literal>
                        </span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fff9f0; color: #f59e0b;">
                        <i class="fas fa-hourglass-start"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Avg. Hours</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litAvgHours" runat="server" Text="0"></asp:Literal>
                        </div>
                        <span class="metric-sub">Average logged</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #f0f9ff; color: #0ea5e9;">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Hours</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litTotalHours" runat="server" Text="0"></asp:Literal>
                        </div>
                        <span class="metric-sub">Total time out</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fef2f2; color: #ef4444;">
                        <i class="fas fa-minus-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Deduction Hours</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litTotalDeduction" runat="server" Text="0"></asp:Literal>
                        </div>
                        <span class="metric-sub">Salary deduction</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #effef5; color: #22c55e;">
                        <i class="fas fa-hand-holding-heart"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">CL Hours</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litTotalCL" runat="server" Text="0"></asp:Literal> hr
                        </div>
                        <span class="metric-sub">Free permissions</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #effef5; color: #22c55e;">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Approved</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litApprovedCount" runat="server" Text="0"></asp:Literal>
                        </div>
                        <span class="metric-sub">This period</span>
                    </div>
                </div>
            </div>

            <!-- Ledger Table -->
            <div class="ledger-card border-0 shadow-sm">
                <div class="ledger-table-controls d-flex justify-content-between align-items-center mb-0 px-3 py-3 border-bottom"><span class="text-muted small fw-medium">Showing 1 of 1 records</span><div class="d-flex align-items-center gap-2"><span class="small text-muted fw-bold">Rows:</span><select class="bg-white px-3 py-2 rounded-3 shadow-sm border border-light" style="width:90px;"><option>5</option><option selected>10</option><option>25</option><option>50</option><option>100</option></select></div></div>
                <div class="table-responsive">
                    <table id="LedgerTable" class="w-100">
                        <thead style="background: #EEF2FF;">
                            <tr>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REQ NO</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqNo')"></i>
                                        <div id="filterReqNo" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Req No..." onkeyup="filterLedgerTable(this, 0)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default; text-align: left;">
                                    <div class="col-filter-container">
                                        <span>EMPLOYEE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmp')"></i>
                                        <div id="filterEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerTable(this, 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>DATE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                                        <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Date..." onkeyup="filterLedgerTable(this, 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REASON</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReason')"></i>
                                        <div id="filterReason" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Reason..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>DETAILS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDetails')"></i>
                                        <div id="filterDetails" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Details..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>HOURS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHours')"></i>
                                        <div id="filterHours" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Hours..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>CL</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterCL')"></i>
                                        <div id="filterCL" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search CL..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>DEDUCTION</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDeduction')"></i>
                                        <div id="filterDeduction" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Deduction..." onkeyup="filterLedgerTable(this, 7)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>TOTAL HOURS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterTotalHours')"></i>
                                        <div id="filterTotalHours" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Total..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REQUESTED ON</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqOn')"></i>
                                        <div id="filterReqOn" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Requested..." onkeyup="filterLedgerTable(this, 9)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>APPROVED BY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppBy')"></i>
                                        <div id="filterAppBy" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Approver..." onkeyup="filterLedgerTable(this, 10)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default; position: relative;">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>ACTIONS</span>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                        <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                            <div class="customize-header">
                                                <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                            </div>
                                            <div class="customize-body">
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(0, this.checked)" />
                                                    <span>REQ NO</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(1, this.checked)" />
                                                    <span>EMPLOYEE</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(2, this.checked)" />
                                                    <span>DATE</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(3, this.checked)" />
                                                    <span>REASON</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                    <span>DETAILS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>HOURS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>CL</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                    <span>DEDUCTION</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                    <span>TOTAL HOURS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(9, this.checked)" />
                                                    <span>REQUESTED ON</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(10, this.checked)" />
                                                    <span>APPROVED BY</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody id="permTableBody">
                            <asp:Repeater ID="rpPermissions" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td>
                                            <span class="badge-req">
                                                <%# Eval("RequestNo") %>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="employee-profile">
                                                <div class="avatar">
                                                    <%# GetAvatarMarkup(Eval("PhotoPath"), Eval("EmployeeName")) %>
                                                </div>
                                                <div class="employee-info">
                                                    <span class="employee-name">
                                                        <%# Eval("EmployeeName") %>
                                                    </span>
                                                    <span class="employee-role">
                                                        <%# Eval("EmployeeRole") %>
                                                    </span>
                                                </div>
                                            </div>
                                        </td>
                                        <td class="center-col">
                                            <%# Eval("PermissionDate") %>
                                        </td>
                                        <td><span class="reason-val">
                                                <%# Eval("Reason") %>
                                            </span></td>
                                        <td><span class="reason-val">
                                                <%# Eval("Details") %>
                                            </span></td>
                                        <td class="center-col"><span class="hours-val">
                                                <%# Eval("Hours") %>
                                            </span></td>
                                        <td class="center-col">
                                            <span class='<%# If(Not String.IsNullOrEmpty(Eval("CLApplied").ToString()) AndAlso Eval("CLApplied").ToString() <> "0", "hours-val fw-bold text-success", "text-muted") %>'>
                                                <%# If(Not String.IsNullOrEmpty(Eval("CLApplied").ToString()) AndAlso Eval("CLApplied").ToString() <> "0", Eval("CLApplied") & " hr", "-") %>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="d-flex flex-column align-items-center">
                                                <span class="fw-bold <%# If(Eval("IsDeduction") AndAlso Eval("DeductionAmount").ToString() <> "0.00", "text-danger", "text-muted opacity-50") %>" style="font-size: 0.9rem;">
                                                    <%# If(Eval("DeductionAmount").ToString() <> "0.00", "&#8377; " & Eval("DeductionAmount"), "-") %>
                                                </span>
                                                <div style="display: none;">
                                                    <asp:CheckBox ID="chkDeduction" runat="server"
                                                        Checked='<%# Eval("IsDeduction") %>' AutoPostBack="True"
                                                        OnCheckedChanged="chkDeduction_CheckedChanged" />
                                                    <asp:HiddenField ID="hfAttDate" runat="server"
                                                        Value='<%# Eval("PermissionDate") %>' />
                                                    <asp:HiddenField ID="hfEmpId" runat="server"
                                                        Value='<%# Eval("EmployeeId") %>' />
                                                </div>
                                            </div>
                                        </td>
                                        <td class="center-col">
                                            <span class="hours-val fw-bold" style="color:#1e293b;">
                                                <%# Eval("TotalHoursDuration") %> hr
                                            </span>
                                        </td>
                                        <td>
                                            <span style="font-size: 0.85rem; color:#64748b;">
                                                <%# Eval("RequestedOn") %>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="approved-by-container">
                                                <div
                                                    style="display: flex; align-items: center; gap: 6px; margin-bottom: 2px;">
                                                    <div class="admin-avatar-sm">
                                                        <%# If(Eval("ApprovedBy").ToString() <> "-",
                                                            Left(Eval("ApprovedBy").ToString(), 1).ToUpper(), "-") %>
                                                    </div>
                                                    <div style="display:flex; flex-direction:column;">
                                                        <span class="admin-name" style="text-align: left;">
                                                            <%# Eval("ApprovedBy") %>
                                                        </span>
                                                        <span class="admin-designation" style="text-align: left;">
                                                            <%# Eval("ApprovedByDesignation") %>
                                                        </span>
                                                    </div>
                                                </div>
                                                <span class="approval-date" style="text-align: left;">
                                                    <%# Eval("ApprovedAt") %>
                                                </span>
                                            </div>
                                        </td>
                                        <td>
                                            <asp:Button ID="BtnViewRow" runat="server" CssClass="action-btn"
                                                Text="&#128065;"
                                                CommandArgument='<%# Eval("EmployeeId") & ";" & Eval("PermissionDate") %>'
                                                OnClick="BtnViewRow_Click" />
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                        <tfoot
                            style="background: #f8fafc; border-top: 2px solid #e2e8f0; font-weight: 800; color: #1e293b; font-size: 0.9rem;">
                            <tr>
                                <td style="padding: 12px;"></td>
                                <td style="padding: 12px;"></td>
                                <td style="padding: 12px;"></td>
                                <td style="padding: 12px;"></td>
                                <td style="padding: 12px;"></td>
                                <td style="text-align: right; padding: 12px 20px;">TOTAL SUMMARY :</td>
                                <td style="padding: 12px;"></td>
                                <td class="center-col" style="padding: 12px; color: #ef4444;">
                                    Total: <asp:Literal ID="litTableTotalDeduction" runat="server">0</asp:Literal>
                                </td>
                                <td class="center-col" style="padding: 12px; color: #0ea5e9;">
                                    <asp:Literal ID="litTableTotalHours" runat="server">0</asp:Literal> hr
                                </td>
                                <td style="padding: 12px;"></td>
                                <td style="padding: 12px;"></td>
                                <td style="padding: 12px;"></td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </div>

            <!-- Pagination Section -->
            <div class="mt-4 px-2 d-flex justify-content-end align-items-center">
                <div class="d-flex align-items-center gap-3">
                    <div class="d-flex gap-2">
                        <button class="btn btn-sm bg-white shadow-sm border border-light px-3 py-2 rounded-3"><i
                                class="fas fa-chevron-left small text-muted"></i></button>
                        <button class="btn btn-sm text-white shadow-sm px-3 py-2 rounded-3"
                            style="background: #7c3aed; font-weight: 600;">1</button>
                        <button class="btn btn-sm bg-white shadow-sm border border-light px-3 py-2 rounded-3"><i
                                class="fas fa-chevron-right small text-muted"></i></button>
                    </div>
                </div>
            </div>
        </div>

        <div class="modal-overlay" id="modalOverlayDiv" runat="server" style="display: none;">
            <div class="modal-box">
                <div class="modal-header">
                    <h2 id="modalTitle">Add Permission Entry</h2>
                    <p id="modalSubTitle">Record a short leave or permission.</p>
                </div>
                <div class="modal-body">
                    <div class="form-group">
                        <asp:Label ID="lblEmployeeModal" runat="server" Text="Employee" CssClass="form-label">
                        </asp:Label>
                        <asp:DropDownList ID="employeeSelect" runat="server" CssClass="form-control">
                            <asp:ListItem Text="Select Employee" Value="" Disabled="True" Selected="True">
                            </asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblDateModal" runat="server" Text="Date" CssClass="form-label"></asp:Label>
                        <asp:TextBox ID="permDate" runat="server" TextMode="Date" CssClass="form-control"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblHoursModal" runat="server" Text="Hours" CssClass="form-label"></asp:Label>
                        <asp:TextBox ID="permHours" runat="server" TextMode="Number" CssClass="form-control"
                            placeholder="1"></asp:TextBox>
                    </div>
                    <div class="form-group" style="display: flex; align-items: center; gap: 10px; padding: 10px 0;">
                        <asp:CheckBox ID="chkDeductSalary" runat="server" Text=" Mark as Salary Deduction"
                            Checked="true" CssClass="custom-chk" />
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblReasonModal" runat="server" Text="Reason" CssClass="form-label"></asp:Label>
                        <asp:TextBox ID="permReason" runat="server" TextMode="MultiLine" CssClass="form-control"
                            placeholder="e.g., Bank Appointment"></asp:TextBox>
                    </div>
                </div>
                <div class="modal-footer">
                    <asp:Button ID="btnCancelModal" runat="server" Text="Cancel" CssClass="modal-btn btn-cancel"
                        OnClientClick="closeModal(); return false;"></asp:Button>
                    <asp:Button ID="btnSaveEntry" runat="server" Text="Save Entry" CssClass="modal-btn btn-save">
                    </asp:Button>
                </div>
            </div>
        </div>

        <script type="text/javascript">
            const modalOverlay = document.getElementById('<%= modalOverlayDiv.ClientID %>');
            
            function openModal(isView) {
                modalOverlay.style.display = 'flex';
                const title = document.getElementById('modalTitle');
                const subTitle = document.getElementById('modalSubTitle');
                const saveBtn = document.getElementById('<%= btnSaveEntry.ClientID %>');
                
                // Form controls
                const empSel = document.getElementById('<%= employeeSelect.ClientID %>');
                const pDate = document.getElementById('<%= permDate.ClientID %>');
                const pHours = document.getElementById('<%= permHours.ClientID %>');
                const pDeduct = document.getElementById('<%= chkDeductSalary.ClientID %>');
                const pReason = document.getElementById('<%= permReason.ClientID %>');

                if (isView) {
                    title.innerText = "View Permission";
                    subTitle.innerText = "Detailed record of this permission.";
                    saveBtn.style.display = 'none';
                    
                    empSel.disabled = true;
                    pDate.disabled = true;
                    pHours.disabled = true;
                    pDeduct.disabled = true;
                    pReason.disabled = true;
                } else {
                    title.innerText = "Add Permission Entry";
                    subTitle.innerText = "Record a short leave or permission.";
                    saveBtn.style.display = 'block';
                    
                    empSel.disabled = false;
                    pDate.disabled = false;
                    pHours.disabled = false;
                    pDeduct.disabled = false;
                    pReason.disabled = false;

                    // Clear fields for new entry
                    empSel.selectedIndex = 0;
                    pDate.value = new Date().toISOString().split('T')[0];
                    pHours.value = "";
                    pReason.value = "";
                }
            }

            function closeModal() {
                modalOverlay.style.display = 'none';
                document.getElementById('<%= employeeSelect.ClientID %>').selectedIndex = 0;
                document.getElementById('<%= permDate.ClientID %>').value = '';
                document.getElementById('<%= permHours.ClientID %>').value = '';
                document.getElementById('<%= permReason.ClientID %>').value = '';
            }
            window.onclick = function (event) { if (event.target == modalOverlay) closeModal(); }

            // Client-side search filtering for LedgerTable (Global Search)
            document.addEventListener('DOMContentLoaded', function () {
                const searchInput = document.getElementById('tableSearch');
                if (searchInput) {
                    searchInput.addEventListener('keyup', function () {
                        const filter = this.value.toLowerCase();
                        const rows = document.querySelectorAll('#LedgerTable tbody tr');
                        rows.forEach(row => {
                            const text = row.textContent.toLowerCase();
                            row.style.display = text.includes(filter) ? '' : 'none';
                        });
                    });
                }

                if (typeof flatpickr === 'function') {
                    flatpickr(".date-filter", {
                        dateFormat: "Y-m-d",
                        altInput: true,
                        altFormat: "d/m/Y",
                        allowInput: true,
                        disableMobile: true,
                        onChange: function (selectedDates, dateStr, instance) {
                            if (instance && instance.input) {
                                instance.input.dispatchEvent(new Event('change', { bubbles: true }));
                            }
                        }
                    });
                }

                // Clear stale saved widths so last column always gets correct min-width
                localStorage.removeItem('widths_LedgerTable');
                makeTableResizable('LedgerTable');
            });

            // Column-level hamburger filtering functions
            function toggleFilter(e, id) {
                e.stopPropagation();
                const dropdown = document.getElementById(id);
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => {
                    if (d !== dropdown) d.classList.remove('show');
                });
                dropdown.classList.toggle('show');
                if (dropdown.classList.contains('show')) {
                    const input = dropdown.querySelector('input');
                    if (input) input.focus();
                }
            }

            function filterLedgerTable(input, colIndex) {
                const filter = input.value.toUpperCase();
                const rows = document.querySelectorAll('#LedgerTable tbody tr');

                rows.forEach(row => {
                    const td = row.getElementsByTagName('td')[colIndex];
                    if (td) {
                        const txtValue = td.textContent || td.innerText;
                        row.style.display = txtValue.toUpperCase().indexOf(filter) > -1 ? '' : 'none';
                    }
                });
            }

            // Column Customization Functions
            function toggleCustomizeMenu(e) {
                e.stopPropagation();
                const menu = document.getElementById('customizeMenu');
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => {
                    if (d !== menu) d.classList.remove('show');
                });
                menu.classList.toggle('show');
            }

            function toggleColVisibility(colIndex, show) {
                const table = document.getElementById('LedgerTable');
                if (!table) return;

                // Toggle header column
                const th = table.querySelector(`thead tr th:nth-child(${colIndex + 1})`);
                if (th) th.style.display = show ? '' : 'none';

                // Toggle body and footer cells
                const rows = table.querySelectorAll('tbody tr, tfoot tr');
                rows.forEach(row => {
                    const td = row.querySelector(`td:nth-child(${colIndex + 1})`);
                    if (td) td.style.display = show ? '' : 'none';
                });
            }

            // Close filter dropdowns when clicking outside
            document.addEventListener('click', function () {
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => d.classList.remove('show'));
            });

            // Resizable columns logic
            function makeTableResizable(tableId) {
                const table = document.getElementById(tableId);
                if (!table) return;

                // 1. Get the current widths while layout is still auto (natural layout)
                const cols = table.querySelectorAll('thead th');
                const naturalWidths = Array.from(cols).map(col => {
                    return col.offsetWidth > 0 ? col.offsetWidth : 120;
                });

                // 2. Set table-layout to fixed
                table.style.tableLayout = 'fixed';
                table.style.minWidth = '100%';

                // 3. Apply saved widths if any
                applyColumnWidths(tableId);

                // 4. Set the column widths to their natural widths if no saved width exists
                let totalWidth = 0;
                cols.forEach((col, idx) => {
                    const isApprovedByOrEmployee = (idx === 1 || idx === 10);
                    const minW = isApprovedByOrEmployee ? 220 : 80;
                    if (!col.style.width) {
                        let w = naturalWidths[idx];
                        if (w < minW) w = minW;
                        col.style.width = w + 'px';
                    } else {
                        let w = parseInt(col.style.width, 10);
                        if (w < minW) {
                            w = minW;
                            col.style.width = w + 'px';
                        }
                    }
                    totalWidth += parseInt(col.style.width, 10);

                    // Do not add resizer to the last column
                    if (idx === cols.length - 1) return;

                    // Remove existing resizer if any
                    const existing = col.querySelector('.resizer');
                    if (existing) existing.remove();

                    const resizer = document.createElement('div');
                    resizer.classList.add('resizer');
                    col.appendChild(resizer);

                    createResizableColumn(table, col, resizer);
                });

                // Lock the initial total width of the table
                table.style.width = totalWidth + 'px';
            }

            function createResizableColumn(table, col, resizer) {
                let x = 0;
                let w = 0;

                const mouseDownHandler = function (e) {
                    x = e.clientX;
                    const styles = window.getComputedStyle(col);
                    w = parseInt(styles.width, 10);

                    document.addEventListener('mousemove', mouseMoveHandler);
                    document.addEventListener('mouseup', mouseUpHandler);

                    resizer.classList.add('resizing');
                    col.classList.add('noselect');
                };

                const mouseMoveHandler = function (e) {
                    const dx = e.clientX - x;
                    const newW = Math.max(80, w + dx);
                    col.style.width = `${newW}px`;

                    // Update total table width dynamically to prevent squishing
                    let totalWidth = 0;
                    const cols = table.querySelectorAll('thead th');
                    cols.forEach(c => {
                        totalWidth += parseInt(c.style.width, 10) || c.offsetWidth;
                    });
                    table.style.width = totalWidth + 'px';
                };

                const mouseUpHandler = function () {
                    document.removeEventListener('mousemove', mouseMoveHandler);
                    document.removeEventListener('mouseup', mouseUpHandler);
                    resizer.classList.remove('resizing');
                    col.classList.remove('noselect');
                    saveColumnWidths(table.id);
                };

                resizer.addEventListener('mousedown', mouseDownHandler);
            }

            function saveColumnWidths(tableId) {
                const table = document.getElementById(tableId);
                if (!table) return;
                const cols = table.querySelectorAll('thead th');
                const widths = [];
                cols.forEach((col, idx) => {
                    const isApprovedByOrEmployee = (idx === 1 || idx === 10);
                    const minW = isApprovedByOrEmployee ? 220 : 80;
                    let w = parseInt(col.style.width, 10) || col.offsetWidth;
                    if (w < minW) w = minW;
                    widths.push(w + 'px');
                });
                localStorage.setItem(`widths_${tableId}`, JSON.stringify(widths));
            }

            function applyColumnWidths(tableId) {
                const table = document.getElementById(tableId);
                if (!table) return;
                const saved = localStorage.getItem(`widths_${tableId}`);
                if (!saved) return;
                try {
                    const widths = JSON.parse(saved);
                    const cols = table.querySelectorAll('thead th');
                    let total = 0;
                    cols.forEach((col, idx) => {
                        if (widths[idx]) {
                            const isApprovedByOrEmployee = (idx === 1 || idx === 10);
                            const minW = isApprovedByOrEmployee ? 220 : 80;
                            let w = parseInt(widths[idx], 10);
                            if (w < minW) w = minW;
                            col.style.width = w + 'px';
                            total += w;
                        }
                    });
                    if (total > 0) {
                        table.style.width = total + 'px';
                    }
                } catch (e) {
                    console.error('Error parsing saved column widths:', e);
                }
            }

            if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                var prm = Sys.WebForms.PageRequestManager.getInstance();
                prm.add_endRequest(function () {
                    makeTableResizable('LedgerTable');
                });
            }
        </script>
    </asp:Content>

