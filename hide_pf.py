import re

with open('empPayroll.aspx', 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Hide the gear menu options for ESI and PF
content = re.sub(r'(<label class="customize-option">\s*<input type="checkbox"[^>]*onchange="toggleColVisibility\(10, this\.checked\)"[^>]*>\s*<span>ESI</span>\s*</label>)', r'<!-- \1 -->', content)
content = re.sub(r'(<label class="customize-option">\s*<input type="checkbox"[^>]*onchange="toggleColVisibility\(11, this\.checked\)"[^>]*>\s*<span>PF</span>\s*</label>)', r'<!-- \1 -->', content)

# 2. Hide the TH for ESI and PF
content = re.sub(r'(<th id="th_col_10".*?</th>)', r'<th id="th_col_10" style="display:none;" data-hidden="true"></th>', content, flags=re.DOTALL)
content = re.sub(r'(<th id="th_col_11".*?</th>)', r'<th id="th_col_11" style="display:none;" data-hidden="true"></th>', content, flags=re.DOTALL)

# 3. Hide the TD for ESI and PF
content = re.sub(r'(<td class="text-danger text-center border-start">\s*<%.*?ESIEnabled.*?\s*</td>)', r'<td class="text-danger text-center border-start" style="display:none;" data-hidden="true"></td>', content, flags=re.DOTALL)
content = re.sub(r'(<td class="text-danger text-center">\s*<%.*?PFEnabled.*?\s*</td>)', r'<td class="text-danger text-center" style="display:none;" data-hidden="true"></td>', content, flags=re.DOTALL)

# 4. Update Deductions colspan to 3
content = content.replace('<th colspan="5" id="th_deductions"', '<th colspan="3" id="th_deductions"')

# 5. Hide ESI and PF from the payslip modal
# <tr>
#     <td>OT Pay</td>
#     <td class="text-right">&#8377;<span id="slipOt"></span></td>
#     <td>ESI</td>
#     <td class="text-right"><span id="slipEsi"></span></td>
# </tr>
content = content.replace('<td>ESI</td>', '<td style="display:none;">ESI</td>')
content = content.replace('<td class="text-right"><span id="slipEsi"></span></td>', '<td class="text-right" style="display:none;"><span id="slipEsi"></span></td>')

content = content.replace('<td>PF</td>', '<td style="display:none;">PF</td>')
content = content.replace('<td class="text-right"><span id="slipPf"></span></td>', '<td class="text-right" style="display:none;"><span id="slipPf"></span></td>')

with open('empPayroll.aspx', 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated empPayroll.aspx")
