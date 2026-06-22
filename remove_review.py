import glob
import re

for file in glob.glob('*Approval.aspx'):
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # Find the Review button and comment it out if it isn't already commented out
    # Format typically: <asp:LinkButton ID="btnReview" ...> ... </asp:LinkButton>
    # or just set Visible="false"
    
    # Let's just set Visible="false" instead of commenting it out to avoid breaking things inside Repeater
    content = re.sub(r'(<asp:LinkButton[^>]+?ID="btnReview"[^>]*?)>', r'\1 Visible="false">', content)
    
    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"Updated {file}")
