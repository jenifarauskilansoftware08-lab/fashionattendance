<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empPermissionLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.empPermissionLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        <link rel="stylesheet" href="Content/PermissionLedger.css?v=<%= DateTime.Now.Ticks %>">
        <style>
            .metric-cards-row { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 16px; margin-bottom: 24px; }
            .metric-card { background: white; border-radius: 20px; padding: 20px; border: 1px solid #f1f5f9; box-shadow: 0 4px 12px rgba(0,0,0,0.02); display: flex; align-items: center; gap: 16px; }
            .metric-icon { width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 1.2rem; }
            .metric-data { display: flex; flex-direction: column; }
            .metric-label { font-size: 0.75rem; color: #64748b; font-weight: 600; margin-bottom: 4px; }
            .metric-sub { font-size: 0.7rem; color: #94a3b8; font-weight: 500; }

            /* Status Badges */
            .status-badge-sm {
                padding: 4px 10px;
                border-radius: 6px;
                font-size: 0.65rem;
                font-weight: 800;
                display: inline-block;
                text-transform: uppercase;
                letter-spacing: 0.02em;
            }
            .status-pending { background: #eff6ff; color: #3b82f6; border: 1px solid #dbeafe; }
            .status-approved { background: #f0fdf4; color: #16a34a; border: 1px solid #dcfce7; }
            .status-rejected { background: #fef2f2; color: #dc2626; border: 1px solid #fee2e2; }
            
            .admin-avatar-sm {
                width: 28px;
                height: 28px;
                border-radius: 50%;
                background: #6366f1;
                color: white;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 0.75rem;
                font-weight: 700;
            }
            .approval-info { display: flex; flex-direction: column; gap: 2px; }
            .approval-date { font-size: 0.68rem; color: #94a3b8; font-weight: 500; }
            
            /* Pager Style */
            .custom-pager .pager-btn-arrow {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                width: 36px;
                height: 36px;
                border-radius: 8px;
                border: 1px solid #cbd5e1;
                color: #475569;
                text-decoration: none;
                transition: all 0.2s;
                background: #ffffff;
            }
            .custom-pager .pager-btn-arrow:hover:not([disabled]):not(.aspNetDisabled) {
                background: #f1f5f9;
                border-color: #94a3b8;
                color: #1e293b;
            }
            .custom-pager .pager-btn-arrow[disabled],
            .custom-pager .pager-btn-arrow.aspNetDisabled {
                opacity: 0.4;
                cursor: not-allowed;
                background: #f8fafc;
                pointer-events: none;
            }
            .custom-pager .pager-number-active {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                width: 36px;
                height: 36px;
                border-radius: 8px;
                background: #6366f1;
                color: white;
                font-weight: 700;
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <asp:UpdatePanel ID="upPermissionLedger" runat="server">
            <ContentTemplate>
        <div class="container-fluid py-4">
            <!-- Page Header -->
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-start gap-3 mb-4">
                <div class="header-content" style="display:flex; align-items:flex-start;">
                    <a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background='#e2e8f0';" onmouseout="this.style.background='#f1f5f9';"><i class="fas fa-arrow-left"></i></a>
                    <div>
                    <asp:Label ID="lblPageTitle" runat="server" Text="Permission Ledger" CssClass="page-title-h1">
                    </asp:Label>
                    <asp:Label ID="lblPageDescription" runat="server" Text="Track short leaves and permissions."
                        CssClass="page-description-p"></asp:Label>
                </div>
                </div>
                <div class="filter-group shadow-none border">
                    <div class="d-flex align-items-center gap-2">
                        <asp:PlaceHolder ID="phAdminFilter" runat="server">
                            <div class="date-picker-wrapper">
                                <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                                <asp:DropDownList ID="ddlEmployeesFilter" runat="server" CssClass="filter-input py-2 border-0 bg-transparent"
                                    AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                                    <asp:ListItem Text="All Employees" Value="All"></asp:ListItem>
                                    <asp:ListItem Text="Sophia Chen" Value="Sophia Chen"></asp:ListItem>
                                    <asp:ListItem Text="Marcus Miller" Value="Marcus Miller"></asp:ListItem>
                                    <asp:ListItem Text="Elena Rodriguez" Value="Elena Rodriguez"></asp:ListItem>
                                    <asp:ListItem Text="HRFDYL" Value="HRFDYL"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="vr mx-2" style="height: 30px;"></div>
                        </asp:PlaceHolder>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                            <asp:TextBox ID="txtStartDateFilter" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent"
                                Placeholder="From Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                            <asp:TextBox ID="txtEndDateFilter" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent"
                                Placeholder="To Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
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
                        <span class="metric-label">Deduction Amount</span>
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
            <div class="report-card">
                <div class="table-header-group" style="padding: 16px 24px; border-bottom: 1px solid #f1f5f9; display: flex; align-items: center; justify-content: space-between;">
                    <div class="search-box" style="position: relative; width: 300px; display:none !important;">
                        <i class="fas fa-search" style="position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: #94a3b8; font-size: 0.9rem;"></i>
                        <input type="text" placeholder="Search by employee name or req no..." id="tableSearch" style="width: 100%; padding: 10px 16px 10px 40px; border: 1px solid #e2e8f0; border-radius: 12px; font-size: 0.85rem; outline: none;">
                    </div>
                    <div class="d-flex align-items-center gap-2 ms-auto">
                        <span class="text-muted small fw-bold">Rows:</span>
                        <asp:DropDownList ID="ddlPageSize" runat="server" CssClass="filter-control py-1 px-2" style="width: auto; height: auto; font-size: 0.85rem;" AutoPostBack="True" OnSelectedIndexChanged="ddlPageSize_SelectedIndexChanged">
                            <asp:ListItem Text="5" Value="5"></asp:ListItem>
                            <asp:ListItem Text="10" Value="10" Selected="True"></asp:ListItem>
                            <asp:ListItem Text="25" Value="25"></asp:ListItem>
                            <asp:ListItem Text="50" Value="50"></asp:ListItem>
                            <asp:ListItem Text="100" Value="100"></asp:ListItem>
                        </asp:DropDownList>
                        <span class="text-muted small fw-bold">rows</span>
                    </div>
                </div>
                <div class="table-responsive">
                    <table id="LedgerTable" class="w-100 table-custom">
                        <thead>
                            <tr>
                                <th style="width: 7%; cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>REQ NO</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqNo')"></i>
                                        <div id="filterReqNo" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Req No..." onkeyup="filterLedgerTable(this, 0)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 22%; cursor: default; text-align: left;">
                                    <div class="col-filter-container">
                                        <span>EMPLOYEE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmp')"></i>
                                        <div id="filterEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerTable(this, 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 10%; cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>DATE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                                        <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Date..." onkeyup="filterLedgerTable(this, 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 12%; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REASON</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReason')"></i>
                                        <div id="filterReason" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Reason..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 18%; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>PERM WINDOW</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterWindow')"></i>
                                        <div id="filterWindow" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Window..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 5%; cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>CL</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterCL')"></i>
                                        <div id="filterCL" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search CL..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 8%; cursor: default;" class="center-col text-danger">
                                    <div class="col-filter-container">
                                        <span>DEDUCTION</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDeduction')"></i>
                                        <div id="filterDeduction" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Deduction..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 8%; cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>TOTAL</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterTotal')"></i>
                                        <div id="filterTotal" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Total..." onkeyup="filterLedgerTable(this, 7)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 10%; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REQUESTED</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqOn')"></i>
                                        <div id="filterReqOn" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Requested..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 15%; cursor: default; position: relative;">
                                    <div class="col-filter-container">
                                        <span>STATUS / APPROVAL</span>
                                        <div class="d-flex align-items-center gap-2" style="display: flex; align-items: center; gap: 8px;">
                                            <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStatus')"></i>
                                            <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                        </div>
                                        <div id="filterStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Status..." onkeyup="filterLedgerTable(this, 9)" />
                                        </div>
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
                                                    <span>PERM WINDOW</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>CL</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>DEDUCTION</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                    <span>TOTAL</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                    <span>REQUESTED</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(9, this.checked)" />
                                                    <span>STATUS / APPROVAL</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody id="permTableBody" runat="server">
                            <asp:Repeater ID="rpPermissions" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td class="center-col"><span class="badge-req"><%# Eval("RequestNo") %></span></td>
                                        <td>
                                            <div class="employee-profile">
                                                <div class="avatar-box"><%# Eval("Initials") %></div>
                                                <div class="employee-info">
                                                    <span class="employee-name"><%# Eval("EmployeeName") %></span>
                                                    <span class="employee-role"><%# Eval("EmployeeRole") %></span>
                                                </div>
                                            </div>
                                        </td>
                                        <td class="center-col fw-600"><%# Eval("PermissionDate") %></td>
                                        <td><span class="reason-val"><%# Eval("Reason") %></span></td>
                                        <td><span class="hours-val"><i class="far fa-clock me-1"></i><%# Eval("Hours") %></span></td>
                                        <td class="center-col">
                                            <span class='<%# If(Eval("CLApplied") <> "0", "text-success fw-bold", "text-muted") %>'>
                                                <%# If(Eval("CLApplied") <> "0", Eval("CLApplied"), "-") %>
                                            </span>
                                        </td>
                                        <td class="center-col">
                                            <span class='<%# If(Eval("DeductionAmount") <> "0.00", "text-danger fw-bold", "text-muted") %>'>
                                                <%# If(Eval("DeductionAmount") <> "0.00", "&#8377;" & Eval("DeductionAmount"), "-") %>
                                            </span>
                                        </td>
                                        <td class="center-col">
                                            <span class="badge-total"><%# Eval("TotalHoursDuration") %></span>
                                        </td>
                                        <td class="text-muted" style="font-size: 0.75rem;"><%# Eval("RequestedOn") %></td>
                                        <td>
                                            <div class="d-flex flex-column gap-1">
                                                <div class="status-badge-sm <%# "status-" & Eval("Status").ToString().ToLower() %>" style="width: fit-content;">
                                                    <%# Eval("Status") %>
                                                </div>
                                                <div class="d-flex align-items-center gap-2 mt-1" style='<%# If(Eval("Status") = "Pending", "display:none !important", "") %>'>
                                                    <div class="admin-avatar-sm">
                                                        <%# If(Eval("ApprovedBy") <> "-" AndAlso Eval("ApprovedBy").ToString().Length > 0, Eval("ApprovedBy").ToString().Substring(0, 1).ToUpper(), "A") %>
                                                    </div>
                                                    <div class="approval-info">
                                                        <div class="fw-bold" style="font-size: 0.8rem; color: #1e293b;"><%# Eval("ApprovedBy") %></div>
                                                        <div class="approval-date"><%# Eval("ApprovedAt") %></div>
                                                    </div>
                                                </div>
                                            </div>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Pagination Section -->
            <div class="mt-4 px-2 d-flex justify-content-between align-items-center">
                <asp:Label ID="lblShowingRecords" runat="server" CssClass="text-muted small fw-medium"></asp:Label>
                <asp:Panel ID="pnlPager" runat="server">
                    <div class="custom-pager d-flex align-items-center gap-2">
                        <asp:LinkButton ID="btnPrev" runat="server" OnClick="btnPrev_Click" CssClass="pager-btn-arrow">
                            <i class="fas fa-chevron-left"></i>
                        </asp:LinkButton>
                        <span class="pager-number-active">
                            <asp:Label ID="lblPageIndex" runat="server"></asp:Label>
                        </span>
                        <asp:LinkButton ID="btnNext" runat="server" OnClick="btnNext_Click" CssClass="pager-btn-arrow">
                            <i class="fas fa-chevron-right"></i>
                        </asp:LinkButton>
                    </div>
                </asp:Panel>
            </div>
        </div>
        </ContentTemplate>
    </asp:UpdatePanel>

        <div class="modal-overlay" id="modalOverlayDiv" runat="server" style="display: none;">
            <div class="modal-box">
                <div class="modal-header">
                    <h2>Add Permission Entry</h2>
                    <p>Record a short leave or permission.</p>
                </div>
                <div class="modal-body">
                    <div class="form-group">
                        <asp:Label ID="lblEmployeeModal" runat="server" Text="Employee" CssClass="form-label">
                        </asp:Label>
                        <asp:DropDownList ID="employeeSelect" runat="server" CssClass="form-control">
                            <asp:ListItem Text="Select Employee" Value="" Disabled="True" Selected="True">
                            </asp:ListItem>
                            <asp:ListItem Text="Sophia Chen" Value="Sophia Chen"></asp:ListItem>
                            <asp:ListItem Text="Marcus Miller" Value="Marcus Miller"></asp:ListItem>
                            <asp:ListItem Text="Elena Rodriguez" Value="Elena Rodriguez"></asp:ListItem>
                            <asp:ListItem Text="HRFDYL" Value="HRFDYL"></asp:ListItem>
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
            function openModal() { modalOverlay.style.display = 'flex'; }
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

            // Global search helper (matches filterLedgerTable)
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

                // Toggle body cells
                const rows = table.querySelectorAll('tbody tr');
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
        </script>
    </asp:Content>
