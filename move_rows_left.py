import glob

files = glob.glob('*Approval*.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
        
    old_content = content
    # For pag_approval_rows
    content = content.replace(
        'id="pag_approval_rows" style="position: relative; z-index: 10; display: flex; justify-content: flex-end;',
        'id="pag_approval_rows" style="position: relative; z-index: 10; display: flex; justify-content: flex-start;'
    )
    # For pag_history_rows
    content = content.replace(
        'id="pag_history_rows" style="position: relative; z-index: 10; display: flex; justify-content: flex-end;',
        'id="pag_history_rows" style="position: relative; z-index: 10; display: flex; justify-content: flex-start;'
    )
    
    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Updated {f}')

print('Done!')
