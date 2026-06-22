import re

table_custom_css = """
            .table-custom {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
                min-width: 1300px;
                table-layout: fixed;
            }
            .table-custom th:nth-child(1),
            .table-custom td:nth-child(1) { width: 80px; }
            .table-custom th:nth-child(2),
            .table-custom td:nth-child(2) { width: 200px; }
            .table-custom th:nth-child(3),
            .table-custom td:nth-child(3) { width: 160px; }
            .table-custom th:nth-child(4),
            .table-custom td:nth-child(4) { width: 120px; }
            .table-custom th:nth-child(5),
            .table-custom td:nth-child(5) { width: 130px; }
            .table-custom th:nth-child(6),
            .table-custom td:nth-child(6) { width: 150px; }
            .table-custom th:nth-child(7),
            .table-custom td:nth-child(7) { width: 150px; }

            .table-custom th {
                background: #f8fafc;
                padding: 16px;
                font-size: 0.85rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #64748b;
                font-weight: 600;
                border-bottom: 1px solid #e2e8f0;
            }

            .table-custom td {
                padding: 16px;
                font-size: 0.95rem;
                color: #334155;
                border-bottom: 1px solid #e2e8f0;
                vertical-align: middle;
            }

            .table-custom tbody tr:hover {
                background: #f1f5f9;
            }

            .table-custom tbody tr:last-child td {
                border-bottom: none;
            }
"""

files = ['HalfDayApproval.aspx', 'CompOffApproval.aspx']

for file in files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # We will inject the CSS block just after .card-table { ... }
    pattern = re.compile(r'(\.card-table\s*\{[^}]+\})')
    content = pattern.sub(r'\1' + table_custom_css, content)
    
    # We should also replace .table-responsive styles with the proper ones if they exist
    # Let's ensure .table-responsive has width: 100%; overflow-x: auto;
    
    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)

print("CSS injected successfully")
