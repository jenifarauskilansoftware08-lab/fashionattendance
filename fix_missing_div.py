import glob

files = glob.glob('*Approval*.aspx')

for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        content = file.read()
    old_content = content

    # The missing div is right after <div class="stat-value"...>0</div>\n                            </div>
    # Let's target this exact structure
    target = """<div class="stat-value" style="font-size: 1rem; margin: 0; color: #0f172a; font-weight: 800;" id="lblHistoryTotalCount">0</div>
                            </div>
                </div>
            </div>"""
            
    replacement = """<div class="stat-value" style="font-size: 1rem; margin: 0; color: #0f172a; font-weight: 800;" id="lblHistoryTotalCount">0</div>
                            </div>
                        </div>
                </div>
            </div>"""
            
    content = content.replace(target, replacement)
    
    if old_content != content:
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
        print(f'Fixed stat-card div in {f}')

print('Done fixing missing div!')
