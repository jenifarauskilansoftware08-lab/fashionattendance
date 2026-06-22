import glob
import re

files = glob.glob('*Approval*.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    old_content = content

    # Find the accordion header block
    acc_pattern = r'<div class="history-accordion( open)?" id="historyAccordion">[\s\S]*?<div class="accordion-content">'
    
    match = re.search(acc_pattern, content)
    if match:
        open_class = ' open' if match.group(1) else ''
        clean_header = f"""<div class="history-accordion{open_class}" id="historyAccordion">
                <div class="accordion-header" onclick="toggleHistory()">
                    <div class="accordion-title-group">
                        <i class="fas fa-history"></i>
                        <h2>Approval History</h2>
                    </div>
                    
                    <div style="display: flex; align-items: center; gap: 24px;">
                        <div id="pag_history_rows" onclick="event.stopPropagation()" style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 8px 16px;">
                            <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                            <select onchange="changeRowsPerPage('history', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                                <option value="5">5</option>
                                <option value="10" selected>10</option>
                                <option value="25">25</option>
                                <option value="50">50</option>
                            </select>
                        </div>
                        <div class="stat-card" onclick="event.stopPropagation()" style="padding: 6px 12px; min-width: auto; margin: 0; box-shadow: none; border: 1px solid #e2e8f0; border-radius: 8px;">
                            <div class="stat-info" style="display: flex; flex-direction: row; align-items: center; gap: 8px; margin: 0;">
                                <span class="stat-label" style="font-size: 0.65rem; margin: 0; font-weight: 800; color: #94a3b8; text-transform: uppercase;">Total Approved</span>
                                <div class="stat-value" style="font-size: 1rem; margin: 0; color: #0f172a; font-weight: 800;" id="lblHistoryTotalCount">0</div>
                            </div>
                        </div>
                        <i class="fas fa-chevron-down accordion-icon"></i>
                    </div>
                </div>
                <div class="accordion-content">"""
                
        content = content[:match.start()] + clean_header + content[match.end():]
        
    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Cleaned header for {f}')

print('Done cleaning headers!')
