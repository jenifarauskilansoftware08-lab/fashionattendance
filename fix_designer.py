import re

file_path = 'WorkReportLedger.aspx.designer.vb'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

new_controls = '''
    '''<summary>
    '''btnTotalStaff control.
    '''</summary>
    '''<remarks>
    '''Auto-generated field.
    '''To modify move field declaration from designer file to code-behind file.
    '''</remarks>
    Protected WithEvents btnTotalStaff As Global.System.Web.UI.WebControls.LinkButton

    '''<summary>
    '''lblTotalStaff control.
    '''</summary>
    '''<remarks>
    '''Auto-generated field.
    '''To modify move field declaration from designer file to code-behind file.
    '''</remarks>
    Protected WithEvents lblTotalStaff As Global.System.Web.UI.WebControls.Label
'''

content = content.replace('Partial Public Class WorkReportLedger\n', 'Partial Public Class WorkReportLedger\n' + new_controls)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated designer file!")
