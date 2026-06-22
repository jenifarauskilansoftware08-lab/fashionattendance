import os

path = r"D:\git\AttendanceHRSoftware  main\MissedApproval.aspx"
tmp_path = r"D:\git\AttendanceHRSoftware  main\MissedApproval_fixed.aspx"

with open(path, 'r', encoding='utf-8') as f:
    content = f.read()

# Broad match for the avatar block
search1 = '''                                                    <%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not
                                                        String.IsNullOrEmpty(Eval("PhotoPath").ToString()), "<img src='''
search2 = '''                                                        Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>'''

# History grid match
search3 = '''                                                            <%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not
                                                                String.IsNullOrEmpty(Eval("PhotoPath").ToString()), "<img src='''
search4 = '''                                                                Eval("EmployeeName").ToString().Substring(0, 1), "E"))
                                                                %>'''

replace1_5 = '''                                                    <%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not String.IsNullOrEmpty(Eval("PhotoPath").ToString()), "<img src=\'" & Eval("PhotoPath").ToString() & "\' class=\'avatar-img\' />", If(Eval("EmployeeName") IsNot Nothing AndAlso Eval("EmployeeName").ToString().Length > 0, Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>'''

# We'll use a more aggressive approach: find any block starting with <%# If(Eval("PhotoPath") and ending with %> that contains a newline
import re
def consolidate(match):
    text = match.group(0)
    # Just replace the whole block with the fixed single-line version
    return replace1_5

new_content = re.sub(r'<%# If\(Eval\("PhotoPath"\).*?%>', consolidate, content, flags=re.DOTALL)

with open(tmp_path, 'w', encoding='utf-8') as f:
    f.write(new_content)

# Force replace the original
os.replace(tmp_path, path)
print("Successfully replaced with single-line version")
