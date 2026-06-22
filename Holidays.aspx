<%@ Page Language="vb" AutoEventWireup="true" CodeBehind="Holidays.aspx.vb" Inherits="AttendanceHRSoftware.Holidays"
    MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/Holidays.css?v=1.1">
        <style>
            /* Column Filter Popup Styles */
            .header-cell-container {
                position: relative;
                display: flex;
                align-items: center;
                justify-content: flex-start;
                gap: 5px;
            }

            .filter-popup {
                position: absolute;
                top: 100%;
                left: 0;
                background: white;
                border: 1px solid #e2e8f0;
                box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
                padding: 12px;
                border-radius: 10px;
                z-index: 1000;
                display: none;
                min-width: 200px;
                margin-top: 8px;
                text-align: left;
                text-transform: none;
            }

            .filter-popup.show {
                display: block;
                animation: slideDown 0.2s ease-out;
            }

            @keyframes slideDown {
                from { opacity: 0; transform: translateY(-10px); }
                to { opacity: 1; transform: translateY(0); }
            }

            .filter-input {
                width: 100%;
                padding: 8px 12px;
                border: 1.5px solid #e2e8f0;
                border-radius: 6px;
                font-size: 0.85rem;
                outline: none;
                background: white;
                color: #334155;
            }

            .dropdown-header-title {
                font-size: 0.7rem;
                font-weight: 800;
                color: #94a3b8;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                margin-bottom: 8px;
                padding-bottom: 4px;
                border-bottom: 1px solid #f1f5f9;
                text-align: left;
            }

            .dropdown-checkbox-item {
                display: flex;
                align-items: center;
                gap: 8px;
                margin-bottom: 6px;
                font-size: 0.85rem;
                color: #334155;
                font-weight: 500;
                text-align: left;
            }

            .dropdown-checkbox-item input {
                cursor: pointer;
            }

            .dropdown-checkbox-item label {
                cursor: pointer;
                margin: 0;
                font-weight: 500;
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container">
            <div class="page-header-section">
                <div class="header-content">
                    <asp:Label ID="lblPageHeader" runat="server" Text="Company Holidays" CssClass="header-content-h1">
                    </asp:Label>
                </div>
                <div class="header-actions">
                    <asp:DropDownList ID="ddlYearFilter" runat="server" CssClass="year-selector" AutoPostBack="true"
                        OnSelectedIndexChanged="ddlYearFilter_SelectedIndexChanged">
                        <asp:ListItem Text="Year 2024" Value="2024"></asp:ListItem>
                        <asp:ListItem Text="Year 2025" Value="2025"></asp:ListItem>
                        <asp:ListItem Text="Year 2026" Value="2026" Selected="True"></asp:ListItem>
                    </asp:DropDownList>
                    <asp:LinkButton ID="btnAddHoliday" runat="server" CssClass="btn-add"
                        OnClientClick="prepareAdd(); toggleModal(true); return false;">
                        <i class="fas fa-plus"></i> Add Holiday
                    </asp:LinkButton>
                </div>
            </div>

            <div class="stats-summary" style="display: flex; gap: 15px; margin-bottom: 20px;">
                <div
                    style="background: #eff6ff; color: #1e40af; padding: 10px 20px; border-radius: 12px; font-weight: 800; font-size: 0.85rem; border: 1px solid #bfdbfe;">
                    TOTAL HOLIDAYS: <asp:Label ID="lblTotalHolidays" runat="server">0</asp:Label>
                </div>
                <div
                    style="background: #f0fdf4; color: #166534; padding: 10px 20px; border-radius: 12px; font-weight: 800; font-size: 0.85rem; border: 1px solid #bbf7d0;">
                    PAID HOLIDAYS: <asp:Label ID="lblPaidHolidays" runat="server">0</asp:Label>
                </div>
            </div>

            <div class="holidays-list-card">
                <div class="list-header"
                    style="display: grid; grid-template-columns: 220px 250px 100px 1fr 160px 120px; gap: 20px; padding: 20px 32px; background: #fff9f5; align-items: center; border-bottom: 2px solid #fee6d3;">
                    <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309;">
                        <div class="header-cell-container">
                            Date
                            <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'date')" style="font-size: 0.7rem; color: #b45309; cursor: pointer;"></i>
                            <div id="popup_date" class="filter-popup" onclick="event.stopPropagation()">
                                <input type="text" class="filter-input" data-col="0" placeholder="Search..." onkeyup="filterHolidays()" />
                            </div>
                        </div>
                    </span>
                    <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309;">
                        <div class="header-cell-container">
                            Branch Location
                            <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'branch')" style="font-size: 0.7rem; color: #b45309; cursor: pointer;"></i>
                            <div id="popup_branch" class="filter-popup" onclick="event.stopPropagation()">
                                <input type="text" class="filter-input" data-col="1" placeholder="Search..." onkeyup="filterHolidays()" />
                            </div>
                        </div>
                    </span>
                    <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; display: flex; justify-content: center;">
                        <div class="header-cell-container" style="justify-content: center;">
                            Duration
                            <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'duration')" style="font-size: 0.7rem; color: #b45309; cursor: pointer;"></i>
                            <div id="popup_duration" class="filter-popup" onclick="event.stopPropagation()">
                                <input type="text" class="filter-input" data-col="2" placeholder="Search..." onkeyup="filterHolidays()" />
                            </div>
                        </div>
                    </span>
                    <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309;">
                        <div class="header-cell-container">
                            Holiday Details
                            <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'details')" style="font-size: 0.7rem; color: #b45309; cursor: pointer;"></i>
                            <div id="popup_details" class="filter-popup" onclick="event.stopPropagation()">
                                <input type="text" class="filter-input" data-col="3" placeholder="Search..." onkeyup="filterHolidays()" />
                            </div>
                        </div>
                    </span>
                    <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; display: flex; justify-content: center;">
                        <div class="header-cell-container" style="justify-content: center;">
                            Type
                            <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'type')" style="font-size: 0.7rem; color: #b45309; cursor: pointer;"></i>
                            <div id="popup_type" class="filter-popup" onclick="event.stopPropagation()">
                                <input type="text" class="filter-input" data-col="4" placeholder="Search..." onkeyup="filterHolidays()" />
                            </div>
                        </div>
                    </span>
                    <span style="font-size: 0.75rem; font-weight: 800; text-transform: uppercase; color: #b45309; display: flex; justify-content: flex-end; position: relative;">
                        <div class="header-cell-container" style="justify-content: flex-end;">
                            Action
                            <i class="fas fa-cog filter-trigger" onclick="toggleCustomizePopup(event)" style="font-size: 0.8rem; color: #b45309; cursor: pointer; margin-left: 5px;"></i>
                            <div id="popup_customize" class="filter-popup" style="left: auto; right: 0; min-width: 200px; padding: 12px; border-radius: 12px; background: white;" onclick="event.stopPropagation()">
                                <div class="dropdown-header-title">Customize Columns</div>
                                <div class="dropdown-checkbox-item">
                                    <input type="checkbox" id="chk_col_0" checked onclick="toggleColVisibility(0, this.checked)" />
                                    <label for="chk_col_0">Date</label>
                                </div>
                                <div class="dropdown-checkbox-item">
                                    <input type="checkbox" id="chk_col_1" checked onclick="toggleColVisibility(1, this.checked)" />
                                    <label for="chk_col_1">Branch Location</label>
                                </div>
                                <div class="dropdown-checkbox-item">
                                    <input type="checkbox" id="chk_col_2" checked onclick="toggleColVisibility(2, this.checked)" />
                                    <label for="chk_col_2">Duration</label>
                                </div>
                                <div class="dropdown-checkbox-item">
                                    <input type="checkbox" id="chk_col_3" checked onclick="toggleColVisibility(3, this.checked)" />
                                    <label for="chk_col_3">Holiday Details</label>
                                </div>
                                <div class="dropdown-checkbox-item">
                                    <input type="checkbox" id="chk_col_4" checked onclick="toggleColVisibility(4, this.checked)" />
                                    <label for="chk_col_4">Type</label>
                                </div>
                            </div>
                        </div>
                    </span>
                </div>

                <div class="holidays-list">
                    <asp:Repeater ID="rptHolidays" runat="server">
                        <ItemTemplate>
                            <div class="holiday-card"
                                style="display: grid; grid-template-columns: 220px 250px 100px 1fr 160px 120px; gap: 20px; padding: 20px 32px; align-items: center; border-bottom: 1px solid #f1f5f9;">
                                <asp:Label ID="lblHolidayDate" runat="server" CssClass="holiday-date"
                                    Text='<%# Eval("DisplayDate") %>'
                                    style="white-space: nowrap; font-weight: 700; color: #1e293b;"></asp:Label>
                                <asp:Label ID="lblHolidayBranch" runat="server" CssClass="holiday-branch"
                                    Text='<%# Eval("BranchNames") %>'></asp:Label>
                                <asp:Label ID="lblHolidayDays" runat="server" CssClass="holiday-days"
                                    style="text-align: center; font-weight: 700;" Text='<%# Eval("DaysText") %>'>
                                </asp:Label>
                                <asp:Label ID="lblHolidayName" runat="server" CssClass="holiday-name"
                                    Text='<%# Eval("Name") %>'></asp:Label>
                                <div style="display: flex; justify-content: center;">
                                    <div class='<%# GetPaidBadgeClass(Eval("IsPaid")) %>'
                                        style="white-space: nowrap; width: fit-content; min-width: 100px; padding: 4px 16px;">
                                        <%# Eval("HolidayType") %>
                                    </div>
                                </div>
                                <div class="holiday-actions"
                                    style="display: flex; justify-content: flex-end; align-items: center; gap: 12px; text-align: right;">
                                    <asp:LinkButton ID="btnEdit" runat="server" CssClass="btn-inline-edit"
                                        CommandName="EditHoliday" CommandArgument='<%# Eval("ID") %>'
                                        Visible='<%# IsHolidayEditable(Eval("EndDate")) %>'><i class="fas fa-edit"></i>
                                        Edit</asp:LinkButton>
                                    <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn-inline-delete"
                                        CommandName="DeleteHoliday" CommandArgument='<%# Eval("ID") %>'
                                        OnClientClick="return confirm('Are you sure you want to delete this holiday?');"
                                        style="color: #ef4444; font-size: 0.85rem; display: flex; align-items: center; gap: 4px; text-decoration: none;">
                                        <i class="fas fa-trash-alt"></i> Delete
                                    </asp:LinkButton>
                                    <asp:Label ID="lblPast" runat="server" CssClass="past-badge" Text="Completed"
                                        Visible='<%# Not IsHolidayEditable(Eval("EndDate")) %>'
                                        style="margin-left: 8px;"></asp:Label>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>

            <asp:Panel ID="pnlAddHolidayModal" runat="server" CssClass="modal-overlay" ClientIDMode="Static">
                <div class="modal-card">
                    <div class="modal-header">
                        <asp:Label ID="lblModalHeader" runat="server" Text="Add New Holiday" ClientIDMode="Static">
                        </asp:Label>
                        <asp:LinkButton ID="btnModalClose" runat="server" CssClass="btn-close"
                            OnClientClick="toggleModal(false); return false;">
                            <i class="fas fa-times"></i>
                        </asp:LinkButton>
                    </div>
                    <div class="modal-body">
                        <asp:HiddenField ID="hfEditHolidayId" runat="server" ClientIDMode="Static" />
                        <asp:HiddenField ID="hfOldName" runat="server" ClientIDMode="Static" />
                        <asp:HiddenField ID="hfOldFrom" runat="server" ClientIDMode="Static" />
                        <asp:HiddenField ID="hfOldTo" runat="server" ClientIDMode="Static" />
                        <div class="form-group">
                            <label class="form-label">Holiday Name</label>
                            <asp:TextBox ID="txtHolidayName" runat="server" CssClass="form-input"
                                placeholder="e.g., Diwali"></asp:TextBox>
                        </div>

                        <div id="branchContainer">
                            <div class="form-group branch-row">
                                <label class="form-label">Allocate To Branch</label>
                                <div style="display: flex; gap: 10px; align-items: center;">
                                    <asp:DropDownList ID="ddlModalBranch" runat="server"
                                        CssClass="form-input branch-select">
                                        <asp:ListItem Text="All Branches" Value="All Branches"></asp:ListItem>
                                        <asp:ListItem Text="Head Office - Coimbatore" Value="Coimbatore (Head office)">
                                        </asp:ListItem>
                                        <asp:ListItem Text="Branch - Chennai" Value="Chennai"></asp:ListItem>
                                        <asp:ListItem Text="Branch - Hyderabad" Value="Hyderabad"></asp:ListItem>
                                        <asp:ListItem Text="Branch - Bengaluru" Value="Bengaluru"></asp:ListItem>
                                    </asp:DropDownList>
                                    <button type="button" class="btn-add-branch" onclick="addBranchRow()"
                                        style="background: #f0f9ff; color: #0369a1; border: 1px solid #bae6fd; padding: 10px; border-radius: 10px; cursor: pointer; transition: all 0.2s;">
                                        <i class="fas fa-plus"></i>
                                    </button>
                                </div>
                            </div>
                        </div>
                        <asp:HiddenField ID="hfSelectedBranches" runat="server" ClientIDMode="Static" />
                        <div class="date-row">
                            <div class="form-group">
                                <label class="form-label">From Date</label>
                                <div class="date-input-wrapper">
                                    <asp:TextBox ID="txtFromDate" runat="server" CssClass="form-input" TextMode="Date">
                                    </asp:TextBox>
                                    <i class="fas fa-calendar-alt"></i>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="form-label">To Date</label>
                                <div class="date-input-wrapper">
                                    <asp:TextBox ID="txtToDate" runat="server" CssClass="form-input" TextMode="Date">
                                    </asp:TextBox>
                                    <i class="fas fa-calendar-alt"></i>
                                </div>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Holiday Type</label>
                            <asp:DropDownList ID="ddlHolidayType" runat="server" CssClass="form-input">
                                <asp:ListItem Text="Paid Holiday" Value="Paid Holiday"></asp:ListItem>
                                <asp:ListItem Text="Unpaid Holiday" Value="Unpaid Holiday"></asp:ListItem>
                                <asp:ListItem Text="Restricted Holiday" Value="Restricted Holiday"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <asp:LinkButton ID="btnCancelModal" runat="server" Text="Cancel" CssClass="btn-cancel"
                            OnClientClick="toggleModal(false); return false;"></asp:LinkButton>
                        <asp:LinkButton ID="btnSaveHoliday" runat="server" CssClass="btn-save"
                            OnClientClick="syncBranches();" OnClick="btnSaveHoliday_Click">
                            <i class="fas fa-check"></i> Save Holiday
                        </asp:LinkButton>
                    </div>
                </div>
            </asp:Panel>

            <script type="text/javascript">
                function toggleModal(show) {
                    var modal = document.getElementById('pnlAddHolidayModal');
                    if (modal) {
                        if (show) modal.classList.add('active');
                        else modal.classList.remove('active');
                    }
                }

                function prepareAdd() {
                    var header = document.getElementById('lblModalHeader');
                    var hfId = document.getElementById('hfEditHolidayId');
                    if (header) header.innerText = "Add New Holiday";
                    if (hfId) hfId.value = "";
                    document.getElementById('hfOldName').value = "";
                    document.getElementById('hfOldFrom').value = "";
                    document.getElementById('hfOldTo').value = "";
                    document.getElementById('hfSelectedBranches').value = "";

                    // Clear inputs
                    document.getElementById('<%= txtHolidayName.ClientID %>').value = "";

                    // Reset branch container to single dropdown
                    var container = document.getElementById('branchContainer');
                    var rows = container.getElementsByClassName('branch-row');
                    while (rows.length > 1) {
                        rows[rows.length - 1].remove();
                    }
                    document.getElementById('<%= ddlModalBranch.ClientID %>').selectedIndex = 0;

                    // Set default dates to today if adding
                    var today = new Date().toISOString().split('T')[0];
                    document.getElementById('<%= txtFromDate.ClientID %>').value = today;
                    document.getElementById('<%= txtToDate.ClientID %>').value = today;

                    // Reset type dropdown
                    document.getElementById('<%= ddlHolidayType.ClientID %>').selectedIndex = 0;
                }

                function addBranchRow() {
                    var container = document.getElementById('branchContainer');
                    var firstRow = container.querySelector('.branch-row');
                    var newRow = firstRow.cloneNode(true);

                    // Remove label if it's not the first one
                    var label = newRow.querySelector('.form-label');
                    if (label) label.remove();

                    // Change plus to minus for new rows
                    var btn = newRow.querySelector('.btn-add-branch');
                    btn.innerHTML = '<i class="fas fa-minus"></i>';
                    btn.classList.remove('btn-add-branch');
                    btn.classList.add('btn-remove-branch');
                    btn.style.color = '#ef4444';
                    btn.style.background = '#fef2f2';
                    btn.style.borderColor = '#fee2e2';
                    btn.onclick = function () { newRow.remove(); };

                    container.appendChild(newRow);
                }

                function setBranchRows(branches) {
                    var container = document.getElementById('branchContainer');
                    // Reset to one row
                    var rows = container.getElementsByClassName('branch-row');
                    while (rows.length > 1) {
                        rows[rows.length - 1].remove();
                    }

                    if (branches && branches.length > 0) {
                        // Set first dropdown
                        var firstSelect = document.querySelector('.branch-select');
                        if (firstSelect) firstSelect.value = branches[0];

                        // Add others
                        for (var i = 1; i < branches.length; i++) {
                            addBranchRowWithVal(branches[i]);
                        }
                    }
                }

                function addBranchRowWithVal(val) {
                    var container = document.getElementById('branchContainer');
                    var firstRow = container.querySelector('.branch-row');
                    var newRow = firstRow.cloneNode(true);
                    var label = newRow.querySelector('.form-label');
                    if (label) label.remove();

                    var select = newRow.querySelector('.branch-select');
                    if (select) select.value = val;

                    var btn = newRow.querySelector('.btn-add-branch');
                    if (btn) {
                        btn.innerHTML = '<i class="fas fa-minus"></i>';
                        btn.classList.remove('btn-add-branch');
                        btn.classList.add('btn-remove-branch');
                        btn.style.color = '#ef4444';
                        btn.style.background = '#fef2f2';
                        btn.style.borderColor = '#fee2e2';
                        btn.onclick = function () { newRow.remove(); };
                    }

                    container.appendChild(newRow);
                }

                function syncBranches() {
                    try {
                        var selects = document.querySelectorAll('.branch-select');
                        var values = [];
                        selects.forEach(function (s) {
                            if (s.value) values.push(s.value);
                        });
                        var hf = document.getElementById('hfSelectedBranches');
                        if (hf) hf.value = values.join(',');
                    } catch (e) {
                        console.error('Error syncing branches:', e);
                    }
                }

                // Column Filter Logic
                function toggleFilterPopup(event, id) {
                    event.stopPropagation();
                    document.querySelectorAll('.filter-popup').forEach(p => {
                        if (p.id !== 'popup_' + id) p.classList.remove('show');
                    });
                    const popup = document.getElementById('popup_' + id);
                    if (popup) {
                        popup.classList.toggle('show');
                        if (popup.classList.contains('show')) {
                            const inp = popup.querySelector('input');
                            if (inp) inp.focus();
                        }
                    }
                }

                function toggleCustomizePopup(event) {
                    event.stopPropagation();
                    document.querySelectorAll('.filter-popup').forEach(p => {
                        if (p.id !== 'popup_customize') p.classList.remove('show');
                    });
                    const popup = document.getElementById('popup_customize');
                    if (popup) popup.classList.toggle('show');
                }

                function filterHolidays() {
                    const filterInputs = [];
                    const headerRow = document.querySelector('.list-header');
                    if (headerRow) {
                        const inputs = headerRow.querySelectorAll('.filter-input');
                        inputs.forEach(input => {
                            const colIndex = parseInt(input.getAttribute('data-col'));
                            const val = input.value.trim().toLowerCase();
                            if (!isNaN(colIndex)) {
                                filterInputs.push({ colIndex: colIndex, value: val });
                            }
                        });
                    }
                    
                    const cards = document.querySelectorAll('.holiday-card');
                    cards.forEach(card => {
                        let show = true;
                        for (let f = 0; f < filterInputs.length; f++) {
                            const filter = filterInputs[f];
                            if (filter.value === "") continue;
                            
                            const colEl = card.children[filter.colIndex];
                            if (colEl) {
                                const text = (colEl.textContent || colEl.innerText || "").trim().toLowerCase();
                                if (text.indexOf(filter.value) === -1) {
                                    show = false;
                                    break;
                                }
                            } else {
                                show = false;
                                break;
                            }
                        }
                        card.style.display = show ? "grid" : "none";
                    });
                }

                // Customize Column State & Visibility Logic
                const TOTAL_COLUMNS = 6;

                function getSavedColState() {
                    const saved = localStorage.getItem('cols_holidays');
                    if (saved) {
                        try { return JSON.parse(saved); } catch (e) {}
                    }
                    return new Array(TOTAL_COLUMNS).fill(true);
                }

                function saveColState(colIndex, isVisible) {
                    const state = getSavedColState();
                    state[colIndex] = isVisible;
                    localStorage.setItem('cols_holidays', JSON.stringify(state));
                }

                function toggleColVisibility(colIndex, isVisible) {
                    saveColState(colIndex, isVisible);
                    applySavedColState();
                }

                function applySavedColState() {
                    const state = getSavedColState();
                    const defaultWidths = ['220px', '250px', '100px', '1fr', '160px', '120px'];
                    const templateParts = [];
                    for (let i = 0; i < defaultWidths.length; i++) {
                        if (state[i]) {
                            templateParts.push(defaultWidths[i]);
                        }
                    }
                    const gridTemplateValue = templateParts.join(' ');

                    const header = document.querySelector('.list-header');
                    if (header) {
                        header.style.gridTemplateColumns = gridTemplateValue;
                        const headerCols = header.children;
                        for (let i = 0; i < headerCols.length; i++) {
                            if (headerCols[i]) {
                                headerCols[i].style.display = state[i] ? "" : "none";
                            }
                        }
                    }

                    const cards = document.querySelectorAll('.holiday-card');
                    cards.forEach(card => {
                        card.style.gridTemplateColumns = gridTemplateValue;
                        const cardCols = card.children;
                        for (let i = 0; i < cardCols.length; i++) {
                            if (cardCols[i]) {
                                cardCols[i].style.display = state[i] ? "" : "none";
                            }
                        }
                    });
                    
                    // Sync checkboxes
                    for (let colIndex = 0; colIndex < 5; colIndex++) {
                        const chk = document.getElementById('chk_col_' + colIndex);
                        if (chk) chk.checked = state[colIndex];
                    }
                }

                window.onclick = function (event) {
                    var modal = document.getElementById('pnlAddHolidayModal');
                    if (event.target == modal) {
                        toggleModal(false);
                    }
                };

                document.addEventListener('click', function(e) {
                    document.querySelectorAll('.filter-popup').forEach(p => {
                        if (!p.contains(e.target) && !e.target.classList.contains('filter-trigger') && !e.target.closest('.filter-trigger')) {
                            p.classList.remove('show');
                        }
                    });
                });

                document.addEventListener('DOMContentLoaded', function() {
                    applySavedColState();
                });

                if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                    var prm = Sys.WebForms.PageRequestManager.getInstance();
                    prm.add_endRequest(function () {
                        applySavedColState();
                    });
                }


            </script>
    </asp:Content>