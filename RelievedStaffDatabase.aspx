<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="RelievedStaffDatabase.aspx.vb"
    Inherits="AttendanceHRSoftware.RelievedStaffDatabase" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/RelievedStaffDatabase.css?v=1.3">
        <link href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
        <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
        <style>
            .ledger-table-container {
                background: white;
                border-radius: 16px;
                overflow: hidden;
                border: 1px solid #e2e8f0;
                margin-top: 16px;
            }
            .list-header {
                display: grid;
                grid-template-columns: 0.5fr 1.1fr 1fr 2fr 1.1fr 1.1fr 1fr 1.2fr 0.9fr 1.1fr 1.1fr 1fr;
                background: #f8fafc;
                border-bottom: 2px solid #e2e8f0;
                padding: 16px 24px;
                font-weight: 700;
                color: #64748b;
                text-transform: uppercase;
                font-size: 0.75rem;
                align-items: center;
                gap: 12px;
            }
            .list-header > div {
                position: relative;
            }
            .entry-card.employee-row {
                display: grid;
                grid-template-columns: 0.5fr 1.1fr 1fr 2fr 1.1fr 1.1fr 1fr 1.2fr 0.9fr 1.1fr 1.1fr 1fr;
                padding: 16px 24px;
                border-bottom: 1px solid #f1f5f9;
                background: white;
                align-items: center;
                gap: 12px;
                transition: all 0.2s ease;
            }
            .entry-card.employee-row:hover {
                background: #f8fafc;
            }
            .val-cell {
                color: #334155;
                font-size: 0.85rem;
            }
        </style>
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
                const cards = document.querySelectorAll('.entry-card.employee-row');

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

            let activeCols = [true, true, true, true, true, true, true, true, true, true, true, true];
            const colWidths = ['0.5fr', '1.1fr', '1fr', '2fr', '1.1fr', '1.1fr', '1fr', '1.2fr', '0.9fr', '1.1fr', '1.1fr', '1fr'];

            function toggleCardColVisibility(colIndex, show) {
                activeCols[colIndex] = show;
                applySavedVisibility();
            }

            function applySavedVisibility() {
                const newGridTemplate = activeCols.map((active, index) => active ? colWidths[index] : '').filter(val => val !== '').join(' ');

                const header = document.querySelector('.list-header');
                if (header) {
                    header.style.gridTemplateColumns = newGridTemplate;
                }

                const cards = document.querySelectorAll('.entry-card.employee-row');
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

            document.addEventListener('click', function () {
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => d.classList.remove('show'));
            });
        </script>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4">
            <div class="page-header-section">
                <div>
                    <asp:Label ID="lblPageTitle" runat="server" Text="Inactive Staff Registry" CssClass="page-title">
                    </asp:Label>
                    <asp:Label ID="lblPageSubtitle" runat="server"
                        Text="Comprehensive database of personnel who are currently inactive or relieved."
                        CssClass="page-subtitle">
                    </asp:Label>
                </div>
                <div class="search-controls-wrapper">
                    <div class="search-container">
                        <i class="fas fa-search search-icon"></i>
                        <asp:TextBox ID="txtSearchInput" runat="server" CssClass="search-input"
                            placeholder="Search inactive staff..." OnTextChanged="txtSearchInput_TextChanged"
                            AutoPostBack="true"></asp:TextBox>
                    </div>
                </div>
            </div>

            <div class="stats-row">
                <div class="stat-wrapper">
                    <div class="stat-card-inner">
                        <div class="stat-header">
                            <div class="icon-circle"><i class="fas fa-user-slash"></i></div>
                            <asp:Label ID="lblTotalRelievedTitle" runat="server" Text="TOTAL INACTIVE"
                                CssClass="stat-title"></asp:Label>
                        </div>
                        <div class="stat-main-value">
                            <asp:Label ID="lblTotalRelievedValue" runat="server" Text="0" CssClass="value-large">
                            </asp:Label>
                            <asp:Label ID="lblTotalRelievedSub" runat="server" Text="HISTORICAL EXITS"
                                CssClass="value-sub"></asp:Label>
                        </div>
                    </div>
                    <div class="stat-footer-external">
                        <i class="fas fa-history"></i>
                        <asp:Label ID="lblTotalRelievedFooter" runat="server" Text="SINCE 2020"></asp:Label>
                    </div>
                </div>
                <div class="stat-wrapper">
                    <div class="stat-card-inner" style="background: linear-gradient(135deg, #1e293b 0%, #334155 100%);">
                        <div class="stat-header">
                            <div class="icon-circle"><i class="fas fa-user-clock"></i></div>
                            <asp:Label ID="lblThisMonthExitsTitle" runat="server" Text="THIS MONTH INACTIVE"
                                CssClass="stat-title"></asp:Label>
                        </div>
                        <div class="stat-main-value">
                            <asp:Label ID="lblThisMonthExitsValue" runat="server" Text="0" CssClass="value-large">
                            </asp:Label>
                            <asp:Label ID="lblThisMonthExitsSub" runat="server" Text="INACTIVE IN FEB 2026"
                                CssClass="value-sub"></asp:Label>
                        </div>
                    </div>
                    <div class="stat-footer-external" style="color: #334155;">
                        <i class="fas fa-users-slash"></i>
                        <asp:Label ID="lblThisMonthExitsFooter" runat="server" Text="0% CHANGE"></asp:Label>
                    </div>
                </div>
            </div>

            <div class="main-content-card" style="padding: 0; overflow: hidden;">
                <asp:UpdatePanel ID="upTable" runat="server" UpdateMode="Conditional">
                    <ContentTemplate>
                        <asp:HiddenField ID="hfSelectedEmpId" runat="server" />
                        <div class="ledger-table-container">
                            <div class="list-header">
                                <div id="th_col_0">
                                    <span>Sno</span>
                                </div>
                                <div id="th_col_1">
                                    <div class="col-filter-container">
                                        <span>Date</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                                        <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search date..." onkeyup="filterLedgerTable(this, 1)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_2">
                                    <div class="col-filter-container">
                                        <span>Elp id</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterElp')"></i>
                                        <div id="filterElp" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search Elp id..." onkeyup="filterLedgerTable(this, 2)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_3">
                                    <div class="col-filter-container">
                                        <span>Employee name</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterName')"></i>
                                        <div id="filterName" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search name..." onkeyup="filterLedgerTable(this, 3)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_4">
                                    <div class="col-filter-container">
                                        <span>Official no</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPhone')"></i>
                                        <div id="filterPhone" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search phone..." onkeyup="filterLedgerTable(this, 4)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_5">
                                    <div class="col-filter-container">
                                        <span>Branch</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterBranch')"></i>
                                        <div id="filterBranch" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search branch..." onkeyup="filterLedgerTable(this, 5)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_6">
                                    <div class="col-filter-container">
                                        <span>Department</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDept')"></i>
                                        <div id="filterDept" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search department..." onkeyup="filterLedgerTable(this, 6)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_7">
                                    <div class="col-filter-container">
                                        <span>Designation</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDesig')"></i>
                                        <div id="filterDesig" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search designation..." onkeyup="filterLedgerTable(this, 7)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_8">
                                    <div class="col-filter-container">
                                        <span>Status</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStatus')"></i>
                                        <div id="filterStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search status..." onkeyup="filterLedgerTable(this, 8)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_9">
                                    <div class="col-filter-container">
                                        <span>Inactive Date</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterInactiveDate')"></i>
                                        <div id="filterInactiveDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search date..." onkeyup="filterLedgerTable(this, 9)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_10">
                                    <div class="col-filter-container">
                                        <span>Service Period</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterServicePeriod')"></i>
                                        <div id="filterServicePeriod" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search period..." onkeyup="filterLedgerTable(this, 10)" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_col_11" style="display: flex; justify-content: flex-end; align-items: center; width: 100%;">
                                    <div class="col-filter-container" style="justify-content: flex-end;">
                                        <span>Action</span>
                                        <i class="fas fa-cog filter-trigger" onclick="toggleCustomizeMenu(event)"></i>
                                        <div id="customizeMenu" class="filter-dropdown pull-right" onclick="event.stopPropagation()">
                                            <div class="dropdown-header-title">Customize Columns</div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="col_0" checked onclick="toggleCardColVisibility(0, this.checked)" />
                                                <label for="col_0">Sno</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="col_1" checked onclick="toggleCardColVisibility(1, this.checked)" />
                                                <label for="col_1">Date</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="col_2" checked onclick="toggleCardColVisibility(2, this.checked)" />
                                                <label for="col_2">Elp ID</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="col_3" checked onclick="toggleCardColVisibility(3, this.checked)" />
                                                <label for="col_3">Employee name</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="col_4" checked onclick="toggleCardColVisibility(4, this.checked)" />
                                                <label for="col_4">Official no</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="col_5" checked onclick="toggleCardColVisibility(5, this.checked)" />
                                                <label for="col_5">Branch</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="col_6" checked onclick="toggleCardColVisibility(6, this.checked)" />
                                                <label for="col_6">Department</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="col_7" checked onclick="toggleCardColVisibility(7, this.checked)" />
                                                <label for="col_7">Designation</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="col_8" checked onclick="toggleCardColVisibility(8, this.checked)" />
                                                <label for="col_8">Status</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="col_9" checked onclick="toggleCardColVisibility(9, this.checked)" />
                                                <label for="col_9">Inactive Date</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="col_10" checked onclick="toggleCardColVisibility(10, this.checked)" />
                                                <label for="col_10">Service Period</label>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <asp:Repeater ID="rptInactiveStaff" runat="server">
                                <ItemTemplate>
                                    <div class="entry-card employee-row">
                                        <div class="val-cell">
                                            <%# Container.ItemIndex + 1 %>
                                        </div>
                                        <div class="val-cell">
                                            <%# Eval("DateOfJoining", "{0:yyyy-MM-dd}" ) %>
                                        </div>
                                        <div class="val-cell">
                                            <span class="grid-id-badge">
                                                <%# Eval("EmploymentID") %>
                                            </span>
                                        </div>
                                        <div class="val-cell">
                                            <div class="grid-name-stack">
                                                <span class="grid-name-main">
                                                    <%# Eval("FullName") %>
                                                </span>
                                                <span class="grid-name-sub">
                                                    <%# Eval("PersonalEmail") %>
                                                </span>
                                            </div>
                                        </div>
                                        <div class="val-cell">
                                            <%# Eval("OfficialNumber") %>
                                        </div>
                                        <div class="val-cell">
                                            <%# Eval("Branch") %>
                                        </div>
                                        <div class="val-cell">
                                            <%# Eval("Department") %>
                                        </div>
                                        <div class="val-cell">
                                            <%# Eval("Designation") %>
                                        </div>
                                        <div class="val-cell">
                                            <span class="status-badge inactive">Inactive</span>
                                        </div>
                                        <div class="val-cell">
                                            <%# If(Not IsDBNull(Eval("RelievedDate")),
                                                Convert.ToDateTime(Eval("RelievedDate")).ToString("dd/MM/yyyy"),
                                                Convert.ToDateTime(Eval("DateOfJoining")).ToString("dd/MM/yyyy"))
                                                %>
                                        </div>
                                        <div class="val-cell">
                                            <%# CalculateServicePeriod(Eval("DateOfJoining"),
                                                Eval("RelievedDate")) %>
                                        </div>
                                        <div style="text-align: right; display: flex; justify-content: flex-end;">
                                            <div style="display: flex; gap: 8px; justify-content: flex-end;">
                                                <asp:LinkButton ID="btnViewRow" runat="server"
                                                    CssClass="btn-grid-action btn-grid-view" CommandName="View"
                                                    CommandArgument='<%# Eval("Id") %>' Title="View">
                                                    <i class="fas fa-eye"></i>
                                                </asp:LinkButton>
                                                <asp:LinkButton ID="btnExit" runat="server"
                                                    CssClass="btn-grid-action btn-grid-exit"
                                                    CommandName="InitiateExit"
                                                    CommandArgument='<%# Eval("Id") %>' Title="Initiate Exit">
                                                    <i class="fas fa-sign-out-alt"></i>
                                                </asp:LinkButton>
                                            </div>
                                        </div>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                        </div>

                        <!-- Staff View Modal -->
                        <div id="staffViewModal" class="modal-backdrop">
                            <div class="modal-content">
                                <div class="modal-header">
                                    <div class="modal-title-area">
                                        <h2>Staff Detail View</h2>
                                        <p>Viewing comprehensive record for selected employee</p>
                                    </div>
                                </div>
                                <div class="modal-body">
                                    <div class="detail-grid">
                                        <div class="detail-item">
                                            <span class="detail-label">Employee ID</span>
                                            <asp:Label ID="lblViewEmpID" runat="server" CssClass="detail-value">
                                            </asp:Label>
                                        </div>
                                        <div class="detail-item">
                                            <span class="detail-label">Full Name</span>
                                            <asp:Label ID="lblViewName" runat="server" CssClass="detail-value">
                                            </asp:Label>
                                        </div>
                                        <div class="detail-item">
                                            <span class="detail-label">Official Number</span>
                                            <asp:Label ID="lblViewOfficialNo" runat="server" CssClass="detail-value">
                                            </asp:Label>
                                        </div>
                                        <div class="detail-item">
                                            <span class="detail-label">Branch</span>
                                            <asp:Label ID="lblViewBranch" runat="server" CssClass="detail-value">
                                            </asp:Label>
                                        </div>
                                        <div class="detail-item">
                                            <span class="detail-label">Department</span>
                                            <asp:Label ID="lblViewDept" runat="server" CssClass="detail-value">
                                            </asp:Label>
                                        </div>
                                        <div class="detail-item">
                                            <span class="detail-label">Designation</span>
                                            <asp:Label ID="lblViewDesig" runat="server" CssClass="detail-value">
                                            </asp:Label>
                                        </div>
                                        <div class="detail-item">
                                            <span class="detail-label">Inactive Date</span>
                                            <asp:Label ID="lblViewInactiveDate" runat="server" CssClass="detail-value">
                                            </asp:Label>
                                        </div>
                                        <div class="detail-item">
                                            <span class="detail-label">Service Period</span>
                                            <asp:Label ID="lblViewServicePeriod" runat="server" CssClass="detail-value">
                                            </asp:Label>
                                        </div>
                                    </div>
                                </div>
                                <div class="modal-footer">
                                    <button type="button" class="btn-close-modal" onclick="closeStaffModal()">Close
                                        View</button>
                                </div>
                            </div>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
        </div>

        <!-- Employee Exit Protocol Modal -->
        <div id="exitModal" class="modal-backdrop">
            <div class="modal-content">
                <div class="modal-header"
                    style="background: white !important; color: #1e293b !important; border-bottom: 2px solid #f1f5f9 !important; padding: 2rem !important; display: flex !important; justify-content: space-between !important; align-items: flex-start !important;">
                    <div class="modal-title-area">
                        <h2
                            style="font-size: 1.5rem !important; font-weight: 800 !important; color: #0f172a !important;">
                            Employee Exit Protocol</h2>
                        <p
                            style="color: #6366f1 !important; font-weight: 700 !important; font-size: 0.95rem !important;">
                            Official relieving and clearance process for <asp:Label ID="lblExitName" runat="server">
                            </asp:Label>
                        </p>
                    </div>
                    <div style="background: #f8fafc; padding: 12px; border-radius: 12px; border: 1px solid #e2e8f0;">
                        <i class="fas fa-lock" style="color: #94a3b8; font-size: 1.1rem;"></i>
                    </div>
                </div>

                <div class="modal-body" style="padding: 2.5rem !important;">
                    <div class="exit-section">
                        <h4 class="exit-section-title"><i class="fas fa-circle"
                                style="font-size: 8px; vertical-align: middle; margin-right: 8px; color: #6366f1;"></i>TIMELINE
                            & DOCUMENTATION</h4>
                        <div class="exit-grid">
                            <div class="exit-form-group">
                                <label class="exit-label">DATE OF RELIEVING</label>
                                <div class="exit-input-wrap">
                                    <asp:TextBox ID="txtRelievingDate" runat="server" CssClass="exit-input"
                                        TextMode="Date"></asp:TextBox>
                                </div>
                            </div>
                            <div class="exit-check-box"
                                style="display: flex; flex-direction: column; align-items: flex-start; gap: 4px;">
                                <div style="display: flex; align-items: center; gap: 10px;">
                                    <asp:CheckBox ID="chkExpLetter" runat="server" onclick="validateExpLetter(this)" />
                                    <label for='<%= chkExpLetter.ClientID %>' style="margin-bottom: 0;">EXPERIENCE
                                        LETTER</label>
                                </div>
                                <asp:Label ID="lblTenureMonths" runat="server" Text="0 mo"
                                    style="font-size: 0.75rem; color: #6366f1; font-weight: 700; margin-left: 28px;">
                                </asp:Label>
                                <asp:HiddenField ID="hfTenureTotalMonths" runat="server" Value="0" />

                                <%-- Experience Letter Upload (Conditional) --%>
                                    <div id="expLetterUploadSection"
                                        style="display: none; margin-left: 28px; margin-top: 8px; width: calc(100% - 28px);">
                                        <div
                                            style="background: #f8fafc; border: 1.5px dashed #cbd5e1; border-radius: 12px; padding: 12px; display: flex; align-items: center; gap: 12px;">
                                            <div
                                                style="background: #fff; width: 36px; height: 36px; border-radius: 8px; display: flex; align-items: center; justify-content: center; color: #6366f1; box-shadow: 0 2px 4px rgba(0,0,0,0.05);">
                                                <i class="fas fa-file-pdf"></i>
                                            </div>
                                            <div style="flex: 1;">
                                                <label class="exit-label"
                                                    style="font-size: 0.6rem; margin-bottom: 2px; color: #64748b;">UPLOAD
                                                    SIGNED EXP LETTER</label>
                                                <asp:FileUpload ID="fuExpLetter" runat="server" accept=".pdf"
                                                    style="font-size: 0.75rem; color: #475569; width: 100%;" />
                                            </div>
                                        </div>
                                    </div>

                                    <%-- NEW: General Relieving Document Upload (Permanent) --%>
                                        <div style="margin-left: 28px; margin-top: 12px; width: calc(100% - 28px);">
                                            <div
                                                style="background: #fefce8; border: 1px solid #fef08a; border-radius: 12px; padding: 12px; display: flex; align-items: center; gap: 12px;">
                                                <div
                                                    style="background: #fff; width: 36px; height: 36px; border-radius: 8px; display: flex; align-items: center; justify-content: center; color: #eab308; box-shadow: 0 2px 4px rgba(0,0,0,0.05);">
                                                    <i class="fas fa-upload"></i>
                                                </div>
                                                <div style="flex: 1;">
                                                    <label class="exit-label"
                                                        style="font-size: 0.6rem; margin-bottom: 2px; color: #a16207;">RELIEVING
                                                        DOCUMENTS (PDF)</label>
                                                    <asp:FileUpload ID="fuRelievingDoc" runat="server" accept=".pdf"
                                                        style="font-size: 0.75rem; color: #854d0e; width: 100%;" />
                                                </div>
                                            </div>
                                        </div>
                            </div>
                        </div>
                    </div>

                    <div class="exit-section" style="margin-top: 2.5rem;">
                        <h4 class="exit-section-title"><i class="fas fa-circle"
                                style="font-size: 8px; vertical-align: middle; margin-right: 8px; color: #6366f1;"></i>FINANCIAL
                            & NOTICE COMPLIANCE</h4>
                        <div class="exit-grid">
                            <div class="exit-toggle-item">
                                <div style="display: flex; flex-direction: column;">
                                    <span>BALANCE SALARY ELIGIBLE</span>
                                    <span
                                        style="font-size: 0.7rem; color: #94a3b8; font-weight: 600; margin-top: 4px;">Base
                                        Salary: &#8377;<asp:Label ID="lblBaseSalary" runat="server" Text="0.00">
                                        </asp:Label></span>
                                </div>
                                <label class="switch">
                                    <asp:CheckBox ID="chkSalaryEligible" runat="server"
                                        onclick="toggleSalaryBreakdown()" />
                                    <span class="slider round"></span>
                                </label>
                            </div>

                            <%-- New Salary Breakdown Section --%>
                                <div id="salaryBreakdown"
                                    style="display: none; width: 100%; margin-top: 1rem; padding: 1.5rem; background: #f8fafc; border-radius: 16px; border: 1.5px solid #e2e8f0; animation: slideDown 0.3s ease-out;">
                                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem;">
                                        <div class="exit-form-group">
                                            <label class="exit-label" style="color: #64748b; font-size: 0.65rem;">WORK
                                                DAYS</label>
                                            <asp:TextBox ID="txtWorkedDays" runat="server" CssClass="exit-input"
                                                ReadOnly="true"
                                                style="background: #f1f5f9; color: #475569; font-weight: 700; border-color: #cbd5e1;">
                                            </asp:TextBox>
                                        </div>
                                        <div class="exit-form-group">
                                            <label class="exit-label" style="color: #64748b; font-size: 0.65rem;">WORK
                                                DAYS AMOUNT</label>
                                            <asp:TextBox ID="txtWorkedDaysAmount" runat="server" CssClass="exit-input"
                                                onkeyup="calculateExitTotal()" placeholder="0.00"
                                                style="font-weight: 700; color: #0f172a;"></asp:TextBox>
                                        </div>
                                        <div class="exit-form-group">
                                            <label class="exit-label"
                                                style="color: #64748b; font-size: 0.65rem;">OTHERS</label>
                                            <asp:TextBox ID="txtOtherAmount" runat="server" CssClass="exit-input"
                                                onkeyup="calculateExitTotal()" placeholder="0.00"
                                                style="font-weight: 700; color: #0f172a;"></asp:TextBox>
                                        </div>
                                        <div class="exit-form-group">
                                            <label class="exit-label"
                                                style="color: #64748b; font-size: 0.65rem;">EXPECTED PAY DATE</label>
                                            <asp:TextBox ID="txtExpectedPay" runat="server" CssClass="exit-input"
                                                TextMode="Date"
                                                style="font-weight: 700; color: #0f172a;"></asp:TextBox>
                                        </div>
                                    </div>
                                    <div
                                        style="margin-top: 1.5rem; padding-top: 1.25rem; border-top: 2px dashed #e2e8f0; display: flex; justify-content: space-between; align-items: center;">
                                        <div style="display: flex; flex-direction: column;">
                                            <span
                                                style="font-size: 0.75rem; font-weight: 800; color: #1e293b; text-transform: uppercase; letter-spacing: 0.5px;">Total
                                                Payable</span>
                                            <span style="font-size: 0.6rem; color: #94a3b8; font-weight: 600;">Automated
                                                final settlement sum</span>
                                        </div>
                                        <div style="display: flex; align-items: center; gap: 8px;">
                                            <span
                                                style="font-size: 1.25rem; font-weight: 800; color: #6366f1;">&#8377;</span>
                                            <asp:TextBox ID="txtTotalPayable" runat="server" CssClass="exit-input"
                                                ReadOnly="true"
                                                style="width: 140px; text-align: right; border: none; background: transparent; font-size: 1.5rem; font-weight: 900; color: #6366f1; padding: 0;">
                                                0.00</asp:TextBox>
                                        </div>
                                    </div>
                                </div>
                                <div class="exit-toggle-item">
                                    <div style="display: flex; flex-direction: column;">
                                        <span>SERVED NOTICE PERIOD</span>
                                        <span
                                            style="font-size: 0.7rem; color: #94a3b8; font-weight: 600; margin-top: 4px;">Joined:
                                            <asp:Label ID="lblJoinDate" runat="server" Text="---"></asp:Label>
                                        </span>
                                    </div>
                                    <label class="switch">
                                        <asp:CheckBox ID="chkServedNotice" runat="server" />
                                        <span class="slider round"></span>
                                    </label>
                                </div>
                        </div>
                        <div class="exit-toggle-item" style="margin-top: 1rem; width: 100%;">
                            <span>OFFICIAL NOTICE PERIOD ISSUED</span>
                            <label class="switch">
                                <asp:CheckBox ID="chkNoticeIssued" runat="server" />
                                <span class="slider round"></span>
                            </label>
                        </div>
                    </div>

                    <div class="exit-section" style="margin-top: 2.5rem;">
                        <h4 class="exit-section-title">REASON FOR LEAVING (FORMAL)</h4>
                        <asp:TextBox ID="txtExitReason" runat="server" TextMode="MultiLine" CssClass="exit-textarea"
                            placeholder="Document the exact cause for exit..."></asp:TextBox>
                    </div>

                    <!-- Inventory Clearance Section -->
                    <div class="exit-section" style="margin-top: 2.5rem;">
                        <h4 class="exit-section-title" style="color: #94a3b8 !important;"><i class="fas fa-circle"
                                style="font-size: 8px; vertical-align: middle; margin-right: 8px; color: #f59e0b;"></i>INVENTORY
                            CLEARANCE</h4>

                        <!-- Mobile Handover Card -->
                        <div class="inventory-card">
                            <div class="inventory-card-header">
                                <div class="inventory-info">
                                    <i class="fas fa-mobile-alt"></i>
                                    <span>Mobile: FYL-<asp:Label ID="lblMobileOfficialNo" runat="server" Text="000">
                                        </asp:Label></span>
                                </div>
                                <span class="inventory-badge required">REQUIRED HANDOVER</span>
                            </div>
                            <div class="inventory-fields">
                                <div class="exit-form-group">
                                    <label class="exit-label">TRANSFER TO</label>
                                    <asp:DropDownList ID="ddlMobileRecipient" runat="server" CssClass="exit-input">
                                        <asp:ListItem Text="Select Recipient..." Value=""></asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                                <div class="exit-form-group">
                                    <label class="exit-label">TRANSFER DATE</label>
                                    <asp:TextBox ID="txtMobileTransferDate" runat="server" CssClass="exit-input"
                                        TextMode="Date"></asp:TextBox>
                                </div>
                            </div>
                        </div>



                        <div class="exit-section" style="margin-top: 2rem;">
                            <h4 class="exit-section-title"
                                style="font-size: 0.7rem !important; color: #64748b !important;">HANDOVER NOTES /
                                PHYSICAL VERIFICATION</h4>
                            <asp:TextBox ID="txtHandoverNotes" runat="server" TextMode="MultiLine"
                                CssClass="exit-textarea"
                                placeholder="Details of physical items returned (Keys, Badge, etc)..."></asp:TextBox>
                        </div>
                    </div>
                </div>

                <div class="modal-footer"
                    style="padding: 1.5rem 2.5rem !important; background: #f8fafc !important; display: flex !important; justify-content: space-between !important; border-top: 1px solid #e2e8f0 !important;">
                    <button type="button" class="btn-close-modal" onclick="closeExitModal()"
                        style="background: #94a3b8 !important; color: white !important;">Cancel Protocol</button>
                    <asp:Button ID="btnSaveExit" runat="server" Text="Complete Relieving" CssClass="btn-close-modal"
                        style="background: #10b981 !important; color: white !important;" />
                </div>
            </div>
        </div>

        <script type="text/javascript">
            function openStaffModal() {
                document.getElementById('staffViewModal').classList.add('show');
            }

            function closeStaffModal() {
                document.getElementById('staffViewModal').classList.remove('show');
            }

            function openExitModal() {
                document.getElementById('exitModal').classList.add('show');
            }

            function closeExitModal() {
                document.getElementById('exitModal').classList.remove('show');
            }

            function toggleSalaryBreakdown() {
                var chk = document.getElementById('<%= chkSalaryEligible.ClientID %>');
                var panel = document.getElementById('salaryBreakdown');
                panel.style.display = chk.checked ? 'block' : 'none';
            }

            function validateExpLetter(chk) {
                var uploadSection = document.getElementById('expLetterUploadSection');
                if (chk.checked) {
                    var totalMonths = parseInt(document.getElementById('<%= hfTenureTotalMonths.ClientID %>').value) || 0;
                    if (totalMonths < 12) {
                        Swal.fire({
                            title: 'Ineligible for Experience Letter',
                            text: 'You have not completed 1 year with the company. You are only eligible for an Experience Letter after completing 1 year of service.',
                            icon: 'warning',
                            confirmButtonColor: '#6366f1',
                            confirmButtonText: 'understand',
                            customClass: {
                                container: 'swal2-high-zindex'
                            }
                        });
                        chk.checked = false;
                        uploadSection.style.display = 'none';
                    } else {
                        uploadSection.style.display = 'block';
                    }
                } else {
                    uploadSection.style.display = 'none';
                }
            }

            function calculateExitTotal() {
                var wVal = document.getElementById('<%= txtWorkedDaysAmount.ClientID %>').value || '0';
                var oVal = document.getElementById('<%= txtOtherAmount.ClientID %>').value || '0';

                var wAmount = parseFloat(wVal.replace(/,/g, '')) || 0;
                var oAmount = parseFloat(oVal.replace(/,/g, '')) || 0;

                var total = wAmount + oAmount;
                document.getElementById('<%= txtTotalPayable.ClientID %>').value = total.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
            }

            // Sync card columns visibility state after UpdatePanel asynchronous postbacks
            if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                var prm = Sys.WebForms.PageRequestManager.getInstance();
                prm.add_endRequest(function () {
                    applySavedVisibility();
                });
            }
        </script>

        <style>
            @keyframes slideDown {
                from {
                    opacity: 0;
                    transform: translateY(-10px);
                }

                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }
        </style>
    </asp:Content>