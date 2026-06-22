<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empCompOffLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.empCompOffLedger" MasterPageFile="~/Site.Master" %>

<script runat="server">
    Public Function GetStatusClass(statusObj As Object) As String
        Dim s As String = If(statusObj IsNot Nothing, statusObj.ToString().ToLower(), "pending")
        Select Case s
            Case "approved" : Return "status-pill pill-approved"
            Case "rejected" : Return "status-pill pill-rejected"
            Case "pending"  : Return "status-pill pill-pending"
            Case Else       : Return "status-pill pill-waiting"
        End Select
    End Function

    Public Function GetStatusIcon(statusObj As Object) As String
        Dim s As String = If(statusObj IsNot Nothing, statusObj.ToString().ToLower(), "pending")
        Select Case s
            Case "approved" : Return "fas fa-check-circle"
            Case "rejected" : Return "fas fa-times-circle"
            Case "pending"  : Return "fas fa-hourglass-half"
            Case Else       : Return "fas fa-clock"
        End Select
    End Function
</script>

<asp:Content ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
</asp:Content>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <style>
        .ledger-page { padding: 0; }

        /* ── Header ── */
        .ledger-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            flex-wrap: wrap;
            gap: 16px;
            margin-bottom: 24px;
        }
        .ledger-title { font-size: 1.5rem; font-weight: 700; color: #1e293b; margin: 0; }
        .ledger-subtitle { font-size: 0.85rem; color: #64748b; margin-top: 4px; }

        /* ── Stat Cards ── */
        .stat-row {
            display: flex;
            gap: 16px;
            flex-wrap: wrap;
            margin-bottom: 24px;
        }
        .stat-card {
            flex: 1;
            min-width: 140px;
            background: #fff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 16px 20px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.04);
        }
        .stat-label { font-size: 0.72rem; font-weight: 700; color: #64748b; text-transform: uppercase; letter-spacing: 0.04em; }
        .stat-value { font-size: 1.6rem; font-weight: 800; color: #0f172a; line-height: 1.2; margin-top: 4px; }
        .stat-card.green { border-left: 4px solid #10b981; }
        .stat-card.yellow { border-left: 4px solid #f59e0b; }
        .stat-card.red { border-left: 4px solid #ef4444; }
        .stat-card.blue { border-left: 4px solid #6366f1; }

        /* ── Filter Row ── */
        .filter-row {
            background: #fff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 14px 18px;
            display: flex;
            gap: 12px;
            align-items: flex-end;
            flex-wrap: wrap;
            margin-bottom: 20px;
        }
        .filter-item { display: flex; flex-direction: column; gap: 4px; }
        .filter-item label { font-size: 0.78rem; font-weight: 600; color: #64748b; }
        .filter-input {
            padding: 7px 11px;
            font-size: 0.88rem;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            background: #f8fafc;
            color: #1e293b;
            min-width: 140px;
        }
        .filter-input:focus { outline: none; border-color: #6366f1; background: #fff; box-shadow: 0 0 0 3px rgba(99,102,241,0.12); }

        /* ── Table ── */
        .ledger-card {
            background: #fff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);
        }
        #CompOffLedgerTable { width: 100%; border-collapse: collapse; }
        #CompOffLedgerTable thead th {
            background: #f8fafc;
            padding: 14px 16px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: #475569;
            border-bottom: 1px solid #e2e8f0;
            white-space: nowrap;
        }
        #CompOffLedgerTable tbody td {
            padding: 14px 16px;
            font-size: 0.9rem;
            color: #334155;
            border-bottom: 1px solid #f1f5f9;
            vertical-align: middle;
        }
        #CompOffLedgerTable tbody tr:last-child td { border-bottom: none; }
        #CompOffLedgerTable tbody tr:hover { background: #f8fafc; }

        .col-filter-container {
            display: flex;
            align-items: center;
            gap: 8px;
            position: relative;
            cursor: pointer;
        }
        .filter-trigger { color: #94a3b8; font-size: 0.78rem; cursor: pointer; transition: color 0.2s; }
        .filter-trigger:hover { color: #6366f1; }
        .filter-dropdown {
            display: none;
            position: absolute;
            top: calc(100% + 8px);
            left: 0;
            background: white;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.1);
            padding: 10px;
            z-index: 1000;
            min-width: 170px;
            text-transform: none;
            letter-spacing: normal;
        }
        .filter-dropdown.show { display: block !important; }
        .filter-dropdown input[type="text"] {
            width: 100%;
            padding: 6px 10px;
            border: 1px solid #e2e8f0;
            border-radius: 6px;
            font-size: 0.8rem;
            outline: none;
            color: #1e293b;
        }
        .filter-dropdown input[type="text"]:focus { border-color: #6366f1; }

        /* ── Status Pills ── */
        .status-pill {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 4px 10px;
            border-radius: 9999px;
            font-size: 0.72rem;
            font-weight: 700;
            text-transform: uppercase;
            white-space: nowrap;
        }
        .pill-approved { background: #dcfce7; color: #166534; }
        .pill-pending  { background: #fef3c7; color: #92400e; }
        .pill-rejected { background: #fee2e2; color: #991b1b; }
        .pill-waiting  { background: #eff6ff; color: #1d4ed8; }

        /* ── Emp Cell ── */
        .emp-cell { display: flex; align-items: center; gap: 10px; }
        .emp-avatar {
            width: 36px; height: 36px;
            border-radius: 50%;
            background: #eef2ff;
            color: #4f46e5;
            display: flex; align-items: center; justify-content: center;
            font-size: 0.85rem;
            font-weight: 700;
            flex-shrink: 0;
        }
        .emp-name { font-weight: 600; color: #0f172a; font-size: 0.88rem; }
        .emp-role { font-size: 0.72rem; color: #64748b; }

        /* ── Badge Req ── */
        .badge-req {
            display: inline-block;
            background: #f1f5f9;
            color: #475569;
            font-size: 0.78rem;
            font-weight: 700;
            padding: 3px 9px;
            border-radius: 9999px;
        }

        /* ── Pager ── */
        .pager-row {
            display: flex;
            justify-content: flex-end;
            align-items: center;
            gap: 12px;
            margin-top: 14px;
            flex-wrap: wrap;
        }
        .pager-info { font-size: 0.85rem; color: #64748b; font-weight: 500; }
        .pager-btn {
            width: 34px; height: 34px;
            border-radius: 8px;
            border: 1px solid #e2e8f0;
            background: #fff;
            color: #64748b;
            display: flex; align-items: center; justify-content: center;
            cursor: pointer;
            font-size: 0.8rem;
            transition: all 0.2s;
        }
        .pager-btn:hover:not([disabled]) { background: #f1f5f9; color: #0f172a; }
        .pager-btn:disabled { opacity: 0.4; cursor: not-allowed; }

        /* ── Empty State ── */
        .empty-state {
            padding: 56px 24px;
            text-align: center;
            color: #64748b;
        }
        .empty-state i { font-size: 2.5rem; color: #cbd5e1; display: block; margin-bottom: 12px; }
        .empty-state h3 { font-size: 1.05rem; font-weight: 700; color: #0f172a; margin: 0 0 6px; }
        .empty-state p { font-size: 0.85rem; margin: 0; }

        /* ── Responsive ── */
        @media (max-width: 768px) {
            .stat-card { min-width: 100%; }
            #CompOffLedgerTable thead { display: none; }
            #CompOffLedgerTable tbody tr {
                display: flex;
                flex-direction: column;
                background: #fff;
                border: 1px solid #e2e8f0;
                border-radius: 12px;
                margin-bottom: 14px;
                padding: 0;
            }
            #CompOffLedgerTable tbody td {
                display: flex;
                justify-content: space-between;
                align-items: center;
                border-bottom: 1px solid #f1f5f9;
                padding: 10px 14px;
            }
            #CompOffLedgerTable tbody td:before {
                content: attr(data-label);
                font-size: 0.72rem;
                font-weight: 700;
                color: #64748b;
                text-transform: uppercase;
            }
            #CompOffLedgerTable tbody td:last-child { border-bottom: none; }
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

        
            .header-info-group { display: flex; align-items: flex-start; }
            .h1-title { font-size: 1.5rem; font-weight: 800; color: #1e293b; }
            .header-desc { font-size: 0.9rem; color: #64748b; margin: 0; }
            .date-picker-wrapper { display: flex; flex-direction: column; }
            .metric-cards-row { display: flex; flex-wrap: wrap; gap: 20px; margin-bottom: 24px; }
            .metric-card { flex: 1 1 calc(25% - 16px); min-width: 200px; background: white; border-radius: 16px; padding: 20px; border: 1px solid #f1f5f9; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.02); display: flex; align-items: flex-start; gap: 16px; transition: transform 0.2s, box-shadow 0.2s; }
            .metric-card:hover { transform: translateY(-2px); box-shadow: 0 10px 15px -3px rgba(0,0,0,0.05); }
            .metric-icon { width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 1.25rem; flex-shrink: 0; }
            .metric-data { display: flex; flex-direction: column; }
            .metric-label { font-size: 0.8rem; color: #64748b; font-weight: 700; margin-bottom: 4px; text-transform: uppercase; letter-spacing: 0.05em; }
            .metric-value { font-size: 1.25rem; font-weight: 800; color: #1e293b; line-height: 1.2; margin-bottom: 2px; }
            .metric-sub { font-size: 0.75rem; color: #94a3b8; font-weight: 500; }

        </style>

    <div class="container-fluid py-4 ledger-page">

                            <!-- Header Section -->
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                    <a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background='#e2e8f0';" onmouseout="this.style.background='#f1f5f9';"><i class="fas fa-arrow-left"></i></a>
                    <div class="header-icon-container" style="width: 44px; height: 44px; background: #e0f2fe; border-radius: 12px; display: flex; align-items: center; justify-content: center; color: #0284c7; margin-right:12px;">
                        <i class="fas fa-calendar-check fa-lg"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1" style="font-size:1.5rem; font-weight:700;">Comp Off Ledger</h1>
                        <p class="header-desc" style="color:#64748b; margin:0; font-size:0.85rem;">Your compensatory off requests — pending, approved & rejected.</p>
                    </div>
                </div>
                
                <div class="filter-group shadow-none border" style="background:#fff; border-radius:12px; padding:8px 16px;">
                    <asp:UpdatePanel ID="upFilters" runat="server">
                        <ContentTemplate>
                            <div class="d-flex align-items-center gap-2">
                                <div class="date-picker-wrapper">
                                    <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                                    <asp:TextBox ID="txtStartDate" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent" placeholder="From Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                                </div>
                                <div class="vr mx-2" style="height: 30px;"></div>
                                <div class="date-picker-wrapper">
                                    <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                                    <asp:TextBox ID="txtEndDate" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent" placeholder="To Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                                </div>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </div>
            </div>

            <!-- Stat Cards -->
            <div class="metric-cards-row">
                <div class="metric-card">
                    <div class="metric-icon" style="background: #f1f0ff; color: #7c3aed;">
                        <i class="fas fa-file-alt"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Requests</span>
                        <div class="metric-value"><asp:Literal ID="litTotal" runat="server" Text="0" /></div>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #e9fdf6; color: #10b981;">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Approved</span>
                        <div class="metric-value"><asp:Literal ID="litApproved" runat="server" Text="0" /></div>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fffbeb; color: #f59e0b;">
                        <i class="fas fa-hourglass-half"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Pending</span>
                        <div class="metric-value"><asp:Literal ID="litPending" runat="server" Text="0" /></div>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fef2f2; color: #ef4444;">
                        <i class="fas fa-times-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Rejected</span>
                        <div class="metric-value"><asp:Literal ID="litRejected" runat="server" Text="0" /></div>
                    </div>
                </div>
            </div>

        <!-- Table -->
        <div class="ledger-card">
                            <div class="table-header-group d-flex justify-content-between align-items-center p-3 border-bottom">
                    <div class="search-box" style="display:none !important;">
                        <i class="fas fa-search"></i>
                        <input type="text" placeholder="Search..." id="tableSearch">
                    </div>
                    <div class="d-flex align-items-center gap-2 ms-auto">
                        <span class="text-muted small fw-bold">Rows:</span>
                        <asp:DropDownList ID="ddlPageSize" runat="server" CssClass="filter-input py-1 px-2" style="width: auto; height: auto; font-size: 0.85rem; border:1px solid #e2e8f0; border-radius:8px;"
                            AutoPostBack="true" OnSelectedIndexChanged="ddlPageSize_SelectedIndexChanged">
                            <asp:ListItem Value="5">5</asp:ListItem>
                            <asp:ListItem Value="10" Selected="True">10</asp:ListItem>
                            <asp:ListItem Value="25">25</asp:ListItem>
                            <asp:ListItem Value="50">50</asp:ListItem>
                            <asp:ListItem Value="100">100</asp:ListItem>
                        </asp:DropDownList>
                        <span class="text-muted small fw-bold">rows</span>
                    </div>
                </div>
            <div class="table-responsive">
                <table id="CompOffLedgerTable" class="w-100">
                    <thead>
                        <tr>
                            <th>
                                <div class="col-filter-container">
                                    <span>REQ NO</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'fReqNo')"></i>
                                    <div id="fReqNo" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Req No..." onkeyup="filterLedger(this,0)" />
                                    </div>
                                </div>
                            </th>
                            <th>EMPLOYEE</th>
                            <th>
                                <div class="col-filter-container">
                                    <span>COMP OFF DATE</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'fDate')"></i>
                                    <div id="fDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Date..." onkeyup="filterLedger(this,2)" />
                                    </div>
                                </div>
                            </th>
                            <th>WORKED / DAYS</th>
                            <th>
                                <div class="col-filter-container">
                                    <span>REASON</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'fReason')"></i>
                                    <div id="fReason" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Reason..." onkeyup="filterLedger(this,4)" />
                                    </div>
                                </div>
                            </th>
                            <th style="white-space:nowrap;">REQUESTED ON</th>
                            <th>
                                <div class="col-filter-container">
                                    <span>STATUS</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'fStatus')"></i>
                                    <div id="fStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Status..." onkeyup="filterLedger(this,6)" />
                                    </div>
                                </div>
                            </th>
                            <th style="white-space:nowrap;">PROCESSED BY</th>
                        </tr>
                    </thead>
                    <tbody id="TBodyLedger" runat="server">
                        <asp:Repeater ID="rptCompOffLedger" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td data-label="REQ NO">
                                        <span class="badge-req"><%# Eval("RequestNo") %></span>
                                    </td>
                                    <td data-label="EMPLOYEE">
                                        <div class="emp-cell">
                                            <div class="emp-avatar"><%# Eval("Initials") %></div>
                                            <div>
                                                <div class="emp-name"><%# Eval("EmployeeName") %></div>
                                                <div class="emp-role"><%# Eval("EmployeeRole") %></div>
                                            </div>
                                        </div>
                                    </td>
                                    <td data-label="COMP OFF DATE" style="white-space:nowrap;"><%# Eval("CompOffDate") %></td>
                                    <td data-label="WORKED / DAYS"><%# Eval("WorkedDays") %></td>
                                    <td data-label="REASON"><%# Eval("Reason") %></td>
                                    <td data-label="REQUESTED ON" style="white-space:nowrap;font-size:0.84rem;color:#64748b;"><%# Eval("RequestedOn") %></td>
                                    <td data-label="STATUS">
                                        <span class='<%# GetStatusClass(Eval("Status")) %>'>
                                            <i class='<%# GetStatusIcon(Eval("Status")) %>'></i>
                                            <%# Eval("Status") %>
                                        </span>
                                    </td>
                                    <td data-label="PROCESSED BY" style="font-size:0.82rem;color:#64748b;">
                                        <%# Eval("ProcessedByInfo") %>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>

                <asp:Panel ID="pnlEmpty" runat="server" Visible="false">
                    <div class="empty-state">
                        <i class="fas fa-calendar-check"></i>
                        <h3>No Comp Off Records</h3>
                        <p>You have not submitted any compensatory off requests in this period.</p>
                    </div>
                </asp:Panel>
            </div>
        </div>

        <!-- Pager -->
        <asp:Panel ID="pnlPager" runat="server" Visible="false">
            <div class="pager-row">
                <asp:Label ID="lblShowingRecords" runat="server" CssClass="pager-info" Text=""></asp:Label>
                <div class="d-flex align-items-center gap-2">
                    <asp:Button ID="btnPrev" runat="server" CssClass="pager-btn" Text="&#8249;"
                        OnClick="btnPrev_Click" />
                    <span class="pager-btn" style="background:#7c3aed;color:#fff;border-color:#7c3aed;">
                        <asp:Label ID="lblPageIndex" runat="server" Text="1" />
                    </span>
                    <asp:Label ID="lblPageCount" runat="server" Text="1" style="display:none;" />
                    <asp:Button ID="btnNext" runat="server" CssClass="pager-btn" Text="&#8250;"
                        OnClick="btnNext_Click" />
                </div>
            </div>
        </asp:Panel>

    </div>

    <script type="text/javascript">
        // ── Column-level filter dropdowns ────────────────────────────────────
        function toggleFilter(e, id) {
            e.stopPropagation();
            var dd = document.getElementById(id);
            var all = document.querySelectorAll('.filter-dropdown');
            all.forEach(function (d) { if (d !== dd) d.classList.remove('show'); });
            dd.classList.toggle('show');
            if (dd.classList.contains('show')) {
                var inp = dd.querySelector('input');
                if (inp) inp.focus();
            }
        }

        function filterLedger(input, colIndex) {
            var filter = input.value.toUpperCase();
            var rows = document.querySelectorAll('#CompOffLedgerTable tbody tr');
            rows.forEach(function (row) {
                var td = row.getElementsByTagName('td')[colIndex];
                if (td) {
                    row.style.display = (td.textContent || td.innerText).toUpperCase().indexOf(filter) > -1 ? '' : 'none';
                }
            });
        }

        document.addEventListener('click', function () {
            document.querySelectorAll('.filter-dropdown').forEach(function (d) { d.classList.remove('show'); });
        });

        // ── Flatpickr date pickers ───────────────────────────────────────────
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
    </script>
</asp:Content>
