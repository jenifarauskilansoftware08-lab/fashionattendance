
import datetime

timestamps = [1772303400000, 1772389800000, 1772476200000, 1772562600000]

for ts in timestamps:
    dt_utc = datetime.datetime.fromtimestamp(ts / 1000.0, datetime.timezone.utc)
    print(f"UTC: {dt_utc}")
    # Show in IST (+5:30)
    dt_ist = dt_utc + datetime.timedelta(hours=5, minutes=30)
    print(f"IST: {dt_ist}")
    print("---")
