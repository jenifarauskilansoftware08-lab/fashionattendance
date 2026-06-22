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

    # Match rules script
    script = """
    var el = arguments[0];
    var rules = [];
    var sheets = document.styleSheets;
    for (var i = 0; i < sheets.length; i++) {
        try {
            var sheetRules = sheets[i].cssRules || sheets[i].rules;
            if (!sheetRules) continue;
            for (var j = 0; j < sheetRules.length; j++) {
                var rule = sheetRules[j];
                if (rule.selectorText && el.matches(rule.selectorText)) {
                    rules.push({
                        selectorText: rule.selectorText,
                        cssText: rule.cssText,
                        href: sheets[i].href || 'inline'
                    });
                }
            }
        } catch (e) {
            // Ignore cross-origin stylesheet errors
        }
    }
    return rules;
    """
    
    matched_rules = driver.execute_script(script, modal)
    print("--- MATCHED CSS RULES FOR addStaffModal ---")
    for r in matched_rules:
        print(f"Source: {r['href']}")
        print(f"Selector: {r['selectorText']}")
        print(f"CSS: {r['cssText']}")
        print("-" * 50)

except Exception as e:
    print(f"Exception: {e}")
finally:
    driver.quit()
