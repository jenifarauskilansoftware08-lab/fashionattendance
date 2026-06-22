import os
import re

directory = r"d:\atten\AttendanceHRSoftware  main"

files_to_fix = [
    "AdvanceApproval.aspx",
    "CompOffApproval.aspx",
    "HalfDayApproval.aspx",
    "LateApproval.aspx",
    "LeaveApproval.aspx",
    "OnDutyApproval.aspx",
    "OTApproval.aspx",
    "PermissionApproval.aspx",
    "TimeChangeApproval.aspx"
]

for filename in files_to_fix:
    path = os.path.join(directory, filename)
    if not os.path.exists(path):
        continue
        
    with open(path, "r", encoding="utf-8") as f:
        content = f.read()
    
    # Check if the bad structure is present:
    # <div style="display: flex; align-items: center; gap: 24px;"> followed by <div id="pag_history_rows" ...
    # ending before <i class="fas fa-chevron-down
    
    match = re.search(r'(<div style="display:\s*flex;\s*align-items:\s*center;\s*gap:\s*24px;">\s*)(<div id="pag_history_rows".*?)(<i class="fas fa-chevron-down accordion-icon"></i>)', content, re.DOTALL)
    if match:
        full_group = match.group(0)
        start_div = match.group(1)
        extracted_content = match.group(2)
        chevron = match.group(3)
        
        # We need to wrap the extracted_content in:
        # <div style="display: flex; justify-content: flex-end; padding: 0 0 15px 0;">
        #   <div class="d-flex gap-3" style="align-items: stretch;">
        #     {extracted_content}
        #   </div>
        # </div>
        
        # Remove the extracted_content from the original location
        # Leave the chevron
        new_header_end = start_div + chevron
        
        content = content.replace(full_group, new_header_end)
        
        # Now insert the extracted content above `<div class="history-accordion"`
        # Or `<div class="history-accordion open"`
        new_extracted = f"""<div style="display: flex; justify-content: flex-end; padding: 0 0 15px 0;">
    <div class="d-flex gap-3" style="align-items: stretch;">
{extracted_content}    </div>
</div>"""
        
        # insert before <div class="history-accordion"
        content = re.sub(r'(<div class="history-accordion(?: open)?" id="historyAccordion")', r'' + new_extracted + r'\n            \1', content)
        
        with open(path, "w", encoding="utf-8") as f:
            f.write(content)
        print(f"Fixed {filename}")
    else:
        print(f"Pattern not found or already fixed in {filename}")

print("Done.")
