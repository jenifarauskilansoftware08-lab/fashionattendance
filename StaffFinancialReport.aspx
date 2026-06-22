<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="StaffFinancialReport.aspx.vb"
    Inherits="AttendanceHRSoftware.StaffFinancialReport" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap"
            rel="stylesheet">
        <link href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
        <script type="text/javascript">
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

            function filterLedgerTable(input, colIndex) {
                const filter = input.value.toUpperCase();
                const cards = document.querySelectorAll('.financial-row:not(.total-row)');

                cards.forEach(card => {
                    const cell = card.children[colIndex];
                    if (cell) {
                        const txtValue = cell.textContent || cell.innerText;
                        card.style.display = txtValue.toUpperCase().indexOf(filter) > -1 ? '' : 'none';
                    }
                });
            }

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
            const colWidths = ['1fr', '1fr', '1fr', '1fr', '1.2fr', '1fr'];

            function toggleCardColVisibility(colIndex, show) {
                activeCols[colIndex] = show;
                applySavedVisibility();
            }

            function applySavedVisibility() {
                const newGridTemplate = activeCols.map((active, index) => active ? colWidths[index] : '').filter(val => val !== '').join(' ');

                const header = document.querySelector('.table-header-grid');
                if (header) {
                    header.style.gridTemplateColumns = newGridTemplate;
                }

                const cards = document.querySelectorAll('.financial-row');
                cards.forEach(card => {
                    card.style.gridTemplateColumns = newGridTemplate;
                });

                activeCols.forEach((active, index) => {
                    const headerCell = document.getElementById('th_col_' + index);
                    if (headerCell) {
                        headerCell.style.display = active ? '' : 'none';
                    }
                });

                cards.forEach(card => {
                    activeCols.forEach((active, index) => {
                        const cell = card.children[index];
                        if (cell) {
                            cell.style.display = active ? '' : 'none';
                        }
                    });
                });
            }

            document.addEventListener('DOMContentLoaded', function () {
                applySavedVisibility();
            });

            document.addEventListener('click', function () {
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => d.classList.remove('show'));
            });
        </script>
        <style>
            /* Root variables for consistent theming */
            :root {
                --report-bg: #f8f9fa;
                --text-primary: #1e293b;
                --card-bg: #ffffff;
                --accent-brown: #a16207;
                --accent-orange: #d97706;
                --stat-card-gradient: linear-gradient(135deg, #c25807 0%, #d97706 100%);
                --report-radius: 16px;
            }

            .report-page {
                color: var(--text-primary);
                padding-bottom: 2rem;
            }

            /* Stats Row Layout */
            .stats-row {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
                gap: 1.5rem;
                margin-bottom: 2.5rem;
            }

            .stat-wrapper {
                background: white;
                border-radius: 24px;
                padding: 0.75rem;
                box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
                display: flex;
                flex-direction: column;
                transition: transform 0.2s;
            }

            .stat-card-inner {
                background: var(--stat-card-gradient);
                border-radius: 18px;
                padding: 1.25rem;
                color: white;
                height: 100%;
                min-height: 120px;
                display: flex;
                flex-direction: column;
                justify-content: space-between;
            }

            .stat-header {
                display: flex;
                align-items: center;
                gap: 0.75rem;
                margin-bottom: 1rem;
            }

            .icon-circle {
                width: 36px;
                height: 36px;
                background: rgba(255, 255, 255, 0.2);
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 0.95rem;
                backdrop-filter: blur(4px);
            }

            .stat-title {
                font-size: 0.75rem;
                font-weight: 800;
                text-transform: uppercase;
                letter-spacing: 0.02em;
            }

            .stat-main-value {
                display: flex;
                flex-direction: column;
                gap: 0.25rem;
                padding-left: 0.5rem;
                border-left: 2px solid rgba(255, 255, 255, 0.3);
            }

            .value-large {
                font-size: 2.2rem;
                font-weight: 800;
                line-height: 1;
            }

            .value-sub {
                font-size: 0.65rem;
                font-weight: 600;
                text-transform: uppercase;
                opacity: 0.9;
            }

            .stat-footer-external {
                margin-top: 0.75rem;
                background: #f8fafc;
                border-radius: 12px;
                padding: 0.5rem;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 0.5rem;
                color: #b45309;
                font-size: 0.75rem;
                font-weight: 700;
                text-transform: uppercase;
            }

            /* Main Content Area */
            .report-content-body {
                background: white;
                border-radius: 24px;
                padding: 2rem;
                box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
                border: 1px solid #f1f5f9;
            }

            .page-header-alt {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 2rem;
                flex-wrap: wrap;
                gap: 1.5rem;
            }

            .title-group h1 {
                font-size: 1.5rem;
                font-weight: 800;
                color: #111827;
                margin: 0;
            }

            .title-group p {
                font-size: 0.9rem;
                color: #64748b;
                margin: 0;
            }

            .controls-container {
                display: flex;
                gap: 1.5rem;
                align-items: center;
                flex-wrap: wrap;
            }

            .control-group {
                display: flex;
                align-items: center;
                gap: 0.75rem;
            }

            .control-label {
                font-size: 0.75rem;
                font-weight: 800;
                color: #94a3b8;
                text-transform: uppercase;
            }

            .custom-select {
                padding: 0.6rem 1rem;
                background: #f8fafc;
                border: 1px solid #e2e8f0;
                border-radius: 10px;
                font-size: 0.85rem;
                font-weight: 600;
                color: #1e293b;
                outline: none;
                cursor: pointer;
                min-width: 150px;
            }

            .btn-print-report {
                background: #c25807;
                color: white;
                border: none;
                padding: 0.75rem 1.5rem;
                border-radius: 10px;
                font-weight: 700;
                font-size: 0.85rem;
                cursor: pointer;
                display: flex;
                align-items: center;
                gap: 0.6rem;
                transition: all 0.2s;
                text-decoration: none;
            }

            .btn-print-report:hover {
                background: #a14a06;
                transform: translateY(-2px);
                color: white;
            }

            .report-summary-box {
                background: #fff9f5;
                padding: 1.5rem;
                border-radius: 16px;
                margin-bottom: 2rem;
                border-left: 4px solid #d97706;
            }

            .summary-title {
                font-size: 1.1rem;
                font-weight: 800;
                color: #1e293b;
                margin-bottom: 0.25rem;
                display: block;
            }

            .summary-subtitle {
                font-size: 0.85rem;
                font-weight: 600;
                color: #94a3b8;
                display: block;
            }

            /* Responsive Table */
            .financial-table-wrapper {
                overflow-x: auto;
            }

            .table-header-grid {
                display: grid;
                grid-template-columns: 1fr 1fr 1fr 1fr 1.2fr 1fr;
                padding: 1rem 1.5rem;
                background: #fff5eb;
                border-radius: 12px;
                margin-bottom: 1rem;
                font-size: 0.75rem;
                font-weight: 800;
                color: #c2410c;
                text-transform: uppercase;
            }

            .financial-row {
                display: grid;
                grid-template-columns: 1fr 1fr 1fr 1fr 1.2fr 1fr;
                align-items: center;
                padding: 1.25rem 1.5rem;
                background: white;
                border: 1px solid #f1f5f9;
                border-radius: 16px;
                margin-bottom: 1rem;
                transition: all 0.2s;
            }

            .financial-row:hover {
                transform: translateY(-2px);
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.03);
                border-color: #d97706;
            }

            .cell-month {
                font-weight: 800;
                color: #1e293b;
            }

            .cell-value {
                font-weight: 700;
                color: #475569;
            }

            .cell-paid {
                color: #10b981;
            }

            .cell-deduction {
                color: #ef4444;
            }

            .payment-mode-badge {
                background: #ecfdf5;
                color: #059669;
                padding: 0.4rem 1rem;
                border-radius: 8px;
                font-size: 0.75rem;
                font-weight: 800;
            }

            .total-row {
                background: #fffbf5 !important;
                border: 2px solid #fdba74 !important;
                margin-top: 1.5rem !important;
                box-shadow: 0 4px 15px rgba(217, 119, 6, 0.1) !important;
            }

            .total-row .cell-month {
                color: #92400e !important;
                font-size: 1rem;
            }

            .total-row .cell-value {
                color: #1e293b !important;
                font-weight: 800 !important;
                font-size: 0.95rem;
            }

            .total-row .cell-deduction {
                color: #dc2626 !important;
            }

            @media screen and (max-width: 992px) {

                .table-header-grid,
                .financial-row {
                    grid-template-columns: repeat(2, 1fr);
                    gap: 1rem;
                }

                .table-header-grid {
                    display: none;
                }

                .financial-row {
                    padding: 1.5rem;
                }
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4 report-page">
            <!-- Dashboard Header -->
            <header class="page-header-alt">
                <div class="title-group">
                    <h1 class="page-title">Staff Financial Report</h1>
                    <p class="page-subtitle">Generate a 12-month salary report for an employee.</p>
                </div>
                <div class="controls-container">
                    <div class="control-group">
                        <span class="control-label">EMPLOYEE:</span>
                        <asp:DropDownList ID="EmployeeSelect" runat="server" CssClass="custom-select"
                            AutoPostBack="True" OnSelectedIndexChanged="EmployeeSelect_SelectedIndexChanged">
                        </asp:DropDownList>
                    </div>
                    <div class="control-group">
                        <span class="control-label">FINANCIAL YEAR:</span>
                        <asp:DropDownList ID="YearSelect" runat="server" CssClass="custom-select" AutoPostBack="True"
                            OnSelectedIndexChanged="YearSelect_SelectedIndexChanged"></asp:DropDownList>
                    </div>
                    <asp:LinkButton ID="PrintReportLinkButton" runat="server" CssClass="btn-print-report"
                        OnClick="PrintReportButton_Click">
                        <i class="fas fa-print"></i> Print Report
                    </asp:LinkButton>
                </div>
            </header>

            <!-- Stats Overview -->
            <div class="stats-row">
                <div class="stat-wrapper">
                    <div class="stat-card-inner">
                        <div class="stat-header">
                            <div class="icon-circle"><i class="fas fa-wallet"></i></div>
                            <span class="stat-title">TOTAL PAYOUTS</span>
                        </div>
                        <div class="stat-main-value">
                            <asp:Label ID="lblTotalPayoutsValue" runat="server" CssClass="value-large" Text="&#8377;4.2L">
                            </asp:Label>
                            <asp:Label ID="lblTotalPayoutsSub" runat="server" CssClass="value-sub"
                                Text="DISBURSED IN FEB"></asp:Label>
                        </div>
                    </div>
                    <div class="stat-footer-external">
                        <i class="fas fa-check-circle"></i>
                        <asp:Label ID="lblPayoutsStatus" runat="server" Text="ALL CLEARED"></asp:Label>
                    </div>
                </div>

                <div class="stat-wrapper">
                    <div class="stat-card-inner" style="background: linear-gradient(135deg, #ea580c 0%, #c2410c 100%);">
                        <div class="stat-header">
                            <div class="icon-circle"><i class="fas fa-hand-holding-usd"></i></div>
                            <span class="stat-title">PENDING ADVANCES</span>
                        </div>
                        <div class="stat-main-value">
                            <asp:Label ID="lblPendingAdvancesValue" runat="server" CssClass="value-large" Text="&#8377;15K">
                            </asp:Label>
                            <asp:Label ID="lblPendingAdvancesSub" runat="server" CssClass="value-sub"
                                Text="OUTSTANDING BALANCE"></asp:Label>
                        </div>
                    </div>
                    <div class="stat-footer-external">
                        <i class="fas fa-user-friends"></i>
                        <asp:Label ID="lblPendingAdvancesStatus" runat="server" Text="8 STAFF MEMBERS"></asp:Label>
                    </div>
                </div>
            </div>

            <!-- Main Report Table Section -->
            <div class="report-content-body">
                <div class="report-summary-box">
                    <asp:Label ID="lblSummaryTitle" runat="server" CssClass="summary-title"
                        Text="Financial Report for John Doe"></asp:Label>
                    <asp:Label ID="lblSummarySubtitle" runat="server" CssClass="summary-subtitle"
                        Text="Financial Year: Apr 2025 - Mar 2026"></asp:Label>
                </div>

                <div class="financial-table-wrapper">
                    <div class="table-header-grid">
                        <div id="th_col_0">
                            <div class="col-filter-container">
                                <span>Month</span>
                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterMonth')"></i>
                                <div id="filterMonth" class="filter-dropdown" onclick="event.stopPropagation()">
                                    <input type="text" placeholder="Search month..." onkeyup="filterLedgerTable(this, 0)" />
                                </div>
                            </div>
                        </div>
                        <div id="th_col_1" style="justify-content: flex-end; text-align: right;">
                            <div class="col-filter-container" style="justify-content: flex-end;">
                                <span>Net Salary</span>
                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterNetSalary')"></i>
                                <div id="filterNetSalary" class="filter-dropdown" onclick="event.stopPropagation()">
                                    <input type="text" placeholder="Search..." onkeyup="filterLedgerTable(this, 1)" />
                                </div>
                            </div>
                        </div>
                        <div id="th_col_2" style="justify-content: flex-end; text-align: right;">
                            <div class="col-filter-container" style="justify-content: flex-end;">
                                <span>Amount Paid</span>
                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAmountPaid')"></i>
                                <div id="filterAmountPaid" class="filter-dropdown" onclick="event.stopPropagation()">
                                    <input type="text" placeholder="Search..." onkeyup="filterLedgerTable(this, 2)" />
                                </div>
                            </div>
                        </div>
                        <div id="th_col_3" style="justify-content: flex-end; text-align: right;">
                            <div class="col-filter-container" style="justify-content: flex-end;">
                                <span>Deductions</span>
                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDeductions')"></i>
                                <div id="filterDeductions" class="filter-dropdown" onclick="event.stopPropagation()">
                                    <input type="text" placeholder="Search..." onkeyup="filterLedgerTable(this, 3)" />
                                </div>
                            </div>
                        </div>
                        <div id="th_col_4" style="justify-content: center; text-align: center;">
                            <div class="col-filter-container" style="justify-content: center;">
                                <span>Payment Date</span>
                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPayment')"></i>
                                <div id="filterPayment" class="filter-dropdown" onclick="event.stopPropagation()">
                                    <input type="text" placeholder="Search date..." onkeyup="filterLedgerTable(this, 4)" />
                                </div>
                            </div>
                        </div>
                        <div id="th_col_5" style="display: flex; justify-content: flex-end; align-items: center; width: 100%;">
                            <div class="col-filter-container" style="justify-content: flex-end;">
                                <span>Mode</span>
                                <i class="fas fa-cog filter-trigger" onclick="toggleCustomizeMenu(event)"></i>
                                <div id="customizeMenu" class="filter-dropdown pull-right" onclick="event.stopPropagation()">
                                    <div class="dropdown-header-title">Customize Columns</div>
                                    <div class="dropdown-checkbox-item">
                                        <input type="checkbox" id="col_0" checked onclick="toggleCardColVisibility(0, this.checked)" />
                                        <label for="col_0">Month</label>
                                    </div>
                                    <div class="dropdown-checkbox-item">
                                        <input type="checkbox" id="col_1" checked onclick="toggleCardColVisibility(1, this.checked)" />
                                        <label for="col_1">Net Salary</label>
                                    </div>
                                    <div class="dropdown-checkbox-item">
                                        <input type="checkbox" id="col_2" checked onclick="toggleCardColVisibility(2, this.checked)" />
                                        <label for="col_2">Amount Paid</label>
                                    </div>
                                    <div class="dropdown-checkbox-item">
                                        <input type="checkbox" id="col_3" checked onclick="toggleCardColVisibility(3, this.checked)" />
                                        <label for="col_3">Deductions</label>
                                    </div>
                                    <div class="dropdown-checkbox-item">
                                        <input type="checkbox" id="col_4" checked onclick="toggleCardColVisibility(4, this.checked)" />
                                        <label for="col_4">Payment Date</label>
                                    </div>
                                    <div class="dropdown-checkbox-item">
                                        <input type="checkbox" id="col_5" checked onclick="toggleCardColVisibility(5, this.checked)" />
                                        <label for="col_5">Mode</label>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div id="financialRegistryContainer" runat="server">
                        <asp:Repeater ID="rptFinancialReport" runat="server">
                            <ItemTemplate>
                                <div class="financial-row">
                                    <span class="cell-month">
                                        <%# Eval("MonthName") %>
                                    </span>
                                    <span class="cell-value text-end pe-4">
                                        <%# Eval("NetSalaryFormatted") %>
                                    </span>
                                    <span class="cell-value cell-paid text-end pe-4">
                                        <%# Eval("AmountPaidFormatted") %>
                                    </span>
                                    <span class="cell-value cell-deduction text-end pe-4">(<%#
                                            Eval("DeductionsFormatted") %>)</span>
                                    <span class="cell-value text-center">
                                        <%# Eval("PaymentDateFormatted") %>
                                    </span>
                                    <div class="text-center"><span class="payment-mode-badge">
                                            <%# Eval("PaymentMode") %>
                                        </span></div>
                                </div>
                            </ItemTemplate>
                            <FooterTemplate>
                                <div class="financial-row total-row">
                                    <span class="cell-month">TOTAL</span>
                                    <span class="cell-value text-end pe-4">
                                        <%= TotalNetSalary %>
                                    </span>
                                    <span class="cell-value cell-paid text-end pe-4">
                                        <%= TotalAmountPaid %>
                                    </span>
                                    <span class="cell-value cell-deduction text-end pe-4">(<%= TotalDeductions %>
                                            )</span>
                                    <span class="cell-value text-center">-</span>
                                    <div class="text-center">-</div>
                                </div>
                            </FooterTemplate>
                        </asp:Repeater>

                        <asp:PlaceHolder ID="phEmptyState" runat="server" Visible="false">
                            <div class="text-center py-5">
                                <i class="fas fa-file-invoice-dollar fa-3x text-muted mb-3 opacity-20"></i>
                                <p class="text-muted fw-bold">No financial data found for this period.</p>
                            </div>
                        </asp:PlaceHolder>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>