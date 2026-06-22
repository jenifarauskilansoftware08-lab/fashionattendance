import glob

files = glob.glob('emp*Ledger.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    
    if '<div class="header-info-group">' in content:
        print(f + ' has header-info-group')
    elif '<div class="header-content">' in content:
        print(f + ' has header-content')
    else:
        print(f + ' has UNKNOWN header')
