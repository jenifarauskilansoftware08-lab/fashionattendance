import re

with open('LateApproval.aspx', 'r', encoding='utf-8') as f:
    content = f.read()

# Replace Eval("Id") with Eval("RequestNo")
content = content.replace('Eval("Id")', 'Eval("RequestNo")')

with open('LateApproval.aspx', 'w', encoding='utf-8') as f:
    f.write(content)

print("Replaced Eval(Id) with Eval(RequestNo) in LateApproval.aspx")
