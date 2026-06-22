import re

files = ['HalfDayApproval.aspx.vb', 'CompOffApproval.aspx.vb']

for file_path in files:
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # Clean up double IsNot Nothing
    content = content.replace('x.r.Status IsNot Nothing AndAlso x.r.Status IsNot Nothing AndAlso', 'x.r.Status IsNot Nothing AndAlso')
    
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
