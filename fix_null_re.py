import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        # Fix any Function(r) inside AttendanceData queries that doesn't check  IsNot Nothing
        # Matches Function(r)  followed by anything that isn't  IsNot Nothing
        content = re.sub(r'Function\s*\(\s*r\s*\)\s*(?!r\s+IsNot\s+Nothing)', r'Function(r) r IsNot Nothing AndAlso ', content)

        # Same for Function(e) just in case (Employees list)
        content = re.sub(r'Function\s*\(\s*e\s*\)\s*(?!e\s+IsNot\s+Nothing)', r'Function(e) e IsNot Nothing AndAlso ', content)

        # Fix any double  IsNot Nothing AndAlso r IsNot Nothing AndAlso if created
        content = re.sub(r'(r IsNot Nothing AndAlso\s*)+', r'r IsNot Nothing AndAlso ', content)
        content = re.sub(r'(e IsNot Nothing AndAlso\s*)+', r'e IsNot Nothing AndAlso ', content)

        # Let's fix the user's manual weird string:
        content = content.replace('(r.EmployeeId IsNot Nothing AndAlso r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals', '(r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals')
        content = content.replace('(e.Id IsNot Nothing AndAlso e.Id IsNot Nothing AndAlso e.Id.Equals', '(e.Id IsNot Nothing AndAlso e.Id.Equals')

        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
    except Exception as e:
        pass
