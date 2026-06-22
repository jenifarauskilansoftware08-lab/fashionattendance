import os
import glob
import re

files = glob.glob('*.aspx')
approval_files = [f for f in files if 'Approval' in f]

for f in approval_files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
        
    print(f'Modifying {f}...')
    changed = False
    
    # Process Approval
    pag_app_pattern = r'<div id="pag_approval"[\s\S]*?<div style="display: flex; align-items: center; gap: 16px;">[\s\S]*?</div>\s*</div>'
    match_app = re.search(pag_app_pattern, content)
    if match_app:
        full_block = match_app.group(0)
        
        # Build the top rows block
        top_block = f'''<div id="pag_approval_rows" style="position: relative; z-index: 10; display: flex; justify-content: flex-end; align-items: center; padding: 12px 24px; border-bottom: 1px solid #e2e8f0; background: #fff; border-radius: 12px 12px 0 0;">
    <div style="display: flex; align-items: center;">
        <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
        <select onchange="changeRowsPerPage('approval', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
            <option value="5">5</option>
            <option value="10" selected>10</option>
            <option value="25">25</option>
            <option value="50">50</option>
        </select>
    </div>
</div>'''

        # Build the bottom page nav block
        bottom_block = f'''<div id="pag_approval_nav" style="position: relative; z-index: 10; display: flex; justify-content: flex-end; align-items: center; padding: 12px 24px; border-top: 1px solid #e2e8f0; background: #fff; border-radius: 0 0 12px 12px;">
    <div style="display: flex; align-items: center; gap: 16px;">
        <button onclick="changePage('approval', -1); return false;" id="btnPrev_approval" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #94a3b8; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-left"></i></button>
        <span id="lblPage_approval" style="font-size: 0.95rem; font-weight: 600; color: #0f172a;">1 of 1</span>
        <button onclick="changePage('approval', 1); return false;" id="btnNext_approval" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #0f172a; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-right"></i></button>
    </div>
</div>'''
        
        # Replace the current top block with JUST the rows
        content = content[:match_app.start()] + top_block + content[match_app.end():]
        changed = True
        
        # Now find where to insert the bottom block.
        # It should be after </table> or after <div class="inventory-table" id="tblApprovals">...</div>
        if f == 'OTApproval.aspx':
            # Find </asp:Repeater> then the following </div>
            rep_end = content.find('</asp:Repeater>', match_app.start())
            div_end = content.find('</div>', rep_end) + 6
            # Need to skip pnlEmptyApprovals if it's there
            pnl_empty = content.find('<asp:Panel ID="pnlEmptyApprovals"', rep_end)
            if pnl_empty != -1 and pnl_empty < div_end + 200:
                pnl_end = content.find('</asp:Panel>', pnl_empty) + 12
                div_end = content.find('</div>', pnl_end) + 6
            content = content[:div_end] + '\n' + bottom_block + content[div_end:]
        else:
            table_end = content.find('</table>', match_app.start())
            if table_end != -1:
                content = content[:table_end+8] + '\n' + bottom_block + content[table_end+8:]
                
    # Process History
    pag_his_pattern = r'<div id="pag_history"[\s\S]*?<div style="display: flex; align-items: center; gap: 16px;">[\s\S]*?</div>\s*</div>'
    match_his = re.search(pag_his_pattern, content)
    if match_his:
        full_block = match_his.group(0)
        
        top_block_his = f'''<div id="pag_history_rows" style="position: relative; z-index: 10; display: flex; justify-content: flex-end; align-items: center; padding: 12px 24px; border-bottom: 1px solid #e2e8f0; background: #fff; border-radius: 12px 12px 0 0;">
    <div style="display: flex; align-items: center;">
        <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
        <select onchange="changeRowsPerPage('history', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
            <option value="5">5</option>
            <option value="10" selected>10</option>
            <option value="25">25</option>
            <option value="50">50</option>
        </select>
    </div>
</div>'''

        bottom_block_his = f'''<div id="pag_history_nav" style="position: relative; z-index: 10; display: flex; justify-content: flex-end; align-items: center; padding: 12px 24px; border-top: 1px solid #e2e8f0; background: #fff; border-radius: 0 0 12px 12px;">
    <div style="display: flex; align-items: center; gap: 16px;">
        <button onclick="changePage('history', -1); return false;" id="btnPrev_history" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #94a3b8; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-left"></i></button>
        <span id="lblPage_history" style="font-size: 0.95rem; font-weight: 600; color: #0f172a;">1 of 1</span>
        <button onclick="changePage('history', 1); return false;" id="btnNext_history" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #0f172a; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-right"></i></button>
    </div>
</div>'''
        
        content = content[:match_his.start()] + top_block_his + content[match_his.end():]
        changed = True
        
        if f == 'OTApproval.aspx':
            rep_end = content.find('</asp:Repeater>', match_his.start())
            div_end = content.find('</div>', rep_end) + 6
            content = content[:div_end] + '\n' + bottom_block_his + content[div_end:]
        else:
            table_end = content.find('</table>', match_his.start())
            if table_end != -1:
                content = content[:table_end+8] + '\n' + bottom_block_his + content[table_end+8:]
                
    if changed:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        
print('Done!')
