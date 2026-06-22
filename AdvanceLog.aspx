<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="AdvanceLog.aspx.vb"
    Inherits="AttendanceHRSoftware.AdvanceLog" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/AdvanceLog.css">
        <link href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container">
            <div class="page-header-section">
                <div class="header-content">
                    <h1>Advance Entries Log</h1>
                    <p>Tracking employee salary advances and deduction plans.</p>
                </div>
                <asp:LinkButton ID="btnAddAdvance" runat="server" CssClass="add-btn"
                    OnClientClick="openModal(); return false;">
                    <i class="fas fa-plus"></i>
                    ADD ADVANCE ENTRY
                </asp:LinkButton>
            </div>

            <div class="list-header">
                <div id="th_col_0" style="position: relative;">
                    <div class="col-filter-container">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Employee</span>
                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmp')"></i>
                        <div id="filterEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                            <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerCards(this, 0)" />
                        </div>
                    </div>
                </div>
                <div id="th_col_1" style="position: relative;">
                    <div class="col-filter-container">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Date</span>
                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                        <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                            <input type="text" placeholder="Search Date..." onkeyup="filterLedgerCards(this, 1)" />
                        </div>
                    </div>
                </div>
                <div id="th_col_2" style="position: relative;">
                    <div class="col-filter-container">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Amount</span>
                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAmount')"></i>
                        <div id="filterAmount" class="filter-dropdown" onclick="event.stopPropagation()">
                            <input type="text" placeholder="Search Amount..." onkeyup="filterLedgerCards(this, 2)" />
                        </div>
                    </div>
                </div>
                <div id="th_col_3" style="position: relative;">
                    <div class="col-filter-container">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Mode</span>
                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterMode')"></i>
                        <div id="filterMode" class="filter-dropdown" onclick="event.stopPropagation()">
                            <input type="text" placeholder="Search Mode..." onkeyup="filterLedgerCards(this, 3)" />
                        </div>
                    </div>
                </div>
                <div id="th_col_4" style="position: relative;">
                    <div class="col-filter-container">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Deduction Style</span>
                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStyle')"></i>
                        <div id="filterStyle" class="filter-dropdown" onclick="event.stopPropagation()">
                            <input type="text" placeholder="Search Style..." onkeyup="filterLedgerCards(this, 4)" />
                        </div>
                    </div>
                </div>
                <div id="th_col_5" style="position: relative;">
                    <div class="col-filter-container" style="justify-content: space-between;">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Reason</span>
                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                        <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                            <div class="customize-header">
                                <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                            </div>
                            <div class="customize-body" style="text-align: left;">
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(0, this.checked)" />
                                    <span>Employee</span>
                                </label>
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(1, this.checked)" />
                                    <span>Date</span>
                                </label>
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(2, this.checked)" />
                                    <span>Amount</span>
                                </label>
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(3, this.checked)" />
                                    <span>Mode</span>
                                </label>
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(4, this.checked)" />
                                    <span>Deduction Style</span>
                                </label>
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(5, this.checked)" />
                                    <span>Reason</span>
                                </label>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="entries-list">
                <div class="entry-card">
                    <div class="employee-info">
                        <div class="avatar staff">JS</div>
                        <div class="emp-details">
                            <span class="name">Jane Smith</span>
                            <span class="id">GN/12345</span>
                        </div>
                    </div>
                    <div class="date-val">2026-02-10</div>
                    <div class="amount-val">&#8377;2,58,94,562.00</div>
                    <div><span class="badge badge-gray">Bank Transfer</span></div>
                    <div><span class="badge badge-cyan">Monthly Installments</span></div>
                    <div class="reason-val">biuygyu8</div>
                </div>
                <div class="entry-card">
                    <div class="employee-info">
                        <div class="avatar staff">JS</div>
                        <div class="emp-details">
                            <span class="name">Jane Smith</span>
                            <span class="id">GN/12345</span>
                        </div>
                    </div>
                    <div class="date-val">2026-02-10</div>
                    <div class="amount-val">&#8377;52,452.00</div>
                    <div><span class="badge badge-gray">Bank Transfer</span></div>
                    <div><span class="badge badge-cyan">Monthly Installments</span></div>
                    <div class="reason-val">byg</div>
                </div>
                <div class="entry-card">
                    <div class="employee-info">
                        <div class="avatar staff">JS</div>
                        <div class="emp-details">
                            <span class="name">Jane Smith</span>
                            <span class="id">GN/12345</span>
                        </div>
                    </div>
                    <div class="date-val">2024-06-01</div>
                    <div class="amount-val">&#8377;200.00</div>
                    <div><span class="badge badge-gray">Bank Transfer</span></div>
                    <div><span class="badge badge-cyan badge-one-time">One-time</span></div>
                    <div class="reason-val">Personal</div>
                </div>
                <div class="entry-card">
                    <div class="employee-info">
                        <div class="avatar admin">HF</div>
                        <div class="emp-details">
                            <span class="name">HRFDYL</span>
                            <span class="id">GN/00001</span>
                        </div>
                    </div>
                    <div class="date-val">2024-05-10</div>
                    <div class="amount-val">&#8377;500.00</div>
                    <div><span class="badge badge-gray">Cash</span></div>
                    <div><span class="badge badge-cyan badge-one-time">One-time</span></div>
                    <div class="reason-val">Medical Emergency</div>
                </div>
            </div>
        </div>

        <div class="modal-overlay" id="addModal" runat="server">
            <div class="modal-box">
                <div class="modal-header">
                    <h2>Add Advance Entry</h2>
                    <p>Record a new salary advance for an employee.</p>
                </div>
                <div class="form-grid">
                    <div class="form-group full">
                        <label for="<%= ddlEmployee.ClientID %>">Employee</label>
                        <asp:DropDownList ID="ddlEmployee" runat="server" CssClass="input-control">
                            <asp:ListItem Text="HRFDYL (HRFDYL)" Value="HRFDYL"></asp:ListItem>
                            <asp:ListItem Text="Jane Smith (GN/12345)" Value="GN/12345"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="form-group">
                        <label for="<%= txtDate.ClientID %>">Date</label>
                        <asp:TextBox ID="txtDate" runat="server" TextMode="Date" CssClass="input-control"
                            Text="2026-02-12"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label for="<%= txtAmount.ClientID %>">Amount (&#8377;)</label>
                        <asp:TextBox ID="txtAmount" runat="server" TextMode="Number" CssClass="input-control"
                            placeholder="0"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label for="<%= ddlPaymentMode.ClientID %>">Mode of Payment</label>
                        <asp:DropDownList ID="ddlPaymentMode" runat="server" CssClass="input-control">
                            <asp:ListItem Text="Cash" Value="Cash"></asp:ListItem>
                            <asp:ListItem Text="Bank Transfer" Value="Bank Transfer"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="form-group">
                        <label for="<%= ddlDeductionStyle.ClientID %>">Deduction Style</label>
                        <asp:DropDownList ID="ddlDeductionStyle" runat="server" CssClass="input-control">
                            <asp:ListItem Text="One-time" Value="One-time"></asp:ListItem>
                            <asp:ListItem Text="Monthly Installments" Value="Monthly Installments"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="form-group full">
                        <label for="<%= txtReason.ClientID %>">Reason</label>
                        <asp:TextBox ID="txtReason" runat="server" TextMode="MultiLine" CssClass="input-control"
                            placeholder="e.g., Medical Emergency"></asp:TextBox>
                    </div>
                </div>
                <div class="modal-actions">
                    <asp:Button ID="btnCancel" runat="server" Text="Cancel" CssClass="btn-modal btn-cancel"
                        OnClientClick="closeModal(); return false;" />
                    <asp:Button ID="btnSave" runat="server" Text="Save Entry" CssClass="btn-modal btn-save"
                        OnClick="btnSave_Click" />
                </div>
            </div>
        </div>

        <script type="text/javascript">
            function openModal() {
                var modal = document.getElementById('<%= addModal.ClientID %>');
                if (modal) modal.style.display = 'flex';
            }
            function closeModal() {
                var modal = document.getElementById('<%= addModal.ClientID %>');
                if (modal) modal.style.display = 'none';
            }

            // Column-level hamburger filtering functions
            function toggleFilter(e, id) {
                e.stopPropagation();
                const dropdown = document.getElementById(id);
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => {
                    if (d !== dropdown) d.classList.remove('show');
                });
                dropdown.classList.toggle('show');
                if (dropdown.classList.contains('show')) {
                    const input = dropdown.querySelector('input');
                    if (input) input.focus();
                }
            }

            function filterLedgerCards(input, colIndex) {
                const filter = input.value.toUpperCase();
                const cards = document.querySelectorAll('.entries-list .entry-card');

                cards.forEach(card => {
                    const child = card.children[colIndex];
                    if (child) {
                        const txtValue = child.textContent || child.innerText;
                        card.style.display = txtValue.toUpperCase().indexOf(filter) > -1 ? '' : 'none';
                    }
                });
            }

            // Column Customization Functions
            function toggleCustomizeMenu(e) {
                e.stopPropagation();
                const menu = document.getElementById('customizeMenu');
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => {
                    if (d !== menu) d.classList.remove('show');
                });
                menu.classList.toggle('show');
            }

            let activeCols = [true, true, true, true, true, true];
            const colWidths = ['2fr', '1fr', '1.5fr', '1fr', '1.5fr', '2fr'];

            function toggleCardColVisibility(colIndex, show) {
                activeCols[colIndex] = show;

                // Update the CSS Grid column template dynamically
                const newGridTemplate = activeCols.map((active, index) => active ? colWidths[index] : '').filter(val => val !== '').join(' ');

                // Set grid template on the header
                const header = document.querySelector('.list-header');
                if (header) {
                    header.style.gridTemplateColumns = newGridTemplate;
                }

                // Set grid template on all cards
                const cards = document.querySelectorAll('.entries-list .entry-card');
                cards.forEach(card => {
                    card.style.gridTemplateColumns = newGridTemplate;
                });

                // Toggle display on the individual element itself
                const headerCell = document.getElementById('th_col_' + colIndex);
                if (headerCell) {
                    headerCell.style.display = show ? '' : 'none';
                }

                cards.forEach(card => {
                    const cell = card.children[colIndex];
                    if (cell) {
                        cell.style.display = show ? '' : 'none';
                    }
                });
            }

            // Close filter dropdowns when clicking outside
            document.addEventListener('click', function () {
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => d.classList.remove('show'));
            });
        </script>
    </asp:Content>
