<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="OTLedger.aspx.vb" Inherits="AttendanceHRSoftware.OTLedger"
    MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/OTLedger.css?v=<%= DateTime.Now.Ticks %>">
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
                background: #ea580c;
                color: white;
                border: none;
            }

            /* Used orange to differentiate OT */
            .action-btn-styled.purple:hover {
                background: #c2410c;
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

            /* Dark slate header styling override */
            thead {
                background: #EEF2FF !important;
                color: #1e293b !important;
            }

            #LedgerTable th {
                color: #1e293b !important;
                background: #EEF2FF !important;
                border-bottom: 1px solid #4a5568 !important;
                position: relative !important;
                text-transform: uppercase;
                font-size: 0.75rem;
                font-weight: 800;
                letter-spacing: 0.05em;
                padding: 12px;
                vertical-align: middle;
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
                border-right: 3px solid #ea580c;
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
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                                        <a href="Attendance.aspx" style="color:#64748b; text-decoration:none; margin-right:12px; font-size:1.25rem; display:inline-flex; align-items:center; justify-content:center; width:36px; height:36px; border-radius:10px; transition:all .2s;" onmouseover="this.style.color='#0f172a';this.style.background='#f1f5f9';" onmouseout="this.style.color='#64748b';this.style.background='transparent';" title="Back to Attendance">
                        <i class="fas fa-arrow-left"></i>
                    </a><div class="header-icon-container" style="background: #ffedd5; color: #ea580c;">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1">OT Ledger</h1>
                        <p class="header-desc">Track overtime hours and payments.</p>
                    </div>
                </div>
                <div class="filter-group shadow-none border">
                    <div class="d-flex align-items-center gap-2">
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                            <asp:DropDownList ID="ddlFilterEmployees" runat="server"
                                CssClass="filter-input py-2 border-0 bg-transparent" AutoPostBack="True"
                                OnSelectedIndexChanged="Filter_Changed">
                                <asp:ListItem Text="All Employees" Value="" Selected="True"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                            <asp:TextBox ID="txtFilterStartDate" runat="server"
                                CssClass="filter-input py-2 border-0 bg-transparent" placeholder="From Date"
                                onfocus="(this.type='date')" onblur="(this.type='text')" AutoPostBack="True"
                                OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                            <asp:TextBox ID="txtFilterEndDate" runat="server"
                                CssClass="filter-input py-2 border-0 bg-transparent" placeholder="To Date"
                                onfocus="(this.type='date')" onblur="(this.type='text')" AutoPostBack="True"
                                OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <asp:LinkButton ID="btnAddOtEntry" runat="server" CssClass="action-btn-styled purple ms-2"
                            OnClientClick="openModal(); return false;">
                            <i class="fas fa-plus"></i> Add OT Entry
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
                        <span class="metric-sub">Overtime requests</span>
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
                        <i class="fas fa-hourglass-half"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Hours</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litTotalHours" runat="server" Text="0 hrs"></asp:Literal>
                        </div>
                        <span class="metric-sub">Across all staff</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fef2f2; color: #ef4444;">
                        <i class="fas fa-bolt"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Avg. Hours</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litAvgHours" runat="server" Text="0 hrs"></asp:Literal>
                        </div>
                        <span class="metric-sub">Per request</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #effef5; color: #22c55e;">
                        <i class="fas fa-hand-holding-usd"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Payout</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litTotalPay" runat="server" Text="&#8377;0"></asp:Literal>
                        </div>
                        <span class="metric-sub">Distributions pending</span>
                    </div>
                </div>
            </div>

            <div class="ledger-card border-0 shadow-sm">
                <div class="ledger-table-controls d-flex justify-content-between align-items-center mb-0 px-3 py-3 border-bottom"><span class="text-muted small fw-medium">Showing 1 of 1 records</span><div class="d-flex align-items-center gap-2"><span class="small text-muted fw-bold">Rows:</span><select class="bg-white px-3 py-2 rounded-3 shadow-sm border border-light" style="width:90px;"><option>5</option><option selected>10</option><option>25</option><option>50</option><option>100</option></select></div></div>
                <div class="table-responsive">
                    <table class="w-100" id="LedgerTable">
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
                                <th style="text-align: left; cursor: default;">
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
                                <th style="cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>IN TIME</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterInTime')"></i>
                                        <div id="filterInTime" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search In Time..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>OUT TIME</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOutTime')"></i>
                                        <div id="filterOutTime" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Out Time..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>TOTAL HOURS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterTotalHours')"></i>
                                        <div id="filterTotalHours" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Hours..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REQUESTED ON</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqOn')"></i>
                                        <div id="filterReqOn" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Requested..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>APPROVED BY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppBy')"></i>
                                        <div id="filterAppBy" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Approver..." onkeyup="filterLedgerTable(this, 7)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;" class="right-col">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>OT PAY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOtPay')"></i>
                                        <div id="filterOtPay" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Pay..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default; position: relative;" class="right-col text-end pe-4">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>ACTION</span>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                        <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                            <div class="customize-header">
                                                <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                            </div>
                                            <div class="customize-body" style="text-align: left;">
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
                                                    <span>IN TIME</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                    <span>OUT TIME</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>TOTAL HOURS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>REQUESTED ON</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                    <span>APPROVED BY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                    <span>OT PAY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(9, this.checked)" />
                                                    <span>ACTION</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody id="otEntriesTableBody" runat="server">
                            <asp:Repeater ID="rptOTEntries" runat="server">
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
                                        <td class="time-val center-col">
                                            <%# Eval("WorkDate") %>
                                        </td>
                                        <td class="time-val center-col">
                                            <%# Eval("InTime") %>
                                        </td>
                                        <td class="time-val center-col">
                                            <%# Eval("OutTime") %>
                                        </td>
                                        <td class="hours-val center-col">
                                            <span class="hours-pill">
                                                <%# Eval("TotalHours") %>
                                            </span>
                                        </td>
                                        <td>
                                            <span class="requested-on-val">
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
                                        <td class="pay-val right-col">
                                            <%# Eval("OTPay") %>
                                        </td>
                                        <td class="text-end pe-4">
                                            <asp:Button ID="BtnViewRow" runat="server" CssClass="action-btn"
                                                Text="&#128065;"
                                                CommandArgument='<%# Eval("EmployeeId") & ";" & Eval("WorkDate") & ";" & Eval("RequestNo") %>'
                                                OnClick="BtnViewRow_Click" />
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                        <tfoot style="background: #f8fafc; font-weight: 700; border-top: 2px solid #e2e8f0;">
                            <tr>
                                <td colspan="5"
                                    style="text-align: right; padding-right: 20px; color: #475569; font-size: 0.9rem;">
                                    GRAND TOTAL
                                </td>
                                <td class="center-col" style="color: #1e293b; font-size: 0.95rem;">
                                    <%= litTotalHours.Text %>
                                </td>
                                <td colspan="2"></td>
                                <td class="right-col" style="color: #ea580c; font-size: 1rem;">
                                    <%= litTotalPay.Text %>
                                </td>
                                <td></td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </div>

            <!-- Pagination Section -->
            <div class="mt-4 px-2 d-flex justify-content-end align-items-center mb-5">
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

        <div class="modal-overlay" id="modalOverlay" runat="server" clientidmode="Static">
            <div class="modal-box">
                <div class="modal-header">
                    <asp:Label ID="lblModalHeaderTitle" runat="server" Text="Add Overtime Entry" CssClass="modal-h2">
                    </asp:Label>
                    <asp:Label ID="lblModalHeaderDesc" runat="server"
                        Text="Record approved overtime by entering IN and OUT times." CssClass="modal-p"></asp:Label>
                </div>
                <div class="modal-body">
                    <div class="form-group">
                        <asp:Label ID="lblEmployee" runat="server" Text="Employee"></asp:Label>
                        <asp:DropDownList ID="ddlModalEmployees" runat="server" CssClass="form-select"
                            ClientIDMode="Static">
                            <asp:ListItem Text="Select Employee" Value=""></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblDate" runat="server" Text="Date"></asp:Label>
                        <div class="input-group">
                            <asp:TextBox ID="txtModalDate" runat="server" CssClass="form-control"
                                placeholder="11-02-2026" ClientIDMode="Static" TextMode="Date"></asp:TextBox>
                        </div>
                    </div>
                    <div class="time-row">
                        <div class="form-group">
                            <asp:Label ID="lblInTime" runat="server" Text="In Time"></asp:Label>
                            <div class="input-group">
                                <asp:TextBox ID="txtModalInTime" runat="server" CssClass="form-control"
                                    placeholder="17:00" ClientIDMode="Static" TextMode="Time"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <asp:Label ID="lblOutTime" runat="server" Text="Out Time"></asp:Label>
                            <div class="input-group">
                                <asp:TextBox ID="txtModalOutTime" runat="server" CssClass="form-control"
                                    placeholder="19:00" ClientIDMode="Static" TextMode="Time"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <asp:LinkButton ID="btnModalCancel" runat="server" CssClass="modal-btn btn-cancel"
                        OnClientClick="closeModal(); return false;">Cancel</asp:LinkButton>
                    <asp:Button ID="btnModalSave" runat="server" Text="Save Entry" CssClass="modal-btn btn-save"
                        OnClick="btnModalSave_Click" />
                </div>
            </div>
        </div>

        <!-- OT View Details Modal -->
        <div class="modal-overlay" id="viewModalOverlay" runat="server" style="display: none;">
            <div class="modal-box">
                <div class="modal-header">
                    <h2>View Overtime Record</h2>
                    <p>Detailed information for this entry</p>
                </div>
                <div class="modal-body">
                    <!-- Employee Details Header -->
                    <div style="display: flex; align-items: center; gap: 16px; margin-bottom: 24px; padding-bottom: 16px; border-bottom: 1px solid #f1f5f9;">
                        <div class="avatar-circle" style="width: 56px; height: 56px; border-radius: 50%; background: #ea580c; display: flex; align-items: center; justify-content: center; font-weight: bold; color: white; font-size: 20px;">
                            <asp:Literal ID="litModalAvatar" runat="server" />
                        </div>
                        <div>
                            <h4 style="margin: 0; font-size: 1.1rem; font-weight: 700; color: #1e293b;">
                                <asp:Label ID="lblModalEmpName" runat="server" />
                            </h4>
                            <span style="font-size: 0.8rem; color: #64748b; font-weight: 500;">
                                <asp:Label ID="lblModalEmpId" runat="server" />
                            </span>
                        </div>
                    </div>

                    <!-- Record Information Grid -->
                    <div class="details-grid">
                        <div class="details-item">
                            <span class="details-label">Request No</span>
                            <span class="details-value">
                                <asp:Label ID="lblModalReqNo" runat="server" />
                            </span>
                        </div>
                        <div class="details-item">
                            <span class="details-label">Work Date</span>
                            <span class="details-value">
                                <asp:Label ID="lblModalDate" runat="server" />
                            </span>
                        </div>
                        <div class="details-item">
                            <span class="details-label">In Time</span>
                            <span class="details-value">
                                <asp:Label ID="lblModalInTime" runat="server" />
                            </span>
                        </div>
                        <div class="details-item">
                            <span class="details-label">Out Time</span>
                            <span class="details-value">
                                <asp:Label ID="lblModalOutTime" runat="server" />
                            </span>
                        </div>
                        <div class="details-item">
                            <span class="details-label">Total OT Hours</span>
                            <span class="details-value" style="color: #c2410c;">
                                <asp:Label ID="lblModalTotalHours" runat="server" />
                            </span>
                        </div>
                        <div class="details-item">
                            <span class="details-label">OT Pay</span>
                            <span class="details-value" style="color: #166534;">
                                <asp:Label ID="lblModalOtPay" runat="server" />
                            </span>
                        </div>
                        <div class="details-item">
                            <span class="details-label">Requested On</span>
                            <span class="details-value">
                                <asp:Label ID="lblModalRequestedOn" runat="server" />
                            </span>
                        </div>
                        <div class="details-item">
                            <span class="details-label">Approved By</span>
                            <span class="details-value">
                                <asp:Label ID="lblModalApprovedBy" runat="server" />
                            </span>
                        </div>
                    </div>

                    <div style="margin-top: 20px; margin-bottom: 24px;">
                        <span class="details-label">Approval Comments / Status</span>
                        <div style="padding: 12px; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; color: #475569; font-size: 0.9rem; min-height: 60px; word-break: break-all; text-align: left;">
                            <asp:Label ID="lblModalReason" runat="server" Text="Approved by Admin / Auto Calculated based on shift timing" />
                        </div>
                    </div>
                </div>
                <div class="modal-footer" style="margin-top: 0; padding-top: 16px; border-top: 1px solid #f1f5f9;">
                    <button type="button" class="modal-btn btn-cancel" onclick="closeViewModal();">Close</button>
                </div>
            </div>
        </div>

        <script>
            function closeViewModal() {
                const overlay = document.getElementById('<%= viewModalOverlay.ClientID %>');
                if (overlay) {
                    overlay.style.display = 'none';
                }
            }

            const modalOverlay = document.getElementById('modalOverlay');
            function openModal() { modalOverlay.style.display = 'flex'; }
            function closeModal() { modalOverlay.style.display = 'none'; }
            window.onclick = function (event) { 
                if (event.target == modalOverlay) closeModal();
                const viewOverlay = document.getElementById('<%= viewModalOverlay.ClientID %>');
                if (event.target == viewOverlay) closeViewModal();
            }

            // Global table search event listener
            const tableSearchInput = document.getElementById('tableSearch');
            if (tableSearchInput) {
                tableSearchInput.addEventListener('keyup', function () {
                    const filter = this.value.toUpperCase();
                    const rows = document.querySelectorAll('#LedgerTable tbody tr');
                    rows.forEach(row => {
                        const txtValue = row.textContent || row.innerText;
                        row.style.display = txtValue.toUpperCase().indexOf(filter) > -1 ? '' : 'none';
                    });
                });
            }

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

            document.addEventListener('DOMContentLoaded', function () {
                localStorage.removeItem('widths_LedgerTable');
                makeTableResizable('LedgerTable');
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
                    const isEmployeeOrApprovedBy = (idx === 1 || idx === 7);
                    const minW = isEmployeeOrApprovedBy ? 220 : 80;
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
                    const isEmployeeOrApprovedBy = (idx === 1 || idx === 7);
                    const minW = isEmployeeOrApprovedBy ? 220 : 80;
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
                            const isEmployeeOrApprovedBy = (idx === 1 || idx === 7);
                            const minW = isEmployeeOrApprovedBy ? 220 : 80;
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

