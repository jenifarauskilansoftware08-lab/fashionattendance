import re

with open('CompOffApproval.aspx', 'r', encoding='utf-8') as f:
    content = f.read()

# Replace tableApproval structure
new_table_approval = """<table id="tableApproval" class="table-custom">
                                            <thead>
                                                <tr>
                                                    <th id="th_app_0"><div class="col-filter-container"><span>Req No</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppReq')"></i><div id="filterAppReq" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="0" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" /></div></div></th>
                                                    <th id="th_app_1"><div class="col-filter-container"><span>Employee</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppEmp')"></i><div id="filterAppEmp" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="1" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" /></div></div></th>
                                                    <th id="th_app_2"><div class="col-filter-container"><span>Date</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppDate')"></i><div id="filterAppDate" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="2" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" /></div></div></th>
                                                    <th id="th_app_3"><div class="col-filter-container"><span>Reason</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppReason')"></i><div id="filterAppReason" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="3" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" /></div></div></th>
                                                    <th id="th_app_4"><div class="col-filter-container"><span>Shift/Notes</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppShift')"></i><div id="filterAppShift" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="4" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" /></div></div></th>
                                                    <th id="th_app_5"><div class="col-filter-container"><span>Requested On</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppReqOn')"></i><div id="filterAppReqOn" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="5" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" /></div></div></th>
                                                    <th id="th_app_6" style="text-align: right;">
                                                        <div class="col-filter-container" style="justify-content: flex-end;">
                                                            <span>Action</span>
                                                            <i class="fas fa-cog filter-trigger" onclick="toggleCustomizeMenu(event, 'customizeAppMenu')"></i>
                                                            <div id="customizeAppMenu" class="filter-dropdown pull-right" onclick="event.stopPropagation()">
                                                                <div class="dropdown-header-title">Customize Columns</div>
                                                                <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_app_0" checked onclick="toggleColVisibility('approval', 0, this.checked)" /><label for="chk_app_0">Req No</label></div>
                                                                <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_app_1" checked onclick="toggleColVisibility('approval', 1, this.checked)" /><label for="chk_app_1">Employee</label></div>
                                                                <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_app_2" checked onclick="toggleColVisibility('approval', 2, this.checked)" /><label for="chk_app_2">Date</label></div>
                                                                <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_app_3" checked onclick="toggleColVisibility('approval', 3, this.checked)" /><label for="chk_app_3">Reason</label></div>
                                                                <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_app_4" checked onclick="toggleColVisibility('approval', 4, this.checked)" /><label for="chk_app_4">Shift/Notes</label></div>
                                                                <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_app_5" checked onclick="toggleColVisibility('approval', 5, this.checked)" /><label for="chk_app_5">Requested On</label></div>
                                                                <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_app_6" checked onclick="toggleColVisibility('approval', 6, this.checked)" /><label for="chk_app_6">Action</label></div>
                                                            </div>
                                                        </div>
                                                    </th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <asp:Repeater ID="rpApprovals" runat="server" OnItemCommand="Repeater_ItemCommand">
                                                    <ItemTemplate>
                                                        <tr>
                                                            <td>
                                                                <asp:LinkButton ID="lnkShowDetails" runat="server" CssClass="badge-req" CommandName="ShowModal" CommandArgument='<%# Eval("RequestNo") %>'>
                                                                    <%# Eval("RequestNo") %>
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td>
                                                                <div class="emp-cell">
                                                                    <div class="avatar">
                                                                        <%# GetAvatarHtml(Eval("PhotoPath"), Eval("EmployeeName")) %>
                                                                    </div>
                                                                    <div>
                                                                        <div class="emp-name"><%# Eval("EmployeeName") %></div>
                                                                        <div class="emp-id"><%# Eval("EmployeeId") %> | <%# Eval("Branch") %></div>
                                                                    </div>
                                                                </div>
                                                            </td>
                                                            <td><span style="font-weight:600;"><%# Eval("Duration") %></span></td>
                                                            <td><span><%# Eval("Reason") %></span></td>
                                                            <td><span style="font-size:0.85rem;"><%# Eval("Details") %></span></td>
                                                            <td><span style="font-size:0.85rem; color:#64748b;"><%# Eval("RequestDateTime") %></span></td>
                                                            <td>
                                                                <div class="action-buttons-wrapper">
                                                                    <asp:PlaceHolder ID="phButtons" runat="server" Visible='<%# Eval("UserStatus").ToString() = "Pending" %>'>
                                                                        <asp:LinkButton ID="btnApproveDirect" runat="server" CssClass="btn-action btn-approve" CommandName="ApproveReq" CommandArgument='<%# Eval("RequestNo") %>' CausesValidation="false">
                                                                            <i class="fas fa-check"></i> Approve
                                                                        </asp:LinkButton>
                                                                        <asp:LinkButton ID="btnRejectDirect" runat="server" CssClass="btn-action btn-reject" CommandName="RejectReq" CommandArgument='<%# Eval("RequestNo") %>' CausesValidation="false" OnClientClick="return confirm('Are you sure you want to reject this request?');">
                                                                            <i class="fas fa-times"></i> Reject
                                                                        </asp:LinkButton>
                                                                        <asp:LinkButton ID="btnDeleteDirect" runat="server" CssClass="btn-action" Style="background:#fef2f2; color:#ef4444; border:1px solid #fee2e2;" CommandName="DeleteReq" CommandArgument='<%# Eval("RequestNo") %>' CausesValidation="false" Visible='<%# Convert.ToBoolean(Eval("IsDeletable")) %>' OnClientClick="return confirm('Are you sure you want to delete this request?');">
                                                                            <i class="fas fa-trash-alt"></i> Delete
                                                                        </asp:LinkButton>
                                                                    </asp:PlaceHolder>
                                                                    <asp:PlaceHolder ID="phStatus" runat="server" Visible='<%# Eval("UserStatus").ToString() <> "Pending" %>'>
                                                                        <div class='status-badge status-<%# Eval("UserStatus").ToString().ToLower().Replace(" ", "-") %>'>
                                                                            <i class='fas <%# If(Eval("UserStatus").ToString() = "Approved", "fa-check-circle", If(Eval("UserStatus").ToString().Contains("Waiting"), "fa-clock", "fa-times-circle")) %>'></i>
                                                                            <%# Eval("UserStatus") %>
                                                                        </div>
                                                                    </asp:PlaceHolder>
                                                                </div>
                                                            </td>
                                                        </tr>
                                                    </ItemTemplate>
                                                </asp:Repeater>
                                            </tbody>
                                        </table>"""

