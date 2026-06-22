import glob

files = ['empHalfDayLedger.aspx', 'empLateLedger.aspx', 'empLeaveLedger.aspx', 'empOTLedger.aspx', 'empPermissionLedger.aspx']

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    
    content = content.replace('<div class="search-box">', '<div class="search-box" style="display:none !important;">')
    content = content.replace('<div class="search-box" style="position: relative; width: 300px;">', '<div class="search-box" style="position: relative; width: 300px; display:none !important;">')
    
    with open(f, 'w', encoding='utf-8') as file:
        file.write(content)
        
    print(f + ' updated.')
