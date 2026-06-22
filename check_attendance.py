import json
file_path = 'App_Data/AttendanceData.json'
with open(file_path, 'r') as f:
    data = json.load(f)
if data:
    print(json.dumps(data[0], indent=2))
    print(f"Total records: {len(data)}")
