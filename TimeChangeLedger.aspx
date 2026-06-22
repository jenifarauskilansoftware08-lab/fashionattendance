<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="TimeChangeLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.TimeChangeLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>">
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
            .badge-req { font-size: 0.75rem; padding: 2px 8px; border-radius: 9999px; font-weight: 600; background: #f1f5f9; color: #475569; }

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

            /* Resizer Styles */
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
                border-right: 3px solid #7c3aed; /* Purple theme */
                height: 100%;
                top: 0;
            }

            .noselect {
                user-select: none;
            }

            /* Action Button */
            .action-btn {
                background: none;
                border: none;
                font-size: 1.1rem;
                cursor: pointer;
                color: #475569;
                transition: color 0.2s, transform 0.2s;
                padding: 4px 8px;
                border-radius: 6px;
            }

            .action-btn:hover {
                color: #7c3aed;
                background: #f1f5f9;
                transform: scale(1.15);
            }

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

            /* Resizer Styles */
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
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                                        <a href="Attendance.aspx" style="color:#64748b; text-decoration:none; margin-right:12px; font-size:1.25rem; display:inline-flex; align-items:center; justify-content:center; width:36px; height:36px; border-radius:10px; transition:all .2s;" onmouseover="this.style.color='#0f172a';this.style.background='#f1f5f9';" onmouseout="this.style.color='#64748b';this.style.background='transparent';" title="Back to Attendance">
                        <i class="fas fa-arrow-left"></i>
                    </a><div class="header-icon-container">
                        <i class="fas fa-history"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1">Time Change Ledger</h1>
                        <p class="header-desc">Track all approved employee time correction requests.</p>
                    </div>
                </div>
                <div class="filter-group shadow-none border">
                    <div class="d-flex align-items-center gap-2">
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                            <asp:DropDownList ID="ddlFilterEmployee" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" AutoPostBack="True"
                                OnSelectedIndexChanged="Filter_Changed">
                                <asp:ListItem Text="All Employees" Value=""></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                            <asp:TextBox ID="txtFilterFromDate" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" placeholder="From Date"
                                onfocus="(this.type='date')" onblur="(this.type='text')" AutoPostBack="True"
                                OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                            <asp:TextBox ID="txtFilterToDate" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" placeholder="To Date"
                                onfocus="(this.type='date')" onblur="(this.type='text')" AutoPostBack="True"
                                OnTextChanged="Filter_Changed"></asp:TextBox>
                        </div>
                        <asp:LinkButton ID="btnExport" runat="server" CssClass="action-btn-styled purple ms-2" OnClientClick="alert('Export functionality coming soon!'); return false;">
                            <i class="fas fa-file-export"></i> Export Data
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
                        <span class="metric-sub">Corrections</span>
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
                        <i class="fas fa-check"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Present Modifications</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litPresentChanges" runat="server" Text="0"></asp:Literal>
                        </div>
                        <span class="metric-sub">Punches adjusted</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fef2f2; color: #ef4444;">
                        <i class="fas fa-times"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Absent Markings</span>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                            <asp:Literal ID="litAbsentChanges" runat="server" Text="0"></asp:Literal>
                        </div>
                        <span class="metric-sub">Manual absences</span>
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

            <div class="ledger-card border-0 shadow-sm">
                <div class="ledger-table-controls d-flex justify-content-between align-items-center mb-0 px-3 py-3 border-bottom"><span class="text-muted small fw-medium">Showing 1 of 1 records</span><div class="d-flex align-items-center gap-2"><span class="small text-muted fw-bold">Rows:</span><select class="bg-white px-3 py-2 rounded-3 shadow-sm border border-light" style="width:90px;"><option>5</option><option selected>10</option><option>25</option><option>50</option><option>100</option></select></div></div>
                <div class="table-responsive">
                    <table class="w-100" id="LedgerTable">
                        <thead style="background: #EEF2FF;">
                            <tr>
                                <th style="color: #64748b; font-size: 0.7rem; border-bottom: none; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REQ NO</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqNo')"></i>
                                        <div id="filterReqNo" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Req No..." onkeyup="filterLedgerTable(this, 0)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #64748b; font-size: 0.7rem; border-bottom: none; text-align: left; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>EMPLOYEE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmp')"></i>
                                        <div id="filterEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerTable(this, 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #64748b; font-size: 0.7rem; border-bottom: none; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>DATE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                                        <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Date..." onkeyup="filterLedgerTable(this, 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #64748b; font-size: 0.7rem; border-bottom: none; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>TYPE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterType')"></i>
                                        <div id="filterType" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Type..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #64748b; font-size: 0.7rem; border-bottom: none; cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>OLD TIMES</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOld')"></i>
                                        <div id="filterOld" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Old Times..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #64748b; font-size: 0.7rem; border-bottom: none; cursor: default;" class="center-col">
                                    <div class="col-filter-container">
                                        <span>NEW TIMES</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterNew')"></i>
                                        <div id="filterNew" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search New Times..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #64748b; font-size: 0.7rem; border-bottom: none; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REASON</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReason')"></i>
                                        <div id="filterReason" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Reason..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #64748b; font-size: 0.7rem; border-bottom: none; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REQUESTED ON</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqOn')"></i>
                                        <div id="filterReqOn" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Requested..." onkeyup="filterLedgerTable(this, 7)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #64748b; font-size: 0.7rem; border-bottom: none; cursor: default; position: relative;">
                                    <div class="col-filter-container">
                                        <span>APPROVED BY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppBy')"></i>
                                        <div id="filterAppBy" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Approver..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #64748b; font-size: 0.7rem; border-bottom: none; cursor: default; position: relative;" class="center-col">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>ACTION</span>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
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
                                                    <span>OLD TIMES</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>NEW TIMES</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>REASON</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                    <span>REQUESTED ON</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                    <span>APPROVED BY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(9, this.checked)" />
                                                    <span>ACTION</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                    <tbody id="ledgerTableBody" runat="server">
                        <asp:Repeater ID="rptTimeChangeEntries" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td><span class="badge-req">
                                            <%# Eval("RequestNo") %>
                                        </span></td>
                                    <td>
                                        <div class="employee-profile">
                                            <div class="avatar">
                                                <%# If(Not String.IsNullOrEmpty(Eval("PhotoPath").ToString()), 
                                                    "<img src='" & Eval("PhotoPath").ToString() & "' class='avatar-img' />", 
                                                    If(Eval("EmployeeName") IsNot Nothing AndAlso Eval("EmployeeName").ToString().Length > 0, Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>
                                            </div>
                                            <div class="employee-info">
                                                <span class="employee-name">
                                                    <%# Eval("EmployeeName") %>
                                                </span>
                                                <span class="employee-role">
                                                    <%# Eval("EmployeeRole") %>
                                                </span>
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <div style="font-weight: 600;">
                                            <%# Eval("TCDate") %>
                                        </div>
                                    </td>
                                    <td>
                                        <%# Eval("AttType") %>
                                    </td>
                                    <td style="color:#64748b; font-size:0.85rem;" class="center-col">
                                        <%# Eval("CurrentTimes") %>
                                    </td>
                                    <td style="color:#059669; font-weight:600; font-size:0.85rem;" class="center-col">
                                        <%# Eval("NewTimes") %>
                                    </td>
                                    <td style="font-size: 0.85rem;">
                                        <%# Eval("Reason") %>
                                    </td>
                                    <td><span class="requested-on-val">
                                            <%# Eval("RequestedOn") %>
                                        </span></td>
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
                                    <td class="text-end pe-4 center-col">
                                        <asp:Button ID="BtnViewRow" runat="server" CssClass="action-btn"
                                            Text="&#128065;"
                                            CommandArgument='<%# Eval("EmployeeId") & ";" & Eval("TCDate") & ";" & Eval("RequestNo") %>'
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

        <asp:Panel ID="viewModalOverlay" runat="server" CssClass="modal-overlay" style="display: none;">
            <div class="modal-box" style="border-top: 5px solid #7c3aed;">
                <div class="modal-header">
                    <div class="d-flex align-items-center gap-2">
                        <div style="width: 32px; height: 32px; background: #f5f3ff; border-radius: 8px; display: flex; align-items: center; justify-content: center; color: #7c3aed;">
                            <i class="fas fa-eye"></i>
                        </div>
                        <h2 style="margin: 0; font-size: 1.25rem;">Time Correction Details</h2>
                    </div>
                    <p>Detailed information for this time change request.</p>
                </div>
                <div class="modal-body" style="padding: 10px 0;">
                    <div class="d-flex align-items-center gap-3 mb-4 p-3 rounded-3" style="background: #f8fafc; border: 1px solid #f1f5f9;">
                        <div class="modal-avatar" style="width: 48px; height: 48px; border-radius: 50%; background: #7c3aed; color: white; display: flex; align-items: center; justify-content: center; font-size: 1.2rem; font-weight: bold;">
                            <asp:Literal ID="litModalAvatar" runat="server"></asp:Literal>
                        </div>
                        <div>
                            <h4 style="margin: 0; font-weight: 700; color: #1e293b; font-size: 1rem;"><asp:Label ID="lblModalEmpName" runat="server"></asp:Label></h4>
                            <span style="font-size: 0.8rem; color: #64748b;">ID: <asp:Label ID="lblModalEmpId" runat="server"></asp:Label></span>
                        </div>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px;">
                        <div>
                            <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Request Number</span>
                            <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalReqNo" runat="server"></asp:Label></span>
                        </div>
                        <div>
                            <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Attendance Date</span>
                            <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalDate" runat="server"></asp:Label></span>
                        </div>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px;">
                        <div>
                            <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Correction Type</span>
                            <span style="font-size: 0.9rem; color: #1e293b; font-weight: 600;"><asp:Label ID="lblModalType" runat="server"></asp:Label></span>
                        </div>
                        <div>
                            <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Requested On</span>
                            <span style="font-size: 0.9rem; color: #1e293b; font-weight: 600;"><asp:Label ID="lblModalRequestedOn" runat="server"></asp:Label></span>
                        </div>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px; padding: 12px; background: #f8fafc; border-radius: 12px; border: 1px solid #f1f5f9;">
                        <div>
                            <span style="display: block; font-size: 0.75rem; color: #ef4444; font-weight: 700; text-transform: uppercase; margin-bottom: 4px;">Current Times</span>
                            <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalCurrentTimes" runat="server"></asp:Label></span>
                        </div>
                        <div>
                            <span style="display: block; font-size: 0.75rem; color: #10b981; font-weight: 700; text-transform: uppercase; margin-bottom: 4px;">Requested Times</span>
                            <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalNewTimes" runat="server"></asp:Label></span>
                        </div>
                    </div>

                    <div style="margin-bottom: 16px;">
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Approved By</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 600;"><asp:Label ID="lblModalApprovedBy" runat="server"></asp:Label></span>
                    </div>

                    <div style="margin-bottom: 16px;">
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Reason / Remarks</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 500; display: block; line-height: 1.4;"><asp:Label ID="lblModalReason" runat="server"></asp:Label></span>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="modal-btn btn-save" style="background: #7c3aed; color: white;" onclick="closeViewModal()">Close View</button>
                </div>
            </div>
        </asp:Panel>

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
            }

            // Close filter dropdowns when clicking outside
            document.addEventListener('click', function () {
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => d.classList.remove('show'));
            });

            function closeViewModal() {
                const overlay = document.getElementById('<%= viewModalOverlay.ClientID %>');
                if (overlay) {
                    overlay.style.display = 'none';
                }
            }

            window.onclick = function (event) {
                const viewOverlay = document.getElementById('<%= viewModalOverlay.ClientID %>');
                if (event.target == viewOverlay) closeViewModal();
            }

            document.addEventListener('DOMContentLoaded', function () {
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
                    const isEmployeeOrApprovedBy = (idx === 1 || idx === 8);
                    const minW = isEmployeeOrApprovedBy ? 220 : 80;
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
                    const isEmployeeOrApprovedBy = (idx === 1 || idx === 8);
                    const minW = isEmployeeOrApprovedBy ? 220 : 80;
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
                            const isEmployeeOrApprovedBy = (idx === 1 || idx === 8);
                            const minW = isEmployeeOrApprovedBy ? 220 : 80;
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

