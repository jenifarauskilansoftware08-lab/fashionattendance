import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        # Remove the unclosed parenthesis that was added
        content = content.replace('(e.Id IsNot Nothing AndAlso e.Id.Equals(', 'e.Id IsNot Nothing AndAlso e.Id.Equals(')
        content = content.replace('(empObj.Id IsNot Nothing AndAlso empObj.Id.Equals(', 'empObj.Id IsNot Nothing AndAlso empObj.Id.Equals(')
        content = content.replace('(r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(', 'r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(')

        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
    except Exception as e:
        pass
