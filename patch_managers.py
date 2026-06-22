import glob
import re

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

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    original = content

    # For ProcessApprovalAction (with isApprove)
    pattern_action = r"(\s*)req\.Status = If\(isApprove, \"Approved\", \"Rejected\"\)\r?\n\s*req\.ApprovedBy = adminName\r?\n\s*req\.ApprovedAt = timeNow"
    
    def repl_action(match):
        indent = match.group(1)
        block = match.group(0)
        # Avoid double injecting
        if "currentUserId_auto" in block or "currentUserId_auto" in content[match.start()-200:match.start()]:
            return match.group(0)
        return logic2.replace("\n", "\n" + indent.strip(" \t\r\n")) + block + end_logic.replace("\n", "\n" + indent.strip(" \t\r\n"))
    
    content = re.sub(pattern_action, repl_action, content)

    # For ProcessApproval (with "Approved")
    pattern_direct = r"(\s*)req\.Status = \"Approved\"\r?\n\s*req\.ApprovedBy = adminName\r?\n\s*req\.ApprovedAt = timeNow"
    
    def repl_direct(match):
        indent = match.group(1)
        block = match.group(0)
        if "currentUserId_auto" in block or "currentUserId_auto" in content[match.start()-200:match.start()]:
            return match.group(0)
        return logic.replace("\n", "\n" + indent.strip(" \t\r\n")) + block + end_logic.replace("\n", "\n" + indent.strip(" \t\r\n"))
    
    content = re.sub(pattern_direct, repl_direct, content)

    if content != original:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Patched {filepath}")

for f in ['AdvanceApproval.aspx.vb', 'LateApproval.aspx.vb', 'MissedApproval.aspx.vb', 'OnDutyApproval.aspx.vb', 'OTApproval.aspx.vb', 'TimeChangeApproval.aspx.vb']:
    process_file(f)