pattern_approval = re.compile(r'<div id="tableApproval" class="card-table-wrapper">.*?</asp:Repeater>', re.DOTALL)
content = pattern_approval.sub(new_table_approval, content)

# History table structure
new_table_history = """<table id="tableHistory" class="table-custom">
                                                    <thead>
                                                        <tr>
                                                            <th id="th_hist_0"><div class="col-filter-container"><span>Req No</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistReq')"></i><div id="filterHistReq" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="0" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_1"><div class="col-filter-container"><span>Employee</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistEmp')"></i><div id="filterHistEmp" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="1" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_2"><div class="col-filter-container"><span>Date</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistDate')"></i><div id="filterHistDate" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="2" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_3"><div class="col-filter-container"><span>Reason</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistReason')"></i><div id="filterHistReason" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="3" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_4"><div class="col-filter-container"><span>Status</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistStatus')"></i><div id="filterHistStatus" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="4" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_5"><div class="col-filter-container"><span>Processed By</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistProcessed')"></i><div id="filterHistProcessed" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="5" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_6" style="text-align: right;">
                                                                <div class="col-filter-container" style="justify-content: flex-end;">
                                                                    <span>Action</span>
                                                                    <i class="fas fa-cog filter-trigger" onclick="toggleCustomizeMenu(event, 'customizeHistMenu')"></i>
                                                                    <div id="customizeHistMenu" class="filter-dropdown pull-right" onclick="event.stopPropagation()">
                                                                        <div class="dropdown-header-title">Customize Columns</div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_0" checked onclick="toggleColVisibility('history', 0, this.checked)" /><label for="chk_hist_0">Req No</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_1" checked onclick="toggleColVisibility('history', 1, this.checked)" /><label for="chk_hist_1">Employee</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_2" checked onclick="toggleColVisibility('history', 2, this.checked)" /><label for="chk_hist_2">Date</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_3" checked onclick="toggleColVisibility('history', 3, this.checked)" /><label for="chk_hist_3">Reason</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_4" checked onclick="toggleColVisibility('history', 4, this.checked)" /><label for="chk_hist_4">Status</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_5" checked onclick="toggleColVisibility('history', 5, this.checked)" /><label for="chk_hist_5">Processed By</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_6" checked onclick="toggleColVisibility('history', 6, this.checked)" /><label for="chk_hist_6">Action</label></div>
                                                                    </div>
                                                                </div>
                                                            </th>
                                                        </tr>
                                                    </thead>
                                                    <tbody>"""

