<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="PayrollGeneration.aspx.vb"
    Inherits="AttendanceHRSoftware.PayrollGeneration" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link href="Content/PayrollGeneration.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
        <link href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
        <script src="https://cdnjs.cloudflare.com/ajax/libs/html2pdf.js/0.10.1/html2pdf.bundle.min.js"></script>
        <style>
            .other-deduction-trigger {
                cursor: help;
                display: inline-flex;
                align-items: center;
                gap: 4px;
                border-bottom: 1px dotted currentColor;
                min-height: 22px;
            }

            .other-deduction-tooltip {
                position: fixed;
                display: none;
                z-index: 2000001;
                width: max-content;
                min-width: 230px;
                max-width: 340px;
                padding: 10px 12px;
                border-radius: 8px;
                background: #111827;
                color: #f8fafc;
                box-shadow: 0 16px 34px rgba(15, 23, 42, 0.22);
                font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
                font-size: 12px;
                line-height: 1.45;
                text-align: left;
                white-space: normal;
                pointer-events: none;
            }

            .other-deduction-tooltip .tooltip-title {
                margin-bottom: 6px;
                color: #fde68a;
                font-weight: 800;
                font-size: 11px;
                text-transform: uppercase;
                letter-spacing: 0.04em;
            }

            .other-deduction-tooltip .tooltip-line + .tooltip-line {
                margin-top: 5px;
                padding-top: 5px;
                border-top: 1px solid rgba(255, 255, 255, 0.12);
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4">
            <div class="row align-items-center mb-4 gy-3">
                <div class="col-12 col-xl-4 col-lg-12 text-center text-xl-start">
                    <div class="header-content">
                        <asp:Label ID="lblPageTitle" runat="server" Text="Payroll Generation Hub" CssClass="h2 fw-bold text-dark mb-1 d-block">
                        </asp:Label>
                        <asp:Label ID="lblPageDescription" runat="server"
                            Text="Auto-calculating based on 24 Eligible Working Days." CssClass="text-muted fw-medium d-block" style="font-size: 0.95rem;">
                        </asp:Label>
                    </div>
                </div>
                <div class="col-12 col-xl-8 col-lg-12">
                    <div class="d-flex flex-wrap justify-content-center justify-content-xl-end align-items-center gap-2">
                        <div class="filter-group d-flex flex-wrap flex-md-nowrap gap-2 w-100 w-xl-auto justify-content-center" style="background: white; padding: 12px; border-radius: 16px; box-shadow: 0 4px 12px rgba(0,0,0,0.03); border: 1px solid #f1f5f9;">
                            <asp:TextBox ID="txtMonthPeriod" runat="server" CssClass="month-selector flex-grow-1 flex-md-grow-0" TextMode="Month"
                                AutoPostBack="true" OnTextChanged="txtMonthPeriod_TextChanged" style="min-width: 160px;">
                            </asp:TextBox>
                            
                            <div class="search-wrapper flex-grow-1 flex-md-grow-0" style="position:relative; min-width: 220px;">
                                <i class="fas fa-search search-icon" style="position:absolute; left:14px; top:50%; transform:translateY(-50%); color:#94a3b8; pointer-events:none;"></i>
                                <asp:TextBox ID="txtSearch" runat="server" CssClass="search-input w-100"
                                    placeholder="Search by name or ID..." oninput="filterTable()" style="padding-left: 40px !important;">
                                </asp:TextBox>
                            </div>
                            
                            <asp:Button ID="btnExportCsv" runat="server" Text="Export CSV" CssClass="btn btn-outline flex-grow-1 flex-md-grow-0">
                            </asp:Button>
                            
                            <asp:Button ID="btnGenerateLedger" runat="server" Text="GENERATE LEDGER"
                                CssClass="btn btn-generate flex-grow-1 flex-md-grow-0"></asp:Button>
                        </div>
                    </div>
                </div>
            </div>

            <div class="payroll-card">
                <div class="table-responsive">
                    <table class="ledger-table" id="LedgerTable" style="min-width: 1600px; width: 100%;">
                        <thead>
                            <tr>
                                <th rowspan="2" id="th_col_0" style="text-align: left; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container">
                                        <span>EMPLOYEE NAME</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmp')"></i>
                                        <div id="filterEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerTable(this, 0)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_1" style="text-align: right; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: flex-end;">
                                        <span>BASE SALARY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterBase')"></i>
                                        <div id="filterBase" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Base..." onkeyup="filterLedgerTable(this, 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_2" style="text-align: center; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: center;">
                                        <span>WORKED <br /> DAYS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterWorked')"></i>
                                        <div id="filterWorked" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Worked..." onkeyup="filterLedgerTable(this, 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_3" style="text-align: center; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: center;">
                                        <span>WORKED <br /> SUNDAYS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterWorkSun')"></i>
                                        <div id="filterWorkSun" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Worked Sun..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_4" style="text-align: center; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: center;">
                                        <span>SUNDAYS</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterSun')"></i>
                                        <div id="filterSun" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Sundays..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_5" style="text-align: center; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: center;">
                                        <span>C.L</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterCL')"></i>
                                        <div id="filterCL" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search C.L..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_6" style="text-align: right; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: flex-end;">
                                        <span>GROSS PAY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterGross')"></i>
                                        <div id="filterGross" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Gross..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_7" style="text-align: right; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: flex-end;">
                                        <span>OT PAY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOT')"></i>
                                        <div id="filterOT" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search OT..." onkeyup="filterLedgerTable(this, 7)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_8" style="text-align: right; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: flex-end;">
                                        <span>SUNDAY WRK <br /> PAY</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterSunWrk')"></i>
                                        <div id="filterSunWrk" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Sun Wrk..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </th>
                                <th colspan="5" id="th_deductions"
                                    style="color: #ef4444; border-bottom: 2px solid #ef4444; text-align: center; background: #fff1f2; white-space: nowrap;">
                                    DEDUCTIONS</th>
                                <th rowspan="2" id="th_col_14" style="text-align: right; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: flex-end;">
                                        <span>NET AMT</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterNet')"></i>
                                        <div id="filterNet" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Net..." onkeyup="filterLedgerTable(this, 14)" />
                                        </div>
                                    </div>
                                </th>
                                <th rowspan="2" id="th_col_15" style="text-align: center; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: center; gap: 8px;">
                                        <span>ACTION</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAction')"></i>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                        <div id="filterAction" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Action..." onkeyup="filterLedgerTable(this, 15)" />
                                        </div>
                                        <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                            <div class="customize-header">
                                                <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                            </div>
                                            <div class="customize-body" style="text-align: left;">
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(0, this.checked)" />
                                                    <span>EMPLOYEE NAME</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(1, this.checked)" />
                                                    <span>BASE SALARY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(2, this.checked)" />
                                                    <span>WORKED DAYS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(3, this.checked)" />
                                                    <span>WORKED SUNDAYS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                    <span>SUNDAYS</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                    <span>C.L</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                    <span>GROSS PAY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                    <span>OT PAY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                    <span>SUNDAY WRK PAY</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(9, this.checked)" />
                                                    <span>ESI</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(10, this.checked)" />
                                                    <span>PF</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(11, this.checked)" />
                                                    <span>Other Deduction</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(12, this.checked)" />
                                                    <span>Advance</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(13, this.checked)" />
                                                    <span>Loss of pay</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(14, this.checked)" />
                                                    <span>NET AMT</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility(15, this.checked)" />
                                                    <span>ACTION</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                            <tr style="background: #fffafa;">
                                <th id="th_col_9" style="color: #ef4444; font-size: 13px; text-align: center; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: center;">
                                        <span>ESI</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterESI')"></i>
                                        <div id="filterESI" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search ESI..." onkeyup="filterLedgerTable(this, 9)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_10" style="color: #ef4444; font-size: 13px; text-align: center; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: center;">
                                        <span>PF</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPF')"></i>
                                        <div id="filterPF" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search PF..." onkeyup="filterLedgerTable(this, 10)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_11" style="color: #ef4444; font-size: 13px; text-align: center; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: center;">
                                        <span>Other Deduction</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOtherDed')"></i>
                                        <div id="filterOtherDed" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Other Ded..." onkeyup="filterLedgerTable(this, 11)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_12" style="color: #ef4444; font-size: 13px; text-align: center; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: center;">
                                        <span>Advance</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAdv')"></i>
                                        <div id="filterAdv" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Advance..." onkeyup="filterLedgerTable(this, 12)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_col_13" style="color: #ef4444; font-size: 13px; text-align: center; white-space: nowrap; cursor: default;">
                                    <div class="resizer"></div><div class="col-filter-container" style="justify-content: center;">
                                        <span>Loss of pay</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterLOP')"></i>
                                        <div id="filterLOP" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search LOP..." onkeyup="filterLedgerTable(this, 13)" />
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptPayroll" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td style="text-align: left;">
                                            <div class="emp-profile">
                                                <div class="avatar" style='<%# GetAvatarStyle(Eval("Initials")) %>'>
                                                    <asp:Image ID="imgEmp" runat="server"
                                                        ImageUrl='<%# If(Not String.IsNullOrEmpty(Eval("PhotoPath").ToString()), ResolveUrl("~/" & Eval("PhotoPath").ToString()), "") %>'
                                                        Visible='<%# Not String.IsNullOrEmpty(Eval("PhotoPath").ToString()) %>' />
                                                    <asp:Literal runat="server" Text='<%# Eval("Initials") %>'
                                                        Visible='<%# String.IsNullOrEmpty(Eval("PhotoPath").ToString()) %>' />
                                                </div>
                                                <div class="emp-info">
                                                    <span class="name">
                                                        <%# Eval("Name") %>
                                                    </span>
                                                    <span class="role">
                                                        <%# Eval("Role") %>
                                                    </span>
                                                    <span class="joining-date">Joined: <%# Eval("DateOfJoining") %>
                                                    </span>
                                                </div>
                                            </div>
                                        </td>
                                        <td class="num-val" style="text-align: right;">&#8377;<%#
                                                Eval("BaseSalaryFormatted") %>
                                        </td>
                                        <td class="num-val" style="text-align: center;">
                                            <%# Eval("WorkedDays") %> / <%# Eval("EligibleDays") %>
                                        </td>
                                        <td class="num-val" style="text-align: center;">
                                            <%# Eval("WorkSundays") %>
                                        </td>
                                        <td class="num-val" style="text-align: center;">
                                            <%# Eval("SundaysCount") %>
                                        </td>
                                        <td class="num-val" style="text-align: center;">
                                            <%# Eval("CasualLeave") %>
                                        </td>
                                        <td class="num-val" style="font-weight: 800; text-align: right;">&#8377;<%#
                                                Eval("GrossPayFormatted") %>
                                        </td>
                                        <td class="num-val" style="color: #f59e0b; text-align: right;">&#8377;<%#
                                                Eval("OTPayFormatted") %>
                                        </td>
                                        <td class="num-val" style="color: #10b981; text-align: right;">
                                            &#8377;<%# Eval("SundayWorkedPayFormatted") %>
                                        </td>

                                        <!-- Deductions Group -->
                                        <td class="num-val" style="color: #ef4444; text-align: center;">
                                            <%# Eval("EsiAmountFormatted") %>
                                        </td>
                                        <td class="num-val" style="color: #ef4444; text-align: center;">
                                            <%# Eval("PFAmountFormatted") %>
                                        </td>
                                        <td class="num-val" style="color: #ef4444; text-align: center;">
                                            <span class="other-deduction-trigger" tabindex="0"
                                                data-other-deduction='<%# GetOtherDeductionDetailsAttr(Eval("OtherDeductionDetails")) %>'>
                                                <%# Eval("OtherDeductionFormatted") %>
                                            </span>
                                        </td>
                                        <td class="num-val" style="color: #ef4444; text-align: center;">
                                            <%# Eval("AdvanceFormatted") %>
                                        </td>
                                        <td class="num-val" style="color: #ef4444; text-align: center;">
                                            <%# Eval("LossOfPayFormatted") %>
                                        </td>

                                        <td class='<%# GetNetSalaryBadgeClass(Eval("NetSalary")) %>'
                                            style="font-size: 14px; text-align: right;">
                                            &#8377;<%# Eval("NetSalaryFormatted") %>
                                        </td>
                                        <td
                                            style="text-align: center; width: 120px; min-width: 120px; white-space: nowrap;">
                                            <div
                                                style="display: flex; gap: 8px; justify-content: center; align-items: center;">
                                                <button type="button" class="btn-action-mini view" title="View"
                                                    onclick="<%# GetViewScript(Container.DataItem) %>"
                                                    style="width: 30px; height: 30px; padding: 0; color: #3b82f6; background: #eff6ff; border: 1px solid #dbeafe; border-radius: 50%; font-size: 0.8rem; display: inline-flex; align-items: center; justify-content: center; cursor: pointer;">
                                                    <i class="fas fa-eye"></i>
                                                </button>
                                                <button type="button" class="btn-action-mini edit" title="Edit"
                                                    onclick="<%# GetEditScript(Container.DataItem) %>"
                                                    style="width: 30px; height: 30px; padding: 0; color: #f59e0b; background: #fff7ed; border: 1px solid #ffedd5; border-radius: 50%; font-size: 0.8rem; display: inline-flex; align-items: center; justify-content: center; cursor: pointer;">
                                                    <i class="fas fa-pen"></i>
                                                </button>
                                                <asp:LinkButton ID="btnRowGenerate" runat="server"
                                                    CssClass='<%# If(Eval("IsLocked"), "btn-action-mini generate finalized", "btn-action-mini generate") %>' 
                                                    title='<%# If(Eval("IsLocked"), "Payroll Finalized (Published to Employee)", "Process Payroll") %>'
                                                    OnClick="btnGenerateLedger_Click"
                                                    CommandArgument='<%# Eval("EmployeeId") %>'
                                                    style='<%# If(Eval("IsLocked"), "width: 30px; height: 30px; padding: 0; color: white; background: #10b981; border: 1px solid #10b981; border-radius: 50%; font-size: 0.8rem; display: inline-flex; align-items: center; justify-content: center; cursor: pointer; text-decoration: none;", "width: 30px; height: 30px; padding: 0; color: #10b981; background: #f0fdf4; border: 1px solid #dcfce7; border-radius: 50%; font-size: 0.8rem; display: inline-flex; align-items: center; justify-content: center; cursor: pointer; text-decoration: none;") %>'>
                                                    <i class='<%# If(Eval("IsLocked"), "fas fa-check-double", "fa-regular fa-file-lines") %>'></i>
                                                </asp:LinkButton>
                                            </div>
                                        </td>
                                    </tr>
                                                                  </ItemTemplate>
                                  <FooterTemplate>
                                      <%# GetNoRecordsRow() %>
                                      <% If TotalGrossPay > 0 Then %>
                                      <tr style="background-color: #f8fafc; font-weight: bold; border-top: 2px solid #e2e8f0; border-bottom: 2px solid #e2e8f0;">
                                          <td colspan="5" style="border-right: none;"></td>
                                          <td style="text-align: right; padding: 15px; font-size: 1rem; color: #0f172a; border-right: 1px solid #e2e8f0; border-left: none; white-space: nowrap;">GROSS TOTAL:</td>
                                          <td style="text-align: right; font-size: 1.05rem; color: #0f172a; padding: 15px; white-space: nowrap;">&#8377;<%= TotalGrossPay.ToString("N2") %></td>
                                          <td colspan="6" style="border-left: 1px solid #e2e8f0; border-right: none;"></td>
                                          <td style="text-align: right; padding: 15px; font-size: 1rem; color: #0f172a; border-left: none; border-right: 1px solid #e2e8f0; white-space: nowrap;">NET TOTAL:</td>
                                          <td style="text-align: right; font-size: 1.15rem; color: #059669; font-weight: 800; padding: 15px; white-space: nowrap;">&#8377;<%= TotalNetPay.ToString("N2") %></td>
                                          <td></td>
                                      </tr>
                                      <% End If %>
                                  </FooterTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Edit Payroll Modal -->
        <asp:Panel ID="pnlEditModal" runat="server" CssClass="payslip-modal-overlay" style="display:none;">
            <div class="payslip-modal-content edit-modal" style="max-width: 850px; width: 95%;">
                <div class="modal-header"
                    style="background: #f8fafc; border-bottom: 1px solid #e2e8f0; padding: 20px 24px;">
                    <div style="display: flex; align-items: center; gap: 12px;">
                        <div
                            style="width: 44px; height: 44px; background: #fff7ed; color: #f59e0b; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 1.4rem; box-shadow: inset 0 2px 4px rgba(0,0,0,0.05);">
                            <i class="fas fa-user-edit"></i>
                        </div>
                        <div>
                            <h3 style="margin: 0; font-size: 1.2rem; color: #1e293b; font-weight: 700;">Edit Payroll
                                Records</h3>
                            <p style="margin: 2px 0 0; font-size: 0.85rem; color: #64748b; font-weight: 500;"
                                id="editModalSub">Loading employee details...</p>
                        </div>
                    </div>
                    <button type="button" class="close-modal" onclick="closeEditModal()"
                        style="font-size: 1.5rem; color: #94a3b8; background: transparent; border: none; cursor: pointer;">&times;</button>
                </div>

                <div class="modal-body" style="padding: 24px;">
                    <div class="edit-form-container">
                        <asp:HiddenField ID="hfEditEmpId" runat="server" />

                        <!-- Professional Summary Banner -->
                        <div
                            style="background: linear-gradient(135deg, #1e293b 0%, #334155 100%); border-radius: 12px; padding: 24px; margin-bottom: 28px; color: white; display: flex; justify-content: space-between; align-items: center; box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);">
                            <div>
                                <label
                                    style="display:block; font-size: 0.75rem; color: #94a3b8; text-transform: uppercase; font-weight: 700; margin-bottom: 6px; letter-spacing: 0.05em;">Current
                                    Net Payable</label>
                                <span id="summNetAmt"
                                    style="font-size: 2.2rem; font-weight: 800; color: #60a5fa; line-height: 1;">&#8377;0.00</span>
                            </div>
                            <div style="text-align: right; display: flex; gap: 32px;">
                                <div>
                                    <label
                                        style="display:block; font-size: 0.7rem; color: #94a3b8; text-transform: uppercase; font-weight: 700; margin-bottom: 4px;">Gross
                                        Pay</label>
                                    <span id="summGross"
                                        style="font-weight: 700; font-size: 1.1rem; display: block;">&#8377;0.00</span>
                                </div>
                                <div style="border-left: 1px solid rgba(255,255,255,0.1); padding-left: 32px;">
                                    <label
                                        style="display:block; font-size: 0.7rem; color: #94a3b8; text-transform: uppercase; font-weight: 700; margin-bottom: 4px;">Total
                                        Deductions</label>
                                    <span id="summStatutory"
                                        style="font-weight: 700; font-size: 1.1rem; color: #f87171; display: block;">&#8377;0.00</span>
                                </div>
                            </div>
                        </div>

                        <div style="display: grid; grid-template-columns: 1.2fr 0.8fr; gap: 32px;">
                            <!-- Left Column: Attendance & Main Adjustments -->
                            <div>
                                <h4
                                    style="margin: 0 0 16px; font-size: 1rem; color: #1e293b; font-weight: 700; display: flex; align-items: center; gap: 8px;">
                                    <span
                                        style="width: 4px; height: 16px; background: #3b82f6; border-radius: 2px;"></span>
                                    Attendance Overrides
                                </h4>

                                <div
                                    style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px;">
                                    <div class="edit-field">
                                        <label
                                            style="display:block; margin-bottom: 6px; font-weight: 600; color: #475569; font-size: 0.85rem;">Worked
                                            Days</label>
                                        <asp:TextBox ID="txtEditWorkedDays" runat="server" CssClass="edit-input-modern"
                                            type="number" step="0.5" oninput="calculateLivePayroll()"
                                            style="width: 100%; padding: 10px; border: 1px solid #e2e8f0; border-radius: 8px;" />
                                        <small id="summEligibleDisplay"
                                            style="color:#94a3b8; font-size: 0.75rem; margin-top: 4px; display: block;"></small>
                                    </div>
                                    <div class="edit-field">
                                        <label
                                            style="display:block; margin-bottom: 6px; font-weight: 600; color: #475569; font-size: 0.85rem;">Worked
                                            Sundays</label>
                                        <asp:TextBox ID="txtEditWorkSundays" runat="server" CssClass="edit-input-modern"
                                            type="number" oninput="calculateLivePayroll()"
                                            style="width: 100%; padding: 10px; border: 1px solid #e2e8f0; border-radius: 8px;" />
                                        <small id="summTotalSundaysDisplay"
                                            style="color:#94a3b8; font-size: 0.75rem; margin-top: 4px; display: block;"></small>
                                    </div>
                                </div>

                                <div
                                    style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 24px;">
                                    <div class="edit-field">
                                        <label
                                            style="display:block; margin-bottom: 6px; font-weight: 600; color: #475569; font-size: 0.85rem;">Casual
                                            Leaves (C.L)</label>
                                        <asp:TextBox ID="txtEditCL" runat="server" CssClass="edit-input-modern"
                                            type="number" oninput="calculateLivePayroll()"
                                            style="width: 100%; padding: 10px; border: 1px solid #e2e8f0; border-radius: 8px;" />
                                    </div>
                                    <div class="edit-field">
                                        <label
                                            style="display:block; margin-bottom: 6px; font-weight: 600; color: #475569; font-size: 0.85rem;">OT
                                            Hours</label>
                                        <asp:TextBox ID="txtEditOtHours" runat="server" CssClass="edit-input-modern"
                                            type="number" step="0.5" oninput="calculateLivePayroll()"
                                            style="width: 100%; padding: 10px; border: 1px solid #e2e8f0; border-radius: 8px;" />
                                    </div>
                                </div>

                                <h4
                                    style="margin: 0 0 16px; font-size: 1rem; color: #1e293b; font-weight: 700; display: flex; align-items: center; gap: 8px;">
                                    <span
                                        style="width: 4px; height: 16px; background: #f59e0b; border-radius: 2px;"></span>
                                    Earnings Adjustments
                                </h4>
                                <div class="edit-field">
                                    <label
                                        style="display:block; margin-bottom: 6px; font-weight: 600; color: #475569; font-size: 0.85rem;">Bonus
                                        / Special Incentives (&#8377;)</label>
                                    <asp:TextBox ID="txtEditBonus" runat="server" CssClass="edit-input-modern"
                                        type="number" step="0.01" oninput="calculateLivePayroll()"
                                        style="width: 100%; padding: 10px; border: 1px solid #e2e8f0; border-radius: 8px; font-weight: 700; color: #0f172a; background: #fffbeb;" />
                                    <p style="margin: 6px 0 0; font-size: 0.75rem; color: #64748b;">This amount is added
                                        directly to the total gross earnings.</p>
                                </div>
                            </div>

                            <!-- Right Column: Deductions & Recovery -->
                            <div
                                style="background: #f8fafc; border-radius: 16px; padding: 24px; border: 1px solid #f1f5f9;">
                                <h4
                                    style="margin: 0 0 20px; font-size: 1rem; color: #1e293b; font-weight: 700; display: flex; align-items: center; gap: 8px;">
                                    <i class="fas fa-hand-holding-usd" style="color: #ef4444;"></i> Recovery
                                </h4>

                                <div class="edit-field" style="margin-bottom: 20px;">
                                    <label
                                        style="display:block; margin-bottom: 6px; font-weight: 600; color: #475569; font-size: 0.85rem;">Other
                                        Deductions (&#8377;)</label>
                                    <asp:TextBox ID="txtEditOtherDed" runat="server" CssClass="edit-input-modern"
                                        type="number" step="0.01" oninput="calculateLivePayroll()"
                                        style="width: 100%; padding: 10px; border: 1px solid #e2e8f0; border-radius: 8px;" />
                                </div>

                                <div class="edit-field" style="margin-bottom: 24px;">
                                    <label
                                        style="display:block; margin-bottom: 6px; font-weight: 600; color: #475569; font-size: 0.85rem;">Advance
                                        Recovery (&#8377;)</label>
                                    <asp:TextBox ID="txtEditAdvance" runat="server" CssClass="edit-input-modern"
                                        type="number" step="0.01" oninput="calculateLivePayroll()"
                                        style="width: 100%; padding: 10px; border: 1px solid #e2e8f0; border-radius: 8px;" />
                                </div>

                                <div
                                    style="background: white; border: 1px solid #e2e8f0; border-radius: 12px; padding: 16px;">
                                    <h5
                                        style="margin: 0 0 12px; color: #1e293b; font-size: 0.8rem; text-transform: uppercase; letter-spacing: 0.05em; font-weight: 700;">
                                        System Auto-Values</h5>
                                    <div
                                        style="display: grid; grid-template-columns: 1fr; gap: 10px; font-size: 0.85rem;">
                                        <div style="display:flex; justify-content:space-between; align-items:center;">
                                            <span style="color:#64748b;">Loss of Pay (LOP):</span>
                                            <span id="summLop"
                                                style="color:#ef4444; font-weight:700;">&#8377;0.00</span>
                                        </div>
                                        <div style="display:flex; justify-content:space-between; align-items:center;">
                                            <span style="color:#64748b;">Overtime Pay:</span>
                                            <span id="summOtPay"
                                                style="color:#10b981; font-weight:700;">&#8377;0.00</span>
                                        </div>
                                        <div style="display:flex; justify-content:space-between; align-items:center;">
                                            <span style="color:#64748b;">Sunday Pay:</span>
                                            <span id="summSundayPay"
                                                style="color:#10b981; font-weight:700;">&#8377;0.00</span>
                                        </div>
                                        <div style="display:flex; justify-content:space-between; align-items:center;">
                                            <span style="color:#64748b;">Leaves used (C.L):</span>
                                            <span id="summCLDisplay" style="color:#334155; font-weight:700;">0</span>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer"
                    style="background: #f8fafc; border-top: 1px solid #e2e8f0; padding: 16px 24px; display: flex; justify-content: flex-end; gap: 12px; border-radius: 0 0 16px 16px;">
                    <button type="button" class="btn-secondary" onclick="closeEditModal()"
                        style="padding: 10px 24px; border: 1px solid #e2e8f0; background: white; border-radius: 8px; cursor: pointer; font-weight: 600; color: #64748b; transition: all 0.2s;">Discard
                        Changes</button>
                    <asp:LinkButton ID="btnSaveEdit" runat="server" OnClick="btnSaveEdit_Click"
                        style="padding: 10px 32px; background: #f59e0b; color: white; border-radius: 8px; text-decoration: none; font-weight: 700; display: inline-flex; align-items: center; box-shadow: 0 4px 6px -1px rgba(245, 158, 11, 0.2); transition: all 0.2s;">
                        <i class="fas fa-check-circle" style="margin-right: 8px;"></i> Apply & Generate
                    </asp:LinkButton>
                </div>
            </div>
        </asp:Panel>

        <!-- Payslip Modal -->
        <div id="otherDeductionTooltip" class="other-deduction-tooltip"></div>

        <!-- Payslip Modal -->
        <div id="payslipModal" class="modal-overlay" style="display:none;">
            <div class="modal-content">
                <div class="modal-header">
                    <h2 class="modal-title">Payslip Preview</h2>
                    <button type="button" class="close-btn" onclick="closeModal()">&times;</button>
                </div>
                <div class="modal-body" id="payslipContent">
                    <div class="payslip-wrapper" id="payslipPaper">
                        <div class="payslip-header">
                            <div class="header-left">
                                <img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAYwAAAB/CAYAAAD8SPVJAAAQAElEQVR4AeydB5xVNfb4z3sMwwADDE16E1ERAVkpKhZwwd5XccWKP+yKgGtXir2CDSv/tevK2gsWVLCgIrgqiA0QUHod2gADzPzzzZs87tyX+959ZYYZuPOZc29ykpwkJ8k5yUluXrg4+As4EHAg4EDAgV2SAxs3rC8eP3588bBhw4qHDBmiYcyYMcW///67lR9hCf4CDgQcCDgQcGCX48Cjjz4q1WvmyjHHHCO33HKLjBs3TkaPHi2XXXaZ7LnnnnLEEUfI4vnzSvElUBil2BF4Ag5UIA4ERQk4UEYcOPHEE7ViOOGEE2T69OmilhOyYMEC/V67crmoVYZMmDBBmrZuI9OmTYuWYocpjHWrVshDVw0S3tHSBI6AAwEHAg4EHChTDvTv31/efvttrRTeeustad2siZbDyOJNBRukVr0GcumllwqKo1mzZtKtW7foSmOHKIwPXnhGjq/fUJru3lYoXJlyJyAecCDgQMCBgAOaA5MmTZKXX35Z1J6FVgqYnWorWWwAE1XPnj3FKI5fpv+g0517wYX6Xa4KA3vYkF7d5K6zB8i5tw2XUy+7Ujau+FOm3nmYfusS7bBHkHHAgYADAQd2bg7ccccduoIjR47U7+rVq+s3CkRtfstBBx0kX331ldxw080az4TemKdmzZol5aYwXh3zoAxU9rDfP5sm/a4dKgNuHCFr/5wh31zXSlodc6NUb9BSFzB4BBwIOBBwIOBA5jnAqoF9CZSDm3rv3r3l6KOPln/96186qKCgQL95nP3Pfrz0nkaZKwxWFUP7HiwvXj5YslW2fa64UC69637Jn/O9fHdLJ2lz+hOyW+cjVEjwH3Ag4EDAATsHAmz6HJg15w9N5IADDtBv52PixIny/vvvy3333afRAwcO1G8erDJ4z549u2xXGB+Pe1kuUquKhd9N1hn1GHiuDHnoCa0sZjz6N6nf9Rxp3TdiG6NAAQQcCDgQcCDgQNlwYPPmzZqwMUNpT8mDY7Ucr8UcxQqka9euJSGRV15ennaU2QqDE1CjT+8vtZrnytbVIu2O7yvXPfWMNkOhLMJZjWTvM+/XhQgeAQcCDgQcCDhQthxo1rCBzmD1aiWQtWv7g/2LtSuXC6eiUB6sNkwopqz8/HypVauWnvgbfEbeHM1iY/uzUQ9LnlIWhavWS8vDuspdb38khetWyIwxfXU+bfuNlexakQpoRPCoOBwIShJwIODATseBJq1a6zo99thj+u1+YHp64YUXNJqjt9qhHj/9/It6irDPkdEVxpwZP8j5LRrKounTJEcpi22b10t2vVy5c/wkneF39xwqoXCO5LY6RRrvf5zGBY+AAwEHAg4EHCgfDjzwwAN683rGjBk6wxUrVui3efTq1UuvMlhRvPHGGxp95ZVX6jdhGVMY3036VAZ16iJVaopk1cwVlMWW5SKP/zhXcmrUlOmPnyvFWwtkW+F8aXvSCF2A4BFwIOBAwIGAA0lxIK3IF10Q2czu1KmT/tbig3fekt9//116H3ZolC7fXoDrc9gh8uCDD+pjthytJUKYR7rAh3jDev9dMEFVqZaryW1QyuKe6d/rD/PmvHOfrJ3ztsbX7zxIarfsqN3BI+BAwIGAAwEHyo8DTN6nTp2qM+QjvXkLF0u7du30pF4j1QPTVItmTWX4bXfI4MGD5YwzztAf+akgSVth8H3Fw2cP0MoCgkD+gvVy5SsvSduO++kTUYsmXS1Vcpro1UWbY64iSgABBwIOBBwIOLADOMAJKO6PImtWGnzZzUWEmKCAoUOH6ksJuYhwyJAh8tJLLxFVQ1oK4+nbR8izlw8upSzWKWVx6m3DpU+/M3QGP489WSmLPbQ5itVF8IGeZssOfXDqge9j2HOa8dWXgjmRN34OLezQwlWwzP0Ux4uf8Djgpx8OVo44tCdjhLFS2cdMx44d9UWDY8aMkfnz5+uLCE855RQBUBQXXXSRvpRw1KhRpRonZYXByuL1m0ZKbbW5bShyIqrL6Sfpr7jB/fxcZLMkFK6qVxfNe0XsZ4SVB1DG4f88WW495/SMw3UnHKEv7Eq2Hl7lAU95k6XnNz6dHfqcYDtD7TFd2LqNDFF7Tjf2PERGKnMi78HKf2b9hvKPUEioH6bGVAQeg4n6uPkOjm9z/JbZGe/R666ytiHlpG7OuE7302pSQ77usiRK56RhcyM4oH1xl3bixU94DD9PqxnSZafuKBcbPT848rTVBRxt64eGOw68gxc2/qTS9m76bj9ldeflx3/XBecJfQCe0y8R2unw0l0umx9+k99lPfaVk9WYoD3jjRnqRhunwjfyIb0fXqQThzzIy9SXSwa5pXbjhvV6L2PRvLlakTz++OPSUSkVE8+8U1IYdM6n1crCqSzY5M6ulyvX/ztyLGvZjx/Jyh8fklBWDSku2iI5DQ4t972Lv377Waa/8qb89O64jMOMdyYYHvp+08mneZTn14/eFHia6UFA56WDDWzdRl5Wbbb452lSQyl52q6WejvB4DjhNvfLCfKUMjX2VwqEgZpMuZYv+FP+Z6nn9wqXv3yZb345I85T+2E/PB/bjonaYd6MH+Unla+7D5CuYG2+MwtfbgTCwH1bC8p1/B0jJX/h7IT8ZFyQ/5jT+2vlAj9pF18ZOiLlr1wltv5j+g7C3xHdlxMewAvK5wRw69et90UjmUi2tnDm6+X+/rVnZeLDowSe0y+Z4PSrmasVMeMqmTIkivvdpE+FiRWHeN5Vk+KVc2cmbGPGDO1AGzNmRg+6KHrDa6L8CF/w2y/WfurFj5TxaiwwJsjTCextsJdhjt46w5zupBUGAwbBxga3kxCb3Pd9OSO6eTJ73GXaFEWc4q3rpFGPATjjQxmEZtcVfWqLk1uZhCoplPXVh+6X3DjlyVE0J73+X/XMzD8dn847/bVxQnvRqc2hhEQ5wCvi11ZK5ZO7R8mZanAmI5C4BgYaTqiaKNM44eGsLKnaMLYtw3HSEJSVnS1ZFp4n234I+GuOOVwePL2/rF82X6+sUQTJ8BNFDSD4aBdmypQxGaDcTp4ady3Fm3vOPS0ZUtG4NpqJ+BpNnKTD1hamDone8BugX9ZS/RJAcF7X8xBh5pzMpMZWbNIzueIADxOrVMYM7cuY+er/PanvzmNybcvLjatarbq1nybiSdLhjAU1Jtz5+/WH/UYkHpqcr7dhJH4Da9W+xWXPPy1GO816/Ta1Z7FOMEURp2jrUmnc7TicuywgcJgd0sBeTEAgPn/9FV7BSeFpKzo+nZdBllRiV2QGKGXjmpdklIaLTKX1Ypo4T6205n8zUSsKv0rCq8K0B+0yRq3gEFBe8ZLBU6Y5n00TvwIqGdoVOS7jCXn08ztvJj2pcdaLfn1e61wxkyv46QxP1k0bUy7u0LtGTTRQRsnSqIjxfSsMGDpMaXKY4KwI+xZ/U/sWR511nkZvXPGnLJl8s4Sz62k/5ig+1KtoX3VjQksHinXt/D8+fPlFYQURLwWdFOWLsI8XL1EYnXOEaitmnba41HuTUvIcUCA/AwUKt1XZMm1pKFsNNYu9+dhetuCdFke/x/yEwkQ4eVUUvsFTeGgAP7z2SoPSwMzGHoJXnGTwzLg5hMLkJJl0PuOWeTR45QWJMkdA00aXt26TlCkIuvCLdLihw9sGXm0M3hYfHCuOuZ9NlKt699DfPYDzAq5Q8qq/E++VHrwzns1dtFlka2EhUVMC3woDQYF5x5kLBSoqkOi+BWFzx98vVbJb4dRQrMxR9fc9XrsryoNy12/TQZp27pkytOzeIanqvDpysNChEyWqoZaMmK4SxYsX/u7TY3UwQl47HA+UA/W+QK0IR6t9gSfVJhfwgHLfNPETOeCsC4Vj0Y4kUSf0Vs6cL6mYUqJEKpEDxTtonzZSUylK6m4rOkoBnnb5x7kCT+EhcNkrL8kZjzwgrQ/oq/nJxMqWntXbLLUfxqauLTxZHP3n9vP6J5tsh8dnTNIvndBkn67COM3drZXAZ/olkxwvXtJGjLF/HdwxqfoMObSrNgeR3pbQ5L3vcf10m9K+BmjjvY84KW4bo4SW/TRTRvzzZBt5jatdv76+QslZf5sbfsArncj1qNWgcUJ51ryb4mmzFq6U/r2+FAbL5jVz5+u9ACfpdctFblBChg0T8Py+hdnoxg9gjmrY6XCcFQYKVLmHjn1BRk34MmUYM+Un/VGin0qxl0CeXh3SSYNZLBvGzGyd+GTcXsqJme8I1V7UmxVh2477aTMipkTc+/c6XLhN+CGlPLwGZbWGIv/voh2zH5UMDzIRlwEeriZiazcGLcILgfFftSrjYk14Cg8BjpXzA2HcofaflcvloP+7UFAstnKhNCaPfVbYH7SFJ4Oj/8xUCigTtJLJN924jA/6pRNGT5oqjLOxP82T14qL5T0FTHJ6XzFU4D1t4M6XtkLAc7DAHWbzszm9Wk2C4JstnDY77rbh8ppq45ufe0VoU9rXAP6R/3lDaONjbhiuFYeNDkrjZ9UuXiZDfvKB+jrrb3OffNWNwg0a7jyoc5+BlyeUZ+Qx6P6H3Ml9+xMqDGaT3z4/Tt8J5aSKQDlk4LkC4wx+3vj7xLm6AJ9Vo71UxG8vCsrgBAj1tcEr99wm1dXKwR3GUtbW6XNqiMB3d3w/fhQNipyB44xPhzpTzXid7eUMd7pRHte994lVwEG3oECSXvY76VcG93eTPhUEr02QmDZ7Qq3OEBhmwuRVL76cRRHzMSsCyBYP89Rjp/dPaLawpXXjDC1MLe6wiuxnRZeofPRNhCu8Z+Vh2sKZDgX83t2jEvZR9qY+fvhJfe+dMz1u6DLBYuU94MYR0cM8hNmANibeXZO/ENJZ46iNeg4MpdsuRTbi5YSLqzAQPmzM0QHd5dlcIDL4wTFR9Ea1d7Fm1nP6GK1BcndUnXaR22kNbld7w8OZ70+MWZ2hcI+6arjkNdtD37vl5AuzkbdvGulE+XavWLhAOPXiTkAn26vL/m60px/FgtnNKDUGkAE6zcwpX3um3RkCRp19ojZF2erCDO+pX5fr1Zkt3AvHqoMVXr7aK/KKY8yJXuF+8eEaIg8Mvsxv9EoXj1Xx6M+nWWfbVKaGqv8bjz2M0xPGDL1cOLVoi8CK51E1IUBB2cK9cB0POlhuUUrDq40p1/P33OmVvMLjGfueheSYHjZRdwSWg4OUjdY5s3LvXZCmuGiT5DbvgnOXBVYKdBI3A5iln3rJ5cIyEgHkDsefSbNClhpA0yZ+DFnf0PucC4RNMmZy2E6xqWKTb390b980KmNEDh2wEmA15S4/eMywzCjdYX78KOIjh14hTBjc8bG/v3HXTW50Sn4mHd8oywArpZQIVIJEtMElSg7ZZvTUn+PLXtVgIvfbx5NjJnLEh96lao8PpYQ/FuJjUBrcdsGq3h2Tck1Qqx8/qyl32org91QY2NrmfTYthqHMMluoDV9mS6YChetWRD/SMzjexUra1G7VGecuC3z4QydxMgAef4Tc+AAAEABJREFU7tWnp94D6XncibLJGVjiZq/gjftvL/H5fzVo1ly2WaJThjfUqgUFZgm2ojC3/HdDsWBDxpaMTRWb/D3jP41e/WJNWMmRX7z9hjJBxFaCdtvjsK6lzLCxsRJjBtw4TJmeYuOhoFBImEpiQ5PHcErunlP+rvLakHziSpICOcRkyFbcTcoKgvK3hU1+9y2xnVqkjTnZxH6ULZ1f3BlDrpYtHpEZnzO/neIRWrHRYVvxsLFha4Nx7nDs42wYO/FLpr4r/IKeE4e7uChfqtWpj3OXBFYIRZaab1ab7sdcEDEXMIvpeHxfwfTjjIrwmPftTElWeECPo890fCc93LWa58qjZw8QrrNAcdDO4AMozYH/vfuavqa/NFa0+ePYS4e60Un7mRlzFN3d5hDKVo/vP/9MPdP/pw9xVPPftwxLn1gFpsAmuG3FBi9/+/47a8m/fe8t66lFVvsnX3ebNU0ySKwvfTxWktXUan/KB+8lQ67CxLUqjDHX/ktsZhQ6+AFn99O30DprsHTK02rvopYTFXVXxA3vaOHK2DH+qTHCSsGdDTOMg487IYo+beh1sjH2VxO1ffW/Dz0QjefXQYdHKdniozTyF87W1378s35D4ZqLp28foS8gLA8Fklunjq1Y8XDlGgYPFs+cLwhbd8asBDv0ONCNTsl/oFpZIszdifkSetqHyQkThOXQ59/SJ4fc9HLUJIENYK+Ztjt+ZfTv+beuslWtJtxlh5ezf/jejdb+OWpf0dbGrAq6HHqYjpPuo+fxJ1nLxW8GMSlJl/6OSB+jMJjRfjH22ZhTURRuvRJqA2+9G2cU2OzetOLz6FfdJqC4aItwQsr4K9KbKyoW/jFbz96pb7Lgpy7YSGcpG6m7UzK4e19xoTJ51IySwa5NmaKIEkdWzVz5SrUFQqwE5euFKSm7rsRsppvElAlBwkqEay7G3zFSuICQi/KcCiTTdlZs9B89O1Y4ynjXBeeJXyD+ij9+twpxU6dMvZd5HBqAPjNWVnC404V2nfezmixo87lfTkiKPAdQOnTvISffNlw2WTbUMU3ddfrRSdGsTJHbtG9vNcOGskRmfPBaTFUYmyj/mACFYDLXrG075Ur/v2mb3WWrhQzjj6O8mR5flqwyjopRGE9cO1TPbN05mdWFe8As/f4DqzmK9DkN2/OqcICw5AIzbp5MBvjid9gxh/iqDyc0OB7rjoxd9YQLLnGjhbPeKBN3AIqEr8Td+ET+Oz77XjAf2kxTzrR0XvY3aqmZKOBUINzCirBGoTrTpOomr0U/TpZvXnhSuEzOLxB/45qVqWabVLr8lausp8zgY2u1f5EUsTiRd2vW3CrkSFK4WpLed9iyaaO+JRqlTFmhYwC+o0hYSRrczvSuUTtPii0Vot5sYLuDuHCxihtZ4s9Rb8xJ6pX2f92GDYVJho0QKxnazBZWkXGlFAbL1l/UUo1ZjrvQBaoT97/6ejdaVnz/ut0cpVYY1fKax8SvKAiUBgIyGeCL37ymrRJWgZnD+3ePilmlMZAbdWgVY9KDIJtsKBPcTqCcr1wz2Iny5eY4IB/gYZO1KSIvIgwyo0DYw+ISNW7t5IpnZmZe6fzioU//Shb80k833uplS60kitVUsVG7DtawVJBVc6p7CpNtimCqwuTGN7/QEwVFotQ//ejVm0Ym/DahVKJK4smtlSu2vUKKDy95O6HA4xssxmfj7plrYxQPfHfmbdwouPUe5TBxKuK7lMJ48a5bxHaMltVFuz49YwRd4boVsmn5lBhzlKloVk7Ftlebcmb6/eW7b4taDceQRXgfdcmQGDwIVm4cV6XT4ncCJofvJn3qRPlyozRe3LBeDrn4CuH0DbNMXwkdkVAemK644nlg6zbCZrkjeKdzbi3cLKUGhaOG1apXc/jSd3rlkw5ljnT2USZP2yQB09Rt/Xa+S0BRvvF4xgTOGV5YWGhdRRKnWu08XhkF25gmA1Y6vCsTRPsss8cZ70wQZn7uCrAhe+aNt7jRUrDsrxicExHK8lqQOWPtfG6Ow9o2uzepqh55xpnqaf8/4rwLxLZZzVfifC1uTxUfyyyHqwCenDdX34OD0jDKw6sj2yiyMkBx8HO8nP6yxfGLI99kwS/tnTuev9pdctco4Y43d2zacNG3M3e6G21TXY25+YO/eMtmXuUCmNLKJaMMZhJVGMwcsd/ZaHMMjI1Zd1j+H1PV6iKzsy53HmXlR3DyAWJSsFwkf9H8uEXC3s9xWAanMyKrtK6nn6S/vXDinW7OlDv9xo0Sn6lMhSh1g0v2zQqGzXDu5OG6A+5A4iM86m8UCGVMRBelwRX3qZalVskFaVws5xf4YDBRuTIVnpVdzdO8kb9sWaay0XS87gz1sq/rRD4eTBL4uJB2dUfHzMiR+VTbz02vMvjhh7Oc2dnZnvtHy+b86oyalpuVDSs9tyxIi+gOThxVGB8/fr/1XDIV5pyzrZwFi2cqheGlZmwpKgYOZXHB808LF5klA+wJ3DL+i7iVeO+Zf1uPJLOReeqgq+KmJfCE24ZbvwLmmDMb6cRJFzBVoTz4CG+cMlkZBdLm4L76lA1KhBWAVz5cp/DsbSO8gj3x8P2kq27UF6SNnjRV/AIfDLbocqDnqS/PDFMIqLtbI6swCSkb4+zJyX0pHy/71cvV7MMjQljh+VZDvVL+Z4LX/ex+Md/3QJD2e1CZrXDvDMDJNnhmq4tN+dZQex7WuNVytenWFpYKjpWPbV8SWqo7CXsvuCsTaD4z2+DuE5smxH5+yAn2a3k3LPxBJMw5HnuVi7cW2gN2MHaLyr/Z7nvoPRmEpwd4hqvk1n9mFBNHPRyz2U1kTFTsEfHLYPFgxqSPrR+NZdfLlU/URjp5QC9TwOyL+hsFwp7H8ImfSMuuva3n+smXFQ+3q6ZSlvVr1kCiwkJe/XqeJ24YI6nU2VbZRXP/sO5zoai9NkptdOLhBj8wRjis4o5D+3GxIqbFymgWcdenQG0eh9xI5YeX9TvEHlLZLc4JNZUsYwcD5v36q9jKRR58nZ7upAA65Q1aYfz4xSTrZ/KmMGykGbfzvXnVdAnFURjOuLuCe1Kcn1dFGc/7ZoL8+tGbcYFjp8S18YuTIPHysKVJFocCYXbK9R/cF2Yza0CTgTDL46MowisrxDuDz2w1U3XmS1+EhptPnMbqenJ/NzolPwKJG3JZMboJ1G6eK08M6C8oLurlDq9Mfr6psk1b4WWHw4+MqQp84QAACsUdyMw/Uxdr8pW5rVzk2+Kgnu6sK4VfK4yv331L/4CIu8TYtA8aeK4brf1+ZlpbN1Xs2aSuSAYfr941wvplt8kCRcDsLh4Qx8R3v1mlxPsJV/ZP2IviHjB+D4BfcuMakONDIf2RopteIj97Kj1V+9MP3HEZCAxUN76y+1GYnAhkULvrwl7exNfGudEp+Vktsmp0J8Z02fHgXm50yn7acO+je1tNU3xx/Njl5wv7GilnsKMSOvKd+tH7dvm1WqR99wMdMbc79zvxXEGhbMdEXHzw+sXrmWnjDx4bbTXzc1ryoJNOi2RYyZ5aYfz26ZuCjdZddq4u2O8we+cNb9so3BXlThP1q5VHwZLfot6d3YGwXupxpUSm6o4yYcbP9zI2mrN+/EE4xfTy5YOFmzrnfjlBuAaEs2qp3k/Ute+RQj+w5VfRzUu2MvvBMZgZ1O64CPiPlckx2S/v3XQwBbFadOPxY8TN1PUj0AOGPPZvq2mK/lReH0RSjrIAJq7/e36c9XQnpxI7H2KXX/RrlLO7TEzmpr3yZkoTLCctjsEv85AHtHGmrh9x5lke7jCdf4Paf6PzuDOkYlxh4Mbj38bmBg4PwFRVuPpXj9CdD82dT7ZvWKgps9VUgLRuII83H7ff809bMQPABo5wo/PTrnz9y6/wuWn58ecvX+YZraLfC+VZ8AQBHH1G2NiiccT5vksvsAX5wiHgHju9v3VWz0qug1oNcKLNFzGfkaB37iMPeP6wj08yFTIaJlr6vLtwjLfW3Tt4/mbJwcedIMg3dzr8mKseuSL1NoYGv6dSoyGu0kC5Gql9FfYNS4dUDl847saMqkM8m64Kjvu/rdD7CCpmk7iJK1EgSpdNYAS0u9gIAY6vAmwk+wHiApxQc9MjD37ngDzdYXRCVhNuPEqDGXMqPOf3Gao2dFMUfQ9Sw+YtYwN2Agw27gM8ThjB/+lqBorJL9mqoiyuP6aX1XwCLTaoT7/mJpwZBw41NFUCFIGVceI7iCCHdZ44e4D1F/P4AaSTr7rRs2SYHvnNCtsYY7z8+dk0fdeZJ4E4ARxqgS503NEo1z+H3elGVxp/eOmCvwR7tLvEdCxsmzDWHYZ/S8EaCYXzcMYFLie0Rfjqzf/KNcccbguqdDjuerIJapRFl3+cKxxfBdhI9gPEBdoc1tt6lJSDzK8+9oiVT4cNvcJ6LJdVB+fvWSpbE1qQD101SB+ztXV8rjbYs1MnS6qdA8Ulm1y2aasN4+KDu0dpgYISsMVx4xBug3vuJwumxv7GDHHpK+yd7N/rcLxlAjeNe1e4X6xMiJczUfrx4C5trHuGWnap2T37N/GKxQ+YeRlKGC9Txz4rCH+/bcwkbmjfg+UnNaFghe/Om3JxFVGicrnTVSR/OJ7JYbe2e6dV1pBSKOsW2s1S/B4EH6MN6dUtrTwqQmKvWThfyB87YGDKRWS2yYzETYDOzA2zbjz+0wYNlQLLVc+E8dHdsN5/FxQBAgycDdgjoeN/puz15OWOg3BjM5yZuDtsZ/FjxhnwyAOeR4sZ+N+99KycWTNXfzntxU/2tliNDGzdJrKfVC/XyiKU09VjX7CGZQpJnZhV2y7ky1QeqdJh0rpwzix9pBWeuYE+iZJglcy9ZiNUP2bf1TaZQSlePe6ThEWh/3ISkOPStsj0fU419lNt/PTtI3TZbPFoe8L7128oC7+bbF3xkI5yJfqOi3jJQnnGD6/LXy3hGrFZcoKgXsvdYwNKMFVr1Im/6a3ihcLVZNPKRcoV+48NkZkyS7/KvNKgI7MR7e64zCawYXodSY7lSCyG2SYDKTZE9D37bJ66wxAKx147VK8M3GH4URpfqD2Qi5QAO7NFLT2DQoFwKy1K4rSaIbmx5yGy6Efvjo9wO/em5D/cI//KBJhxuinT1CbLleHUg1kkQoVDBvDzn7uFhAkQp9MQavCS25A5gADf3X0EGgAC65aJn3ja24mTKRhw4wjh2wT6Z6ZoZoIOfIRXF7ZuI9wK7QTw9MnblJKA19xrxrFgGz9RhvR/xo6fcvXpd4YQn3S2+JggazXPFX45kzY+vV6kjZFZpo3Bj79jpFAm4tvo0MZXPP+0/rbLFl5ZcOH8pYtFyfWY8hZtFqnfNL3bZkPhHFm/wP4DJpi6ug08V8JKWfFjJreec3pMGSoD4tWH7rde2MiewanDH0i7Cl7XnnPEljurbBlcetf9UldtrLESsIUj6BgECA1mUJOffli4QhwlYaS7kZUAABAASURBVMJsgxFaKEdm3igm/Ds73PzcK9Lu+L5xN4wRdvATni3+eZrwvQ1CzfCStxefjCDxK+C86CSDv/7lNyukaQoeInTdAB7AFAiv4bOtvgj9TqefJPR/W7gXjvg9lCyyfa9i0pAvZUAh0MZ/TpsoybQxY4YbqQ29yvoOcz8OSzt3Bbi8rHot+6/oueN6+sNVZc2sCZ7Bfc88R7Ah0hgcjWPp7hm5AgZgs+QIHp3IXTxO2fQ87kQ3Omk/nazAYmJi0Pz57UzP43+PqLBaTVt5rjQoCDQouwH84L0A4Xa0Wr0w8/aKszPi2U/qq+pN/bdtXh+3ivDQQLyIbIoioFhZ0Mbx4mY6rG3H/fSs2mvllOn8ypoeEyPahjYa+Z83UsruuqeekXOUCRI6TKTiETHtyztePFOuIa+8JDvLmAlvLtjgWedaeXU9w6rwFZNnaCQgpBTG1oJfpHDdigjC9WRWVbUEx+yB35Dgw7MSVIV/sdmNWc1dUDpKRzUrzcQsHBoctbR14hy1Onv7qcfc2Ws/KziUxsFXXCgMAsqkA1J4IFgQbiypmY2lQKLSJ6Hed03+Qv/qH7ywtYefStIOtEenf/STF1cuF8aAn3SZjkN9OG6daj0yXZ5k6VFu+iW8bHVAb+GeN+qULB1nfIQ6dOq36aDvlKKtnOF+3aSjXNzNNnbeXMHs5TdtRY8XLtq6NaUyFlWp7uuUVDirkaz6/RvPPP6uZm7MtojAUpQPz9jwwp8ubN64WbC3M8CdsDZdwiXpn7t8sD7L7aSNe+lqkT5nDSiJlf7riPMukCXLRW/AQt8Aq7O3Hn5SWOnYckFpDHnoCT2Y9j2unx4EpGWg0akZdIBJixs87UEczE+4MYsh3JKZCfP7eOTlBFZdJq9k35vXrtZmFCc97U5AaGthYcb6APtRL/61Ttgo5QZd+IMZBB7BN/gHUCTeAHh4SVmJe8BZF+r2wNTFpitxkwH6LrScAC4ZGiYuG8O2fqVpm0gZfnN0WNNX+0LJvuE3AB/zmu2hf6USAc/JQ1ZNmSgqdMZM+UlGqD0lBD75UU6/bUxcxhqTC1amTPgyUS5DY2vhZlHiJUYWpDO2DG0/73A4K8tPvJg4CKMYpAURUvsYq2ZOsIREUFxsiOCL+ET4aOaaTl1KfqLSYFN7nzZosNBwt6uZoRPuV52h9d7pnQBDSHNJ3x0u2uQDfTb1Uyt1bCpmKNCEthvAr18X30zCIEBA/XfDeqHMKACO+yL0WFYj2MiVmdXeR5ykf3CJ23y5xfa/G4plgNooTUa4dT6klzxs4QttkaqZ7vKHn/Jsy7oNG1J8K5xz43DPdKl+Y0R7cIPuS2qFcJPqS8fcMFwQElzXbviZu1srgb8oCK6Sp91eVvxHgdMe1sImQHKMmfaGlhPAJfoRIRvp/Xsdbm0naEMzHl9t9PzgbOOF/PwA/fFJNWOHj49/P0v3y1R5mais8AaBTxszZmhjxoytjcHTxsTj9mfGGpOLRHmkEl4WYyuZcoRrKrMTJ6KSSWTiVslpIsVF3P1qMLHvUFYNyf/lrdiAEgyMdVq3GHBhZWq58/yzSmKk/qIzQd8NdIZkBKCtBKSHjps2fvB+FaqNtg0HTWi7AbzfWQxlIj4KAJstQo8Z83+WFQtvZlbYgPnBJVYT8M9WlkQ4yuMup/ETlii9LZyyGBrON/WhXrY04FJNR9pEYPoA/ERIjJ40VfMRfo79aZ6+xh0FgamDMscrZ6K8CDf5QcsJiXhAWi9w0nG606HplRd4Zx7JumlL+k+6fKQcfsHwnDZmzNjaGDxtXFY8c5aV+nvxjTBn3LJwh+s0bJQy3ZyG7X2lLdq6Rtb+OcMzLr+3wZLPRMiulyv/e+VNqUz7GabswTvgwK7CgaCeux4HwrXq1ROO0KZS9ZqNO4gkWGFAN5xVR5b/+CFOK2CWcv/QCPsZj549QPgoxpooQAYcCDgQcCDgQLlyIFxLmaQ4QuvOFbMQH/W58U5/dl2f32mEq8qqn95xJi3lZolVU5mhjS3dBHLR2+hLzjfe4B1wIOBAwIGAAzuQA+E2HTp6/obxulWr4hYtp15TtYeReH+e47WbVnwuG1f86UnvoLOvkG0bSgdn1cyVX96fKLYvmkvH3AV8QRUDDgQcCDiwgzkQ5icpt1kKwdffKxf+ZQnZjsrJa6YUxubtiDgujtcun/6pZ4yex5+kP+JzR2Dl8cSA/m504A84EHAg4EDAgXLmQHi3Zs2Fm0fd+fL199olC9zoUv4au7VQCiO/FM7LE8qqJfm/T/QK9vyAiVNTmMy43MszcRAQcCDgQMCBHceBXSZntendQPhRHluN161YbkNHcdm1GkiVnD2i/ngOzFJr57wd9/sKLnrjQyc3Ha4OefumkZ4fqLnjB/6AAwEHAg4EHMg8B8KQ5NN6t6BmZr9m7vy4Ap602XXaqlVG/G8xiGdg7azJxhnzPvC4k8T2s4lEpKBevwFBeAABBwIOBBwIOFC2HEAOS/ueh1p/t5kvsLds2hi3BLVbd/d1tBYiHK9dM+dbnFbo0aeveF1Uwirj1V1klcEPtmxc8afkz/lelv34kQbc4KyM28WQO6K63IfGt0S0g7tNaK8dUaZdNU/TFqYdeNM24HdVnpRXvbXC6KQUhm2NwN7GsoXx9zFyGuyuVhib/JU3XFVWfP+SZ1y+qmy23x7WX5kjUY56cOGfeiX1j6D9+ub2MvXOw6Lw/UP/SIpGvMh01K9v3idKm3x+fu7KeEliwijjvAlPahrThjeXaXe2kp8eP1x+f+F0DbjBTb62sVD2Pz99xvNSxxjiFoSzvLjJ3xItKZSTx4lo/j5umK4rvAKm3XNUUnnZIiM4yBd6wKzXb7NF842DHu0IzSkjGsqPD3aytsl3I9sK5af96Au+M0gjIn2AOgKUj7KmQS7lpORNGZyQMrE4CVEI9BnyM21hxgbv6Q8fKuC/urGd0Gap8IP2c9Yjk27K7lU9xnI6edH3pj9+rpAHtOCVV17p4rXC4I4a20kpbpnKXxn/aG3tVp2VwvB3Uop9DG6vjSecepx6pvBbEraKscrgB1RsYfFw1Ru0lGa9rxWO9m5Zv0iADX99KnPeuS9eMt9h0x87S4q3Fmi60N68arrsfuodvtIjYOjgKIOFHw/TNKrkNJasGu3V/lCTUgAunF1PNi6dLn99eJ0eIAjFVGa4tANlBXD7KmyCSFsLftXl90Nz66Y1smXt/Gj8TcunCHVJkEXc4KKthbJt02JNszD/N9UmhXHjewXSL1DMCCKuteH6G3gPVMmxtUldKVwzR2i/KUqx0J60qxf9TOC3bdoQ5R91zgTNZGkglOk7tLcBxtiS795NlpRnfGQFAhFlveL755Ss2aLHhldbhMJZQpvRdiiPZMtCvzF1ydQbmvR3r0oWbSsUZEaq+dH31v/1lZqMP6flArxi8pZs3b3K58RrhcHMfs/Duor7wzkCly/w/nYCQsmclCI+x2vXzJ+O0wpde/cR22rHRC5SjlS+y2h5+HmS2+oU4cv0kFrpMPAXTbo67pUlKquE/8xKEHbcmQXdbZtmy74Xfyp+7rthNoCAoYMzAFAGZFikNnIQAgxGJ4BDMYXUoCBuVo29ZfnUsTL15lxJpXOEFB8A8swUQA/wS4+4AO2xZPLN2gznN61XPOiFwqxHvWLY8QjAL6+uK0u+vE/C2XW1sg5lVdd9Bt4728K4wdNeUIy0SXstsGjXVNoEOr6hDNrPd94q4sLPnlA82kNCqhzKq98cgvnro3vxpg20BxMpBGKWmkCZtigqXCXw3bQBb/xA8daNQjz6EwWY9dLxesWB2y9QH0DH5yaLNKHYx1Ua/DopeQLkW7x1nZrw+Act11RfNX2wuGirpFJ38o4H6AQd3qnvsTEze772/uOnGTrc68FJqSwluLzC3XgGcrzba9vt10WquhM5/Gocy0fPPOXA+Hd2GPCEmqFgPivWiejcM5/qp92pPFj6/fXBRWrQNNHJ6bBNe90reW27aH+8x8/KZDX/vQEC71A2IsV6ENBhGh/8L610ul4/X7rdul4DbhRRo4MuV3XYquNCn7RZajDROZgZg6uskKX60cwnj0540KIs6ofy/u25I1VbNhYGHXkgmIqU8m7Q5RzZ86xXhDagPQ65v1iAHiOW63Zq1ucWLSxpf9ox0iZ76wFb5kqDgu4A2Kj22NbPf13XmxVY9UadVL/cov2sMhgb6RSL9LQHfSKkFBJ5bNu0RE36DpO2/cZqvtMeBjpd8bns8c/nJa/9iWpsLImWJUuNjVUzntPmmmTKQ35Vc5sKbZ8u1Ot4juQ27+Ire/KFl9TRD7Q48i6h/1FvlES0DyqembpnUi5EFcahJ5ykf9vBWasqNUVmfzfFibK6azbrrhvIGuhCMpiYUbvQUS8z87ZH9xb3qS0TwXz9ncodUyi3dv2fE0wn0KMjIhCw/eFPFn578XIlYPbQyYqVSSqnYQ9pe/y/tD/eA2VBJ6ZBRUJqJlGgYKMWSgfe+rOmgdLBlAY/ANzgoH/Q7bOk5dGjowND1B+0FqkVUyY7hyJbzv8hJXBy5PfnLi3XfFEWEeXNZZqqPYq26D7CYOx59xLZs98tslvnI4Q2oC1M4ehPtEnrvhcK7YZS2aaEGoNeVLtmKQWIIke4Stn87TCqi74eJ1WyW6n81eRL8avtSSNUf5yt/KLxCyaN1e5UHzOfOr1kbEXaA+G9/7U/SqeLn5XG+x+nJ2W0h4HaLTtq/D7nPCjdh80ShC5jkvxZbSydcqs+PILfFxRtkTptD9NtT/unA5QJC4fffKvlNdd1oZ6JALr0P/JALqA0I/JNtYvKkLovUnIhU30wqjC4OjikMnD+c7R29sfex2BN3NptewpLIuNP9N5WOD/uNSHdjz3RemrL0M1Wjsnvel+ZroI9/xn4jXrcLEVqWUskZpN0Jk6/4PcLKBlskygdUauDoq1rpNMlLyRMjnBa+eNDajA00XEpR26rw+SgO+dpoaSRPh50FAYGA8kMjKwa7YXOwVLeB4kKFiXSwZlQrJn1XEomtlQqxEw2oiz21skR9rRpD7V6gMca6fNB36JNQspkCB1RSoNV7K8vDZGd7Q+zXUiZQJjVVm+yvyCwcxocqieOtCF9PNV9HPovM+WQmiXDx5DiZ7frPxOUgx8+osi7DHpNsuvurctDmio5e8j88bfj3KkBBdP5yulKeS9R9YyMKRT7X5+mp8AVMf0f1s+Sx1GOX78rQck25eDHgtTL87/Gbq0FgekZwRWQaB9jry77x93H4KclJz6XmlmKojBbQFHQGfFnqZngz2NP9m0KQbmgZKBBejQ6s0s6Kn4vYACVEk5qVVK3w+nCrMkrTTw8+TGQqtZuFR0Y1IUNv1Q2wuPlVbZhdOzITJJ8qMPs/5wdd1JBvEzA9lViJH+E0/7XfC7wNhX6pNvvyg/VgJ2tkherFVNVwXSDYlKIneIfM1vELq/YJDt1AAAQAElEQVR4pmzt9fc9XterUY8BaqW8TrsZ439Neka7k33k//alhLPq6GTFin6bk1LbE+lw/pMl7SC6HTCVbVSmNNnJ/1DejQ68SrXFRl3TkFLsK2f8V7vTfZRSGLZrxquoHOb9+qt6ev/XaoYm93dFCFTYx1gb53sM9jFQVMS1ASufed/OTOvL7w4XvFLSmYpVFpG1VSJTiIqo/1EuzFjwsEJgxcLsEn88mP3GrXq5LmrmibJiJsZSUtL82/eC50vVJRSuJgs/eSxNquWXvEjtE7Q56R49qOGLKP6EsxvIT0+dLWX5h+DjdEpIzWTJhwMLHS4Yl7KygAZQvUFLoU8Uqw1Y/MzwlnyTmQELvR0NCz55RGgfylG0dak07nYcTv3GL2rFzaEBViE6IMnH2nnfipS0CYqpRkNMX0kSUdFpBw66FKuJWaRficQ7cKOS7DT/DTsf65jEh7SJNROTyFIKw3bNOBvQv33/XVxG0jChcF7cOKUCVWdYM+ezUiinBztxkw6txH1qyxkHs9SUjyc4UUm50cItjnpCsDmTEOHtxxTC/oOOr+pAJ8zO20vbOcHFA1YXLNPJh3hFhSuk7akP4Ewb4H9TtdmO4IUYg3WRsltmooNAr6wBoZCT10y2K3HRygNhXpZ7MpzmMYIPoYKQp19IBv5aHD5QML1ygqdImSs3rZqfAao7nsRGNUPfuPRD3T70fwQyqypKxrtOu3NKZrYhterdnBHTYtGWrZBPCeq2P1KfmuJGCsqWEpFKmKhanfqK/6Un8eFtkRVHOtUJuxMfeeXwUqelsuqqje8fvndHi/HXbnuCKuCWGLwNEVLCluUhQtQWDq7TkSfEXHcO3kBWDZGfp3xtvCm92Syq2eLwaLmNKcSrXMxItwt9TjXNFmb3fjJf9M3rwjKduAw0NqP8rEqI7wea/f0SNaNYWhI1pAZ0nuT/4n3ZY0nECvMqXL9c28Ejim+VLhc8QvGVhTkHmvRB+iKZIdwR8rgzASjxVsc+LdiTD753dcpmx0yUJZM0sIWzYoImk54mPQfgjELLvoNVP1yj/ShjlLL2JPGo7bg9IqxMU4sm+zFt2TNgjB946y/S9ZoPdBtg47fH3Lmwm9es1DLAWauiKtWd3pTcYXeqo846TzY5kNxaO/vrSQ6M3VmzWUeRIn8KAwqsSAqWeV+fvmeXvwm31BLXBpzgmv7h27agpHActcUUIWoZLZhCVAf99cWrxP2HEsGujlIhjH2Ldv3f8b0Rt/oXNSvLqkVSgU+7dT8/4s7Qk1UZMyhmypBkoC2bWvnMIJwCy1arNpQq9cD0NzONo8/QsMGq374upcDZsEXI2+KmimPTPFMrllTLkOl0y6Y+rGbsaramxktxUb4+zePMg1NjVXIa60kYyhilnD8n8YSzFI29DtarM3CsyDlRWJYrTfLZ2QAliwygXowl+jcyAn86EKMwmrRqLR2P7xs91sp+weKZ8xPuF9Rq2Sk6s/BToJCys6+d/6Nn1Ga77xF349uUK12zC8toBD8KgMLQQW2mqZlPXySRBghJUeEqqd95UMxgIb0NKGPBwslK4/PtvNIXykRRf5+/26Kmhdut22nRNgipja4NC79Ni96OSsyqzShxhE6x2gswpsBMlWnF968rwRdR4MVqY7VeycZtpujvjHRYYZt60SaNetxsvKXeTQ4dosxSkc1vViMIr1IREnhYeSPgEHRErZLTRH9MyZfbfCi7UZnFwAdg5wCnzLZbQkS3RcOuZ9ojJ4mNURikP23odbJxNa4IVFGv36d7f52tgiVv97+pWUVpmxl4L2Dje9OKP7yCpfXekWOOnhFUAOVaOGeWcqX3zzIVBVCsNsegxCqC8/OsKvAzUDjpgjKhE3M6KpnN6uKClUqQYy4KQU7ziS/ktSeDDzYHmfVFSIb0RpepQwSXsWeZEmKmjznHub/EAKAdMpVx4epfowqcPRQmPJmivbPSwbyEmYn6YcJrfMBpOGOg6QGnlPR3UUq5htB2yfZDJg2YvBhvov4Yc6FwlnD9Cl9/c/UFkwj6BOZFFSX4VxxAoXJKEhmmvErWRKw+mObwpwtWhbF/r8Olmlp1mk3nqiqX6ZM/V0/vf2bqWTX48Mk7TqkQtY8Rb+Ob60rIt1QalweFMfeXX1zY1LxaAagyRTpoSJ9m4lQTqwOnKYqZ735XfiDJ/JW2JxarlUojyYQ90V2GnLpNlBAsffhg0+rF7miVwq/NOeyLRZV4e6EdkhU8tspCA4EnygQp6g8ly0k/5Qz+PTiAUMa8FCoZI6wAvMxtyAJtHi2KCCv27pI9YsukgQ/1yI9vMkSZwES1F4rDyBk+AJ4zbqC+FHJyyaWcCEzKKmn+sUJfOeNV4bLDdOCr61snt/Gv+Ls5f4FOgzJMBHzXhbmOywfhAQq1ijIJiuIVsgx51fGy1A8HievPqjCI839PPC2bl+MSqdpQZPqE9yKeOM+azbpFNVqcaDqIjsCHb9rj8WgY5+ZakoTV469Zv6lnZv73veh1gcFQYzVBh/zpkX9IZFYVUmGLhZkvnZk4foEN3e1xQ0qo5/i6a2p7Gn8ulFBImfpEDy5R+eRJOidMZAf/7XnOo6o/saPG0WeRsNpfwjSYbrG2cW+/i0gVZkguXODdzgGOBWNeAsPMv8URV+P0hMYHninEIwKn9lI5Yss4O/DWn/WtBsXKLIniKFYTCAShKIHIGDUKhDeXciIwuXyPO8F+HzcsjW95QhIZR/S91KFImZ8VId//IaUwqAeKMBEwgeIS0qVfPSJcPgif4UNx0VYtq8iUQxdeip3wZAGZa03T65TTxARWqZYr8z6blvDDNr74Llb2YCtBC5Iz2xvj2CNbd+2p7G+WhCWorLoiS+fNK/Gl/4KxnNKhY0KNDsnFZzQiHZWTYMx8CUsGuEV1e3w633ZfWbtKK6uyzi2z9NmkK3WVS1YN4ZZhZpHp5LSlIHKKJ1UarDq/uCok2NT9AgKM2WCqee7IdNSXD1UZDxEhKpLXvnfcIrEPUUXtPRjhjtmP2XLcRB6BjDluQuAutQZdzlEToarK3PqLFoqMy0geovEITFYg5M3ttpivMF1RB0nyj6/Yi5WiSguK/JvpTfGQNxHhX1di3/UULgLUkfpG2kUUP5ZovnD7A1cHcVUIMs3QzcTb6IQYWgzWMx55QDYtWK/DtqnnrATHa/N2Z4WxWcX09x8K5wnmGq/YjVq3lngXPXKCa9m82V7JU8JzSqdavU5qZhtZToeUxtcdUr2Z8aZCNJzFVyOppEw/TXauWh6mT2aHUUDwsLnKQQMKwSDhwsd0zA5Va9SBVNoQUjZ1v5B2ZjuQwLJv/qtWd410CRCeu3W7wtcKebfu56sJX2Tzm1U6eyCaSIoPTmBxSwOrDi4d5N4kmwIxSg1BivLAUvC/2/dLarXBmOfbDS77TAca97xVcvKaJVVj8i4qXK0VAPt4pWGxwi9WfC2I0iR+3l7H6Lvo4Au3P6BkoxEy6AjHo3XcgIHR4KrKNW3ix+rp/V9jtxZK0PrXqCFlPtmUv9CTICe24h2tJWHBiqW8MgpsuBnTFIRZWu9z/jhfg4T4bnAL7eIizCzuWOn7+TCHVZuo5bqoP2zz4aqRk1nKW2n/ERLZMUdtT0+5Pm7zExOXVPZ6GNRFhauV6cUOzFBFt0VIzX6rSWX9WzrlabV5HTlRVqRMLH6/V3F+GxRSEy72QJI9YuvFM8xVHFahb6BAeoxYrgUmCgS+YyVAkJIexcH7u7s7J7SSEE+D2n+p3bq7vgiUSWSq0O6UmwRFp2n6eBQrkxvCn0sv+X7HDdxVxs283E7LR6Eox5CauOT/Nl4Kls0T+OIjm5SjxFUYzlUG+xiTX47/AQ2bXVk1Ep9uMqXlpNSGRb8ab8y7YfOWUhSDLY1Yt2JJaUQGfG6mI3j5cjJV0qSFRiR9SJ8gYeM14s/cE6GH8ItQLFZCKk9y1EZ4xF/6GYlXXBpZgX3blXixqldVJaRXJX1ltake/TRijy82KIF3UU8CB+Oiaa97hWvovYArp/WNqUrwJCBXoYMR8Aj6kBL4FJQV3g8PHuXLHPf9nd3EKQ/g+Z8THoBMxoE2ZTWKAsEUg/kK00xR4SqdF+UPqz2wP169Qfsr64N6YmbikM5e53yoTFDITyYkkRNk/HJfWcgWw6+4CoNIp152JS9hH8PP9xg1uepcaUmdyMdj8+q/PGNlZ2fryw+9IlAmc5LLK05FwKOAGCzMBigPwjr/j//hzCjkz/5OCdPITJZZFqY1OpgtE1Z3ome/kpE/Wyd1z+TTyQgeOq9ywXaLXZ0z56nQ5YZVeERaBMmaOHebEccNiWacHGPUv4FQyRUG31BE+m5pDoTUrDYRRPp7KJqQmT7fOG2Ms28ZjZymg1k9phku92TWDjnyT+WIL2krIqAgO176P6U0OCkaEsYEv2L53T2H+l9JSXJ/CRUG5C555SVZp/YysMQnur9Jb3z7NbmoWcvWAv8mLBGhOKWgeKuUGXNKZZSmhyvMi9UGGmQQUNzIiTuTsPKnd6KmA1GCivv8vejTuaJL9nD8vSQvGk687eQRp7accdJ1I4T1VS4lExJmr5w5tymrRHlxx1BxyQGNUFZ1/cuFidIkG168tTDZJBUqPnzlK2v4Q8HoL5h6IrBE2dL9QGl7O8pnwefPQc4K7E0xCWCDPBOHBJiJi5IzEeUlakKVJ2UxWZMd9Idi5ORmxDwlavzX0PsbnO6UMvgL+6HZp98Z0qJ7B31q6ut334ybhKvOi+PtVLtSF6713oOoUSvXFTvWG1ImekwEsSEVC6OPGSr7L6ViAHLFAu5MAYNbf1yoB4foqxV22/9kT/I5DUt/MxNvL8mTiCOAwwusnCKoYj0wy6JduMqlWE9IilVWIQkrM4PtKhdJ8Neoy1HaNBiJFlLuNYL5JeIPnnBgydR3VTuyYg2pvcktktviIMF+jrnHLxC/YbeBWohBk1n+0q/vx2kFjsQyCeDIKD8FQL+2RkwC2XD/c1X+kYv3QuybrlyUROqKH5UNbueHx/B488ofUjbZxquxL4UBgYtHP67vmJr6/Li414TwAdR2ez0pvSGkhNuWdfF/Mxyx4EUBcxRmKa/wioRn+Yhwi8x0Qnog8sFNpsrIR4bM3qDHTDCrRvu4m201G3cQViHEp1xrkzTJkM4J+X9M1XUCh6mHlQDuTEN2rQbiPmq7ds7b+kOncFa27+wwceW2OkULQhKFsxvI7NeuxxlACQcWTrxbzVhLNrsLVwiTHuznzGqt0LaL7nPOMOK36nuxnsBIyfdBkGcFwdsN1RsdKbQFeyVMQDKxGqhaazfVzpvcWe1UflZSKArDYywImGzzk7zHKxFTfCsMrj4/ZOC5ek9h8vh3PelWb9BSCY48z3B3gNmUcuP9+qvXqe836g6P17zvCL2MpyCcr1406WphCY4/HWAJj2020mFEONXV5qR74pKs3ba7nlUTKaRMiiqM+QAAEABJREFUMun+wMryaS9GhQumntptDoR0mQDKt37nQWrWWKDpV8lpLH+8ermwDxFWKw6N9PFoc+xNqj1m65ghNXnZtHyKpPuNhyZW8gglocBKklSYF4KG+9Xgi0ixIMTheyoFRMlH2isyy6e95r55jZVU3fZ9RJQ5lUDy/PPDUTjTgoLFM5VMytE0ipX1I6d+U+3e2R78PABtZurFxZ0/j/W2Mph4ybzDyUQe/OAYbZZ65+H74ibLadhDafTIdwxxI6rAyDFQ5Ujxv1aDhimmLP9kLB3ZiGYFIGrDmQadMaZvUufDxfWHwmEJz4qCIGiTR+P9Iz9qA84G9fY8QLWR2T8KSVHhaknVZoxwcZ6koU0bdj7Slm3GcJEZVXVVB/qZWrEppbd86liltGr4zoOZcESQGcXTRPjGI1U+ODPmQ7E1s78UUYrIia8sbudmN3tvjQ64KK2iN+15XskqAzIhvVFLv8HnhKYH9ovGCyneocTTaY+NaoN9+2SqWPWXfKndrqczy53GzWqO03tFjpNhVI4PF3lnApJSGNikr1Qb4DO/nSmL58/zzL/OHgeLlMwSPCP5DAjFiceGd+3GzePEqHhB7uOhoaxa8r97u6dgPxdhZYHNlxlbpKb+f6ODWV8d/WM3EWHJigebMTQjtPw9GZDMYrJKjlOjsOLdM+SPqr9Y/Dre9u9lQkkpC5PD7qfeodNRbnBZypQHH7hWAqEPLllAwP3v1g5ibglINv2Ojs++wXYhK1qAI8jTKRfKGd4aPmM+tR2xxULh7JdVcpoI7ZHKyo968KuNTMwou1Z8PW5O+XsqaFR04PRetuObJawOtGWy49qrnkkpDIiwAd796N7y4xfev5FRLa+50uTp2wwL1kW+MidfG6jVpbTu2NkWVGFxDIjt56eL1VK5qiCsZzz6N2EmgABOVHhWFVw29ttzR0qWFtQhlaRYzdp+FY7ZkYdCJPxvd+qtWhiIMjmIWvFAC5oIy0TlKFy3Qptv+BgqMoumDEq4bJote535iJTHn5lRcWon1fyYBO1/zefCBKc4evqqvehrJYY3F/aZEvGCvIlDXC6b+/P9IUoJVddtS5ihm7fH/ngrPLh/7IsJgN8+Fa9yzXpfo8yIkS+/EWReR2z3PvN+LT+McslSSnzBR9cK3xh47X0480XRo7Sn3ravbFm/SLcDtIq2rpGWx13rjLpTuhl/2ydSomXE7P9cmJHTpOFUOHbzC+PirjBqt+qsGtz/FSFeZSgsLBRupPUK5ytwvgb3Cq+oeGzBCHY++S/WQiqkGrW9cIUBd98wMBA+DI5lP36kVxK4Z71+m749k1XF+vmf6TSiBD00oAVNZnLi8w8h4PwtEFG0GJxaWN7ZSg9QlAdlYYbHGz/lmzKiob5quoraPwgp04EopcPRPo74IcilnP6YUeUkYQK1FYvVVtcbpknV2q3UnsZiFUUp8qwaUkXNbrnYjTbhzigUOjxAGAG4waEkiLPky/u0oiCdKF4ipOAJX+Xy5W5Z8YX8EAhfXl1XUoGJA0Ol9tIWfz5a1WP7ZneLBBcNis8/fvsbc6WJzirDdsSW9vjb1d+qtpit5MgWHZ06Ivw5PcU9Xt8/9A9hPNAvaQve+Kfdc5RMvTlXuJSPiRh9k3ZAgHJiiwmCJpjggUJb8ePLKfGTNnADZWYMJ8g2I8H0s6a97hVjmhLVF0X9ZeKjxZQUBlePD7hxhCqC/b9GEleEcBLCTkVk9bKles/EK5yu1Gz3PbyCKzQewc5n/nyfgVChU9NJEdgMDAQVg4P9CYCbK7HRE484xEVRkBYa0IJmspVmryOy4vlFzf4i5ilok8fWgmV6po0g5BZQyoQyoXyEcxJDVGeMlONXQfmwTyPl/Nfpkhe0cEFppZo1QooPvZofcbeitaRksEUUB3UNhbO0QocHCCMAN0o+pPZPiBPhhyqFmgTQLnzpzW2h7LekWi6/6WizKkp5pwLOcwJMUJh8hEomAeTPfhfvdAEeO/eM4BtHbFkRuGkzmeFeJL7WjqwgVVuoMlVRSjxLraq50ZXxQL+kLXjjL1wzR7LUisS0BUIzpNqOdkCQuvOJ5w/p/BqriUP6EAr7PwgUr0x+w5hIlYVpKuy3AMnEo2Mwe/CThpMQXvHyly/zCtL4berZoFnZ7WHQ2QCVTZn8w6dOFz8bMSM16qRMSr9EBBX7P67OymxJm35UGAMIgYSiYFUBDWilWkhWPD1GLBdmwtCFPkqA47HkyeAj/5ASjAD5EA5viE860qN8CPML/CYFNPwew/aiS91RVpwQgR4Aba/48fCt+14oXUcuEK72oP7UD3rFfHSp2oT6wwsAIY2feMSBb5QBfiCgugx6TZIVUvHK5gwr3rZR9ZUVClY5YLVyJw9Ougs/e0J7qQ91qdfxHIG/GpmBh9n8hn5R4Wq1gsgXLje0kUZpoMS5ZFDUxKRUW4ioVVB1oR0M0FdF/RUrhU1boPhoxwNv/cVXO2zbtFZYARWpTePtsDolnhapujkhUR83+abab1W1Y/6NaaqopD7hrEaCyRlzckxkn4gyURjkzfKe2TBuLyCcGYRX+KI/5kg4zqGXGiqsrExSXEPR4si7RMNRT0gmr7lw15eVAcIFoUt+CBz4giCi0wO4uT2TMAYQcVEUpHXTS8WPUGAm3O3W9QJ9LnFjhhxSQpIORxmK1CCAtilH235jhXKQjvSE+YUGnY8VzFfUF17z/Y7ftDHxFAJlFaWn2g133l4Hq5Dk/zFboDgOun2WIPgpI3w3bQIf4AeCKavGbvqDNgQTH7Mdcn+xwI+yUhSmNo16DNC/E0HZ0gbVv82dY3wBz9XYmqbCtznmKpNlRt70V9pG0y9pp0SEadsDb/25VFvQB0ln2oI3fZU+y4eCtAUX99GOxPMD9ff5+/Y+qcpmypiRt+JljYatrMXglm/GAPnAG8aGNWKSSPog1gPoRkGVI51vW8pMYVSr29pX9eLF++3LT6VKTTuZrRvWS6d/9LMHZgBLR8O8AuBOViCmUgTyID8EDjMrBBadHsDd9ZoPtDBiABE3lTwSpUFYQp9L3FBiDFTs75SB94FqtpaJcrCqoa4A/GU2mahsicKh5QTySJQmUTiDDprONoEP8IPfaKCdUNzUAWGYiF6mwilTpoCym/6E29DFnYl2cdfZ0He+3XFsfmdb0Afpi6YteB+olAp9NtkbYk1etJ+zTJl0w0vKb/JyvsmXcJNfJvqtoQ8tQ5c3+YAz4cm+y0xh5NRT2lSZT+IWSIVn1cjzjLLk25lqZp9rDd+6WqTbEUdbwwJkwIGAAwEHAg5kngMpKAx/hciu6+9obY0mHawE+c4j3tVthLXrvJ81bYAMOBBwIOBAwIHMc6DMFEZOvaYJS1tctEm84i2a+4dkxaHArUFtOwYKIw6LgqCAAwEHAg5klANlpjC4CK6YL+viFJdwr42g6ZM/l6wa9sSFq9bL368dag8MsAEHdmEOBFUPOFCWHCgzhZGd29BXubMb7G6NN+XVF8Vrw3tTgcghJ5xsTRcgAw4EHAg4EHCgbDhQZgojXDWeQUmEI7VcksepHHfV1q1aIX/9MNu64c2V5jWVLuL2XHe6wB9wIOBAwIGAA2XHgTJTGAmLXLRF8vbqa43Gr/qxR2EL3LZB5Mgrh9uCyh+3i+TIl7gGdpEqW6sZ8EBk1qxZMm3aNP22MmknQJp25r0TVCejVdhhCoOLwOq07W6tDL/ql13XGiQFyhx11Fnn2QNTwJoBwCDgZFYKJGKS0NEmTZokb7zxhjz66KP6DX3wMZErAaJ6zVwB9u9mb6+KVgVWqO+//77mu+H/jBkz0iombQkPANoyLWIeiSl33bp1JRQKCf3HI9oOQcO/UCgke+65p3Tr1k2/y7Mg5A/f/YDfcjHeQ6GQ5jf0TTra2IDBZfqNLGjevLnOu6K1dby67jCFwafyebv/LaZsMPJ/z4+TLCWk3IF8rLdXn56Sya+7zQBgEPQ55lh3lkn5KfvQoUO1cO3du7eccsopctlll+k39AcPzexXs0kVLo3I7dq106mbNWum3+k8EIrppE+U9vLLL5fa9RvKMccco/lu+N+pUyetvBOlL89wNy8+/uwLyc/P10V48skn9bsiPOjX8M+U5aCDDhLA+Mvjfeihh2pFxThKBJRXRBIW6433xkfjPP3001G36e/77LNPFJdpx8TPPpeFCxdqsnfccYd+V4bHDlEY7F/wU4zm61Ino758922nt5S7YLXImTfeUgqXjofZijP9zz//HPcWXmdct5vB36RZcxk9erQ7KPArDjBD79Chgxbmylsm/yeeeKKMGTMmSvuMM86Qiy66SDKh6KJE03QgzC6++GI9s7zvwYdLUTv6yCOkb9++kpeXJ9dff32psB3pef/Dj6LZjx8/XiZPnqwhiqykjrP/2U8rPvrHJZdcUq616H3YoXLCCSfoPAOFodiwaTXXRCuH5b946zrZres/LSEi7z06SqqpTW13IJvdLbt3kP17He4OStk/duxYnZZBSqfBM+7Nt3glDe077RedHdIRfv/9dykuLo4C/iOPLNtfoUu60OWY4JlnnhEUcllliWnx7bcjkw3aE96/9NJL8vjjj8uCBQtk0by50r37jjepbdm0UZ54InLBX7169UqxgwMgH330kaxevVo6duxYKmxHehYv3j6WD+7RbYcUBZ7QpgZoY1MQgzNv+GjC4r1r1WugFR/9o13JKjpe/EyGUca33npLy4euXbtmknSZ0iqzFcamlYskFK5mLTw3M3I3vjsQm+Lsz6ZZT0dtWC5y8ejH3UlS9jPTMwOX2QVLXojde++9vJIC7ORmecmslo7g7oD4Tz459igw5WClwwwcu7vTluosBLxBKAIGP6lkn8SdBj/0CIe+ic8bPzQA3OBwE5/8WSmBSwZIT1oAtzMt9Cj7xo0bo2j8xDP5mwD8lJmy8MZvwhK9Df+Jh8Lm7QTMmF4DE35RdvKlLZzpErmpB0A9nXEpO3gAN2G4f/tjHk4Nq1at0ita8CCIhxtw0yMc8FNWJx3cpKNe1A++4vcDpKUsS5cujUan/OBs5TN5wEvKGU3kcJCO9ABo8qBMxg8uEwDdROUhDvkCuP3mS/+lzIaf1MmWFroA8QnHDW9MXvgBZ3riggNIA5i8qA9+G0DTHc9Gy5Y2GVyZKYwtG1YohZETUxbMUbmtTrFemfzGYw9LjuVjPT7U6352P8nkUVrnMhtTwGmnnabLiuDx6uw6guXhXFI+8chDlhh2FIqGzTVssqeo/Q7s7tiK2VdxdhhSj7zzLr3RSBjlC4VCYvZJSMPeCfGOOOIIwQ89wqHv7JA//fxLlA48wDwCTeKTP/Z/BgK0EgGdlPxIT1oANzjCSP/8f8ZJ09ZtZMKECXg14CceZdEI9SBPykqZKQtv/AwwFZzwv379+tE4N998sxbEUYSHgwHIJjP8ouzkS1uEQiG9Ye6RLIqGr9QDcJuXvj84wCEAABAASURBVPl2apTPuElEPOjjBm655RbNG/D4/1q4KJqG/QxwBpIpK+0KTYC8aQ/ypX7wNRQKCWU3tL3etA80KKeJAx1wtKvB0XahUEjvMZAHvISn8Ja+auLxhk+kBwijjSnT/fffT3BGgLEAXcrqLA98cGYAbygHAM+cYTY3fbp///66zSgztHkzZtg7c6eBLnDvgw/Jgw8+qNsW3tDOCHPCgH8//2I06VXX36DjgYc/odD2cU59MLtGI5c4UBTUl7JQJuJRTqfMKIma9qvMFMbauV+LhKvGFLCocIU0O+yiGDwd+L27R0l2vdjLBvlQb/AD223TMYlTQNx33306FZt3LA9RGhqhHs4NMOWN+0+5UTJEYmbLMhd3IqADsSFLPGzWQ4YMEVYn+FEWdBg6FX6gBne541DAYCQu9nnl1f/snbBHgGCGFisaHaAeV99wk3rG/p9//vnaPEI5oGdi0OnorMbv9d5jz72iioC9A4C4lOGEk07GKU2aNBE2D6mjRqgHPKd81apFVqAIHPJUQXrP4fXXX9dv/AwwP2XBhEM+pGHjGKU0fPhwT8WBAGZgEZc08BI+4AYoD+XC7Qfc5qXc3NyYZPQPU0YC4QG8AI/fC/yU1UuxsqqdN2+e0CeM2ZV8rh82gldcoH0oL+U0ESkvONoVHJMeeIUbgIfwEje87dSpk+cRXCYrxMs0vPvuu0KZH3jgAaEvDRs2TGdBv0SZaI96ONsoJyd2cquilPpnj/Lll1/WOExi8BR+gKDvuxUSeGDKlCkyePBgnFaoWnW7nKxdu7aOw3iBd/QNeKqR6oHZ1dnWyAoUhQrS//AeoJzGgiKigzLyKDOFsXHxd8L99O5ShrPqiO163Vcfe0RsTbZuwXq57Pmnxa8gdudn8yOIv/rqKx30r3/9S79RGkZoInw10seDJbqJtt9++xln3DdKxnQgOhz22VGjRgk29+nTp0fTMtuIehyOhx9+WMfFPk9HNUHsEWzcsF6gxZ6JwXt1HAb02pXL5ZFHHtH0Jk6caJJoRRL1WBwICqMo2R+49NJLBTDlZ3DSmRFYM2fOFGPygxSbppQPIc+szQgcBiB1Ig1vBiXx77zzTl4J4bup32rlZCIyM0ZxMPsjH4PnzQyMN0D5yQ8+wD8jWE25iJMJwFT5zRefRUkNGjRI29DBR5EWx0knnRTFusuKYCEQxcrbDfAdXtMnZv/+WzTY2W+iSJeD9qHtTF8l+IN33hJwtBE8NcIMAc0eAjyEl+RJfMDEwe2E+fPnC/2PdPfecZszKC0344j8r7zySqGcI0eO1AoTosmMbeIboL8zXvDDO/aa4Cl9mX4Lnj7PbB+3E5A1KC/qCbRo1lTWF/J7oc5Ypd3kRRr6BjydOnVqNAL5GI+RX/iJA+8B6g8u01AmCmPjij/F9stRRYWrpOnhN8TUAQH69k0jJad5bqkwjtHu0aenZPK7CzJwbmw7VxZnn302wRpsDa8DMvBwmhtuv/32UhQZpMwqQDJL4O2Gc/tvPzBw8rHHRIOZSaH4DMJroJpwOr5TEffq1St6oujNN9800axv0hJAWes2bKhNHLSjc6b2008/ESUuYBYwEaAFDQBhdOCBB+qgzz//XL8TPag7woxZpRGkpKGsLNmhi58JA8oMNzxjfwM3AI0bbtjeR5ndg88UrF+3Pkpq2zZ+MzLqtToop1HMCBB3WZ39x7YSM8IM4tTNTIrwpwscDTU0WDEbN28UCDNd3Ag42hO3E1544YXoRNDZD51xUnGbvSp4R/uxUlyyZEkqpKJpXnxxu9mIiVE0QDlG3rS9vzgnXSpI/9MXUV7aox60g3ol/L/ogoHROKZOIExd4CkrDnC0qzMO/AdHWCahTBTG8umfCj8H6C4olw02PeAUN1pYXdgKwm9ejHwlvuCKIeYDYTa2acg7775HMF0A7733XjS135lIs4YNomm+/vrrqDue488//4wG799p36jbOJwrFSPkTBjvqjnVecVAo0aNSuGcdv1SASWeNm3alLi2vzA34DNCCrcNWM2Ap8MijLHjApjSwAPO0zX4bWDoEMbSGhoANFkhgE9UFuI4gVklq7bx47efsyf8rAH/x0t+mztPv3k4eY0fMDzAvXz5cl7JQEbjOuveuXPnGNrOsq5cuTIm3N0HECQxkVJEzJ07N5pyv33aR93G0b79dtxqCx9tfd+kTeeNggiFQnovALMjK0WvyZfffFglEJdJDW8nOMfjDz/84AzS7jPPPFO/M/1w8vTggw+OId+4ceMYXLoIm5xOl6as/OkdCWXVKkWHn7NscuiNMZvdzPZetawu8pUp6oaJn0RnIKWIpeFhxmEGIcs+hJIBZqKGNIIQDW78Xm/njI+ZFPXxipsK3tkZU0mfbBrDm7y8PF9JMakxS7eBU5j5IcZs2EYHnJ/07jhHH320NnkYPG2K22m7xu8G54kud1h5+51ltZXLiXPGLe9yrk9gYsmtVdp6QPnKom+jLFAQ0KffYKbBjOcc24SlCk5+22jUrBn7E6HZ2V4XHdko+Mcl4rl/Sv5jZlxhFK5bIevnvy7u/YuirWuk2d8viSnZ2JuvFcd+rg5n3+LU24Zn9JsLTVg9sG+ql/6nQ7HMd4JZRhPBz8kJ4iHoeAOn9k88m2jZsiVRNXw3PdZs8+qrr+owHn6Xr8RNFpwzRNKymjEzfoQtOC9wzlSxEdsAE5dXeoN3KhX2FWx0wJn4Xm/KbgvD1IFSM2FMAvbaffvPB9tmhN98842JLraZswl0CjzMHwbP+6+//uKVNjhXsM5yGcJOnDOuCS/Lt7PtbOZH54qddijLshjajz32mHayEqDfYKZhUuc8GqwjJPkw+2lMCt1J/1q4KIpy9rUosowc7IUY0l9++aVxRt9s/kc9GXJkXGEsmfpujDmqSO1dtDx6tLiF34yvvpRvnh9X6mTUJrWy6HZ2PxlwY+JTHPAgGUBYGFMTnZ0OhW3RCQ+Muj9K0pykiiI8HHfcdms0hKUrxwmZ6SBEWHGwqsHGa06FOPdNzjrrrFInedhcM0IbRRYlXAYO9jgooyF90eWDjFOc+zlRpMPBhi1e6ktdcRuAz86THOCdMy94Ao54B3Tf/iHYueeeK+AIMzBp0iS9P2L8Xm8UL+YwZ3xowU/KSDranD6I8DICgNUlaQgHaCtwuBn8CBvcNoCWwTODNbxEeXECzYQ53+z3GP+nn35qnJ5v8qccRKBcXmWlPsQlXnmBc0LArN7Un/zpE0a4MjEDVx6wYcMGnc3s2bP1mwf9Dd7hThX4VsukdZ60oo+dd955Jkic+4tRZBk56H+mb2Byg+cmK+SNsz0MPt13xhXGsmn/KWWO4ruLcHY9aXn4dqaaQt91+tFSq6HxifC9RcvDusrNz72yHZlBl3OT7sILL7RSphGYnRCIoPHDdNI4TyVg6mIAIcCatm6jz6dz0mTt2rWQ1YrT2NcxAREnFArp6yIQ4kSiI6DIcJclUMZQKJI3nY68ED6JVhicPHKeJkJJcka8Q4cO+i6t559/HlJRcNpYTX055w/v2KQmIoqSvYuePXsKRxRDoZCwr+HcKCaeF9BWxGcPJBQK6XIYfpLm2Wef5aXh2ae239VEmlAowgNs3jqCerz60vaNTuW1/juFoeEl+TvpOBNSX8M3TGShUEiaN2/ujBLjdpbDq6yv/eelmHQ2xLp162zolHHOTV5T/1AoJPR/iLISZWKGO5NgFIObZr9+/TSKvkSfpB/R3xhPOiDFB/tijAuSM+kMhSL9hf6KnADPpIHJCG4nFBbyg9JOTHpuZ91RDIYaPA+FIuVC3qRbZ0PX+c6owlj75wzZuPRDcZqjtm2aLe3Pix14T98+QlhNVKkWsW1yIopvMO4cP8lZvoy6aWhD0OsYIuHOGQMnOcAlAgYGRzKdAsSZBiFhPg4Ej0DGvsqsF78ToMFxPSeuLNwIaqcJjjwQsBwZxG2ggCuCjcfx5pimSY+SRAAyUPPy8mJWKJws8Tq1wWBEgZIO8gxAMzsljXNWTrgN9mrTWt/DZAtjAoBCxzxhwpmNc6QT+gZn3uAII47Beb0RhsR3hrMydH7M6QzD7V59gYsHlAM7vDsf0sB/ymoTVIRv3ryZV5lBr169hKPUNuE0bNgwge9emXNNildYqngmWYZP9En60ZgxY8S28bx+/fYTa878TH/fsqX00VfGBW3rjIubsY/ipI/jL0+gT5O3O09kS58+fdzotP3htCk4CCz55r9SJbtVFMNGd/3OgySvbZcoDsecGT+Ic6MbZRHKEnn8x7l69k2csgAanHPQAI3slQcCjDgAAsErnhvP7JH4pGOAG0CRcF8NdJ1paGyOgTLgTVzSQsMZDzdnvgkDyAccgDABB7g7LHTAA8S1AWe2Tf6UkzPf7niUHRrwzxlGOUhPOlN+aHFCCYXojIub/SPCicub+oMHiE868IQD5Eka8iFOPIAPlI80pDVA2TjLbmtvhCz0ieOMD44wZ360HbQBZ7mJQ3xTbmghtIhDXAChSjwDHJ0Gb/KEv4RRRvAA+YEzQP3IB/omHW74n0xZnf3I0E70pl9RJsCdF2mpDxMcwwPKR1z6H+FOAEcYYKPljBvPTX7QANzx4JMpCzyi/ABxAROfdsEP0P8MnvYAZ1N2tC1h1BEgH+JBy6Q3b+IBtjHlbGvKZtLQnqQB3P0eHEB/NvF5kzd4ygPgpv99/PHHBIuZiGlPmo+MKQw2u5dNfViZo2pEi1RctEl2P/WOqN84hh1zSNQUhbLgKvOnfl2e8RNRJr8d8WaAG3A3vLs8DBwT1x1WHn6Tf6JyepWFdKb80PKKB55w4vLG7wbwhAPuML9+0hqgbInSESeZ+DZ6ptzQsoXbcCZPW5gXDvomHW6veDsCb3hA+XZE/s48TVnKikfUESAfZ77l7WYPxeRJeQD87HWxUsdt9htxpwsZUxh/TXpGbXbXiZZna8Ev0q7/czErhoeuGhQ1RbFnUatpK72y2NGMjxa88jqCkgccCDiwi3GAD1/ZN2TDmwMbAN+UsddlWHH9tdcYZ9rvjCmMxZ/fHl1dcCqqUY+bY64A+XjcyzJh1MP6i272L5p36yqPfDtzp1pZpN0iAYGAAwEHAg4kwQH2Ddnw5qAF4DwRhrksk6usjCiMeROeVBvdkYvkOBWVnbeX7NnvllJV5mjb6NP7S+3mucJ3Ft0GniujJ02NWYGUShR4Ms6BOnXq6F8B5NuRFi1aZJx+QDDgQMABCwfKCMWxdA6vMJ7Z7Ac4NMMhEvYy2CvJZNZpKwxsaAs+ulY4OkvBOBXV+fLXcJaCm4/tJbl1RfiC++Tbhst1Tz1TKjzwlA8H6EBswrH5ycZY+eQa5BJwIOBAWXCA1QMHJBjPbPYDHCxwbuJnMt+0FcbCTx6Lri7Yt9jrnA/F/dOrw/95sqycOV82rha5ZeInZfJRXiaZEtAKOBBwIOBAwIFYDqSlMDgZxd4FqwuURav0IhKtAAABAklEQVRjn47Zt3j0uqvks1felDZ9esqLK5eXyXUfsdUKMLs2B4LaBxwIOFAWHEhLYcx7/yF9MmrbpsXCJrf7a+4PXnhGxt09Si5/5AEZNeHLYHO7LFowoBlwIOBAwIFy4kDKCoPVxdIptwrfWtRue0LMJvd3kz6VZ4YOkJfnzZVTL7uynKoTZBNwIOBAwIGAA2XFgZQVBquLUDhPajTrKZ0ufjamfKuXLZX/LCsW8yFJTIQAEXAg4EDAgYADlYoD4VRLy+oip2EP6TIo9kQUNPv0O4NXAAEHAg4EHAg4sJNwICWFwSWDddqdI12v+WAnYUNQjYADOykHgmoFHMggB/4/AAAA///KB11IAAAABklEQVQDAC56+HgtUsxeAAAAAElFTkSuQmCC"
                                    alt="Fashion Dot Young Laser Logo" class="payslip-logo">
                            </div>
                            <div class="payslip-title-block">
                                <h2 class="document-title">PAYSLIP</h2>
                                <p class="payslip-period">For the month of <span id="slipPeriod"></span></p>
                            </div>
                        </div>

                        <div class="employee-details-grid">
                            <div class="detail-item">
                                <label>Employee Name</label>
                                <span id="slipEmpName"></span>
                            </div>
                            <div class="detail-item">
                                <label>Designation</label>
                                <span id="slipDesignation"></span>
                            </div>
                            <div class="detail-item">
                                <label>Branch</label>
                                <span id="slipBranch">Head Office</span>
                            </div>
                            <div class="detail-item">
                                <label>Pay Period</label>
                                <span id="slipPeriod2"></span>
                            </div>
                            <div class="detail-item">
                                <label>Payment Mode</label>
                                <span id="slipPaymentMode">Bank Transfer</span>
                            </div>
                            <div class="detail-item">
                                <label>Department</label>
                                <span id="slipDept">Management</span>
                            </div>
                        </div>

                        <div class="payslip-table-container">
                            <table class="payslip-data-table">
                                <thead>
                                    <tr>
                                        <th>EARNINGS</th>
                                        <th class="text-right">AMOUNT</th>
                                        <th>DEDUCTIONS</th>
                                        <th class="text-right">AMOUNT</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <tr>
                                        <td>Base Salary</td>
                                        <td class="text-right">&#8377;<span id="slipBase"></span></td>
                                        <td>LOP / Absent</td>
                                        <td class="text-right">&#8377;<span id="slipLop"></span></td>
                                    </tr>
                                    <tr>
                                        <td>Overtime Pay</td>
                                        <td class="text-right">&#8377;<span id="slipOt"></span></td>
                                        <td>ESI</td>
                                        <td class="text-right"><span id="slipEsi"></span></td>
                                    </tr>
                                    <tr>
                                        <td>Sunday Worked</td>
                                        <td class="text-right">&#8377;<span id="slipSun"></span></td>
                                        <td>PF</td>
                                        <td class="text-right"><span id="slipPf"></span></td>
                                    </tr>
                                    <tr>
                                        <td>Bonus / Extra</td>
                                        <td class="text-right">&#8377;<span id="slipBonus"></span></td>
                                        <td>Advances / Other</td>
                                        <td class="text-right">&#8377;<span id="slipAdvance"></span></td>
                                    </tr>
                                </tbody>
                                <tfoot>
                                    <tr>
                                        <th>Total Earnings</th>
                                        <th class="text-right">&#8377;<span id="slipGross"></span></th>
                                        <th>Total Deductions</th>
                                        <th class="text-right">&#8377;<span id="slipTotalDed"></span></th>
                                    </tr>
                                    <tr class="net-pay-row">
                                        <th colspan="2" class="text-right">NET PAYABLE</th>
                                        <th colspan="2" class="text-right net-amt-val"><span id="slipNet"></span>
                                        </th>
                                    </tr>
                                </tfoot>
                            </table>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" onclick="printPayslip()"><i class="fas fa-print"></i>
                        Print</button>
                    <button type="button" class="btn-primary" onclick="downloadPDF()"><i class="fas fa-download"></i>
                        Download PDF</button>
                </div>
            </div>
        </div>

        <!-- Success Modal -->
        <div id="successModal" class="modal-overlay" style="display:none;">
            <div class="modal-content" style="max-width: 400px; text-align: center; padding: 40px 24px;">
                <div style="margin-bottom: 24px;">
                    <div
                        style="width: 80px; height: 80px; background: #f0fdf4; color: #10b981; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 2.5rem; margin: 0 auto; border: 4px solid #dcfce7; animation: scaleIn 0.5s cubic-bezier(0.16, 1, 0.3, 1);">
                        <i class="fas fa-check"></i>
                    </div>
                </div>
                <h2 style="margin: 0 0 12px; color: #1e293b; font-size: 1.5rem;">Payroll Generated!</h2>
                <p style="margin: 0 0 32px; color: #64748b; line-height: 1.5;">Monthly payroll ledger has been finalized
                    and processed successfully.</p>
                <button type="button" class="btn-primary" onclick="closeSuccessModal()"
                    style="width: 100%; justify-content: center; padding: 12px; font-size: 1rem;">Continue</button>
            </div>
        </div>

        <!-- Locked Warning Modal -->
        <div id="lockedModal" class="modal-overlay" style="display:none;">
            <div class="modal-content" style="max-width: 400px; text-align: center; padding: 40px 24px;">
                <div style="margin-bottom: 24px;">
                    <div
                        style="width: 80px; height: 80px; background: #fff7ed; color: #f59e0b; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 2.5rem; margin: 0 auto; border: 4px solid #ffedd5;">
                        <i class="fas fa-lock"></i>
                    </div>
                </div>
                <h2 style="margin: 0 0 12px; color: #1e293b; font-size: 1.5rem;">Payroll Finalized</h2>
                <p style="margin: 0 0 32px; color: #64748b; line-height: 1.5;">Once the payroll for this month has been
                    generated, manual edits are no longer permitted.</p>
                <button type="button" class="btn-secondary" onclick="closeLockedModal()"
                    style="width: 100%; justify-content: center; padding: 12px; font-size: 1rem; border:1px solid #e2e8f0; cursor:pointer; background:white; border-radius:8px; font-weight:600; color:#475569;">I
                    Understand</button>
            </div>
        </div>

        <script type="text/javascript">
            document.addEventListener('DOMContentLoaded', function () {
                var monthInput = document.getElementById('<%= txtMonthPeriod.ClientID %>');
                if (monthInput && !monthInput.value) {
                    var now = new Date();
                    var month = (now.getMonth() + 1).toString().padStart(2, '0');
                    var year = now.getFullYear();
                    monthInput.value = year + '-' + month;
                }
                initOtherDeductionTooltip();
            });

            function initOtherDeductionTooltip() {
                var tooltip = document.getElementById('otherDeductionTooltip');
                if (!tooltip) return;

                function setTooltipContent(details) {
                    tooltip.innerHTML = '';

                    var title = document.createElement('div');
                    title.className = 'tooltip-title';
                    title.textContent = 'Other Deduction';
                    tooltip.appendChild(title);

                    var lines = (details || 'No approved late / permission / half-day deduction')
                        .split('||')
                        .filter(function (line) { return line && line.trim().length > 0; });

                    lines.forEach(function (line) {
                        var item = document.createElement('div');
                        item.className = 'tooltip-line';
                        item.textContent = line.trim();
                        tooltip.appendChild(item);
                    });
                }

                function placeTooltip(trigger) {
                    var rect = trigger.getBoundingClientRect();
                    tooltip.style.display = 'block';

                    var gap = 8;
                    var tooltipRect = tooltip.getBoundingClientRect();
                    var left = rect.left + (rect.width / 2) - (tooltipRect.width / 2);
                    left = Math.max(10, Math.min(left, window.innerWidth - tooltipRect.width - 10));

                    var top = rect.top - tooltipRect.height - gap;
                    if (top < 10) {
                        top = rect.bottom + gap;
                    }

                    tooltip.style.left = left + 'px';
                    tooltip.style.top = top + 'px';
                }

                function showTooltip(trigger) {
                    setTooltipContent(trigger.getAttribute('data-other-deduction'));
                    placeTooltip(trigger);
                }

                function hideTooltip() {
                    tooltip.style.display = 'none';
                }

                document.querySelectorAll('.other-deduction-trigger').forEach(function (trigger) {
                    if (trigger.getAttribute('data-tooltip-bound') === 'true') return;
                    trigger.setAttribute('data-tooltip-bound', 'true');
                    trigger.addEventListener('mouseenter', function () { showTooltip(trigger); });
                    trigger.addEventListener('focus', function () { showTooltip(trigger); });
                    trigger.addEventListener('click', function (e) {
                        e.stopPropagation();
                        showTooltip(trigger);
                    });
                    trigger.addEventListener('mouseleave', hideTooltip);
                    trigger.addEventListener('blur', hideTooltip);
                });

                document.addEventListener('click', hideTooltip);
                window.addEventListener('scroll', hideTooltip, true);
                window.addEventListener('resize', hideTooltip);
            }

            function parseAmount(val) {
                if (!val || val === "Not Eligible") return 0;
                var cleaned = val.toString().replace(/,/g, '').replace('\u20B9', '').replace('₹', '');
                var num = parseFloat(cleaned);
                return isNaN(num) ? 0 : num;
            }

            function showPayslip(btn, name, role, period, base, ot, sun, gross, lop, esi, pf, advance, other, net, branch, dept, bonus, encashment) {
                try {
                    console.log('Opening payslip for:', name, period);
                    document.getElementById('slipEmpName').innerText = name;
                    document.getElementById('slipDesignation').innerText = role;
                    document.getElementById('slipPeriod').innerText = period;
                    document.getElementById('slipPeriod2').innerText = period;
                    document.getElementById('slipBase').innerText = base;
                    document.getElementById('slipOt').innerText = ot;
                    document.getElementById('slipSun').innerText = sun;
                    
                    var totalBonus = parseAmount(bonus) + parseAmount(encashment);
                    document.getElementById('slipBonus').innerText = totalBonus.toLocaleString('en-IN', { minimumFractionDigits: 2 });
                    
                    document.getElementById('slipGross').innerText = gross;
                    document.getElementById('slipBranch').innerText = branch || "Head Office";
                    document.getElementById('slipDept').innerText = dept || "General";

                    document.getElementById('slipLop').innerText = lop;

                    // Handle ESI / PF display
                    document.getElementById('slipEsi').innerHTML = esi === "Not Eligible" ? '<span style="color:#94a3b8;font-size:0.8rem;font-weight:500;">Not Eligible</span>' : ("&#8377;" + esi);
                    document.getElementById('slipPf').innerHTML = pf === "Not Eligible" ? '<span style="color:#94a3b8;font-size:0.8rem;font-weight:500;">Not Eligible</span>' : ("&#8377;" + pf);

                    var advAmt = parseAmount(advance);
                    var othAmt = parseAmount(other);
                    document.getElementById('slipAdvance').innerText = (advAmt + othAmt).toLocaleString('en-IN', { minimumFractionDigits: 2 });

                    var totalDed = (parseAmount(lop) + parseAmount(esi) + parseAmount(pf) + advAmt + othAmt);
                    document.getElementById('slipTotalDed').innerText = totalDed.toLocaleString('en-IN', { minimumFractionDigits: 2 });
                    document.getElementById('slipNet').innerText = "\u20B9" + net;

                    var modal = document.getElementById('payslipModal');
                    if (modal) {
                        modal.style.setProperty('display', 'flex', 'important');
                        modal.style.zIndex = '2000000';
                        document.body.style.overflow = 'hidden';
                        setTimeout(function () { modal.classList.add('show'); }, 10);
                    }
                } catch (err) {
                    console.error('Error opening payslip:', err);
                }
            }

            function downloadPDF() {
                const element = document.getElementById('payslipPaper');
                const empName = document.getElementById('slipEmpName').innerText;
                const period = document.getElementById('slipPeriod').innerText;

                const opt = {
                    margin: 10,
                    filename: 'Payslip_' + empName.replace(/\s+/g, '_') + '_' + period.replace(/\s+/g, '_') + '.pdf',
                    image: { type: 'jpeg', quality: 0.98 },
                    html2canvas: { scale: 2, useCORS: true },
                    jsPDF: { unit: 'mm', format: 'a4', orientation: 'portrait' }
                };

                html2pdf().set(opt).from(element).save();
            }

            function printPayslip() {
                window.print();
            }

            var currentPayrollEdit = {
                baseSalary: 0,
                eligibleDays: 0,
                isESI: false,
                isPF: false,
                esiRate: 0,
                pfRate: 0,
                totalSundays: 0,
                clEncashment: 0
            };

            function openEditModal(empId, name, bonus, other, advance, otHours, workedDays, eligibleDays, sundaysWorked, totalSundays, clDays, grossPay, otPay, sundayPay, esi, pf, lop, netAmt, baseSalary, isESI, isPF, esiRate, pfRate, dailyRate, hourlyRate, systemAbsentDays, clEncashment) {
                try {
                    console.log('Opening edit modal for:', name, empId);

                    // Store rates for live calculation
                    currentPayrollEdit = {
                        baseSalary: parseFloat(baseSalary || 0),
                        eligibleDays: parseInt(eligibleDays || 26),
                        isESI: isESI === true || isESI === "true",
                        isPF: isPF === true || isPF === "true",
                        esiRate: parseFloat(esiRate || 0),
                        pfRate: parseFloat(pfRate || 0),
                        totalSundays: parseInt(totalSundays || 4),
                        dailyRate: parseFloat(dailyRate || 0),
                        hourlyRate: parseFloat(hourlyRate || 0),
                        systemAbsentDays: parseInt(systemAbsentDays || 0),
                        originalWorkedDays: parseFloat(workedDays || 0),
                        originalCLDays: parseFloat(clDays || 0),
                        clEncashment: parseFloat(clEncashment || 0)
                    };

                    document.getElementById('<%= hfEditEmpId.ClientID %>').value = empId;
                    document.getElementById('editModalSub').innerText = 'Employee: ' + name + ' (' + empId + ')';

                    // Populate Inputs First
                    document.getElementById('<%= txtEditWorkedDays.ClientID %>').value = workedDays;
                    document.getElementById('<%= txtEditWorkSundays.ClientID %>').value = sundaysWorked;
                    document.getElementById('<%= txtEditCL.ClientID %>').value = clDays;
                    document.getElementById('<%= txtEditOtHours.ClientID %>').value = (otHours <= 0 || otHours == "0.00") ? "" : otHours;

                    document.getElementById('<%= txtEditBonus.ClientID %>').value = (bonus == 0 || bonus == "0.00") ? "" : bonus;
                    document.getElementById('<%= txtEditOtherDed.ClientID %>').value = (other == 0 || other == "0.00") ? "" : other;
                    document.getElementById('<%= txtEditAdvance.ClientID %>').value = (advance == 0 || advance == "0.00") ? "" : advance;

                    // Trigger Live Calculation to refresh UI labels
                    calculateLivePayroll();

                    var modal = document.getElementById('<%= pnlEditModal.ClientID %>');
                    modal.style.display = 'flex';
                    setTimeout(function () { modal.classList.add('show'); }, 10);
                } catch (err) {
                    console.error('Error opening edit modal:', err);
                }
            }

            function calculateLivePayroll() {
                try {
                    var workedDays = parseFloat(document.getElementById('<%= txtEditWorkedDays.ClientID %>').value) || 0;
                    var workedSundays = parseFloat(document.getElementById('<%= txtEditWorkSundays.ClientID %>').value) || 0;
                    var clDays = parseFloat(document.getElementById('<%= txtEditCL.ClientID %>').value) || 0;
                    var otHours = parseFloat(document.getElementById('<%= txtEditOtHours.ClientID %>').value) || 0;
                    var bonus = parseFloat(document.getElementById('<%= txtEditBonus.ClientID %>').value) || 0;
                    var otherDed = parseFloat(document.getElementById('<%= txtEditOtherDed.ClientID %>').value) || 0;
                    var advance = parseFloat(document.getElementById('<%= txtEditAdvance.ClientID %>').value) || 0;

                    var baseSal = currentPayrollEdit.baseSalary;
                    var eligible = currentPayrollEdit.eligibleDays;
                    var dailyRate = currentPayrollEdit.dailyRate > 0 ? currentPayrollEdit.dailyRate : (eligible > 0 ? baseSal / eligible : 0);
                    var hourlyRate = currentPayrollEdit.hourlyRate > 0 ? currentPayrollEdit.hourlyRate : dailyRate / 8;
                    var otRate = hourlyRate;

                    // Main Components
                    var sundayPay = workedSundays * dailyRate;
                    var otPay = otHours * otRate;

                    // Calculate absent days based on system baseline, adjusting for any modified inputs
                    var diffWorked = workedDays - currentPayrollEdit.originalWorkedDays;
                    var diffCL = clDays - currentPayrollEdit.originalCLDays;
                    var absentDays = currentPayrollEdit.systemAbsentDays - diffWorked - diffCL;
                    
                    if (absentDays < 0) absentDays = 0;
                    var lopVal = absentDays * dailyRate;

                    var grossBase = baseSal + sundayPay + otPay - lopVal + currentPayrollEdit.clEncashment;

                    // Statutory
                    var esiVal = currentPayrollEdit.isESI ? (grossBase * (currentPayrollEdit.esiRate / 100)) : 0;
                    var pfVal = currentPayrollEdit.isPF ? (grossBase * (currentPayrollEdit.pfRate / 100)) : 0;

                    var totalDeductions = lopVal + esiVal + pfVal + advance + otherDed;
                    var totalGross = grossBase + bonus;
                    var netPayable = totalGross - esiVal - pfVal - advance - otherDed;

                    if (netPayable < 0) netPayable = 0;

                    // Update UI Summary Banner
                    document.getElementById('summNetAmt').innerText = "\u20B9" + netPayable.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
                    document.getElementById('summGross').innerText = "\u20B9" + totalGross.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
                    document.getElementById('summStatutory').innerText = "\u20B9" + (esiVal + pfVal + advance + otherDed).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });

                    // Update Helper Displays
                    document.getElementById('summEligibleDisplay').innerText = "System Eligible: " + eligible;
                    document.getElementById('summTotalSundaysDisplay').innerText = "System Sundays: " + currentPayrollEdit.totalSundays;
                    document.getElementById('summLop').innerText = "\u20B9" + lopVal.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
                    document.getElementById('summOtPay').innerText = "\u20B9" + otPay.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
                    document.getElementById('summSundayPay').innerText = "\u20B9" + sundayPay.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
                    document.getElementById('summCLDisplay').innerText = clDays;

                } catch (err) {
                    console.error('Error calculating live payroll:', err);
                }
            }

            function closeEditModal() {
                var modal = document.getElementById('<%= pnlEditModal.ClientID %>');
                modal.classList.remove('show');
                setTimeout(function () { modal.style.display = 'none'; }, 300);
            }

            function closeModal() {
                document.getElementById('payslipModal').style.display = 'none';
                document.body.style.overflow = 'auto';
            }

            function showSuccessModal() {
                var modal = document.getElementById('successModal');
                modal.style.display = 'flex';
                setTimeout(function () { modal.classList.add('show'); }, 10);
            }

            function closeSuccessModal() {
                var modal = document.getElementById('successModal');
                modal.classList.remove('show');
                setTimeout(function () { modal.style.display = 'none'; }, 300);
            }

            function showLockedMessage() {
                var modal = document.getElementById('lockedModal');
                modal.style.display = 'flex';
                setTimeout(function () { modal.classList.add('show'); }, 10);
            }

            function closeLockedModal() {
                var modal = document.getElementById('lockedModal');
                modal.classList.remove('show');
                setTimeout(function () { modal.style.display = 'none'; }, 300);
            }

            function filterTable() {
                var globalInput = document.getElementById('<%= txtSearch.ClientID %>');
                var globalFilter = globalInput ? globalInput.value.toLowerCase() : "";
                
                var table = document.querySelector(".ledger-table");
                if (!table) return;
                var trs = table.getElementsByTagName("tr");

                for (var i = 0; i < trs.length; i++) {
                    var tr = trs[i];
                    if (tr.parentElement.tagName === 'THEAD' || tr.querySelector('th')) continue;

                    var nameCell = tr.cells[0];
                    if (nameCell) {
                        var text = nameCell.textContent || nameCell.innerText;
                        var matchesGlobal = globalFilter === "" || text.toLowerCase().indexOf(globalFilter) > -1;
                        
                        if (matchesGlobal) {
                            tr.style.display = "";
                        } else {
                            tr.style.display = "none";
                        }
                    }
                }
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

                // Adjust Deductions colspan if colIndex is between 9 and 13
                if (colIndex >= 9 && colIndex <= 13) {
                    const dedTh = document.getElementById('th_deductions');
                    if (dedTh) {
                        let visibleCount = 0;
                        for (let i = 9; i <= 13; i++) {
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

            // Close modal on click outside
            window.onclick = function (event) {
                var modal = document.getElementById('payslipModal');
                if (event.target == modal) {
                    closeModal();
                }
            }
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
