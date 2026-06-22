import re

file_path = 'Dashboard.aspx.vb'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace(
    'PresentTodayValue.Text = (presentTodayList.Count + onDutyList.Count).ToString()',
    'PresentTodayValue.Text = presentTodayList.Select(Function(a) a.EmployeeId).Union(onDutyList.Select(Function(a) a.EmployeeId)).Distinct().Count().ToString()'
)

content = content.replace(
    'OnLeaveValue.Text = leaveTodayList.Count.ToString()',
    'OnLeaveValue.Text = leaveTodayList.Select(Function(a) a.EmployeeId).Distinct().Count().ToString()'
)

content = content.replace(
    'StaffOnDutyValue.Text = onDutyList.Count.ToString()',
    'StaffOnDutyValue.Text = onDutyList.Select(Function(a) a.EmployeeId).Distinct().Count().ToString()'
)

content = content.replace(
    'AbsentTodayValue.Text = absentTodayList.Count.ToString()',
    'AbsentTodayValue.Text = absentTodayList.Select(Function(a) a.EmployeeId).Distinct().Count().ToString()'
)

content = content.replace(
    'LateArrivalsValue.Text = lateList.Count.ToString()',
    'LateArrivalsValue.Text = lateList.Select(Function(a) a.EmployeeId).Distinct().Count().ToString()'
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated Dashboard.aspx.vb with distinct counts.")
