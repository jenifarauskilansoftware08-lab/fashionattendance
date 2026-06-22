import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        original = content

        content = content.replace('upHistory.Update()', 'If upHistory IsNot Nothing Then upHistory.Update()')
        # prevent double replacements if any
        content = content.replace('If upHistory IsNot Nothing Then If upHistory IsNot Nothing Then upHistory.Update()', 'If upHistory IsNot Nothing Then upHistory.Update()')

        if original != content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f'Protected upHistory.Update() in {file_path}')
    except Exception as e:
        pass
