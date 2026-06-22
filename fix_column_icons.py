import os
import re

files_to_check = [
    'empLateLedger.aspx',
    'empPermissionLedger.aspx',
    'empHalfDayLedger.aspx',
    'empCompOffLedger.aspx',
    'Content/OnDutyLedger.css'
]

for file_path in files_to_check:
    if not os.path.exists(file_path):
        continue
        
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
        
    # Find .col-filter-container and replace justify-content
    # It usually looks like:
    # .col-filter-container {
    #     display: flex;
    #     align-items: center;
    #     justify-content: space-between;
    #     gap: 6px;
    #     position: relative;
    #     width: 100%;
    # }
    
    # We will just do a regex replace on the block
    new_content = re.sub(
        r'(\.col-filter-container\s*\{[^}]*?)justify-content:\s*space-between;([^}]*?\})',
        r'\1justify-content: flex-start;\2',
        content,
        flags=re.DOTALL | re.IGNORECASE
    )
    
    # Also fix it if it's inline in some tags (just in case)
    new_content = new_content.replace('justify-content: space-between; gap: 8px;', 'justify-content: flex-start; gap: 8px;')
    
    if new_content != content:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"Fixed spacing in {file_path}")
    else:
        print(f"No changes needed in {file_path}")

