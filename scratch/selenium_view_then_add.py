import time
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By

chrome_options = Options()
chrome_options.add_argument("--headless")
chrome_options.add_argument("--ignore-certificate-errors")
chrome_options.add_argument("--disable-gpu")
chrome_options.add_argument("--window-size=1920,1080")

chrome_options.set_capability('goog:loggingPrefs', {'browser': 'ALL'})

driver = webdriver.Chrome(options=chrome_options)

try:
    driver.get("https://localhost:44315/Login.aspx")
    time.sleep(2)

    driver.find_element(By.ID, "txtUsername").send_keys("divya28k")
    driver.find_element(By.ID, "txtPassword").send_keys("1234")
    driver.find_element(By.ID, "btnLogin").click()
    time.sleep(3)

    driver.get("https://localhost:44315/ActiveStaff.aspx")
    time.sleep(3)

    # 1. Click View button
    print("Clicking View button...")
    view_btn = driver.find_element(By.CLASS_NAME, "btn-grid-view")
    view_btn.click()
    time.sleep(3)

    view_modal = driver.find_element(By.ID, "viewEmployeeModal")
    print(f"viewEmployeeModal class after click: {view_modal.get_attribute('class')}")

    # 2. Click 'X' to close View modal
    print("Clicking 'X' to close view modal...")
    close_view_btn = view_modal.find_element(By.XPATH, ".//input[@type='button' or @type='submit']")
    close_view_btn.click()
    time.sleep(2)

    print(f"viewEmployeeModal class after close: {view_modal.get_attribute('class')}")

    # 3. Click Add New Staff button
    print("Clicking Add New Staff button...")
    add_staff_btn = driver.find_element(By.ID, "MainContent_btnAddStaff")
    add_staff_btn.click()
    time.sleep(3)

    # Print browser console logs matching PreRender
    print("--- Filtered Browser Console Logs ---")
    for entry in driver.get_log('browser'):
        if "PreRender" in entry['message']:
            print(entry)
    print("-------------------------------------")

    # Reload variables to avoid stale elements
    view_modal = driver.find_element(By.ID, "viewEmployeeModal")
    add_modal = driver.find_element(By.ID, "addStaffModal")

    view_class = view_modal.get_attribute('class')
    view_display = driver.execute_script('return window.getComputedStyle(arguments[0]).display;', view_modal)
    add_class = add_modal.get_attribute('class')
    add_display = driver.execute_script('return window.getComputedStyle(arguments[0]).display;', add_modal)

    print(f"viewEmployeeModal class: {view_class}, display: {view_display}")
    print(f"addStaffModal class: {add_class}, display: {add_display}")

except Exception as e:
    print(f"Exception: {e}")
finally:
    driver.quit()
