import glob
import re

files = ['AdvanceApproval.aspx', 'LateApproval.aspx', 'OnDutyApproval.aspx']

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
        
    old_content = content
    
    # Add Rows to header
    if '<div class="stat-card">' in content and 'pag_approval_rows' not in content:
        stat_card_idx = content.find('<div class="stat-card">')
        rows_html = """<div class="d-flex align-items-center gap-3">
                    <div id="pag_approval_rows" style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 8px 16px; height: 100%;">
                        <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                        <select onchange="changeRowsPerPage('approval', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                            <option value="5">5</option>
                            <option value="10" selected>10</option>
                            <option value="25">25</option>
                            <option value="50">50</option>
                        </select>
                    </div>
                    <div class="stat-card">"""
        content = content[:stat_card_idx] + rows_html + content[stat_card_idx + len('<div class="stat-card">'):]
        
        stat_card_end = content.find('</div>\n                    </div>\n                </div>', stat_card_idx)
        if stat_card_end != -1:
            content = content[:stat_card_end + 58] + '\n                </div>' + content[stat_card_end + 58:]

    # Add pag_approval_nav below tableApprovalWrapper
    if 'id="pag_approval_nav"' not in content:
        table_app_wrapper_end = content.find('</asp:Panel>\n                    </ContentTemplate>\n                </asp:UpdatePanel>\n            </div>\n\n            <!-- Approval History Filters -->')
        if table_app_wrapper_end == -1:
            table_app_wrapper_end = content.find('</asp:Panel>\n                    </ContentTemplate>')
        
        if table_app_wrapper_end != -1:
            # We must place it BEFORE the </asp:Panel> of tableApprovalWrapper so it aligns inside? NO!
            # The user wants it "table card kela", meaning bottom of the table card.
            # My previous split placed it right after </table> inside table-responsive or just outside table-responsive but inside card-table.
            # Let's place it right before </asp:Panel> of tableApprovalWrapper!
            table_end = content.find('</table>', content.find('id="tableApproval"'))
            if table_end == -1:
                table_end = content.find('</asp:Repeater>', content.find('id="tableApproval"'))
                if table_end == -1:
                    table_end = content.find('</div>', content.find('id="tableApproval"'))

            nav_html = """
                                    </div>
                                    <div id="pag_approval_nav" style="position: relative; z-index: 10; display: flex; justify-content: flex-end; align-items: center; padding: 12px 24px; border-top: 1px solid #e2e8f0; background: #fff; border-radius: 0 0 12px 12px;">
                                        <div style="display: flex; align-items: center; gap: 16px;">
                                            <button onclick="changePage('approval', -1); return false;" id="btnPrev_approval" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #94a3b8; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-left"></i></button>
                                            <span id="lblPage_approval" style="font-size: 0.95rem; font-weight: 600; color: #0f172a;">1 of 1</span>
                                            <button onclick="changePage('approval', 1); return false;" id="btnNext_approval" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #0f172a; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-right"></i></button>
                                        </div>
                                    </div>
"""
            # Wait, let's just find `</div>\n                                        </asp:Panel>\n`
            pnl_empty = content.find('<asp:Panel ID="pnlEmptyApprovals"')
            if pnl_empty != -1:
                content = content[:pnl_empty] + nav_html + content[pnl_empty:]

    # Add History Rows to accordion
    if 'pag_history_rows' not in content:
        cust_cols_idx = content.find('<div class="customize-cols-container">')
        if cust_cols_idx == -1:
             cust_cols_idx = content.find('<i class="fas fa-chevron-down accordion-icon"></i>')
             
        if cust_cols_idx != -1:
            his_rows_html = """<div style="display:flex; align-items:center; gap:16px;">
                        <div id="pag_history_rows" style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 8px 16px;">
                            <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                            <select onchange="changeRowsPerPage('history', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                                <option value="5">5</option>
                                <option value="10" selected>10</option>
                                <option value="25">25</option>
                                <option value="50">50</option>
                            </select>
                        </div>
                        """
            if '<div class="customize-cols-container">' in content:
                content = content[:cust_cols_idx] + his_rows_html + content[cust_cols_idx + len('<div class="customize-cols-container">'):] + '<div class="customize-cols-container">'
            else:
                content = content[:cust_cols_idx] + his_rows_html + '</div>\n                    ' + content[cust_cols_idx:]
                
    # Add pag_history_nav
    if 'id="pag_history_nav"' not in content:
        pnl_empty_his = content.find('</asp:Panel>\n                            </ContentTemplate>')
        if pnl_empty_his != -1:
            nav_his_html = """
                                    </div>
                                    <div id="pag_history_nav" style="position: relative; z-index: 10; display: flex; justify-content: flex-end; align-items: center; padding: 12px 24px; border-top: 1px solid #e2e8f0; background: #fff; border-radius: 0 0 12px 12px;">
                                        <div style="display: flex; align-items: center; gap: 16px;">
                                            <button onclick="changePage('history', -1); return false;" id="btnPrev_history" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #94a3b8; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-left"></i></button>
                                            <span id="lblPage_history" style="font-size: 0.95rem; font-weight: 600; color: #0f172a;">1 of 1</span>
                                            <button onclick="changePage('history', 1); return false;" id="btnNext_history" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #0f172a; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-right"></i></button>
                                        </div>
                                    </div>
"""
            # Insert right before </asp:Panel> of tableHistoryWrapper
            wrapper_end = content.find('</asp:Panel>', content.find('<asp:Panel ID="tableHistoryWrapper"'))
            if wrapper_end != -1:
                 content = content[:wrapper_end] + nav_his_html + content[wrapper_end:]

    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Updated HTML for {f}')

print('Done HTML Fixes!')
