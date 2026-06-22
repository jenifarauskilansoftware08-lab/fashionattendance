import re

file_path = 'WorkReportLedger.aspx.vb'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

helper = '''
    Private Function GetFilteredEmployees() As List(Of Employee)
        Dim allEmps = EmployeeHelper.Load(True)
        Dim branch = ddlFilterBranch.SelectedValue
        Dim designation = ddlFilterDesignation.SelectedValue
        Dim dept = ddlFilterDepartment.SelectedValue
        Dim empName = txtFilterEmployeeName.Text.Trim()

        If Not String.IsNullOrEmpty(branch) Then allEmps = allEmps.Where(Function(emp) emp.Branch IsNot Nothing AndAlso (emp.Branch.IndexOf(branch, StringComparison.OrdinalIgnoreCase) >= 0 OrElse branch.IndexOf(emp.Branch, StringComparison.OrdinalIgnoreCase) >= 0)).ToList()
        If Not String.IsNullOrEmpty(designation) Then allEmps = allEmps.Where(Function(emp) emp.Designation IsNot Nothing AndAlso emp.Designation.Equals(designation, StringComparison.OrdinalIgnoreCase)).ToList()
        If Not String.IsNullOrEmpty(dept) Then allEmps = allEmps.Where(Function(emp) emp.Dept IsNot Nothing AndAlso emp.Dept.Equals(dept, StringComparison.OrdinalIgnoreCase)).ToList()
        If Not String.IsNullOrEmpty(empName) Then allEmps = allEmps.Where(Function(em) em.Name IsNot Nothing AndAlso em.Name.IndexOf(empName, StringComparison.OrdinalIgnoreCase) >= 0).ToList()
        Return allEmps
    End Function
'''

# 1. Total Staff
btnTotalStaff_pattern = r'Protected Sub btnTotalStaff_Click.*?ShowStatsModal\(staffList\)\s*End Sub'
btnTotalStaff_new = '''Protected Sub btnTotalStaff_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim allEmps = GetFilteredEmployees()
        Dim staffList = allEmps.Select(Function(p) New With {
            .Name = p.Name,
            .Branch = p.Branch
        }).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal("Total Staff", "fas fa-users", "#475569", "Staff List:", "No staff found.")
        ShowStatsModal(staffList)
    End Sub'''

content = re.sub(btnTotalStaff_pattern, btnTotalStaff_new, content, flags=re.DOTALL)

# 2. Presents
btnPresents_pattern = r'Protected Sub btnPresents_Click.*?ShowStatsModal\(presentEmps\)\s*End Sub'
btnPresents_new = '''Protected Sub btnPresents_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim targetDate = GetTargetDateForStats()
        Dim allEmps = GetFilteredEmployees()
        Dim validEmpIds = allEmps.Select(Function(emp) emp.Id).ToHashSet()

        Dim presentEmps = LoadAttendanceData().Where(Function(r)
                                                         Dim rDate = r.AttendanceDate.ToLocalTime().Date
                                                         Dim s = If(r.Status, "").Trim().ToLower()
                                                         Return rDate = targetDate AndAlso validEmpIds.Contains(r.EmployeeId) AndAlso (s = "present" OrElse s = "onduty" OrElse s = "halfday")
                                                     End Function).Select(Function(p)
                                                                              Dim empDetails = allEmps.FirstOrDefault(Function(emp) emp.Id = p.EmployeeId)
                                                                              Return New With {
                                                                                  .Name = If(empDetails IsNot Nothing, empDetails.Name, p.EmployeeId),
                                                                                  .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                              }
                                                                          End Function).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal($"Presents on {targetDate:dd MMM yyyy}", "fas fa-user-check", "#166534", "Staff marked as present:", "No presents found for this date.")
        ShowStatsModal(presentEmps)
    End Sub'''

content = re.sub(btnPresents_pattern, btnPresents_new, content, flags=re.DOTALL)

# 3. Work Reports
btnWorkReports_pattern = r'Protected Sub btnWorkReports_Click.*?ShowStatsModal\(reportEmps\)\s*End Sub'
btnWorkReports_new = '''Protected Sub btnWorkReports_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim targetDate = GetTargetDateForStats()
        Dim allEmps = GetFilteredEmployees()
        Dim validEmpIds = allEmps.Select(Function(emp) emp.Id).ToHashSet()

        Dim reportEmps = WorkEntries.Where(Function(x)
                                               Dim eDate = ParseDateRobust(x.EntryDate)
                                               Return eDate <> DateTime.MinValue AndAlso eDate.Date = targetDate AndAlso validEmpIds.Contains(x.EmployeeNo)
                                           End Function).Select(Function(x) x.EmployeeNo).Distinct().Select(Function(empId)
                                                                                                                Dim empDetails = allEmps.FirstOrDefault(Function(emp) emp.Id = empId)
                                                                                                                Return New With {
                                                                                                                    .Name = If(empDetails IsNot Nothing, empDetails.Name, empId),
                                                                                                                    .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                                                                }
                                                                                                            End Function).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal($"Work Reports on {targetDate:dd MMM yyyy}", "fas fa-file-alt", "#0369a1", "Staff who submitted reports:", "No reports submitted for this date.")
        ShowStatsModal(reportEmps)
    End Sub'''

