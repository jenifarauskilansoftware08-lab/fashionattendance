<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="OnDutyLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.OnDutyLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/OnDutyLedger.css?v=<%= DateTime.Now.Ticks %>">
        <style>
            .header-icon-container { width: 44px; height: 44px; background: #ede9fe; border-radius: 12px; display: flex; align-items: center; justify-content: center; color: #7c3aed; }
            .header-info-group { display: flex; align-items: flex-start; gap: 16px; }
            .metric-cards-row { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 16px; margin-bottom: 24px; }
            .metric-card { background: white; border-radius: 20px; padding: 20px; border: 1px solid #f1f5f9; box-shadow: 0 4px 12px rgba(0,0,0,0.02); display: flex; align-items: center; gap: 16px; }
            .metric-icon { width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 1.2rem; }
            .metric-data { display: flex; flex-direction: column; }
            .metric-label { font-size: 0.75rem; color: #64748b; font-weight: 600; margin-bottom: 4px; }
            .metric-value { font-size: 1.1rem; font-weight: 800; color: #1e293b; }
            .metric-sub { font-size: 0.7rem; color: #94a3b8; font-weight: 500; }
            
            /* Table Styling Updates */
            .ledger-card { background: white; border-radius: 16px; overflow: hidden; }
            .table-header-group { display: flex; justify-content: space-between; align-items: center; padding: 16px 24px; border-bottom: 1px solid #f1f5f9; }
            .search-box { position: relative; width: 300px; }
            .search-box input { width: 100%; padding: 10px 16px 10px 40px; border: 1px solid #e2e8f0; border-radius: 12px; font-size: 0.85rem; outline: none; transition: 0.2s; }
            .search-box input:focus { border-color: #7c3aed; box-shadow: 0 0 0 3px rgba(124, 58, 237, 0.1); }
            .search-box i { position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: #94a3b8; font-size: 0.9rem; }
            
            .table-actions { display: flex; gap: 10px; }
            .action-btn-styled { padding: 8px 16px; border-radius: 10px; font-size: 0.85rem; font-weight: 600; display: flex; align-items: center; gap: 8px; border: 1px solid #e2e8f0; background: white; color: #475569; transition: 0.2s; cursor: pointer; }
            .action-btn-styled:hover { background: #f8fafc; border-color: #cbd5e1; }
            .action-btn-styled.purple { background: #7c3aed; color: white; border: none; }
            .action-btn-styled.purple:hover { background: #6d28d9; text-decoration: none; color: white;}

            /* Dark Slate Table Header Theme */
            #LedgerTable thead {
                background: #EEF2FF !important;
            }

            #LedgerTable th {
                position: relative;
                color: #1e293b !important;
                font-weight: 600 !important;
            }

            #LedgerTable th span {
                color: #1e293b !important;
            }

            #LedgerTable .filter-trigger {
                color: #64748b !important;
            }

            #LedgerTable .filter-trigger:hover {
                color: #1e293b !important;
                background: rgba(255, 255, 255, 0.15) !important;
            }

            /* Resizable columns styling */
            th {
                position: relative;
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
                border-right: 3px solid #7c3aed;
                height: 100%;
                top: 0;
            }
            .noselect {
                user-select: none;
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4">
            <!-- Page Header -->
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                                        <a href="Attendance.aspx" style="color:#64748b; text-decoration:none; margin-right:12px; font-size:1.25rem; display:inline-flex; align-items:center; justify-content:center; width:36px; height:36px; border-radius:10px; transition:all .2s;" onmouseover="this.style.color='#0f172a';this.style.background='#f1f5f9';" onmouseout="this.style.color='#64748b';this.style.background='transparent';" title="Back to Attendance">
                        <i class="fas fa-arrow-left"></i>
                    </a><div class="header-icon-container">
                        <i class="fas fa-briefcase"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1">On Duty Ledger</h1>
                        <p class="header-desc">Records of employees on official business or outside assignments.</p>
                    </div>
                </div>
                <div class="filter-group shadow-none border">
                    <div class="d-flex align-items-center gap-2">
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                            <asp:DropDownList ID="DdlFilterEmployees" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" AutoPostBack="True"
                                OnSelectedIndexChanged="Filter_Changed">
                                <asp:ListItem Text="All Employees" Value=""></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                            <asp:TextBox ID="TxtFilterDateFrom" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" placeholder="From Date"
                                onfocus="this.type='date'" onblur="this.type='text'" AutoPostBack="True"
                                OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                            <asp:TextBox ID="TxtFilterDateTo" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" placeholder="To Date"
                                onfocus="this.type='date'" onblur="this.type='text'" AutoPostBack="True"
                                OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <asp:LinkButton ID="BtnAddOnDuty" runat="server" CssClass="action-btn-styled purple ms-2" OnClientClick="openModal(); return false;">
                            <i class="fas fa-plus"></i> Add On Duty
                        </asp:LinkButton>
                    </div>
                </div>
            </div>

            <!-- Metric Cards Section -->
            <div class="metric-cards-row">
                <div class="metric-card">
                    <div class="metric-icon" style="background: #f1f0ff; color: #7c3aed;">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Records</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litTotalRecords" runat="server" Text="0"></asp:Literal>
                        </div>
                        <span class="metric-sub">On duty records found</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #e9fdf6; color: #10b981;">
                        <i class="fas fa-calendar-alt"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Date Range</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litDateRange" runat="server" Text="0 Days"></asp:Literal>
                        </div>
                        <span class="metric-sub"><asp:Literal ID="litDateRangeSub" runat="server" Text="-"></asp:Literal></span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fff9f0; color: #f59e0b;">
                        <i class="fas fa-receipt"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Expenses</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litTotalExpenses" runat="server" Text="&#8377;0.00"></asp:Literal>
                        </div>
                        <span class="metric-sub">Amount logged</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #f0f9ff; color: #0ea5e9;">
                        <i class="fas fa-hand-holding-dollar"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Reimbursed</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litTotalReceived" runat="server" Text="&#8377;0.00"></asp:Literal>
                        </div>
                        <span class="metric-sub">Amount received</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #effef5; color: #22c55e;">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Approved</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litApprovedCount" runat="server" Text="0"></asp:Literal>
                        </div>
                        <span class="metric-sub">This period</span>
                    </div>
                </div>
            </div>

            <!-- Ledger Table -->
            <div class="ledger-card border-0 shadow-sm">
                <div class="ledger-table-controls d-flex justify-content-between align-items-center mb-0 px-3 py-3 border-bottom"><span class="text-muted small fw-medium">Showing 1 of 1 records</span><div class="d-flex align-items-center gap-2"><span class="small text-muted fw-bold">Rows:</span><select class="bg-white px-3 py-2 rounded-3 shadow-sm border border-light" style="width:90px;"><option>5</option><option selected>10</option><option>25</option><option>50</option><option>100</option></select></div></div>
                <div class="table-responsive">
                    <table id="LedgerTable" class="w-100">
                        <thead style="background: #EEF2FF;">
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
                                        <span>Employee</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmp')"></i>
                                        <div id="filterEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerTable(this, 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>Date</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                                        <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Date..." onkeyup="filterLedgerTable(this, 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>Purpose</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPurpose')"></i>
                                        <div id="filterPurpose" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Purpose..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>Details</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDetails')"></i>
                                        <div id="filterDetails" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Details..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>Total Days</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDays')"></i>
                                        <div id="filterDays" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Days..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REQUESTED ON</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqOn')"></i>
                                        <div id="filterReqOn" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Requested..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="cursor: default;">
                                    <div class="col-filter-container">
                                        <span>APPROVED BY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppBy')"></i>
                                        <div id="filterAppBy" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Approver..." onkeyup="filterLedgerTable(this, 7)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="position: relative;">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>Actions</span>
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
                                                    <span>Employee</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(2, this.checked)" />
                                                    <span>Date</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(3, this.checked)" />
                                                    <span>Purpose</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                    <span>Details</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>Total Days</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>REQUESTED ON</span>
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
                                            <div class="avatar">
                                                <%# If(Not String.IsNullOrEmpty(Eval("PhotoPath").ToString()), 
                                                    "<img src='" & Eval("PhotoPath").ToString() & "' class='avatar-img' />", 
                                                    If(Eval("EmployeeName") IsNot Nothing AndAlso Eval("EmployeeName").ToString().Length > 0, Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>
                                            </div>
                                                <div class="emp-info">
                                                    <span class="name">
                                                        <%# Eval("EmployeeName") %>
                                                    </span>
                                                    <span class="role">
                                                        <%# Eval("Role") %>
                                                    </span>
                                                </div>
                                            </div>
                                        </td>
                                        <td class="date-cell">
                                            <%# Eval("DateRange") %>
                                        </td>
                                        <td class="purpose-cell">
                                            <%# Eval("Purpose") %>
                                        </td>
                                        <td>
                                            <%# Eval("Details") %>
                                        </td>
                                        <td>
                                            <%# Eval("TotalDays") %>
                                        </td>
                                        <td>
                                            <span class="requested-on-val">
                                                <%# Eval("RequestedOn") %>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="approved-by-container">
                                                <div
                                                    style="display: flex; align-items: center; gap: 6px; margin-bottom: 2px;">
                                                    <div class="admin-avatar-sm"
                                                        style="width:24px;height:24px;border-radius:50%;background:#00a67d;display:flex;align-items:center;justify-content:center;font-size:11px;font-weight:bold;color:white;">
                                                        <%# If(Eval("ApprovedBy").ToString() <> "-",
                                                            Left(Eval("ApprovedBy").ToString(), 1).ToUpper(), "-") %>
                                                    </div>
                                                    <div style="display:flex; flex-direction:column;">
                                                        <span class="admin-name"
                                                            style="text-align: left;font-weight:600;font-size:0.85rem;color:#1e293b;line-height:1.2;">
                                                            <%# Eval("ApprovedBy") %>
                                                        </span>
                                                        <span class="admin-designation"
                                                            style="text-align: left;font-size:0.7rem;color:#64748b;font-weight:500;">
                                                            <%# Eval("ApprovedByDesignation") %>
                                                        </span>
                                                    </div>
                                                </div>
                                                <span class="approval-date"
                                                    style="text-align: left;font-size:0.75rem;color:#94a3b8;margin-left:30px;display:block;">
                                                    <%# Eval("ApprovedAt") %>
                                                </span>
                                            </div>
                                        </td>
                                        <td>
                                            <asp:Button ID="BtnViewRow" runat="server" CssClass="action-btn"
                                                Text="&#128065;"
                                                CommandArgument='<%# Eval("EmployeeId") & ";" & Eval("DateStr") %>'
                                                OnClick="BtnViewRow_Click" />
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Pagination Section -->
            <div class="mt-4 px-2 d-flex justify-content-end align-items-center">
                <div class="d-flex align-items-center gap-3">
                    <div class="d-flex gap-2">
                        <button class="btn btn-sm bg-white shadow-sm border border-light px-3 py-2 rounded-3"><i class="fas fa-chevron-left small text-muted"></i></button>
                        <button class="btn btn-sm text-white shadow-sm px-3 py-2 rounded-3" style="background: #7c3aed; font-weight: 600;">1</button>
                        <button class="btn btn-sm bg-white shadow-sm border border-light px-3 py-2 rounded-3"><i class="fas fa-chevron-right small text-muted"></i></button>
                    </div>
                </div>
            </div>
        </div>

        <div class="modal-overlay" id="modalOverlay">
            <div class="modal-box">
                <div class="modal-header">
                    <h2>Add On Duty Entry</h2>
                    <p>Record official business trips and expenses.</p>
                </div>
                <div class="modal-body">
                    <div class="form-row">
                        <div class="form-group">
                            <label for="<%= DdlModalEmpSelect.ClientID %>">Employee</label>
                            <asp:DropDownList ID="DdlModalEmpSelect" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Select Employee" Value="" Enabled="False" Selected="True">
                                </asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label for="<%= TxtModalDateRange.ClientID %>">Date Range</label>
                            <asp:TextBox ID="TxtModalDateRange" runat="server" CssClass="form-control"
                                placeholder="e.g., 2026-02-20 - 2026-02-22"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label for="<%= TxtModalFromPlace.ClientID %>">From Place</label>
                            <asp:TextBox ID="TxtModalFromPlace" runat="server" CssClass="form-control"
                                placeholder="e.g., Office"></asp:TextBox>
                        </div>
                        <div class="form-group">
                            <label for="<%= TxtModalToPlace.ClientID %>">To Place</label>
                            <asp:TextBox ID="TxtModalToPlace" runat="server" CssClass="form-control"
                                placeholder="e.g., Client Site"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label for="<%= TxtModalPurpose.ClientID %>">Purpose</label>
                        <asp:TextBox ID="TxtModalPurpose" runat="server" CssClass="form-control"
                            placeholder="e.g., Requirement Gathering"></asp:TextBox>
                    </div>
                    <div class="section-divider"><i class="fas fa-file-invoice"></i> Expense Log</div>
                    <div class="expense-card">
                        <div class="expense-row">
                            <label>Transport</label>
                            <asp:TextBox ID="TxtModalExpTransportDetails" runat="server" CssClass="form-control"
                                placeholder="Details"></asp:TextBox>
                            <asp:TextBox ID="TxtModalExpTransportAmount" runat="server" CssClass="form-control"
                                TextMode="Number" placeholder="&#8377;"></asp:TextBox>
                        </div>
                        <div class="expense-row">
                            <label>Food</label>
                            <asp:TextBox ID="TxtModalExpFoodDetails" runat="server" CssClass="form-control"
                                placeholder="Details"></asp:TextBox>
                            <asp:TextBox ID="TxtModalExpFoodAmount" runat="server" CssClass="form-control"
                                TextMode="Number" placeholder="&#8377;"></asp:TextBox>
                        </div>
                    </div>
                    <div class="section-divider"><i class="fas fa-hand-holding-dollar"></i> Reimbursement</div>
                    <div class="expense-card">
                        <div class="form-row" style="margin-bottom: 0;">
                            <div class="form-group">
                                <label for="<%= TxtModalAmtReceived.ClientID %>">Amount Received</label>
                                <asp:TextBox ID="TxtModalAmtReceived" runat="server" CssClass="form-control" Text="0.00"
                                    TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label for="<%= DdlModalPaymentMode.ClientID %>">Payment Mode</label>
                                <asp:DropDownList ID="DdlModalPaymentMode" runat="server" CssClass="form-select">
                                    <asp:ListItem Text="UPI" Value="UPI"></asp:ListItem>
                                    <asp:ListItem Text="Cash" Value="Cash"></asp:ListItem>
                                    <asp:ListItem Text="Transfer" Value="Transfer"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <asp:Button ID="BtnModalCancel" runat="server" Text="Cancel" CssClass="modal-btn btn-cancel"
                        OnClientClick="closeModal(); return false;" />
                    <asp:Button ID="BtnModalSaveEntry" runat="server" Text="Save Entry" CssClass="modal-btn btn-save" />
                </div>
            </div>
        </div>

        <script type="text/javascript">
            const modalOverlay = document.getElementById('modalOverlay');
            function openModal() { modalOverlay.style.display = 'flex'; }
            function closeModal() { modalOverlay.style.display = 'none'; }
            window.onclick = function (event) { if (event.target == modalOverlay) closeModal(); }

            // Client-side search filtering for LedgerTable (Global Search)
            document.addEventListener('DOMContentLoaded', function () {
                const searchInput = document.getElementById('tableSearch');
                if (searchInput) {
                    searchInput.addEventListener('keyup', function () {
                        const filter = this.value.toLowerCase();
                        const rows = document.querySelectorAll('#LedgerTable tbody tr');
                        rows.forEach(row => {
                            const text = row.textContent.toLowerCase();
                            row.style.display = text.includes(filter) ? '' : 'none';
                        });
                    });
                }

                makeTableResizable('LedgerTable');
                applySavedColState();
            });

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

            // Customize Column State & Visibility Logic
            const TOTAL_COLUMNS = 8;

            function getSavedColState() {
                const saved = localStorage.getItem('cols_onduty_ledger');
                if (saved) {
                    try { return JSON.parse(saved); } catch (e) {}
                }
                return new Array(TOTAL_COLUMNS).fill(true);
            }

            function saveColState(colIndex, isVisible) {
                const state = getSavedColState();
                state[colIndex] = isVisible;
                localStorage.setItem('cols_onduty_ledger', JSON.stringify(state));
            }

            function toggleColVisibility(colIndex, show) {
                const table = document.getElementById('LedgerTable');
                if (!table) return;

                const th = table.querySelector(`thead tr th:nth-child(${colIndex + 1})`);
                if (th) th.style.display = show ? '' : 'none';

                const rows = table.querySelectorAll('tbody tr');
                rows.forEach(row => {
                    const td = row.querySelector(`td:nth-child(${colIndex + 1})`);
                    if (td) td.style.display = show ? '' : 'none';
                });

                saveColState(colIndex, show);
            }

            function applySavedColState() {
                const state = getSavedColState();
                for (let i = 0; i < TOTAL_COLUMNS; i++) {
                    const table = document.getElementById('LedgerTable');
                    if (table) {
                        const th = table.querySelector(`thead tr th:nth-child(${i + 1})`);
                        if (th) th.style.display = state[i] ? '' : 'none';

                        const rows = table.querySelectorAll('tbody tr');
                        rows.forEach(row => {
                            const td = row.querySelector(`td:nth-child(${i + 1})`);
                            if (td) td.style.display = state[i] ? '' : 'none';
                        });
                    }
                }
                
                // Sync checkboxes
                const menu = document.getElementById('customizeMenu');
                if (menu) {
                    const checkboxes = menu.querySelectorAll('.customize-option input[type="checkbox"]');
                    checkboxes.forEach((chk, idx) => {
                        if (idx < TOTAL_COLUMNS) {
                            chk.checked = state[idx];
                        }
                    });
                }
            }

            // Resizable columns logic
            function makeTableResizable(tableId) {
                const table = document.getElementById(tableId);
                if (!table) return;

                // 1. Get the current widths while layout is still auto (natural layout)
                const cols = table.querySelectorAll('thead th');
                const naturalWidths = Array.from(cols).map(col => {
                    // Fallback to a reasonable default if column is hidden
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
                    const isLast = (idx === cols.length - 1);
                    const minW = isLast ? 120 : 80;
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
                    const isLast = (idx === cols.length - 1);
                    const minW = isLast ? 120 : 80;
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
                            const isLast = (idx === cols.length - 1);
                            const minW = isLast ? 120 : 80;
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

            // Close filter dropdowns when clicking outside
            document.addEventListener('click', function () {
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => d.classList.remove('show'));
            });

            if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                var prm = Sys.WebForms.PageRequestManager.getInstance();
                prm.add_endRequest(function () {
                    makeTableResizable('LedgerTable');
                    applySavedColState();
                });
            }
        </script>
    </asp:Content>

