import os

for f in os.listdir('.'):
    if f.endswith('Approval.aspx.vb'):
        with open(f, 'r', encoding='utf-8') as file:
            content = file.read()
            if 'BindGrid()' in content and 'upHistory.Update()' not in content:
                print("Missing in: " + f)
