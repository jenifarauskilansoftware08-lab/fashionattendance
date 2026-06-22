<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empTimeChangeLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.empTimeChangeLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/PermissionLedger.css?v=<%= DateTime.Now.Ticks %>">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        <style>
            .header-icon-container { width: 44px; height: 44px; background: #fff7ed; border-radius: 12px; display: flex; align-items: center; justify-content: center; color: #f97316; }
            .header-info-group { display: flex; align-items: flex-start; gap: 16px; }
            .metric-cards-row { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 16px; margin-bottom: 24px; }
            .metric-card { background: white; border-radius: 20px; padding: 20px; border: 1px solid #f1f5f9; box-shadow: 0 4px 12px rgba(0,0,0,0.02); display: flex; align-items: center; gap: 16px; }
            .metric-icon { width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 1.2rem; }
            .metric-data { display: flex; flex-direction: column; }
            .metric-label { font-size: 0.75rem; color: #64748b; font-weight: 600; margin-bottom: 4px; }
            .metric-value { font-size: 1.1rem; font-weight: 800; color: #1e293b; }
            .metric-sub { font-size: 0.7rem; color: #94a3b8; font-weight: 500; }
            
            .table-styled-header { background: #f8fafc; border-bottom: 1px solid #f1f5f9; }
            .table-styled-header th { color: #64748b; font-size: 0.7rem; font-weight: 700; text-transform: uppercase; padding: 16px 24px; border: none; }
            .badge-req-styled { background: #fff7ed; color: #f97316; padding: 4px 12px; border-radius: 8px; font-size: 0.8rem; font-weight: 700; }
            
            .badge-pending { background: #fffbeb; color: #92400e; border-radius: 20px; padding: 6px 14px; font-size: 0.75rem; font-weight: 700; display: inline-flex; align-items: center; gap: 6px; }
            .badge-approved { background: #f0fdf4; color: #166534; border-radius: 20px; padding: 6px 14px; font-size: 0.75rem; font-weight: 700; display: inline-flex; align-items: center; gap: 6px; }
            .badge-rejected { background: #fef2f2; color: #991b1b; border-radius: 20px; padding: 6px 14px; font-size: 0.75rem; font-weight: 700; display: inline-flex; align-items: center; gap: 6px; }

            .action-btn-styled { padding: 8px 16px; border-radius: 10px; font-size: 0.85rem; font-weight: 600; display: flex; align-items: center; gap: 8px; border: 1px solid #e2e8f0; background: white; color: #475569; transition: 0.2s; cursor: pointer; }
            .action-btn-styled.orange { background: #f97316; color: white; border: none; }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4">
            <!-- Header Section -->
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                    <a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background='#e2e8f0';" onmouseout="this.style.background='#f1f5f9';"><i class="fas fa-arrow-left"></i></a>
                    <div class="header-icon-container">
                        <i class="fas fa-history"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1">Time Change Ledger</h1>
                        <p class="header-desc">Track all your approved and pending time correction requests.</p>
                    </div>
                </div>
                <div class="filter-group shadow-none border bg-white p-2" style="border-radius: 16px;">
                    <div class="d-flex align-items-center gap-2">
                        <div class="px-2">
                            <span class="text-muted small fw-bold d-block mb-1">From Date</span>
                            <asp:TextBox ID="txtFilterFromDate" runat="server" CssClass="border-0 bg-transparent small fw-bold date-filter"
                                AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="px-2">
                            <span class="text-muted small fw-bold d-block mb-1">To Date</span>
                            <asp:TextBox ID="txtFilterToDate" runat="server" CssClass="border-0 bg-transparent small fw-bold date-filter"
                                AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <asp:LinkButton ID="btnExport" runat="server" CssClass="action-btn-styled orange ms-2">
                            <i class="fas fa-download"></i> Export
                        </asp:LinkButton>
                    </div>
                </div>
            </div>

            <!-- Metric Cards -->
            <div class="metric-cards-row">
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fff7ed; color: #f97316;">
                        <i class="fas fa-file-invoice"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Requests</span>
                        <asp:Literal ID="litTotalRequests" runat="server" Text="0"></asp:Literal>
                        <span class="metric-sub">Corrections filed</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #f0fdf4; color: #166534;">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Approved</span>
                        <asp:Literal ID="litApprovedCount" runat="server" Text="0"></asp:Literal>
                        <span class="metric-sub">Confirmed changes</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fefce8; color: #a16207;">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Pending</span>
                        <asp:Literal ID="litPendingCount" runat="server" Text="0"></asp:Literal>
                        <span class="metric-sub">Awaiting review</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fef2f2; color: #991b1b;">
                        <i class="fas fa-times-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Rejected</span>
                        <asp:Literal ID="litRejectedCount" runat="server" Text="0"></asp:Literal>
                        <span class="metric-sub">Not approved</span>
                    </div>
                </div>
            </div>

            <!-- Table Section -->
            <div class="ledger-card border-0 shadow-sm bg-white" style="border-radius: 20px; overflow: hidden;">
                <div class="d-flex justify-content-between align-items-center p-4 border-bottom">
                    <div style="position: relative; width: 300px;">
                        <i class="fas fa-search" style="position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: #94a3b8;"></i>
                        <input type="text" id="tableSearch" class="form-control ps-5 border-light-subtle" placeholder="Search requests..." style="border-radius: 12px; font-size: 0.85rem;">
                    </div>
                    <div class="d-flex gap-2">
                         <button type="button" class="action-btn-styled"><i class="fas fa-filter"></i> Filter</button>
                         <button type="button" class="action-btn-styled"><i class="fas fa-sort"></i> Sort</button>
                    </div>
                </div>
                <div class="table-responsive">
                    <table class="w-100" id="LedgerTable">
                        <thead class="table-styled-header">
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
                                        <span>DATE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                                        <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Date..." onkeyup="filterLedgerTable(this, 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="text-align: left; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>TYPE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterType')"></i>
                                        <div id="filterType" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Type..." onkeyup="filterLedgerTable(this, 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="text-align: center; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>OLD TIMES</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOld')"></i>
                                        <div id="filterOld" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Old Times..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="text-align: center; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>NEW TIMES</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterNew')"></i>
                                        <div id="filterNew" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search New Times..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="text-align: left; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REASON</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReason')"></i>
                                        <div id="filterReason" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Reason..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="text-align: left; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>STATUS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStatus')"></i>
                                        <div id="filterStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Status..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="text-align: left; cursor: default; position: relative;">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>APPROVED BY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppBy')"></i>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                        <div id="filterAppBy" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Approver..." onkeyup="filterLedgerTable(this, 7)" />
                                        </div>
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
                                                    <span>DATE</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(2, this.checked)" />
                                                    <span>TYPE</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(3, this.checked)" />
                                                    <span>OLD TIMES</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                    <span>NEW TIMES</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>REASON</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>STATUS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                    <span>APPROVED BY</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptTimeChangeEntries" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td style="padding: 20px 24px;">
                                            <span class="badge-req-styled">
                                                <%# Eval("RequestNo") %>
                                            </span>
                                        </td>
                                        <td style="padding: 20px 24px; font-weight: 700; color: #1e293b; font-size: 0.9rem;">
                                            <%# Eval("TCDate") %>
                                        </td>
                                        <td style="padding: 20px 24px; color: #64748b; font-size: 0.85rem;">
                                            <%# Eval("AttType") %>
                                        </td>
                                        <td style="padding: 20px 24px; color: #94a3b8; font-size: 0.85rem; text-align: center; font-style: italic;">
                                            <%# Eval("CurrentTimes") %>
                                        </td>
                                        <td style="padding: 20px 24px; color: #059669; font-weight: 700; font-size: 0.9rem; text-align: center;">
                                            <%# Eval("NewTimes") %>
                                        </td>
                                        <td style="padding: 20px 24px; color: #475569; font-size: 0.85rem; max-width: 200px;">
                                            <%# Eval("Reason") %>
                                        </td>
                                        <td style="padding: 20px 24px;">
                                            <span class='badge-<%# Eval("Status").ToString().ToLower() %>'>
                                                <i class='<%# If(Eval("Status").ToString().ToLower() = "approved", "fas fa-check-circle", If(Eval("Status").ToString().ToLower() = "rejected", "fas fa-times-circle", "far fa-clock")) %>'></i>
                                                <%# Eval("Status") %>
                                            </span>
                                        </td>
                                        <td style="padding: 20px 24px;">
                                            <div class="d-flex align-items-center gap-2">
                                                <div class="bg-light rounded-circle d-flex align-items-center justify-content-center" style="width: 24px; height: 24px; font-size: 0.7rem; font-weight: bold; color: #64748b;">
                                                    <%# If(Eval("ApprovedBy").ToString() <> "-", Eval("ApprovedBy").ToString().Substring(0, 1), "A") %>
                                                </div>
                                                <span style="font-size: 0.85rem; font-weight: 600; color: #475569;"><%# Eval("ApprovedBy") %></span>
                                            </div>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
                <div class="p-3 border-top bg-light-subtle text-center">
                    <span class="text-muted small fw-medium">End of list</span>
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
