import re

file_path = 'WorkReportLedger.aspx.vb'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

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

# Find the end of the class to inject the helper
last_end_class = content.rfind('End Class')
if last_end_class != -1:
    content = content[:last_end_class] + helper + '\n' + content[last_end_class:]

# Replace FindControl
content = content.replace('FindControl("lblMissingReports")', 'FindControlRecursive(Me, "lblMissingReports")')
content = content.replace('FindControl("statsModalHeader")', 'FindControlRecursive(Me, "statsModalHeader")')
content = content.replace('FindControl("statsModalTitle")', 'FindControlRecursive(Me, "statsModalTitle")')
content = content.replace('FindControl("statsModalIcon")', 'FindControlRecursive(Me, "statsModalIcon")')
content = content.replace('FindControl("statsModalDesc")', 'FindControlRecursive(Me, "statsModalDesc")')
content = content.replace('FindControl("statsEmptyText")', 'FindControlRecursive(Me, "statsEmptyText")')
content = content.replace('FindControl("statsEmptyIcon")', 'FindControlRecursive(Me, "statsEmptyIcon")')
content = content.replace('FindControl("rptMissingReports")', 'FindControlRecursive(Me, "rptMissingReports")')
content = content.replace('FindControl("phNoMissing")', 'FindControlRecursive(Me, "phNoMissing")')
content = content.replace('FindControl("upMissing")', 'FindControlRecursive(Me, "upMissing")')

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Injected FindControlRecursive!")