pattern_history = re.compile(r'<div id="tableHistory" class="card-table-wrapper">.*?<div class="table-body">', re.DOTALL)
content = pattern_history.sub(new_table_history, content)

new_history_item = """<tr>
                                                            <td><span class="badge-req"><%# Eval("RequestNo") %></span></td>
                                                            <td><span style="font-weight:600;"><%# Eval("EmployeeName") %></span></td>
                                                            <td><span><%# Eval("Duration") %></span></td>
                                                            <td><span><%# Eval("Reason") %></span></td>
                                                            <td>
                                                                <div class='status-badge status-<%# Eval("UserStatus").ToString().ToLower().Replace(" ", "-") %>'>
                                                                    <i class='fas <%# If(Eval("UserStatus").ToString() = "Approved", "fa-check-circle", If(Eval("UserStatus").ToString().Contains("Waiting"), "fa-clock", "fa-times-circle")) %>'></i>
                                                                    <%# Eval("UserStatus") %>
                                                                </div>
                                                            </td>
                                                            <td>
                                                                <div>
                                                                    <div style="font-size: 0.85rem; color:#0f172a; font-weight:600;"><%# Eval("ProcessedBy") %></div>
                                                                    <div style="font-size: 0.75rem; color:#64748b;"><%# Eval("ProcessedAt") %></div>
                                                                </div>
                                                            </td>
                                                            <td>
                                                                <div class="action-buttons-wrapper">
                                                                    <asp:LinkButton ID="btnShowHistoryModal" runat="server" CommandName="ShowHistoryModal" CommandArgument='<%# Eval("RequestNo") %>' CssClass="btn-action btn-view-history">
                                                                        <i class="fas fa-eye"></i> View
                                                                    </asp:LinkButton>
                                                                </div>
                                                            </td>
                                                        </tr>"""

pattern_history_item = re.compile(r'<div class="inventory-row history-row history-grid".*?</div>\s*</div>\s*</div>', re.DOTALL)
content = pattern_history_item.sub(new_history_item, content)

new_history_footer = """</tbody>
                                                </table>"""
pattern_history_footer = re.compile(r'</div>\s*</div>\s*</FooterTemplate>', re.DOTALL)
content = pattern_history_footer.sub(new_history_footer + r'\n                                        </FooterTemplate>', content)

# Clean up closing tags for tableApprovalWrapper
pattern_cleanup = re.compile(r'</asp:Repeater>\s*<asp:Panel ID="pnlEmptyApprovals"(.*?)</asp:Panel>\s*</div>\s*</div>', re.DOTALL)
content = pattern_cleanup.sub(r'</asp:Repeater>\n                                </div>\n                                <asp:Panel ID="pnlEmptyApprovals"\1</asp:Panel>', content)

with open('CompOffApproval.aspx', 'w', encoding='utf-8') as f:
    f.write(content)
