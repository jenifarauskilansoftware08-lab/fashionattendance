<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="CompOffLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.CompOffLedger" MasterPageFile="~/Site.Master" %>

<script runat="server">
    Public Function GetStatusClass(statusObj As Object) As String
        Dim s As String = If(statusObj IsNot Nothing, statusObj.ToString().ToLowerInvariant(), "pending")
        Select Case s
            Case "approved" : Return "status-pill pill-approved"
            Case "rejected" : Return "status-pill pill-rejected"
            Case "pending" : Return "status-pill pill-pending"
            Case Else : Return "status-pill pill-waiting"
        End Select
    End Function
</script>

<asp:Content ContentPlaceHolderID="head" runat="server">
    <style>
        .header-icon-container { width:44px; height:44px; background:#ede9fe; border-radius:12px; display:flex; align-items:center; justify-content:center; color:#7c3aed; }
        .header-info-group { display:flex; align-items:flex-start; gap:16px; }
        .h1-title { font-size:2rem; font-weight:500; color:#0f172a; letter-spacing:0; }
        .header-desc { color:#0f172a; font-size:.95rem; line-height:1.45; max-width:420px; margin:0; }
        .filter-group { background:#fff; border-radius:16px; padding:14px 16px; min-width:580px; }
        .filter-input { min-width:170px; color:#334155; font-weight:500; outline:none; }
        .date-picker-wrapper { min-width:190px; }
        .action-btn-styled { padding:8px 16px; border-radius:10px; font-size:.85rem; font-weight:700; display:inline-flex; align-items:center; gap:8px; border:1px solid #e2e8f0; background:white; color:#475569; transition:.2s; cursor:pointer; text-decoration:none; }
        .action-btn-styled:hover { background:#f8fafc; border-color:#cbd5e1; color:#334155; text-decoration:none; }
        .metric-cards-row { display:grid; grid-template-columns:repeat(auto-fit,minmax(180px,1fr)); gap:16px; margin-bottom:24px; }
        .metric-card { background:white; border-radius:20px; padding:20px; border:1px solid #f1f5f9; box-shadow:0 4px 12px rgba(0,0,0,.02); display:flex; align-items:center; gap:16px; }
        .metric-icon { width:40px; height:40px; border-radius:50%; display:flex; align-items:center; justify-content:center; font-size:1.2rem; flex-shrink:0; }
        .metric-data { display:flex; flex-direction:column; }
        .metric-label { font-size:.75rem; color:#64748b; font-weight:600; margin-bottom:4px; }
        .metric-value { font-size:1.1rem; font-weight:800; color:#1e293b; line-height:1.2; }
        .metric-sub { font-size:.7rem; color:#94a3b8; font-weight:500; }
        .ledger-card { background:white; border-radius:16px; overflow:hidden; }
        .table-header-group { display:flex; justify-content:space-between; align-items:center; padding:16px 24px; border-bottom:1px solid #f1f5f9; }
        .search-box { position:relative; width:300px; }
        .search-box input { width:100%; padding:10px 16px 10px 40px; border:1px solid #e2e8f0; border-radius:12px; font-size:.85rem; outline:none; transition:.2s; }
        .search-box input:focus { border-color:#7c3aed; box-shadow:0 0 0 3px rgba(124,58,237,.1); }
        .search-box i { position:absolute; left:14px; top:50%; transform:translateY(-50%); color:#94a3b8; font-size:.9rem; z-index:1; }
        #LedgerTable { width:100%; border-collapse:collapse; }
        #LedgerTable thead { background:#EEF2FF !important; }
        #LedgerTable th { position:relative; color:#1e293b !important; font-weight:600 !important; padding:14px 20px; font-size:.82rem; text-transform:uppercase; border-bottom:1px solid #e2e8f0; white-space:nowrap; }
        #LedgerTable td { padding:16px 20px; border-bottom:1px solid #eef2f7; color:#334155; vertical-align:middle; }
        #LedgerTable tr:last-child td { border-bottom:0; }
        .col-filter-container { display:flex; align-items:center; justify-content: flex-start; gap: 8px; gap:12px; }
        .filter-trigger { color:#64748b !important; font-size:.85rem; }
        .req-badge { display:inline-block; background:#f1f5f9; color:#475569; border-radius:999px; padding:3px 9px; font-weight:800; font-size:.78rem; }
        .emp-cell { display:flex; align-items:center; gap:10px; min-width:210px; }
        .avatar { width:38px; height:38px; border-radius:50%; background:#eef2ff; color:#4f46e5; display:flex; align-items:center; justify-content:center; font-weight:900; }
        .emp-name { color:#0f172a; font-weight:800; }
        .emp-meta { color:#64748b; font-size:.78rem; margin-top:2px; }
        .status-pill { display:inline-flex; align-items:center; padding:5px 11px; border-radius:999px; font-size:.72rem; font-weight:900; text-transform:uppercase; white-space:nowrap; }
        .pill-approved { background:#dcfce7; color:#059669; }
        .pill-pending { background:#fef3c7; color:#d97706; }
        .pill-rejected { background:#fee2e2; color:#dc2626; }
        .pill-waiting { background:#e0f2fe; color:#0284c7; }
        .empty-state { padding:56px 24px; text-align:center; color:#64748b; }
        .empty-state i { font-size:2.5rem; color:#cbd5e1; display:block; margin-bottom:12px; }
        .pager-row { display:flex; justify-content:space-between; align-items:center; gap:12px; margin-top:24px; padding:0 8px; }
        .pager-actions { display:flex; align-items:center; gap:10px; }
        .pager-btn { width:38px; height:38px; border-radius:10px; border:1px solid #e2e8f0; background:#fff; color:#64748b; font-weight:800; box-shadow:0 2px 8px rgba(15,23,42,.06); }
        .pager-page { min-width:38px; height:38px; border-radius:10px; background:#7c3aed; color:white; display:inline-flex; align-items:center; justify-content:center; font-weight:800; }
        .pager-btn:disabled { opacity:.45; }
        @media (max-width: 900px) {
            .filter-group { min-width:100%; }
            #LedgerTable { min-width:950px; }
        }
    </style>
</asp:Content>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <div class="container-fluid py-4">
        <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
            <div class="header-info-group">
                <a href="Attendance.aspx" style="color:#64748b; text-decoration:none; margin-right:12px; font-size:1.25rem; display:inline-flex; align-items:center; justify-content:center; width:36px; height:36px; border-radius:10px; transition:all .2s;" onmouseover="this.style.color='#0f172a';this.style.background='#f1f5f9';" onmouseout="this.style.color='#64748b';this.style.background='transparent';" title="Back to Attendance">
                    <i class="fas fa-arrow-left"></i>
                </a>
                <div class="header-icon-container">
                    <i class="fas fa-calendar-check"></i>
                </div>
                <div>
                    <h1 class="h1-title mb-1">Comp Off Ledger</h1>
                    <p class="header-desc">Records of employees compensatory off requests and approvals.</p>
                </div>
            </div>
            <div class="filter-group shadow-none border">
                <div class="d-flex align-items-center gap-2 flex-wrap">
                    <div class="date-picker-wrapper">
                        <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                        <asp:DropDownList ID="ddlEmployeesFilter" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" />
                    </div>
                    <div class="vr mx-2" style="height:30px;"></div>
                    <div class="date-picker-wrapper">
                        <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                        <asp:TextBox ID="txtStartDateFilter" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" TextMode="Date" AutoPostBack="true" OnTextChanged="Filter_Changed" />
                    </div>
                    <div class="vr mx-2" style="height:30px;"></div>
                    <div class="date-picker-wrapper">
                        <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                        <asp:TextBox ID="txtEndDateFilter" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" TextMode="Date" AutoPostBack="true" OnTextChanged="Filter_Changed" />
                    </div>
                    <asp:LinkButton ID="btnClearFilters" runat="server" CssClass="action-btn-styled ms-2" OnClick="btnClearFilters_Click">
                        <i class="fas fa-rotate-left"></i> Reset
                    </asp:LinkButton>
                </div>
            </div>
        </div>

        <div class="metric-cards-row">
            <div class="metric-card">
                <div class="metric-icon" style="background:#f1f0ff; color:#7c3aed;"><i class="fas fa-users"></i></div>
                <div class="metric-data"><span class="metric-label">Total Records</span><span class="metric-value"><asp:Literal ID="litTotalRecords" runat="server" Text="0" /></span><span class="metric-sub">Comp off records found</span></div>
            </div>
            <div class="metric-card">
                <div class="metric-icon" style="background:#e9fdf6; color:#10b981;"><i class="fas fa-calendar-alt"></i></div>
                <div class="metric-data"><span class="metric-label">Date Range</span><span class="metric-value"><asp:Literal ID="litDateRange" runat="server" Text="0 Days" /></span><span class="metric-sub"><asp:Literal ID="litDateRangeSub" runat="server" Text="-" /></span></div>
            </div>
            <div class="metric-card">
                <div class="metric-icon" style="background:#fff9f0; color:#f59e0b;"><i class="fas fa-clock"></i></div>
                <div class="metric-data"><span class="metric-label">Pending</span><span class="metric-value"><asp:Literal ID="litPendingCount" runat="server" Text="0" /></span><span class="metric-sub">Awaiting action</span></div>
            </div>
            <div class="metric-card">
                <div class="metric-icon" style="background:#fee2e2; color:#ef4444;"><i class="fas fa-times-circle"></i></div>
                <div class="metric-data"><span class="metric-label">Rejected</span><span class="metric-value"><asp:Literal ID="litRejectedCount" runat="server" Text="0" /></span><span class="metric-sub">This period</span></div>
            </div>
            <div class="metric-card">
                <div class="metric-icon" style="background:#effef5; color:#22c55e;"><i class="fas fa-check-circle"></i></div>
                <div class="metric-data"><span class="metric-label">Approved</span><span class="metric-value"><asp:Literal ID="litApprovedCount" runat="server" Text="0" /></span><span class="metric-sub">This period</span></div>
            </div>
        </div>

        <div class="ledger-card border-0 shadow-sm">
            <div class="ledger-table-controls d-flex justify-content-between align-items-center mb-0 px-3 py-3 border-bottom">
                <asp:Label ID="lblShowingRecords" runat="server" CssClass="text-muted small fw-medium" />
                <div class="d-flex align-items-center gap-2">
                <span class="small text-muted fw-bold">Rows:</span>
                <asp:DropDownList ID="ddlPageSize" runat="server" CssClass="bg-white px-3 py-2 rounded-3 shadow-sm border border-light" Style="width:90px;" AutoPostBack="true" OnSelectedIndexChanged="ddlPageSize_SelectedIndexChanged">
                    <asp:ListItem Value="5">5</asp:ListItem>
                    <asp:ListItem Value="10" Selected="True">10</asp:ListItem>
                    <asp:ListItem Value="25">25</asp:ListItem>
                    <asp:ListItem Value="50">50</asp:ListItem>
                    <asp:ListItem Value="100">100</asp:ListItem>
                </asp:DropDownList>
                </div>
            </div>
            <div class="table-responsive">
                <table id="LedgerTable" class="w-100">
                    <thead>
                        <tr>
                            <th><div class="col-filter-container"><span>REQ NO</span><i class="fas fa-bars filter-trigger"></i></div></th>
                            <th><div class="col-filter-container"><span>EMPLOYEE</span><i class="fas fa-bars filter-trigger"></i></div></th>
                            <th><div class="col-filter-container"><span>DATE</span><i class="fas fa-bars filter-trigger"></i></div></th>
                            <th><div class="col-filter-container"><span>REASON</span><i class="fas fa-bars filter-trigger"></i></div></th>
                            <th><div class="col-filter-container"><span>TOTAL DAYS</span><i class="fas fa-bars filter-trigger"></i></div></th>
                            <th><div class="col-filter-container"><span>REQUESTED ON</span><i class="fas fa-bars filter-trigger"></i></div></th>
                            <th><div class="col-filter-container"><span>APPROVED BY</span><i class="fas fa-bars filter-trigger"></i></div></th>
                            <th><div class="col-filter-container"><span>STATUS</span><i class="fas fa-cog filter-trigger"></i></div></th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptCompOffLedger" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td><span class="req-badge"><%# Eval("RequestNo") %></span></td>
                                    <td>
                                        <div class="emp-cell">
                                            <div class="avatar"><%# Eval("Initials") %></div>
                                            <div>
                                                <div class="emp-name"><%# Eval("EmployeeName") %></div>
                                                <div class="emp-meta"><%# Eval("EmployeeId") %> | <%# Eval("Branch") %></div>
                                            </div>
                                        </div>
                                    </td>
                                    <td><%# Eval("CompOffDate") %></td>
                                    <td><%# Eval("Reason") %></td>
                                    <td><%# Eval("WorkedDays") %></td>
                                    <td><%# Eval("RequestedOn") %></td>
                                    <td><%# Eval("ApprovedByInfo") %></td>
                                    <td><span class='<%# GetStatusClass(Eval("Status")) %>'><%# Eval("Status") %></span></td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
            <asp:Panel ID="pnlEmpty" runat="server" Visible="false">
                <div class="empty-state">
                    <i class="fas fa-calendar-check"></i>
                    <h3>No Comp Off Records</h3>
                    <p>No records found for selected filters.</p>
                </div>
            </asp:Panel>
        </div>

        <asp:Panel ID="pnlPager" runat="server" CssClass="ledger-table-controls d-flex justify-content-end align-items-center mt-3 px-2" Visible="false">
            <div class="pager-actions">
                <asp:Button ID="btnPrev" runat="server" CssClass="pager-btn" Text="&lt;" OnClick="btnPrev_Click" />
                <span class="pager-page"><asp:Label ID="lblPageIndex" runat="server" Text="1" /></span>
                <span class="d-none"><asp:Label ID="lblPageCount" runat="server" Text="1" /></span>
                <asp:Button ID="btnNext" runat="server" CssClass="pager-btn" Text="&gt;" OnClick="btnNext_Click" />
            </div>
        </asp:Panel>

    </div>
</asp:Content>
