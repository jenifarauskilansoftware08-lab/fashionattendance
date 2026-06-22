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

    print("Clicking Add New Staff...")
    btn = driver.find_element(By.ID, "MainContent_btnAddStaff")
    btn.click()
    time.sleep(3)

    modal = driver.find_element(By.ID, "addStaffModal")
    print(f"Modal class: {modal.get_attribute('class')}")
    
    # Query computed style via JS
    style_keys = ["display", "visibility", "opacity", "z-index", "position", "width", "height", "top", "left"]
    style_values = driver.execute_script(
        "var el = arguments[0]; var style = window.getComputedStyle(el); return [" + 
        ", ".join([f"style.getPropertyValue('{key}')" for key in style_keys]) + "];", 
        modal
    )
    
    print("--- COMPUTED STYLES FOR addStaffModal ---")
    for k, v in zip(style_keys, style_values):
        print(f"{k}: {v}")

    # Also let's check its visibility in the viewport
    rect = driver.execute_script("return arguments[0].getBoundingClientRect();", modal)
    print(f"Bounding Rect: {rect}")

except Exception as e:
    print(f"Exception: {e}")
finally:
    driver.quit()
