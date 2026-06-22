import os
import re

files = [f for f in os.listdir('.') if f.endswith('Approval.aspx')]

for file in files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # Find btnQuery in the history table
    parts = content.split('repHistory')
    if len(parts) > 1:
        history_section = parts[1]
        history_section = re.sub(r'<asp:LinkButton[^>]*ID="btnQuery".*?</asp:LinkButton>', '', history_section, flags=re.DOTALL)
        history_section = re.sub(r'<asp:LinkButton[^>]*ID="btnHistoryQuery".*?</asp:LinkButton>', '', history_section, flags=re.DOTALL)
        content = parts[0] + 'repHistory' + history_section

    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)

print("Buttons removed.")
