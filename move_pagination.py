import os
import glob
import re

def extract_and_remove_block(content, block_id):
    start_str = f'<div id="{block_id}"'
    start_idx = content.find(start_str)
    if start_idx == -1:
        return content, None
        
    line_start_idx = content.rfind('\n', 0, start_idx)
    indent = content[line_start_idx+1:start_idx]
    
    idx = start_idx
    div_count = 0
    end_idx = -1
    
    pos = start_idx
    while pos < len(content):
        next_div = content.find('<div', pos)
        next_end = content.find('</div>', pos)
        
        if next_div != -1 and next_div < next_end:
            div_count += 1
            pos = next_div + 4
        elif next_end != -1:
            div_count -= 1
            pos = next_end + 6
            if div_count == 0:
                end_idx = pos
                break
        else:
            break
            
    if end_idx != -1:
        trailing = content[end_idx:end_idx+20]
        newline_pos = trailing.find('\n')
        if newline_pos != -1:
            end_idx += newline_pos
            
        block = content[line_start_idx:end_idx]
        new_content = content[:line_start_idx] + content[end_idx:]
        
        block = block.replace('border-top: 1px solid #e2e8f0;', 'border-bottom: 1px solid #e2e8f0;')
        block = block.replace('border-radius: 0 0 12px 12px;', 'border-radius: 12px 12px 0 0;')
        
        return new_content, block
    return content, None

files = glob.glob('*.aspx')
approval_files = [f for f in files if 'Approval' in f]

for f in approval_files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
        
    if 'id="pag_approval"' not in content and 'id="pag_history"' not in content:
        continue
        
    print(f'Modifying {f}...')
    content, app_block = extract_and_remove_block(content, 'pag_approval')
    content, hist_block = extract_and_remove_block(content, 'pag_history')
    
    if app_block:
        table_pattern1 = r'<table[^>]*id="tableApproval"'
        table_pattern2 = r'<div[^>]*id="tblApprovals"'
        
        match = re.search(table_pattern1, content) or re.search(table_pattern2, content)
        if match:
            # We want to place the block immediately before the table wrapper usually? No, right before the table/grid.
            insert_pos = content.rfind('\n', 0, match.start())
            # For OTApproval.aspx etc, we need to make sure the indent is right, but our app_block has original indent.
            content = content[:insert_pos] + app_block + content[insert_pos:]
            
    if hist_block:
        table_pattern1 = r'<table[^>]*id="tableHistory"'
        table_pattern2 = r'<div[^>]*id="tblHistory"'
        
        match = re.search(table_pattern1, content) or re.search(table_pattern2, content)
        if match:
            insert_pos = content.rfind('\n', 0, match.start())
            content = content[:insert_pos] + hist_block + content[insert_pos:]
            
    with open(f, 'w', encoding='utf-8') as file:
        file.write(content)
        
print('Done!')
