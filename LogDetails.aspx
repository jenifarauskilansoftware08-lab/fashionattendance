<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="LogDetails.aspx.vb" Inherits="AttendanceHRSoftware.LogDetails" MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    <style>
        :root {
            --primary: #4f46e5;
            --primary-light: #818cf8;
            --success: #10b981;
            --warning: #f59e0b;
            --danger: #ef4444;
            --gray-100: #f3f4f6;
            --gray-200: #e5e7eb;
            --gray-300: #d1d5db;
            --gray-500: #6b7280;
            --gray-700: #374151;
            --white: #ffffff;
            --shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1);
        }


        /* ── Header ─────────────────────────────────────────────────────────── */
        .page-header-section {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            background: linear-gradient(135deg, var(--white), var(--gray-100));
            padding: 2rem;
            border-radius: 1rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--gray-200);
        }

        .header-content h1 {
            font-size: 1.875rem;
            font-weight: 800;
            color: var(--gray-700);
            margin: 0;
            letter-spacing: -0.025em;
        }

        .header-content p {
            color: var(--gray-500);
            margin: 0.25rem 0 0 0;
            font-size: 0.95rem;
        }

        .stats-badge {
            background: var(--primary);
            color: white;
            padding: 0.5rem 1.25rem;
            border-radius: 2rem;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            box-shadow: 0 4px 10px rgba(79, 70, 229, 0.3);
        }

        /* ── Filter Bar ────────────────────────────────────────────────────── */
        .filters-panel {
            background: white;
            padding: 1.5rem;
            border-radius: 1rem;
            box-shadow: var(--shadow);
            margin-bottom: 2rem;
            border: 1px solid var(--gray-200);
            display: grid;
            grid-template-columns: 1.2fr 1fr 1fr 2.5fr;
            gap: 1.25rem;
            align-items: flex-end;
        }

        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }

        .filter-group label {
            font-size: 0.825rem;
            font-weight: 600;
            color: var(--gray-500);
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }

        .form-control-custom {
            height: 2.75rem;
            padding: 0.5rem 1rem;
            border-radius: 0.625rem;
            border: 1.5px solid var(--gray-200);
            outline: none;
            transition: border-color 0.2s, box-shadow 0.2s;
            background-color: var(--gray-100);
            font-size: 0.95rem;
        }

        .form-control-custom:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(79, 70, 229, 0.1);
            background-color: white;
        }

        .btn-search {
            height: 2.75rem;
            background: var(--primary);
            color: white;
            border: none;
            padding: 0 1.5rem;
            border-radius: 0.625rem;
            font-weight: 600;
            cursor: pointer;
            transition: filter 0.2s, transform 0.1s;
        }

        .btn-search:hover {
            filter: brightness(1.1);
        }

        .btn-search:active {
            transform: scale(0.98);
        }

        /* ── Log Table ─────────────────────────────────────────────────────── */
        .logs-card {
            background: white;
            border-radius: 1rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--gray-200);
            overflow: hidden;
        }

        .table-responsive {
            overflow-x: auto;
        }

        .log-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 0.95rem;
        }

        .log-table th {
            background: var(--gray-100);
            padding: 1rem;
            text-align: left;
            font-weight: 700;
            color: var(--gray-700);
            border-bottom: 2px solid var(--gray-200);
            white-space: nowrap;
        }

        .log-table td {
            padding: 1rem;
            border-bottom: 1px solid var(--gray-100);
            vertical-align: middle;
        }

        .log-table tr:hover {
            background-color: var(--gray-100);
        }

        /* ── Log Components ────────────────────────────────────────────────── */
        .log-time {
            display: flex;
            flex-direction: column;
        }

        .time-val {
            font-weight: 700;
            color: var(--gray-700);
            font-size: 1rem;
        }

        .date-val {
            font-size: 0.8rem;
            color: var(--gray-500);
        }

        .emp-info {
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .log-avatar {
            width: 56px;
            height: 56px;
            border-radius: 50%;
            background: #f1f5f9;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            color: #64748b;
            font-size: 1rem;
            overflow: hidden;
            border: 2px solid #fff;
            box-shadow: 0 2px 4px rgba(0,0,0,0.05);
            flex-shrink: 0;
        }

        .log-avatar-img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .branch-badge {
            font-size: 0.75rem;
            background: #e0e7ff;
            color: #4338ca;
            padding: 0.25rem 0.5rem;
            border-radius: 0.375rem;
            font-weight: 600;
        }

        .category-pill {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.375rem 0.75rem;
            border-radius: 2rem;
            font-weight: 600;
            font-size: 0.825rem;
            background: var(--gray-100);
            color: var(--gray-700);
            white-space: nowrap;
        }

        .cat-punch { background: #ecfdf5; color: #059669; }
        .cat-leave { background: #fff1f2; color: #e11d48; }
        .cat-perm  { background: #eff6ff; color: #2563eb; }
        .cat-ot    { background: #fef3c7; color: #d97706; }
        .cat-correction { background: #fdf4ff; color: #c026d3; }

        .status-badge {
            padding: 0.375rem 0.75rem;
            border-radius: 2rem;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
        }

        .status-approved { background: #d1fae5; color: #065f46; } /* Present / Approved */
        .status-pending  { background: #fef3c7; color: #92400e; }
        .status-rejected { background: #fee2e2; color: #991b1b; }

        .details-text {
            color: var(--gray-500);
            font-size: 0.85rem;
            max-width: 400px;
            overflow: hidden;
            text-overflow: ellipsis;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            line-clamp: 2;
            -webkit-box-orient: vertical;
        }

        .req-no {
            font-family: 'Courier New', Courier, monospace;
            font-weight: bold;
            color: var(--primary);
            background: #eef2ff;
            padding: 0.1rem 0.3rem;
            border-radius: 4px;
        }

        /* ── Mobile Optimization ─────────────────────────────────────────── */
        @media (max-width: 1100px) {
            .filters-panel {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 768px) {
            .page-header-section {
                flex-direction: column;
                gap: 1rem;
                text-align: center;
                padding: 1.5rem;
            }

            .filters-panel {
                grid-template-columns: 1fr;
            }

            .log-table th:nth-child(3), 
            .log-table td:nth-child(3),
            .log-table th:nth-child(4), 
            .log-table td:nth-child(4) {
                display: none; /* Hide Branch/Employee on very small devices if needed */
            }
        }

        /* Column Filter Popup Styles */
        .header-cell-container {
            position: relative;
            display: flex;
            align-items: center;
            justify-content: flex-start;
            gap: 5px;
        }

        .filter-popup {
            position: absolute;
            top: 100%;
            left: 0;
            background: white;
            border: 1px solid var(--gray-200);
            box-shadow: var(--shadow);
            padding: 12px;
            border-radius: 10px;
            z-index: 1000;
            display: none;
            min-width: 200px;
            margin-top: 8px;
            text-align: left;
            text-transform: none;
        }

        .filter-popup.show {
            display: block;
            animation: slideDown 0.2s ease-out;
        }

        @keyframes slideDown {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .filter-input {
            width: 100%;
            padding: 8px 12px;
            border: 1.5px solid var(--gray-200);
            border-radius: 6px;
            font-size: 0.85rem;
            outline: none;
            background: var(--white);
            color: var(--gray-700);
        }

        .dropdown-header-title {
            font-size: 0.7rem;
            font-weight: 800;
            color: var(--gray-500);
            text-transform: uppercase;
            letter-spacing: 0.05em;
            margin-bottom: 8px;
            padding-bottom: 4px;
            border-bottom: 1px solid var(--gray-200);
            text-align: left;
        }

        .dropdown-checkbox-item {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 6px;
            font-size: 0.85rem;
            color: var(--gray-700);
            font-weight: 500;
            text-align: left;
        }

        .dropdown-checkbox-item input {
            cursor: pointer;
        }

        .dropdown-checkbox-item label {
            cursor: pointer;
            margin: 0;
            font-weight: 500;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container-fluid py-4">
        <!-- ── Page Header ── -->
        <div class="page-header-section">
            <div class="header-content">
                <h1>Log Details</h1>
                <p>Unified chronological audit of all employee actions and attendance events.</p>
            </div>
            <div class="stats-badge">
                <i class="fas fa-layer-group"></i>
                <asp:Literal ID="litTotalCount" runat="server">0</asp:Literal> Items in View
            </div>
        </div>

        <!-- ── Filters ── -->
        <div class="filters-panel">
            <div class="filter-group">
                <label>Date Range</label>
                <asp:TextBox ID="txtDateRange" runat="server" CssClass="form-control-custom datepicker" placeholder="Select Period"
                    AutoPostBack="true" OnTextChanged="btnSearch_Click"></asp:TextBox>
            </div>

            <div class="filter-group">
                <label>Branch</label>
                <asp:DropDownList ID="ddlBranch" runat="server" CssClass="form-control-custom">
                    <asp:ListItem Text="All Branches" Value="All"></asp:ListItem>
                    <asp:ListItem Text="Coimbatore" Value="Coimbatore"></asp:ListItem>
                    <asp:ListItem Text="Chennai" Value="Chennai"></asp:ListItem>
                    <asp:ListItem Text="Hyderabad" Value="Hyderabad"></asp:ListItem>
                    <asp:ListItem Text="Bengaluru" Value="Bengaluru"></asp:ListItem>
                    <asp:ListItem Text="Pune" Value="Pune"></asp:ListItem>
                </asp:DropDownList>
            </div>

            <div class="filter-group">
                <label>Event Type</label>
                <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-control-custom">
                    <asp:ListItem Text="All Activities" Value="All"></asp:ListItem>
                    <asp:ListItem Text="Punch (In/Out/Lunch)" Value="Punch"></asp:ListItem>
                    <asp:ListItem Text="Leave Requests" Value="Leave"></asp:ListItem>
                    <asp:ListItem Text="Permission Log" Value="Permission"></asp:ListItem>
                    <asp:ListItem Text="Advance Requests" Value="Advance Request"></asp:ListItem>
                    <asp:ListItem Text="OT Registration" Value="OT Reg"></asp:ListItem>
                    <asp:ListItem Text="OnDuty Log" Value="Onduty"></asp:ListItem>
                    <asp:ListItem Text="Late Arrival" Value="Late Arrival"></asp:ListItem>
                    <asp:ListItem Text="Time Change" Value="Time Change"></asp:ListItem>
                    <asp:ListItem Text="Missed Log Corrections" Value="Missed Log"></asp:ListItem>
                    <asp:ListItem Text="Task Delegations & Updates" Value="Tasks"></asp:ListItem>
                    <asp:ListItem Text="Work Entry Reports" Value="Work Entry"></asp:ListItem>
                </asp:DropDownList>
            </div>

            <div class="filter-group">
                <label>Search Staff</label>
                <asp:TextBox ID="txtSearchName" runat="server" CssClass="form-control-custom" placeholder="Name or ID..."></asp:TextBox>
            </div>

            <div class="filter-group" style="display:none;">
                <asp:Button ID="btnSearch" runat="server" Text="Apply Filters" CssClass="btn-search" OnClick="btnSearch_Click" />
            </div>
        </div>

        <!-- ── Logs Content ── -->
        <div class="logs-card">
            <div class="table-responsive">
                <table class="log-table" id="logTable">
                    <thead>
                        <tr>
                            <th>
                                <div class="header-cell-container">
                                    Time & Date
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'timedate')" style="font-size: 0.75rem; color: #94a3b8; cursor: pointer; margin-left: 5px;"></i>
                                    <div id="popup_timedate" class="filter-popup" onclick="event.stopPropagation()">
                                        <input type="text" class="filter-input" data-col="0" placeholder="Search..." onkeyup="filterLogs()" />
                                    </div>
                                </div>
                            </th>
                            <th>
                                <div class="header-cell-container">
                                    Staff Member
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'staffmember')" style="font-size: 0.75rem; color: #94a3b8; cursor: pointer; margin-left: 5px;"></i>
                                    <div id="popup_staffmember" class="filter-popup" onclick="event.stopPropagation()">
                                        <input type="text" class="filter-input" data-col="1" placeholder="Search..." onkeyup="filterLogs()" />
                                    </div>
                                </div>
                            </th>
                            <th>
                                <div class="header-cell-container">
                                    Branch
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'branch')" style="font-size: 0.75rem; color: #94a3b8; cursor: pointer; margin-left: 5px;"></i>
                                    <div id="popup_branch" class="filter-popup" onclick="event.stopPropagation()">
                                        <input type="text" class="filter-input" data-col="2" placeholder="Search..." onkeyup="filterLogs()" />
                                    </div>
                                </div>
                            </th>
                            <th style="width:180px;">
                                <div class="header-cell-container">
                                    Activity Type
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'activitytype')" style="font-size: 0.75rem; color: #94a3b8; cursor: pointer; margin-left: 5px;"></i>
                                    <div id="popup_activitytype" class="filter-popup" onclick="event.stopPropagation()">
                                        <input type="text" class="filter-input" data-col="3" placeholder="Search..." onkeyup="filterLogs()" />
                                    </div>
                                </div>
                            </th>
                            <th>
                                <div class="header-cell-container">
                                    Description
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'description')" style="font-size: 0.75rem; color: #94a3b8; cursor: pointer; margin-left: 5px;"></i>
                                    <div id="popup_description" class="filter-popup" onclick="event.stopPropagation()">
                                        <input type="text" class="filter-input" data-col="4" placeholder="Search..." onkeyup="filterLogs()" />
                                    </div>
                                </div>
                            </th>
                            <th>
                                <div class="header-cell-container" style="position: relative;">
                                    Status
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'status')" style="font-size: 0.75rem; color: #94a3b8; cursor: pointer; margin-left: 5px;"></i>
                                    <div id="popup_status" class="filter-popup" onclick="event.stopPropagation()">
                                        <input type="text" class="filter-input" data-col="5" placeholder="Search..." onkeyup="filterLogs()" />
                                    </div>
                                    <i class="fas fa-cog filter-trigger" onclick="toggleCustomizePopup(event)" style="font-size: 0.8rem; color: #94a3b8; cursor: pointer; margin-left: auto;"></i>
                                    <div id="popup_customize" class="filter-popup" style="left: auto; right: 0; min-width: 200px; padding: 12px; border-radius: 12px; background: white;" onclick="event.stopPropagation()">
                                        <div class="dropdown-header-title">Customize Columns</div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="chk_col_0" checked onclick="toggleColVisibility(0, this.checked)" />
                                            <label for="chk_col_0">Time & Date</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="chk_col_1" checked onclick="toggleColVisibility(1, this.checked)" />
                                            <label for="chk_col_1">Staff Member</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="chk_col_2" checked onclick="toggleColVisibility(2, this.checked)" />
                                            <label for="chk_col_2">Branch</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="chk_col_3" checked onclick="toggleColVisibility(3, this.checked)" />
                                            <label for="chk_col_3">Activity Type</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="chk_col_4" checked onclick="toggleColVisibility(4, this.checked)" />
                                            <label for="chk_col_4">Description</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="chk_col_5" checked onclick="toggleColVisibility(5, this.checked)" />
                                            <label for="chk_col_5">Status</label>
                                        </div>
                                    </div>
                                </div>
                            </th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptLogs" runat="server">
                            <ItemTemplate>
                                <tr class="log-row" 
                                    data-staff="<%# Eval("EmployeeName").ToString().ToLower() %> <%# Eval("EmployeeId").ToString().ToLower() %>"
                                    data-branch="<%# Eval("Branch") %>"
                                    data-category="<%# Eval("Category") %>">
                                    <td>
                                        <div class="log-time">
                                            <span class="time-val"><%# Eval("EventTime", "{0:hh:mm tt}") %></span>
                                            <span class="date-val"><%# Eval("EventTime", "{0:dd MMM yyyy}") %></span>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="emp-info">
                                            <div class="log-avatar">
                                                <%# If(Not String.IsNullOrEmpty(Eval("PhotoPath").ToString()), 
                                                    "<img src='" & Eval("PhotoPath").ToString() & "' class='log-avatar-img' />", 
                                                    If(Eval("EmployeeName") IsNot Nothing AndAlso Eval("EmployeeName").ToString().Length > 0, Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>
                                            </div>
                                            <div class="emp-details">
                                                <div style="font-weight:700; color:#1f2937;"><%# Eval("EmployeeName") %></div>
                                                <div style="font-size:0.75rem; color:#6b7280;">ID: <%# Eval("EmployeeId") %></div>
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <span class="branch-badge"><%# Eval("Branch") %></span>
                                    </td>
                                    <td>
                                        <div class="category-pill">
                                            <i class='fas <%# GetCategoryIcon(Eval("Category").ToString()) %>'></i>
                                            <%# Eval("Category") %>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="details-text">
                                            <%# If(Eval("RequestNo") IsNot Nothing AndAlso Not String.IsNullOrEmpty(Eval("RequestNo").ToString()), "<span class='req-no'>#" & Eval("RequestNo").ToString() & "</span> ", "") %> 
                                            <%# Eval("Description") %>
                                        </div>
                                    </td>
                                    <td>
                                        <span class='status-badge <%# GetStatusCss(Eval("Status").ToString()) %>'>
                                            <%# Eval("Status") %>
                                        </span>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
    <script>
        function filterLogs() {
            const searchVal = document.getElementById('<%= txtSearchName.ClientID %>').value.toLowerCase();
            const branchVal = document.getElementById('<%= ddlBranch.ClientID %>').value;
            const typeVal = document.getElementById('<%= ddlCategory.ClientID %>').value;
            const rows = document.querySelectorAll('.log-row');
            
            // Get all column filter inputs
            const filterInputs = [];
            const headerRow = document.querySelector('#logTable thead tr');
            if (headerRow) {
                const inputs = headerRow.querySelectorAll('.filter-input');
                inputs.forEach(input => {
                    const colIndex = parseInt(input.getAttribute('data-col'));
                    const val = input.value.trim().toLowerCase();
                    if (!isNaN(colIndex)) {
                        filterInputs.push({ colIndex: colIndex, value: val });
                    }
                });
            }
            
            let visibleCount = 0;

            rows.forEach(row => {
                const staff = row.getAttribute('data-staff');
                const branch = row.getAttribute('data-branch');
                const category = row.getAttribute('data-category');

                const matchesSearch = !searchVal || staff.includes(searchVal);
                const matchesBranch = branchVal === 'All' || branch === branchVal;
                
                // Flexible match for category (Punch, Leave, etc.)
                let matchesType = (typeVal === 'All');
                if (!matchesType) {
                    if (typeVal === 'Punch') {
                        matchesType = category.includes('Punch') || category.includes('Lunch');
                    } else if (typeVal === 'Tasks') {
                        matchesType = category.includes('Task'); // Handles "Tasks" and "Task Update"
                    } else if (typeVal === 'Work Entry') {
                        matchesType = category.includes('Work Entry');
                    } else {
                        matchesType = (category === typeVal || category.toUpperCase() === typeVal.toUpperCase());
                    }
                }

                // Check column filters
                let matchesColFilters = true;
                for (let f = 0; f < filterInputs.length; f++) {
                    const filter = filterInputs[f];
                    if (filter.value === "") continue;
                    
                    const cell = row.cells[filter.colIndex];
                    if (cell) {
                        const cellText = (cell.textContent || cell.innerText || "").trim().toLowerCase();
                        if (cellText.indexOf(filter.value) === -1) {
                            matchesColFilters = false;
                            break;
                        }
                    } else {
                        matchesColFilters = false;
                        break;
                    }
                }

                if (matchesSearch && matchesBranch && matchesType && matchesColFilters) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });

            // Update visible counter
            const counter = document.querySelector('.stats-badge .aspNetLiteral') || document.querySelector('.stats-badge');
            if (counter) {
                const target = document.getElementById('<%= litTotalCount.ClientID %>') || counter;
                target.innerText = visibleCount;
            }
        }

        // Column Filter Logic
        function toggleFilterPopup(event, id) {
            event.stopPropagation();
            document.querySelectorAll('.filter-popup').forEach(p => {
                if (p.id !== 'popup_' + id) p.classList.remove('show');
            });
            const popup = document.getElementById('popup_' + id);
            if (popup) {
                popup.classList.toggle('show');
                if (popup.classList.contains('show')) {
                    const inp = popup.querySelector('input');
                    if (inp) inp.focus();
                }
            }
        }

        function toggleCustomizePopup(event) {
            event.stopPropagation();
            document.querySelectorAll('.filter-popup').forEach(p => {
                if (p.id !== 'popup_customize') p.classList.remove('show');
            });
            const popup = document.getElementById('popup_customize');
            if (popup) popup.classList.toggle('show');
        }

        // Customize Column State & Visibility Logic
        const TOTAL_COLUMNS = 6;

        function getSavedColState() {
            const saved = localStorage.getItem('cols_log_details');
            if (saved) {
                try { return JSON.parse(saved); } catch (e) {}
            }
            return new Array(TOTAL_COLUMNS).fill(true);
        }

        function saveColState(colIndex, isVisible) {
            const state = getSavedColState();
            state[colIndex] = isVisible;
            localStorage.setItem('cols_log_details', JSON.stringify(state));
        }

        function toggleColVisibility(colIndex, isVisible) {
            const table = document.getElementById('logTable');
            if (!table) return;
            
            const rows = table.getElementsByTagName("tr");
            for (let i = 0; i < rows.length; i++) {
                const row = rows[i];
                if (row.cells.length > colIndex) {
                    row.cells[colIndex].style.display = isVisible ? "" : "none";
                }
            }
            saveColState(colIndex, isVisible);
        }

        function applySavedColState() {
            const state = getSavedColState();
            const table = document.getElementById('logTable');
            if (!table) return;
            
            const rows = table.getElementsByTagName("tr");
            for (let i = 0; i < rows.length; i++) {
                const row = rows[i];
                for (let colIndex = 0; colIndex < TOTAL_COLUMNS; colIndex++) {
                    if (row.cells.length > colIndex) {
                        row.cells[colIndex].style.display = state[colIndex] ? "" : "none";
                    }
                }
            }
            
            // Sync checkbox states in customize menu
            for (let colIndex = 0; colIndex < TOTAL_COLUMNS; colIndex++) {
                const chk = document.getElementById('chk_col_' + colIndex);
                if (chk) chk.checked = state[colIndex];
            }
        }

        document.addEventListener('DOMContentLoaded', function() {
            // Init datepicker
            flatpickr(".datepicker", {
                mode: "range",
                dateFormat: "Y-m-d",
                allowInput: true,
                onClose: function(selectedDates, dateStr, instance) {
                    if (selectedDates.length > 0) {
                        __doPostBack('<%= txtDateRange.UniqueID %>', '');
                    }
                }
            });

            // Listeners for real-time filtering
            const searchInput = document.getElementById('<%= txtSearchName.ClientID %>');
            const branchInput = document.getElementById('<%= ddlBranch.ClientID %>');
            const typeInput = document.getElementById('<%= ddlCategory.ClientID %>');

            searchInput.addEventListener('input', filterLogs);
            branchInput.addEventListener('change', filterLogs);
            typeInput.addEventListener('change', filterLogs);
            
            // Close popups when clicking outside
            document.addEventListener('click', function(e) {
                document.querySelectorAll('.filter-popup').forEach(p => {
                    if (!p.contains(e.target) && !e.target.classList.contains('filter-trigger') && !e.target.closest('.filter-trigger')) {
                        p.classList.remove('show');
                    }
                });
            });

            // Apply saved column state
            applySavedColState();

            // Initial filter call
            filterLogs();
        });

        if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
            var prm = Sys.WebForms.PageRequestManager.getInstance();
            prm.add_endRequest(function () {
                applySavedColState();
            });
        }
    </script>
</asp:Content>
