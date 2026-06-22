import re

def fix_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # We want to find the pattern where End If is placed prematurely.
    # In MissedApproval.aspx.vb:
    #             End If
    #             req.ApprovedByDesignation = "Management/HOD"
    #
    #             FinalizeApproval(req)
    #             empAttendance.SaveRequestsToFile()
    
    # Let's remove the auto-injected logic first to start clean.
    clean_pattern1 = r'\s*Dim currentUserId_auto As String.*?Else\r?\n'
    content = re.sub(clean_pattern1, '', content, flags=re.DOTALL)
    
    clean_pattern2 = r'\s*End If\r?\n(\s*req\.ApprovedByDesignation = "Management/HOD"\r?\n)?(\s*Finalize[A-Za-z]+\(req\)\r?\n)?(\s*empAttendance\.SaveDataToFile\(\)\r?\n)?'
    # Wait, just stripping End If is dangerous if it strips a real one.
    
    # Let's just use git checkout to revert them all!
    import os
    os.system("git checkout -- AdvanceApproval.aspx.vb LateApproval.aspx.vb MissedApproval.aspx.vb OnDutyApproval.aspx.vb OTApproval.aspx.vb TimeChangeApproval.aspx.vb")

fix_file('MissedApproval.aspx.vb')
