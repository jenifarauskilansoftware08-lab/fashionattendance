import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        original = content

        content = content.replace('Function(e) e IsNot Nothing AndAlso e.SortDate', 'Function(e) e.SortDate')
        content = content.replace('Function(e) e IsNot Nothing AndAlso e.EmployeeName', 'Function(e) e.EmployeeName')
        content = content.replace('Function(e) e IsNot Nothing AndAlso e.Amount', 'Function(e) e.Amount')

        content = content.replace('Function(e) e IsNot Nothing AndAlso e.Name', 'Function(e) e.Name')
        
        # We also need to fix GlobalModels.vb(281)
        content = content.replace('Function(r) r IsNot Nothing AndAlso r.DateObj', 'Function(r) r.DateObj')

        if original != content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f'Fixed OrderBy/Select in {file_path}')
    except Exception as e:
        pass
