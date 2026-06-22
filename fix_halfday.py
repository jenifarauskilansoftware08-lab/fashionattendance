import re

with open('empHalfDayLedger.aspx', 'r', encoding='utf-8') as f:
    text = f.read()

# 1. Replace Header and Filter Section to match Late Ledger layout
header_replacement = '''            <!-- Header Section -->
            <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-4 mb-4">
                <div class="header-info-group">
                    <a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background='#e2e8f0';" onmouseout="this.style.background='#f1f5f9';"><i class="fas fa-arrow-left"></i></a>
                    <div class="header-icon-container" style="width: 44px; height: 44px; background: #e0f2fe; border-radius: 12px; display: flex; align-items: center; justify-content: center; color: #0284c7; margin-right:12px;">
                        <i class="fas fa-calendar-check fa-lg"></i>
                    </div>
                    <div>
                        <h1 class="h1-title mb-1" style="font-size:1.5rem; font-weight:700;">Half Day Ledger</h1>
                        <p class="header-desc" style="color:#64748b; margin:0; font-size:0.85rem;">Review and manage half-day records and deductions.</p>
                    </div>
                </div>
                
                <div class="filter-group shadow-none border" style="background:#fff; border-radius:12px; padding:8px 16px;">
                    <asp:UpdatePanel ID="upFilters" runat="server">
                        <ContentTemplate>
                            <div class="d-flex align-items-center gap-2">
                                <asp:Literal ID="litDebug" runat="server"></asp:Literal>
                                <div class="date-picker-wrapper" style="display:none;">
                                    <span class="text-muted small fw-bold d-block mb-1 ms-1">Employee</span>
                                    <asp:DropDownList ID="ddlEmployeesFilter" runat="server" CssClass="filter-input py-2 border-0 bg-transparent" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                                        <asp:ListItem Text="All Employees" Value="All"></asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                                <div class="date-picker-wrapper">
                                    <span class="text-muted small fw-bold d-block mb-1 ms-1">From Date</span>
                                    <asp:TextBox ID="txtStartDateFilter" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent" placeholder="From Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                                </div>
                                <div class="vr mx-2" style="height: 30px;"></div>
                                <div class="date-picker-wrapper">
                                    <span class="text-muted small fw-bold d-block mb-1 ms-1">To Date</span>
                                    <asp:TextBox ID="txtEndDateFilter" runat="server" CssClass="filter-input date-filter py-2 border-0 bg-transparent" placeholder="To Date" AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                                </div>
                                
                                <div class="d-flex gap-2 ms-2">
                                    <asp:LinkButton ID="btnExport" runat="server" CssClass="action-btn-styled blue" OnClick="btnExport_Click">
                                        <i class="fas fa-download"></i> Export <i class="fas fa-chevron-down ms-1 small"></i>
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnClearFilters" runat="server" CssClass="action-btn-styled" OnClick="btnClearFilters_Click" Visible="false">
                                        <i class="fas fa-times"></i>
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnRefresh" runat="server" CssClass="action-btn-styled" OnClick="btnRefresh_Click" Visible="false">
                                        <i class="fas fa-sync-alt"></i>
                                    </asp:LinkButton>
                                </div>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </div>
            </div>'''

# Replace header block (from <!-- Header Section --> up to just before <!-- Stats Bar -->)
text = re.sub(r'<!-- Header Section -->[\s\S]*?<!-- Stats Bar -->', header_replacement + '\n\n            <!-- Stats Bar -->', text)

# Remove the old standalone <!-- Filters --> section (lines 575 to 601)
text = re.sub(r'<!-- Filters -->\s*<asp:UpdatePanel ID="upFilters" runat="server">[\s\S]*?</asp:UpdatePanel>\s*<!-- Ledger Table -->', '<!-- Ledger Table -->', text)


# 3. Replace table-header-group to match Late Ledger (Rows dropdown)
table_header_replacement = '''                <div class="table-header-group d-flex justify-content-between align-items-center p-3 border-bottom">
                    <div class="search-box" style="display:none !important;">
                        <i class="fas fa-search"></i>
                        <asp:TextBox ID="txtSearch" runat="server" placeholder="Search by name or ID..." AutoPostBack="true" OnTextChanged="Filter_Changed"></asp:TextBox>
                    </div>
                    <div class="d-flex align-items-center gap-2 ms-auto">
                        <span class="text-muted small fw-bold">Rows:</span>
                        <select class="filter-control py-1 px-2" style="width: auto; height: auto; font-size: 0.85rem; border:1px solid #e2e8f0; border-radius:8px;">
                            <option>10</option>
                        </select>
                        <span class="text-muted small fw-bold">rows</span>
                    </div>
                </div>'''

text = re.sub(r'<div class="table-header-group">[\s\S]*?</div>\s*<div class="table-responsive">', table_header_replacement + '\n\n                <div class="table-responsive">', text)


# 4. Modify Stats Bar CSS so it stretches better (metric cards flex instead of auto-fit)
# The CSS was in the <style> tag at the top. Let's fix the .metric-cards-row and .metric-card there
css_replacement = '''            /* Metric Cards Flex Layout */
            .metric-cards-row {
                display: flex;
                flex-wrap: wrap;
                gap: 20px;
                margin-bottom: 24px;
            }
            .metric-card {
                flex: 1 1 calc(33.33% - 16px);
                min-width: 200px;
                background: white;
                border-radius: 16px;
                padding: 20px;
                border: 1px solid #f1f5f9;
                box-shadow: 0 4px 6px -1px rgba(0,0,0,0.02);
                display: flex;
                align-items: flex-start;
                gap: 16px;
                transition: transform 0.2s, box-shadow 0.2s;
            }
            .metric-card:hover {
                transform: translateY(-2px);
                box-shadow: 0 10px 15px -3px rgba(0,0,0,0.05);
            }
            .metric-icon {
                width: 44px;
                height: 44px;
                border-radius: 12px;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.25rem;
                flex-shrink: 0;
            }'''

text = re.sub(r'\.metric-cards-row\s*{[\s\S]*?}\s*\.metric-card\s*{[\s\S]*?}\s*\.metric-icon\s*{[\s\S]*?}', css_replacement, text)

# Add .header-info-group if missing
if '.h1-title' not in text:
    text = text.replace('</style>', '''            .h1-title { font-size: 1.5rem; font-weight: 800; color: #1e293b; }
            .header-desc { font-size: 0.9rem; color: #64748b; margin: 0; }
            .date-picker-wrapper { display: flex; flex-direction: column; }
        </style>''')

with open('empHalfDayLedger.aspx', 'w', encoding='utf-8') as f:
    f.write(text)

print("Done Half Day Layout Update")
