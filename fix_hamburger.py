import re

file_path = 'HalfDayApproval.aspx'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Fix toggleFilter(this, event)
content = re.sub(
    r'<i class="fas fa-bars filter-trigger" onclick="toggleFilter\(this, event\)"></i>\s*<div class="filter-dropdown">\s*<input type="text" class="filter-input" data-col="([0-5])"',
    r'<i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, \'filterApp\1\')"></i>\n                                                  <div id="filterApp\1" class="filter-dropdown" onclick="event.stopPropagation()">\n                                                      <input type="text" class="filter-input" data-col="\1"',
    content
)

# Remove the pagination/total card block
content = re.sub(
    r'<div style="display: flex; justify-content: flex-end; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px 12px 0 0; border-bottom: none; padding: 10px 16px;">.*?<div style="font-size: 1\.1rem; font-weight: 800; color: #312e81;" id="lblHistoryTotalCount">0</div>\s*</div>\s*</div>\s*</div>',
    '',
    content, flags=re.DOTALL
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

file_path2 = 'CompOffApproval.aspx'
with open(file_path2, 'r', encoding='utf-8') as f:
    content2 = f.read()

# Remove the pagination/total card block
content2 = re.sub(
    r'<div style="display: flex; justify-content: flex-end; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px 12px 0 0; border-bottom: none; padding: 10px 16px;">.*?<div style="font-size: 1\.1rem; font-weight: 800; color: #312e81;" id="lblHistoryTotalCount">0</div>\s*</div>\s*</div>\s*</div>',
    '',
    content2, flags=re.DOTALL
)

# Also remove the duplicate pag_history_rows in HeaderTemplate if it exists
content2 = re.sub(
    r'<div id="pag_history_rows" style="position: relative; z-index: 10; display: flex; justify-content: flex-start; align-items: center; padding: 12px 0; margin-top: 10px; border-bottom: 1px solid #e2e8f0; background: #fff; border-radius: 12px 12px 0 0;">.*?</select>\s*</div>\s*</div>',
    '',
    content2, flags=re.DOTALL
)

with open(file_path2, 'w', encoding='utf-8') as f:
    f.write(content2)

print("Fixes applied successfully.")
