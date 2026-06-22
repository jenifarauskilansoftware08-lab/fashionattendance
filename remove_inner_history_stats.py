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
        
    # Find the block inside accordion-content that has the inner rows select and total approved badge.
    # It looks like:
    # <div style="display: flex; justify-content: flex-end; align-items: center; gap: 16px; margin-bottom: 15px; padding-right: 5px;">
    # ...
    # </div>
    # But it might be somewhat fragile.
    
    # We can match:
    # <div class="accordion-content">
    #     <div style="display: flex; justify-content: flex-end; align-items: center; gap: 16px; margin-bottom: 15px; padding-right: 5px;">
    #         ... (Rows: ... Total Approved ...) ...
    #     </div>
    #     <div class="card-table"
    
    # Let's use re.sub with DOTALL.
    pattern = r'(<div class="accordion-content">)(\s*<div style="display: flex; justify-content: flex-end; align-items: center; gap: 16px; margin-bottom: 15px; padding-right: 5px;">.*?</div>\s*)(<div class="card-table")'
    
    # Wait, the inner div might not be closed properly if there were nested divs. 
    # Let's be safer.
    # Replace `<div style="display: flex; justify-content: flex-end; align-items: center; gap: 16px; margin-bottom: 15px; padding-right: 5px;">...`
    # up to just before `<div class="card-table"`
    
    # Let's check how many times the div opens and closes.
    # Actually, a simple regex will work if we make the inner match non-greedy.
    
    new_content = re.sub(pattern, r'\1\n                    \3', content, flags=re.DOTALL)
    
    with open(f, 'w', encoding='utf-8') as file:
        file.write(new_content)
        
print("Removed inner history stats.")
