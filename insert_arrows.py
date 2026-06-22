import glob
import re

files = glob.glob('emp*Ledger.aspx')
arrow_html = '<a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background=\'#e2e8f0\';" onmouseout="this.style.background=\'#f1f5f9\';"><i class="fas fa-arrow-left"></i></a>'

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
        
    if 'fas fa-arrow-left' in content and 'empDashboard.aspx' in content:
        print(f + ' already has arrow')
        continue

    # 1. header-info-group (Late, Leave, OT, HalfDay, TimeChange, Advance)
    if '<div class="header-info-group">' in content:
        content = content.replace('<div class="header-info-group">', '<div class="header-info-group">\n                    ' + arrow_html)
    
    # 2. empCompOffLedger (ledger-header with inner div)
    elif 'empCompOffLedger.aspx' in f:
        content = content.replace('<div class="ledger-header">\n            <div>', '<div class="ledger-header">\n            <div style="display:flex; align-items:flex-start;">\n                ' + arrow_html + '\n                <div>')
        
    # 3. empRequestLedger (ledger-header with h1 directly inside)
    elif 'empRequestLedger.aspx' in f:
        content = content.replace('<div class="ledger-header">', '<div class="ledger-header" style="display:flex; align-items:center; justify-content:flex-start;">\n                ' + arrow_html)

    # 4. empBranchLedger (header-content with h1 inside page-header-section)
    elif 'empBranchLedger.aspx' in f:
        content = content.replace('<div class="header-content">', '<div class="header-content" style="display:flex; align-items:center;">\n                    ' + arrow_html)

    # 5. empLunchLedger (header-title with h1 inside page-header-section)
    elif 'empLunchLedger.aspx' in f:
        content = content.replace('<div class="header-title">', '<div class="header-title" style="display:flex; align-items:center;">\n                    ' + arrow_html)

    # 6. empPermissionLedger (header-content with asp:Label)
    elif 'empPermissionLedger.aspx' in f:
        content = re.sub(
            r'(<div class="header-content">)(\s*<asp:Label ID="lblPageTitle"[\s\S]*?</asp:Label>\s*</div>)',
            r'<div class="header-content" style="display:flex; align-items:flex-start;">\n                    ' + arrow_html + r'\n                    <div>\g<2>\n                </div>',
            content
        )
        
    # 7. empOnDutyLedger (header-content with asp:Label)
    elif 'empOnDutyLedger.aspx' in f:
        content = re.sub(
            r'(<div class="header-content">)(\s*<asp:Label ID="LblPageTitle"[\s\S]*?</asp:Label>\s*</div>)',
            r'<div class="header-content" style="display:flex; align-items:flex-start;">\n                    ' + arrow_html + r'\n                    <div>\g<2>\n                </div>',
            content
        )

    with open(f, 'w', encoding='utf-8') as file:
        file.write(content)
        
    print(f + ' processed')
