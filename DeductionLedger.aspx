<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="DeductionLedger.aspx.vb" Inherits="AttendanceHRSoftware.DeductionLedger" MasterPageFile="~/Site.Master" %>

<asp:Content ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="Content/OTLedger.css?v=<%= DateTime.Now.Ticks %>"> <!-- Reusing OTLedger CSS for consistency -->
    <link href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
    <style>
        .header-icon-container {
            width: 44px;
            height: 44px;
            background: #fee2e2;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #ef4444;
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

        .badge-deduction {
            font-size: 0.7rem;
            padding: 4px 10px;
            border-radius: 9999px;
            font-weight: 700;
            text-transform: uppercase;
        }

        .type-late { background: #fff7ed; color: #ea580c; border: 1px solid #ffedd5; }
        .type-permission { background: #f0fdf4; color: #16a34a; border: 1px solid #dcfce7; }
        .type-advance { background: #eff6ff; color: #2563eb; border: 1px solid #dbeafe; }
        .type-lop { background: #fef2f2; color: #dc2626; border: 1px solid #fee2e2; }
        .type-pf  { background: #fdf4ff; color: #9333ea; border: 1px solid #f3e8ff; }
        .type-esi { background: #fff8f1; color: #d97706; border: 1px solid #fde68a; }
        .type-other { background: #f8fafc; color: #475569; border: 1px solid #e2e8f0; }

        .amount-ded {
            color: #dc2626;
            font-weight: 800;
        }

        .center-col { text-align: center; }
        .right-col { text-align: right; }
        .badge-req { background: #f1f5f9; padding: 4px 12px; border-radius: 8px; font-weight: 700; color: #475569; }
        
        .employee-profile { display: flex; align-items: center; gap: 12px; }
        .employee-info { display: flex; flex-direction: column; }
        .employee-name { font-weight: 700; color: #1e293b; }
        .employee-role { font-size: 0.7rem; color: #94a3b8; font-weight: 600; }
        
        table tr td { padding: 16px 12px; vertical-align: middle; border-bottom: 1px solid #f1f5f9; }
    </style>
</asp:Content>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <div class="container-fluid py-4">
        <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
            <div class="header-info-group">
                <div class="header-icon-container">
                    <i class="fas fa-minus-circle"></i>
                </div>
                <div>
                    <h1 class="h1-title mb-1">Deduction Ledger</h1>
                    <p class="header-desc">Consolidated view of all employee deductions (Late, Permission, LOP, Advance).</p>
                </div>
            </div>
            <div class="filter-group shadow-none border" style="background: white; padding: 10px; border-radius: 12px; display: flex; gap: 10px;">
                <div class="d-flex align-items-center gap-2">
                    <div class="date-picker-wrapper">
                        <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                        <asp:DropDownList ID="ddlFilterEmployees" runat="server" CssClass="form-select border-0" style="background: transparent;" AutoPostBack="True" OnSelectedIndexChanged="Filter_Changed">
                        </asp:DropDownList>
                    </div>
                    <div class="vr mx-2" style="height: 30px;"></div>
                    <div class="date-picker-wrapper">
                        <span class="text-muted small fw-bold d-block mb-1 ms-1">Type</span>
                        <asp:DropDownList ID="ddlFilterType" runat="server" CssClass="form-select border-0" style="background: transparent;" AutoPostBack="True" OnSelectedIndexChanged="Filter_Changed">
                            <asp:ListItem Text="All Deductions" Value=""></asp:ListItem>
                            <asp:ListItem Text="Late Arrival" Value="Late"></asp:ListItem>
                            <asp:ListItem Text="Permission" Value="Permission"></asp:ListItem>
                            <asp:ListItem Text="Advance" Value="Advance"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="vr mx-2" style="height: 30px;"></div>
                    <div class="date-picker-wrapper">
                        <span class="text-muted small fw-bold d-block mb-1 ms-1">Period</span>
                        <asp:DropDownList ID="ddlFilterMonth" runat="server" CssClass="form-select border-0" style="background: transparent;" AutoPostBack="True" OnSelectedIndexChanged="Filter_Changed">
                        </asp:DropDownList>
                    </div>
                </div>
            </div>
        </div>

        <div class="metric-cards-row">
            <div class="metric-card">
                <div class="metric-icon" style="background: #f1f0ff; color: #7c3aed;">
                    <i class="fas fa-list"></i>
                </div>
                <div class="metric-data">
                    <span class="metric-label">Total Entries</span>
                    <div class="metric-value">
                        <asp:Literal ID="litTotalRecords" runat="server" Text="0"></asp:Literal>
                    </div>
                </div>
            </div>
            <div class="metric-card">
                <div class="metric-icon" style="background: #fef2f2; color: #ef4444;">
                    <i class="fas fa-arrow-down"></i>
                </div>
                <div class="metric-data">
                    <span class="metric-label">Total Deductions</span>
                    <div class="metric-value">
                        <asp:Literal ID="litTotalDeduction" runat="server" Text="&#8377;0.00"></asp:Literal>
                    </div>
                </div>
            </div>
        </div>

        <div class="ledger-card border-0 shadow-sm" style="background: white; border-radius: 16px; overflow: hidden;">
            <div class="table-responsive">
                <table class="w-100" id="LedgerTable">
                    <thead style="background: #EEF2FF;">
                        <tr>
                            <th id="th_col_0" style="color: #1e293b; font-size: 0.7rem; border-bottom: none; padding: 16px 24px; position: relative; cursor: default;">
                                <div class="resizer"></div><div class="col-filter-container">
                                    <span>ID / REQ NO</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterID')"></i>
                                    <div id="filterID" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search ID..." onkeyup="filterLedgerTable(this, 0)" />
                                    </div>
                                </div>
                            </th>
                            <th id="th_col_1" style="color: #1e293b; font-size: 0.7rem; border-bottom: none; text-align: left; position: relative; cursor: default;">
                                <div class="resizer"></div><div class="col-filter-container">
                                    <span>EMPLOYEE</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmployee')"></i>
                                    <div id="filterEmployee" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerTable(this, 1)" />
                                    </div>
                                </div>
                            </th>
                            <th id="th_col_2" style="color: #1e293b; font-size: 0.7rem; border-bottom: none; position: relative; cursor: default;" class="center-col">
                                <div class="resizer"></div><div class="col-filter-container" style="justify-content: center;">
                                    <span>DATE</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                                    <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Date..." onkeyup="filterLedgerTable(this, 2)" />
                                    </div>
                                </div>
                            </th>
                            <th id="th_col_3" style="color: #1e293b; font-size: 0.7rem; border-bottom: none; position: relative; cursor: default;" class="center-col">
                                <div class="resizer"></div><div class="col-filter-container" style="justify-content: center;">
                                    <span>TYPE</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterType')"></i>
                                    <div id="filterType" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Type..." onkeyup="filterLedgerTable(this, 3)" />
                                    </div>
                                </div>
                            </th>
                            <th id="th_col_4" style="color: #1e293b; font-size: 0.7rem; border-bottom: none; text-align: left; position: relative; cursor: default;">
                                <div class="resizer"></div><div class="col-filter-container">
                                    <span>DESCRIPTION</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDesc')"></i>
                                    <div id="filterDesc" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Desc..." onkeyup="filterLedgerTable(this, 4)" />
                                    </div>
                                </div>
                            </th>
                            <th id="th_col_5" style="color: #1e293b; font-size: 0.7rem; border-bottom: none; padding-right: 24px; position: relative; cursor: default;" class="right-col">
                                <div class="resizer"></div><div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                    <span>AMOUNT</span>
                                    <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                    <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                        <div class="customize-header">
                                            <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                        </div>
                                        <div class="customize-body" style="text-align: left;">
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(0, this.checked)" />
                                                <span>ID / REQ NO</span>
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
                                                <span>TYPE</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                <span>DESCRIPTION</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                <span>AMOUNT</span>
                                            </label>
                                        </div>
                                    </div>
                                </div>
                            </th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptDeductions" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td style="padding: 16px 24px;">
                                        <span class="badge-req"><%# Eval("RequestNo") %></span>
                                    </td>
                                    <td>
                                        <div class="employee-profile">
                                            <div class="employee-info">
                                                <span class="employee-name"><%# Eval("EmployeeName") %></span>
                                                <span class="employee-role"><%# Eval("EmployeeRole") %></span>
                                            </div>
                                        </div>
                                    </td>
                                    <td class="center-col" style="color: #475569; font-weight: 600;"><%# Eval("Date") %></td>
                                    <td class="center-col">
                                        <span class='<%# "badge-deduction type-" & Eval("Type").ToString().ToLower().Replace(" ", "") %>'>
                                            <%# Eval("Type") %>
                                        </span>
                                    </td>
                                    <td>
                                        <div style="max-width: 350px; font-size: 0.8rem; color: #64748b;">
                                            <%# Eval("Description") %>
                                        </div>
                                    </td>
                                    <td class="right-col amount-ded" style="padding-right: 24px;">
                                        -&#8377;<%# Eval("Amount", "{0:N2}") %>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <script type="text/javascript">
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

            // Toggle header cell by ID
            const th = document.getElementById('th_col_' + colIndex);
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
            // Column Resizer Logic
        function initResizers() {
            const table = document.getElementById('LedgerTable');
            if (!table) return;

            const cols = table.querySelectorAll('thead th');
            [].forEach.call(cols, function (col) {
                const resizer = col.querySelector('.resizer');
                if (resizer && !resizer.hasAttribute('data-bound')) {
                    resizer.setAttribute('data-bound', 'true');
                    createResizableColumn(col, resizer);
                }
            });
        }

        document.addEventListener('DOMContentLoaded', initResizers);
        // Run immediately in case DOM is already loaded
        setTimeout(initResizers, 500);

        if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(initResizers);
        }

        function createResizableColumn(col, resizer) {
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
                
                e.preventDefault();
                e.stopPropagation();
            };

            const mouseMoveHandler = function (e) {
                const dx = e.clientX - x;
                const newWidth = (w + dx) + 'px';
                col.style.width = newWidth;
                col.style.minWidth = newWidth;
                col.style.maxWidth = newWidth;
            };

            const mouseUpHandler = function () {
                document.removeEventListener('mousemove', mouseMoveHandler);
                document.removeEventListener('mouseup', mouseUpHandler);
                resizer.classList.remove('resizing');
                col.classList.remove('noselect');
            };

            resizer.addEventListener('mousedown', mouseDownHandler);
        }
    </script>
</asp:Content>
