import re

# Update WorkReportLedger.aspx
file_path = 'WorkReportLedger.aspx'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

new_card_html = '''<asp:LinkButton ID="btnTotalStaff" runat="server" OnClick="btnTotalStaff_Click" style="text-decoration:none; display:block;">
                        <div class="stat-item" style="background: #f8fafc; border: 1px solid #cbd5e1; padding: 8px 16px; border-radius: 12px; text-align: center; min-width: 100px; cursor: pointer; transition: transform 0.2s;">
                            <div style="font-size: 0.65rem; font-weight: 800; color: #475569; text-transform: uppercase;">Total Staff</div>
                            <asp:Label ID="lblTotalStaff" runat="server" Text="0" style="font-size: 1.25rem; font-weight: 800; color: #334155;"></asp:Label>
                        </div>
                    </asp:LinkButton>
                    '''

# Insert right before btnPresents
content = content.replace(
    '<asp:LinkButton ID="btnPresents" runat="server" OnClick="btnPresents_Click"',
    new_card_html + '<asp:LinkButton ID="btnPresents" runat="server" OnClick="btnPresents_Click"'
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)


# Update WorkReportLedger.aspx.vb
file_path2 = 'WorkReportLedger.aspx.vb'
with open(file_path2, 'r', encoding='utf-8') as f:
    content2 = f.read()

# 1. Update BindGrid to set lblTotalStaff
content2 = content2.replace(
    'lblPresents.Text = presentsCount.ToString()',
    'lblTotalStaff.Text = validEmpIds.Count.ToString()\n        lblPresents.Text = presentsCount.ToString()'
)

# 2. Add btnTotalStaff_Click method right before btnPresents_Click
new_method = '''
    Protected Sub btnTotalStaff_Click(sender As Object, e As EventArgs)
        BindGrid()
        Dim allEmps = EmployeeHelper.Load(True)

        Dim branchFilter = ddlBranch.SelectedValue
        Dim desigFilter = ddlDesignation.SelectedValue
        Dim deptFilter = ddlDepartment.SelectedValue
        Dim empName = txtSearchName.Text.Trim()

        If branchFilter <> "All Branches" Then
            allEmps = allEmps.Where(Function(em) em.Branch = branchFilter).ToList()
        End If
        If desigFilter <> "All Designations" Then
            allEmps = allEmps.Where(Function(em) em.Designation = desigFilter).ToList()
        End If
        If deptFilter <> "All Departments" Then
            allEmps = allEmps.Where(Function(em) em.Department = deptFilter).ToList()
        End If
        If Not String.IsNullOrEmpty(empName) Then
            allEmps = allEmps.Where(Function(em) em.Name IsNot Nothing AndAlso em.Name.IndexOf(empName, StringComparison.OrdinalIgnoreCase) >= 0).ToList()
        End If

        Dim staffList = allEmps.Select(Function(p) New With {
            .Name = p.Name,
            .Branch = p.Branch
        }).OrderBy(Function(p) p.Name).ToList()

        ConfigureStatsModal("Total Staff", "fas fa-users", "#475569", "Staff List:", "No staff found.")
        ShowStatsModal(staffList)
    End Sub

'''

content2 = content2.replace(
    'Protected Sub btnPresents_Click(sender As Object, e As EventArgs)',
    new_method + 'Protected Sub btnPresents_Click(sender As Object, e As EventArgs)'
)

with open(file_path2, 'w', encoding='utf-8') as f:
    f.write(content2)

print("Added Total Staff card!")
