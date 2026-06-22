with open('empOTLedger.aspx', 'rb') as f:
    content = f.read().decode('utf-8')

old1 = '                <div class="d-flex align-items-center gap-3">\r\n                    <div class="d-flex gap-2">\r\n                        <button class="btn btn-sm bg-white shadow-sm border border-light px-3 py-2 rounded-3"><i class="fas fa-chevron-left small text-muted"></i></button>\r\n'
new1 = '                <asp:Panel ID="pnlPager" runat="server">\r\n                    <div class="custom-pager d-flex align-items-center gap-2">\r\n'
content = content.replace(old1, new1, 1)

old2 = '                    </div>\r\n                </div>\r\n            </div>\r\n        </div>\n        </ContentTemplate>'
new2 = '                    </div>\r\n                </asp:Panel>\r\n            </div>\r\n        </div>\n        </ContentTemplate>'
content = content.replace(old2, new2, 1)

with open('empOTLedger.aspx', 'wb') as f:
    f.write(content.encode('utf-8'))
print('Done')
