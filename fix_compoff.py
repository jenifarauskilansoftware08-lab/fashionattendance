import re

with open('empCompOffLedger.aspx', 'r', encoding='utf-8') as f:
    text = f.read()

# Replace Header and Stat Cards to match Late Ledger layout perfectly
header_and_stats_replacement = '''            <!-- Header Section -->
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
            </div>'''

# We want to replace from <!-- Header Section --> up to <!-- Table -->
text = re.sub(r'<!-- Header Section -->[\s\S]*?<!-- Table -->', header_and_stats_replacement + '\n\n        <!-- Table -->', text)
# If <!-- Header Section --> was not found, try to replace from <!-- Header --> to <!-- Table -->
if '<!-- Header Section -->' not in text:
    text = re.sub(r'<!-- Header -->[\s\S]*?<!-- Table -->', header_and_stats_replacement + '\n\n        <!-- Table -->', text)
    
# Remove old filter blocks just in case they were left behind
text = re.sub(r'<div class="filter-row">[\s\S]*?</div>\s*<!-- Table -->', '<!-- Table -->', text)

# Table Header Group formatting
table_header_replacement = '''                <div class="table-header-group d-flex justify-content-between align-items-center p-3 border-bottom">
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
                </div>'''

text = re.sub(r'<div class="table-header-group"[^>]*>[\s\S]*?</div>\s*<div class="table-responsive">', table_header_replacement + '\n            <div class="table-responsive">', text)


# CSS Updates
css_to_add = '''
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
'''

# Remove any old .metric-cards-row CSS
text = re.sub(r'\.metric-cards-row\s*{[\s\S]*?}\s*\.metric-card\s*{[\s\S]*?}\s*\.metric-icon\s*{[\s\S]*?}\s*\.metric-data\s*{[\s\S]*?}\s*\.metric-label\s*{[\s\S]*?}\s*\.metric-value\s*{[\s\S]*?}', '', text)

if '.h1-title' not in text:
    text = text.replace('</style>', css_to_add + '\n        </style>')

with open('empCompOffLedger.aspx', 'w', encoding='utf-8') as f:
    f.write(text)

print("Comp Off Layout Updated")
