import requests
import re
import urllib3

urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

session = requests.Session()
session.verify = False

# 1. Get Login Page
print("Getting login page...")
res = session.get("https://localhost:44315/Login.aspx")
html = res.text

# Extract __VIEWSTATE and __EVENTVALIDATION
viewstate_match = re.search(r'id="__VIEWSTATE" value="([^"]+)"', html)
eventval_match = re.search(r'id="__EVENTVALIDATION" value="([^"]+)"', html)

viewstate = viewstate_match.group(1) if viewstate_match else ""
eventval = eventval_match.group(1) if eventval_match else ""

print(f"ViewState length: {len(viewstate)}")
print(f"EventValidation length: {len(eventval)}")

# 2. Login POST
login_data = {
    "__VIEWSTATE": viewstate,
    "__EVENTVALIDATION": eventval,
    "txtUsername": "divya28k",
    "txtPassword": "1234",
    "btnLogin": "Login"
}

print("Posting login...")
res_post = session.post("https://localhost:44315/Login.aspx", data=login_data, allow_redirects=False)
print(f"Status Code: {res_post.status_code}")
print(f"Headers: {res_post.headers}")

# Follow redirect manually if needed, or check if we are redirected to Dashboard.aspx
if res_post.status_code in [302, 301]:
    redirect_url = res_post.headers.get("Location")
    print(f"Redirected to: {redirect_url}")
    # Request Dashboard
    dashboard_res = session.get(f"https://localhost:44315/{redirect_url}")
    print(f"Dashboard status code: {dashboard_res.status_code}")

# 3. Get ActiveStaff.aspx
print("Getting ActiveStaff.aspx...")
staff_res = session.get("https://localhost:44315/ActiveStaff.aspx")
print(f"ActiveStaff status code: {staff_res.status_code}")

with open("active_staff_out.html", "w", encoding="utf-8") as f:
    f.write(staff_res.text)
print("Saved response to active_staff_out.html")
