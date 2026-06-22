import glob
import re

files = glob.glob('*Approval*.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
        
    old_content = content
    
    # 1. Check if the file has pag_approval_rows
    has_app_rows = 'id="pag_approval_rows"' in content
    has_his_rows = 'id="pag_history_rows"' in content
    
    if has_app_rows:
        # Move it to be before stat-card
        # Find <div class="stat-card">
        stat_card_idx = content.find('<div class="stat-card">')
        if stat_card_idx != -1:
            # We need to wrap it in a d-flex container if it's not already
            rows_html = """<div class="d-flex align-items-center gap-3">
                    <div style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 8px 16px; height: 100%;">
                        <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                        <select onchange="changeRowsPerPage('approval', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                            <option value="5">5</option>
                            <option value="10" selected>10</option>
                            <option value="25">25</option>
                            <option value="50">50</option>
                        </select>
                    </div>
                    <div class="stat-card">"""
            
            # Replace stat-card with the new wrapper
            content = content[:stat_card_idx] + rows_html + content[stat_card_idx + len('<div class="stat-card">'):]
            
            # Since we added a d-flex wrapper, we need to close it after the stat-card
            # The stat-card ends with </div></div></div>
            # So let's find the closing of stat-card and add one more </div>
            stat_card_end = content.find('</div>\n                    </div>\n                </div>', stat_card_idx)
            if stat_card_end != -1:
                content = content[:stat_card_end + 58] + '\n                </div>' + content[stat_card_end + 58:]
            else:
                # Fallback, just look for the first <div class="card-table"> or <div class="table-responsive"> and add </div> before it
                card_table_idx = content.find('<div class="card-table">', stat_card_idx)
                if card_table_idx != -1:
                    content = content[:card_table_idx] + '</div>\n            ' + content[card_table_idx:]
            
            # Remove the old pag_approval_rows block
            old_rows_pattern = r'<div id="pag_approval_rows"[\s\S]*?</div>\s*</div>'
            content = re.sub(old_rows_pattern, '', content)

    if has_his_rows:
        # Move it to be before customize-cols-container in accordion-header
        cust_cols_idx = content.find('<div class="customize-cols-container">')
        if cust_cols_idx != -1:
            his_rows_html = """<div style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 8px 16px;">
                            <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                            <select onchange="changeRowsPerPage('history', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                                <option value="5">5</option>
                                <option value="10" selected>10</option>
                                <option value="25">25</option>
                                <option value="50">50</option>
                            </select>
                        </div>
                        <div class="customize-cols-container">"""
            
            content = content[:cust_cols_idx] + his_rows_html + content[cust_cols_idx + len('<div class="customize-cols-container">'):]
            
            # Remove the old pag_history_rows block
            old_his_rows_pattern = r'<div id="pag_history_rows"[\s\S]*?</div>\s*</div>'
            content = re.sub(old_his_rows_pattern, '', content)

    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Updated {f}')

print('Done!')
