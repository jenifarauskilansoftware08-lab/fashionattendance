import time
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By

chrome_options = Options()
chrome_options.add_argument("--headless")
chrome_options.add_argument("--ignore-certificate-errors")
chrome_options.add_argument("--disable-gpu")
chrome_options.add_argument("--window-size=1920,1080")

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

    # 1. Test View Button
    print("Testing View row action...")
    view_btn = driver.find_element(By.CLASS_NAME, "btn-grid-view")
    view_btn.click()
    time.sleep(3)
    
    view_modal = driver.find_element(By.ID, "viewEmployeeModal")
    display_style = driver.execute_script("return window.getComputedStyle(arguments[0]).display;", view_modal)
    print(f"viewEmployeeModal class: {view_modal.get_attribute('class')}")
    print(f"viewEmployeeModal computed display: {display_style}")
    driver.save_screenshot("scratch/after_view_click.png")
    print("Saved screenshot to scratch/after_view_click.png")

    # Close view modal
    close_view_btn = view_modal.find_element(By.XPATH, ".//input[@type='button' or @type='submit']")
    close_view_btn.click()
    time.sleep(2)

    # 2. Test Edit Button
    print("Testing Edit row action...")
    edit_btn = driver.find_element(By.CLASS_NAME, "btn-grid-edit")
    edit_btn.click()
    time.sleep(3)

    edit_modal = driver.find_element(By.ID, "addStaffModal")
    display_style_edit = driver.execute_script("return window.getComputedStyle(arguments[0]).display;", edit_modal)
    print(f"addStaffModal class: {edit_modal.get_attribute('class')}")
    print(f"addStaffModal computed display: {display_style_edit}")
    driver.save_screenshot("scratch/after_edit_click.png")
    print("Saved screenshot to scratch/after_edit_click.png")

    # Close edit modal
    close_edit_btn = driver.find_element(By.ID, "MainContent_btnCancelModal")
    close_edit_btn.click()
    time.sleep(2)

    # 3. Test Stat Card Click
    print("Testing Stat Card Coimbatore click...")
    coimbatore_card = driver.find_element(By.ID, "MainContent_btnStatCard3")
    coimbatore_card.click()
    time.sleep(3)

    branch_modal = driver.find_element(By.ID, "branchStaffModal")
    display_style_branch = driver.execute_script("return window.getComputedStyle(arguments[0]).display;", branch_modal)
    print(f"branchStaffModal class: {branch_modal.get_attribute('class')}")
    print(f"branchStaffModal computed display: {display_style_branch}")
    driver.save_screenshot("scratch/after_branch_click.png")
    print("Saved screenshot to scratch/after_branch_click.png")

except Exception as e:
    print(f"Exception: {e}")
    driver.save_screenshot("scratch/actions_error.png")
finally:
    driver.quit()
