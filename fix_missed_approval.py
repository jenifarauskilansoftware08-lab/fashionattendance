import os

path = r"D:\git\AttendanceHRSoftware  main\MissedApproval.aspx"

if not os.path.exists(path):
    print(f"File not found: {path}")
    exit(1)

with open(path, 'r', encoding='utf-8') as f:
    content = f.read()

# We look for the start of the expression and the end of it
# and replace everything in between with a single line.

target_start = '<%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not'
target_end = 'Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>'

# Since there might be slight variations in spacing/newlines, we'll use a greedy search
while target_start in content:
    start_idx = content.find(target_start)
    end_idx = content.find(target_end, start_idx)
    
    if end_idx == -1:
        break
        
    full_end_idx = end_idx + len(target_end)
    
    replacement = '<%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not String.IsNullOrEmpty(Eval("PhotoPath").ToString()), "<img src=\'" & Eval("PhotoPath").ToString() & "\' class=\'avatar-img\' />", If(Eval("EmployeeName") IsNot Nothing AndAlso Eval("EmployeeName").ToString().Length > 0, Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>'
    
    content = content[:start_idx] + replacement + content[full_end_idx:]

with open(path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Successfully processed MissedApproval.aspx")
