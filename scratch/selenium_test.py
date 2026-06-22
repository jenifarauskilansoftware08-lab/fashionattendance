import time
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By

chrome_options = Options()
chrome_options.add_argument("--headless")
chrome_options.add_argument("--ignore-certificate-errors")
chrome_options.add_argument("--disable-gpu")
chrome_options.add_argument("--window-size=1920,1080")

# Enable performance and browser logs
chrome_options.set_capability('goog:loggingPrefs', {'browser': 'ALL'})

driver = webdriver.Chrome(options=chrome_options)

try:
    print("Navigating to Login page...")
    driver.get("https://localhost:44315/Login.aspx")
    time.sleep(2)

    print("Logging in...")
    # Find elements without MainContent prefix since Login.aspx is standalone
    driver.find_element(By.ID, "txtUsername").send_keys("divya28k")
    driver.find_element(By.ID, "txtPassword").send_keys("1234")
    driver.find_element(By.ID, "btnLogin").click()
    time.sleep(3)

    print(f"Current URL after login: {driver.current_url}")
    
    # Save post-login screenshot
    driver.save_screenshot("scratch/post_login.png")

    print("Navigating to ActiveStaff.aspx...")
    driver.get("https://localhost:44315/ActiveStaff.aspx")
    time.sleep(3)
    
    print("--- CONSOLE LOGS ON LOAD ---")
    for entry in driver.get_log('browser'):
        print(f"[{entry['level']}] {entry['message']}")

    # Check modal visibility before click
    modal = driver.find_element(By.ID, "addStaffModal")
    print(f"Modal class before click: {modal.get_attribute('class')}")

    print("Clicking Add New Staff button...")
    btn = driver.find_element(By.ID, "MainContent_btnAddStaff")
    btn.click()
    time.sleep(3) # Wait for postback / transition

    # Check modal visibility after click
    modal = driver.find_element(By.ID, "addStaffModal")
    print(f"Modal class after click: {modal.get_attribute('class')}")

    print("--- CONSOLE LOGS AFTER CLICK ---")
    for entry in driver.get_log('browser'):
        print(f"[{entry['level']}] {entry['message']}")

    # Save screenshot
    driver.save_screenshot("scratch/after_click_screenshot.png")
    print("Screenshot saved to scratch/after_click_screenshot.png")

except Exception as e:
    print(f"Exception occurred: {e}")
    driver.save_screenshot("scratch/error_screenshot.png")
    print("Error screenshot saved to scratch/error_screenshot.png")

finally:
    driver.quit()
