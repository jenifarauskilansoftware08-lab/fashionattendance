import glob
import re

files = glob.glob('*.aspx')
approval_files = [f for f in files if 'Approval' in f]

for f in approval_files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
        
    print(f'Fixing pagination position in {f}...')
    changed = False
    
    # Fix pag_approval_nav
    nav_app_pattern = r'<div id="pag_approval_nav"[\s\S]*?</div>\s*</div>'
    match_app = re.search(nav_app_pattern, content)
    
    if match_app and f != 'OTApproval.aspx':
        nav_block = match_app.group(0)
        
        # Remove it from current location
        content = content[:match_app.start()] + content[match_app.end():]
        
        # Find </table> after pag_approval_rows
        # Then find the first </div> after that </table>
        # And insert nav_block after that </div>
        rows_start = content.find('id="pag_approval_rows"')
        if rows_start != -1:
            table_end = content.find('</table>', rows_start)
            if table_end != -1:
                div_end = content.find('</div>', table_end) + 6
                content = content[:div_end] + '\n' + nav_block + content[div_end:]
                changed = True
                
    # Fix pag_history_nav
    nav_his_pattern = r'<div id="pag_history_nav"[\s\S]*?</div>\s*</div>'
    match_his = re.search(nav_his_pattern, content)
    
    if match_his and f != 'OTApproval.aspx':
        nav_block = match_his.group(0)
        
        # Remove it from current location
        content = content[:match_his.start()] + content[match_his.end():]
        
        rows_start = content.find('id="pag_history_rows"')
        if rows_start != -1:
            table_end = content.find('</table>', rows_start)
            if table_end != -1:
                div_end = content.find('</div>', table_end) + 6
                content = content[:div_end] + '\n' + nav_block + content[div_end:]
                changed = True
                
    if changed:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        
print('Done fixing!')
