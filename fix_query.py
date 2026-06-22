import glob
import re

for file in glob.glob('*Approval.aspx'):
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # Step 1: Update openQueryModal JavaScript function
    new_open_query_modal = """        function openQueryModal(reqNo, btnElement) {
            document.getElementById('hfQueryReqNo').value = reqNo;
            var rawReason = btnElement ? (btnElement.getAttribute('data-reason') || '') : '';
            var reasonText = rawReason;
            var timeText = '';
            
            if (rawReason.indexOf('|||') > -1) {
                var parts = rawReason.split('|||');
                reasonText = parts[0];
                timeText = parts[1];
            }
            
            document.getElementById('txtQueryReason').value = reasonText;
            document.getElementById('txtQueryReason').disabled = false;
            document.getElementById('txtQueryReason').placeholder = 'Type your query here...';
            
            // Header
            document.getElementById('lblQueryModalTitle').innerHTML = '<i class="fas fa-question-circle" style="color:#0ea5e9; margin-right:8px;"></i> Raise Query';
            
            // Show time info if exists
            var timeDiv = document.getElementById('divQueryTime');
            var timeSpan = document.getElementById('lblQueryTime');
            if (timeText && timeDiv && timeSpan) {
                timeSpan.innerText = timeText;
                timeDiv.style.display = 'block';
            } else if (timeDiv) {
                timeDiv.style.display = 'none';
            }
            
            // Buttons
            document.getElementById('btnSubmitQuery').style.display = 'block';
            
            var modal = document.getElementById('queryModal');
            modal.style.display = 'flex';
            setTimeout(function() {
                modal.classList.add('show');
            }, 10);
            return false;
        }"""
        
    pattern_open = r'function openQueryModal\(reqNo\) \{.*?return false;\s*\}'
    content = re.sub(pattern_open, new_open_query_modal, content, flags=re.DOTALL)
    
    # Step 2: Remove viewQueryModal
    pattern_view = r'function viewQueryModal\(btnElement\) \{.*?return false;\s*\}'
    content = re.sub(pattern_view, '', content, flags=re.DOTALL)
    
    # Step 3: Replace the two buttons with one
    def replace_buttons(match):
        btnQuery_html = match.group(0)
        
        # We look for something like Eval("RequestNo") or Eval("Id")
        eval_expr = 'Eval("RequestNo")'
        eval_match = re.search(r'(Eval\("[^"]+"\))', btnQuery_html)
        if eval_match:
            eval_expr = eval_match.group(1)
            
        new_btn = '<asp:LinkButton ID="btnQuery" runat="server" CssClass="btn-action" style="background:#f0f9ff;color:#0369a1;border:1px solid #e0f2fe;font-size:0.8rem;padding:4px 8px;border-radius:6px;text-decoration:none;" OnClientClick=\'<%# "return openQueryModal(""" & ' + eval_expr + ' & """, this);" %>\' data-reason=\'<%# HttpUtility.HtmlEncode(GetQueryReason(Container.DataItem)) %>\'><i class="fas fa-question-circle"></i> Query</asp:LinkButton>'
        return new_btn
    
    pattern_btns = r'<asp:LinkButton ID="btnQuery"[^>]*?>.*?</asp:LinkButton>\s*<asp:LinkButton ID="btnQueryRaised"[^>]*?>.*?</asp:LinkButton>'
    content = re.sub(pattern_btns, replace_buttons, content, flags=re.DOTALL)
    
    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)
        
    print(f"Updated {file}")
