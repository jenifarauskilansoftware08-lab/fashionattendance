import re

file_path = 'WorkReportLedger.aspx.vb'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Fix ShowStatsModal count
old_count = '''            Dim count = 0
            If TypeOf dataList Is IList Then count = DirectCast(dataList, IList).Count'''
new_count = '''            Dim count As Integer = 0
            If TypeOf dataList Is IEnumerable Then
                For Each itm In DirectCast(dataList, IEnumerable)
                    count += 1
                Next
            End If'''
content = content.replace(old_count, new_count)

# Fix btnTotalStaff_Click anonymous object
old_staff = '''        Dim staffList = allEmps.Select(Function(p) New With {
            .Name = p.Name,
            .Branch = p.Branch
        }).OrderBy(Function(p) p.Name).ToList()'''
new_staff = '''        Dim staffList = allEmps.Select(Function(p) New With {
            .EmpNo = p.Id,
            .Name = p.Name,
            .Designation = If(p.Designation, ""),
            .Dept = If(p.Dept, ""),
            .Branch = p.Branch
        }).OrderBy(Function(p) p.Name).ToList()'''
content = content.replace(old_staff, new_staff)

# Fix btnPresents_Click anonymous object
old_presents = '''                                                                              Return New With {
                                                                                  .Name = If(empDetails IsNot Nothing, empDetails.Name, p.EmployeeId),
                                                                                  .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                              }'''
new_presents = '''                                                                              Return New With {
                                                                                  .EmpNo = p.EmployeeId,
                                                                                  .Name = If(empDetails IsNot Nothing, empDetails.Name, p.EmployeeId),
                                                                                  .Designation = If(empDetails IsNot Nothing, empDetails.Designation, ""),
                                                                                  .Dept = If(empDetails IsNot Nothing, empDetails.Dept, ""),
                                                                                  .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                              }'''
content = content.replace(old_presents, new_presents)

# Fix btnWorkReports_Click anonymous object
old_reports = '''                                                                                                                Return New With {
                                                                                                                    .Name = If(empDetails IsNot Nothing, empDetails.Name, empId),
                                                                                                                    .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                                                                }'''
new_reports = '''                                                                                                                Return New With {
                                                                                                                    .EmpNo = empId,
                                                                                                                    .Name = If(empDetails IsNot Nothing, empDetails.Name, empId),
                                                                                                                    .Designation = If(empDetails IsNot Nothing, empDetails.Designation, ""),
                                                                                                                    .Dept = If(empDetails IsNot Nothing, empDetails.Dept, ""),
                                                                                                                    .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                                                                }'''
content = content.replace(old_reports, new_reports)

# Fix btnTotalReports_Click anonymous object
old_total = '''                                                                        Return New With {
                                                                            .Name = If(empDetails IsNot Nothing, empDetails.Name, x.EmployeeName),
                                                                            .Branch = $"Req: {x.RequestNo} | {x.EntryDate}"
                                                                        }'''
new_total = '''                                                                        Return New With {
                                                                            .EmpNo = x.EmployeeNo,
                                                                            .Name = If(empDetails IsNot Nothing, empDetails.Name, x.EmployeeName),
                                                                            .Designation = $"Req: {x.RequestNo}",
                                                                            .Dept = x.EntryDate,
                                                                            .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                        }'''
content = content.replace(old_total, new_total)

# Fix btnMissingReports_Click anonymous object
old_missing = '''                                                                                                          Return New With {
                                                                                                              .Name = If(empDetails IsNot Nothing, empDetails.Name, p.EmployeeId),
                                                                                                              .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                                                          }'''
new_missing = '''                                                                                                          Return New With {
                                                                                                              .EmpNo = p.EmployeeId,
                                                                                                              .Name = If(empDetails IsNot Nothing, empDetails.Name, p.EmployeeId),
                                                                                                              .Designation = If(empDetails IsNot Nothing, empDetails.Designation, ""),
                                                                                                              .Dept = If(empDetails IsNot Nothing, empDetails.Dept, ""),
                                                                                                              .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                                                          }'''
content = content.replace(old_missing, new_missing)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated VB models")
