import re

with open('empLeaveLedger.aspx', 'r', encoding='utf-8') as f:
    text = f.read()

# 1. Update the table-header-group
table_header_replacement = '''                <div class="table-header-group d-flex justify-content-between align-items-center p-3 border-bottom">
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
                </div>'''

text = re.sub(
    r'<div class="table-header-group">[\s\S]*?<div class="table-responsive">',
    table_header_replacement + '\n                <div class="table-responsive">',
    text
)

# 2. Add pagination section below table
pagination_html = '''                </div>

                <!-- Pagination Section -->
                <div class="mt-4 px-3 py-3 d-flex justify-content-between align-items-center border-top">
                    <asp:Label ID="lblShowingRecords" runat="server" CssClass="text-muted small fw-medium" Text="Showing records"></asp:Label>
                    <div class="custom-pager d-flex align-items-center gap-2">
                        <a href="#" class="pager-btn-arrow disabled" style="opacity:0.4; pointer-events:none;"><i class="fas fa-chevron-left"></i></a>
                        <span class="pager-number-active">1</span>
                        <a href="#" class="pager-btn-arrow disabled" style="opacity:0.4; pointer-events:none;"><i class="fas fa-chevron-right"></i></a>
                    </div>
                </div>
            </div>'''

text = re.sub(
    r'</div>\s*</div>\s*</div>\s*<asp:Panel ID="modalOverlay"',
    pagination_html + '\n        </div>\n\n        <asp:Panel ID="modalOverlay"',
    text
)

# 3. Add custom-pager CSS if it's missing
css_to_add = '''
            .custom-pager .pager-btn-arrow { display: inline-flex; align-items: center; justify-content: center; width: 36px; height: 36px; border-radius: 8px; border: 1px solid #cbd5e1; color: #475569; text-decoration: none; transition: all 0.2s; background: #ffffff; }
            .custom-pager .pager-btn-arrow:hover:not([disabled]):not(.aspNetDisabled) { background: #f1f5f9; border-color: #94a3b8; color: #1e293b; }
            .custom-pager .pager-number-active { display: inline-flex; align-items: center; justify-content: center; width: 36px; height: 36px; border-radius: 8px; background: #7c3aed; color: white; font-weight: 700; }
'''
if '.custom-pager' not in text:
    text = text.replace('        </style>', css_to_add + '        </style>')

with open('empLeaveLedger.aspx', 'w', encoding='utf-8') as f:
    f.write(text)

print("Updated Leave Ledger layout with pagination and rows options.")
