import os
import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        # Add the missing parenthesis that was eaten during the regex replacement.
        # Wait, the best way to fix this is to find String.Equals(..., StringComparison.OrdinalIgnoreCase) 
        # and see if it's missing the closing ) for the surrounding function
        
        # Let's restore from a backup if I made one? I didn't.
        # Let's just fix the specific errors manually using a script.
        
        # The line is: Dim emp = emps.FirstOrDefault(Function(empObj) empObj IsNot Nothing AndAlso String.Equals(empObj.Id, userId, StringComparison.OrdinalIgnoreCase)
        # Needs to be Dim emp = emps.FirstOrDefault(Function(empObj) empObj IsNot Nothing AndAlso String.Equals(empObj.Id, userId, StringComparison.OrdinalIgnoreCase))

        content = content.replace('String.Equals(empObj.Id, userId, StringComparison.OrdinalIgnoreCase)', 'String.Equals(empObj.Id, userId, StringComparison.OrdinalIgnoreCase))')
        content = content.replace('String.Equals(e.Id, req.EmployeeId, StringComparison.OrdinalIgnoreCase)', 'String.Equals(e.Id, req.EmployeeId, StringComparison.OrdinalIgnoreCase))')
        content = content.replace('String.Equals(r.EmployeeId, req.EmployeeId, StringComparison.OrdinalIgnoreCase)', 'String.Equals(r.EmployeeId, req.EmployeeId, StringComparison.OrdinalIgnoreCase))')
        content = content.replace('String.Equals(e.Id, userId, StringComparison.OrdinalIgnoreCase)', 'String.Equals(e.Id, userId, StringComparison.OrdinalIgnoreCase))')
        content = content.replace('String.Equals(e.Id, x.r.EmployeeId, StringComparison.OrdinalIgnoreCase)', 'String.Equals(e.Id, x.r.EmployeeId, StringComparison.OrdinalIgnoreCase))')

        # However, some of them might have been in an IF statement like If r.EmployeeId.Equals(...) Then
        # If I added ) there, it would be If String.Equals(...) Then, so it does NOT need an extra ).
        # Oh boy.
        
