import glob
import re

files = ['PermissionApproval.aspx', 'LeaveApproval.aspx', 'HalfDayApproval.aspx', 'CompOffApproval.aspx']

new_header = """<div style="display: flex; justify-content: flex-end; margin-bottom: 15px;">
                <div class="d-flex gap-3" style="align-items: stretch;">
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
                </div>
            </div>
            """

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    
    if '<div id="pag_history_rows"' not in content:
        acc_idx = content.find('<div class="history-accordion open"')
        if acc_idx != -1:
            content = content[:acc_idx] + new_header + content[acc_idx:]
            with open(f, 'w', encoding='utf-8') as file:
                file.write(content)
            print(f'Restored stats for {f}')

print('Done restoring!')
