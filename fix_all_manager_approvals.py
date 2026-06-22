import os

files_to_fix = [
    'LeaveApproval.aspx.vb',
    'PermissionApproval.aspx.vb',
    'HalfDayApproval.aspx.vb',
    'CompOffApproval.aspx.vb'
]

for filename in files_to_fix:
    if not os.path.exists(filename):
        continue
    with open(filename, 'r', encoding='utf-8') as f:
        lines = f.readlines()
        
    for i in range(len(lines)):
        if 'empAttendance.SaveRequestsToFile()' in lines[i]:
            if i + 1 < len(lines) and 'Return' in lines[i+1]:
                new_code = """
                Dim master = CType(Me.Master, SiteMaster)
                If master IsNot Nothing Then master.UpdateNotificationBadge()

                BindGrid()
                If upHistory IsNot Nothing Then upHistory.Update()
"""
                lines.insert(i+1, new_code)
                break
                
    with open(filename, 'w', encoding='utf-8') as f:
        f.writelines(lines)

print("Fixed.")
