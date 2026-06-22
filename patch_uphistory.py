import os
import re

files = [
    'HalfDayApproval.aspx',
    'CompOffApproval.aspx'
]

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
        
    if '<asp:UpdatePanel ID="upHistory"' not in content:
        # We find the start of history-accordion
        start_pattern = r'(<div class="history-accordion open" id="historyAccordion">)'
        start_replace = r'<asp:UpdatePanel ID="upHistory" runat="server" UpdateMode="Conditional">\n                <ContentTemplate>\n            \1'
        
        # We need to find the end of history-accordion. It ends with:
        # </asp:Panel>
        # </div>
        # </div>
        
        # We can do this using string matching.
        # Find index of start
        start_idx = content.find('<div class="history-accordion open" id="historyAccordion">')
        if start_idx != -1:
            # find end index
            # search for the last </div> before <div id="overlay" or <asp:UpdatePanel ID="upModal"
            end_search = content.find('<asp:UpdatePanel ID="upModal"', start_idx)
            if end_search == -1:
                end_search = content.find('<div id="overlay"', start_idx)
                
            if end_search != -1:
                # The closing tags for history accordion are a bit before end_search
                # Let's just find the last </div> before end_search
                sub = content[:end_search]
                last_div = sub.rfind('</div>')
                # Wait, better to just replace the first `<div class="history-accordion open"`
                # And then we can find the matching `</div>` for that div.
                # Since we know the structure, it ends before the next major section.
                # Let's count divs.
                
                div_count = 0
                i = start_idx
                end_idx = -1
                while i < len(content):
                    if content[i:i+4] == '<div':
                        div_count += 1
                    elif content[i:i+6] == '</div>':
                        div_count -= 1
                        if div_count == 0:
                            end_idx = i + 6
                            break
                    i += 1
                
                if end_idx != -1:
                    new_content = content[:start_idx] + '<asp:UpdatePanel ID="upHistory" runat="server" UpdateMode="Conditional">\n<ContentTemplate>\n' + \
                                  content[start_idx:end_idx] + '\n</ContentTemplate>\n</asp:UpdatePanel>\n' + content[end_idx:]
                    with open(f, 'w', encoding='utf-8') as fw:
                        fw.write(new_content)
                    print(f"Patched {f}")