content = re.sub(btnWorkReports_pattern, btnWorkReports_new, content, flags=re.DOTALL)

# 4. Total Reports
btnTotalReports_pattern = r'Protected Sub btnTotalReports_Click.*?ShowStatsModal\(allReportsList\)\s*End Sub'
btnTotalReports_new = '''Protected Sub btnTotalReports_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim targetDate = GetTargetDateForStats()
        Dim allEmps = GetFilteredEmployees()
        Dim validEmpIds = allEmps.Select(Function(emp) emp.Id).ToHashSet()

        Dim allReportsList = WorkEntries.Where(Function(x)
                                                   Dim eDate = ParseDateRobust(x.EntryDate)
                                                   Return eDate <> DateTime.MinValue AndAlso eDate.Date = targetDate AndAlso validEmpIds.Contains(x.EmployeeNo)
                                               End Function).Select(Function(x)
                                                                        Dim empDetails = allEmps.FirstOrDefault(Function(emp) emp.Id = x.EmployeeNo)
                                                                        Return New With {
                                                                            .Name = If(empDetails IsNot Nothing, empDetails.Name, x.EmployeeName),
                                                                            .Branch = $"Req: {x.RequestNo}"
                                                                        }
                                                                    End Function).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal($"Total Reports on {targetDate:dd MMM yyyy}", "fas fa-copy", "#3730a3", "All reports submitted:", "No reports submitted for this date.")
        ShowStatsModal(allReportsList)
    End Sub'''

content = re.sub(btnTotalReports_pattern, btnTotalReports_new, content, flags=re.DOTALL)

# 5. Missing Reports
btnMissingReports_pattern = r'Protected Sub btnMissingReports_Click.*?ShowStatsModal\(missingList\)\s*End Sub'
btnMissingReports_new = '''Protected Sub btnMissingReports_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim targetDate = GetTargetDateForStats()
        Dim allEmps = GetFilteredEmployees()
        Dim validEmpIds = allEmps.Select(Function(emp) emp.Id).ToHashSet()

        Dim presentEmps = LoadAttendanceData().Where(Function(r)
                                                         Dim rDate = r.AttendanceDate.ToLocalTime().Date
                                                         Dim s = If(r.Status, "").Trim().ToLower()
                                                         Return rDate = targetDate AndAlso validEmpIds.Contains(r.EmployeeId) AndAlso (s = "present" OrElse s = "onduty" OrElse s = "halfday")
                                                     End Function).ToList()

        Dim reportEmps = WorkEntries.Where(Function(x)
                                               Dim eDate = ParseDateRobust(x.EntryDate)
                                               Return eDate <> DateTime.MinValue AndAlso eDate.Date = targetDate AndAlso validEmpIds.Contains(x.EmployeeNo)
                                           End Function).Select(Function(x) x.EmployeeNo).Distinct().ToHashSet()

        Dim missingList = presentEmps.Where(Function(p) Not reportEmps.Contains(p.EmployeeId)).Select(Function(p)
                                                                                                          Dim empDetails = allEmps.FirstOrDefault(Function(emp) emp.Id = p.EmployeeId)
                                                                                                          Return New With {
                                                                                                              .Name = If(empDetails IsNot Nothing, empDetails.Name, p.EmployeeId),
                                                                                                              .Branch = If(empDetails IsNot Nothing, empDetails.Branch, "")
                                                                                                          }
                                                                                                      End Function).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal($"Missing Reports on {targetDate:dd MMM yyyy}", "fas fa-exclamation-circle", "#be123c", "Staff present but no report submitted:", "All present staff have submitted reports!")
        ShowStatsModal(missingList)
    End Sub'''

content = re.sub(btnMissingReports_pattern, btnMissingReports_new, content, flags=re.DOTALL)

# Inject the helper right before ConfigureStatsModal
content = content.replace('Private Sub ConfigureStatsModal', helper + '\n    Private Sub ConfigureStatsModal')

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated all button clicks and injected helper!")
