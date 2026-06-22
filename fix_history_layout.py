import glob
import re

files = glob.glob('*Approval*.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    old_content = content

    # 1. Remove JS that hides pagination
    js_to_remove = """const nav = document.getElementById('pag_history_nav');
                if(nav) nav.style.display = acc.classList.contains('open') ? 'flex' : 'none';"""
    content = content.replace(js_to_remove, "")
    
    # Also in case indentation varied
    js_pattern = r'const nav = document\.getElementById\(\'pag_history_nav\'\);\s*if\(nav\) nav\.style\.display = acc\.classList\.contains\(\'open\'\) \? \'flex\' : \'none\';'
    content = re.sub(js_pattern, '', content)

    # 2. Extract Rows and Total Approved from accordion-header
    # It is currently wrapped in: <div style="display: flex; align-items: center; gap: 24px;">
    # right before <i class="fas fa-chevron-down accordion-icon"></i>
    
    acc_header_pattern = r'<div style="display:\s*flex;\s*align-items:\s*center;\s*gap:\s*24px;">\s*<div id="pag_history_rows"[\s\S]*?<div class="stat-card"[\s\S]*?</div>\s*</div>\s*<i class="fas fa-chevron-down accordion-icon"></i>\s*</div>'
    match = re.search(acc_header_pattern, content)
    
    if match:
        full_block = match.group(0)
        
        # Extract just the rows and stat card
        rows_match = re.search(r'(<div id="pag_history_rows"[\s\S]*?</select>\s*</div>)', full_block)
        stat_match = re.search(r'(<div class="stat-card"[\s\S]*?</div>\s*</div>)', full_block)
        
        if rows_match and stat_match:
            rows_html = rows_match.group(1)
            stat_html = stat_match.group(1)
            
            # Remove onclick="event.stopPropagation()" since they will no longer be in the clickable header
            rows_html = rows_html.replace(' onclick="event.stopPropagation()"', '')
            stat_html = stat_html.replace(' onclick="event.stopPropagation()"', '')
            
            # Replace the old block in accordion header with just the chevron
            content = content.replace(full_block, '<i class="fas fa-chevron-down accordion-icon"></i>')
            
            # Place the extracted blocks ABOVE history-accordion
            # We want them right-aligned, with align-items: stretch so they match the top
            new_header = f"""<div style="display: flex; justify-content: flex-end; margin-bottom: 15px;">
                <div class="d-flex gap-3" style="align-items: stretch;">
                    {rows_html}
                    {stat_html}
                </div>
            </div>\n            """
            
            acc_idx = content.find('<div class="history-accordion"')
            if acc_idx != -1:
                content = content[:acc_idx] + new_header + content[acc_idx:]

    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Fixed history layout for {f}')

print('Done fixing history layout!')
