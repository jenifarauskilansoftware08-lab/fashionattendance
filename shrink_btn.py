import os
import re

files = [
    'LeaveApproval.aspx',
    'PermissionApproval.aspx',
    'HalfDayApproval.aspx',
    'CompOffApproval.aspx',
    'OnDutyApproval.aspx',
    'MissedApproval.aspx',
    'LateApproval.aspx',
    'AdvanceApproval.aspx',
    'OTApproval.aspx',
    'TimeChangeApproval.aspx'
]

for f in files:
    if not os.path.exists(f):
        continue
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
        
    # We want to replace inside `.btn-action { ... }` the padding and font-size
    # Specifically, look for the block starting with `.btn-action {` and ending with `}`
    # and adjust the padding and font-size.
    # It might also have `gap`. We can shrink that too.
    
    def replacer(match):
        block = match.group(0)
        block = re.sub(r'padding:\s*[^;]+;', 'padding: 4px 10px;', block)
        block = re.sub(r'font-size:\s*[^;]+;', 'font-size: 0.75rem;', block)
        block = re.sub(r'gap:\s*[^;]+;', 'gap: 4px;', block)
        return block

    content = re.sub(r'\.btn-action\s*\{[^}]+\}', replacer, content)
    
    with open(f, 'w', encoding='utf-8') as file:
        file.write(content)
        
print("Updated .btn-action styles in all approval modules.")
