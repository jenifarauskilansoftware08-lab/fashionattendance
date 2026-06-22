import re

with open('PayrollGeneration.aspx.vb', 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Add Properties
properties = """    Public TotalGrossPay As Decimal = 0
    Public TotalNetPay As Decimal = 0

    ' Class to hold payroll row data"""
content = content.replace("' Class to hold payroll row data", properties)

# 2. Reset in BindPayrollData
reset_code = """    Private Sub BindPayrollData()
        TotalGrossPay = 0
        TotalNetPay = 0
        ' Initialize data from database"""
content = content.replace("    Private Sub BindPayrollData()\n        ' Initialize data from database", reset_code)

# 3. Accumulate in BindPayrollData
accumulate = """            }

            TotalGrossPay += row.GrossPay
            TotalNetPay += row.NetSalary
            payrollList.Add(row)"""
content = content.replace("            }\n\n            payrollList.Add(row)", accumulate)

with open('PayrollGeneration.aspx.vb', 'w', encoding='utf-8') as f:
    f.write(content)


with open('PayrollGeneration.aspx', 'r', encoding='utf-8') as f:
    content = f.read()

footer = """                                  </ItemTemplate>
                                  <FooterTemplate>
                                      <%# GetNoRecordsRow() %>
                                      <% If TotalGrossPay > 0 Then %>
                                      <tr style="background-color: #f8fafc; font-weight: bold; border-top: 2px solid #e2e8f0; border-bottom: 2px solid #e2e8f0;">
                                          <td colspan="6" style="text-align: right; padding: 15px; font-size: 1rem; color: #0f172a; border-right: 1px solid #e2e8f0;">GRAND TOTAL:</td>
                                          <td style="text-align: right; font-size: 1.05rem; color: #0f172a; padding: 15px;">&#8377;<%= TotalGrossPay.ToString("N2") %></td>
                                          <td colspan="7" style="border-left: 1px solid #e2e8f0; border-right: 1px solid #e2e8f0;"></td>
                                          <td style="text-align: right; font-size: 1.15rem; color: #059669; font-weight: 800; padding: 15px;">&#8377;<%= TotalNetPay.ToString("N2") %></td>
                                          <td></td>
                                      </tr>
                                      <% End If %>
                                  </FooterTemplate>"""

content = re.sub(r'</ItemTemplate>\s*<FooterTemplate>\s*<%\# GetNoRecordsRow\(\) %>\s*</FooterTemplate>', footer, content)

with open('PayrollGeneration.aspx', 'w', encoding='utf-8') as f:
    f.write(content)

print("Injected Grand Total successfully!")
