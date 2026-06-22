import os

directory = r"d:\atten\AttendanceHRSoftware  main"

files_to_fix = [
    "AdvanceApproval",
    "CompOffApproval",
    "HalfDayApproval",
    "LateApproval",
    "LeaveApproval",
    "OnDutyApproval",
    "OTApproval",
    "PermissionApproval",
    "TimeChangeApproval",
    "MissedApproval"
]

for name in files_to_fix:
    vb_path = os.path.join(directory, name + ".aspx.vb")
    if os.path.exists(vb_path):
        with open(vb_path, "r", encoding="utf-8") as f:
            vb_content = f.read()
            
        # Let's fix the history total count logic dynamically
        lines = vb_content.split('\n')
        for i, line in enumerate(lines):
            if "' Update Stats" in line:
                # the next line should be the total count logic
                next_line = lines[i+1]
                if "displayList.Count.ToString()" in next_line:
                    lines[i+1] = next_line.replace("displayList.Count.ToString()", "pendingList.Count.ToString()")
                
                # Check if we already have the processedList logic
                if "processedList.Count.ToString()" not in lines[i+2] and "processedList.Count.ToString()" not in lines[i+1]:
                    # insert the history total count
                    indent = lines[i+1][:len(lines[i+1]) - len(lines[i+1].lstrip())]
                    lines.insert(i+2, indent + "If lblHistoryTotalCount IsNot Nothing Then lblHistoryTotalCount.Text = processedList.Count.ToString()")
                break
                
        with open(vb_path, "w", encoding="utf-8") as f:
            f.write('\n'.join(lines))

print("Done fixing vb stats logic.")
