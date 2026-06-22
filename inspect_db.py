import sqlite3
import os

db_path = r'd:\git\AttendanceHRSoftware\App_Data\Attendance.db'
conn = sqlite3.connect(db_path)
cursor = conn.cursor()
cursor.execute("SELECT name FROM sqlite_master WHERE type='table'")
tables = cursor.fetchall()
print(f"Tables: {tables}")

# Check for Employees or Staff or active_staff
for table_name in [t[0] for t in tables]:
    try:
        cursor.execute(f"SELECT * FROM {table_name} LIMIT 1")
        print(f"Columns for {table_name}: {[d[0] for d in cursor.description]}")
    except Exception as e:
        print(f"Error reading {table_name}: {e}")
