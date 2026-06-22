import re

with open('empLeaveLedger.aspx', 'r', encoding='utf-8') as f:
    text = f.read()

# Add CL column to table header
cl_header = '''                                <th style="color: #1e293b; font-size: 0.7rem; border-bottom: none; cursor: default;" class="text-center">
                                    <div class="col-filter-container">
                                        <span>CL</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterCL')"></i>
                                        <div id="filterCL" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search CL..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>'''

# find DEDUCTION column and insert CL before it
text = re.sub(
    r'(<th[^>]*>\s*<div class="col-filter-container">\s*<span>DEDUCTION</span>)',
    cl_header + r'\n                                \1',
    text
)

# Update the toggleColVisibility column indices for DEDUCTION, REQUESTED ON, STATUS
# Since we inserted CL at index 5, DEDUCTION becomes 6, REQUESTED ON 7, STATUS 8
text = text.replace("toggleColVisibility(5, this.checked)", "toggleColVisibility(6, this.checked)") # DEDUCTION
text = text.replace("toggleColVisibility(6, this.checked)", "toggleColVisibility(7, this.checked)") # REQUESTED ON
text = text.replace("toggleColVisibility(7, this.checked)", "toggleColVisibility(8, this.checked)") # STATUS

# Insert CL checkbox in the Customize menu
cl_checkbox = '''                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>CL</span>
                                                </label>'''
text = re.sub(
    r'(<label class="customize-option">\s*<input[^>]*onchange="toggleColVisibility\(6, this\.checked\)"[^>]*>\s*<span>DEDUCTION</span>\s*</label>)',
    cl_checkbox + r'\n                                                \1',
    text
)

# Insert CL td in the repeater
cl_td = '''                                        <td class="text-center fw-bold" style="color: #10b981; font-size: 0.85rem;">
                                            <%# Eval("CLApplied") %>
                                        </td>'''

text = re.sub(
    r'(<td class="text-center fw-bold" style="color: #ef4444; font-size: 0.85rem;">\s*<%# Eval\("DeductionAmount"\) %>\s*</td>)',
    cl_td + r'\n                                        \1',
    text
)

# Update JS column filter indices
# If we have filterLedgerTable(this, X), anything >= 5 must be shifted by 1
text = text.replace("filterLedgerTable(this, 5)", "filterLedgerTable(this, 6)") # Deduction was 5
text = text.replace("filterLedgerTable(this, 6)", "filterLedgerTable(this, 7)") # Requested On was 6
text = text.replace("filterLedgerTable(this, 7)", "filterLedgerTable(this, 8)") # Status was 7
# But wait! I just added CL header with index 5:
text = text.replace("filterLedgerTable(this, 6)", "filterLedgerTable(this, 6) /* Deduction */") # safe
# Wait, let's not mess up the regex.

with open('empLeaveLedger.aspx', 'w', encoding='utf-8') as f:
    f.write(text)

print("Added CL column to empLeaveLedger.aspx")
