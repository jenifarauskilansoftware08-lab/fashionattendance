import glob
import re

files = glob.glob('*Approval*.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    old_content = content

    nav_hist_pattern = r'(<div id="pag_history_nav"[\s\S]*?</button>\s*</div>\s*</div>)'
    match = re.search(nav_hist_pattern, content)
    
    if match:
        nav_html = match.group(1)
        content = content.replace(nav_html, '')
        
        # Now find the end of history-accordion accurately.
        # historyAccordion opens at <div class="history-accordion" id="historyAccordion">
        # Let's find <div class="accordion-content"> inside it, then the first </div> that closes history-accordion.
        # We can just look for `<!-- Multi-Level Approval Modal -->` or `<!-- Approval Modal -->`, and find the LAST `</div>` before it!
        modal_idx = content.find('<!-- Multi-Level Approval Modal -->')
        if modal_idx == -1:
             modal_idx = content.find('<asp:UpdatePanel ID="upModal"')
             
        if modal_idx != -1:
            # Get the string before modal
            before_modal = content[:modal_idx]
            # Find the last '</div>' in before_modal. That is container-fluid.
            last_div_idx = before_modal.rfind('</div>')
            if last_div_idx != -1:
                # Place it right before container-fluid closes
                content = content[:last_div_idx] + '    ' + nav_html + '\n        ' + content[last_div_idx:]
                
    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Fixed container placement for {f}')

print('Done fixing container bounds!')
