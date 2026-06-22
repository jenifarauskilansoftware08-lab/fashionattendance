import glob
import re
import os

files = glob.glob('*Approval*.aspx')

# Mapping for dynamic header texts
module_names = {
    'AdvanceApproval.aspx': 'Advance Requests',
    'CompOffApproval.aspx': 'CompOff Requests',
    'HalfDayApproval.aspx': 'Half Day Requests',
    'LateApproval.aspx': 'Late Requests',
    'LeaveApproval.aspx': 'Leave Requests',
    'MissedApproval.aspx': 'Missed Log Requests',
    'OnDutyApproval.aspx': 'OnDuty Requests',
    'OTApproval.aspx': 'OT Requests',
    'PermissionApproval.aspx': 'Permission Requests',
    'TimeChangeApproval.aspx': 'Time Change Requests'
}

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    old_content = content
    
    filename = os.path.basename(f)

    # 1. Back Arrow
    # Check if there is already a back arrow right before the title
    if 'href="Dashboard.aspx"' not in content and 'href="javascript:history.back()"' not in content:
        title_idx = content.find('<h1 class="approval-title"')
        if title_idx != -1:
            back_arrow_html = '<a href="Dashboard.aspx" style="color: #64748b; text-decoration: none; margin-right: 15px; font-size: 1.4rem; transition: color 0.2s;" onmouseover="this.style.color=\'#0f172a\'" onmouseout="this.style.color=\'#64748b\'" title="Go Back"><i class="fas fa-arrow-left"></i></a>\n                    '
            content = content[:title_idx] + back_arrow_html + content[title_idx:]

    # 2. Dynamic Header Text
    # Look for <span class="stat-label">Total Permissions</span> and similar
    content = re.sub(r'<span class="stat-label">Total [a-zA-Z\s]+</span>', f'<span class="stat-label">Total {module_names.get(filename, "Requests")}</span>', content)
    # Also handle MissedApproval's <div style="...">Total Requests</div>
    if 'MissedApproval.aspx' in f:
        content = re.sub(r'<div style="font-size: 0.65rem; font-weight: 800; color: #3730a3; text-transform: uppercase;">Total [a-zA-Z\s]+</div>', f'<div style="font-size: 0.65rem; font-weight: 800; color: #3730a3; text-transform: uppercase;">Total Missed Log Requests</div>', content)

    # 3. History Total Approved Count
    # Find accordion-header and inject the stat card next to Rows
    # We look for <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>... </select>\n                    </div>
    rows_end_idx = content.find('</select>\n                        </div>', content.find('changeRowsPerPage(\'history\''))
    if rows_end_idx != -1 and 'id="lblHistoryTotalCount"' not in content:
        stat_card_html = """
                        <div class="stat-card" style="padding: 6px 12px; min-width: auto; margin: 0; box-shadow: none; border: 1px solid #e2e8f0; border-radius: 8px;">
                            <div class="stat-info" style="display: flex; flex-direction: row; align-items: center; gap: 8px; margin: 0;">
                                <span class="stat-label" style="font-size: 0.65rem; margin: 0; font-weight: 800; color: #94a3b8; text-transform: uppercase;">Total Approved</span>
                                <div class="stat-value" style="font-size: 1rem; margin: 0; color: #0f172a; font-weight: 800;" id="lblHistoryTotalCount">0</div>
                            </div>
                        </div>"""
        
        # Insert after the </div> that closes the rows dropdown
        insert_idx = rows_end_idx + len('</select>\n                        </div>')
        content = content[:insert_idx] + stat_card_html + content[insert_idx:]
        
    # Inject JS to update the history count
    render_page_idx = content.find('function renderPage(type) {')
    if render_page_idx != -1 and 'lblHistoryTotalCount' not in content[render_page_idx:render_page_idx+500]:
        js_inject = """
                if (type === 'history') {
                    const lblHisTotal = document.getElementById('lblHistoryTotalCount');
                    if (lblHisTotal) lblHisTotal.innerText = state.filteredRows.length;
                }"""
        # Find the end of const state = paginationState[type];
        state_def_idx = content.find('const state = paginationState[type];', render_page_idx)
        if state_def_idx != -1:
            content = content[:state_def_idx + 36] + js_inject + content[state_def_idx + 36:]

    # 4. Move Page Navigation BELOW table card
    # Instead of completely moving it, we just change its styling so it appears below the card visually.
    # Replace background: #fff; border-top: 1px solid #e2e8f0; border-radius: 0 0 12px 12px;
    # With background: transparent; border: none; padding: 12px 0; margin-top: 10px;
    content = content.replace('background: #fff; border-radius: 0 0 12px 12px;', 'background: transparent; border: none;')
    content = content.replace('border-top: 1px solid #e2e8f0;', '')
    content = content.replace('padding: 12px 24px;', 'padding: 12px 0; margin-top: 10px;')
    
    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Updated {f}')

print('Done applying all fixes!')
