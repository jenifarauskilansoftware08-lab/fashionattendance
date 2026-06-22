import glob

logic = """
            Dim currentUserId_auto As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))
            If currentUserId_auto = "2026260301" OrElse currentUserId_auto = "2025240301" OrElse currentUserId_auto = "2026060501" OrElse currentUserId_auto = "2026010402" Then
                req.Stage1Status = "Approved"
                req.Stage1By = adminName
                req.Stage1At = timeNow
            Else
"""

logic2 = """
            Dim currentUserId_auto As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString().ToLower().Trim(), If(Session("AdminId") IsNot Nothing, Session("AdminId").ToString().ToLower().Trim(), ""))
            If currentUserId_auto = "2026260301" OrElse currentUserId_auto = "2025240301" OrElse currentUserId_auto = "2026060501" OrElse currentUserId_auto = "2026010402" Then
                req.Stage1Status = If(isApprove, "Approved", "Rejected")
                req.Stage1By = adminName
                req.Stage1At = timeNow
            Else
"""

end_logic = """
            End If"""

for f in ['AdvanceApproval.aspx.vb', 'LateApproval.aspx.vb', 'MissedApproval.aspx.vb', 'OnDutyApproval.aspx.vb', 'OTApproval.aspx.vb', 'TimeChangeApproval.aspx.vb']:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    
    # Remove the logic blocks, being careful with indents
    # We can just replace the specific lines
    lines = content.split('\n')
    new_lines = []
    i = 0
    while i < len(lines):
        line = lines[i]
        if 'Dim currentUserId_auto As String =' in line:
            # Skip the next 5 lines
            i += 6
            continue
        if line.strip() == 'End If' and i > 0 and 'req.ApprovedAt = timeNow' in lines[i-1]:
            i += 1
            continue
        new_lines.append(line)
        i += 1
    
    with open(f, 'w', encoding='utf-8') as file:
        file.write('\n'.join(new_lines))
    print(f"Reverted {f}")
