import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        # We will find String.Equals(..., StringComparison.OrdinalIgnoreCase)
        # If it is missing a closing paren, we will add it.
        # It's easier to just replace String.Equals(x, y, StringComparison.OrdinalIgnoreCase)
        # with (x IsNot Nothing AndAlso x.Equals(y, StringComparison.OrdinalIgnoreCase))
        # Because we know that was the ORIGINAL code structure x.Equals(y, ...) except we just want to add x IsNot Nothing AndAlso
        
        # Let's completely reverse my damage:
        content = content.replace('String.Equals(empObj.Id, userId, StringComparison.OrdinalIgnoreCase)', 'empObj.Id IsNot Nothing AndAlso empObj.Id.Equals(userId, StringComparison.OrdinalIgnoreCase)')
        content = content.replace('String.Equals(e.Id, req.EmployeeId, StringComparison.OrdinalIgnoreCase)', 'e.Id IsNot Nothing AndAlso e.Id.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase)')
        content = content.replace('String.Equals(r.EmployeeId, req.EmployeeId, StringComparison.OrdinalIgnoreCase)', 'r.EmployeeId IsNot Nothing AndAlso r.EmployeeId.Equals(req.EmployeeId, StringComparison.OrdinalIgnoreCase)')
        content = content.replace('String.Equals(e.Id, userId, StringComparison.OrdinalIgnoreCase)', 'e.Id IsNot Nothing AndAlso e.Id.Equals(userId, StringComparison.OrdinalIgnoreCase)')
        content = content.replace('String.Equals(e.Id, x.r.EmployeeId, StringComparison.OrdinalIgnoreCase)', 'e.Id IsNot Nothing AndAlso e.Id.Equals(x.r.EmployeeId, StringComparison.OrdinalIgnoreCase)')

        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
    except Exception as e:
        pass
