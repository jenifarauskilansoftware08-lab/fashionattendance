<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empHalfDayLedger.aspx.vb" Inherits="AttendanceHRSoftware.empHalfDayLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        <style>
            .header-icon-container {
                width: 44px;
                height: 44px;
                background: #e0f2fe;
                border-radius: 12px;
                display: flex;
                align-items: center;
                justify-content: center;
                color: #0284c7;
            }

            .header-info-group {
                display: flex;
                align-items: flex-start;
                gap: 16px;
            }

                        /* Metric Cards Flex Layout */
            .metric-cards-row {
                display: flex;
                flex-wrap: wrap;
                gap: 20px;
                margin-bottom: 24px;
            }
            .metric-card {
                flex: 1 1 calc(33.33% - 16px);
                min-width: 200px;
                background: white;
                border-radius: 16px;
                padding: 20px;
                border: 1px solid #f1f5f9;
                box-shadow: 0 4px 6px -1px rgba(0,0,0,0.02);
                display: flex;
                align-items: flex-start;
                gap: 16px;
                transition: transform 0.2s, box-shadow 0.2s;
            }
            .metric-card:hover {
                transform: translateY(-2px);
                box-shadow: 0 10px 15px -3px rgba(0,0,0,0.05);
            }
            .metric-icon {
                width: 44px;
                height: 44px;
                border-radius: 12px;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.25rem;
                flex-shrink: 0;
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
                border-color: #0284c7;
                box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.1);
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

            .action-btn-styled.blue {
                background: #0284c7;
                color: white;
                border: none;
            }

            .action-btn-styled.blue:hover {
                background: #0369a1;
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
                background: #0284c7;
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

            .avatar-circle {
                width: 32px;
                height: 32px;
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 12px;
                font-weight: bold;
                color: white;
            }

            .info-cell {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .name-text {
                font-weight: 600;
                color: #1e293b;
                display: block;
            }

            .id-text {
                font-size: 0.7rem;
                color: #64748b;
            }

            .duration-pill {
                background: #f8fafc;
                border: 1px solid #e2e8f0;
                padding: 4px 10px;
                border-radius: 8px;
                font-size: 0.75rem;
                font-weight: 600;
                color: #475569;
                display: inline-flex;
                align-items: center;
                gap: 6px;
            }

            .reason-pill {
                max-width: 200px;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
                font-size: 0.8rem;
                color: #64748b;
            }

            .status-approved {
                color: #059669;
                background: #ecfdf5;
                padding: 4px 12px;
                border-radius: 9999px;
                font-size: 0.75rem;
                font-weight: 700;
            }

            /* Filters */
            .filter-panel {
                background: white;
                border-radius: 16px;
                padding: 20px;
                margin-bottom: 24px;
                border: 1px solid #f1f5f9;
                display: flex;
                flex-wrap: wrap;
                gap: 16px;
                align-items: flex-end;
            }

            .filter-group {
                display: flex;
                flex-direction: column;
                gap: 6px;
            }

            .filter-group label {
                font-size: 0.75rem;
                font-weight: 700;
                color: #64748b;
                text-transform: uppercase;
                letter-spacing: 0.025em;
            }

            .filter-control {
                padding: 8px 12px;
                border: 1px solid #e2e8f0;
                border-radius: 10px;
                font-size: 0.85rem;
                color: #1e293b;
                min-width: 180px;
                outline: none;
            }

            .filter-control:focus {
                border-color: #0284c7;
            }

            .empty-state {
                padding: 60px 0;
                text-align: center;
                color: #94a3b8;
            }

            .empty-state i {
                font-size: 3rem;
                margin-bottom: 16px;
                display: block;
                color: #e2e8f0;
            }

            .cl-deduction {
                color: #ef4444;
                background: #fef2f2;
                padding: 2px 8px;
                border-radius: 6px;
                font-size: 0.7rem;
                font-weight: 700;
            }
            .cl-free {
                color: #10b981;
                background: #ecfdf5;
                padding: 2px 8px;
                border-radius: 6px;
                font-size: 0.7rem;
                font-weight: 700;
            }
            .badge-status {
                padding: 4px 12px;
                border-radius: 9999px;
                font-size: 0.75rem;
                font-weight: 700;
                display: inline-block;
            }
            .status-pending {
                background: #fef9c3;
                color: #854d0e;
                border: 1px solid #fef08a;
            }
            .status-approved {
                background: #dcfce7;
                color: #166534;
                border: 1px solid #bbf7d0;
            }
            .status-rejected {
                background: #fee2e2;
                color: #991b1b;
                border: 1px solid #fecaca;
            }

            /* Column Filtering Styles */
            .col-filter-container {
                display: flex;
                align-items: center;
                justify-content: flex-start;
                gap: 6px;
                position: relative;
                width: 100%;
            }

            .filter-trigger {
                cursor: pointer;
                color: #94a3b8;
                transition: all 0.2s;
                padding: 4px;
                border-radius: 6px;
                font-size: 0.8rem;
                display: flex;
                align-items: center;
                justify-content: center;
                background: transparent;
            }

            .filter-trigger:hover {
                color: #0284c7;
                background: #e0f2fe;
            }

            .filter-dropdown {
                position: absolute !important;
                top: calc(100% + 8px);
                right: 0;
                min-width: 160px;
                background: white !important;
                border: 1px solid #e2e8f0 !important;
                border-radius: 12px !important;
                box-shadow: 0 10px 20px -5px rgba(0, 0, 0, 0.1) !important;
                padding: 6px !important;
                z-index: 1000 !important;
                display: none !important;
                transform-origin: top right;
                text-transform: none !important;
                letter-spacing: normal !important;
            }

            .filter-dropdown.show {
                display: block !important;
                animation: filterFadeIn 0.15s cubic-bezier(0.4, 0, 0.2, 1);
            }

            .filter-dropdown input {
                width: 100%;
                padding: 6px 10px;
                border: 1.5px solid #e2e8f0;
                border-radius: 8px;
                font-size: 0.75rem;
                font-weight: 600;
                color: #1e293b;
                outline: none;
                transition: all 0.2s;
                background: #f8fafc;
                height: 30px;
            }

            .filter-dropdown input:focus {
                border-color: #0284c7;
                background: white;
                box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.1);
            }

            @keyframes filterFadeIn {
                from { opacity: 0; transform: translateY(-8px) scale(0.95); }
                to { opacity: 1; transform: translateY(0) scale(1); }
            }

            /* Customize Columns Menu */
            .customize-dropdown {
                min-width: 200px !important;
                padding: 12px !important;
            }

            .customize-header {
                border-bottom: 1px solid #e2e8f0;
                padding-bottom: 8px;
                margin-bottom: 10px;
                display: flex;
                align-items: center;
                justify-content: space-between;
            }

            .customize-body {
                display: flex;
                flex-direction: column;
                gap: 8px;
                max-height: 280px;
                overflow-y: auto;
            }

            .customize-option {
                display: flex;
                align-items: center;
                gap: 10px;
                cursor: pointer;
                font-size: 0.8rem;
                font-weight: 600;
                color: #475569;
                padding: 4px 6px;
                border-radius: 6px;
                transition: background 0.2s;
            }

            .customize-option:hover {
                background: #f8fafc;
                color: #1e293b;
            }

            .customize-option input[type="checkbox"] {
                width: 16px;
                height: 16px;
                accent-color: #0284c7;
                cursor: pointer;
                margin: 0;
            }
        
            /* Table Header Theme */
            #LedgerTable thead, table thead {
                background: #EEF2FF !important;
            }
            #LedgerTable th, table th {
                position: relative;
                color: #1e293b !important;
                font-weight: 600 !important;
                border-bottom: none;
                font-size: 0.75rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                padding: 16px 24px;
            }
            #LedgerTable th span, table th span {
                color: #1e293b !important;
            }
            #LedgerTable .filter-trigger, table .filter-trigger {
                color: #64748b !important;
            }
            #LedgerTable .filter-trigger:hover, table .filter-trigger:hover {
                color: #1e293b !important;
                background: rgba(0, 0, 0, 0.05) !important;
            }
            .custom-pager .pager-btn-arrow {
                display: inline-flex; align-items: center; justify-content: center; width: 36px; height: 36px; border-radius: 8px; border: 1px solid #cbd5e1; color: #475569; text-decoration: none; transition: all 0.2s; background: #ffffff;
            }
            .custom-pager .pager-btn-arrow:hover:not([disabled]):not(.aspNetDisabled) { background: #f1f5f9; border-color: #94a3b8; color: #1e293b; }
            .custom-pager .pager-number-active {
                display: inline-flex; align-items: center; justify-content: center; width: 36px; height: 36px; border-radius: 8px; background: #7c3aed; color: white; font-weight: 700;
            }

                    .h1-title { font-size: 1.5rem; font-weight: 800; color: #1e293b; }
            .header-desc { font-size: 0.9rem; color: #64748b; margin: 0; }
            .date-picker-wrapper { display: flex; flex-direction: column; }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <asp:ScriptManagerProxy ID="smp" runat="server"></asp:ScriptManagerProxy>

        <div class="container-fluid py-4">
                        <!-- Header Section -->
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                    <a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background='#e2e8f0';" onmouseout="this.style.background='#f1f5f9';"><i class="fas fa-arrow-left"></i></a>
                    <div class="header-icon-container" style="width: 44px; height: 44px; background: #e0f2fe; border-radius: 12px; display: flex; align-items: center; justify-content: center; color: #0284c7; margin-right:12px;">
                        <i class="fas fa-calendar-check fa-lg"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1" style="font-size:1.5rem; font-weight:700;">Half Day Ledger</h1>
                        <p class="header-desc" style="color:#64748b; margin:0; font-size:0.85rem;">Review and manage half-day records and deductions.</p>
                    </div>
                </div>
                
                <div class="filter-group shadow-none border" style="background:#fff; border-radius:12px; padding:8px 16px;">
                    <asp:UpdatePanel ID="upFilters" runat="server">
                        <ContentTemplate>
                            <div class="d-flex align-items-center gap-2">
                                <asp:Literal ID="litDebug" runat="server"></asp:Literal>
                                <div class="date-picker-wrapper" style="display:none;">
                                    <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                                    <asp:DropDownList ID="ddlEmployeesFilter" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                                        <asp:ListItem Text="All Employees" Value="All"></asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                                <div class="date-picker-wrapper">
                                    <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                                    <asp:TextBox ID="txtStartDateFilter" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent" placeholder="From Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                                </div>
                                <div class="vr mx-2" style="height: 30px;"></div>
                                <div class="date-picker-wrapper">
                                    <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                                    <asp:TextBox ID="txtEndDateFilter" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent" placeholder="To Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                                </div>
                                
                                <div class="d-flex gap-2 ms-2">
                                    <asp:LinkButton ID="btnExport" runat="server" CssClass="action-btn-styled blue" OnClick="btnExport_Click">
                                        <i class="fas fa-download"></i> Export <i class="fas fa-chevron-down ms-1 small"></i>
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnClearFilters" runat="server" CssClass="action-btn-styled" OnClick="btnClearFilters_Click" Visible="false">
                                        <i class="fas fa-times"></i>
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnRefresh" runat="server" CssClass="action-btn-styled" OnClick="btnRefresh_Click" Visible="false">
                                        <i class="fas fa-sync-alt"></i>
                                    </asp:LinkButton>
                                </div>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </div>
            </div>

            <!-- Stats Bar -->
            <div class="metric-cards-row">
                <div class="metric-card">
                    <div class="metric-icon" style="background: #e0f2fe; color: #0369a1;">
                        <i class="fas fa-calendar-alt"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Half Days</span>
                        <span class="metric-value"><asp:Literal ID="litTotalHalfDays" runat="server">0</asp:Literal></span>
                        <span class="metric-sub">This Month</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #ecfdf5; color: #059669;">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Paid Half Days</span>
                        <span class="metric-value"><asp:Literal ID="litPaidHalfDays" runat="server">0</asp:Literal></span>
                        <span class="metric-sub">Complimentary/Approved</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fef2f2; color: #dc2626;">
                        <i class="fas fa-minus-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Deductions</span>
                        <span class="metric-value">&#8377;<asp:Literal ID="litTotalDeductions" runat="server">0.00</asp:Literal></span>
                        <span class="metric-sub">Salary Adjusted</span>
                    </div>
                </div>
            </div>

            <!-- Ledger Table -->
            <div class="ledger-card border">
                                <div class="table-header-group d-flex justify-content-between align-items-center p-3 border-bottom">
                    <div class="search-box" style="display:none !important;">
                        <i class="fas fa-search"></i>
                        <asp:TextBox ID="txtSearch" runat="server" placeholder="Search by name or ID..." AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                    </div>
                    <div class="d-flex align-items-center gap-2 ms-auto">
                        <span class="text-muted small fw-bold">Rows:</span>
                        <select class="filter-control py-1 px-2" style="width: auto; height: auto; font-size: 0.85rem; border:1px solid #e2e8f0; border-radius:8px;">
                            <option>10</option>
                        </select>
                        <span class="text-muted small fw-bold">rows</span>
                    </div>
                </div>

                <div class="table-responsive">
                    <asp:UpdatePanel ID="upTable" runat="server">
                        <ContentTemplate>
                            <asp:Repeater ID="rptHalfDayLedger" runat="server">
                                <HeaderTemplate>
                                    <table id="LedgerTable" class="table table-hover table-custom mb-0">
                                        <thead>
                                            <tr>
                                                <th class="ps-4" style="cursor: default;">
                                                    <div class="col-filter-container">
                                                        <span>Request No</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqNo')"></i>
                                                        <div id="filterReqNo" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Request..." onkeyup="filterLedgerTable(this, 0)" />
                                                        </div>
                                                    </div>
                                                </th>
                                                <th style="cursor: default;">
                                                    <div class="col-filter-container">
                                                        <span>Employee</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmp')"></i>
                                                        <div id="filterEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerTable(this, 1)" />
                                                        </div>
                                                    </div>
                                                </th>
                                                <th style="cursor: default;">
                                                    <div class="col-filter-container">
                                                        <span>Half Day Date</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                                                        <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Date..." onkeyup="filterLedgerTable(this, 2)" />
                                                        </div>
                                                    </div>
                                                </th>
                                                <th style="cursor: default;">
                                                    <div class="col-filter-container">
                                                        <span>Reason</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReason')"></i>
                                                        <div id="filterReason" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Reason..." onkeyup="filterLedgerTable(this, 3)" />
                                                        </div>
                                                    </div>
                                                </th>
                                                <th style="cursor: default;">
                                                    <div class="col-filter-container">
                                                        <span>Timing</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterTiming')"></i>
                                                        <div id="filterTiming" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Timing..." onkeyup="filterLedgerTable(this, 4)" />
                                                        </div>
                                                    </div>
                                                </th>
                                                <th class="text-center" style="cursor: default;">
                                                    <div class="col-filter-container">
                                                        <span>Status</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStatus')"></i>
                                                        <div id="filterStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Status..." onkeyup="filterLedgerTable(this, 5)" />
                                                        </div>
                                                    </div>
                                                </th>
                                                <th style="cursor: default;">
                                                    <div class="col-filter-container">
                                                        <span>Deduction Status</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDedStatus')"></i>
                                                        <div id="filterDedStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Status..." onkeyup="filterLedgerTable(this, 6)" />
                                                        </div>
                                                    </div>
                                                </th>
                                                <th style="cursor: default;">
                                                    <div class="col-filter-container">
                                                        <span>Deduction</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDeduction')"></i>
                                                        <div id="filterDeduction" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Deduction..." onkeyup="filterLedgerTable(this, 7)" />
                                                        </div>
                                                    </div>
                                                </th>
                                                <th class="text-end pe-4" style="cursor: default; position: relative;">
                                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                                        <span>Approved By</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppBy')"></i>
                                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                                        <div id="filterAppBy" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Approver..." onkeyup="filterLedgerTable(this, 8)" />
                                                        </div>
                                                        <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                                            <div class="customize-header">
                                                                <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                                            </div>
                                                            <div class="customize-body">
                                                                <label class="customize-option">
                                                                    <input type="checkbox" checked onchange="toggleColVisibility(0, this.checked)" />
                                                                    <span>Request No</span>
                                                                </label>
                                                                <label class="customize-option">
                                                                    <input type="checkbox" checked onchange="toggleColVisibility(1, this.checked)" />
                                                                    <span>Employee</span>
                                                                </label>
                                                                <label class="customize-option">
                                                                    <input type="checkbox" checked onchange="toggleColVisibility(2, this.checked)" />
                                                                    <span>Half Day Date</span>
                                                                </label>
                                                                <label class="customize-option">
                                                                    <input type="checkbox" checked onchange="toggleColVisibility(3, this.checked)" />
                                                                    <span>Reason</span>
                                                                </label>
                                                                <label class="customize-option">
                                                                    <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                                    <span>Timing</span>
                                                                </label>
                                                                <label class="customize-option">
                                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                                    <span>Status</span>
                                                                </label>
                                                                <label class="customize-option">
                                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                                    <span>Deduction Status</span>
                                                                </label>
                                                                <label class="customize-option">
                                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                                    <span>Deduction</span>
                                                                </label>
                                                                <label class="customize-option">
                                                                    <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                                    <span>Approved By</span>
                                                                </label>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <tr>
                                        <td class="ps-4">
                                            <span class="badge-req"><%# Eval("RequestNo") %></span>
                                        </td>
                                        <td>
                                            <div class="info-cell">
                                                <div class="avatar-circle" style="background: <%# GetAvatarColor(Container.ItemIndex) %>">
                                                    <%# Eval("Initials") %>
                                                </div>
                                                <div>
                                                    <span class="name-text"><%# Eval("EmployeeName") %></span>
                                                    <span class="id-text"><%# Eval("EmployeeId") %></span>
                                                </div>
                                            </div>
                                        </td>
                                        <td>
                                            <span class="fw-600 text-dark"><%# Eval("HalfDayDate") %></span>
                                        </td>
                                        <td>
                                            <div class="reason-pill" title='<%# Eval("Reason") %>'>
                                                <%# Eval("Reason") %>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="duration-pill">
                                                <i class="far fa-clock text-primary"></i>
                                                <%# Eval("Timing") %>
                                            </div>
                                        </td>
                                        <td class="text-center">
                                            <span class="badge-status status-<%# Eval("Status").ToString().ToLower() %>">
                                                <%# Eval("Status") %>
                                            </span>
                                        </td>
                                        <td>
                                            <%# If(Eval("IsDeduction"), "<span class='cl-deduction'>-0.5 Day Salary</span>", "<span class='cl-free'>Paid Half Day</span>") %>
                                        </td>
                                        <td>
                                            <span class="fw-bold <%# If(Eval("IsDeduction"), "text-danger", "text-success") %>">
                                                &#8377;<%# Eval("DeductionAmount", "{0:N2}") %>
                                            </span>
                                        </td>
                                        <td class="text-end pe-4">
                                            <div class="d-flex align-items-center justify-content-end gap-2">
                                                <div class="admin-avatar-sm">
                                                    <%# If(String.IsNullOrEmpty(Eval("ApprovedBy").ToString()) Or Eval("ApprovedBy").ToString() = "-", "A", Eval("ApprovedBy").ToString().Substring(0, 1).ToUpper()) %>
                                                </div>
                                                <div class="text-start">
                                                    <span class="admin-name"><%# Eval("ApprovedBy") %></span>
                                                    <span class="approval-date"><%# Eval("ApprovedAt") %></span>
                                                </div>
                                            </div>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                                <FooterTemplate>
                                        </tbody>
                                    </table>
                                    <%# If(rptHalfDayLedger.Items.Count = 0, "<div class='empty-state'><i class='fas fa-folder-open'></i>No half-day records found for the selected criteria.</div>", "") %>
                                </FooterTemplate>
                            </asp:Repeater>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </div>
            </div>
        </div>

        <script type="text/javascript">
            function initHalfDayDateFilters() {
                if (typeof flatpickr !== 'function') return;

                document.querySelectorAll(".date-filter").forEach(function (el) {
                    if (el._flatpickr) return;
                    flatpickr(el, {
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
                });
            }

            if (typeof Sys !== 'undefined' && Sys.Application) {
                Sys.Application.add_load(initHalfDayDateFilters);
            } else {
                document.addEventListener('DOMContentLoaded', initHalfDayDateFilters);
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
        </script>
    </asp:Content>
