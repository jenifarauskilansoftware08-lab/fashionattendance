import glob
import re

files = glob.glob('*Approval*.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    old_content = content

    # 1. Fix pag_approval_nav placement
    # Extract pag_approval_nav
    nav_app_pattern = r'(<div id="pag_approval_nav"[\s\S]*?</button>\s*</div>\s*</div>)'
    match = re.search(nav_app_pattern, content)
    if match:
        nav_html = match.group(1)
        content = content.replace(nav_html, '')
        
        # Place it before history filters or history accordion
        target_str = '<!-- Approval History Filters -->'
        if target_str not in content:
            target_str = '<div class="history-accordion"'
            
        target_idx = content.find(target_str)
        if target_idx != -1:
            content = content[:target_idx] + nav_html + '\n            ' + content[target_idx:]

    # 2. Fix History Rows and Total Approved location
    # Extract the block
    hist_stats_pattern = r'(<div style="display:\s*flex;\s*justify-content:\s*flex-end;\s*align-items:\s*center;\s*gap:\s*16px;\s*margin-bottom:\s*15px;\s*padding-right:\s*5px;">\s*<div id="pag_history_rows"[\s\S]*?<div class="stat-card"[\s\S]*?</div>\s*</div>\s*</div>\s*</div>)'
    match = re.search(hist_stats_pattern, content)
    if not match:
        # Maybe it's missing the wrapper class from fix_remaining_5
        hist_stats_pattern = r'(<div style="display:\s*flex;\s*justify-content:\s*flex-end;\s*align-items:\s*center;\s*gap:\s*16px;\s*margin-bottom:\s*15px;\s*padding-right:\s*5px;">\s*<div style="display:flex; align-items:center; gap:16px;">[\s\S]*?<div class="stat-card"[\s\S]*?</div>\s*</div>\s*</div>\s*</div>)'
        match = re.search(hist_stats_pattern, content)
        
    if match:
        stats_html = match.group(1)
        # We only want the inner content, without the wrapper that has margin-bottom
        inner_stats_match = re.search(r'(<div id="pag_history_rows"[\s\S]*?</div>\s*</div>)', stats_html)
        if not inner_stats_match:
            inner_stats_match = re.search(r'(<div style="display:flex; align-items:center; gap:16px;">[\s\S]*?</div>\s*</div>)', stats_html)
            
        if inner_stats_match:
            stats_inner = inner_stats_match.group(1)
            # Remove from current location
            content = content.replace(stats_html, '')
            
            # Find the chevron in accordion-header
            chevron_idx = content.find('<i class="fas fa-chevron-down accordion-icon"></i>')
            if chevron_idx != -1:
                # We need to wrap the stats and the chevron in a flex div so they stay on the right side
                replacement = f"""<div style="display: flex; align-items: center; gap: 24px;">
                        {stats_inner.replace('id="pag_history_rows"', 'id="pag_history_rows" onclick="event.stopPropagation()"')}
                        <i class="fas fa-chevron-down accordion-icon"></i>
                    </div>"""
                content = content[:chevron_idx] + replacement + content[chevron_idx + len('<i class="fas fa-chevron-down accordion-icon"></i>'):]
                
                # Notice we added onclick="event.stopPropagation()" to pag_history_rows so clicking Rows doesn't collapse the accordion!
                # We need to add it to stat-card too
                content = content.replace('<div class="stat-card" style="padding: 6px 12px', '<div class="stat-card" onclick="event.stopPropagation()" style="padding: 6px 12px')

    # 3. Move pag_history_nav outside history-accordion
    nav_hist_pattern = r'(<div id="pag_history_nav"[\s\S]*?</button>\s*</div>\s*</div>)'
    match = re.search(nav_hist_pattern, content)
    if match:
        nav_hist_html = match.group(1)
        # Default it to display flex if accordion is open, which it is by default
        nav_hist_html = nav_hist_html.replace('display: flex;', 'display: flex;')
        content = content.replace(nav_hist_html, '')
        
        # Place it right after historyAccordion closes
        acc_content_idx = content.find('<div class="accordion-content">')
        if acc_content_idx != -1:
            # We need to find the </div> that closes history-accordion.
            # Usually it's the second </div> after accordion-content because accordion-content contains card-table.
            # But wait, we can just look for the end of history-accordion div based on indentation or just find the end of the block.
            # Let's search for <!-- Multi-Level Approval Modal --> which comes right after!
            modal_idx = content.find('<!-- Multi-Level Approval Modal -->')
            if modal_idx == -1:
                modal_idx = content.find('<asp:UpdatePanel ID="upModal"')
                
            if modal_idx != -1:
                content = content[:modal_idx] + nav_hist_html + '\n            ' + content[modal_idx:]
                
    # 4. Update toggleHistory JS to toggle nav
    toggle_idx = content.find('function toggleHistory() {')
    if toggle_idx != -1 and 'pag_history_nav' not in content[toggle_idx:toggle_idx+300]:
        js_inject = """
                const nav = document.getElementById('pag_history_nav');
                if(nav) nav.style.display = acc.classList.contains('open') ? 'flex' : 'none';"""
        # Inject right after acc.classList.toggle('open');
        toggle_open_idx = content.find("acc.classList.toggle('open');", toggle_idx)
        if toggle_open_idx != -1:
            content = content[:toggle_open_idx + 29] + js_inject + content[toggle_open_idx + 29:]

    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Updated {f}')

print('Done fixing all nav and stats!')
