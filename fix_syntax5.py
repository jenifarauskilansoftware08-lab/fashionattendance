import glob
import re

for file_path in glob.glob('*.vb'):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        # Find lines with IsNot Nothing AndAlso x.Equals(..., StringComparison.OrdinalIgnoreCase)
        # If the line does not end with ), add )
        lines = content.split('\n')
        for i in range(len(lines)):
            if 'StringComparison.OrdinalIgnoreCase)' in lines[i] and 'IsNot Nothing' in lines[i]:
                # count open and close parens
                open_p = lines[i].count('(')
                close_p = lines[i].count(')')
                if open_p > close_p:
                    lines[i] = lines[i] + ')' * (open_p - close_p)

        with open(file_path, 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines))
    except Exception as e:
        pass
