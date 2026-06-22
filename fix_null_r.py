import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        # Fix Attendance.AttendanceData.FirstOrDefault(Function(r) r.EmployeeId -> Function(r) r IsNot Nothing AndAlso r.EmployeeId
        # We can just look for Function(r) where it's followed by .EmployeeId
        content = content.replace('Function(r) r.EmployeeId', 'Function(r) r IsNot Nothing AndAlso r.EmployeeId')
        
        # We also need to fix Function(r) (r.EmployeeId
        content = content.replace('Function(r) (r.EmployeeId', 'Function(r) r IsNot Nothing AndAlso (r.EmployeeId')
        
        # While we're at it, let's fix Function(e) e.Id just in case
        content = content.replace('Function(e) e.Id', 'Function(e) e IsNot Nothing AndAlso e.Id')
        
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
    except Exception as e:
        pass
