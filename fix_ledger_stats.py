import re

file_path = 'WorkReportLedger.aspx.vb'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Update GetTargetDateForStats to prioritize From Date
old_GetTargetDate = '''    Private Function GetTargetDateForStats() As DateTime
        Dim dFromStr As String = txtFilterFromDate.Text.Trim()
        Dim dToStr As String = txtFilterToDate.Text.Trim()
        Dim targetDate As DateTime = DateTime.Now.Date

        If Not String.IsNullOrEmpty(dToStr) Then
            targetDate = ParseDateRobust(dToStr).Date
        ElseIf Not String.IsNullOrEmpty(dFromStr) Then
            targetDate = ParseDateRobust(dFromStr).Date
        End If
        Return targetDate
    End Function'''

new_GetTargetDate = '''    Private Function GetTargetDateForStats() As DateTime
        Dim dFromStr As String = txtFilterFromDate.Text.Trim()
        Dim dToStr As String = txtFilterToDate.Text.Trim()
        Dim targetDate As DateTime = DateTime.Now.Date

        If Not String.IsNullOrEmpty(dFromStr) Then
            targetDate = ParseDateRobust(dFromStr).Date
        ElseIf Not String.IsNullOrEmpty(dToStr) Then
            targetDate = ParseDateRobust(dToStr).Date
        End If
        Return targetDate
    End Function'''
content = content.replace(old_GetTargetDate, new_GetTargetDate)

# 2. Update BindGrid's lblTotalReports.Text
old_lblTotalReports = '''        lblTotalReports.Text = allEntries.Count.ToString()'''

new_lblTotalReports = '''        ' Calculate Total Reports (Filtered by branch/dept, but NOT date)
        Dim totalUnfilteredReportsCount = WorkEntries.Where(Function(x) validEmpIds.Contains(x.EmployeeNo)).Count()
        lblTotalReports.Text = totalUnfilteredReportsCount.ToString()'''
content = content.replace(old_lblTotalReports, new_lblTotalReports)

# 3. Update btnTotalReports_Click
btnTotalReports_pattern = r'Protected Sub btnTotalReports_Click.*?ShowStatsModal\(allReportsList\)\s*End Sub'
btnTotalReports_new = '''Protected Sub btnTotalReports_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim allEmps = GetFilteredEmployees()
        Dim validEmpIds = allEmps.Select(Function(emp) emp.Id).ToHashSet()

        ' Total Reports should NOT filter by date!
        Dim allReportsList = WorkEntries.Where(Function(x) validEmpIds.Contains(x.EmployeeNo)) _
                                        .Select(Function(x)
                                                    Dim empDetails = allEmps.FirstOrDefault(Function(emp) emp.Id = x.EmployeeNo)
                                                    Return New With {
                                                        .Name = If(empDetails IsNot Nothing, empDetails.Name, x.EmployeeName),
                                                        .Branch = $"Req: {x.RequestNo} | {x.EntryDate}"
                                                    }
                                                End Function).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal("Total Reports", "fas fa-copy", "#3730a3", "All reports submitted (All time):", "No reports submitted.")
        ShowStatsModal(allReportsList)
    End Sub'''

content = re.sub(btnTotalReports_pattern, btnTotalReports_new, content, flags=re.DOTALL)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated WorkReportLedger.aspx.vb")
