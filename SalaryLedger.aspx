<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="SalaryLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.SalaryLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/SalaryLedger.css?v=<%= DateTime.Now.Ticks %>">
        <link href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
        <script src="https://cdnjs.cloudflare.com/ajax/libs/html2pdf.js/0.10.1/html2pdf.bundle.min.js">            // Column Resizer Logic
            function initResizers() {
                const table = document.getElementById('LedgerTable');
                if (!table) return;

                const cols = table.querySelectorAll('thead th');
                [].forEach.call(cols, function (col) {
                    const resizer = col.querySelector('.resizer');
                    if (resizer && !resizer.hasAttribute('data-bound')) {
                        resizer.setAttribute('data-bound', 'true');
                        createResizableColumn(col, resizer);
                    }
                });
            }

            document.addEventListener('DOMContentLoaded', initResizers);
            // Run immediately in case DOM is already loaded
            setTimeout(initResizers, 500);

            if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(initResizers);
            }

            function createResizableColumn(col, resizer) {
                let x = 0;
                let w = 0;

                const mouseDownHandler = function (e) {
                    x = e.clientX;
                    const styles = window.getComputedStyle(col);
                    w = parseInt(styles.width, 10);

                    document.addEventListener('mousemove', mouseMoveHandler);
                    document.addEventListener('mouseup', mouseUpHandler);
                    resizer.classList.add('resizing');
                    col.classList.add('noselect');
                    
                    e.preventDefault();
                    e.stopPropagation();
                };

                const mouseMoveHandler = function (e) {
                    const dx = e.clientX - x;
                    const newWidth = (w + dx) + 'px';
                    col.style.width = newWidth;
                    col.style.minWidth = newWidth;
                    col.style.maxWidth = newWidth;
                };

                const mouseUpHandler = function () {
                    document.removeEventListener('mousemove', mouseMoveHandler);
                    document.removeEventListener('mouseup', mouseUpHandler);
                    resizer.classList.remove('resizing');
                    col.classList.remove('noselect');
                };

                resizer.addEventListener('mousedown', mouseDownHandler);
            }
        </script>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container">
            <div class="page-header-section">
                <div class="header-content">
                    <asp:Label ID="LblPageTitle" runat="server" Text="Salary Management Ledger"
                        CssClass="page-title-main"></asp:Label>
                    <p class="page-subtitle">Track and manage salary payouts for live and exited staff members.</p>
                </div>
                <div class="filter-group">
                    <div style="position: relative; display: flex; align-items: center;">
                        <i class="fas fa-search"
                            style="position: absolute; left: 14px; color: #94a3b8; pointer-events: none;"></i>
                        <asp:TextBox ID="TxtStaffSearch" runat="server" CssClass="filter-input"
                            placeholder="Search name/ID..." AutoPostBack="true" OnTextChanged="FilterChanged"
                            style="padding-left: 40px !important; background-image: none !important; min-width: 220px;">
                        </asp:TextBox>
                    </div>
                    <asp:DropDownList ID="DdlStaffMember" runat="server" CssClass="filter-input" AutoPostBack="true">
                        <asp:ListItem Text="Select Staff Member" Value=""></asp:ListItem>
                        <asp:ListItem Text="HRFDYL" Value="HRFDYL"></asp:ListItem>
                        <asp:ListItem Text="Sophia Chen" Value="SophiaChen"></asp:ListItem>
                        <asp:ListItem Text="Marcus Miller" Value="MarcusMiller"></asp:ListItem>
                    </asp:DropDownList>
                    <asp:DropDownList ID="DdlMonthYear" runat="server" CssClass="filter-input" AutoPostBack="true">
                        <asp:ListItem Text="February 2026" Value="Feb2026"></asp:ListItem>
                        <asp:ListItem Text="January 2026" Value="Jan2026"></asp:ListItem>
                    </asp:DropDownList>
                    <asp:DropDownList ID="DdlRecordStatus" runat="server" CssClass="filter-input" AutoPostBack="true">
                        <asp:ListItem Text="All Records" Value="All"></asp:ListItem>
                        <asp:ListItem Text="Completely Paid" Value="Full"></asp:ListItem>
                        <asp:ListItem Text="Partially Paid" Value="Partial"></asp:ListItem>
                        <asp:ListItem Text="Pending Records" Value="Pending"></asp:ListItem>
                        <asp:ListItem Text="Excess Paid" Value="Excess"></asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>

            <div class="stats-grid">
                <div class="stat-card dark">
                    <p class="stat-label">
                        <asp:Literal ID="LitObligationsLabel" runat="server" Text="Obligations (Live)"></asp:Literal>
                    </p>
                    <asp:Label ID="LblObligationsValue" runat="server" CssClass="stat-value" Text="&#8377;2,267,210.00">
                    </asp:Label>
                </div>
                <div class="stat-card teal">
                    <p class="stat-label">Total Disbursed</p>
                    <asp:Label ID="LblTotalDisbursedValue" runat="server" CssClass="stat-value"
                        Text="&#8377;2,129,800.00"></asp:Label>
                </div>
                <div class="stat-card violet">
                    <p class="stat-label">Outstanding Balance</p>
                    <asp:Label ID="LblOutstandingBalanceValue" runat="server" CssClass="stat-value"
                        Text="&#8377;137,410.00"></asp:Label>
                </div>
            </div>

            <asp:HiddenField ID="HdnCurrentTab" runat="server" Value="live" />
            <div class="toggle-container">
                <div class="status-toggle">
                    <asp:LinkButton ID="BtnLiveStaff" runat="server" CssClass="toggle-btn active"
                        OnClick="BtnLiveStaff_Click">
                        <i class="fas fa-user-check"></i> Live Staff
                    </asp:LinkButton>
                    <asp:LinkButton ID="BtnExitStaff" runat="server" CssClass="toggle-btn" OnClick="BtnExitStaff_Click">
                        <i class="fas fa-sign-out-alt"></i> Exit Staff
                    </asp:LinkButton>
                </div>
            </div>

            <div class="tabs-container">
                <div class="ledger-content">
                    <table class="ledger-table" id="LedgerTable">
                        <thead>
                            <tr>
                                <th id="th_col_0" style="width: 40px; padding-left: 24px; position: relative; cursor: default;">
                                    <div class="resizer"></div><asp:CheckBox ID="ChkSelectAll" runat="server" />
                                </th>
                                <th id="th_col_1" style="position: relative; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>Staff &amp; Period</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStaff')"></i>
                                        <div id="filterStaff" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Staff..." onkeyup="filterLedgerTable(this, 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_2" style="position: relative; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>Net Payable</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterNetPayable')"></i>
                                        <div id="filterNetPayable" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Net..." onkeyup="filterLedgerTable(this, 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_3" style="position: relative; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>Total Paid</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterTotalPaid')"></i>
                                        <div id="filterTotalPaid" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Paid..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_4" style="position: relative; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>Current Balance</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterBalance')"></i>
                                        <div id="filterBalance" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Balance..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_5" style="position: relative; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>Status</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStatus')"></i>
                                        <div id="filterStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Status..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_6" style="padding-right: 24px; position: relative; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>Actions</span>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                        <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                            <div class="customize-header">
                                                <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                            </div>
                                            <div class="customize-body" style="text-align: left;">
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(0, this.checked)" />
                                                    <span>Selection</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(1, this.checked)" />
                                                    <span>Staff &amp; Period</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(2, this.checked)" />
                                                    <span>Net Payable</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(3, this.checked)" />
                                                    <span>Total Paid</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                    <span>Current Balance</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>Status</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>Actions</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="RptLedger" runat="server">
                                <ItemTemplate>
                                    <tr class="ledger-row">
                                        <td style="padding-left: 24px;">
                                            <asp:CheckBox ID="ChkRow" runat="server" />
                                            <asp:HiddenField ID="HdnEmployeeId" runat="server"
                                                Value='<%# Eval("EmployeeId") %>' />
                                        </td>
                                        <td>
                                            <div class="staff-info">
                                                <div class="avatar-wrapper">
                                                    <%# GetStaffAvatar(Eval("PhotoUrl"), Eval("AvatarStyle"),
                                                        Eval("Initials")) %>
                                                        <div class="status-dot"></div>
                                                </div>
                                                <div>
                                                    <div class="staff-name">
                                                        <%# Eval("Name") %> <i class="fas fa-circle-check"
                                                                style="color: #10b981; font-size: 0.8rem;"></i>
                                                    </div>
                                                    <div class="pay-period">
                                                        <%# Eval("Period") %>
                                                    </div>
                                                </div>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="amount payable">&#8377;<%# Eval("NetPayableFormatted") %>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="amount paid">&#8377;<%# Eval("TotalPaidFormatted") %>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="amount balance">&#8377;<%# Eval("CurrentBalanceFormatted") %>
                                            </div>
                                        </td>
                                        <td><span
                                                class='<%# "status-badge " & Eval("Status").ToString().Replace(" ", "-").ToLower() %>'>
                                                <%# Eval("Status") %>
                                            </span></td>
                                        <td style="padding-right: 24px;">
                                            <div class="action-cell">
                                                <asp:Button ID="BtnDisburse" runat="server" Text="Disburse"
                                                    CssClass="btn-disburse"
                                                    OnClientClick='<%# GetDisburseCall(Eval("EmployeeId"), Eval("CurrentBalanceFormatted")) %>' />
                                                <button type="button" class="btn-view-premium" title="View Details"
                                                    onclick='openViewModal("<%# Eval("EmployeeId") %>", "<%# Eval("Name") %>", "<%# Eval("Period") %>", "<%# Eval("NetPayableFormatted") %>", "<%# Eval("TotalPaidFormatted") %>", "<%# Eval("CurrentBalanceFormatted") %>")'>
                                                    <i class="fas fa-eye"></i> VIEW
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Success Modal -->
            <div id="successModal" class="modal-overlay" style="display:none;">
                <div class="modal-content" style="max-width: 400px; text-align: center; padding: 40px 24px;">
                    <div style="margin-bottom: 24px;">
                        <div
                            style="width: 80px; height: 80px; background: #f0fdf4; color: #10b981; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 2.5rem; margin: 0 auto; border: 4px solid #dcfce7;">
                            <i class="fas fa-check"></i>
                        </div>
                    </div>
                    <h2 style="margin: 0 0 12px; color: #1e293b; font-size: 1.5rem;">Payroll Generated!</h2>
                    <p style="margin: 0 0 32px; color: #64748b; line-height: 1.5;">Monthly payroll ledger has been
                        finalized
                        and processed successfully.</p>
                    <button type="button" class="btn-primary" onclick="closeSuccessModal()"
                        style="width: 100%; justify-content: center; padding: 12px; font-size: 1rem;">Continue</button>
                </div>
            </div>

            <div id="DisburseModalOverlay" runat="server" class="modal-overlay">
                <div class="modal-box">
                    <div class="modal-header">
                        <h3>Record Payment</h3>
                        <p>Pending Balance: &#8377;<asp:Label ID="LblModalPendingAmount" runat="server" Text="0.00">
                            </asp:Label>
                        </p>
                        <asp:HiddenField ID="HdnModalEmployeeId" runat="server" />
                    </div>
                    <div class="modal-body">
                        <div class="form-group">
                            <label>Amount to Disburse (&#8377;)</label>
                            <asp:TextBox ID="TxtDisburseAmount" runat="server" CssClass="form-control" TextMode="Number"
                                Text="0.00"></asp:TextBox>
                        </div>
                        <div class="form-group">
                            <label>Disbursement Date</label>
                            <asp:TextBox ID="TxtDisburseDate" runat="server" CssClass="form-control" TextMode="Date">
                            </asp:TextBox>
                        </div>
                        <div class="form-group">
                            <label>Payment Channel</label>
                            <asp:DropDownList ID="DdlPaymentChannel" runat="server" CssClass="form-control">
                                <asp:ListItem Text="UPI" Value="UPI"></asp:ListItem>
                                <asp:ListItem Text="Bank Transfer" Value="BankTransfer"></asp:ListItem>
                                <asp:ListItem Text="Cash" Value="Cash"></asp:ListItem>
                                <asp:ListItem Text="Cheque" Value="Cheque"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>
                    <div class="modal-footer" style="display: flex; gap: 16px; padding: 0 32px 32px;">
                        <asp:Button ID="BtnModalCancel" runat="server" Text="Cancel"
                            CssClass="modal-btn btn-modal-cancel" OnClientClick="closeDisburseModal(); return false;"
                            style="flex: 1; padding: 14px; border-radius: 12px; font-weight: 800; font-size: 0.85rem; text-transform: uppercase; cursor: pointer; transition: all 0.2s; border: 1px solid #e2e8f0; background: white; color: #64748b;" />
                        <asp:Button ID="BtnModalConfirm" runat="server" Text="Confirm Payment"
                            CssClass="modal-btn btn-modal-confirm" OnClick="BtnModalConfirm_Click"
                            style="flex: 1; padding: 14px; border-radius: 12px; font-weight: 800; font-size: 0.85rem; text-transform: uppercase; cursor: pointer; transition: all 0.2s; border: none; background: #f97316; color: white; box-shadow: 0 4px 12px rgba(249, 115, 22, 0.2);" />
                    </div>
                </div>
            </div>

            <!-- View Modal -->
            <div id="ViewModalOverlay" class="modal-overlay">
                <div class="modal-box"
                    style="max-width: 500px; border-radius: 24px; box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25); overflow: hidden;">
                    <div class="modal-header"
                        style="background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%); color: white; padding: 32px; border-bottom: none; display: block;">
                        <div style="display: flex; justify-content: space-between; align-items: flex-start;">
                            <div>
                                <h3 id="viewModalStaffName"
                                    style="margin: 0; font-size: 1.5rem; letter-spacing: -0.025em; font-weight: 800; color: white;">
                                </h3>
                                <p id="viewModalPeriod"
                                    style="margin: 4px 0 0; color: #94a3b8; font-weight: 700; text-transform: uppercase; font-size: 0.8rem;">
                                </p>
                            </div>
                            <div
                                style="background: rgba(255, 255, 255, 0.1); padding: 8px 16px; border-radius: 99px; font-size: 0.7rem; font-weight: 800; border: 1px solid rgba(255, 255, 255, 0.1); text-transform: uppercase;">
                                Statement
                            </div>
                        </div>
                    </div>
                    <div class="modal-body" style="padding: 32px; background: white;">
                        <div
                            style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 20px; padding: 24px; margin-bottom: 32px;">
                            <div style="display: flex; justify-content: space-between; align-items: center;">
                                <span style="color: #64748b; font-weight: 700; font-size: 0.9rem;">Monthly Net
                                    Salary</span>
                                <span id="viewModalSalary"
                                    style="font-weight: 900; font-size: 1.25rem; color: #0f172a;"></span>
                            </div>
                        </div>

                        <div style="margin-bottom: 24px;">
                            <h4
                                style="font-size: 0.75rem; font-weight: 800; color: #94a3b8; text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 16px; display: flex; align-items: center; gap: 8px;">
                                <i class="fas fa-history"></i> Payment Timeline
                            </h4>
                            <div id="viewModalPayments"
                                style="display: flex; flex-direction: column; gap: 12px; max-height: 250px; overflow-y: auto; padding-right: 8px;">
                                <!-- Individual payments will be here -->
                            </div>
                        </div>

                        <div style="border-top: 1px solid #f1f5f9; padding-top: 24px; margin-top: 24px;">
                            <div
                                style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; padding: 0 8px;">
                                <span style="color: #64748b; font-weight: 700; font-size: 0.95rem;">Total
                                    Disbursed</span>
                                <span id="viewModalTotalPaid"
                                    style="font-weight: 900; color: #10b981; font-size: 1.1rem;"></span>
                            </div>
                            <div
                                style="display: flex; justify-content: space-between; align-items: center; background: #fff7ed; padding: 24px; border-radius: 20px; border: 1px solid #ffedd5; box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);">
                                <span style="color: #9a3412; font-weight: 800; font-size: 0.9rem;">Outstanding
                                    Balance</span>
                                <span id="viewModalBalance"
                                    style="font-weight: 950; font-size: 1.6rem; color: #ea580c; letter-spacing: -0.02em;"></span>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer" style="padding: 0 32px 32px; background: white;">
                        <button type="button" class="modal-btn" onclick="closeViewModal()"
                            style="width: 100%; border-radius: 16px; font-weight: 800; background: #f1f5f9; color: #475569; padding: 16px; border: none; cursor: pointer; transition: all 0.2s;">Close
                            Statement</button>
                    </div>
                </div>
            </div>
        </div>

        <script type="text/javascript">
            function openDisburseModal(empId, amount) {
                document.getElementById('<%= HdnModalEmployeeId.ClientID %>').value = empId;
                document.getElementById('<%= LblModalPendingAmount.ClientID %>').innerText = amount;
                document.getElementById('<%= TxtDisburseAmount.ClientID %>').value = amount.replace(/,/g, '');
                const now = new Date();
                const year = now.getFullYear();
                const month = String(now.getMonth() + 1).padStart(2, '0');
                const day = String(now.getDate()).padStart(2, '0');
                document.getElementById('<%= TxtDisburseDate.ClientID %>').value = year + '-' + month + '-' + day;
                document.getElementById('<%= DisburseModalOverlay.ClientID %>').style.display = 'flex';
            }
            function closeDisburseModal() {
                document.getElementById('<%= DisburseModalOverlay.ClientID %>').style.display = 'none';
            }

            function openViewModal(empId, name, period, salary, totalPaid, balance) {
                document.getElementById('viewModalStaffName').innerText = name;
                document.getElementById('viewModalPeriod').innerText = period;
                document.getElementById('viewModalSalary').innerText = salary || '\u20B90.00';
                document.getElementById('viewModalTotalPaid').innerText = totalPaid || '\u20B90.00';
                document.getElementById('viewModalBalance').innerText = balance || '\u20B90.00';

                const paymentsDiv = document.getElementById('viewModalPayments');
                paymentsDiv.innerHTML = '<div style="padding: 20px; text-align: center; color: #94a3b8;"><i class="fas fa-spinner fa-spin"></i> Fetching records...</div>';

                // Real-time fetch from server
                const selectedMonthVal = document.getElementById('<%= DdlMonthYear.ClientID %>').value;
                let year = new Date().getFullYear();
                let month = new Date().getMonth() + 1;

                if (selectedMonthVal) {
                    const parts = selectedMonthVal.split('-');
                    year = parseInt(parts[0]);
                    month = parseInt(parts[1]);
                }

                fetch('SalaryLedger.aspx/GetPaymentHistory', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ empId: empId, year: year, month: month })
                })
                    .then(response => response.json())
                    .then(data => {
                        const history = data.d;
                        if (history && history.length > 0) {
                            paymentsDiv.innerHTML = history.map(p => `
                            <div style="display: flex; justify-content: space-between; align-items: center; background: #f8fafc; padding: 12px 16px; border-radius: 12px; border: 1px solid #f1f5f9; transition: all 0.2s hover { transform: translateX(4px); border-color: #e2e8f0; }">
                                <div style="display: flex; flex-direction: column;">
                                    <span style="font-size: 0.85rem; font-weight: 800; color: #1e293b;">${p.date}</span>
                                    <span style="font-size: 0.7rem; font-weight: 600; color: #64748b; text-transform: uppercase;">${p.channel}</span>
                                </div>
                                <span style="font-weight: 800; color: #0f172a; font-size: 0.95rem;">\u20B9${p.amount}</span>
                            </div>
                        `).join('');
                        } else {
                            paymentsDiv.innerHTML = '<div style="padding: 32px; text-align: center; color: #94a3b8; font-size: 0.85rem; font-weight: 600; border: 2px dashed #f1f5f9; border-radius: 16px;">No payment records found for this period.</div>';
                        }
                    })
                    .catch(err => {
                        console.error(err);
                        paymentsDiv.innerHTML = '<div style="padding: 20px; text-align: center; color: #ef4444; font-size: 0.85rem; font-weight: 600;">Failed to fetch records.</div>';
                    });

                document.getElementById('ViewModalOverlay').style.display = 'flex';
            }

            function closeViewModal() {
                document.getElementById('ViewModalOverlay').style.display = 'none';
            }

            function switchTab(btn, type) {
                // Now handled server-side to refresh data
            }


            window.onclick = function (event) {
                var disburseModal = document.getElementById('<%= DisburseModalOverlay.ClientID %>');
                var viewModal = document.getElementById('ViewModalOverlay');
                if (event.target == disburseModal) closeDisburseModal();
                if (event.target == viewModal) closeViewModal();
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
                    if (td) td.style.display = show ? '' : 'none';
                });
            }

            // Close filter dropdowns when clicking outside
            document.addEventListener('click', function () {
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => d.classList.remove('show'));
            });
                    // Column Resizer Logic
            function initResizers() {
                const table = document.getElementById('LedgerTable');
                if (!table) return;

                const cols = table.querySelectorAll('thead th');
                [].forEach.call(cols, function (col) {
                    const resizer = col.querySelector('.resizer');
                    if (resizer && !resizer.hasAttribute('data-bound')) {
                        resizer.setAttribute('data-bound', 'true');
                        createResizableColumn(col, resizer);
                    }
                });
            }

            document.addEventListener('DOMContentLoaded', initResizers);
            // Run immediately in case DOM is already loaded
            setTimeout(initResizers, 500);

            if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(initResizers);
            }

            function createResizableColumn(col, resizer) {
                let x = 0;
                let w = 0;

                const mouseDownHandler = function (e) {
                    x = e.clientX;
                    const styles = window.getComputedStyle(col);
                    w = parseInt(styles.width, 10);

                    document.addEventListener('mousemove', mouseMoveHandler);
                    document.addEventListener('mouseup', mouseUpHandler);
                    resizer.classList.add('resizing');
                    col.classList.add('noselect');
                    
                    e.preventDefault();
                    e.stopPropagation();
                };

                const mouseMoveHandler = function (e) {
                    const dx = e.clientX - x;
                    const newWidth = (w + dx) + 'px';
                    col.style.width = newWidth;
                    col.style.minWidth = newWidth;
                    col.style.maxWidth = newWidth;
                };

                const mouseUpHandler = function () {
                    document.removeEventListener('mousemove', mouseMoveHandler);
                    document.removeEventListener('mouseup', mouseUpHandler);
                    resizer.classList.remove('resizing');
                    col.classList.remove('noselect');
                };

                resizer.addEventListener('mousedown', mouseDownHandler);
            }
        </script>
    </asp:Content>