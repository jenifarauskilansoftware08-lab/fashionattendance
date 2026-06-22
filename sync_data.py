import json
import os
from datetime import datetime

base_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'App_Data')
requests_file = os.path.join(base_path, 'RequestsRecords.json')
attendance_file = os.path.join(base_path, 'AttendanceData.json')

with open(requests_file, 'r') as f:
    requests_data = json.load(f)

with open(attendance_file, 'r') as f:
    attendance_data = json.load(f)

finalized_count = 0

def get_date_from_json(json_ms):
    # "/Date(1773772200000)/"
    if not json_ms or not isinstance(json_ms, str): return None
    try:
        ts = int(json_ms.split('(')[1].split(')')[0]) / 1000
        return datetime.fromtimestamp(ts)
    except:
        return None

def to_json_date(dt):
    ts_ms = int(dt.timestamp() * 1000)
    return f"/Date({ts_ms})/"

for req in requests_data['EmpRequests']:
    # New logic: if MD (divya/gopal) approved at any stage, or hrfdyl approved at any stage
    is_admin_approved = False
    admin_name = ""
    admin_time = ""
    
    # Check stages for MD/HR
    for i in range(1, 6):
        stage_by = req.get(f'Stage{i}By', '') or ''
        stage_status = req.get(f'Stage{i}Status', '') or ''
        if stage_status == 'Approved' and any(x in stage_by.lower() for x in ['divya28k', 'gopal28k', 'hrfdyl']):
            is_admin_approved = True
            admin_name = stage_by
            admin_time = req.get(f'Stage{i}At', '')
            break
            
    if is_admin_approved and req['Status'] != 'Rejected':
        if req['Status'] == 'Pending':
           req['Status'] = 'Approved'
           req['ApprovedBy'] = admin_name
           req['ApprovedAt'] = admin_time
           finalized_count += 1
        
        # Sync to Attendance Ledger
        req_type = req['RequestType'].lower()
        emp_id = req['EmployeeId']
        details = req['Details']
        
        # Parse Dates based on Type
        target_dates = []
        if 'onduty' in req_type or 'leave' in req_type:
            # "Onduty From: 18/03/2026 To: 19/03/2026"
            try:
                parts = details.split(', ')
                for part in parts:
                    if 'From:' in part:
                        range_str = part.split('From: ')[1].split(' To: ')
                        d1 = datetime.strptime(range_str[0].strip(), '%d/%m/%Y')
                        d2 = datetime.strptime(range_str[1].strip(), '%d/%m/%Y')
                        curr = d1
                        while curr <= d2:
                            target_dates.append(curr)
                            import datetime as dt_mod
                            curr += dt_mod.timedelta(days=1)
            except: pass
        elif 'late' in req_type or 'time' in req_type:
             # "Late Date: 19/03/2026" or "Date: 19/03/2026"
             try:
                 parts = details.split(', ')
                 for part in parts:
                     if 'Date:' in part:
                        target_dates.append(datetime.strptime(part.split('Date: ')[1].strip(), '%d/%m/%Y'))
             except: pass
        elif 'mission' in req_type or 'permission' in req_type:
             # "Date: 16/03/2026"
             try:
                 parts = details.split(', ')
                 for part in parts:
                     if 'Date:' in part:
                        target_dates.append(datetime.strptime(part.split('Date: ')[1].strip(), '%d/%m/%Y'))
             except: pass
        elif 'missed' in req_type:
             # Look at AttendanceDate property if it exists in data? No, it's not and EmpRequest.
             # Wait, Missed Log Request is a DIFFERENT Class? 
             # No, requests_records has EmpRequests and MissedLogRequests.
             pass

        # Update Attendance Records
        for target_date in target_dates:
            json_date_str = to_json_date(target_date)
            # Find record (Approximate check since ts_ms might vary by ms)
            # Better check: compare year-month-day
            found = False
            for rec in attendance_data:
                rec_dt = get_date_from_json(rec['AttendanceDate'])
                if rec['EmployeeId'].lower() == emp_id.lower() and rec_dt and rec_dt.date() == target_date.date():
                    # Update existing
                    if 'onduty' in req_type: rec['Status'] = 'onduty'
                    elif 'leave' in req_type: rec['Status'] = 'leave'
                    elif 'permission' in req_type: rec['Status'] = 'halfday'
                    
                    rec['RequestNo'] = req['RequestNo']
                    rec['RequestedOn'] = req['RequestDateTime']
                    rec['ApprovedBy'] = req['ApprovedBy']
                    rec['ApprovedByDesignation'] = 'Management/HOD'
                    rec['ApprovedAt'] = req['ApprovedAt']
                    found = True
            
            if not found:
                # Add new
                new_status = 'present'
                if 'onduty' in req_type: new_status = 'onduty'
                elif 'leave' in req_type: new_status = 'leave'
                
                new_rec = {
                    "EmployeeId": emp_id,
                    "AttendanceDate": json_date_str,
                    "Status": new_status,
                    "RequestNo": req['RequestNo'],
                    "RequestedOn": req['RequestDateTime'],
                    "ApprovedBy": req['ApprovedBy'],
                    "ApprovedByDesignation": "Management/HOD",
                    "ApprovedAt": req['ApprovedAt']
                }
                attendance_data.append(new_rec)

# Save back
with open(requests_file, 'w') as f:
    json.dump(requests_data, f, indent=2)

with open(attendance_file, 'w') as f:
    json.dump(attendance_data, f, indent=2)

print(f"Successfully synced {finalized_count} new approvals.")
