
import os, glob

for file in glob.glob('*.aspx.vb'):
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    changed = False
    
    old_pattern = ' x.r.Status <> "Pending" Then'
    new_pattern = ' x.r.Status IsNot Nothing AndAlso x.r.Status <> "Pending" Then'
    
    if old_pattern in content:
        content = content.replace(old_pattern, new_pattern)
        changed = True

    if changed:
        with open(file, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f'Fixed {file}')

