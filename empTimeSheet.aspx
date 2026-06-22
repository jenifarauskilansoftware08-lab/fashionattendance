<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empTimeSheet.aspx.vb" MasterPageFile="~/Site.Master"
    Inherits="AttendanceHRSoftware.empTimeSheet" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
    <style>
        /* Modern Report Styles */
        .report-wrapper {
            padding: 24px;
            background: #f8fafc;
            min-height: calc(100vh - 100px);
        }

        .report-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }

        @media (max-width: 576px) {
            .report-header {
                flex-direction: column;
                align-items: center;
                text-align: center;
                gap: 16px;
                margin-bottom: 20px;
            }
            .header-title h1 {
                font-size: 1.5rem !important;
            }
            .btn-action {
                width: 100%;
                justify-content: center;
            }
            .report-wrapper {
                padding: 15px !important;
            }
        }

        .header-title h1 {
            font-size: 1.75rem;
            font-weight: 800;
            color: #1e293b;
            margin: 0;
            letter-spacing: -0.02em;
        }

        .header-title p {
            color: #64748b;
            margin: 4px 0 0 0;
            font-size: 0.95rem;
        }

        /* Filter Bar */
        .filters-container {
            background: white;
            padding: 20px;
            border-radius: 16px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.05);
            display: flex;
            gap: 20px;
            align-items: flex-end;
            margin-bottom: 24px;
            border: 1px solid #e2e8f0;
            flex-wrap: wrap;
        }

        @media (max-width: 576px) {
            .filters-container {
                flex-direction: column;
                align-items: stretch;
                padding: 15px;
                gap: 15px;
            }
            .filter-item {
                width: 100%;
            }
            .input-stylized {
                min-width: unset !important;
                width: 100%;
            }
        }

        .filter-item {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .filter-item label {
            font-size: 0.75rem;
            font-weight: 700;
            color: #475569;
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }

        .input-stylized {
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 10px 14px;
            font-size: 0.9rem;
            color: #1e293b;
            background: #f8fafc;
            min-width: 180px;
            transition: all 0.2s;
        }

        .input-stylized:focus {
            border-color: #00a67d;
            background: white;
            box-shadow: 0 0 0 3px rgba(0, 166, 125, 0.1);
            outline: none;
        }

        .btn-action {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 11px 24px;
            border-radius: 10px;
            font-weight: 700;
            font-size: 0.9rem;
            cursor: pointer;
            transition: all 0.2s;
            text-decoration: none !important;
            border: none;
        }

        .btn-primary {
            background: #00a67d;
            color: white !important;
        }

        .btn-primary:hover {
            background: #008f6b;
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(0, 166, 125, 0.2);
        }

        .btn-secondary {
            background: #d97706;
            color: white !important;
        }

        .btn-secondary:hover {
            background: #b45309;
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(217, 119, 6, 0.2);
        }

        /* Table Design */
        .table-card {
            background: white;
            border-radius: 16px;
            overflow: hidden;
            border: 1px solid #e2e8f0;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.05);
        }

        .table-responsive {
            overflow-x: auto;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
        }

        .data-table th {
            background: #f1f5f9;
            padding: 16px;
            text-align: center;
            font-size: 0.75rem;
            font-weight: 700;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            border-bottom: 2px solid #e2e8f0;
        }

        .data-table td {
            padding: 16px;
            text-align: center;
            border-bottom: 1px solid #f1f5f9;
            font-size: 0.9rem;
            color: #334155;
            font-weight: 500;
        }

        .data-table tr:hover {
            background: #fbfcfd;
        }

        /* Statuses */
        .status-badge {
            padding: 6px 12px;
            border-radius: 30px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
        }

        .status-present { background: #dcfce7; color: #166534; }
        .status-absent { background: #fee2e2; color: #991b1b; }
        .status-leave { background: #fef3c7; color: #92400e; }
        .status-halfday { background: #e0e7ff; color: #3730a3; }
        .status-onduty { background: #e0f2fe; color: #075985; }
        .status-not-marked { background: #f1f5f9; color: #64748b; }

        .time-text { font-weight: 600; color: #1e293b; }
        .duration-text { font-family: monospace; font-weight: 700; color: #0f172a; }

        @media print {
            .filters-container, .btn-action, .sidebar, .page-header { display: none !important; }
            .report-wrapper { padding: 0; background: white; }
            .table-card { border: none; box-shadow: none; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="report-wrapper">
        <div class="report-header">
            <div class="header-title">
                <h1>Time Sheet Report</h1>
                <p>Generate and view detailed attendance records and work hours.</p>
            </div>
            <div>
                <asp:LinkButton ID="btnPrint" runat="server" CssClass="btn-action btn-secondary" OnClick="btnPrint_Click">
                    <i class="fas fa-print"></i> Print Report
                </asp:LinkButton>
            </div>
        </div>

        <div class="filters-container">
            <asp:PlaceHolder ID="phAdminFilter" runat="server">
                <div class="filter-item">
                    <label>Employee</label>
                    <asp:DropDownList ID="ddlEmployeeFilter" runat="server" CssClass="input-stylized"
                        AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                    </asp:DropDownList>
                </div>
            </asp:PlaceHolder>

            <div class="filter-item">
                <label>Start Date</label>
                <asp:TextBox ID="txtStartDate" runat="server" CssClass="input-stylized date-filter"
                    AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
            </div>

            <div class="filter-item">
                <label>End Date</label>
                <asp:TextBox ID="txtEndDate" runat="server" CssClass="input-stylized date-filter"
                    AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
            </div>

            <div class="filter-item">
                <asp:LinkButton ID="btnSearch" runat="server" CssClass="btn-action btn-primary" OnClick="btnSearch_Click">
                    <i class="fas fa-search"></i> Search
                </asp:LinkButton>
            </div>
        </div>

        <div class="table-card">
            <div class="table-responsive">
                <table class="data-table" id="LedgerTable">
                    <thead>
                        <tr>
                            <th style="text-align:left; padding-left:24px; cursor: default;">
                                <div class="col-filter-container">
                                    <span>Employee</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmp')"></i>
                                    <div id="filterEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerTable(this, 0)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Date</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                                    <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Date..." onkeyup="filterLedgerTable(this, 1)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Status</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStatus')"></i>
                                    <div id="filterStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Status..." onkeyup="filterLedgerTable(this, 2)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>In Time</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterIn')"></i>
                                    <div id="filterIn" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search In Time..." onkeyup="filterLedgerTable(this, 3)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Out Time</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOut')"></i>
                                    <div id="filterOut" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Out Time..." onkeyup="filterLedgerTable(this, 4)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Work Duration</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterWorkDur')"></i>
                                    <div id="filterWorkDur" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Duration..." onkeyup="filterLedgerTable(this, 5)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Lunch Out</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterLunchOut')"></i>
                                    <div id="filterLunchOut" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Lunch Out..." onkeyup="filterLedgerTable(this, 6)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Lunch In</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterLunchIn')"></i>
                                    <div id="filterLunchIn" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Lunch In..." onkeyup="filterLedgerTable(this, 7)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Lunch Duration</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterLunchDur')"></i>
                                    <div id="filterLunchDur" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Lunch Dur..." onkeyup="filterLedgerTable(this, 8)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>OT Hours</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOT')"></i>
                                    <div id="filterOT" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search OT Hours..." onkeyup="filterLedgerTable(this, 9)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default; position: relative;">
                                <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                    <span>Permission</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPerm')"></i>
                                    <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                    <div id="filterPerm" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Permission..." onkeyup="filterLedgerTable(this, 10)" />
                                    </div>
                                    <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                        <div class="customize-header">
                                            <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                        </div>
                                        <div class="customize-body" style="text-align: left;">
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(0, this.checked)" />
                                                <span>Employee</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(1, this.checked)" />
                                                <span>Date</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(2, this.checked)" />
                                                <span>Status</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(3, this.checked)" />
                                                <span>In Time</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                <span>Out Time</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                <span>Work Duration</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                <span>Lunch Out</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                <span>Lunch In</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                <span>Lunch Duration</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(9, this.checked)" />
                                                <span>OT Hours</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(10, this.checked)" />
                                                <span>Permission</span>
                                            </label>
                                        </div>
                                    </div>
                                </div>
                            </th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptTimeSheet" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td style="text-align:left; padding-left:24px; font-weight:700;">
                                        <%# Eval("EmployeeName") %>
                                    </td>
                                    <td><%# Eval("AttendanceDate", "{0:dd-MM-yyyy}") %></td>
                                    <td>
                                        <div class="status-cell">
                                            <span class='status-badge status-<%# Eval("Status").ToString().Replace(" ", "").ToLower() %>'>
                                                <%# Eval("Status") %>
                                            </span>
                                            <%# If(Not String.IsNullOrEmpty(Eval("ApprovedBy").ToString()), 
                                                "<div style='font-size:0.7rem; color:#64748b; margin-top:4px;'>Approved by: <b>" & Eval("ApprovedBy") & "</b></div>" & 
                                                "<div style='font-size:0.65rem; color:#94a3b8;'>" & Eval("ApprovedAt") & "</div>", "") %>
                                        </div>
                                    </td>
                                    <td class="time-text"><%# Eval("InTime") %></td>
                                    <td class="time-text"><%# Eval("OutTime") %></td>
                                    <td class="duration-text"><%# GetWorkDuration(Eval("InTime"), Eval("OutTime")) %></td>
                                    <td class="time-text"><%# Eval("LunchOutTime") %></td>
                                    <td class="time-text"><%# Eval("LunchInTime") %></td>
                                    <td class="duration-text"><%# GetWorkDuration(Eval("LunchOutTime"), Eval("LunchInTime")) %></td>
                                    <td class="duration-text"><%# GetOTHours(Eval("OutTime")) %></td>
                                    <td><%# Eval("PermissionHours") %></td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        document.addEventListener('DOMContentLoaded', function () {
            if (typeof flatpickr !== 'function') return;

            flatpickr('.date-filter', {
                dateFormat: 'Y-m-d',
                altInput: true,
                altFormat: 'd/m/Y',
                allowInput: true,
                disableMobile: true,
                onChange: function (selectedDates, dateStr, instance) {
                    if (instance && instance.input) {
                        instance.input.dispatchEvent(new Event('change', { bubbles: true }));
                    }
                }
            });
        });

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
    </script>
</asp:Content>
