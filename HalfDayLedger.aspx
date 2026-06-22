<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="HalfDayLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.HalfDayLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/OTLedger.css?v=<%= DateTime.Now.Ticks %>">
        <style>
            .header-icon-container {
                width: 44px;
                height: 44px;
                background: #ffedd5;
                border-radius: 12px;
                display: flex;
                align-items: center;
                justify-content: center;
                color: #ea580c;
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
                border-color: #ea580c;
                box-shadow: 0 0 0 3px rgba(234, 88, 12, 0.1);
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

            .action-btn-styled.blue,
            .action-btn-styled.purple {
                background: #ea580c;
                color: white;
                border: none;
            }

            .action-btn-styled.blue:hover,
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

            .table-custom th {
                white-space: nowrap;
            }

            .admin-avatar-sm {
                width: 24px;
                height: 24px;
                border-radius: 50%;
                background: #ea580c;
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

            .filter-panel.ot-style {
                margin-bottom: 0;
                padding: 12px;
                gap: 12px;
                align-items: center;
                border-radius: 16px;
            }

            .filter-panel.ot-style .filter-group {
                gap: 0;
            }

            .filter-panel.ot-style .filter-group label {
                text-transform: none;
                letter-spacing: 0;
                margin: 0 0 4px 4px;
            }

            .filter-panel.ot-style .filter-control {
                border: 0;
                background: transparent;
                padding: 8px 12px;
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
                border-color: #ea580c;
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

            /* Column Filtering Styles */
            .col-filter-container {
                display: flex;
                align-items: center;
                justify-content: flex-start; gap: 8px;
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
                color: #ea580c;
                background: #ffedd5;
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
                border-color: #ea580c;
                background: white;
                box-shadow: 0 0 0 3px rgba(234, 88, 12, 0.1);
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
                accent-color: #ea580c;
                cursor: pointer;
                margin: 0;
            }

            /* Dark slate header styling override */
            thead {
                background: #EEF2FF !important;
                color: #1e293b !important;
            }

            .table-custom th {
                color: #1e293b !important;
                background: #EEF2FF !important;
                border-bottom: 1px solid #4a5568 !important;
                position: relative !important;
            }

            .table-custom th span {
                color: #1e293b !important;
            }

            .table-custom .filter-trigger {
                color: #64748b !important;
            }

            .table-custom .filter-trigger:hover {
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

            .action-btn {
                border: none;
                background: #f8fafc;
                color: #64748b;
                width: 36px;
                height: 36px;
                border-radius: 10px;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                cursor: pointer;
                transition: all 0.2s;
                border: 1px solid #e2e8f0;
                padding: 0;
                line-height: 1;
            }

            .action-btn:hover:not(:disabled) {
                background: #eff6ff;
                color: #3b82f6;
                border-color: #dbeafe;
                transform: translateY(-1px);
            }

            .action-btn:disabled {
                opacity: 0.5;
                cursor: not-allowed !important;
                background: #f1f5f9;
            }

            /* Modal Styling */
            .modal-overlay {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(15, 23, 42, 0.6);
                backdrop-filter: blur(4px);
                display: none;
                align-items: center;
                justify-content: center;
                z-index: 1000;
            }

            .modal-box {
                background: white;
                width: 100%;
                max-width: 500px;
                border-radius: 24px;
                padding: 32px;
                box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.15);
            }

            .modal-header {
                margin-bottom: 24px;
            }

            .modal-header h2 {
                font-size: 1.5rem;
                font-weight: 700;
                color: #0f172a;
                margin-bottom: 6px;
            }

            .modal-header p {
                font-size: 0.9rem;
                color: #64748b;
            }

            .form-label {
                display: block;
                font-size: 0.85rem;
                font-weight: 600;
                color: #334155;
                margin-bottom: 8px;
            }

            .modal-footer {
                display: flex;
                gap: 12px;
                margin-top: 32px;
                justify-content: flex-end;
            }

            .modal-btn {
                padding: 12px 24px;
                border-radius: 12px;
                font-weight: 700;
                font-size: 0.9rem;
                cursor: pointer;
                transition: all 0.2s;
                border: none;
            }

            .btn-cancel {
                background: #f1f5f9;
                color: #475569;
            }

            .btn-cancel:hover {
                background: #e2e8f0;
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <asp:ScriptManagerProxy ID="smp" runat="server"></asp:ScriptManagerProxy>

        <div class="container-fluid py-4">
            <!-- Header Section -->
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                    <a href="Attendance.aspx" style="color:#64748b; text-decoration:none; margin-right:12px; font-size:1.25rem; display:inline-flex; align-items:center; justify-content:center; width:36px; height:36px; border-radius:10px; transition:all .2s;" onmouseover="this.style.color='#0f172a';this.style.background='#f1f5f9';" onmouseout="this.style.color='#64748b';this.style.background='transparent';" title="Back to Attendance">
                        <i class="fas fa-arrow-left"></i>
                    </a>
                    <div class="header-icon-container">
                        <i class="fas fa-calendar-day fa-lg"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1">Half Day Ledger</h1>
                        <p class="header-desc">Track half-day records, deductions and approvals.</p>
                    </div>
                </div>
                <asp:UpdatePanel ID="upFilters" runat="server">
                    <ContentTemplate>
                        <div class="filter-panel ot-style shadow-none border">
                            <div class="filter-group">
                                <label>Employee</label>
                                <asp:DropDownList ID="ddlEmployeesFilter" runat="server" CssClass="filter-control" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                                    <asp:ListItem Text="All Employees" Value="All"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="vr mx-2" style="height: 30px;"></div>
                            <div class="filter-group">
                                <label>From Date</label>
                                <asp:TextBox ID="txtStartDateFilter" runat="server" CssClass="filter-control" TextMode="Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                            </div>
                            <div class="vr mx-2" style="height: 30px;"></div>
                            <div class="filter-group">
                                <label>To Date</label>
                                <asp:TextBox ID="txtEndDateFilter" runat="server" CssClass="filter-control" TextMode="Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                            </div>
                            <asp:LinkButton ID="btnClearFilters" runat="server" CssClass="action-btn-styled ms-2" OnClick="btnClearFilters_Click">
                                <i class="fas fa-rotate-left"></i> Reset
                            </asp:LinkButton>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>

            <!-- Stats Bar -->
            <div class="metric-cards-row">
                <div class="metric-card">
                    <div class="metric-icon" style="background: #f1f0ff; color: #7c3aed;">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Records</span>
                        <span class="metric-value"><asp:Literal ID="litTotalHalfDays" runat="server">0</asp:Literal></span>
                        <span class="metric-sub">Half-day requests</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #e9fdf6; color: #10b981;">
                        <i class="fas fa-calendar-alt"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Date Range</span>
                        <span class="metric-value"><asp:Literal ID="litDateRange" runat="server">0 Days</asp:Literal></span>
                        <span class="metric-sub"><asp:Literal ID="litDateRangeSub" runat="server">-</asp:Literal></span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fff9f0; color: #f59e0b;">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Paid Half Days</span>
                        <span class="metric-value"><asp:Literal ID="litPaidHalfDays" runat="server">0</asp:Literal></span>
                        <span class="metric-sub">Complimentary/approved</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fef2f2; color: #ef4444;">
                        <i class="fas fa-minus-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Deductions</span>
                        <span class="metric-value">&#8377;<asp:Literal ID="litTotalDeductions" runat="server">0.00</asp:Literal></span>
                        <span class="metric-sub">Salary Adjusted</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #effef5; color: #22c55e;">
                        <i class="fas fa-hand-holding-usd"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Avg Deduction</span>
                        <span class="metric-value">&#8377;<asp:Literal ID="litAvgDeduction" runat="server">0.00</asp:Literal></span>
                        <span class="metric-sub">Per deduction</span>
                    </div>
                </div>
            </div>

            <!-- Ledger Table -->
            <div class="ledger-card border">
                <div class="ledger-table-controls d-flex justify-content-between align-items-center mb-0 px-3 py-3 border-bottom">
                    <span class="text-muted small fw-medium">
                        <asp:Literal ID="litShowingRecords" runat="server">Showing 0 records</asp:Literal>
                    </span>
                    <div class="d-flex align-items-center gap-2">
                        <span class="small text-muted fw-bold">Rows:</span>
                        <select class="bg-white px-3 py-2 rounded-3 shadow-sm border border-light" style="width:90px;">
                            <option>5</option>
                            <option selected>10</option>
                            <option>25</option>
                            <option>50</option>
                            <option>100</option>
                        </select>
                    </div>
                </div>
                <div class="table-responsive">
                    <asp:UpdatePanel ID="upTable" runat="server">
                        <ContentTemplate>
                            <asp:Repeater ID="rptHalfDayLedger" runat="server">
                                <HeaderTemplate>
                                    <table id="LedgerTable" class="w-100">
                                        <thead style="background: #EEF2FF;">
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
                                                <th style="cursor: default;">
                                                    <div class="col-filter-container">
                                                        <span>Deduction Status</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDedStatus')"></i>
                                                        <div id="filterDedStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Status..." onkeyup="filterLedgerTable(this, 5)" />
                                                        </div>
                                                    </div>
                                                </th>
                                                <th style="cursor: default;">
                                                    <div class="col-filter-container">
                                                        <span>Deduction</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDeduction')"></i>
                                                        <div id="filterDeduction" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Deduction..." onkeyup="filterLedgerTable(this, 6)" />
                                                        </div>
                                                    </div>
                                                </th>
                                                <th style="cursor: default;">
                                                    <div class="col-filter-container">
                                                        <span>Approved By</span>
                                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppBy')"></i>
                                                        <div id="filterAppBy" class="filter-dropdown" onclick="event.stopPropagation()">
                                                            <input type="text" placeholder="Search Approver..." onkeyup="filterLedgerTable(this, 7)" />
                                                        </div>
                                                    </div>
                                                </th>
                                                <th class="text-end pe-4" style="cursor: default; position: relative;">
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
                                                                    <span>Deduction Status</span>
                                                                </label>
                                                                <label class="customize-option">
                                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                                    <span>Deduction</span>
                                                                </label>
                                                                <label class="customize-option">
                                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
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
                                        <td>
                                            <%# If(Eval("IsDeduction"), "<span class='cl-deduction'>-0.5 Day Salary</span>", "<span class='cl-free'>Paid Half Day</span>") %>
                                        </td>
                                        <td>
                                            <span class="fw-bold <%# If(Eval("IsDeduction"), "text-danger", "text-success") %>">
                                                &#8377;<%# Eval("DeductionAmount", "{0:N2}") %>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="d-flex align-items-center gap-2">
                                                <div class="admin-avatar-sm">
                                                    <%# If(String.IsNullOrEmpty(Eval("ApprovedBy").ToString()) Or Eval("ApprovedBy").ToString() = "-", "A", Eval("ApprovedBy").ToString().Substring(0, 1).ToUpper()) %>
                                                </div>
                                                <div class="text-start">
                                                    <span class="admin-name"><%# Eval("ApprovedBy") %></span>
                                                    <span class="approval-date"><%# Eval("ApprovedAt") %></span>
                                                </div>
                                            </div>
                                        </td>
                                        <td class="text-end pe-4">
                                            <asp:Button ID="BtnViewRow" runat="server" CssClass="action-btn"
                                                Text="&#128065;"
                                                CommandArgument='<%# Eval("EmployeeId") & ";" & Eval("HalfDayDate") %>'
                                                OnClick="BtnViewRow_Click" />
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

        <!-- Half Day View Details Modal -->
        <div class="modal-overlay" id="viewModalOverlay" runat="server" style="display: none;">
            <div class="modal-box">
                <div class="modal-header">
                    <h2>View Half Day Record</h2>
                    <p>Detailed information for this entry</p>
                </div>
                <div class="modal-body">
                    <!-- Employee Details Header -->
                    <div style="display: flex; align-items: center; gap: 16px; margin-bottom: 24px; padding-bottom: 16px; border-bottom: 1px solid #f1f5f9;">
                        <div class="avatar-circle" style="width: 56px; height: 56px; border-radius: 50%; background: #0284c7; display: flex; align-items: center; justify-content: center; font-weight: bold; color: white; font-size: 20px;">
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
                    <div style="display: grid; grid-template-columns: repeat(2, 1fr); gap: 16px; margin-bottom: 24px;">
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Request No</span>
                            <span style="font-weight: 600; color: #1e293b; font-size: 0.9rem;">
                                <asp:Label ID="lblModalReqNo" runat="server" />
                            </span>
                        </div>
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Half Day Date</span>
                            <span style="font-weight: 600; color: #1e293b; font-size: 0.9rem;">
                                <asp:Label ID="lblModalDate" runat="server" />
                            </span>
                        </div>
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Timing</span>
                            <span style="font-weight: 600; color: #1e293b; font-size: 0.9rem;">
                                <asp:Label ID="lblModalTiming" runat="server" />
                            </span>
                        </div>
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Deduction Status</span>
                            <span style="font-weight: 700; color: #d97706; font-size: 0.9rem;">
                                <asp:Label ID="lblModalDedStatus" runat="server" />
                            </span>
                        </div>
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Deduction</span>
                            <span style="font-weight: 700; color: #dc2626; font-size: 0.9rem;">
                                <asp:Label ID="lblModalDeduction" runat="server" />
                            </span>
                        </div>
                        <div>
                            <span class="form-label" style="margin-bottom: 4px;">Approved By</span>
                            <span style="font-weight: 600; color: #1e293b; font-size: 0.9rem;">
                                <asp:Label ID="lblModalApprovedBy" runat="server" />
                            </span>
                        </div>
                    </div>

                    <div style="margin-bottom: 24px;">
                        <span class="form-label" style="margin-bottom: 4px;">Reason</span>
                        <div style="padding: 12px; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; color: #475569; font-size: 0.9rem; min-height: 60px; word-break: break-all; text-align: left;">
                            <asp:Label ID="lblModalReason" runat="server" />
                        </div>
                    </div>
                </div>
                <div class="modal-footer" style="margin-top: 0; padding-top: 16px; border-top: 1px solid #f1f5f9;">
                    <button type="button" class="modal-btn btn-cancel" onclick="closeViewModal();">Close</button>
                </div>
            </div>
        </div>

        <script type="text/javascript">
            function closeViewModal() {
                const overlay = document.getElementById('<%= viewModalOverlay.ClientID %>');
                if (overlay) {
                    overlay.style.display = 'none';
                }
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
                    const isApprovedByOrEmployee = (idx === 1 || idx === 7);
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
                    const isApprovedByOrEmployee = (idx === 1 || idx === 7);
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
                            const isApprovedByOrEmployee = (idx === 1 || idx === 7);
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

