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

    btn = driver.find_element(By.ID, "MainContent_btnAddStaff")
    btn.click()
    time.sleep(3)

    modal = driver.find_element(By.ID, "addStaffModal")

    # Trace parents
    script = """
    var el = arguments[0];
    var path = [];
    while (el) {
        var style = window.getComputedStyle(el);
        path.push({
            tagName: el.tagName,
            id: el.id,
            className: el.className,
            display: style.display,
            visibility: style.visibility,
            opacity: style.opacity
        });
        el = el.parentElement;
    }
    return path;
    """
    
    path = driver.execute_script(script, modal)
    print("--- ANCESTOR PATH AND THEIR COMPUTED DISPLAY ---")
    for idx, node in enumerate(path):
        print(f"Level {idx}: <{node['tagName']} id='{node['id']}' class='{node['className']}'> -> display: {node['display']}, visibility: {node['visibility']}, opacity: {node['opacity']}")

except Exception as e:
    print(f"Exception: {e}")
finally:
    driver.quit()
