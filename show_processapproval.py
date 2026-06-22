import glob
import re

for file in glob.glob('*Approval.aspx.vb'):
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()
    
    match = re.search(r'Private Sub ProcessApproval\(.*?End Sub', content, re.DOTALL)
    if match:
        print(f"--- {file} ---")
        print(match.group(0)[:500])
