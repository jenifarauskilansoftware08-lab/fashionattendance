import re

file_path = 'WorkReportLedger.aspx'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

old_rpt = '''<asp:Repeater ID="rptMissingReports" runat="server">
                                <HeaderTemplate>
                                    <table style="width:100%; border-collapse:collapse;">
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <tr>
                                        <td style="padding:10px 0; border-bottom:1px solid #f1f5f9; font-weight:600; color:#1e293b;">
                                            <%# Eval("Name") %>
                                        </td>
                                        <td style="padding:10px 0; border-bottom:1px solid #f1f5f9; color:#64748b; font-size:0.8rem; text-align:right;">
                                            <%# Eval("Branch") %>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                                <FooterTemplate>
                                    </table>
                                </FooterTemplate>
                            </asp:Repeater>'''

new_rpt = '''<asp:Repeater ID="rptMissingReports" runat="server">
                                <HeaderTemplate>
                                    <table style="width:100%; border-collapse:collapse; font-size:0.85rem;">
                                        <thead>
                                            <tr style="border-bottom: 2px solid #e2e8f0; color: #64748b; text-align: left;">
                                                <th style="padding: 10px; font-weight: 700; white-space: nowrap;">EMP NO</th>
                                                <th style="padding: 10px; font-weight: 700; white-space: nowrap;">NAME</th>
                                                <th style="padding: 10px; font-weight: 700; white-space: nowrap;">DESIGNATION</th>
                                                <th style="padding: 10px; font-weight: 700; white-space: nowrap;">DEPT</th>
                                                <th style="padding: 10px; font-weight: 700; white-space: nowrap;">BRANCH</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <tr style="border-bottom: 1px solid #f1f5f9;">
                                        <td style="padding: 10px; font-weight: 600; color: #475569; white-space: nowrap;"><%# Eval("EmpNo") %></td>
                                        <td style="padding: 10px; font-weight: 600; color: #1e293b; white-space: nowrap;"><%# Eval("Name") %></td>
                                        <td style="padding: 10px; color: #64748b; white-space: nowrap;"><%# Eval("Designation") %></td>
                                        <td style="padding: 10px; color: #64748b; white-space: nowrap;"><%# Eval("Dept") %></td>
                                        <td style="padding: 10px; color: #64748b; white-space: nowrap;"><%# Eval("Branch") %></td>
                                    </tr>
                                </ItemTemplate>
                                <FooterTemplate>
                                        </tbody>
                                    </table>
                                </FooterTemplate>
                            </asp:Repeater>'''

# Also increase width of modal so the table fits
content = content.replace('width: 500px;', 'width: 750px;')
content = content.replace(old_rpt, new_rpt)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated Repeater in ASPX")
