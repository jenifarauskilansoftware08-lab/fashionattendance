import os
import re

files = [
    "MissedApproval.aspx",
    "PermissionApproval.aspx",
    "TimeChangeApproval.aspx",
    "AdvanceApproval.aspx",
    "LeaveApproval.aspx",
    "OnDutyApproval.aspx",
    "LateApproval.aspx",
    "OTApproval.aspx",
    "HalfDayApproval.aspx",
    "CompOffApproval.aspx"
]

buttons_html = r'''
                                                        <asp:LinkButton ID="btnQuery" runat="server" CssClass="btn-action" style="background:#f0f9ff;color:#0369a1;border:1px solid #e0f2fe;font-size:0.8rem;padding:4px 8px;border-radius:6px;text-decoration:none;" OnClientClick='<%# "return openQueryModal(""" & Eval("RequestNo") & """);" %>' Visible='<%# String.IsNullOrEmpty(Convert.ToString(Eval("QueryReason"))) %>'><i class="fas fa-question-circle"></i> Query</asp:LinkButton>
                                                        <asp:LinkButton ID="btnQueryRaised" runat="server" CssClass="btn-action" style="background:#fdf4ff;color:#86198f;border:1px solid #fae8ff;font-size:0.8rem;padding:4px 8px;border-radius:6px;text-decoration:none;" OnClientClick='<%# "return viewQueryModal(this);" %>' data-reason='<%# HttpUtility.HtmlEncode(Convert.ToString(Eval("QueryReason"))) %>' Visible='<%# Not String.IsNullOrEmpty(Convert.ToString(Eval("QueryReason"))) %>'><i class="fas fa-comment-dots"></i> Query Raised</asp:LinkButton>
'''

modal_html = r'''
    <!-- Query Modal -->
    <div id="queryModal" class="modal-overlay" style="display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.5); z-index:999999; justify-content:center; align-items:center;">
        <div class="modal-content" style="background:white; border-radius:12px; max-width:400px; width:100%; padding:24px; box-shadow:0 10px 25px rgba(0,0,0,0.2);">
            <h4 style="margin-top:0; font-weight:700; color:#0f172a;"><i class="fas fa-question-circle" style="color:#0ea5e9; margin-right:8px;"></i> Raise Query</h4>
            <input type="hidden" id="hfQueryReqNo" />
            <div style="margin-top:16px;">
                <label style="font-size:0.875rem; font-weight:600; color:#475569; display:block; margin-bottom:8px;">Reason / Query Details</label>
                <textarea id="txtQueryReason" class="form-control" rows="4" style="width:100%; border:1px solid #cbd5e1; border-radius:8px; padding:12px; font-size:0.9rem;" placeholder="Type your query here..."></textarea>
            </div>
            <div style="margin-top:24px; display:flex; justify-content:flex-end; gap:12px;">
                <button type="button" class="btn btn-light" style="padding:8px 16px; border-radius:8px; border:1px solid #e2e8f0; font-weight:600; cursor:pointer;" onclick="closeQueryModal()">Cancel</button>
                <button type="button" id="btnSubmitQuery" class="btn btn-primary" style="padding:8px 16px; border-radius:8px; background:#0ea5e9; color:white; border:none; font-weight:600; cursor:pointer;" onclick="submitQuery()">Submit Query</button>
            </div>
        </div>
    </div>
    
    <script>
        function openQueryModal(reqNo) {
            document.getElementById('hfQueryReqNo').value = reqNo;
            document.getElementById('txtQueryReason').value = '';
            document.getElementById('txtQueryReason').disabled = false;
            document.getElementById('btnSubmitQuery').style.display = 'block';
            document.getElementById('queryModal').style.display = 'flex';
            return false;
        }
        
        function viewQueryModal(btnElement) {
            document.getElementById('hfQueryReqNo').value = '';
            document.getElementById('txtQueryReason').value = btnElement.getAttribute('data-reason') || '';
            document.getElementById('txtQueryReason').disabled = true;
            document.getElementById('btnSubmitQuery').style.display = 'none';
            document.getElementById('queryModal').style.display = 'flex';
            return false;
        }
        
        function closeQueryModal() {
            document.getElementById('queryModal').style.display = 'none';
        }
        
        function submitQuery() {
            var reqNo = document.getElementById('hfQueryReqNo').value;
            var reason = document.getElementById('txtQueryReason').value.trim();
            if(!reason) {
                alert('Please enter a query reason.');
                return;
            }
            
            var btn = document.getElementById('btnSubmitQuery');
            btn.innerText = 'Saving...';
            btn.disabled = true;
            
            fetch('SetQuery.ashx?reqNo=' + encodeURIComponent(reqNo) + '&reason=' + encodeURIComponent(reason))
                .then(function(r) { return r.json(); })
                .then(function(data) {
                    if(data.ok) {
                        window.location.reload();
                    } else {
                        alert('Error: ' + data.error);
                        btn.innerText = 'Submit Query';
                        btn.disabled = false;
                    }
                })
                .catch(function(err) {
                    alert('Network error.');
                    btn.innerText = 'Submit Query';
                    btn.disabled = false;
                });
        }
    </script>
'''

for fname in files:
    if not os.path.exists(fname): 
        print("Skipping", fname)
        continue
    content = open(fname, 'r', encoding='utf-8').read()
    
    if 'btnQuery' not in content:
        content = re.sub(r'(<asp:LinkButton\s+[^>]*\b(?:id|ID)="btnRejectDirect"[^>]*>.*?</asp:LinkButton>)', r'\1' + buttons_html, content, flags=re.DOTALL | re.IGNORECASE)
        content = re.sub(r'(<asp:LinkButton\s+[^>]*\b(?:id|ID)="btnReject"[^>]*>.*?</asp:LinkButton>)', r'\1' + buttons_html, content, flags=re.DOTALL | re.IGNORECASE)
        
    if 'id="queryModal"' not in content:
        last_idx = content.rfind('</asp:Content>')
        if last_idx != -1:
            content = content[:last_idx] + modal_html + '\n' + content[last_idx:]
            
    open(fname, 'w', encoding='utf-8').write(content)
    print("Updated", fname)

print("Done")
