import glob, re

for f in glob.glob('*Approval.aspx'):
    try:
        with open(f, 'r', encoding='utf-8') as file:
            content = file.read()
        
        # We need to find the loop for approval and insert the action column push.
        # Original:
        # for (let i = 0; i < defaultColumns.approval; i++) {
        #     if (appVisibility[i]) visibleWidths.push(widths[i]);
        # }
        # gridTemplate = visibleWidths.join(' ');
        
        app_pattern = r"(for\s*\(\s*let\s+i\s*=\s*0;\s*i\s*<\s*defaultColumns\.approval;\s*i\+\+\s*\)\s*\{\s*if\s*\(\s*appVisibility\[i\]\s*\)\s*visibleWidths\.push\(widths\[i\]\);\s*\})"
        app_replacement = r"\1\n                    if (widths.length > defaultColumns.approval) visibleWidths.push(widths[defaultColumns.approval]);"
        
        content = re.sub(app_pattern, app_replacement, content)
        
        his_pattern = r"(for\s*\(\s*let\s+i\s*=\s*0;\s*i\s*<\s*defaultColumns\.history;\s*i\+\+\s*\)\s*\{\s*if\s*\(\s*hisVisibility\[i\]\s*\)\s*visibleWidths\.push\(widths\[i\]\);\s*\})"
        his_replacement = r"\1\n                    if (widths.length > defaultColumns.history) visibleWidths.push(widths[defaultColumns.history]);"
        
        content = re.sub(his_pattern, his_replacement, content)
        
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
            
        print(f"Updated {f}")
    except Exception as e:
        print(f"Error on {f}: {e}")
