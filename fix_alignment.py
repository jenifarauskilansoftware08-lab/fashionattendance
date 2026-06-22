import glob
import re

files = glob.glob('*Approval*.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    old_content = content
    
    # 1. Fix the back arrow alignment
    # Find <a href="Dashboard.aspx"...>
    # and <h1 ...>
    # Wrap them in a div if they are not already
    
    # We can just look for the <a> and <h1> pattern
    pattern = r'(<a href="Dashboard\.aspx"[^>]*><i class="fas fa-arrow-left"></i></a>\s*<h1[^>]*>.*?</h1>)'
    
    def replacer(match):
        return '<div style="display: flex; align-items: center; gap: 12px;">\n                        ' + match.group(1) + '\n                    </div>'
        
    content = re.sub(pattern, replacer, content)
    
    # 2. Move Rows and Total Approval OUTSIDE the accordion header
    # They are currently inside accordion-header. We want them in accordion-content, just above card-table.
    # Find:
    # <div style="display:flex; align-items:center; gap:16px;">
    #   <div id="pag_history_rows" ...
    #   <div class="stat-card" ... lblHistoryTotalCount ...
    # </div>
    # And move it to just after <div class="accordion-content">
    
    # Let's extract the block
    block_start = content.find('<div style="display:flex; align-items:center; gap:16px;">\n                        <div id="pag_history_rows"')
    if block_start == -1:
         block_start = content.find('<div style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 8px 16px;">')
    
    # Let's use regex to find the inserted history rows & stat card
    hist_block_pattern = r'(<div style="display:\s*flex;\s*align-items:\s*center;\s*gap:\s*16px;">\s*<div id="pag_history_rows"[^>]*>[\s\S]*?<div class="stat-card"[^>]*>[\s\S]*?</div>\s*</div>\s*</div>)'
    match = re.search(hist_block_pattern, content)
    if not match:
        # Maybe without pag_history_rows ID
        hist_block_pattern = r'(<div style="display:\s*flex;\s*align-items:\s*center;\s*background:\s*#fff;\s*border:\s*1px solid #e2e8f0;\s*border-radius:\s*12px;\s*padding:\s*8px 16px;">[\s\S]*?<div class="stat-card"[^>]*>[\s\S]*?</div>\s*</div>)'
        match = re.search(hist_block_pattern, content)
        
    if match:
        block_html = match.group(1)
        # Remove from current location
        content = content.replace(block_html, '')
        
        # We need to find customize-cols-container and move IT too? 
        # The user said "ROWS TOTEL APPROVAL PAARU CARD KULLA IRUKKU CATD KU VELIYA RIGH SIDE LA VARANUM"
        # It means they want it outside the accordion header.
        # Let's put it right after <div class="accordion-content">
        # But we also need to align it to the right.
        new_block = f'<div style="display: flex; justify-content: flex-end; align-items: center; gap: 16px; margin-bottom: 15px; padding-right: 5px;">\n{block_html}\n</div>'
        
        acc_content_idx = content.find('<div class="accordion-content">')
        if acc_content_idx != -1:
            content = content[:acc_content_idx + len('<div class="accordion-content">')] + '\n                    ' + new_block + content[acc_content_idx + len('<div class="accordion-content">'):]

    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Updated {f}')

print('Done alignment fixes!')
