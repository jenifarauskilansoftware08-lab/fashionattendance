import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        original = content

        content = re.sub(r'Function\s*\(\s*r\s*\)\s+Dim\b', r'Function(r)\nDim', content)
        content = re.sub(r'Function\s*\(\s*e\s*\)\s+Dim\b', r'Function(e)\nDim', content)
        content = re.sub(r'Function\s*\(\s*r\s*\)\s+Return\b', r'Function(r)\nReturn', content)
        content = re.sub(r'Function\s*\(\s*e\s*\)\s+Return\b', r'Function(e)\nReturn', content)
        content = re.sub(r'Function\s*\(\s*r\s*\)\s+If\b', r'Function(r)\nIf', content)
        content = re.sub(r'Function\s*\(\s*e\s*\)\s+If\b', r'Function(e)\nIf', content)
        content = re.sub(r'Function\s*\(\s*r\s*\)\s+Try\b', r'Function(r)\nTry', content)
        content = re.sub(r'Function\s*\(\s*e\s*\)\s+Try\b', r'Function(e)\nTry', content)
        content = re.sub(r'Function\s*\(\s*r\s*\)\s+Select\b', r'Function(r)\nSelect', content)
        content = re.sub(r'Function\s*\(\s*e\s*\)\s+Select\b', r'Function(e)\nSelect', content)
        content = re.sub(r'Function\s*\(\s*r\s*\)\s+For\b', r'Function(r)\nFor', content)
        content = re.sub(r'Function\s*\(\s*e\s*\)\s+For\b', r'Function(e)\nFor', content)

        if original != content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f'Fixed missing newline in {file_path}')
    except Exception as e:
        pass
