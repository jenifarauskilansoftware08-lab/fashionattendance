import os
import re

files = [
    'LeaveApproval.aspx',
    'PermissionApproval.aspx',
    'HalfDayApproval.aspx',
    'CompOffApproval.aspx',
    'OnDutyApproval.aspx',
    'MissedApproval.aspx',
    'LateApproval.aspx',
    'AdvanceApproval.aspx',
    'OTApproval.aspx',
    'TimeChangeApproval.aspx'
]

for f in files:
    if not os.path.exists(f):
        continue
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
        
    # We need to find pag_history_nav and move it inside the accordion-content, just after card-table.
    
    # 1. Extract pag_history_nav
    # It looks like:
    # <div id="pag_history_nav" style="position: relative; z-index: 10; display: flex; justify-content: flex-end; align-items: center; padding: 12px 0; margin-top: 10px;  background: transparent; border: none;">
    #     <div style="display: flex; align-items: center; gap: 16px;">
    #         <button ... id="btnPrev_history" ...>
    #         <span id="lblPage_history" ...>
    #         <button ... id="btnNext_history" ...>
    #     </div>
    # </div>
    
    match = re.search(r'(<div id="pag_history_nav".*?</div>\s*</div>)', content, re.DOTALL)
    if not match:
        continue
        
    nav_block = match.group(1)
    
    # Remove it from its current location
    content = content.replace(nav_block, '')
    
    # 2. Insert it just after the end of card-table inside accordion-content
    # The card-table ends with:
    #                                 </asp:Panel>
    #                             </ContentTemplate>
    #                         </asp:UpdatePanel>
    #                     </div>
    # (Here we want to insert it)
    #                 </div>
    #             </div>
    
    # Let's find:
    #                             </ContentTemplate>\s*</asp:UpdatePanel>\s*</div>
    
    # Wait, the structure inside accordion-content is:
    #                     <div class="card-table" style="border: none; box-shadow: none; border-radius: 0;">
    #                         <asp:UpdatePanel ID="upHistory" ...>
    #                             <ContentTemplate>
    #                                 ...
    #                             </ContentTemplate>
    #                         </asp:UpdatePanel>
    #                     </div>
    #                 </div> <!-- closes accordion-content -->
    #             </div> <!-- closes history-accordion -->
    
    # Let's replace:
    #                         </asp:UpdatePanel>
    #                     </div>
    #                 </div>
    #             </div>
    
    insert_pattern = r'(</asp:UpdatePanel>\s*</div>)(\s*</div>\s*</div>)'
    
    new_content = re.sub(insert_pattern, r'\1\n' + nav_block + r'\2', content, count=1)
    
    with open(f, 'w', encoding='utf-8') as file:
        file.write(new_content)
        
print("Moved history nav into accordion-content.")
