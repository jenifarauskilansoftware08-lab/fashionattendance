import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        original = content

        content = content.replace('Function(r) r IsNot Nothing AndAlso r.AttendanceDate', 'Function(r) r.AttendanceDate')
        content = content.replace('Function(r) r IsNot Nothing AndAlso r.EmployeeId', 'Function(r) r.EmployeeId')
        content = content.replace('Function(e) e IsNot Nothing AndAlso e.OfficialId', 'Function(e) e.OfficialId')
        content = content.replace('Function(e) e IsNot Nothing AndAlso e.Id', 'Function(e) e.Id')
        content = content.replace('Function(r) r IsNot Nothing AndAlso r.RequestNo', 'Function(r) r.RequestNo')
        
        # Dashboard.aspx.vb(335,33): error BC30311: Value of type 'List(Of Boolean)' cannot be converted to 'List(Of String)'.
        content = content.replace('Function(r) r IsNot Nothing AndAlso r.LeaveFromDate', 'Function(r) r.LeaveFromDate')
        content = content.replace('Function(r) r IsNot Nothing AndAlso r.Branch', 'Function(r) r.Branch')
        
        if original != content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f'Fixed OrderBy/Select in {file_path}')
    except Exception as e:
        pass
