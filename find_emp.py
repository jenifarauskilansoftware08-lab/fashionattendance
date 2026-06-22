import sqlite3
import os

db_path = r'd:\git\AttendanceHRSoftware\App_Data\Attendance.db'
if not os.path.exists(db_path):
    print(f"DB not found at {db_path}")
    exit(1)

conn = sqlite3.connect(db_path)
cursor = conn.cursor()
cursor.execute("SELECT EmploymentID, FullName FROM Employees WHERE FullName LIKE '%chan j%'")
rows = cursor.fetchall()
for row in rows:
    print(row)
