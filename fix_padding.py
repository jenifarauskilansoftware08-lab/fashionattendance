import os
import re

files = [f for f in os.listdir('.') if f.endswith('Approval.aspx')]

for file in files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # Remove the 250px padding from .table-responsive
    content = re.sub(r'padding-bottom:\s*250px;\s*margin-bottom:\s*-250px;', '', content)
    
    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)

print("Fixed padding.")
