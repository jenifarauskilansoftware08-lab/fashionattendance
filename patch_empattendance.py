import re

with open('empAttendance.aspx', 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Move hidden fields inside upModal
# The block to move starts with <asp:HiddenField ID="hfFaceDescriptor" and ends with </asp:Panel> before upModal
block_start = '<asp:HiddenField ID="hfFaceDescriptor"'
block_end = '</asp:Panel>'

idx_start = content.find(block_start)
idx_end = content.find(block_end, idx_start)

if idx_start != -1 and idx_end != -1:
    idx_end += len(block_end)
    block_to_move = content[idx_start:idx_end]
    
    # Remove it from original position
    content = content[:idx_start] + content[idx_end:]
    
    # Find upModal ContentTemplate
    target = '<asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Always">\n<ContentTemplate>'
    # or it might have different spaces
    
    target_match = re.search(r'<asp:UpdatePanel ID="upModal"[^>]*>\s*<ContentTemplate>', content)
    if target_match:
        insert_pos = target_match.end()
        content = content[:insert_pos] + '\n' + block_to_move + '\n' + content[insert_pos:]

# 2. Speed up detect loop
content = content.replace('const CONFIRM_THRESHOLD = 3;', 'const CONFIRM_THRESHOLD = 2;')
content = content.replace('detectionLoopId = setTimeout(detectLoop, 300);', 'detectionLoopId = setTimeout(detectLoop, 100);')
content = content.replace('new faceapi.TinyFaceDetectorOptions({ inputSize: 160, scoreThreshold: 0.4 })', 'new faceapi.TinyFaceDetectorOptions({ inputSize: 128, scoreThreshold: 0.3 })')

with open('empAttendance.aspx', 'w', encoding='utf-8') as f:
    f.write(content)

print("Patched empAttendance.aspx")
