import re

def patch_file(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        text = f.read()

    match = re.search(r'Dim hasInTimeInput As Boolean = Not String\.IsNullOrWhiteSpace\(txtInTime\.Text\)', text)
    if not match:
        print(f"Could not find injection point in {file_path}")
        return

    insertion_point = match.end()
    
    injection = '''

            ' AUTO STATUS OVERRIDE LOGIC
            ' If the employee came to work (has InTime), automatically convert 'leave', 'absent', etc to 'present'
            If hasInTimeInput AndAlso (currentStatus = "leave" OrElse currentStatus = "absent" OrElse currentStatus = "cl" OrElse currentStatus = "compoff" OrElse currentStatus = "compoffleave" OrElse currentStatus = "na") Then
                currentStatus = "present"
                record.Status = "present"
                ' Clear out the leave reasons since they came to work
                record.LeaveReason = ""
                record.LeaveFromDate = Nothing
                record.LeaveToDate = Nothing
            End If'''

    new_text = text[:insertion_point] + injection + text[insertion_point:]

    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(new_text)
    
    print(f"Patched {file_path}")

patch_file('empAttendance.aspx.vb')
patch_file('Attendance.aspx.vb')
