import os
import re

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
        content = f.read()

    # Replace 'Dim master =' with 'Dim mstr =' only in the newly injected block.
    # The newly injected block looks exactly like:
    #                 Dim master = CType(Me.Master, SiteMaster)
    #                 If master IsNot Nothing Then master.UpdateNotificationBadge()
    # 
    #                 BindGrid()
    #                 If upHistory IsNot Nothing Then upHistory.Update()
    
    old_block = """                Dim master = CType(Me.Master, SiteMaster)
                If master IsNot Nothing Then master.UpdateNotificationBadge()

                BindGrid()
                If upHistory IsNot Nothing Then upHistory.Update()"""
                
    new_block = """                Dim mstr = CType(Me.Master, SiteMaster)
                If mstr IsNot Nothing Then mstr.UpdateNotificationBadge()

                BindGrid()
                If upHistory IsNot Nothing Then upHistory.Update()"""
                
    content = content.replace(old_block, new_block)
                
    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)

print("Fixed BC30616 error.")
