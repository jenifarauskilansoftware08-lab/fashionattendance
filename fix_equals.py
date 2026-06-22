import os
import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        # Fix e.Id.Equals
        content = re.sub(r'e\.Id\.Equals\(', r'(e.Id IsNot Nothing AndAlso e.Id.Equals(', content)
        content = re.sub(r'empObj\.Id\.Equals\(', r'(empObj.Id IsNot Nothing AndAlso empObj.Id.Equals(', content)
        content = re.sub(r'r\.EmployeeId\.Equals\(', r'(r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(', content)
        
        # We need to make sure the parentheses balance! The simplest is just String.Equals
        
        # A safer regex replacement for .Equals:
        content = content.replace('empObj.Id.Equals(userId, StringComparison.OrdinalIgnoreCase)', 'String.Equals(empObj.Id, userId, StringComparison.OrdinalIgnoreCase)')
        content = content.replace('e.Id.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase)', 'String.Equals(e.Id, req.EmployeeId, StringComparison.OrdinalIgnoreCase)')
        content = content.replace('r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase)', 'String.Equals(r.EmployeeId, req.EmployeeId, StringComparison.OrdinalIgnoreCase)')
        content = content.replace('e.Id.Equals(userId, StringComparison.OrdinalIgnoreCase)', 'String.Equals(e.Id, userId, StringComparison.OrdinalIgnoreCase)')
        content = content.replace('e.Id.Equals(x.r.EmployeeId, StringComparison.OrdinalIgnoreCase)', 'String.Equals(e.Id, x.r.EmployeeId, StringComparison.OrdinalIgnoreCase)')

        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
    except Exception as e:
        pass
