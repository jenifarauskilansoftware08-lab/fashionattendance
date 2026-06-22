<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empLeaveLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.empLeaveLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        <link rel="stylesheet" href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>">
        <style>
            .header-icon-container { width: 44px; height: 44px; background: #fff7ed; border-radius: 12px; display: flex; align-items: center; justify-content: center; color: #ea580c; }
            .header-info-group { display: flex; align-items: flex-start; gap: 16px; }
            .metric-cards-row { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 16px; margin-bottom: 24px; }
            .metric-card { background: white; border-radius: 20px; padding: 20px; border: 1px solid #f1f5f9; box-shadow: 0 4px 12px rgba(0,0,0,0.02); display: flex; align-items: center; gap: 16px; }
            .metric-icon { width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 1.2rem; }
            .metric-data { display: flex; flex-direction: column; }
            .metric-label { font-size: 0.75rem; color: #64748b; font-weight: 600; margin-bottom: 4px; }
            .metric-value { font-size: 1.1rem; font-weight: 800; color: #1e293b; }
            .metric-sub { font-size: 0.7rem; color: #94a3b8; font-weight: 500; }
            
            /* Table Styling Updates */
            .table-header-group { display: flex; justify-content: space-between; align-items: center; padding: 16px 24px; border-bottom: 1px solid #f1f5f9; }
            .search-box { position: relative; width: 300px; }
            .search-box input { width: 100%; padding: 10px 16px 10px 40px; border: 1px solid #e2e8f0; border-radius: 12px; font-size: 0.85rem; outline: none; transition: 0.2s; }
            .search-box input:focus { border-color: #ea580c; box-shadow: 0 0 0 3px rgba(234, 88, 12, 0.1); }
            .search-box i { position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: #94a3b8; font-size: 0.9rem; }
            
            .table-actions { display: flex; gap: 10px; }
            .action-btn-styled { padding: 8px 16px; border-radius: 10px; font-size: 0.85rem; font-weight: 600; display: flex; align-items: center; gap: 8px; border: 1px solid #e2e8f0; background: white; color: #475569; transition: 0.2s; cursor: pointer; }
            .action-btn-styled:hover { background: #f8fafc; border-color: #cbd5e1; }
            .action-btn-styled.purple { background: #ea580c; color: white; border: none; }
            .action-btn-styled.purple:hover { background: #c2410c; }
            .badge-req { background: #fff7ed; color: #ea580c; border: none; font-size: 0.8rem; padding: 4px 12px; border-radius: 9999px; font-weight: 600; }
            
            .ledger-card { background: white; border-radius: 20px; box-shadow: 0 4px 12px rgba(0,0,0,0.02); overflow: hidden; border: 1px solid #f1f5f9; }
            .ledger-card table { width: 100%; border-collapse: collapse; }
            .ledger-card th { padding: 16px 24px; text-align: left; background: #f8fafc; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase; border-bottom: 1px solid #e2e8f0; }
            .ledger-card td { padding: 16px 24px; font-size: 0.9rem; color: #1e293b; border-bottom: 1px solid #f1f5f9; vertical-align: middle; }
            .ledger-card tbody tr:hover { background: #f8fafc; }
            
            .badge-approved { background: #dcfce7; color: #166534; padding: 6px 12px; border-radius: 20px; font-size: 0.75rem; font-weight: 600; }
            .badge-pending { background: #fef9c3; color: #854d0e; padding: 6px 12px; border-radius: 20px; font-size: 0.75rem; font-weight: 600; }
            .badge-rejected { background: #fee2e2; color: #991b1b; padding: 6px 12px; border-radius: 20px; font-size: 0.75rem; font-weight: 600; }

            /* Table Header Theme */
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
                background: rgba(0, 0, 0, 0.05) !important;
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

            .noselect { user-select: none; }
            .custom-pager .pager-btn-arrow { display: inline-flex; align-items: center; justify-content: center; width: 36px; height: 36px; border-radius: 8px; border: 1px solid #cbd5e1; color: #475569; text-decoration: none; transition: all 0.2s; background: #ffffff; }
            .custom-pager .pager-btn-arrow:hover:not([disabled]):not(.aspNetDisabled) { background: #f1f5f9; border-color: #94a3b8; color: #1e293b; }
            .custom-pager .pager-number-active { display: inline-flex; align-items: center; justify-content: center; width: 36px; height: 36px; border-radius: 8px; background: #7c3aed; color: white; font-weight: 700; }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4">
            <!-- Header Section -->
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                    <a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background='#e2e8f0';" onmouseout="this.style.background='#f1f5f9';"><i class="fas fa-arrow-left"></i></a>
                    <div class="header-icon-container" style="background: #fef3c7; color: #d97706;">
                        <i class="fas fa-door-open"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1">Leave Ledger</h1>
                        <p class="header-desc">Manage and track employee leave records.</p>
                    </div>
                </div>
                <div class="filter-group shadow-none border">
                    <div class="d-flex align-items-center gap-2">
                        <asp:PlaceHolder ID="phAdminFilter" runat="server">
                            <div class="date-picker-wrapper">
                                <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                                <asp:DropDownList ID="ddlFilterEmployee" runat="server" CssClass="filter-input py-2 border-0 bg-transparent"
                                    AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                                    <asp:ListItem Text="All Employees" Value=""></asp:ListItem>
                                    <asp:ListItem Text="Elena Rodriguez" Value="Elena Rodriguez"></asp:ListItem>
                                    <asp:ListItem Text="Marcus Miller" Value="Marcus Miller"></asp:ListItem>
                                    <asp:ListItem Text="Sophia Chen" Value="Sophia Chen"></asp:ListItem>
                                    <asp:ListItem Text="HRFDYL" Value="HRFDYL"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="vr mx-2" style="height: 30px;"></div>
                        </asp:PlaceHolder>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                            <asp:TextBox ID="txtFilterFromDate" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent"
                                AutoPostBack="true" OnTextChanged="Filter_Changed" Placeholder="From Date"></asp:TextBox>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                            <asp:TextBox ID="txtFilterToDate" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent"
                                AutoPostBack="true" OnTextChanged="Filter_Changed" Placeholder="To Date"></asp:TextBox>
                        </div>
                        <asp:LinkButton ID="btnExport" runat="server" CssClass="action-btn-styled purple ms-2" style="background: #d97706;">
                            <i class="fas fa-download"></i> Export <i class="fas fa-chevron-down ms-1 small"></i>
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
                        <div class="metric-value"><asp:Literal ID="litTotalRecords" runat="server" Text="0"></asp:Literal></div>
                        <span class="metric-sub">Leaves found</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #e9fdf6; color: #10b981;">
                        <i class="fas fa-calendar-alt"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Date Range</span>
                        <div class="metric-value"><asp:Literal ID="litDateRange" runat="server" Text="0 Days"></asp:Literal></div>
                        <span class="metric-sub"><asp:Literal ID="litDateRangeSub" runat="server" Text="-"></asp:Literal></span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #fff9f0; color: #f59e0b;">
                        <i class="fas fa-bed"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total Leaves</span>
                        <div class="metric-value"><asp:Literal ID="litTotalLeaves" runat="server" Text="0 Days"></asp:Literal></div>
                        <span class="metric-sub">Total time off</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #effef5; color: #22c55e;">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Approved</span>
                        <div class="metric-value"><asp:Literal ID="litApprovedCount" runat="server" Text="0"></asp:Literal></div>
                        <span class="metric-sub">This period</span>
                    </div>
                </div>
            </div>

            <!-- Ledger Table Section -->
            <div class="ledger-card border-0 shadow-sm">
                                <div class="table-header-group d-flex justify-content-between align-items-center p-3 border-bottom">
                    <div class="search-box" style="display:none !important;">
                        <i class="fas fa-search"></i>
                        <input type="text" placeholder="Search by request no..." id="tableSearch">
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
                    <table class="w-100" id="LedgerTable">
                        <thead style="background: #EEF2FF;">
                            <tr>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REQ NO</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqNo')"></i>
                                        <div id="filterReqNo" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Req No..." onkeyup="filterLedgerTable(this, 0)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; text-align: left; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>EMPLOYEE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmp')"></i>
                                        <div id="filterEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerTable(this, 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;" class="text-center">
                                    <div class="col-filter-container">
                                        <span>DATE</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                                        <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Date..." onkeyup="filterLedgerTable(this, 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REASON</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReason')"></i>
                                        <div id="filterReason" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Reason..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;" class="text-center">
                                    <div class="col-filter-container">
                                        <span>DAYS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDays')"></i>
                                        <div id="filterDays" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Days..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;" class="text-center">
                                    <div class="col-filter-container">
                                        <span>CL</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterCL')"></i>
                                        <div id="filterCL" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search CL..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;" class="text-center">
                                    <div class="col-filter-container">
                                        <span>DEDUCTION</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDeduct')"></i>
                                        <div id="filterDeduct" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Deduction..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>REQUESTED ON</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterReqOn')"></i>
                                        <div id="filterReqOn" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Requested..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default; position: relative;" class="text-center">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>STATUS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStatus')"></i>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                        <div id="filterStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Status..." onkeyup="filterLedgerTable(this, 8)" />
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
                                                    <span>DAYS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                    <span>DEDUCTION</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                    <span>REQUESTED ON</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                    <span>STATUS</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                                <th style="border-bottom: none;"></th>
                            </tr>
                        </thead>
                        <tbody id="ledgerTableBody" runat="server">
                            <asp:Repeater ID="rptLeaveEntries" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td>
                                            <span class="badge-req">
                                                <%# Eval("RequestNo") %>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="emp-cell align-items-center" style="display: flex;">
                                                <div class="emp-avatar" style="width: 40px; height: 40px; border-radius: 50%; overflow: hidden; background: #e2e8f0; display: flex; align-items: center; justify-content: center; font-weight: bold; color: #475569;">
                                                    <%# Eval("Initials") %>
                                                </div>
                                                <div class="emp-info text-start ms-2">
                                                    <div class="name fw-bold" style="font-size: 0.85rem;"><%# Eval("EmployeeName") %></div>
                                                    <div class="role text-muted small" style="font-size: 0.75rem;"><%# Eval("EmployeeRole") %></div>
                                                </div>
                                            </div>
                                        </td>
                                        <td class="text-center fw-medium" style="color: #475569; font-size: 0.85rem;">
                                            <%# Eval("DateRange") %>
                                        </td>
                                        <td style="color: #475569; font-size: 0.85rem;">
                                            <%# Eval("Reason") %>
                                        </td>
                                        <td class="text-center fw-bold" style="color: #1e293b; font-size: 0.85rem;">
                                            <%# Eval("DaysCount") %>
                                        </td>
                                                                                <td class="text-center fw-bold" style="color: #10b981; font-size: 0.85rem;">
                                            <%# Eval("CLApplied") %>
                                        </td>
                                        <td class="text-center fw-bold" style="color: #ef4444; font-size: 0.85rem;">
                                            <%# Eval("DeductionAmount") %>
                                        </td>
                                        <td style="color: #64748b; font-size: 0.85rem;">
                                            <%# Eval("RequestedOn") %>
                                        </td>
                                        <td class="text-center">
                                            <span class='<%# "badge-" & Eval("Status").ToString().ToLower() %>'>
                                                <%# Eval("Status") %>
                                            </span>
                                        </td>
                                        <td>
                                            <asp:Button ID="BtnView" runat="server" CssClass="btn btn-sm btn-light border" style="font-size: 0.75rem;"
                                                Enabled='<%# Eval("Status").ToString().Equals("Approved", StringComparison.OrdinalIgnoreCase) %>'
                                                Text="VIEW"
                                                CommandArgument='<%# Eval("EmployeeId") & ";" & Eval("FromDate", "{0:yyyy-MM-dd}") %>'
                                                OnClick="BtnViewRow_Click" />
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

        <asp:Panel ID="modalOverlay" runat="server" CssClass="modal-overlay">
            <div class="modal-box">
                <div class="modal-header">
                    <h2>View Leave Entry</h2>
                    <p>View details of the approved leave record.</p>
                </div>
                <div class="modal-body">
                    <div class="form-group">
                        <label for="<%= ddlEmployee.ClientID %>">Employee</label>
                        <asp:DropDownList ID="ddlEmployee" runat="server" CssClass="form-select" Enabled="false">
                            <asp:ListItem Text="Select Employee" Value="" Disabled="true" Selected="true">
                            </asp:ListItem>
                            <asp:ListItem Text="Elena Rodriguez" Value="Elena Rodriguez"></asp:ListItem>
                            <asp:ListItem Text="Marcus Miller" Value="Marcus Miller"></asp:ListItem>
                            <asp:ListItem Text="Sophia Chen" Value="Sophia Chen"></asp:ListItem>
                            <asp:ListItem Text="HRFDYL" Value="HRFDYL"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="form-group">
                        <label for="<%= ddlLeaveType.ClientID %>">Leave Type</label>
                        <asp:DropDownList ID="ddlLeaveType" runat="server" CssClass="form-select" Enabled="false">
                            <asp:ListItem Text="Casual Leave" Value="Casual Leave"></asp:ListItem>
                            <asp:ListItem Text="Sick Leave" Value="Sick Leave"></asp:ListItem>
                            <asp:ListItem Text="Earned Leave" Value="Earned Leave"></asp:ListItem>
                            <asp:ListItem Text="Other" Value="Other"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="date-row">
                        <div class="form-group">
                            <label for="<%= txtFromDate.ClientID %>">From Date</label>
                            <asp:TextBox ID="txtFromDate" runat="server" CssClass="form-control" TextMode="Date" ReadOnly="true">
                            </asp:TextBox>
                        </div>
                        <div class="form-group">
                            <label for="<%= txtToDate.ClientID %>">To Date</label>
                            <asp:TextBox ID="txtToDate" runat="server" CssClass="form-control" TextMode="Date" ReadOnly="true">
                            </asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label for="<%= txtReason.ClientID %>">Reason / Notes</label>
                        <asp:TextBox ID="txtReason" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3"
                            ReadOnly="true"></asp:TextBox>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="modal-btn btn-cancel" onclick="closeModal()">Close</button>
                    <asp:Button ID="btnSaveEntry" runat="server" Text="Save Entry" CssClass="modal-btn btn-save"
                        OnClick="btnSaveEntry_Click" Visible="false" />
                </div>
            </div>
        </asp:Panel>

        <script type="text/javascript">
            function openModal() {
                var modal = document.getElementById('<%= modalOverlay.ClientID %>');
                if (modal) { modal.style.display = 'flex'; }
            }
            function closeModal() {
                var modal = document.getElementById('<%= modalOverlay.ClientID %>');
                if (modal) { modal.style.display = 'none'; }
            }
            window.onclick = function (event) {
                var modal = document.getElementById('<%= modalOverlay.ClientID %>');
                if (event.target == modal) { closeModal(); }
            }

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
