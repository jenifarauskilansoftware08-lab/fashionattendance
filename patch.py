import re

files = ['HalfDayApproval.aspx.vb', 'CompOffApproval.aspx.vb']

for file_path in files:
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # Fix allHalfDays/allCompOff
    content = re.sub(r'empAttendance\.EmpRequests\.Where\(Function\(r\) r\.RequestType = "(.*?)"\)', 
                     r'empAttendance.EmpRequests.Where(Function(r) r IsNot Nothing AndAlso r.RequestType = "\1")', content)

    # Fix Group Join Attendance.Employees
    content = re.sub(r'Group Join emp In Attendance\.Employees On', 
                     r'Group Join emp In Attendance.Employees.Where(Function(e) e IsNot Nothing) On', content)

    # Fix Attendance.Employees.FirstOrDefault
    content = re.sub(r'Attendance\.Employees\.FirstOrDefault\(Function\(e\) e\.Id(.*?)\)', 
                     r'Attendance.Employees.FirstOrDefault(Function(e) e IsNot Nothing AndAlso e.Id\1)', content)

    # Fix empAttendance.Employees.FirstOrDefault
    content = re.sub(r'empAttendance\.Employees\.FirstOrDefault\(Function\(e\) e\.Id(.*?)\)', 
                     r'empAttendance.Employees.FirstOrDefault(Function(e) e IsNot Nothing AndAlso e.Id\1)', content)

    # Fix search filters ToLower()
    content = re.sub(r'x\.EmployeeName\.ToLower\(\)\.Contains\(search\)', 
                     r'(x.EmployeeName IsNot Nothing AndAlso x.EmployeeName.ToLower().Contains(search))', content)
    content = re.sub(r'x\.EmployeeId\.ToLower\(\)\.Contains\(search\)', 
                     r'(x.EmployeeId IsNot Nothing AndAlso x.EmployeeId.ToLower().Contains(search))', content)
    content = re.sub(r'x\.RequestNo\.ToLower\(\)\.Contains\(search\)', 
                     r'(x.RequestNo IsNot Nothing AndAlso x.RequestNo.ToLower().Contains(search))', content)

    content = re.sub(r'x\.ProcessedBy\.ToLower\(\)\.Contains\(pSearch\)', 
                     r'(x.ProcessedBy IsNot Nothing AndAlso x.ProcessedBy.ToLower().Contains(pSearch))', content)

    # Fix r.Status.ToLower()
    content = re.sub(r'\(r\.Status\.ToLower\(\) = "leave" OrElse r\.Status\.ToLower\(\) = "halfday"\)', 
                     r'(r.Status IsNot Nothing AndAlso (r.Status.ToLower() = "leave" OrElse r.Status.ToLower() = "halfday"))', content)
    content = re.sub(r'\(r\.Status\.ToLower\(\) = "leave" OrElse r\.Status\.ToLower\(\) = "compoff"\)', 
                     r'(r.Status IsNot Nothing AndAlso (r.Status.ToLower() = "leave" OrElse r.Status.ToLower() = "compoff"))', content)

    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
