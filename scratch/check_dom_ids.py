import re

with open("active_staff_out.html", "r", encoding="utf-8") as f:
    html = f.read()

# Find the script block containing initStaffModalLogic
script_blocks = re.findall(r'<script\b[^>]*>(.*?)</script>', html, re.DOTALL)
modal_script = None
for sb in script_blocks:
    if "initStaffModalLogic" in sb:
        modal_script = sb
        break

if not modal_script:
    print("Could not find script block!")
    exit(1)

# Find all document.getElementById('...') calls
get_id_calls = re.findall(r"document\.getElementById\(['\"]([^'\"]+)['\"]\)", modal_script)

print("Checking document.getElementById matches:")
print("-" * 60)
for target_id in set(get_id_calls):
    # Check if there is an element with this exact id in HTML
    pattern = rf'id="{target_id}"'
    matches = re.findall(pattern, html)
    print(f"ID '{target_id}': found in DOM {len(matches)} times")

print("\nChecking querySelector matches:")
print("-" * 60)
query_sel_calls = re.findall(r"document\.querySelector\(['\"]([^'\"]+)['\"]\)", modal_script)
for target_sel in set(query_sel_calls):
    if target_sel.startswith("."):
        cls = target_sel[1:]
        pattern = rf'class="[^"]*{cls}[^"]*"'
        matches = re.findall(pattern, html)
        print(f"Selector '{target_sel}' (class): found {len(matches)} matches")
    elif target_sel.startswith("#"):
        tid = target_sel[1:]
        pattern = rf'id="{tid}"'
        matches = re.findall(pattern, html)
        print(f"Selector '{target_sel}' (id): found {len(matches)} matches")
    else:
        print(f"Selector '{target_sel}': complexity not processed here")
