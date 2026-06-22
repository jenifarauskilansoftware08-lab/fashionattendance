import os
import glob
import re

files_to_check = glob.glob('Content/*.css') + glob.glob('*.aspx')

for file_path in files_to_check:
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
    except:
        continue
        
    # We want to replace justify-content: space-between with justify-content: flex-start
    # ONLY inside .col-filter-container blocks
    
    # Simple regex to find .col-filter-container block and replace
    new_content = re.sub(
        r'(\.col-filter-container\s*\{[^}]*?)justify-content:\s*space-between;([^}]*?\})',
        r'\1justify-content: flex-start; gap: 8px;\2',
        content,
        flags=re.DOTALL | re.IGNORECASE
    )
    
    # Also replace it if it's already on one line
    new_content = new_content.replace('justify-content: space-between; gap: 6px;', 'justify-content: flex-start; gap: 8px;')
    new_content = new_content.replace('justify-content:space-between; gap:12px;', 'justify-content:flex-start; gap:8px;')
    
    if new_content != content:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"Fixed spacing in {file_path}")

print("Done fixing column icons")
