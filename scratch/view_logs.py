import sys
import codecs

# Set stdout to UTF-8 to prevent console printing issues on Windows
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\Hxtreme\.gemini\antigravity\brain\275179b5-4743-4ea5-aa3c-3aa87dc042f1\.system_generated\logs\overview.txt', 'r', encoding='utf-8', errors='replace') as f:
    lines = list(f)

print(f"Total lines in log: {len(lines)}")
for i, line in enumerate(lines):
    if 'browser_subagent' in line:
        print(f"\n--- Found browser_subagent at line {i} ---")
        print("Call line:", line[:400])
        # Find subsequent MODEL responses or output
        for j in range(1, 15):
            if i + j < len(lines):
                nxt = lines[i + j]
                print(f"  +{j}:", nxt[:400])
