import re
import os

files = ['AdvanceApproval.aspx', 'TimeChangeApproval.aspx']

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    
    # We want to replace the div holding the arrow and the title to use flex layout
    # specifically the first <div> inside <div class="approval-header">
    
    # Let's find the approval-header
    # Old structure:
    #             <div class="approval-header">
    #                 <div>
    #                     <a href="RequestsNotification.aspx" ...><i class="fas fa-arrow-left"></i></a>
    #                     <h1 class="approval-title">...</h1>
    #                     <div class="approval-subtitle">...</div>
    #                 </div>
    
    pattern = r'(<div class="approval-header">\s*)<div>(\s*<a href="RequestsNotification.aspx"[^>]*><i class="fas fa-arrow-left"></i></a>\s*)<h1 class="approval-title">(.*?)</h1>(\s*<div class="approval-subtitle">.*?</div>\s*)</div>'
    
    def replacer(match):
        prefix = match.group(1)
        a_tag = match.group(2)
        h1_inner = match.group(3)
        subtitle = match.group(4)
        
        # We wrap the h1 and subtitle in their own div, and put the a_tag and the new div in a flex container
        return f'{prefix}<div style="display: flex; align-items: flex-start; gap: 15px;">{a_tag}<div style="display: flex; flex-direction: column; justify-content: center;"><h1 class="approval-title" style="margin-bottom: 5px;">{h1_inner}</h1>{subtitle}</div></div>'
        
    new_content = re.sub(pattern, replacer, content, flags=re.DOTALL)
    
    with open(f, 'w', encoding='utf-8') as file:
        file.write(new_content)

print("Fixed layout for Advance and TimeChange.")
