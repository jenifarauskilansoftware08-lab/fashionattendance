import os
import re

files = [f for f in os.listdir('.') if f.endswith('Approval.aspx')]

for file in files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # We split on rpApprovalHistory instead of repHistory
    parts = content.split('rpApprovalHistory')
    if len(parts) > 1:
        pending_section = parts[0]
        history_section = parts[1]

        # Use non-greedy regex with DOTALL to remove btnReview
        pending_section = re.sub(r'<asp:LinkButton[^>]*ID="btnReview".*?</asp:LinkButton>', '', pending_section, flags=re.DOTALL)
        
        # Remove btnQuery from History
        history_section = re.sub(r'<asp:LinkButton[^>]*ID="btnQuery".*?</asp:LinkButton>', '', history_section, flags=re.DOTALL)
        history_section = re.sub(r'<asp:LinkButton[^>]*ID="btnHistoryQuery".*?</asp:LinkButton>', '', history_section, flags=re.DOTALL)

        content = pending_section + 'rpApprovalHistory' + history_section
    else:
        # Fallback if rpApprovalHistory is not found but repHistory is
        parts = content.split('repHistory')
        if len(parts) > 1:
            pending_section = parts[0]
            history_section = parts[1]

            pending_section = re.sub(r'<asp:LinkButton[^>]*ID="btnReview".*?</asp:LinkButton>', '', pending_section, flags=re.DOTALL)
            history_section = re.sub(r'<asp:LinkButton[^>]*ID="btnQuery".*?</asp:LinkButton>', '', history_section, flags=re.DOTALL)
            history_section = re.sub(r'<asp:LinkButton[^>]*ID="btnHistoryQuery".*?</asp:LinkButton>', '', history_section, flags=re.DOTALL)
            content = pending_section + 'repHistory' + history_section

    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)

print("Fixed buttons.")
