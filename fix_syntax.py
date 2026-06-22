import re

for file_path in ['CompOffApproval.aspx', 'HalfDayApproval.aspx']:
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Fix the errant backslashes caused by my previous script
    content = content.replace(r"\'", "'")
    
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)

print("Fixed syntax errors!")
