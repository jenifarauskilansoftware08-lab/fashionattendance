import re

with open('empAttendance.aspx.vb', 'r', encoding='utf-8') as f:
    text = f.read()

replacement = '''        ' Update properties from form
        rec.Status = status

        ' AUTO STATUS OVERRIDE LOGIC
        ' If the employee came to work (has InTime), automatically convert 'leave', 'absent', etc to 'present'
        If Not String.IsNullOrEmpty(txtInTime.Text) AndAlso (status = "leave" OrElse status = "absent" OrElse status = "cl" OrElse status = "compoff" OrElse status = "compoffleave" OrElse status = "na") Then
            status = "present"
            rec.Status = "present"
            rec.LeaveReason = ""
            rec.LeaveFromDate = Nothing
            rec.LeaveToDate = Nothing
        End If'''

text = text.replace("        ' Update properties from form\n        rec.Status = status", replacement)

with open('empAttendance.aspx.vb', 'w', encoding='utf-8') as f:
    f.write(text)

print("Patched empAttendance.aspx.vb")
