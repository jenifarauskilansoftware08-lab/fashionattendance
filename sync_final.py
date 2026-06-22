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

synced_count = 0

def get_date_from_json(json_ms):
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
    if req['Status'] == 'Approved':
        req_type = req['RequestType'].lower()
        emp_id = req['EmployeeId']
        details = req['Details']
        
        target_dates = []
        try:
            parts = [p.strip() for p in details.split(',')]
            for part in parts:
                if part.startswith('Date:'):
                    target_dates.append(datetime.strptime(part.replace('Date:', '').strip(), '%d/%m/%Y'))
                elif part.startswith('Late Date:'):
                    target_dates.append(datetime.strptime(part.replace('Late Date:', '').strip(), '%d/%m/%Y'))
                elif part.startswith('OT Date:'):
                    target_dates.append(datetime.strptime(part.replace('OT Date:', '').strip(), '%d/%m/%Y'))
                elif part.startswith('Onduty From:'):
                    range_p = part.replace('Onduty From:', '').split(' To: ')
                    d1 = datetime.strptime(range_p[0].strip(), '%d/%m/%Y')
                    d2 = datetime.strptime(range_p[1].strip(), '%d/%m/%Y')
                    curr = d1
                    while curr <= d2:
                        target_dates.append(curr)
                        import datetime as dt_mod
                        curr += dt_mod.timedelta(days=1)
                elif part.startswith('Leave From:'):
                    range_p = part.replace('Leave From:', '').split(' To: ')
                    d1 = datetime.strptime(range_p[0].strip(), '%d/%m/%Y')
                    d2 = datetime.strptime(range_p[1].strip(), '%d/%m/%Y')
                    curr = d1
                    while curr <= d2:
                        target_dates.append(curr)
                        import datetime as dt_mod
                        curr += dt_mod.timedelta(days=1)
        except Exception as e:
            # print(f"Error parsing details for {req['RequestNo']}: {e}")
            pass

        if not target_dates and 'requestdatetime' in req:
            try:
                target_dates.append(datetime.strptime(req['RequestDateTime'].split(' ')[0], '%d-%m-%Y'))
            except: pass

        for target_date in target_dates:
            json_date_str = to_json_date(target_date)
            # Find closest date
            found = False
            for rec in attendance_data:
                rec_dt = get_date_from_json(rec['AttendanceDate'])
                if rec['EmployeeId'].lower() == emp_id.lower() and rec_dt and rec_dt.date() == target_date.date():
                    if 'onduty' in req_type: rec['Status'] = 'onduty'
                    elif 'leave' in req_type: rec['Status'] = 'leave'
                    elif 'permission' in req_type: rec['Status'] = 'halfday'
                    
                    rec['RequestNo'] = req['RequestNo']
                    rec['RequestedOn'] = req['RequestDateTime']
                    rec['ApprovedBy'] = req['ApprovedBy'] or 'HRFDYL'
                    rec['ApprovedByDesignation'] = 'Management/HOD'
                    rec['ApprovedAt'] = req['ApprovedAt'] or req['RequestDateTime']
                    found = True
                    synced_count += 1
            
            if not found:
                new_status = 'present'
                if 'onduty' in req_type: new_status = 'onduty'
                elif 'leave' in req_type: new_status = 'leave'
                elif 'permission' in req_type: new_status = 'halfday'
                new_rec = {
                    "EmployeeId": emp_id,
                    "AttendanceDate": json_date_str,
                    "Status": new_status,
                    "RequestNo": req['RequestNo'],
                    "RequestedOn": req['RequestDateTime'],
                    "ApprovedBy": req['ApprovedBy'] or 'HRFDYL',
                    "ApprovedByDesignation": "Management/HOD",
                    "ApprovedAt": req['ApprovedAt'] or req['RequestDateTime']
                }
                attendance_data.append(new_rec)
                synced_count += 1

# Save back
with open(attendance_file, 'w') as f:
    json.dump(attendance_data, f, indent=2)

print(f"Successfully synchronized {synced_count} entries.")
