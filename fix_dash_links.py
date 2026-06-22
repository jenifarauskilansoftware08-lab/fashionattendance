import os

directory = r"d:\atten\AttendanceHRSoftware  main"

files_to_fix = [
    "AdvanceApproval",
    "CompOffApproval",
    "HalfDayApproval",
    "LateApproval",
    "LeaveApproval",
    "OnDutyApproval",
    "OTApproval",
    "PermissionApproval",
    "TimeChangeApproval",
    "MissedApproval"
]

for name in files_to_fix:
    aspx_path = os.path.join(directory, name + ".aspx")
    if os.path.exists(aspx_path):
        with open(aspx_path, "r", encoding="utf-8") as f:
            aspx_content = f.read()
            
        # Fix back button pointing to Dashboard.aspx
        aspx_content = aspx_content.replace('href="Dashboard.aspx"', 'href="RequestsNotification.aspx"')
        
        with open(aspx_path, "w", encoding="utf-8") as f:
            f.write(aspx_content)

print("Done fixing Dashboard links.")
