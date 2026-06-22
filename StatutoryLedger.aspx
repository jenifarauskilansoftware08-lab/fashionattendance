<%@ Page Title="Statutory Ledger" Language="vb" AutoEventWireup="false" MasterPageFile="~/Site.Master"
    CodeBehind="StatutoryLedger.aspx.vb" Inherits="AttendanceHRSoftware.StatutoryLedger" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/StatutoryLedger.css?v=1.0">
        <link href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
    </asp:Content>

    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
        <div class="container">
            <!-- Header -->
            <div class="page-header-section">
                <div class="header-content">
                    <asp:Label ID="lblPageTitle" runat="server" Text="Statutory Ledger" CssClass="header-title">
                    </asp:Label>
                    <asp:Label ID="lblPageDescription" runat="server" Text="Monthly ESI & PF contribution report."
                        CssClass="header-description"></asp:Label>
                </div>
                <div class="filter-group">
                    <!-- Month Filter -->
                    <div class="filter-item">
                        <asp:Label ID="lblMonthFilter" runat="server" Text="MONTH:" CssClass="filter-label"></asp:Label>
                        <asp:DropDownList ID="ddlMonth" runat="server" AutoPostBack="true"
                            OnSelectedIndexChanged="ddlMonth_SelectedIndexChanged" CssClass="month-dropdown-control">
                        </asp:DropDownList>
                    </div>

                    <!-- From Date -->
                    <div class="filter-item">
                        <asp:Label ID="lblFromDate" runat="server" Text="FROM DATE:" CssClass="filter-label">
                        </asp:Label>
                        <div class="date-input-container">
                            <asp:TextBox ID="txtFromDate" runat="server" CssClass="date-input" ReadOnly="true">
                            </asp:TextBox>
                            <i class="far fa-calendar-alt"></i>
                        </div>
                    </div>

                    <!-- To Date -->
                    <div class="filter-item">
                        <asp:Label ID="lblToDate" runat="server" Text="TO DATE:" CssClass="filter-label"></asp:Label>
                        <div class="date-input-container">
                            <asp:TextBox ID="txtToDate" runat="server" CssClass="date-input" ReadOnly="true">
                            </asp:TextBox>
                            <i class="far fa-calendar-alt"></i>
                        </div>
                    </div>
                </div>
            </div>

            <!-- ESI Section -->
            <asp:Label ID="lblEsiTitle" runat="server" Text="ESI Contribution Report" CssClass="section-title">
            </asp:Label>
            <div class="ledger-card">
                <div class="table-container">
                    <table id="EsiTable">
                        <thead>
                            <tr>
                                <th id="th_esi_0" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>Employee</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEsiEmp')"></i>
                                        <div id="filterEsiEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Employee..." onkeyup="filterTable(this, 'EsiTable', 0)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_esi_1" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>ESI Number</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEsiNum')"></i>
                                        <div id="filterEsiNum" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search ESI Number..." onkeyup="filterTable(this, 'EsiTable', 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_esi_2" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>Employee Share</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEsiShareEmp')"></i>
                                        <div id="filterEsiShareEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Share..." onkeyup="filterTable(this, 'EsiTable', 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_esi_3" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>Employer Share</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEsiShareEmpr')"></i>
                                        <div id="filterEsiShareEmpr" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Share..." onkeyup="filterTable(this, 'EsiTable', 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_esi_4" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>Total</span>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event, 'customizeEsi')"></i>
                                        <div id="customizeEsi" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                            <div class="customize-header">
                                                <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                            </div>
                                            <div class="customize-body" style="text-align: left;">
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility('EsiTable', 'th_esi_', 0, this.checked)" />
                                                    <span>Employee</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility('EsiTable', 'th_esi_', 1, this.checked)" />
                                                    <span>ESI Number</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility('EsiTable', 'th_esi_', 2, this.checked)" />
                                                    <span>Employee Share</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility('EsiTable', 'th_esi_', 3, this.checked)" />
                                                    <span>Employer Share</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility('EsiTable', 'th_esi_', 4, this.checked)" />
                                                    <span>Total</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptEsi" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td>
                                            <%# Eval("EmployeeName") %>
                                        </td>
                                        <td>
                                            <%# Eval("ReferenceNumber") %>
                                        </td>
                                        <td class="money-cell share-employee">&#8377;<%# Eval("EmployeeShareFormatted")
                                                %>
                                        </td>
                                        <td class="money-cell share-employer">&#8377;<%# Eval("EmployerShareFormatted")
                                                %>
                                        </td>
                                        <td class="money-cell">&#8377;<%# Eval("TotalFormatted") %>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                            <tr class="total-row">
                                <td colspan="2">Total Section Carry</td>
                                <td class="money-cell total-val">&#8377;<asp:Label ID="lblTotalEsiEmployee"
                                        runat="server" Text="0.00"></asp:Label>
                                </td>
                                <td class="money-cell total-val">&#8377;<asp:Label ID="lblTotalEsiEmployer"
                                        runat="server" Text="0.00"></asp:Label>
                                </td>
                                <td class="money-cell total-val">&#8377;<asp:Label ID="lblTotalEsiCombined"
                                        runat="server" Text="0.00"></asp:Label>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- PF Section -->
            <asp:Label ID="lblPfTitle" runat="server" Text="PF Contribution Report" CssClass="section-title">
            </asp:Label>
            <div class="ledger-card">
                <div class="table-container">
                    <table id="PfTable">
                        <thead>
                            <tr>
                                <th id="th_pf_0" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>Employee</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPfEmp')"></i>
                                        <div id="filterPfEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Employee..." onkeyup="filterTable(this, 'PfTable', 0)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_pf_1" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>PF Number</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPfNum')"></i>
                                        <div id="filterPfNum" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search PF Number..." onkeyup="filterTable(this, 'PfTable', 1)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_pf_2" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>Employee Share</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPfShareEmp')"></i>
                                        <div id="filterPfShareEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Share..." onkeyup="filterTable(this, 'PfTable', 2)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_pf_3" style="position: relative; cursor: default;">
                                    <div class="col-filter-container">
                                        <span>Employer Share</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPfShareEmpr')"></i>
                                        <div id="filterPfShareEmpr" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Share..." onkeyup="filterTable(this, 'PfTable', 3)" />
                                        </div>
                                    </div>
                                </th>
                                <th id="th_pf_4" style="position: relative; cursor: default;">
                                    <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                        <span>Total</span>
                                        <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event, 'customizePf')"></i>
                                        <div id="customizePf" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                            <div class="customize-header">
                                                <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                            </div>
                                            <div class="customize-body" style="text-align: left;">
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility('PfTable', 'th_pf_', 0, this.checked)" />
                                                    <span>Employee</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility('PfTable', 'th_pf_', 1, this.checked)" />
                                                    <span>PF Number</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility('PfTable', 'th_pf_', 2, this.checked)" />
                                                    <span>Employee Share</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility('PfTable', 'th_pf_', 3, this.checked)" />
                                                    <span>Employer Share</span>
                                                </label>
                                                <label class="customize-option">
                                                    <input type="checkbox" checked onchange="toggleColVisibility('PfTable', 'th_pf_', 4, this.checked)" />
                                                    <span>Total</span>
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptPf" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td>
                                            <%# Eval("EmployeeName") %>
                                        </td>
                                        <td>
                                            <%# Eval("ReferenceNumber") %>
                                        </td>
                                        <td class="money-cell share-employee">&#8377;<%# Eval("EmployeeShareFormatted")
                                                %>
                                        </td>
                                        <td class="money-cell share-employer">&#8377;<%# Eval("EmployerShareFormatted")
                                                %>
                                        </td>
                                        <td class="money-cell">&#8377;<%# Eval("TotalFormatted") %>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                            <tr class="total-row">
                                <td colspan="2">Total Section Carry</td>
                                <td class="money-cell total-val">&#8377;<asp:Label ID="lblTotalPfEmployee"
                                        runat="server" Text="0.00"></asp:Label>
                                </td>
                                <td class="money-cell total-val">&#8377;<asp:Label ID="lblTotalPfEmployer"
                                        runat="server" Text="0.00"></asp:Label>
                                </td>
                                <td class="money-cell total-val">&#8377;<asp:Label ID="lblTotalPfCombined"
                                        runat="server" Text="0.00"></asp:Label>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <script type="text/javascript">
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

            function filterTable(input, tableId, colIndex) {
                const filter = input.value.toUpperCase();
                const rows = document.querySelectorAll(`#${tableId} tbody tr:not(.total-row)`);

                rows.forEach(row => {
                    const td = row.getElementsByTagName('td')[colIndex];
                    if (td) {
                        const txtValue = td.textContent || td.innerText;
                        row.style.display = txtValue.toUpperCase().indexOf(filter) > -1 ? '' : 'none';
                    }
                });
            }

            // Column Customization Functions
            function toggleCustomizeMenu(e, id) {
                e.stopPropagation();
                const menu = document.getElementById(id);
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => {
                    if (d !== menu) d.classList.remove('show');
                });
                menu.classList.toggle('show');
            }

            function toggleColVisibility(tableId, prefix, colIndex, show) {
                const table = document.getElementById(tableId);
                if (!table) return;

                // Toggle header cell by ID
                const th = document.getElementById(prefix + colIndex);
                if (th) th.style.display = show ? '' : 'none';

                // Toggle body cells
                const rows = table.querySelectorAll('tbody tr:not(.total-row)');
                rows.forEach(row => {
                    const td = row.querySelector(`td:nth-child(${colIndex + 1})`);
                    if (td) td.style.display = show ? '' : 'none';
                });

                // Adjust the total row's colspan and cell visibility
                const totalRow = table.querySelector('tbody tr.total-row');
                if (totalRow) {
                    const th0 = document.getElementById(prefix + '0');
                    const th1 = document.getElementById(prefix + '1');
                    const show0 = th0 && th0.style.display !== 'none';
                    const show1 = th1 && th1.style.display !== 'none';

                    const totalLabelTd = totalRow.querySelector('td:first-child');
                    if (totalLabelTd) {
                        if (!show0 && !show1) {
                            totalLabelTd.style.display = 'none';
                        } else {
                            totalLabelTd.style.display = '';
                            totalLabelTd.colSpan = (show0 ? 1 : 0) + (show1 ? 1 : 0);
                        }
                    }

                    if (colIndex >= 2) {
                        const totalValTds = totalRow.querySelectorAll('td.total-val');
                        if (totalValTds && totalValTds[colIndex - 2]) {
                            totalValTds[colIndex - 2].style.display = show ? '' : 'none';
                        }
                    }
                }
            }

            // Close filter dropdowns when clicking outside
            document.addEventListener('click', function () {
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => d.classList.remove('show'));
            });
        </script>
    </asp:Content>
