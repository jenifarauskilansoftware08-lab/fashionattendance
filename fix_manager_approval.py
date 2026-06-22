import glob
import re

for file in glob.glob('*Approval.aspx.vb'):
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # We want to find:
    #                 If isApprove Then
    #                     ' Manager approves → set Stage1 AND finalize immediately
    #                     req.Stage1Status = "Approved"
    #                     req.Stage1By = adminName
    #                     req.Stage1At = timeNow
    #                     req.Status = "Approved"
    #                     req.ApprovedBy = adminName
    #                     req.ApprovedAt = timeNow
    #                     FinalizeApproval(req)
    #                 Else
    
    # Let's write a regex that matches from ' Manager approves' down to 'FinalizeApproval(req)'
    # and replace the incorrect parts.
    
    pattern = r"(\s*' Manager approves.*?\r?\n\s*req\.Stage1Status = \"Approved\"\r?\n\s*req\.Stage1By = adminName\r?\n\s*req\.Stage1At = timeNow\r?\n)\s*req\.Status = \"Approved\"\r?\n\s*req\.ApprovedBy = adminName\r?\n\s*req\.ApprovedAt = timeNow\r?\n\s*FinalizeApproval\(req\)"
    
    # Replacement should just be the first group (which sets Stage 1) PLUS a save to file call.
    replacement = r"\1                    empAttendance.SaveRequestsToFile()"
    
    new_content, count = re.subn(pattern, replacement, content)
    
    if count > 0:
        with open(file, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"Fixed {file} - replaced {count} occurrences")
    else:
        print(f"No match found in {file}")
