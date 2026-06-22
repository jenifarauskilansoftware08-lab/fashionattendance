import re

with open("active_staff_out.html", "r", encoding="utf-8") as f:
    html = f.read()

print("--- SEARCHING FOR MODALS & HIDDEN FIELDS IN DOM ---")
for eid in ["addStaffModal", "viewEmployeeModal", "exitModal", "hfIsModalOpen", "hfCurrentStep"]:
    matches = re.findall(rf'id="([^"]*{eid}[^"]*)"', html, re.I)
    print(f"ID query '{eid}': matches = {matches}")

print("\n--- SEARCHING FOR JAVASCRIPT ID REFERENCES ---")
script_blocks = re.findall(r'<script\b[^>]*>(.*?)</script>', html, re.DOTALL)
modal_script = None
for sb in script_blocks:
    if "initStaffModalLogic" in sb:
        modal_script = sb
        break

if modal_script:
    print("Found modal script block! Extracting document.getElementById lines:")
    lines = modal_script.split("\n")
    for line in lines:
        if "document.getElementById" in line:
            print(line.strip())
else:
    print("Could not find script block containing 'initStaffModalLogic'!")
