<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="BranchLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.BranchLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/BranchLedger.css">
        <link href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container">
            <div class="page-header-section">
                <div class="header-content">
                    <h1>Branch Overview</h1>
                </div>
                <div class="header-actions">
                    <asp:LinkButton ID="ExportCSVLinkButton" runat="server" CssClass="btn-outline"
                        OnClick="ExportCSVLinkButton_Click">
                        <i class="fas fa-file-export"></i> Export CSV
                    </asp:LinkButton>
                    <asp:LinkButton ID="PrintPageLinkButton" runat="server" CssClass="btn-outline"
                        OnClientClick="window.print(); return false;">
                        <i class="fas fa-print"></i> Print
                    </asp:LinkButton>
                </div>
            </div>

            <div class="list-header">
                <div id="th_col_0" style="position: relative;">
                    <div class="col-filter-container">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Branch Name</span>
                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterBranchName')"></i>
                        <div id="filterBranchName" class="filter-dropdown" onclick="event.stopPropagation()">
                            <input type="text" placeholder="Search Branch..." onkeyup="filterLedgerCards(this, 0)" />
                        </div>
                    </div>
                </div>
                <div id="th_col_1" style="position: relative;">
                    <div class="col-filter-container">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Location</span>
                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterLocation')"></i>
                        <div id="filterLocation" class="filter-dropdown" onclick="event.stopPropagation()">
                            <input type="text" placeholder="Search Location..." onkeyup="filterLedgerCards(this, 1)" />
                        </div>
                    </div>
                </div>
                <div id="th_col_2" style="position: relative;">
                    <div class="col-filter-container">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Branch Owner</span>
                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOwner')"></i>
                        <div id="filterOwner" class="filter-dropdown" onclick="event.stopPropagation()">
                            <input type="text" placeholder="Search Owner..." onkeyup="filterLedgerCards(this, 2)" />
                        </div>
                    </div>
                </div>
                <div id="th_col_3" style="position: relative;">
                    <div class="col-filter-container">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Phone Number</span>
                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPhone')"></i>
                        <div id="filterPhone" class="filter-dropdown" onclick="event.stopPropagation()">
                            <input type="text" placeholder="Search Phone..." onkeyup="filterLedgerCards(this, 3)" />
                        </div>
                    </div>
                </div>
                <div id="th_col_4" style="position: relative;">
                    <div class="col-filter-container">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Payment Method</span>
                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPayment')"></i>
                        <div id="filterPayment" class="filter-dropdown" onclick="event.stopPropagation()">
                            <input type="text" placeholder="Search Payment..." onkeyup="filterLedgerCards(this, 4)" />
                        </div>
                    </div>
                </div>
                <div id="th_col_5" style="position: relative;">
                    <div class="col-filter-container" style="justify-content: space-between;">
                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Monthly Rent</span>
                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                        <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                            <div class="customize-header">
                                <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                            </div>
                            <div class="customize-body" style="text-align: left;">
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(0, this.checked)" />
                                    <span>Branch Name</span>
                                </label>
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(1, this.checked)" />
                                    <span>Location</span>
                                </label>
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(2, this.checked)" />
                                    <span>Branch Owner</span>
                                </label>
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(3, this.checked)" />
                                    <span>Phone Number</span>
                                </label>
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(4, this.checked)" />
                                    <span>Payment Method</span>
                                </label>
                                <label class="customize-option">
                                    <input type="checkbox" checked onchange="toggleCardColVisibility(5, this.checked)" />
                                    <span>Monthly Rent</span>
                                </label>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="entries-list">
                <div class="branch-row-container">
                    <div class="branch-card">
                        <div class="branch-name">Head Office</div>
                        <div class="location-val">New York, NY</div>
                        <div class="owner-name">Guna G</div>
                        <div class="phone-val">+1 (555) 123-4567</div>
                        <div class="payment-method-wrapper">
                            <span class="payment-pill pill-bank">Bank Transfer</span>
                            <button type="button" class="toggle-details-btn"
                                onclick="toggleDetails(this, 'bankDetails1')">
                                <i class="fas fa-chevron-down"></i>
                            </button>
                        </div>
                        <div class="rent-val">&#8377;5,000</div>
                    </div>
                    <div id="bankDetails1" class="details-box">
                        <div class="detail-header">
                            <i class="fas fa-credit-card"></i>
                            <span>Payment Method</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Bank</span>
                            <span class="detail-value">Chase Bank</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">IFSC</span>
                            <span class="detail-value">CHAS000123</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Account Number</span>
                            <span class="detail-value highlight">998877665544</span>
                        </div>
                    </div>
                </div>
                <div class="branch-row-container">
                    <div class="branch-card">
                        <div class="branch-name">Downtown Branch</div>
                        <div class="location-val">Manhattan, NY</div>
                        <div class="owner-name">John Doe</div>
                        <div class="phone-val">+1 (555) 987-6543</div>
                        <div class="payment-method-wrapper">
                            <span class="payment-pill pill-bank">Bank Transfer</span>
                            <button type="button" class="toggle-details-btn"
                                onclick="toggleDetails(this, 'bankDetails2')">
                                <i class="fas fa-chevron-down"></i>
                            </button>
                        </div>
                        <div class="rent-val">&#8377;4,200</div>
                    </div>
                    <div id="bankDetails2" class="details-box">
                        <div class="detail-header">
                            <i class="fas fa-credit-card"></i>
                            <span>Payment Method</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Bank</span>
                            <span class="detail-value">Wells Fargo</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">IFSC</span>
                            <span class="detail-value">WFUR000456</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Account Number</span>
                            <span class="detail-value highlight">112233445566</span>
                        </div>
                    </div>
                </div>
                <div class="branch-row-container">
                    <div class="branch-card">
                        <div class="branch-name">Westside Branch</div>
                        <div class="location-val">Jersey City, NJ</div>
                        <div class="owner-name">Jane Smith</div>
                        <div class="phone-val">+1 (555) 456-7890</div>
                        <div class="payment-method-wrapper">
                            <span class="payment-pill pill-cash">Cash</span>
                            <button type="button" class="toggle-details-btn"
                                onclick="toggleDetails(this, 'cashDetails1')">
                                <i class="fas fa-chevron-down"></i>
                            </button>
                        </div>
                        <div class="rent-val">&#8377;3,500</div>
                    </div>
                    <div id="cashDetails1" class="details-box">
                        <div class="detail-header">
                            <i class="fas fa-money-bill-wave"></i>
                            <span>Payment Method</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Type</span>
                            <span class="detail-value">Cash Payment</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Receipt No</span>
                            <span class="detail-value">RCP-2026-003</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Payer</span>
                            <span class="detail-value highlight">Finance Dept</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script>
            function toggleDetails(btn, id) {
                var detailsBox = document.getElementById(id);
                if (!detailsBox) return;
                var isActive = detailsBox.classList.contains('active');
                if (isActive) { detailsBox.classList.remove('active'); btn.classList.remove('active'); }
                else { detailsBox.classList.add('active'); btn.classList.add('active'); }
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
                const rows = document.querySelectorAll('.entries-list .branch-row-container');

                rows.forEach(row => {
                    const card = row.querySelector('.branch-card');
                    if (card) {
                        const child = card.children[colIndex];
                        if (child) {
                            const txtValue = child.textContent || child.innerText;
                            row.style.display = txtValue.toUpperCase().indexOf(filter) > -1 ? '' : 'none';
                        }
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
            const colWidths = ['2fr', '1.5fr', '1.5fr', '1.5fr', '1.5fr', '1fr'];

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
                const cards = document.querySelectorAll('.branch-card');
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
