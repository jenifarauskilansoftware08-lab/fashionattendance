import re

html_to_insert = '''<div class="accordion-header" onclick="toggleHistory()">
                    <div class="accordion-title-group">
                        <i class="fas fa-history"></i>
                        <h2>Approval History</h2>
                    </div>
                    
                    <div style="display: flex; align-items: center; gap: 16px;" onclick="event.stopPropagation()">
                        <div style="display: flex; align-items: center;">
                            <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                            <select onchange="changeRowsPerPage('history', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                                <option value="5">5</option>
                                <option value="10" selected>10</option>
                                <option value="25">25</option>
                                <option value="50">50</option>
                            </select>
                        </div>
                        <div style="display: flex; align-items: center; gap: 6px;">
                            <span style="font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Total Approved:</span>
                            <span style="font-size: 1rem; font-weight: 800; color: #10b981;" id="lblHistoryTotalCount">0</span>
                        </div>
                        <i class="fas fa-chevron-down accordion-icon" style="margin-left: 10px;"></i>
                    </div>
                </div>'''

for file_path in ['HalfDayApproval.aspx', 'CompOffApproval.aspx']:
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # Replace the old accordion-header
    pattern = r'<div class="accordion-header" onclick="toggleHistory\(\)">\s*<div class="accordion-title-group">\s*<i class="fas fa-history"></i>\s*<h2>Approval History</h2>\s*</div>\s*<i class="fas fa-chevron-down accordion-icon"></i>\s*</div>'
    content = re.sub(pattern, html_to_insert, content, flags=re.DOTALL)
    
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)

print("Restored Rows and Total Approved next to History header!")
