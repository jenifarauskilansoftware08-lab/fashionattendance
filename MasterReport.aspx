<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="MasterReport.aspx.vb"
    Inherits="AttendanceHRSoftware.MasterReport" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/MasterReport.css?v=2.2">
        <link rel="stylesheet" href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>">
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container">
            <div class="page-header-section">
                <div class="header-left">
                    <div class="header-title">
                                        <a href="Attendance.aspx" style="color:#64748b; text-decoration:none; margin-right:12px; font-size:1.25rem; display:inline-flex; align-items:center; justify-content:center; width:36px; height:36px; border-radius:10px; transition:all .2s;" onmouseover="this.style.color='#0f172a';this.style.background='#f1f5f9';" onmouseout="this.style.color='#64748b';this.style.background='transparent';" title="Back to Attendance">
                    <i class="fas fa-arrow-left"></i>
                </a><i class="far fa-file-alt"></i>
                        <h1>Staff Master Report</h1>
                    </div>
                    <div class="badges">
                        <div class="badge badge-grey">
                            <span>PERIOD COVERAGE</span>
                            <asp:Label ID="lblPeriodCoverage" runat="server">24 / 28 Days</asp:Label>
                        </div>
                        <div class="badge badge-blue">
                            <span>MONTH PERIOD</span>
                            <asp:Label ID="lblMonthPeriod" runat="server">February 2026</asp:Label>
                        </div>
                    </div>
                </div>
                <div class="filter-group">
                    <asp:DropDownList ID="ddlBranch" runat="server" CssClass="filter-input" AutoPostBack="true"
                        OnSelectedIndexChanged="Filter_Changed">
                        <asp:ListItem Text="All Branches" Value="All"></asp:ListItem>
                    </asp:DropDownList>
                    <asp:TextBox ID="txtMonthPeriod" runat="server" CssClass="filter-input" Width="180px"
                        TextMode="Month" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                    <asp:Button ID="btnPrintReport" runat="server" Text="Print Report" CssClass="print-btn"
                        OnClientClick="window.print(); return false;" />
                </div>
            </div>

            <div class="report-card">
                <div class="table-container">
                    <table id="LedgerTable">
                        <thead>
                            <tr>
                                <th style="width: 25%; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>STAFF DETAILS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStaff')"></i>
                                        <div id="filterStaff" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Staff..." onkeyup="filterLedgerTable(this, 0)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 12%; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>BRANCH</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterBranch')"></i>
                                        <div id="filterBranch" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Branch..." onkeyup="filterLedgerTable(this, 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 10%; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>ELIGIBLE/TOTAL</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEligible')"></i>
                                        <div id="filterEligible" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Eligible..." onkeyup="filterLedgerTable(this, 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 8%; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>WEEKENDS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterWeekends')"></i>
                                        <div id="filterWeekends" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Weekends..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 8%; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>PRESENT</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPresent')"></i>
                                        <div id="filterPresent" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Present..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 8%; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>HALF DAY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHalfDay')"></i>
                                        <div id="filterHalfDay" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Half Day..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 8%; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>ON DUTY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOnDuty')"></i>
                                        <div id="filterOnDuty" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search On Duty..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 8%; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>WORKED DAYS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterWorked')"></i>
                                        <div id="filterWorked" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Worked..." onkeyup="filterLedgerTable(this, 7)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 8%; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>PAID LEAVE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPaidLeave')"></i>
                                        <div id="filterPaidLeave" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Paid Leave..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 8%; cursor: default; position: relative;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>UNPAID LEAVE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterUnpaidLeave')"></i>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                        <div id="filterUnpaidLeave" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Unpaid Leave..." onkeyup="filterLedgerTable(this, 9)" />
                                        </div>
                                        <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                            <div class="customize-header">
                                                <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                            </div>
                                            <div class="customize-body" style="text-align: left;">
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(0, this.checked)" />
                                                    <span>STAFF DETAILS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(1, this.checked)" />
                                                    <span>BRANCH</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(2, this.checked)" />
                                                    <span>ELIGIBLE/TOTAL</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(3, this.checked)" />
                                                    <span>WEEKENDS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                    <span>PRESENT</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>HALF DAY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>ON DUTY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                    <span>WORKED DAYS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                    <span>PAID LEAVE</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(9, this.checked)" />
                                                    <span>UNPAID LEAVE</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(10, this.checked)" />
                                                    <span>ACTION</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                                <th style="width: 6%; cursor: default; position: relative;" class="text-end pe-4">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>ACTION</span>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptMasterReport" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td>
                                            <div class="employee-profile">
                                                <div class='<%# "avatar-box " & Eval("AvatarCssClass") %>'>
                                                    <%# Eval("Initials") %>
                                                </div>
                                                <div class="employee-info">
                                                    <span class="employee-name">
                                                        <%# Eval("Name") %>
                                                    </span>
                                                    <span class="employee-role">
                                                        <%# Eval("Role") %>
                                                    </span>
                                                </div>
                                            </div>
                                        </td>
                                        <td><span class="branch-badge">
                                                <%# Eval("Branch") %>
                                            </span></td>
                                        <td>
                                            <%# Eval("EligibleDays") %>/<%# Eval("TotalDays") %>
                                        </td>
                                        <td>
                                            <%# Eval("Weekends") %>
                                        </td>
                                        <td>
                                            <%# Eval("PresentCount") %>
                                        </td>
                                        <td class='<%# GetSubtleClass(Eval("HalfDayCount")) %>'>
                                            <%# Eval("HalfDayCount") %>
                                        </td>
                                        <td>
                                            <%# Eval("OnDutyCount") %>
                                        </td>
                                        <td style="font-weight: 700; color: #1e293b;">
                                            <%# Eval("WorkedDays", "{0:F1}" ) %>
                                        </td>
                                        <td class='<%# GetSubtleClass(Eval("PaidLeaveCount")) %>'>
                                            <%# Eval("PaidLeaveCount") %>
                                        </td>
                                        <td class='<%# GetSubtleClass(Eval("UnpaidLeaveCount")) %>'>
                                            <%# Eval("UnpaidLeaveCount") %>
                                        </td>
                                        <td class="text-end pe-4">
                                            <asp:LinkButton ID="BtnViewRow" runat="server" CssClass="action-btn" CommandArgument='<%# Eval("EmployeeId") %>'>
                                                <i class="far fa-eye"></i>
                                            </asp:LinkButton>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                        <tfoot>
                            <tr class="footer-row">
                                <td class="footer-label" colspan="3">COMPANY WIDE TOTALS</td>
                                <td>
                                    <asp:Literal ID="litTotalWeekends" runat="server"></asp:Literal>
                                </td>
                                <td>
                                    <asp:Literal ID="litTotalPresent" runat="server"></asp:Literal>
                                </td>
                                <td>
                                    <asp:Literal ID="litTotalHalfDay" runat="server"></asp:Literal>
                                </td>
                                <td>
                                    <asp:Literal ID="litTotalOnDuty" runat="server"></asp:Literal>
                                </td>
                                <td>
                                    <asp:Literal ID="litTotalWorked" runat="server"></asp:Literal>
                                </td>
                                <td>
                                    <asp:Literal ID="litTotalPaidLeave" runat="server"></asp:Literal>
                                </td>
                                <td>
                                    <asp:Literal ID="litTotalUnpaidLeave" runat="server"></asp:Literal>
                                </td>
                                <td></td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </div>
        </div>

        <script type="text/javascript">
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

                // Toggle footer cells if present
                const footerCells = table.querySelectorAll(`tfoot tr td:nth-child(${colIndex + 1})`);
                footerCells.forEach(td => {
                    if (td) td.style.display = show ? '' : 'none';
                });
            }

            // Close filter dropdowns when clicking outside
            document.addEventListener('click', function () {
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => d.classList.remove('show'));
            });
                    // Column Resizer Logic
            document.addEventListener('DOMContentLoaded', function () {
                const table = document.getElementById('LedgerTable');
                if (!table) return;

                const cols = table.querySelectorAll('thead th');
                [].forEach.call(cols, function (col) {
                    const resizer = col.querySelector('.resizer');
                    if (resizer) {
                        createResizableColumn(col, resizer);
                    }
                });
            });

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
                };

                const mouseMoveHandler = function (e) {
                    const dx = e.clientX - x;
                    col.style.width = (w + dx) + 'px';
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

