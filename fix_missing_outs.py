
import json
import os
import datetime
import re

def parse_microsoft_date(date_str):
    if not date_str:
        return None
    match = re.search(r'\/Date\((\d+)\)\/', date_str)
    if match:
        ts = int(match.group(1)) / 1000.0
        # This is UTC timestamp
        return datetime.datetime.fromtimestamp(ts, datetime.timezone.utc)
    return None

def is_same_day_ist(dt1_utc, dt2_utc):
    # Convert both to IST (+5:30) and compare dates
    ist = datetime.timezone(datetime.timedelta(hours=5, minutes=30))
    d1 = dt1_utc.astimezone(ist).date()
    d2 = dt2_utc.astimezone(ist).date()
    return d1 == d2

base_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'App_Data')
attendance_path = os.path.join(base_path, 'AttendanceData.json')
requests_path = os.path.join(base_path, 'RequestsRecords.json')

with open(attendance_path, 'r') as f:
    attendance_data = json.load(f)

with open(requests_path, 'r') as f:
    requests_root = json.load(f)

missed_reqs = requests_root.get('MissedLogRequests', [])
approved_reqs = [r for r in missed_reqs if r.get('Status') == 'Approved']

fixed_count = 0

for req in approved_reqs:
    emp_id = req.get('EmployeeId')
    raw_date = req.get('AttendanceDate')
    req_date_utc = parse_microsoft_date(raw_date)
    missed_out = req.get('MissedOutTime')
    reason = req.get('Reason')
    
    if not emp_id or not req_date_utc or not missed_out:
        continue
        
    # Find record in attendance data
    for record in attendance_data:
        rec_emp_id = record.get('EmployeeId')
        rec_raw_date = record.get('AttendanceDate')
        rec_date_utc = parse_microsoft_date(rec_raw_date)
        
        if rec_emp_id.lower() == emp_id.lower() and is_same_day_ist(req_date_utc, rec_date_utc):
            if not record.get('OutTime') or record.get('Status') != 'present':
                print(f"Fixing record for {emp_id} on {rec_date_utc} with OutTime {missed_out}")
                record['OutTime'] = missed_out
                record['Status'] = 'present'
                if reason:
                    record['OnDutyReason'] = f"Missed log reason: {reason}"
                fixed_count += 1
                break

if fixed_count > 0:
    with open(attendance_path, 'w') as f:
        json.dump(attendance_data, f)
    print(f"Sucessfully fixed {fixed_count} records.")
else:
    print("No records needed fixing.")
