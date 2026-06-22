<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="LateLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.LateLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/LateLedger.css?v=<%= DateTime.Now.Ticks %>">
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

            /* Photo Sizing Fix */
            .avatar {
                width: 45px !important;
                height: 45px !important;
                border-radius: 50% !important;
                overflow: hidden !important;
                flex-shrink: 0;
                background: #f1f5f9;
                border: 2px solid white;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
            }

            .avatar-img {
                width: 100% !important;
                height: 100% !important;
                object-fit: cover !important;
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
                        <i class="fas fa-clock"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1">Late Comers Ledger</h1>
                        <p class="header-desc">Records of employees arriving more than 15 minutes past their shift start
                            time.</p>
                    </div>
                </div>
                <div class="filter-group shadow-none border">
                    <div class="d-flex align-items-center gap-2">
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                            <asp:DropDownList ID="ddlEmployees" runat="server"
                                CssClass="filter-input py-2 border-0 bg-transparent" AutoPostBack="True"
                                OnSelectedIndexChanged="Filter_Changed">
                                <asp:ListItem Text="All Employees" Value=""></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                            <asp:TextBox ID="txtStartDate" runat="server"
                                CssClass="filter-input py-2 border-0 bg-transparent" placeholder="From Date"
                                onfocus="(this.type='date')" onblur="(this.type='text')" AutoPostBack="True"
                                OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                            <asp:TextBox ID="txtEndDate" runat="server"
                                CssClass="filter-input py-2 border-0 bg-transparent" placeholder="To Date"
                                onfocus="(this.type='date')" onblur="(this.type='text')" AutoPostBack="True"
                                OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <asp:LinkButton ID="btnExport" runat="server" CssClass="action-btn-styled purple ms-2">
                            <i class="fas fa-download"></i> Export <i class="fas fa-chevron-down ms-1 small"></i>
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
                        <span class="metric-sub">Late arrivals found</span>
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
                        <span class="metric-label">Avg. Late Time</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litAvgLate" runat="server" Text="0 mins"></asp:Literal>
                        </div>
                        <span class="metric-sub">Average delay</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #f0f9ff; color: #0ea5e9;">
                        <i class="fas fa-indian-rupee-sign"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Deductions</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litTotalDeductions" runat="server" Text="&#8377;0.00"></asp:Literal>
                        </div>
                        <span class="metric-sub">Total amount</span>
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
                                <th style="cursor: default;">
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
                                        <span>IN TIME</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterInTime')"></i>
                                        <div id="filterInTime" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search In Time..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>OUT TIME</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOutTime')"></i>
                                        <div id="filterOutTime" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Out Time..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>TOTAL LATE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterTotalLate')"></i>
                                        <div id="filterTotalLate" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Total Late..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>DEDUCTION</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDeduction')"></i>
                                        <div id="filterDeduction" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Deduction..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REQUESTED ON</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqOn')"></i>
                                        <div id="filterReqOn" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Requested..." onkeyup="filterLedgerTable(this, 7)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>APPROVED BY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppBy')"></i>
                                        <div id="filterAppBy" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Approver..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default; position: relative;">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>ACTION</span>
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
                                                     <span>IN TIME</span>
                                                </label>
                                                <label class="customize-option">
                                                     <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                     <span>OUT TIME</span>
                                                </label>
                                                <label class="customize-option">
                                                     <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                     <span>TOTAL LATE</span>
                                                </label>
                                                <label class="customize-option">
                                                     <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                     <span>DEDUCTION</span>
                                                </label>
                                                <label class="customize-option">
                                                     <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                     <span>REQUESTED ON</span>
                                                </label>
                                                <label class="customize-option">
                                                     <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                     <span>APPROVED BY</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody id="TBodyLate" runat="server">
                            <asp:Repeater ID="rptLateLedger" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td>
                                            <span class="badge-req">
                                                <%# Eval("RequestNo") %>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="emp-cell">
                                                <div class="avatar">
                                                    <%# GetAvatarMarkup(Eval("PhotoPath"), Eval("EmployeeName")) %>
                                                </div>
                                                <div class="emp-info">
                                                    <span class="name">
                                                        <%# Eval("EmployeeName") %>
                                                    </span>
                                                    <span class="role">
                                                        <%# Eval("Role") %>
                                                    </span>
                                                </div>
                                            </div>
                                        </td>
                                        <td class="date-cell">
                                            <%# Eval("DateStr") %>
                                        </td>
                                        <td class="time-cell">
                                            <%# Eval("ActualInTime") %>
                                        </td>
                                        <td class="time-cell">
                                            <%# Eval("ActualOutTime") %>
                                        </td>
                                        <td><span class="late-pill">
                                                <%# Eval("LateMins") %> mins
                                            </span></td>
                                        <td class="deduction-cell">&#8377;<%# Eval("Deduction", "{0:N2}" ) %>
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
                                        <td>
                                            <asp:Button ID="BtnViewRow" runat="server" CssClass="action-btn"
                                                Text="&#128065;"
                                                CommandArgument='<%# Eval("EmployeeId") & ";" & Eval("DateStr") %>'
                                                OnClick="BtnViewRow_Click" />
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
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

        <!-- Late Arrival View Details Modal -->
        <div class="modal-overlay" id="viewModalOverlay" runat="server" style="display: none;">
            <div class="modal-box">
                <div class="modal-header">
                    <h2>View Late Arrival Record</h2>
                    <p>Detailed information for this entry</p>
                </div>
                <div class="modal-body">
                    <!-- Employee Details Header -->
                    <div style="display: flex; align-items: center; gap: 16px; margin-bottom: 24px; padding-bottom: 16px; border-bottom: 1px solid #f1f5f9;">
                        <div class="avatar" style="width: 56px; height: 56px; border-radius: 50%;">
                            <asp:Literal ID="litModalAvatar" runat="server" />
                        </div>
                        <div>
                            <h4 style="margin: 0; font-size: 1.1rem; font-weight: 700; color: #1e293b;">
                                <asp:Label ID="lblModalEmpName" runat="server" />
                            </h4>
                            <span style="font-size: 0.8rem; color: #64748b; font-weight: 500;">
                                <asp:Label ID="lblModalEmpRole" runat="server" />
                            </span>
                        </div>
                    </div>

                    <!-- Record Information Grid -->
                    <div style="display: grid; grid-template-columns: repeat(2, 1fr); gap: 16px; margin-bottom: 24px;">
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Request No</span>
                            <span style="font-weight: 600; color: #1e293b; font-size: 0.9rem;">
                                <asp:Label ID="lblModalReqNo" runat="server" />
                            </span>
                        </div>
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Late Date</span>
                            <span style="font-weight: 600; color: #1e293b; font-size: 0.9rem;">
                                <asp:Label ID="lblModalLateDate" runat="server" />
                            </span>
                        </div>
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Actual In Time</span>
                            <span style="font-weight: 600; color: #1e293b; font-size: 0.9rem;">
                                <asp:Label ID="lblModalInTime" runat="server" />
                            </span>
                        </div>
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Actual Out Time</span>
                            <span style="font-weight: 600; color: #1e293b; font-size: 0.9rem;">
                                <asp:Label ID="lblModalOutTime" runat="server" />
                            </span>
                        </div>
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Total Late</span>
                            <span style="font-weight: 700; color: #d97706; font-size: 0.9rem;">
                                <asp:Label ID="lblModalTotalLate" runat="server" />
                            </span>
                        </div>
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Deduction</span>
                            <span style="font-weight: 700; color: #dc2626; font-size: 0.9rem;">
                                <asp:Label ID="lblModalDeduction" runat="server" />
                            </span>
                        </div>
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Requested On</span>
                            <span style="font-weight: 600; color: #1e293b; font-size: 0.9rem;">
                                <asp:Label ID="lblModalRequestedOn" runat="server" />
                            </span>
                        </div>
                    </div>

                    <!-- Approval Details Section -->
                    <div style="background: #f8fafc; border-radius: 16px; padding: 16px; border: 1px solid #f1f5f9;">
                        <span class="form-label" style="margin-bottom: 8px;">Approval Status</span>
                        <div style="display: flex; align-items: center; gap: 12px;">
                            <div class="admin-avatar-sm" style="width: 32px; height: 32px; font-size: 14px; border-radius: 50%; display: flex; align-items: center; justify-content: center; background: #00a67d; color: white; font-weight: bold;">
                                <asp:Label ID="lblModalApproverInitials" runat="server" />
                            </div>
                            <div>
                                <h5 style="margin: 0; font-size: 0.9rem; font-weight: 700; color: #1e293b;">
                                    <asp:Label ID="lblModalApprovedBy" runat="server" />
                                </h5>
                                <span style="font-size: 0.75rem; color: #64748b; font-weight: 500;">
                                    <asp:Label ID="lblModalApprovedDesignation" runat="server" />
                                </span>
                            </div>
                        </div>
                        <div style="margin-top: 10px; font-size: 0.8rem; color: #94a3b8; font-weight: 500;">
                            Approved At: <asp:Label ID="lblModalApprovedAt" runat="server" />
                        </div>
                    </div>
                </div>
                <div class="modal-footer" style="margin-top: 24px;">
                    <asp:Button ID="btnCloseModal" runat="server" Text="Close" CssClass="modal-btn btn-cancel" style="width: 100%; max-width: none;" OnClientClick="closeViewModal(); return false;"></asp:Button>
                </div>
            </div>
        </div>

        <script type="text/javascript">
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

                // Clear stale saved widths so last column always gets correct min-width
                localStorage.removeItem('widths_LedgerTable');
                makeTableResizable('LedgerTable');
                applySavedColState();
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

            const TOTAL_COLUMNS = 9;

            function getSavedColState() {
                const saved = localStorage.getItem('cols_late_ledger');
                if (saved) {
                    try { return JSON.parse(saved); } catch (e) {}
                }
                return new Array(TOTAL_COLUMNS).fill(true);
            }

            function saveColState(colIndex, isVisible) {
                const state = getSavedColState();
                state[colIndex] = isVisible;
                localStorage.setItem('cols_late_ledger', JSON.stringify(state));
            }

            function toggleColVisibility(colIndex, show) {
                const table = document.getElementById('LedgerTable');
                if (!table) return;

                const th = table.querySelector(`thead tr th:nth-child(${colIndex + 1})`);
                if (th) th.style.display = show ? '' : 'none';

                const rows = table.querySelectorAll('tbody tr');
                rows.forEach(row => {
                    const td = row.querySelector(`td:nth-child(${colIndex + 1})`);
                    if (td) td.style.display = show ? '' : 'none';
                });

                saveColState(colIndex, show);
            }

            function applySavedColState() {
                const state = getSavedColState();
                for (let i = 0; i < TOTAL_COLUMNS; i++) {
                    const table = document.getElementById('LedgerTable');
                    if (table) {
                        const th = table.querySelector(`thead tr th:nth-child(${i + 1})`);
                        if (th) th.style.display = state[i] ? '' : 'none';

                        const rows = table.querySelectorAll('tbody tr');
                        rows.forEach(row => {
                            const td = row.querySelector(`td:nth-child(${i + 1})`);
                            if (td) td.style.display = state[i] ? '' : 'none';
                        });
                    }
                }
                
                // Sync checkboxes
                const menu = document.getElementById('customizeMenu');
                if (menu) {
                    const checkboxes = menu.querySelectorAll('.customize-option input[type="checkbox"]');
                    checkboxes.forEach((chk, idx) => {
                        if (idx < TOTAL_COLUMNS) {
                            chk.checked = state[idx];
                        }
                    });
                }
            }

            // Resizable columns logic
            function makeTableResizable(tableId) {
                const table = document.getElementById(tableId);
                if (!table) return;

                // 1. Get the current widths while layout is still auto (natural layout)
                const cols = table.querySelectorAll('thead th');
                const naturalWidths = Array.from(cols).map(col => {
                    // Fallback to a reasonable default if column is hidden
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
                    const isApprovedBy = (idx === 8);
                    const minW = isApprovedBy ? 220 : 80;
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
                    const isApprovedBy = (idx === 8);
                    const minW = isApprovedBy ? 220 : 80;
                    let w = parseInt(col.style.width, 10) || col.offsetWidth;
                    if (w < minW) w = minW;
                    widths.push(w + 'px');
                });
                localStorage.setItem(`widths_${tableId}`, JSON.stringify(widths));
            }

            // Close filter dropdowns when clicking outside
            document.addEventListener('click', function () {
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => d.classList.remove('show'));
            });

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
                            const isApprovedBy = (idx === 8);
                            const minW = isApprovedBy ? 220 : 80;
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

            // View modal functions
            function openViewModal() {
                const modal = document.getElementById('<%= viewModalOverlay.ClientID %>');
                if (modal) modal.style.display = 'flex';
            }
            function closeViewModal() {
                const modal = document.getElementById('<%= viewModalOverlay.ClientID %>');
                if (modal) modal.style.display = 'none';
            }
            // Close modal when clicking outside
            window.addEventListener('click', function(event) {
                const modal = document.getElementById('<%= viewModalOverlay.ClientID %>');
                if (event.target === modal) {
                    closeViewModal();
                }
            });

            if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                var prm = Sys.WebForms.PageRequestManager.getInstance();
                prm.add_endRequest(function () {
                    makeTableResizable('LedgerTable');
                    applySavedColState();
                });
            }
        </script>
    </asp:Content>

