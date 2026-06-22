import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        original = content

        content = re.sub(r'Function\s*\(\s*r\s*\)\s*r IsNot Nothing AndAlso\s+Dim', r'Function(r)\nDim', content)
        content = re.sub(r'Function\s*\(\s*r\s*\)\s*r IsNot Nothing AndAlso\s+Return', r'Function(r)\nReturn', content)
        content = re.sub(r'Function\s*\(\s*r\s*\)\s*r IsNot Nothing AndAlso\s+If', r'Function(r)\nIf', content)
        content = re.sub(r'Function\s*\(\s*r\s*\)\s*r IsNot Nothing AndAlso\s+Try', r'Function(r)\nTry', content)

        content = re.sub(r'Function\s*\(\s*e\s*\)\s*e IsNot Nothing AndAlso\s+Dim', r'Function(e)\nDim', content)
        content = re.sub(r'Function\s*\(\s*e\s*\)\s*e IsNot Nothing AndAlso\s+Return', r'Function(e)\nReturn', content)
        content = re.sub(r'Function\s*\(\s*e\s*\)\s*e IsNot Nothing AndAlso\s+If', r'Function(e)\nIf', content)
        content = re.sub(r'Function\s*\(\s*e\s*\)\s*e IsNot Nothing AndAlso\s+Try', r'Function(e)\nTry', content)

        content = re.sub(r'r IsNot Nothing AndAlso\s+Dim', 'Dim', content)
        content = re.sub(r'r IsNot Nothing AndAlso\s+Return', 'Return', content)
        content = re.sub(r'r IsNot Nothing AndAlso\s+If', 'If', content)
        content = re.sub(r'e IsNot Nothing AndAlso\s+Dim', 'Dim', content)
        content = re.sub(r'e IsNot Nothing AndAlso\s+Return', 'Return', content)
        content = re.sub(r'e IsNot Nothing AndAlso\s+If', 'If', content)

        if original != content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f'Reverted syntax in {file_path}')
    except Exception as e:
        pass
