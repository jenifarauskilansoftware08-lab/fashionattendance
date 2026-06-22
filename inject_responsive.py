import re

responsive_css = """
            /* Responsive Optimizations */
            .table-responsive {
                width: 100%;
                overflow-x: auto;
                -webkit-overflow-scrolling: touch;
            }

            @media (max-width: 768px) {
                .approval-container {
                    padding: 0;
                }
                
                .stat-card {
                    width: 100%;
                    justify-content: flex-start;
                }

                .table-custom {
                    min-width: 900px;
                }

                .table-custom th,
                .table-custom td {
                    padding: 12px 10px;
                    font-size: 0.85rem;
                }

                .emp-name {
                    font-size: 0.9rem;
                }

                .emp-id {
                    font-size: 0.75rem;
                }

                .modal-content {
                    width: 95%;
                    max-width: none;
                    margin: 0;
                    border-radius: 20px;
                }

                .modal-body {
                    padding: 15px;
                    gap: 12px;
                }

                .approval-level {
                    flex-direction: column;
                    align-items: flex-start;
                    gap: 12px;
                    padding: 15px;
                }

                .level-actions {
                    width: 100%;
                    justify-content: flex-end;
                }

                .btn-mini {
                    flex: 1;
                    text-align: center;
                    padding: 8px;
                }
            }
"""

files = ['HalfDayApproval.aspx', 'CompOffApproval.aspx']

for file in files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # We will inject the CSS block just after .table-custom tbody tr:last-child td { border-bottom: none; }
    pattern = re.compile(r'(\.table-custom tbody tr:last-child td\s*\{\s*border-bottom:\s*none;\s*\})')
    content = pattern.sub(r'\1\n' + responsive_css, content)
    
    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)

print("Responsive CSS injected successfully")
