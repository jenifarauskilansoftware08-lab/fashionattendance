import os
import re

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
    vb_path = os.path.join(directory, name + ".aspx.vb")
    
    if os.path.exists(aspx_path):
        with open(aspx_path, "r", encoding="utf-8") as f:
            aspx_content = f.read()
            
        # 1. Fix back button
        aspx_content = aspx_content.replace('href="javascript:history.back()"', 'href="RequestsNotification.aspx"')
        
        # 2. Fix history wrapper background
        aspx_content = re.sub(
            r'<div style="display:\s*flex;\s*justify-content:\s*flex-end;\s*background:\s*#f8fafc;\s*border:\s*1px solid #e2e8f0;\s*border-radius:\s*12px 12px 0 0;\s*border-bottom:\s*none;\s*padding:\s*10px 16px;">',
            r'<div style="display: flex; justify-content: flex-end; padding: 0 0 15px 0;">',
            aspx_content
        )
        
        # 3. Replace history total count div with asp:Label
        aspx_content = re.sub(
            r'<div style="font-size:\s*1\.1rem;\s*font-weight:\s*800;\s*color:\s*#312e81;"\s*id="lblHistoryTotalCount">0</div>',
            r'<asp:Label ID="lblHistoryTotalCount" runat="server" Text="0" style="font-size: 1.1rem; font-weight: 800; color: #312e81;"></asp:Label>',
            aspx_content
        )
        
        # 4. Fix accordion border radius
        aspx_content = aspx_content.replace(
            'id="historyAccordion" style="border-radius: 0 0 16px 16px; margin-top: 0;"',
            'id="historyAccordion" style="border-radius: 16px; margin-top: 0;"'
        )
        
        with open(aspx_path, "w", encoding="utf-8") as f:
            f.write(aspx_content)
            
    if os.path.exists(vb_path):
        with open(vb_path, "r", encoding="utf-8") as f:
            vb_content = f.read()
            
        # 1. Add Protected lblHistoryTotalCount As Label
        if "Protected lblHistoryTotalCount As Label" not in vb_content:
            vb_content = vb_content.replace(
                "Protected txtProcessedByFilter As TextBox",
                "Protected txtProcessedByFilter As TextBox\n    Protected lblHistoryTotalCount As Label"
            )
            
        # 2. Fix pendingList.Count
        if "displayList.Count.ToString()" in vb_content and "lblTotalRequests" in vb_content:
            vb_content = vb_content.replace(
                "If lblTotalRequests IsNot Nothing Then lblTotalRequests.Text = displayList.Count.ToString()",
                "If lblTotalRequests IsNot Nothing Then lblTotalRequests.Text = pendingList.Count.ToString()"
            )
            
        # 3. Add history total count
        if "lblHistoryTotalCount.Text = processedList.Count.ToString()" not in vb_content:
            vb_content = vb_content.replace(
                "If lblTotalRequests IsNot Nothing Then lblTotalRequests.Text = pendingList.Count.ToString()",
                "If lblTotalRequests IsNot Nothing Then lblTotalRequests.Text = pendingList.Count.ToString()\n        If lblHistoryTotalCount IsNot Nothing Then lblHistoryTotalCount.Text = processedList.Count.ToString()"
            )
            
        with open(vb_path, "w", encoding="utf-8") as f:
            f.write(vb_content)

print("Done fixing approvals.")
