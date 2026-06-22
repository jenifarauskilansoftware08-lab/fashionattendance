import glob
import re

files = glob.glob('*Approval*.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    old_content = content

    # Move pag_approval_nav outside the card-table completely
    # First, let's extract pag_approval_nav block
    nav_app_pattern = r'(<div id="pag_approval_nav"[\s\S]*?</div>\s*</div>)'
    match = re.search(nav_app_pattern, content)
    if match:
        nav_html = match.group(1)
        # Remove from current location
        content = content.replace(nav_html, '')
        
        # Find the end of card-table for upApprovals
        # <div class="card-table">
        #   <asp:UpdatePanel ID="upApprovals"
        #   ...
        #   </asp:UpdatePanel>
        # </div>
        # We can just look for `</asp:UpdatePanel>\n            </div>` after `id="upApprovals"`
        up_app_idx = content.find('ID="upApprovals"')
        if up_app_idx != -1:
            end_panel_idx = content.find('</asp:UpdatePanel>', up_app_idx)
            if end_panel_idx != -1:
                end_div_idx = content.find('</div>', end_panel_idx)
                if end_div_idx != -1:
                    # Place nav_html after this </div>
                    content = content[:end_div_idx + 6] + '\n            ' + nav_html + content[end_div_idx + 6:]

    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Moved pag_approval_nav for {f}')

print('Done moving pag_approval_nav!')
