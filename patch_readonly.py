import re

with open('empWorkEntryReport.aspx', 'r', encoding='utf-8') as f:
    content = f.read()

# Replace txtDate
content = content.replace(
    '<asp:TextBox ID="txtDate" runat="server" CssClass="form-input" TextMode="Date"></asp:TextBox>',
    '<asp:TextBox ID="txtDate" runat="server" CssClass="form-input" TextMode="Date" style="pointer-events:none; background:#f1f5f9; cursor:not-allowed;" onkeydown="return false;" onclick="return false;"></asp:TextBox>'
)

# Replace txtTime
content = content.replace(
    '<asp:TextBox ID="txtTime" runat="server" CssClass="form-input" TextMode="Time"></asp:TextBox>',
    '<asp:TextBox ID="txtTime" runat="server" CssClass="form-input" TextMode="Time" style="pointer-events:none; background:#f1f5f9; cursor:not-allowed;" onkeydown="return false;" onclick="return false;"></asp:TextBox>'
)

with open('empWorkEntryReport.aspx', 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated textboxes")
