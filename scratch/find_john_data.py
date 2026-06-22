import json
import os

filepath = r'd:\atten\AttendanceHRSoftware  main\App_Data\AttendanceData.json'
with open(filepath, 'r') as f:
    data = json.load(f)

for rec in data:
    if rec.get('EmployeeId') == 'john@123':
        # Convert date
        date_str = rec.get('AttendanceDate')
        if '1778' in date_str or '1779' in date_str:
            print(json.dumps(rec, indent=2))
