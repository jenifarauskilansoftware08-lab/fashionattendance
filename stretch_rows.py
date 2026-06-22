import glob
import re

files = glob.glob('*Approval*.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    old_content = content

    # Find the d-flex align-items-center gap-3 that wraps the Rows dropdown
    # We can just look for the div that contains pag_approval_rows or the first <div style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0
    
    # Let's replace the wrapper class
    pattern = r'<div class="d-flex align-items-center gap-3">\s*(<div (id="pag_approval_rows" )?style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 8px 16px; height: 100%;">)'
    
    def replacer(match):
        # Change the wrapper and remove height: 100%
        inner = match.group(1).replace(' height: 100%;', '')
        return f'<div class="d-flex gap-3" style="align-items: stretch;">\n                    {inner}'
        
    content = re.sub(pattern, replacer, content)

    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Stretched Rows for {f}')

print('Done stretching!')
