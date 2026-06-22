<%@ Page Title="My Payroll" Language="vb" AutoEventWireup="false" MasterPageFile="~/Site.Master" CodeBehind="empPayroll.aspx.vb" Inherits="AttendanceHRSoftware.empPayroll" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
    <link href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container-fluid py-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2 class="fw-bold mb-0">My Payroll</h2>
                <p class="text-muted">Track your earnings, deductions, and salary history.</p>
            </div>
            <div class="d-flex gap-2">
                <asp:LinkButton ID="btnRefresh" runat="server" CssClass="btn btn-outline-primary rounded-pill px-4">
                    <i class="fas fa-sync-alt me-2"></i>Refresh
                </asp:LinkButton>
            </div>
        </div>

        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0" id="LedgerTable">
                        <thead class="bg-light">
                            <tr>
                                <th class="ps-4" rowspan="2" id="th_col_0" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>MONTH</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterMonth')"></i>
                                        <div id="filterMonth" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Month..." onkeyup="filterLedgerTable(this, 0)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_1" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>EMPLOYEE NAME</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmp')"></i>
                                        <div id="filterEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerTable(this, 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_2" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>BASE SALARY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterBase')"></i>
                                        <div id="filterBase" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Base..." onkeyup="filterLedgerTable(this, 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th class="text-center" rowspan="2" id="th_col_3" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>WORKED<br/>DAYS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterWorked')"></i>
                                        <div id="filterWorked" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Worked..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th class="text-center" rowspan="2" id="th_col_4" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>WORKED<br/>SUNDAYS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterWorkSun')"></i>
                                        <div id="filterWorkSun" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Worked Sun..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th class="text-center" rowspan="2" id="th_col_5" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>SUNDAYS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterSun')"></i>
                                        <div id="filterSun" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Sundays..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th class="text-center" rowspan="2" id="th_col_6" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>C.L</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterCL')"></i>
                                        <div id="filterCL" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search C.L..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_7" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>GROSS PAY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterGross')"></i>
                                        <div id="filterGross" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Gross..." onkeyup="filterLedgerTable(this, 7)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_8" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>OT PAY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOT')"></i>
                                        <div id="filterOT" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search OT..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_9" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>SUNDAY WRK<br/>PAY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterSunWrk')"></i>
                                        <div id="filterSunWrk" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Sun Wrk..." onkeyup="filterLedgerTable(this, 9)" />
                                        </div>
                                    </div>
                                </th>
                                <th colspan="5" id="th_deductions" class="text-center border-start border-end">DEDUCTIONS</th>
                                <th rowspan="2" id="th_col_15" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>NET AMT</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterNet')"></i>
                                        <div id="filterNet" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Net..." onkeyup="filterLedgerTable(this, 15)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_16" class="pe-4 text-end" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>ACTION</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAction')"></i>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                        <div id="filterAction" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Action..." onkeyup="filterLedgerTable(this, 16)" />
                                        </div>
                                        <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                            <div class="customize-header">
                                                <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                            </div>
                                            <div class="customize-body" style="text-align: left;">
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(0, this.checked)" />
                                                    <span>MONTH</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(1, this.checked)" />
                                                    <span>EMPLOYEE NAME</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(2, this.checked)" />
                                                    <span>BASE SALARY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(3, this.checked)" />
                                                    <span>WORKED DAYS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                    <span>WORKED SUNDAYS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>SUNDAYS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>C.L</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                    <span>GROSS PAY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                    <span>OT PAY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(9, this.checked)" />
                                                    <span>SUNDAY WRK PAY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(10, this.checked)" />
                                                    <span>ESI</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(11, this.checked)" />
                                                    <span>PF</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(12, this.checked)" />
                                                    <span>Other Deduction</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(13, this.checked)" />
                                                    <span>Advance</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(14, this.checked)" />
                                                    <span>Loss of pay</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(15, this.checked)" />
                                                    <span>NET AMT</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(16, this.checked)" />
                                                    <span>ACTION</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                            <tr class="small text-muted">
                                <th id="th_col_10" class="text-center" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>ESI</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterESI')"></i>
                                        <div id="filterESI" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search ESI..." onkeyup="filterLedgerTable(this, 10)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_11" class="text-center" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>PF</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPF')"></i>
                                        <div id="filterPF" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search PF..." onkeyup="filterLedgerTable(this, 11)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_12" class="text-center" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>Other Deduction</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOtherDed')"></i>
                                        <div id="filterOtherDed" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Other Ded..." onkeyup="filterLedgerTable(this, 12)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_13" class="text-center" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>Advance</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAdv')"></i>
                                        <div id="filterAdv" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Advance..." onkeyup="filterLedgerTable(this, 13)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_14" class="border-end text-center" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>Loss of pay</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterLOP')"></i>
                                        <div id="filterLOP" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search LOP..." onkeyup="filterLedgerTable(this, 14)" />
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptSalaryHistory" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td class="ps-4 fw-bold text-primary"><%# Eval("PeriodDisplay") %></td>
                                        <td class="fw-semibold text-nowrap"><%# Eval("Name") %></td>
                                        <td>&#8377;<%# Eval("BaseSalaryVal", "{0:N2}") %></td>
                                        <td class="text-center"><%# Eval("WorkedDays") %></td>
                                        <td class="text-center"><%# Eval("WorkSundays") %></td>
                                        <td class="text-center"><%# Eval("SundaysCount") %></td>
                                        <td class="text-center"><%# Eval("CasualLeave") %></td>
                                        <td class="fw-bold">&#8377;<%# Eval("GrossPay", "{0:N2}") %></td>
                                        <td class="text-success">+&#8377;<%# Eval("OTPay", "{0:N2}") %></td>
                                        <td class="text-success">+&#8377;<%# Eval("SundayWorkedPay", "{0:N2}") %></td>
                                        
                                        <!-- Deductions -->
                                        <td class="text-danger text-center border-start"><%# If(Convert.ToBoolean(Eval("ESIEnabled")), Eval("EsiAmount", "{0:N2}"), "0.00") %></td>
                                        <td class="text-danger text-center"><%# If(Convert.ToBoolean(Eval("PFEnabled")), Eval("PFAmount", "{0:N2}"), "Not Eligible") %></td>
                                        <td class="text-danger text-center"><%# Eval("OtherDeduction", "{0:N2}") %></td>
                                        <td class="text-danger text-center"><%# Eval("Advance", "{0:N2}") %></td>
                                        <td class="text-danger text-center border-end"><%# Eval("LossOfPay", "{0:N2}") %></td>

                                        <td class="fw-bold text-primary">&#8377;<%# Eval("NetSalary", "{0:N2}") %></td>
                                        <td class="pe-4 text-end">
                                            <button type="button" class="btn btn-sm btn-primary rounded-pill px-3" onclick="<%# GetViewScript(Container.DataItem) %>">
                                                <i class="fas fa-eye me-1"></i>View
                                            </button>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
                <div id="divNoData" runat="server" class="p-5 text-center" visible="false">
                    <img src="https://illustrations.popsy.co/gray/not-found.svg" alt="No Data" style="width: 200px; opacity: 0.5;">
                    <p class="mt-3 text-muted">No salary records found yet.</p>
                </div>
    </div>

    <style>
        .rounded-4 { border-radius: 1rem !important; }
        .icon-shape {
            width: 48px;
            height: 48px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .bg-primary-subtle { background-color: #e0f2fe !important; }
        .bg-danger-subtle { background-color: #fee2e2 !important; }
        .bg-success-subtle { background-color: #dcfce7 !important; }
        .bg-info-subtle { background-color: #e0f7fa !important; }
        .bg-warning-subtle { background-color: #fef3c7 !important; }
        
        .card { transition: transform 0.2s ease, box-shadow 0.2s ease; }
        .card:hover { transform: translateY(-5px); box-shadow: 0 10px 20px rgba(0,0,0,0.05) !important; }
        
        .table thead th {
            font-size: 0.7rem;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            font-weight: 700;
            color: #64748b;
            border-bottom: none;
            padding: 0.75rem 0.5rem;
            white-space: nowrap;
        }
        .table tbody td {
            font-size: 0.85rem;
            padding: 0.75rem 0.5rem;
        }

        /* Modal Styles */
        .modal-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(15, 23, 42, 0.6);
            backdrop-filter: blur(4px);
            display: none;
            align-items: center;
            justify-content: center;
            z-index: 2000;
        }
        .modal-content {
            background: white;
            width: 90%;
            max-width: 800px;
            border-radius: 1.5rem;
            overflow: hidden;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
        }
        .modal-header {
            padding: 1.5rem;
            background: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .modal-body {
            padding: 2rem;
            max-height: 80vh;
            overflow-y: auto;
        }
        .payslip-paper {
            background: white;
            padding: 2rem;
            border: 1px solid #e2e8f0;
        }
        .payslip-header {
            display: flex;
            justify-content: space-between;
            margin-bottom: 2rem;
            border-bottom: 2px solid #3b82f6;
            padding-bottom: 1rem;
        }
        .payslip-logo { height: 40px; }
        .details-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        .detail-item label {
            display: block;
            font-size: 0.75rem;
            color: #64748b;
            text-transform: uppercase;
            font-weight: 700;
            margin-bottom: 0.25rem;
        }
        .detail-item span {
            font-weight: 600;
            color: #1e293b;
        }
        .payslip-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 2rem;
        }
        .payslip-table th {
            background: #f1f5f9;
            padding: 0.75rem;
            text-align: left;
            font-size: 0.8rem;
            text-transform: uppercase;
            color: #475569;
        }
        .payslip-table td {
            padding: 0.75rem;
            border-bottom: 1px solid #f1f5f9;
            font-size: 0.9rem;
        }
        .text-right { text-align: right !important; }
        .net-pay-row {
            background: #eff6ff;
            font-weight: 800;
            font-size: 1.1rem !important;
            color: #1d4ed8;
        }
        .btn-close-modal {
            background: none;
            border: none;
            font-size: 1.5rem;
            color: #94a3b8;
            cursor: pointer;
        }
    </style>

    <!-- Payslip Modal -->
    <div id="payslipModal" class="modal-overlay">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="fw-bold mb-0 text-primary">Salary Payslip Details</h5>
                <button type="button" class="btn-close-modal" onclick="closeModal()">&times;</button>
            </div>
            <div class="modal-body">
                <div class="payslip-paper" id="payslipPaper">
                    <div class="payslip-header">
                        <div>
                            <h4 class="fw-bold mb-0">Fashion Dot</h4>
                            <p class="small text-muted mb-0" id="slipBranch"></p>
                        </div>
                        <div class="text-end">
                            <h5 class="fw-bold text-primary mb-0">PAYSLIP</h5>
                            <p class="small text-muted mb-0" id="slipPeriod"></p>
                        </div>
                    </div>

                    <div class="details-grid">
                        <div class="detail-item">
                            <label>Employee Name</label>
                            <span id="slipEmpName"></span>
                        </div>
                        <div class="detail-item">
                            <label>Designation</label>
                            <span id="slipDesignation"></span>
                        </div>
                        <div class="detail-item">
                            <label>Department</label>
                            <span id="slipDept"></span>
                        </div>
                        <div class="detail-item">
                            <label>Month/Year</label>
                            <span id="slipPeriod2"></span>
                        </div>
                    </div>

                    <table class="payslip-table">
                        <thead>
                            <tr>
                                <th>Earnings</th>
                                <th class="text-right">Amount</th>
                                <th>Deductions</th>
                                <th class="text-right">Amount</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td>Base Salary</td>
                                <td class="text-right">&#8377;<span id="slipBase"></span></td>
                                <td>Loss of Pay</td>
                                <td class="text-right">&#8377;<span id="slipLop"></span></td>
                            </tr>
                            <tr>
                                <td>OT Pay</td>
                                <td class="text-right">&#8377;<span id="slipOt"></span></td>
                                <td style="display:none;">ESI</td>
                                <td class="text-right" style="display:none;"><span id="slipEsi"></span></td>
                            </tr>
                            <tr>
                                <td>Sunday Pay</td>
                                <td class="text-right">&#8377;<span id="slipSun"></span></td>
                                <td style="display:none;">PF</td>
                                <td class="text-right" style="display:none;"><span id="slipPf"></span></td>
                            </tr>
                            <tr>
                                <td>Bonus / Extra</td>
                                <td class="text-right">&#8377;<span id="slipBonus"></span></td>
                                <td>Other Deductions</td>
                                <td class="text-right">&#8377;<span id="slipOther"></span></td>
                            </tr>
                            <tr>
                                <td>Gross Pay</td>
                                <td class="text-right fw-bold text-success">&#8377;<span id="slipGross"></span></td>
                                <td colspan="2"></td>
                            </tr>
                            <tr class="net-pay-row">
                                <td colspan="2" class="text-right">NET PAYABLE</td>
                                <td colspan="2" class="text-right">&#8377;<span id="slipNet"></span></td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
            <div class="modal-footer p-3 bg-light text-end">
                <button type="button" class="btn btn-primary rounded-pill px-4" onclick="closeModal()">Close</button>
            </div>
        </div>
    </div>

    <script>
        function showPayslip(btn, name, role, period, base, ot, sun, gross, lop, esi, pf, advance, other, net, branch, dept, bonus, encashment) {
            document.getElementById('slipEmpName').innerText = name;
            document.getElementById('slipDesignation').innerText = role;
            document.getElementById('slipPeriod').innerText = period;
            document.getElementById('slipPeriod2').innerText = period;
            document.getElementById('slipBase').innerText = base;
            document.getElementById('slipOt').innerText = ot;
            document.getElementById('slipSun').innerText = sun;
            
            var totalBonus = (parseFloat(bonus.replace(/,/g, '')) || 0) + (parseFloat(encashment.replace(/,/g, '')) || 0);
            document.getElementById('slipBonus').innerText = totalBonus.toLocaleString('en-IN', { minimumFractionDigits: 2 });
            
            document.getElementById('slipGross').innerText = gross;
            document.getElementById('slipLop').innerText = lop;
            document.getElementById('slipBranch').innerText = branch;
            document.getElementById('slipDept').innerText = dept;

            if (esi === "Not Eligible") {
                document.getElementById('slipEsi').parentElement.style.display = '';
                document.getElementById('slipEsi').parentElement.previousElementSibling.style.display = '';
                document.getElementById('slipEsi').innerHTML = "Not Eligible";
            } else {
                document.getElementById('slipEsi').parentElement.style.display = '';
                document.getElementById('slipEsi').parentElement.previousElementSibling.style.display = '';
                document.getElementById('slipEsi').innerHTML = "&#8377;" + esi;
            }

            if (pf === "Not Eligible") {
                document.getElementById('slipPf').parentElement.style.display = '';
                document.getElementById('slipPf').parentElement.previousElementSibling.style.display = '';
                document.getElementById('slipPf').innerHTML = "Not Eligible";
            } else {
                document.getElementById('slipPf').parentElement.style.display = '';
                document.getElementById('slipPf').parentElement.previousElementSibling.style.display = '';
                document.getElementById('slipPf').innerHTML = "&#8377;" + pf;
            }

            var advAmt = parseFloat(advance.replace(/,/g, '')) || 0;
            var othAmt = parseFloat(other.replace(/,/g, '')) || 0;
            document.getElementById('slipOther').innerText = (advAmt + othAmt).toLocaleString('en-IN', { minimumFractionDigits: 2 });

            document.getElementById('slipNet').innerText = net;

            document.getElementById('payslipModal').style.display = 'flex';
        }

        function closeModal() {
            document.getElementById('payslipModal').style.display = 'none';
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

        function filterLedgerTable(input, colIndex) {
            const filter = input.value.toUpperCase();
            const rows = document.querySelectorAll('#LedgerTable tbody tr');

            rows.forEach(row => {
                const td = row.getElementsByTagName('td')[colIndex];
                if (td) {
                    const txtValue = td.textContent || td.innerText;
                    row.style.display = txtValue.toUpperCase().indexOf(filter) > -1 ? '' : 'none';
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

        function toggleColVisibility(colIndex, show) {
            const table = document.getElementById('LedgerTable');
            if (!table) return;

            // Toggle header cell by ID
            const th = document.getElementById('th_col_' + colIndex);
            if (th) th.style.display = show ? '' : 'none';

            // Toggle body cells
            const rows = table.querySelectorAll('tbody tr');
            rows.forEach(row => {
                const td = row.querySelector(`td:nth-child(${colIndex + 1})`);
                if (td && td.getAttribute('data-hidden') !== 'true') td.style.display = show ? '' : 'none';
            });

            // Adjust Deductions colspan if colIndex is between 10 and 14
            if (colIndex >= 10 && colIndex <= 14) {
                const dedTh = document.getElementById('th_deductions');
                if (dedTh) {
                    let visibleCount = 0;
                    for (let i = 10; i <= 14; i++) {
                        const subTh = document.getElementById('th_col_' + i);
                        if (subTh && subTh.style.display !== 'none') {
                            visibleCount++;
                        }
                    }
                    if (visibleCount === 0) {
                        dedTh.style.display = 'none';
                    } else {
                        dedTh.style.display = '';
                        dedTh.colSpan = visibleCount;
                    }
                }
            }
        }

        // Close filter dropdowns when clicking outside
        document.addEventListener('click', function () {
            const allDropdowns = document.querySelectorAll('.filter-dropdown');
            allDropdowns.forEach(d => d.classList.remove('show'));
        });

        document.addEventListener('DOMContentLoaded', function() {
            // Adjust colspan for Deductions on initial load
            const dedTh = document.getElementById('th_deductions');
            if (dedTh) {
                let visibleCount = 0;
                for (let i = 10; i <= 14; i++) {
                    const subTh = document.getElementById('th_col_' + i);
                    if (subTh && subTh.style.display !== 'none') {
                        visibleCount++;
                    }
                }
                if (visibleCount === 0) {
                    dedTh.style.display = 'none';
                } else {
                    dedTh.style.display = '';
                    dedTh.colSpan = visibleCount;
                }
            }
        });
    </script>
</asp:Content>
