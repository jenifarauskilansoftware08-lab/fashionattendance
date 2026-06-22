import re

with open('GlobalModels.vb', 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Update ESI Calculation
old_esi = "Dim esiAmountVal As Decimal = 0 ' As requested, do not deduct ESI for anyone"
new_esi = """Dim esiAmountVal As Decimal = 0
        If emp.IsESIEligible Then
            esiAmountVal = Math.Round(gross * (rules.EsiEmployeeRate / 100D), 2)
        End If"""

content = content.replace(old_esi, new_esi)
    
# 2. Force PFEnabled to False
old_pf_enabled = ".PFEnabled = emp.IsPFEligible,"
new_pf_enabled = ".PFEnabled = False, ' As requested, PF Not Eligible for everyone"

content = content.replace(old_pf_enabled, new_pf_enabled)

with open('GlobalModels.vb', 'w', encoding='utf-8') as f:
    f.write(content)

print("Fixed ESI and PF logic!")
