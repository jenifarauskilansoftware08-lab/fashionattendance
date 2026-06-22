<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empOnDutyLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.empOnDutyLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        <link rel="stylesheet" href="Content/OnDutyLedger.css?v=<%= DateTime.Now.Ticks %>">
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4">
            <!-- Header Section -->
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                    <a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background='#e2e8f0';" onmouseout="this.style.background='#f1f5f9';"><i class="fas fa-arrow-left"></i></a>
                    <div class="header-icon-container" style="width: 44px; height: 44px; background: #e0f2fe; border-radius: 12px; display: flex; align-items: center; justify-content: center; color: #0284c7; margin-right:12px;">
                        <i class="fas fa-briefcase"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1" style="font-size:1.5rem; font-weight:700;">On Duty Ledger</h1>
                        <p class="header-desc" style="color:#64748b; margin:0; font-size:0.85rem;">Records of employees on official business or outside assignments.</p>
                    </div>
                </div>
                <div class="filter-group shadow-none border" style="background:#fff; border-radius:12px; padding:8px 16px;">
                    <div class="d-flex align-items-center gap-2">
                        <asp:PlaceHolder ID="PhAdminFilter" runat="server">
                            <div class="date-picker-wrapper">
                                <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                                <asp:DropDownList ID="DdlFilterEmployees" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                                    <asp:ListItem Text="All Employees" Value=""></asp:ListItem>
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
                            <asp:TextBox ID="TxtFilterDateFrom" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent" Placeholder="From Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                            <asp:TextBox ID="TxtFilterDateTo" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent" Placeholder="To Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Metric Cards Section -->
            <div class="metric-cards-row">
                <div class="metric-card">
                    <div class="metric-icon" style="background: #f1f0ff; color: #7c3aed;">
                        <i class="fas fa-briefcase"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Records</span>
                        <div class="metric-value">0</div>
                        <span class="metric-sub">On duty found</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #e9fdf6; color: #10b981;">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Approved</span>
                        <div class="metric-value">0</div>
                        <span class="metric-sub">This period</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fff9f0; color: #f59e0b;">
                        <i class="fas fa-hourglass-half"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Pending</span>
                        <div class="metric-value">0</div>
                        <span class="metric-sub">Awaiting review</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fef2f2; color: #ef4444;">
                        <i class="fas fa-times-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Rejected</span>
                        <div class="metric-value">0</div>
                        <span class="metric-sub">Declined requests</span>
                    </div>
                </div>
            </div>

            <!-- Ledger Table -->
            <div class="ledger-card border-0 shadow-sm" style="background:#fff; border-radius:16px; overflow:hidden;">
                <div class="table-header-group d-flex justify-content-between align-items-center p-3 border-bottom">
                    <div class="search-box" style="display:none !important;">
                        <i class="fas fa-search"></i>
                        <input type="text" placeholder="Search..." id="tableSearch">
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
                    <table id="LedgerTable" class="w-100">
                        <thead>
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
                                <th style="cursor: default;">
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
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>TOTAL DAYS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDays')"></i>
                                        <div id="filterDays" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Days..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>STATUS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStatus')"></i>
                                        <div id="filterStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Status..." onkeyup="filterLedgerTable(this, 6)" />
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
                                <th style="position: relative;">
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
                                                    <span>TOTAL DAYS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>STATUS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                    <span>REQUESTED ON</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody id="TBodyLedger" runat="server">
                            <asp:Repeater ID="rptOnDutyLedger" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td>
                                            <span class="badge-req">
                                                <%# Eval("RequestNo") %>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="emp-cell">
                                                <div class="emp-avatar"
                                                    style='<%# GetAvatarStyle(Eval("EmployeeName")) %>'>
                                                    <%# GetEmployeeInitials(Eval("EmployeeName")) %>
                                                </div>
                                                <div class="emp-info">
                                                    <span class="name">
                                                        <%# Eval("EmployeeName") %>
                                                    </span>
                                                    <span class="role">
                                                        <%# Eval("ApprovedByDesignation") %>
                                                    </span>
                                                </div>
                                            </div>
                                        </td>
                                        <td class="date-cell">
                                            <%# Eval("AttendanceDate", "{0:MMM dd, yyyy}" ) %>
                                        </td>
                                        <td class="purpose-cell">
                                            <%# Eval("OnDutyPurpose") %>
                                        </td>
                                        <td>
                                            <%# Eval("Details") %>
                                        </td>
                                        <td>
                                            <%# Eval("TotalDays") %>
                                        </td>
                                         <td>
                                            <span class='<%# "status-pill " & Eval("StatusClass") %>'>
                                                <%# Eval("Status") %>
                                            </span>
                                        </td>
                                        <td>
                                            <%# Eval("RequestedOn") %>
                                        </td>
                                        <td>
                                            <asp:Button ID="BtnView" runat="server" CssClass="action-btn"
                                                Text="&#128065;"
                                                CommandArgument='<%# Eval("EmployeeId") & ";" & Eval("AttendanceDate", "{0:yyyy-MM-dd}") %>'
                                                OnClick="BtnViewRow_Click" 
                                                Visible='<%# Eval("Status").ToString() = "Approved" %>' />
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>

                <!-- Pagination Section -->
                <div class="mt-4 px-3 py-3 d-flex justify-content-between align-items-center border-top">
                    <asp:Label ID="lblShowingRecords" runat="server" CssClass="text-muted small fw-medium" Text="Showing records"></asp:Label>
                    <div class="custom-pager d-flex align-items-center gap-2">
                        <a href="#" class="pager-btn-arrow disabled" style="opacity:0.4; pointer-events:none;"><i class="fas fa-chevron-left"></i></a>
                        <span class="pager-number-active">1</span>
                        <a href="#" class="pager-btn-arrow disabled" style="opacity:0.4; pointer-events:none;"><i class="fas fa-chevron-right"></i></a>
                    </div>
                </div>
            </div>
        </div>

        <div class="modal-overlay" id="modalOverlay">
            <div class="modal-box">
                <div class="modal-header">
                    <h2>View On Duty Details</h2>
                    <p>Details of the official business trip.</p>
                </div>
                <div class="modal-body">
                    <div class="form-row">
                        <div class="form-group">
                            <label for="<%= DdlModalEmpSelect.ClientID %>">Employee</label>
                            <asp:DropDownList ID="DdlModalEmpSelect" runat="server" CssClass="form-select" Enabled="false">
                                <asp:ListItem Text="Select Employee" Value="" Enabled="False" Selected="True">
                                </asp:ListItem>
                                <asp:ListItem Text="Sophia Chen" Value="Sophia Chen"></asp:ListItem>
                                <asp:ListItem Text="Marcus Miller" Value="Marcus Miller"></asp:ListItem>
                                <asp:ListItem Text="Elena Rodriguez" Value="Elena Rodriguez"></asp:ListItem>
                                <asp:ListItem Text="HRFDYL" Value="HRFDYL"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label for="<%= TxtModalDateRange.ClientID %>">Date Range</label>
                            <asp:TextBox ID="TxtModalDateRange" runat="server" CssClass="form-control"
                                placeholder="e.g., 2026-02-20 - 2026-02-22" ReadOnly="true"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label for="<%= TxtModalFromPlace.ClientID %>">From Place</label>
                            <asp:TextBox ID="TxtModalFromPlace" runat="server" CssClass="form-control"
                                placeholder="e.g., Office" ReadOnly="true"></asp:TextBox>
                        </div>
                        <div class="form-group">
                            <label for="<%= TxtModalToPlace.ClientID %>">To Place</label>
                            <asp:TextBox ID="TxtModalToPlace" runat="server" CssClass="form-control"
                                placeholder="e.g., Client Site" ReadOnly="true"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label for="<%= TxtModalPurpose.ClientID %>">Purpose</label>
                        <asp:TextBox ID="TxtModalPurpose" runat="server" CssClass="form-control"
                            placeholder="e.g., Requirement Gathering" ReadOnly="true"></asp:TextBox>
                    </div>
                    <div class="section-divider"><i class="fas fa-file-invoice"></i> Expense Log</div>
                    <div class="expense-card">
                        <div class="expense-row">
                            <label>Transport</label>
                            <asp:TextBox ID="TxtModalExpTransportDetails" runat="server" CssClass="form-control"
                                placeholder="Details" ReadOnly="true"></asp:TextBox>
                            <asp:TextBox ID="TxtModalExpTransportAmount" runat="server" CssClass="form-control"
                                TextMode="Number" placeholder="&#8377;" ReadOnly="true"></asp:TextBox>
                        </div>
                        <div class="expense-row">
                            <label>Food</label>
                            <asp:TextBox ID="TxtModalExpFoodDetails" runat="server" CssClass="form-control"
                                placeholder="Details" ReadOnly="true"></asp:TextBox>
                            <asp:TextBox ID="TxtModalExpFoodAmount" runat="server" CssClass="form-control"
                                TextMode="Number" placeholder="&#8377;" ReadOnly="true"></asp:TextBox>
                        </div>
                    </div>
                    <div class="section-divider"><i class="fas fa-hand-holding-dollar"></i> Reimbursement</div>
                    <div class="expense-card">
                        <div class="form-row" style="margin-bottom: 0;">
                            <div class="form-group">
                                <label for="<%= TxtModalAmtReceived.ClientID %>">Amount Received</label>
                                <asp:TextBox ID="TxtModalAmtReceived" runat="server" CssClass="form-control" Text="0.00"
                                    TextMode="Number" ReadOnly="true"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label for="<%= DdlModalPaymentMode.ClientID %>">Payment Mode</label>
                                <asp:DropDownList ID="DdlModalPaymentMode" runat="server" CssClass="form-select" Enabled="false">
                                    <asp:ListItem Text="UPI" Value="UPI"></asp:ListItem>
                                    <asp:ListItem Text="Cash" Value="Cash"></asp:ListItem>
                                    <asp:ListItem Text="Transfer" Value="Transfer"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <asp:Button ID="BtnModalCancel" runat="server" Text="Close" CssClass="modal-btn btn-cancel"
                        OnClientClick="closeModal(); return false;" />
                    <asp:Button ID="BtnModalSaveEntry" runat="server" Text="Save Entry" CssClass="modal-btn btn-save" Visible="false" />
                </div>
            </div>
        </div>

        <script type="text/javascript">
            const modalOverlay = document.getElementById('modalOverlay');
            function openModal() { modalOverlay.style.display = 'flex'; }
            function closeModal() { modalOverlay.style.display = 'none'; }
            window.onclick = function (event) { if (event.target == modalOverlay) closeModal(); }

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
                if (typeof flatpickr !== 'function') return;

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
            });
        </script>
    </asp:Content>
