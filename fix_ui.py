import re

css_to_add = """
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
"""

def fix_file(filename):
    with open(filename, 'r', encoding='utf-8') as f:
        content = f.read()

    # Append CSS
    if 'background: #EEF2FF !important;' not in content:
        content = content.replace('</style>', css_to_add + '\n        </style>')

    # Remove bg-light from thead
    content = content.replace('<thead class="bg-light">', '<thead>')

    # Fix lowercase spans in thead
    def upper_span(match):
        return f'<span>{match.group(1).upper()}</span>'
    
    # We only want to uppercase spans inside th. So we do a coarse replace.
    # Actually, it's safer to just let CSS handle it! I added text-transform: uppercase; to th!
    # So I don't even need to replace the span text manually!

    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)

fix_file('empHalfDayLedger.aspx')
fix_file('empOnDutyLedger.aspx')

# Now for empCompOffLedger.aspx which needs structural changes
with open('empCompOffLedger.aspx', 'r', encoding='utf-8') as f:
    comp = f.read()

# Replace the stat-card CSS and HTML with metric-card
metric_css = """
        .metric-cards-row { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 16px; margin-bottom: 24px; }
        .metric-card { background: white; border-radius: 20px; padding: 20px; border: 1px solid #f1f5f9; box-shadow: 0 4px 12px rgba(0,0,0,0.02); display: flex; align-items: center; gap: 16px; }
        .metric-icon { width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 1.2rem; }
        .metric-data { display: flex; flex-direction: column; }
        .metric-label { font-size: 0.75rem; color: #64748b; font-weight: 600; margin-bottom: 4px; }
        .metric-value { font-size: 1.1rem; font-weight: 800; color: #1e293b; }
"""

if '.metric-cards-row' not in comp:
    comp = comp.replace('</style>', metric_css + css_to_add + '\n        </style>')

# Replace HTML
old_stats = """        <!-- Stat Cards -->
        <div class="stat-row">
            <div class="stat-card blue">
                <div class="stat-label">Total Requests</div>
                <div class="stat-value"><asp:Literal ID="litTotal" runat="server" Text="0" /></div>
            </div>
            <div class="stat-card green">
                <div class="stat-label">Approved</div>
                <div class="stat-value"><asp:Literal ID="litApproved" runat="server" Text="0" /></div>
            </div>
            <div class="stat-card yellow">
                <div class="stat-label">Pending</div>
                <div class="stat-value"><asp:Literal ID="litPending" runat="server" Text="0" /></div>
            </div>
            <div class="stat-card red">
                <div class="stat-label">Rejected</div>
                <div class="stat-value"><asp:Literal ID="litRejected" runat="server" Text="0" /></div>
            </div>
        </div>"""

new_stats = """        <!-- Stat Cards -->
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
        </div>"""

comp = comp.replace(old_stats, new_stats)

with open('empCompOffLedger.aspx', 'w', encoding='utf-8') as f:
    f.write(comp)
