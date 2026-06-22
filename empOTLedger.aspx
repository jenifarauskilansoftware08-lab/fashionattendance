<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empOTLedger.aspx.vb" Inherits="AttendanceHRSoftware.empOTLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        <link rel="stylesheet" href="Content/OTLedger.css?v=<%= DateTime.Now.Ticks %>">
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

            /* Pager Style */
            .custom-pager .pager-btn-arrow {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                width: 36px;
                height: 36px;
                border-radius: 8px;
                border: 1px solid #cbd5e1;
                color: #475569;
                text-decoration: none;
                transition: all 0.2s;
                background: #ffffff;
            }
            .custom-pager .pager-btn-arrow:hover:not([disabled]):not(.aspNetDisabled) {
                background: #f1f5f9;
                border-color: #94a3b8;
                color: #1e293b;
            }
            .custom-pager .pager-btn-arrow[disabled],
            .custom-pager .pager-btn-arrow.aspNetDisabled {
                opacity: 0.4;
                cursor: not-allowed;
                background: #f8fafc;
                pointer-events: none;
            }
            .custom-pager .pager-number-active {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                width: 36px;
                height: 36px;
                border-radius: 8px;
                background: #ea580c;
                color: white;
                font-weight: 700;
            }        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <asp:UpdatePanel ID="upOTLedger" runat="server">
            <ContentTemplate>
        <div class="container-fluid py-4">
            <!-- Header Section -->
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                    <a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background='#e2e8f0';" onmouseout="this.style.background='#f1f5f9';"><i class="fas fa-arrow-left"></i></a>
                    <div class="header-icon-container">
                        <i class="fas fa-business-time"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1">OT Ledger</h1>
                        <p class="header-desc">Track overtime hours and payments.</p>
                    </div>
                </div>
                <div class="filter-group shadow-none border">
                    <div class="d-flex align-items-center gap-2">
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                            <asp:TextBox ID="txtFilterStartDate" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent"
                                AutoPostBack="true" OnTextChanged="Filter_Changed" Placeholder="From Date"></asp:TextBox>
                        </div>
                        <div class="vr mx-2" style="height: 30px;"></div>
                        <div class="date-picker-wrapper">
                            <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                            <asp:TextBox ID="txtFilterEndDate" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent"
                                AutoPostBack="true" OnTextChanged="Filter_Changed" Placeholder="To Date"></asp:TextBox>
                        </div>
                        <asp:LinkButton ID="btnExport" runat="server" CssClass="action-btn-styled purple ms-2">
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
                        <span class="metric-sub">OT sessions found</span>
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
                        <i class="fas fa-hourglass-half"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total OT Hours</span>
                        <div class="metric-value"><asp:Literal ID="litTotalHours" runat="server" Text="0"></asp:Literal></div>
                        <span class="metric-sub">Accumulated OT</span>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-icon" style="background: #f0f9ff; color: #0ea5e9;">
                        <i class="fas fa-indian-rupee-sign"></i>
                    </div>
                    <div class="metric-data">
                        <span class="metric-label">Total OT Pay</span>
                        <div class="metric-value"><asp:Literal ID="litTotalPay" runat="server" Text="&#8377;0.00"></asp:Literal></div>
                        <span class="metric-sub">Total amount</span>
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
                <div class="table-header-group">
                    <div class="search-box" style="display:none !important;">
                        <i class="fas fa-search"></i>
                        <input type="text" placeholder="Search by request no..." id="tableSearch">
                    </div>
                <div class="d-flex align-items-center gap-2 ms-auto"><span class="text-muted small fw-bold">Rows:</span><asp:DropDownList ID="ddlPageSize" runat="server" CssClass="filter-control py-1 px-2" style="width: auto; height: auto; font-size: 0.85rem;" AutoPostBack="True" OnSelectedIndexChanged="ddlPageSize_SelectedIndexChanged">
                    <asp:ListItem Text="5" Value="5"></asp:ListItem>
                    <asp:ListItem Text="10" Value="10" Selected="True"></asp:ListItem>
                    <asp:ListItem Text="25" Value="25"></asp:ListItem>
                    <asp:ListItem Text="50" Value="50"></asp:ListItem>
                    <asp:ListItem Text="100" Value="100"></asp:ListItem>
                </asp:DropDownList><span class="text-muted small fw-bold">rows</span></div>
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
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;">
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
                                        <span>IN TIME</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterInTime')"></i>
                                        <div id="filterInTime" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search In Time..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>OUT TIME</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOutTime')"></i>
                                        <div id="filterOutTime" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Out Time..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>TOTAL HOURS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterTotalHours')"></i>
                                        <div id="filterTotalHours" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Hours..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>STATUS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStatus')"></i>
                                        <div id="filterStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Status..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </th>
                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default; position: relative;">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>OT PAY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOtPay')"></i>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                        <div id="filterOtPay" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Pay..." onkeyup="filterLedgerTable(this, 7)" />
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
                                                    <span>IN TIME</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                    <span>OUT TIME</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>TOTAL HOURS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>STATUS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                    <span>OT PAY</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                                <th style="border-bottom: none;"></th>
                            </tr>
                        </thead>
                        <tbody id="otEntriesTableBody" runat="server">
                            <asp:Repeater ID="rptOTEntries" runat="server">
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
                                        <td class="date-cell fw-bold">
                                            <%# Eval("WorkDate") %>
                                        </td>
                                        <td class="time-cell fw-medium">
                                            <%# Eval("InTime") %>
                                        </td>
                                        <td class="time-cell fw-medium">
                                            <%# Eval("OutTime") %>
                                        </td>
                                        <td>
                                            <span class="late-pill d-flex align-items-center justify-content-center gap-2" style="background: #fff9e6; color: #d97706; padding: 6px 12px; border-radius: 20px; display: inline-flex;">
                                                <i class="far fa-clock small"></i> <%# Eval("TotalHours") %>
                                            </span>
                                        </td>
                                        <td>
                                            <span class='<%# "badge-" & Eval("Status").ToString().ToLower() %>' style="border-radius: 20px; padding: 6px 14px; display: inline-flex; align-items: center; gap: 6px;">
                                                <i class='<%# If(Eval("Status").ToString().ToLower() = "approved", "fas fa-check-circle", "far fa-circle") %>'></i>
                                                <%# Eval("Status") %>
                                            </span>
                                            <div class="text-muted small mt-1" style="font-size:0.72rem;">
                                                <%# If(Eval("Status").ToString().Equals("Approved", StringComparison.OrdinalIgnoreCase) AndAlso Eval("ApprovedBy").ToString() <> "-", "Approved by " & Eval("ApprovedBy").ToString(), "") %>
                                            </div>
                                        </td>
                                        <td class="deduction-cell fw-extrabold" style="font-size: 1rem;"><%# Eval("OTPay") %></td>
                                        <td>
                                            <button type="button" class="btn btn-link text-muted p-0"><i class="fas fa-ellipsis-v"></i></button>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Pagination Section -->
            <div class="mt-4 px-2 d-flex justify-content-between align-items-center">
                <asp:Label ID="lblShowingRecords" runat="server" CssClass="text-muted small fw-medium"></asp:Label>
                <asp:Panel ID="pnlPager" runat="server">
                    <div class="custom-pager d-flex align-items-center gap-2">
                        <asp:LinkButton ID="btnPrev" runat="server" OnClick="btnPrev_Click" CssClass="pager-btn-arrow">
                            <i class="fas fa-chevron-left"></i>
                        </asp:LinkButton>
                        <span class="pager-number-active">
                            <asp:Label ID="lblPageIndex" runat="server"></asp:Label>
                        </span>
                        <asp:LinkButton ID="btnNext" runat="server" OnClick="btnNext_Click" CssClass="pager-btn-arrow">
                            <i class="fas fa-chevron-right"></i>
                        </asp:LinkButton>

                    </div>
                </asp:Panel>
            </div>
        </div>
        </ContentTemplate>
        <Triggers>
            <asp:PostBackTrigger ControlID="btnExport" />
        </Triggers>
    </asp:UpdatePanel>

        <div class="modal-overlay" id="modalOverlay" runat="server" clientidmode="Static">
            <div class="modal-box">
                <div class="modal-header">
                    <asp:Label ID="lblModalHeaderTitle" runat="server" Text="Add Overtime Entry" CssClass="modal-h2">
                    </asp:Label>
                    <asp:Label ID="lblModalHeaderDesc" runat="server"
                        Text="Record approved overtime by entering IN and OUT times." CssClass="modal-p"></asp:Label>
                </div>
                <div class="modal-body">
                    <div class="form-group">
                        <asp:Label ID="lblEmployee" runat="server" Text="Employee"></asp:Label>
                        <asp:DropDownList ID="ddlModalEmployees" runat="server" CssClass="form-select"
                            ClientIDMode="Static">
                            <asp:ListItem Text="Select Employee" Value="" Disabled="True" Selected="True">
                            </asp:ListItem>
                            <asp:ListItem Text="HRFDYL" Value="HRFDYL"></asp:ListItem>
                            <asp:ListItem Text="Sophia Chen" Value="Sophia Chen"></asp:ListItem>
                            <asp:ListItem Text="Marcus Miller" Value="Marcus Miller"></asp:ListItem>
                            <asp:ListItem Text="Elena Rodriguez" Value="Elena Rodriguez"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblDate" runat="server" Text="Date"></asp:Label>
                        <div class="input-group">
                            <asp:TextBox ID="txtModalDate" runat="server" CssClass="form-control"
                                placeholder="11-02-2026" ClientIDMode="Static"></asp:TextBox>
                            <i class="far fa-calendar"></i>
                        </div>
                    </div>
                    <div class="time-row">
                        <div class="form-group">
                            <asp:Label ID="lblInTime" runat="server" Text="In Time"></asp:Label>
                            <div class="input-group">
                                <asp:TextBox ID="txtModalInTime" runat="server" CssClass="form-control"
                                    placeholder="17:00" ClientIDMode="Static"></asp:TextBox>
                                <i class="far fa-clock"></i>
                            </div>
                        </div>
                        <div class="form-group">
                            <asp:Label ID="lblOutTime" runat="server" Text="Out Time"></asp:Label>
                            <div class="input-group">
                                <asp:TextBox ID="txtModalOutTime" runat="server" CssClass="form-control"
                                    placeholder="19:00" ClientIDMode="Static"></asp:TextBox>
                                <i class="far fa-clock"></i>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <asp:LinkButton ID="btnModalCancel" runat="server" CssClass="modal-btn btn-cancel"
                        OnClientClick="closeModal(); return false;">Cancel</asp:LinkButton>
                    <asp:LinkButton ID="btnModalSave" runat="server" CssClass="modal-btn btn-save">Save Entry
                    </asp:LinkButton>
                </div>
            </div>
        </div>

        <script>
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

            const modalOverlay = document.getElementById('modalOverlay');
            function openModal() { modalOverlay.style.display = 'flex'; }
            function closeModal() { modalOverlay.style.display = 'none'; }
            window.onclick = function (event) { if (event.target == modalOverlay) closeModal(); }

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
