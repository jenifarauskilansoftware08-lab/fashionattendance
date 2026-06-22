import re

with open('empOnDutyLedger.aspx', 'r', encoding='utf-8') as f:
    text = f.read()

header_replacement = '''            <!-- Header Section -->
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
            </div>'''

table_header_replacement = '''            <!-- Ledger Table -->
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
                    <table id="LedgerTable" class="w-100">'''

text = re.sub(r'<!-- Page Header -->[\s\S]*?</div>\s*</div>\s*</div>\s*</div>', header_replacement, text)
text = re.sub(r'<!-- Ledger Table -->\s*<div class="ledger-card">\s*<div class="table-responsive">\s*<table id="LedgerTable" class="w-100">', table_header_replacement, text)

# Add pagination container at the end of the table
pager_replacement = '''                    </table>
                </div>
                
                <!-- Pagination Section -->
                <div class="mt-4 px-3 py-3 d-flex justify-content-between align-items-center border-top">
                    <asp:Label ID="lblShowingRecords" runat="server" CssClass="text-muted small fw-medium" Text="Showing 0 to 0 of 0 records"></asp:Label>
                    <div class="custom-pager d-flex align-items-center gap-2">
                        <a href="#" class="pager-btn-arrow disabled" style="opacity:0.4; pointer-events:none;"><i class="fas fa-chevron-left"></i></a>
                        <span class="pager-number-active">1</span>
                        <a href="#" class="pager-btn-arrow disabled" style="opacity:0.4; pointer-events:none;"><i class="fas fa-chevron-right"></i></a>
                    </div>
                </div>
            </div>'''

text = re.sub(r'</table>\s*</div>\s*</div>', pager_replacement, text)

with open('empOnDutyLedger.aspx', 'w', encoding='utf-8') as f:
    f.write(text)
