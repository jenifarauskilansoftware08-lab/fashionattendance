import glob, re

files = glob.glob('emp*Ledger.aspx')
for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
        
    m = re.search(r'<div class="[^"]*header[^"]*".*?>', content)
    if m:
        print(f + ': ' + m.group(0))
    else:
        m2 = re.search(r'<div class="[^"]*title[^"]*".*?>', content)
        if m2:
            print(f + ': ' + m2.group(0))
        else:
            print(f + ': NO HEADER')
