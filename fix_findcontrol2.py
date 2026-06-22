import re

file_path = 'WorkReportLedger.aspx.vb'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Find all 'End Class' and put it before the second to last 'End Class' (since AdminWorkReportData is the last)
# Actually, let's just find "End Class\s*Public Class AdminWorkReportData"
pattern = r'(End Class\s*Public Class AdminWorkReportData)'

helper = '''
    Private Function FindControlRecursive(root As Control, id As String) As Control
        If root.ID = id Then Return root
        For Each c As Control In root.Controls
            Dim t = FindControlRecursive(c, id)
            If t IsNot Nothing Then Return t
        Next
        Return Nothing
    End Function
'''

# Replace it out of AdminWorkReportData
content = re.sub(r'Private Function FindControlRecursive.*?End Function', '', content, flags=re.DOTALL)

# Inject before AdminWorkReportData
content = re.sub(pattern, helper + r'\1', content)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Fixed location of FindControlRecursive")
