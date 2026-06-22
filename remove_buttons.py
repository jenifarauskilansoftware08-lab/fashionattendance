import os
import re

files = [f for f in os.listdir('.') if f.endswith('Approval.aspx')]

for file in files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # Remove btnReview block
    content = re.sub(r'<asp:LinkButton[^>]*ID="btnReview"[^>]*>[\s\S]*?</asp:LinkButton>', '', content)

    # Find btnQuery in the history table
    parts = content.split('repHistory')
    if len(parts) > 1:
        history_section = parts[1]
        history_section = re.sub(r'<asp:LinkButton[^>]*ID="btnQuery"[^>]*>[\s\S]*?</asp:LinkButton>', '', history_section)
        history_section = re.sub(r'<asp:LinkButton[^>]*ID="btnHistoryQuery"[^>]*>[\s\S]*?</asp:LinkButton>', '', history_section)
        content = parts[0] + 'repHistory' + history_section

    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)

print("Buttons removed.")
