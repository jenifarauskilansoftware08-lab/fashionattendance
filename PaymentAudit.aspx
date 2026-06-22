<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="PaymentAudit.aspx.vb"
    Inherits="AttendanceHRSoftware.PaymentAudit" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/PaymentAudit.css?v=1.1">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <link href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container">
            <div class="page-header-section">
                <div class="header-content">
                    <asp:Label ID="lblPageTitle" runat="server" Text="Detailed Payment Ledger" CssClass="h1-title">
                    </asp:Label>
                    <asp:Label ID="lblPageDescription" runat="server"
                        Text="A detailed log of all payments and advances." CssClass="p-description"></asp:Label>
                </div>
                <div class="filter-group">
                    <div class="filter-item">
                        <asp:Label ID="lblFilterFrom" runat="server" Text="FROM:" CssClass="filter-label"></asp:Label>
                        <div class="date-input-container">
                            <asp:TextBox ID="txtFromDate" runat="server" Text="31-01-2026" CssClass="date-input"
                                AutoPostBack="true" OnTextChanged="DateChanged">
                            </asp:TextBox>
                            <i class="far fa-calendar-alt" style="cursor:pointer;"
                                onclick="var fp = this.previousElementSibling._flatpickr; if(fp) fp.open();"></i>
                        </div>
                    </div>
                    <div class="filter-item">
                        <asp:Label ID="lblFilterTo" runat="server" Text="TO:" CssClass="filter-label"></asp:Label>
                        <div class="date-input-container">
                            <asp:TextBox ID="txtToDate" runat="server" Text="27-02-2026" CssClass="date-input"
                                AutoPostBack="true" OnTextChanged="DateChanged">
                            </asp:TextBox>
                            <i class="far fa-calendar-alt" style="cursor:pointer;"
                                onclick="var fp = this.previousElementSibling._flatpickr; if(fp) fp.open();"></i>
                        </div>
                    </div>
                </div>
            </div>

            <asp:UpdatePanel ID="upLedger" runat="server">
                <ContentTemplate>
                    <div class="ledger-content">
                        <div class="ledger-table-container">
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
                                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Worked</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterWorked')"></i>
                                        <div id="filterWorked" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Worked..." onkeyup="filterLedgerCards(this, 2)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_3" style="position: relative;">
                                    <div class="col-filter-container">
                                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Gross</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterGross')"></i>
                                        <div id="filterGross" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Gross..." onkeyup="filterLedgerCards(this, 3)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_4" style="position: relative;">
                                    <div class="col-filter-container">
                                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Deduction</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDeduction')"></i>
                                        <div id="filterDeduction" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Ded..." onkeyup="filterLedgerCards(this, 4)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_5" style="position: relative;">
                                    <div class="col-filter-container">
                                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Advance</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAdvance')"></i>
                                        <div id="filterAdvance" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Adv..." onkeyup="filterLedgerCards(this, 5)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_6" style="position: relative;">
                                    <div class="col-filter-container">
                                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Mode</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterMode')"></i>
                                        <div id="filterMode" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Mode..." onkeyup="filterLedgerCards(this, 6)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_7" style="position: relative;">
                                    <div class="col-filter-container" style="justify-content: space-between;">
                                        <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; letter-spacing: 0.1em;">Net Paid</span>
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
                                                    <span>Worked</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleCardColVisibility(3, this.checked)" />
                                                    <span>Gross</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleCardColVisibility(4, this.checked)" />
                                                    <span>Deduction</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleCardColVisibility(5, this.checked)" />
                                                    <span>Advance</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleCardColVisibility(6, this.checked)" />
                                                    <span>Mode</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleCardColVisibility(7, this.checked)" />
                                                    <span>Net Paid</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <asp:Repeater ID="rptPayments" runat="server">
                                <ItemTemplate>
                                    <div class="entry-card">
                                        <div class="employee-info">
                                            <div class="avatar-wrapper">
                                                <%# GetStaffAvatar(Eval("PhotoUrl"), Eval("AvatarStyle"),
                                                    Eval("Initials")) %>
                                                    <div class="status-dot"></div>
                                            </div>
                                            <div class="emp-details">
                                                <span class="name">
                                                    <%# Eval("Name") %>
                                                </span>
                                                <span class="id">
                                                    <%# Eval("EmployeeId") %>
                                                </span>
                                            </div>
                                        </div>
                                        <div class="val-cell">
                                            <%# Eval("PaymentDate", "{0:dd-MM-yyyy}" ) %>
                                        </div>
                                        <div class="val-cell">
                                            <%# Eval("WorkedDays") %> Days
                                        </div>
                                        <div class="money">&#8377;<%# Eval("GrossPay", "{0:N2}" ) %>
                                        </div>
                                        <div class="deduction">-&#8377;<%# Eval("Deductions", "{0:N2}" ) %>
                                        </div>
                                        <div class="money">&#8377;<%# Eval("Advance", "{0:N2}" ) %>
                                        </div>
                                        <div class="val-cell">
                                            <%# Eval("Mode") %>
                                        </div>
                                        <div class="net-paid" style="font-weight: 800;">&#8377;<%#
                                                Eval("Amount", "{0:N2}" ) %>
                                        </div>
                                    </div>
                                </ItemTemplate>
                                <FooterTemplate>
                                    <asp:PlaceHolder runat="server" Visible='<%# rptPayments.Items.Count = 0 %>'>
                                        <div
                                            style="text-align:center; padding:40px; color:#94a3b8; background:#fff; border-radius:12px; margin-top:10px; border:1px dashed #e2e8f0;">
                                            <i class="fas fa-search"
                                                style="font-size:2rem; margin-bottom:12px; opacity:0.3; display:block;"></i>
                                            No payment records found for the selected period.
                                        </div>
                                    </asp:PlaceHolder>
                                </FooterTemplate>
                            </asp:Repeater>
                        </div>

                        <div class="grand-total-footer">
                            <asp:Label ID="lblFooterLabel" runat="server" Text="GRAND TOTAL PAID (SALARY)"
                                CssClass="footer-label">
                            </asp:Label>
                            <asp:Label ID="lblFooterValue" runat="server" Text="&#8377;0.00" CssClass="footer-value">
                            </asp:Label>
                        </div>
                    </div>


                </ContentTemplate>
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="txtFromDate" EventName="TextChanged" />
                    <asp:AsyncPostBackTrigger ControlID="txtToDate" EventName="TextChanged" />
                </Triggers>
            </asp:UpdatePanel>
            <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
            <script>
                document.addEventListener('DOMContentLoaded', function () {
                    initDatePickers();
                });

                function initDatePickers() {
                    flatpickr("#<%= txtFromDate.ClientID %>", {
                        dateFormat: "d-m-Y",
                        allowInput: true,
                        onChange: function (selectedDates, dateStr, instance) {
                            if (dateStr.length === 10) {
                                setTimeout(function () { __doPostBack('<%= txtFromDate.UniqueID %>', ''); }, 10);
                            }
                        }
                    });

                    flatpickr("#<%= txtToDate.ClientID %>", {
                        dateFormat: "d-m-Y",
                        allowInput: true,
                        onChange: function (selectedDates, dateStr, instance) {
                            if (dateStr.length === 10) {
                                setTimeout(function () { __doPostBack('<%= txtToDate.UniqueID %>', ''); }, 10);
                            }
                        }
                    });
                }

                if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                    var prm = Sys.WebForms.PageRequestManager.getInstance();
                    prm.add_endRequest(function () {
                        initDatePickers();
                        // Re-apply visibility of hidden columns after UpdatePanel postback
                        applySavedVisibility();
                    });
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
                    const cards = document.querySelectorAll('.entry-card');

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

                let activeCols = [true, true, true, true, true, true, true, true];
                const colWidths = ['2.5fr', '1fr', '1fr', '1fr', '1fr', '1fr', '1fr', '1.5fr'];

                function toggleCardColVisibility(colIndex, show) {
                    activeCols[colIndex] = show;
                    applySavedVisibility();
                }

                function applySavedVisibility() {
                    // Update the CSS Grid column template dynamically
                    const newGridTemplate = activeCols.map((active, index) => active ? colWidths[index] : '').filter(val => val !== '').join(' ');

                    // Set grid template on the header
                    const header = document.querySelector('.list-header');
                    if (header) {
                        header.style.gridTemplateColumns = newGridTemplate;
                    }

                    // Set grid template on all cards
                    const cards = document.querySelectorAll('.entry-card');
                    cards.forEach(card => {
                        card.style.gridTemplateColumns = newGridTemplate;
                    });

                    // Toggle display on header cells
                    activeCols.forEach((active, index) => {
                        const headerCell = document.getElementById('th_col_' + index);
                        if (headerCell) {
                            headerCell.style.display = active ? '' : 'none';
                        }
                    });

                    // Toggle display on body cells
                    cards.forEach(card => {
                        activeCols.forEach((active, index) => {
                            const cell = card.children[index];
                            if (cell) {
                                cell.style.display = active ? '' : 'none';
                            }
                        });
                    });
                }

                // Close filter dropdowns when clicking outside
                document.addEventListener('click', function () {
                    const allDropdowns = document.querySelectorAll('.filter-dropdown');
                    allDropdowns.forEach(d => d.classList.remove('show'));
                });
            </script>
        </div>
    </asp:Content>