import re

with open('PayrollGeneration.aspx', 'r', encoding='utf-8') as f:
    content = f.read()

old_footer = """                                      <tr style="background-color: #f8fafc; font-weight: bold; border-top: 2px solid #e2e8f0; border-bottom: 2px solid #e2e8f0;">
                                          <td colspan="6" style="text-align: right; padding: 15px; font-size: 1rem; color: #0f172a; border-right: 1px solid #e2e8f0;">GROSS TOTAL:</td>
                                          <td style="text-align: right; font-size: 1.05rem; color: #0f172a; padding: 15px;">&#8377;<%= TotalGrossPay.ToString("N2") %></td>
                                          <td colspan="6" style="border-left: 1px solid #e2e8f0; border-right: none;"></td>
                                          <td style="text-align: right; padding: 15px; font-size: 1rem; color: #0f172a; border-left: none; border-right: 1px solid #e2e8f0;">NET TOTAL:</td>
                                          <td style="text-align: right; font-size: 1.15rem; color: #059669; font-weight: 800; padding: 15px;">&#8377;<%= TotalNetPay.ToString("N2") %></td>
                                          <td></td>
                                      </tr>"""

new_footer = """                                      <tr style="background-color: #f8fafc; font-weight: bold; border-top: 2px solid #e2e8f0; border-bottom: 2px solid #e2e8f0;">
                                          <td colspan="5" style="border-right: none;"></td>
                                          <td style="text-align: right; padding: 15px; font-size: 1rem; color: #0f172a; border-right: 1px solid #e2e8f0; border-left: none; white-space: nowrap;">GROSS TOTAL:</td>
                                          <td style="text-align: right; font-size: 1.05rem; color: #0f172a; padding: 15px; white-space: nowrap;">&#8377;<%= TotalGrossPay.ToString("N2") %></td>
                                          <td colspan="6" style="border-left: 1px solid #e2e8f0; border-right: none;"></td>
                                          <td style="text-align: right; padding: 15px; font-size: 1rem; color: #0f172a; border-left: none; border-right: 1px solid #e2e8f0; white-space: nowrap;">NET TOTAL:</td>
                                          <td style="text-align: right; font-size: 1.15rem; color: #059669; font-weight: 800; padding: 15px; white-space: nowrap;">&#8377;<%= TotalNetPay.ToString("N2") %></td>
                                          <td></td>
                                      </tr>"""

content = content.replace(old_footer, new_footer)
    
with open('PayrollGeneration.aspx', 'w', encoding='utf-8') as f:
    f.write(content)

print("Fixed Totals!")
