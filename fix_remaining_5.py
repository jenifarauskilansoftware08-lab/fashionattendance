import glob
import re

files = ['PermissionApproval.aspx', 'LeaveApproval.aspx', 'HalfDayApproval.aspx', 'TimeChangeApproval.aspx', 'MissedApproval.aspx']

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    old_content = content

    # 1. Back arrow alignment fix for these 5 files
    pattern = r'(<a href="Dashboard\.aspx"[^>]*><i class="fas fa-arrow-left"></i></a>\s*<h1[^>]*>.*?</h1>)'
    def replacer(match):
        return '<div style="display: flex; align-items: center; gap: 12px;">\n                        ' + match.group(1) + '\n                    </div>'
    content = re.sub(pattern, replacer, content)
    
    # Handle MissedApproval separately since it has javascript:history.back()
    pattern_missed = r'(<a href="javascript:history\.back\(\)"[^>]*>[\s\S]*?<i class="fas fa-arrow-left"></i>\s*</a>\s*<h1[^>]*>.*?</h1>)'
    def replacer_missed(match):
        return '<div style="display: flex; align-items: center; gap: 12px;">\n                        ' + match.group(1) + '\n                    </div>'
    content = re.sub(pattern_missed, replacer_missed, content)

    # 2. Extract pag_history_rows and place it right after <div class="accordion-content">
    # The old pag_history_rows looks like:
    # <div id="pag_history_rows" ...> ... </select>\n    </div>\n</div>
    old_rows_pattern = r'<div id="pag_history_rows"[\s\S]*?</select>\s*</div>\s*</div>'
    match = re.search(old_rows_pattern, content)
    if match:
        content = content.replace(match.group(0), '')
        
        # We also need to add Total Approved stat card because these files didn't get it
        new_block = """
                    <div style="display: flex; justify-content: flex-end; align-items: center; gap: 16px; margin-bottom: 15px; padding-right: 5px;">
                        <div id="pag_history_rows" style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 8px 16px;">
                            <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                            <select onchange="changeRowsPerPage('history', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                                <option value="5">5</option>
                                <option value="10" selected>10</option>
                                <option value="25">25</option>
                                <option value="50">50</option>
                            </select>
                        </div>
                        <div class="stat-card" style="padding: 6px 12px; min-width: auto; margin: 0; box-shadow: none; border: 1px solid #e2e8f0; border-radius: 8px;">
                            <div class="stat-info" style="display: flex; flex-direction: row; align-items: center; gap: 8px; margin: 0;">
                                <span class="stat-label" style="font-size: 0.65rem; margin: 0; font-weight: 800; color: #94a3b8; text-transform: uppercase;">Total Approved</span>
                                <div class="stat-value" style="font-size: 1rem; margin: 0; color: #0f172a; font-weight: 800;" id="lblHistoryTotalCount">0</div>
                            </div>
                        </div>
                    </div>"""
                    
        acc_content_idx = content.find('<div class="accordion-content">')
        if acc_content_idx != -1:
            content = content[:acc_content_idx + len('<div class="accordion-content">')] + new_block + content[acc_content_idx + len('<div class="accordion-content">'):]

    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Updated {f}')

print('Done fixing the 5 remaining files!')
