import os
import re

directory = r"d:\atten\AttendanceHRSoftware  main"

files_to_check = [
    "AdvanceApproval.aspx",
    "CompOffApproval.aspx",
    "HalfDayApproval.aspx",
    "LateApproval.aspx",
    "LeaveApproval.aspx",
    "OnDutyApproval.aspx",
    "OTApproval.aspx",
    "PermissionApproval.aspx",
    "TimeChangeApproval.aspx"
]

replacement_html = """            <div style="display: flex; justify-content: flex-end; padding: 0 0 15px 0;">
                <div class="d-flex gap-3" style="align-items: stretch;">
                    <div id="pag_history_rows" onclick="event.stopPropagation()" style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 8px 16px;">
                        <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                        <select onchange="changeRowsPerPage('history', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                            <option value="5">5</option>
                            <option value="10" selected>10</option>
                            <option value="25">25</option>
                            <option value="50">50</option>
                        </select>
                    </div>
                    <div class="stat-item" onclick="event.stopPropagation()" style="background: #eef2ff; border: 1px solid #c7d2fe; padding: 8px 16px; border-radius: 12px; text-align: center; min-width: 120px; display: flex; flex-direction: column; justify-content: center;">
                        <div style="font-size: 0.65rem; font-weight: 800; color: #3730a3; text-transform: uppercase;">Total Approved</div>
                        <asp:Label ID="lblHistoryTotalCount" runat="server" Text="0" style="font-size: 1.1rem; font-weight: 800; color: #312e81;"></asp:Label>
                    </div>
                </div>
            </div>
            <div class="history-accordion open" id="historyAccordion">
                <div class="accordion-header" onclick="toggleHistory()">
                    <div class="accordion-title-group">
                        <i class="fas fa-history"></i>
                        <h2>Approval History</h2>
                    </div>
                    
                    <i class="fas fa-chevron-down accordion-icon"></i>
                </div>"""


for filename in files_to_check:
    path = os.path.join(directory, filename)
    with open(path, "r", encoding="utf-8") as f:
        content = f.read()

    # We want to match:
    # <div class="history-accordion... id="historyAccordion">
    # ... up to ...
    # <i class="fas fa-chevron-down accordion-icon...</i>
    #                     </div>
    #                 </div>
    
    pattern = r'<div class="history-accordion(?: open)?" id="historyAccordion">\s*<div class="accordion-header" onclick="toggleHistory\(\)">\s*<div class="accordion-title-group">\s*<i class="fas fa-history"></i>\s*<h2>Approval History</h2>\s*</div>\s*<div style="display: flex; align-items: center; gap: 16px;" onclick="event\.stopPropagation\(\)">.*?<i class="fas fa-chevron-down accordion-icon".*?</i>\s*</div>\s*</div>'
    
    if re.search(pattern, content, re.DOTALL):
        content = re.sub(pattern, replacement_html, content, flags=re.DOTALL)
        with open(path, "w", encoding="utf-8") as f:
            f.write(content)
        print(f"Fixed {filename}")
    else:
        print(f"Not matched in {filename}")
