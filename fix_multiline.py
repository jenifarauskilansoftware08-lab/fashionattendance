import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        original = content

        # We want to find: r IsNot Nothing AndAlso [whitespace including newlines] Dim
        content = re.sub(r'r IsNot Nothing AndAlso\s+(Dim|Return|If|Try|Select|For|GroupBy)', r'\1', content)
        content = re.sub(r'e IsNot Nothing AndAlso\s+(Dim|Return|If|Try|Select|For|GroupBy)', r'\1', content)

        if original != content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f'Fixed multiline in {file_path}')
    except Exception as e:
        pass
