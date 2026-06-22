import re

with open('OTApproval.aspx', 'r', encoding='utf-8') as f:
    text = f.read()

# Replace the filterApprovalTable function
new_filter_fn = """function filterApprovalTable(tableId) {
                const table = document.getElementById(tableId);
                if (!table) return;
                
                const type = tableId === 'tableApproval' ? 'approval' : 'history';
                let header, inputs, rows;
                
                if (table.tagName && table.tagName.toLowerCase() === 'table') {
                    header = table.querySelector('thead');
                    inputs = header ? header.querySelectorAll('.filter-dropdown input') : [];
                    rows = table.querySelectorAll('tbody tr.approval-row');
                } else {
                    header = table.querySelector('.table-header');
                    inputs = header ? header.querySelectorAll('.filter-dropdown input') : [];
                    rows = table.querySelectorAll('.inventory-row.history-row');
                }
                
                let visibleRows = [];
                rows.forEach(row => {
                    let show = true;
                    inputs.forEach(inp => {
                        const filterVal = inp.value.toLowerCase().trim();
                        const colIdx = parseInt(inp.getAttribute('data-col'));
                        if (filterVal !== "") {
                            // Find cell based on structure
                            const cell = table.tagName && table.tagName.toLowerCase() === 'table' ? row.children[colIdx] : row.children[colIdx];
                            if (cell) {
                                const text = cell.textContent.toLowerCase() || cell.innerText.toLowerCase();
                                if (text.indexOf(filterVal) === -1) {
                                    show = false;
                                }
                            }
                        }
                    });
                    
                    if (show) {
                        visibleRows.push(row);
                    } else {
                        row.style.setProperty('display', 'none', 'important');
                    }
                });
                
                const state = paginationState[type];
                state.filteredRows = visibleRows;
                state.totalPages = Math.ceil(visibleRows.length / state.rowsPerPage) || 1;
                
                if (state.currentPage > state.totalPages) {
                    state.currentPage = state.totalPages || 1;
                }
                
                renderPage(type);
            }"""

text = re.sub(r'function filterApprovalTable\(tableId\)\s*\{.*?(?=function changeRowsPerPage)', new_filter_fn + '\n\n            ', text, flags=re.DOTALL)

# Fix tableId checks in changeRowsPerPage
text = text.replace("const tableId = type === 'approval' ? 'tblApprovals' : 'tblHistory';", "const tableId = type === 'approval' ? 'tableApproval' : 'tblHistory';")

# Fix initPage
text = text.replace("filterApprovalTable('tblApprovals');", "filterApprovalTable('tableApproval');")

with open('OTApproval.aspx', 'w', encoding='utf-8') as f:
    f.write(text)

print("Fixed Javascript for filter and pagination in OTApproval.aspx")
