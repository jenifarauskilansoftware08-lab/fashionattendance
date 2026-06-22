import re

file_path = 'WorkReportLedger.aspx.vb'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Fix the method
content = content.replace('Dim branchFilter = ddlBranch.SelectedValue', 'Dim branchFilter = ddlFilterBranch.SelectedValue')
content = content.replace('Dim desigFilter = ddlDesignation.SelectedValue', 'Dim desigFilter = ddlFilterDesignation.SelectedValue')
content = content.replace('Dim deptFilter = ddlDepartment.SelectedValue', 'Dim deptFilter = ddlFilterDepartment.SelectedValue')
content = content.replace('Dim empName = txtSearchName.Text.Trim()', 'Dim empName = txtFilterEmployeeName.Text.Trim()')

# Fix employee properties
content = content.replace('em.Department = deptFilter', 'em.Dept = deptFilter')

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Fixed WorkReportLedger.aspx.vb")
