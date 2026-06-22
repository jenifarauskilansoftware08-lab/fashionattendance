import glob
import re

files = glob.glob('*Approval*.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    old_content = content

    pattern = r'(<div class="stat-value" style="font-size: 1rem; margin: 0; color: #0f172a; font-weight: 800;" id="lblHistoryTotalCount">0</div>\s*</div>\s*)(</div>\s*</div>\s*<div class="history-accordion( open)?" id="historyAccordion">)'
    
    match = re.search(pattern, content)
    if match:
        replacement = match.group(1) + '                        </div>\n                ' + match.group(2)
        content = content.replace(match.group(0), replacement)
    
    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Fixed stat-card div in {f}')

print('Done fixing missing div for remaining files!')
