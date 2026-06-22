import os

for f in os.listdir('.'):
    if f.endswith('Approval.aspx'):
        with open(f, 'r', encoding='utf-8') as file:
            content = file.read()
            if 'ID="upHistory"' not in content:
                print("Missing in: " + f)
