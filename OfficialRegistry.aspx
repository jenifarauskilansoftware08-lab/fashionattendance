<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="OfficialRegistry.aspx.vb"
    Inherits="AttendanceHRSoftware.OfficialRegistry" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/OfficialRegistry.css">
        <script type="text/javascript">
            const defaultColWidths = {
                mobile: ['2fr', '1.5fr', '1.5fr', '1.8fr', '1.8fr', '1.2fr', '0.8fr'],
                system: ['0.5fr', '0.8fr', '1fr', '1fr', '1.5fr', '1.5fr', '1fr', '1.5fr'],
                laptop: ['2fr', '1.2fr', '1fr', '2.2fr', '1.2fr', '1.2fr', '0.8fr'],
                inventory: ['1.2fr', '1fr', '2.5fr', '1.5fr', '1.5fr', '1fr', '1fr']
            };

            function getVisibleCols(tabType) {
                const totalCols = defaultColWidths[tabType].length;
                let stored = localStorage.getItem('activeCols_' + tabType);
                if (stored) {
                    try {
                        const parsed = JSON.parse(stored);
                        if (parsed && parsed.length === totalCols) {
                            return parsed;
                        }
                    } catch(e) {}
                }
                return new Array(totalCols).fill(true);
            }

            function saveVisibleCols(tabType, activeCols) {
                localStorage.setItem('activeCols_' + tabType, JSON.stringify(activeCols));
            }

            function toggleColVisibility(tabType, colIndex, isVisible) {
                const activeCols = getVisibleCols(tabType);
                activeCols[colIndex] = isVisible;
                saveVisibleCols(tabType, activeCols);
                applyColumnVisibility(tabType);
            }

            function applyColumnVisibility(tabType) {
                const activeCols = getVisibleCols(tabType);
                const widths = defaultColWidths[tabType];
                
                let gridTemplate = "";
                for (let i = 0; i < widths.length; i++) {
                    if (activeCols[i]) {
                        gridTemplate += widths[i] + " ";
                    }
                }
                gridTemplate = gridTemplate.trim();
                if (!gridTemplate) gridTemplate = "none";
                
                for (let i = 0; i < activeCols.length; i++) {
                    const chk = document.getElementById('chk_' + tabType.substring(0, 3) + '_' + i);
                    if (chk) {
                        chk.checked = activeCols[i];
                    }
                }
                
                const headers = document.querySelectorAll('.table-header.' + tabType + '-grid');
                headers.forEach(h => {
                    h.style.setProperty('grid-template-columns', gridTemplate, 'important');
                    const children = Array.from(h.children);
                    children.forEach((child, idx) => {
                        if (activeCols[idx]) {
                            child.style.setProperty('display', 'flex', 'important');
                        } else {
                            child.style.setProperty('display', 'none', 'important');
                        }
                    });
                });
                
                const rows = document.querySelectorAll('.inventory-row[data-type="' + tabType + '"]');
                rows.forEach(row => {
                    row.style.setProperty('grid-template-columns', gridTemplate, 'important');
                    const children = Array.from(row.children);
                    children.forEach((child, idx) => {
                        if (activeCols[idx]) {
                            if (child.classList.contains('user-cell') || child.classList.contains('action-buttons')) {
                                child.style.setProperty('display', 'flex', 'important');
                            } else {
                                child.style.setProperty('display', 'block', 'important');
                            }
                        } else {
                            child.style.setProperty('display', 'none', 'important');
                        }
                    });
                });
            }

            function filterRegistryTable(input, colIndex, tabType) {
                const val = input.value.toLowerCase().trim();
                input.setAttribute('data-query', val);
                
                const tabFilters = document.querySelectorAll('.table-header.' + tabType + '-grid input[type="text"]');
                const rows = document.querySelectorAll('.inventory-row[data-type="' + tabType + '"]');
                
                rows.forEach(row => {
                    let match = true;
                    
                    tabFilters.forEach((filterInput, idx) => {
                        const query = filterInput.value.toLowerCase().trim();
                        if (query) {
                            const cells = Array.from(row.children);
                            if (cells[idx]) {
                                const text = cells[idx].textContent.toLowerCase();
                                if (text.indexOf(query) === -1) {
                                    match = false;
                                }
                            }
                        }
                    });
                    
                    if (match) {
                        row.style.setProperty('display', 'grid', 'important');
                    } else {
                        row.style.setProperty('display', 'none', 'important');
                        const historyPanel = row.nextElementSibling;
                        if (historyPanel && historyPanel.classList.contains('history-details')) {
                            historyPanel.style.setProperty('display', 'none', 'important');
                        }
                    }
                });
            }

            function closeAllDropdowns() {
                const dropdowns = document.querySelectorAll('.filter-dropdown');
                dropdowns.forEach(d => {
                    d.style.display = 'none';
                });
            }

            function toggleFilter(event, dropdownId) {
                event.stopPropagation();
                const dropdown = document.getElementById(dropdownId);
                const wasOpen = dropdown.style.display === 'block';
                closeAllDropdowns();
                if (!wasOpen) {
                    dropdown.style.display = 'block';
                    const input = dropdown.querySelector('input');
                    if (input) input.focus();
                }
            }

            function toggleCustomizeMenu(event, menuId) {
                event.stopPropagation();
                const dropdown = document.getElementById(menuId);
                const wasOpen = dropdown.style.display === 'block';
                closeAllDropdowns();
                if (!wasOpen) {
                    dropdown.style.display = 'block';
                }
            }

            function initAllTabs() {
                applyColumnVisibility('mobile');
                applyColumnVisibility('system');
                applyColumnVisibility('inventory');
                
                document.addEventListener('click', function() {
                    closeAllDropdowns();
                });
            }

            document.addEventListener('DOMContentLoaded', function() {
                initAllTabs();
            });

            if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function() {
                    initAllTabs();
                });
            }
        </script>
    <script type="text/javascript">
                                    function toggleAllSystemCheckboxes(source) {
                                        checkboxes = document.querySelectorAll('.system-checkbox input[type="checkbox"]');
                                        for(var i=0; i<checkboxes.length; i++) {
                                            checkboxes[i].checked = source.checked;
                                        }
                                    }
                                </script>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <style>
            /* Internal CSS override for perfect alignment */
            .filter-bar-wrapper {
                margin-bottom: 30px !important;
                width: 100% !important;
                display: flex !important;
                justify-content: flex-end !important;
                padding-right: 5px !important;
            }

            .system-grid {
                grid-template-columns: 0.5fr 0.8fr 1fr 1fr 1.5fr 1.5fr 1fr 1.5fr !important;
            }

            .btn-action.btn-surrender {
                background: #f1f5f9 !important;
                color: #64748b !important;
                padding: 6px 10px !important;
                border-radius: 6px !important;
            }
            .btn-action.btn-surrender:hover {
                background: #e2e8f0 !important;
                color: #475569 !important;
            }

            .btn-action.btn-transfer {
                background: #faf5ff !important;
                color: #a855f7 !important;
                padding: 6px 10px !important;
                border-radius: 6px !important;
            }
            .btn-action.btn-transfer:hover {
                background: #f3e8ff !important;
                color: #9333ea !important;
            }

            .filter-group {
                display: flex !important;
                flex-direction: row !important;
                align-items: stretch !important;
                gap: 15px !important;
            }

            .filter-card {
                background: white !important;
                padding: 12px 20px !important;
                border-radius: 12px !important;
                border: 1px solid #e2e8f0 !important;
                box-shadow: 0 2px 10px rgba(0, 0, 0, 0.04) !important;
                display: flex !important;
                flex-direction: column !important;
                justify-content: center !important;
                min-width: 180px !important;
                gap: 4px !important;
            }

            .filter-card label {
                font-size: 0.65rem !important;
                font-weight: 800 !important;
                color: #94a3b8 !important;
                text-transform: uppercase !important;
                margin: 0 !important;
                letter-spacing: 0.05em !important;
            }

            .filter-select,
            .filter-input-text {
                border: none !important;
                background: transparent !important;
                padding: 0 !important;
                font-size: 0.9rem !important;
                font-weight: 700 !important;
                color: #1e293b !important;
                outline: none !important;
                width: 100% !important;
                height: auto !important;
            }

            .filter-actions {
                display: flex !important;
                align-items: center !important;
                padding-left: 5px !important;
            }

            /* Stats Dashboard styling */
            .stats-container {
                display: flex;
                gap: 15px;
                margin-top: 12px;
            }

            .stat-badge {
                display: flex;
                align-items: center;
                gap: 8px;
                background: rgba(255, 255, 255, 0.8);
                backdrop-filter: blur(4px);
                padding: 6px 14px;
                border-radius: 8px;
                border: 1px solid #e2e8f0;
                font-size: 0.75rem;
                font-weight: 700;
                color: #64748b;
                box-shadow: 0 1px 3px rgba(0, 0, 0, 0.02);
                transition: all 0.2s ease;
            }

            .stat-badge i {
                font-size: 0.85rem;
            }

            .stat-badge .count-value {
                color: #1e293b;
                font-size: 0.85rem;
                background: #f1f5f9;
                padding: 2px 8px;
                border-radius: 6px;
                margin-left: 4px;
            }

            .stat-badge.mobile i {
                color: #3b82f6;
            }

            .stat-badge.systems i {
                color: #8b5cf6;
            }

            .stat-badge.laptop i {
                color: #10b981;
            }

            .stat-badge.inventory i {
                color: #f59e0b;
            }

            .stat-badge:hover {
                transform: translateY(-2px);
                box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
                border-color: #cbd5e1;
            }

            .btn-timeline-trigger {
                background: #f0f7ff;
                color: #3b82f6;
                padding: 4px 12px;
                border-radius: 20px;
                font-size: 0.75rem;
                font-weight: 700;
                text-transform: uppercase;
                text-decoration: none;
                display: flex;
                align-items: center;
                gap: 6px;
                transition: all 0.2s ease;
                cursor: pointer;
                border: 1px solid #dbeafe;
            }

            .btn-timeline-trigger:hover {
                background: #3b82f6;
                color: white;
                transform: translateY(-1px);
                box-shadow: 0 4px 6px -1px rgba(59, 130, 246, 0.2);
            }

            /* Timeline Styles */
            .timeline-inner-container {
                padding: 10px 5px;
            }

            .timeline-header-label {
                font-size: 0.7rem;
                font-weight: 800;
                color: #64748b;
                letter-spacing: 0.05em;
                margin-bottom: 15px;
                display: block;
            }

            .timeline-scroll-area {
                max-height: 400px;
                overflow-y: auto;
                padding-right: 10px;
            }

            .timeline-item {
                display: flex;
                gap: 15px;
                margin-bottom: 5px;
            }

            .timeline-dot-path {
                display: flex;
                flex-direction: column;
                align-items: center;
                width: 12px;
            }

            .timeline-dot {
                width: 10px;
                height: 10px;
                background: #3b82f6;
                border-radius: 50%;
                border: 2px solid #fff;
                box-shadow: 0 0 0 2px #dbeafe;
                z-index: 2;
            }

            .timeline-path {
                flex-grow: 1;
                width: 2px;
                background: #e2e8f0;
                margin: 4px 0;
                border-radius: 1px;
            }

            .timeline-item:last-child .timeline-path {
                display: none;
            }

            .timeline-content {
                flex-grow: 1;
                padding-bottom: 20px;
            }

            .timeline-meta {
                display: flex;
                justify-content: space-between;
                align-items: flex-start;
                margin-bottom: 4px;
            }

            .timeline-action {
                font-size: 0.75rem;
                font-weight: 700;
                color: #1e293b;
                text-transform: uppercase;
            }

            .timeline-date {
                font-size: 0.65rem;
                color: #94a3b8;
                font-weight: 500;
            }

            .timeline-desc {
                font-size: 0.8rem;
                color: #475569;
                line-height: 1.4;
            }

            .timeline-desc strong {
                color: #3b82f6;
            }
        </style>
        <asp:Panel ID="AppContainer" CssClass="app-container" runat="server">
            <asp:Panel ID="PageHeader" CssClass="page-header" runat="server">
                <div class="header-left">
                    <div>
                        <asp:Label ID="PageTitle" CssClass="page-title" runat="server"></asp:Label>
                        <asp:Label ID="PageSubtitle" CssClass="page-subtitle" runat="server"></asp:Label>

                        <%-- Live Stats Dashboard --%>
                            <div class="stats-container">
                                <asp:HiddenField ID="hfEditingAssetType" runat="server" />
                                <asp:HiddenField ID="hfEditingAssetId" runat="server" />
                                <asp:HiddenField ID="hfActiveHwType" runat="server" Value="Laptop" />
                                <div class="stat-badge mobile">
                                    <i class="fas fa-mobile-alt"></i> MOBILES <asp:Label ID="lblCountMobile"
                                        CssClass="count-value" runat="server" Text="0"></asp:Label>
                                </div>
                                <div class="stat-badge systems">
                                    <i class="fas fa-desktop"></i> SYSTEMS <asp:Label ID="lblCountSystems"
                                        CssClass="count-value" runat="server" Text="0"></asp:Label>
                                </div>

                                <div class="stat-badge inventory">
                                    <i class="fas fa-boxes"></i> INVENTORY <asp:Label ID="lblCountInventory"
                                        CssClass="count-value" runat="server" Text="0"></asp:Label>
                                </div>
                                <div class="stat-badge available" style="background: #ecfdf5; border: 1px solid #d1fae5; color: #065f46;">
                                    <i class="fas fa-check-circle" style="color: #10b981;"></i> STOCK <asp:Label ID="lblCountAvailable"
                                        CssClass="count-value" runat="server" Text="0"></asp:Label>
                                </div>
                                <div class="stat-badge" style="background: #f8fafc; border: 1px solid #e2e8f0; color: #1e293b; padding: 2px 10px; display: flex; align-items: center; gap: 6px;">
                                    <i class="fas fa-filter" style="color: #64748b; font-size: 0.85rem;"></i>
                                    <asp:DropDownList ID="ddlGlobalStatusFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" 
                                        style="border: none; background: transparent; font-size: 0.7rem; font-weight: 800; color: inherit; cursor: pointer; outline: none; padding: 0; text-transform: uppercase;">
                                        <asp:ListItem Text="ALL STATUS" Value=""></asp:ListItem>
                                        <asp:ListItem Text="ACTIVE ONLY" Value="Active"></asp:ListItem>
                                        <asp:ListItem Text="INACTIVE ONLY" Value="Inactive"></asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                                <asp:LinkButton ID="BtnAssignSystem" runat="server" OnClick="BtnBulkAssign_Click" CssClass="stat-badge" style="background: #e0f2fe; border: 1px solid #bae6fd; color: #0284c7; text-decoration: none;">
                                    <i class="fas fa-tasks" style="color: #0ea5e9;"></i> BULK ASSIGN
                                </asp:LinkButton>
                            </div>
                    </div>
                </div>
                <div class="header-right">
                    <div class="controls-container">
                        <div class="search-container">
                            <i class="fas fa-search search-icon"></i>
                            <asp:TextBox ID="SearchInput" CssClass="search-input" placeholder="Search mobile numbers..."
                                runat="server" AutoPostBack="true" OnTextChanged="SearchInput_TextChanged">
                            </asp:TextBox>
                        </div>
                        <asp:LinkButton ID="BtnBulkUpload" CssClass="btn-assign" runat="server" OnClick="BtnBulkUpload_Click" style="background:#0ea5e9; margin-right: 10px; display: inline-flex; align-items: center; gap: 6px;">
                            <i class="fas fa-file-upload"></i> Bulk Upload
                        </asp:LinkButton>
                        <asp:LinkButton ID="BtnBulkAssign" CssClass="btn-assign" runat="server" OnClick="BtnBulkAssign_Click" Visible="false" style="background:#10b981; margin-right: 10px;">
                            <i class="fas fa-tasks"></i> Bulk Assign
                        </asp:LinkButton>
                        <asp:LinkButton ID="BtnAssign" CssClass="btn-assign" runat="server" OnClick="BtnAssign_Click">
                            <i class="fas fa-plus"></i>
                            <asp:Literal ID="BtnAssignText" runat="server"></asp:Literal>
                        </asp:LinkButton>
                    </div>
                </div>
            </asp:Panel>

            <asp:Panel ID="TabNavigation" CssClass="tab-navigation" runat="server">
                <asp:LinkButton ID="TabMobile" CssClass="tab-item active" runat="server" OnClick="Tab_Click"
                    CommandArgument="mobile">
                    <i class="fas fa-mobile-alt"></i> MOBILE
                </asp:LinkButton>
                <asp:LinkButton ID="TabSystems" CssClass="tab-item" runat="server" OnClick="Tab_Click"
                    CommandArgument="systems">
                    <i class="fas fa-laptop"></i> SYSTEMS
                </asp:LinkButton>

                <asp:LinkButton ID="TabInventory" CssClass="tab-item" runat="server" OnClick="Tab_Click"
                    CommandArgument="inventory">
                    <i class="fas fa-boxes"></i> INVENTORY
                </asp:LinkButton>
            </asp:Panel>

            <asp:Panel ID="MainContentPanel" CssClass="main-content-panel" runat="server">
                <%-- Force Horizontal Filter Bar with Inline Styles --%>
                    <div class="filter-bar-wrapper">
                        <div class="filter-group">
                            <div class="filter-card search-card">
                                <label>EMPLOYEE NAME</label>
                                <div class="filter-input-wrapper">
                                    <asp:TextBox ID="txtFilterName" placeholder="Search name..." runat="server"
                                        CssClass="filter-input-text" AutoPostBack="true" OnTextChanged="Filter_Changed">
                                    </asp:TextBox>
                                    <i class="fas fa-search"></i>
                                </div>
                            </div>

                            <div class="filter-card">
                                <label>DESIGNATION</label>
                                <asp:DropDownList ID="ddlFilterDesignation" runat="server" CssClass="filter-select"
                                    AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                                    <asp:ListItem Text="All Designations" Value=""></asp:ListItem>
                                </asp:DropDownList>
                            </div>

                            <div class="filter-card">
                                <label>BRANCH</label>
                                <asp:DropDownList ID="ddlFilterBranch" runat="server" CssClass="filter-select"
                                    AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                                    <asp:ListItem Text="All Branches" Value=""></asp:ListItem>
                                </asp:DropDownList>
                            </div>

                            <div class="filter-card search-card">
                                <label>OFFICIAL NUMBER/ID</label>
                                <div class="filter-input-wrapper">
                                    <asp:TextBox ID="txtFilterNumber" placeholder="Search number..." runat="server"
                                        CssClass="filter-input-text" AutoPostBack="true" OnTextChanged="Filter_Changed">
                                    </asp:TextBox>
                                    <i class="fas fa-search"></i>
                                </div>
                            </div>

                            <div class="filter-actions">
                                <asp:LinkButton ID="BtnResetFilters" runat="server" CssClass="btn-filter-reset"
                                    OnClick="BtnResetFilters_Click" title="Reset Filters">
                                    <i class="fas fa-sync-alt"></i> RESET
                                </asp:LinkButton>
                            </div>
                        </div>
                    </div>

                    <asp:Panel ID="RegistryContainer" CssClass="registry-container" runat="server">

                        <asp:Panel ID="MobileRegistryPanel" runat="server">
                            <div class="table-header mobile-grid">
                                <div id="th_mob_0">
                                    <div class="col-filter-container">
                                        <span>Current User</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterMobUser')"></i>
                                        <div id="filterMobUser" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search user..." onkeyup="filterRegistryTable(this, 0, 'mobile')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_mob_1" style="justify-content: center; text-align: center;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>Designation</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterMobRole')"></i>
                                        <div id="filterMobRole" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search..." onkeyup="filterRegistryTable(this, 1, 'mobile')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_mob_2" style="justify-content: center; text-align: center;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>Branch</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterMobBranch')"></i>
                                        <div id="filterMobBranch" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search branch..." onkeyup="filterRegistryTable(this, 2, 'mobile')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_mob_3" style="justify-content: center; text-align: center;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>Official Number</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterMobNo')"></i>
                                        <div id="filterMobNo" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search number..." onkeyup="filterRegistryTable(this, 3, 'mobile')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_mob_4" style="justify-content: center; text-align: center;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>Handset Details</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterMobHandset')"></i>
                                        <div id="filterMobHandset" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search..." onkeyup="filterRegistryTable(this, 4, 'mobile')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_mob_5" style="justify-content: center; text-align: center;">
                                    <div class="col-filter-container" style="justify-content: center;">
                                        <span>Issued Date</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterMobIssued')"></i>
                                        <div id="filterMobIssued" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search date..." onkeyup="filterRegistryTable(this, 5, 'mobile')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_mob_6" style="display: flex; justify-content: flex-end; align-items: center; width: 100%;">
                                    <div class="col-filter-container" style="justify-content: flex-end;">
                                        <span>Actions</span>
                                        <i class="fas fa-cog filter-trigger" onclick="toggleCustomizeMenu(event, 'customizeMobMenu')"></i>
                                        <div id="customizeMobMenu" class="filter-dropdown pull-right" onclick="event.stopPropagation()">
                                            <div class="dropdown-header-title">Customize Columns</div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_mob_0" checked onclick="toggleColVisibility('mobile', 0, this.checked)" />
                                                <label for="chk_mob_0">Current User</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_mob_1" checked onclick="toggleColVisibility('mobile', 1, this.checked)" />
                                                <label for="chk_mob_1">Designation</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_mob_2" checked onclick="toggleColVisibility('mobile', 2, this.checked)" />
                                                <label for="chk_mob_2">Branch</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_mob_3" checked onclick="toggleColVisibility('mobile', 3, this.checked)" />
                                                <label for="chk_mob_3">Official Number</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_mob_4" checked onclick="toggleColVisibility('mobile', 4, this.checked)" />
                                                <label for="chk_mob_4">Handset Details</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_mob_5" checked onclick="toggleColVisibility('mobile', 5, this.checked)" />
                                                <label for="chk_mob_5">Issued Date</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_mob_6" checked onclick="toggleColVisibility('mobile', 6, this.checked)" />
                                                <label for="chk_mob_6">Actions</label>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <asp:Repeater ID="MobileRegistryRepeater" runat="server"
                                OnItemCommand="RegistryRepeater_ItemCommand">
                                <ItemTemplate>
                                    <div class='<%# "inventory-row mobile-grid " & If(Eval("Status").ToString().Trim().ToLower() = "inactive", "row-inactive", "") %>' data-type="mobile">
                                        <div class="user-cell">
                                            <div class="avatar-wrapper">
                                                <asp:Image ID="UserAvatar"
                                                    ImageUrl='<%# If(String.IsNullOrEmpty(Eval("Avatar").ToString()), "https://ui-avatars.com/api/?name=" & HttpUtility.UrlEncode(Eval("Name").ToString()) & "&background=random", Eval("Avatar")) %>'
                                                    CssClass="user-avatar" runat="server"
                                                    onerror="this.src='https://ui-avatars.com/api/?name=' + encodeURIComponent(this.alt || 'User') + '&background=random';" />
                                                <div class='<%# Eval("StatusDotClass") %>'></div>
                                            </div>
                                            <div class="user-details">
                                                <asp:Label ID="UserName" Text='<%# Eval("Name") %>' CssClass="user-name"
                                                    runat="server"></asp:Label>
                                                <asp:Label ID="UserId" Text='<%# Eval("Id") %>' CssClass="user-id"
                                                    runat="server"></asp:Label>
                                            </div>
                                        </div>
                                        <div style="text-align: center;">
                                            <span class="role-tag <%# GetRoleCssClass(Eval("Designation")) %>"><%#
                                                    Eval("Designation") %></span>
                                        </div>
                                        <div
                                            style="text-align: center; color: #64748b; font-weight: 500; font-size: 0.85rem;">
                                            <%# Eval("Branch") %>
                                        </div>
                                        <div style="text-align: center;">
                                            <asp:Label ID="CellNumber" Text='<%# Eval("Number") %>'
                                                CssClass="cell-number" style="font-weight: 700; color: #1e293b;"
                                                runat="server"></asp:Label>
                                        </div>
                                        <div style="text-align: center;">
                                            <asp:Label ID="CellInfo" Text='<%# Eval("Info") %>' CssClass="cell-info"
                                                runat="server"></asp:Label>
                                        </div>
                                        <div class="cell-date"
                                            style="text-align: center; display: flex !important; justify-content: center !important; gap: 8px !important; align-items: center !important;">
                                            <i class="far fa-calendar-alt"></i>
                                            <asp:Label ID="CellDate" Text='<%# Eval("DateIssued") %>' runat="server">
                                            </asp:Label>
                                        </div>
                                        <div class="action-buttons"
                                            style="justify-content: flex-end !important; padding-right: 15px !important;">
                                            <asp:LinkButton ID="BtnViewMobile" CssClass="btn-action btn-view"
                                                runat="server" CommandName="View" CommandArgument='<%# Eval("AutoId") %>'><i
                                                    class="fas fa-eye"></i></asp:LinkButton>
                                            <asp:LinkButton ID="BtnEditMobile" CssClass="btn-action btn-edit"
                                                runat="server" CommandName="Edit" CommandArgument='<%# Eval("AutoId") %>'><i
                                                    class="fas fa-edit"></i></asp:LinkButton>
                                            <asp:LinkButton ID="BtnDeleteMobile" CssClass="btn-action btn-delete"
                                                runat="server" CommandName="Delete" CommandArgument='<%# Eval("AutoId") %>'>
                                                <i class="fas fa-trash-alt"></i>
                                            </asp:LinkButton>
                                        </div>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                        </asp:Panel>

                        <asp:Panel ID="SystemRegistryPanel" runat="server">
                            <div class="table-header system-grid">
                                <div id="th_sys_chk" style="display: flex; justify-content: center; align-items: center; height: 100%;">
                                    <input type="checkbox" id="chkSelectAllSystem" onclick="toggleAllSystemCheckboxes(this)" style="margin: 0;" />
                                </div>
                                <div id="th_sys_sn">
                                    <div class="col-filter-container">
                                        <span>Serial No</span>
                                    </div>
                                </div>
                                <div id="th_sys_0">
                                    <div class="col-filter-container">
                                        <span>Asset Type</span>
                                    </div>
                                </div>
                                <div id="th_sys_1">
                                    <div class="col-filter-container">
                                        <span>Brand Name</span>
                                    </div>
                                </div>
                                <div id="th_sys_2">
                                    <div class="col-filter-container">
                                        <span>System Number</span>
                                    </div>
                                </div>
                                <div id="th_sys_3">
                                    <div class="col-filter-container">
                                        <span>Current User</span>
                                    </div>
                                </div>
                                <div id="th_sys_4">
                                    <div class="col-filter-container">
                                        <span>Status</span>
                                    </div>
                                </div>
                                <div id="th_sys_5" style="display: flex; justify-content: flex-end; align-items: center; width: 100%; height: 100%;">
                                    <div class="col-filter-container" style="justify-content: flex-end;">
                                        <span>Actions</span>
                                    </div>
                                </div>
                            </div>
                            <asp:Repeater ID="SystemRegistryRepeater" runat="server" OnItemCommand="RegistryRepeater_ItemCommand">
                                <ItemTemplate>
                                    <div class='<%# "inventory-row system-grid " & If(Eval("Status").ToString().Trim().ToLower() = "inactive" Or Eval("Status").ToString().Trim().ToLower() = "scrap", "row-inactive", "") %>' data-type="system">
                                        <div style="display: flex; justify-content: center; align-items: center; height: 100%;">
                                            <asp:CheckBox ID="chkSelect" runat="server" CssClass="system-checkbox" style="margin: 0;" />
                                            <asp:HiddenField ID="hfAssetAutoId" runat="server" Value='<%# Eval("AutoId") %>' />
                                        </div>
                                        <div style="font-weight: 500; color: #64748b; display: flex; align-items: center; padding-left: 10px;">
                                            <%# Eval("SerialNumber") %>
                                        </div>
                                        <div>
                                            <span class="hw-type-badge"><%# Eval("HwType") %></span>
                                        </div>
                                        <div style="font-weight: 600; color: #475569;">
                                            <%# Eval("Brand") %>
                                        </div>
                                        <div class="system-details-col" style="white-space: normal; line-height: 1.4;">
                                            <asp:Label ID="SystemName" Text='<%# Eval("Model") %>' CssClass="user-name" runat="server" style="white-space: normal; display: block;"></asp:Label>
                                        </div>
                                        <div class="user-cell">
                                            <asp:Panel ID="pnlAssignedUser" runat="server" Visible='<%# Not String.IsNullOrEmpty(Eval("Id").ToString()) %>' style="display: flex; align-items: center; gap: 10px;">
                                                <div class="avatar-wrapper">
                                                    <asp:Image ID="UserAvatar" ImageUrl='<%# If(String.IsNullOrEmpty(Eval("Avatar").ToString()), "https://ui-avatars.com/api/?name=" & HttpUtility.UrlEncode(Eval("Name").ToString()) & "&background=random", Eval("Avatar")) %>' AlternateText='<%# Eval("Name") %>' CssClass="user-avatar" runat="server" onerror="this.onerror=null; this.src='https://ui-avatars.com/api/?name=' + encodeURIComponent(this.alt) + '&background=random';" />
                                                    <div class="status-dot"></div>
                                                </div>
                                                <div class="user-details">
                                                    <asp:Label ID="UserName" Text='<%# Eval("Name") %>' CssClass="user-name" runat="server"></asp:Label>
                                                    <asp:Label ID="UserId" Text='<%# Eval("Id") %>' CssClass="user-id" runat="server"></asp:Label>
                                                </div>
                                            </asp:Panel>
                                            <asp:Label ID="lblUnassigned" runat="server" Text="Unassigned" Visible='<%# String.IsNullOrEmpty(Eval("Id").ToString()) %>' style="font-style:italic; color:#94a3b8;"></asp:Label>
                                        </div>
                                        <div style="display: flex; align-items: center;">
                                            <span class='<%# "status-tag " & If(Eval("Status").ToString().ToLower() = "assigned", "status-assigned", If(Eval("Status").ToString().ToLower() = "active", "status-active", If(Eval("Status").ToString().ToLower() = "available", "status-available", "status-inactive"))) %>'>
                                                <%# Eval("Status") %>
                                            </span>
                                        </div>
                                        <div class="action-buttons" style="display: flex; justify-content: flex-end !important; align-items: center; gap: 10px; width: 100%; padding-right: 15px !important;">
                                            <asp:LinkButton ID="BtnReturnSystem" CssClass="btn-action btn-surrender" runat="server" CommandName="ReturnAsset" CommandArgument='<%# Eval("AutoId") %>' Visible='<%# Not String.IsNullOrEmpty(Eval("Id").ToString()) %>' ToolTip="Return Asset"><i class="fas fa-undo"></i></asp:LinkButton>
                                            <asp:LinkButton ID="BtnTransferSystem" CssClass="btn-action btn-transfer" runat="server" CommandName="TransferAsset" CommandArgument='<%# Eval("AutoId") %>' Visible='<%# Not String.IsNullOrEmpty(Eval("Id").ToString()) %>' ToolTip="Transfer Asset"><i class="fas fa-exchange-alt"></i></asp:LinkButton>
                                            <asp:LinkButton ID="BtnEditSystem" CssClass="btn-action btn-edit" runat="server" CommandName="Edit" CommandArgument='<%# Eval("AutoId") %>' ToolTip="Edit Asset"><i class="fas fa-edit"></i></asp:LinkButton>
                                            <asp:LinkButton ID="BtnDeleteSystem" CssClass="btn-action btn-delete" runat="server" CommandName="Delete" CommandArgument='<%# Eval("AutoId") %>' ToolTip="Delete Asset"><i class="fas fa-trash-alt"></i></asp:LinkButton>
                                        </div>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                        </asp:Panel>
                        <asp:Panel ID="InventoryRegistryPanel" runat="server">
                            <div class="table-header inventory-grid">
                                <div id="th_inv_0">
                                    <div class="col-filter-container">
                                        <span>Company ID</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterInvNo')"></i>
                                        <div id="filterInvNo" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search..." onkeyup="filterRegistryTable(this, 0, 'inventory')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_inv_1">
                                    <div class="col-filter-container">
                                        <span>Status</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterInvStatus')"></i>
                                        <div id="filterInvStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search..." onkeyup="filterRegistryTable(this, 1, 'inventory')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_inv_2">
                                    <div class="col-filter-container">
                                        <span>Current User</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterInvUser')"></i>
                                        <div id="filterInvUser" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search..." onkeyup="filterRegistryTable(this, 2, 'inventory')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_inv_3">
                                    <div class="col-filter-container">
                                        <span>Designation</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterInvRole')"></i>
                                        <div id="filterInvRole" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search..." onkeyup="filterRegistryTable(this, 3, 'inventory')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_inv_4">
                                    <div class="col-filter-container">
                                        <span>Branch</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterInvBranch')"></i>
                                        <div id="filterInvBranch" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search..." onkeyup="filterRegistryTable(this, 4, 'inventory')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_inv_5">
                                    <div class="col-filter-container">
                                        <span>Ownership History</span>
                                        <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterInvHistory')"></i>
                                        <div id="filterInvHistory" class="filter-dropdown" onclick="event.stopPropagation()">
                                            <input type="text" placeholder="Search..." onkeyup="filterRegistryTable(this, 5, 'inventory')" />
                                        </div>
                                    </div>
                                </div>
                                <div id="th_inv_6" style="display: flex; justify-content: flex-end; align-items: center; width: 100%;">
                                    <div class="col-filter-container" style="justify-content: flex-end;">
                                        <span>Actions</span>
                                        <i class="fas fa-cog filter-trigger" onclick="toggleCustomizeMenu(event, 'customizeInvMenu')"></i>
                                        <div id="customizeInvMenu" class="filter-dropdown pull-right" onclick="event.stopPropagation()">
                                            <div class="dropdown-header-title">Customize Columns</div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_inv_0" checked onclick="toggleColVisibility('inventory', 0, this.checked)" />
                                                <label for="chk_inv_0">Company ID</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_inv_1" checked onclick="toggleColVisibility('inventory', 1, this.checked)" />
                                                <label for="chk_inv_1">Status</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_inv_2" checked onclick="toggleColVisibility('inventory', 2, this.checked)" />
                                                <label for="chk_inv_2">Current User</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_inv_3" checked onclick="toggleColVisibility('inventory', 3, this.checked)" />
                                                <label for="chk_inv_3">Designation</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_inv_4" checked onclick="toggleColVisibility('inventory', 4, this.checked)" />
                                                <label for="chk_inv_4">Branch</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_inv_5" checked onclick="toggleColVisibility('inventory', 5, this.checked)" />
                                                <label for="chk_inv_5">Ownership History</label>
                                            </div>
                                            <div class="dropdown-checkbox-item">
                                                <input type="checkbox" id="chk_inv_6" checked onclick="toggleColVisibility('inventory', 6, this.checked)" />
                                                <label for="chk_inv_6">Actions</label>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <asp:Repeater ID="InventoryRegistryRepeater" runat="server"
                                OnItemCommand="RegistryRepeater_ItemCommand">
                                <ItemTemplate>
                                    <div class="inventory-row inventory-grid" data-type="inventory"
                                        data-status='<%# Eval("Status") %>' data-number='<%# Eval("Number") %>'
                                        data-name='<%# Eval("CurrentUser") %>' data-role='<%# Eval("Designation") %>'
                                        data-search='<%# Eval("SearchString") %>'>
                                        <asp:Label ID="CellNumber" Text='<%# Eval("Number") %>' CssClass="cell-number"
                                            runat="server"></asp:Label>
                                        <div><span class="status-badge <%# GetStatusCssClass(Eval("Status")) %>"><%#
                                                    Eval("Status") %></span></div>
                                        <asp:Label ID="CellCurrentUser" Text='<%# Eval("CurrentUser") %>'
                                            CssClass='<%# "cell-info " & If(Convert.ToString(Eval("CurrentUser")) = "Unassigned", "italic-color", "") %>'
                                            runat="server"></asp:Label>
                                        <div><span class="role-tag <%# GetRoleCssClass(Eval("Designation")) %>"><%#
                                                    Eval("Designation") %></span></div>
                                        <div style="color: #64748b; font-weight: 500; font-size: 0.85rem;">
                                            <%# Eval("Branch") %>
                                        </div>
                                        <div class="history-toggle-container">
                                            <asp:LinkButton ID="BtnHistory" CssClass="btn-history" runat="server"
                                                CommandName="ToggleHistory" CommandArgument='<%# Eval("Number") %>'><i
                                                    class="fas fa-chevron-down"></i></asp:LinkButton>
                                        </div>
                                        <div class="action-buttons">
                                            <asp:LinkButton ID="BtnViewInventory"
                                                CssClass="btn-action-text btn-view-action" runat="server"
                                                CommandName="View" CommandArgument='<%# Eval("Number") %>'>VIEW
                                            </asp:LinkButton>
                                            <asp:LinkButton ID="BtnAssignAction"
                                                CssClass='<%# "btn-action-text btn-assign-action " & If(Eval("Status").ToString() = "ASSIGNED", "hidden", "") %>'
                                                runat="server" CommandName="AssignInventory"
                                                CommandArgument='<%# Eval("Number") %>'>ASSIGN</asp:LinkButton>
                                            <asp:LinkButton ID="BtnTransferAction"
                                                CssClass='<%# "btn-action-text btn-transfer " & If(Eval("Status").ToString() = "AVAILABLE", "hidden", "") %>'
                                                runat="server" CommandName="Transfer"
                                                CommandArgument='<%# Eval("Number") %>'>TRANSFER</asp:LinkButton>
                                            <asp:LinkButton ID="BtnSurrenderAction"
                                                CssClass='<%# "btn-action-text btn-surrender " & If(Eval("Status").ToString() = "AVAILABLE", "hidden", "") %>'
                                                runat="server" CommandName="Surrender"
                                                CommandArgument='<%# Eval("Number") %>'>SURRENDER</asp:LinkButton>
                                        </div>
                                    </div>
                                    <asp:Panel ID="HistoryDetailsPanel" CssClass="history-details" Visible="false"
                                        runat="server">
                                        <div class="history-card">
                                            <div class="history-indicator"></div>
                                            <div class="history-info"><span class="history-label">EMPLOYEE</span><span
                                                    class="history-value">
                                                    <%# Eval("HistoryEmployee") %>
                                                </span></div>
                                            <div class="history-info"><span class="history-label">ASSIGNED</span><span
                                                    class="history-value">
                                                    <%# Eval("HistoryAssignedDate") %>
                                                </span></div>
                                            <div class="history-info"><span
                                                    class="history-label">SURRENDERED</span><span class="history-value">
                                                    <%# Eval("HistorySurrenderedDate") %>
                                                </span></div>
                                            <div class="history-active-badge">
                                                <%# Eval("HistoryStatus") %>
                                            </div>
                                        </div>
                                    </asp:Panel>
                                </ItemTemplate>
                            </asp:Repeater>
                        </asp:Panel>
                    </asp:Panel>
            </asp:Panel>

            <%-- Assign Asset Modal --%>
                <asp:Panel ID="AssignModal" CssClass="modal-overlay" Visible="false" runat="server">
                    <asp:Panel ID="AssignModalContainer" CssClass="modal-container" runat="server" style="width: 700px; max-width: 95vw; max-height: 90vh; display: flex; flex-direction: column;">
                        <div class="modal-header" style="position: relative; flex-shrink: 0;">
                            <asp:LinkButton ID="CloseAssignModalTop" runat="server" OnClick="CloseModal_Click" 
                                style="position: absolute; right: 20px; top: 20px; color: #94a3b8; font-size: 1.2rem; text-decoration: none; cursor: pointer; z-index: 10;">
                                <i class="fas fa-times"></i>
                            </asp:LinkButton>
                            <div class="header-text">
                                <asp:Label ID="AssignModalTitle" runat="server" Text="Link Official Record"></asp:Label>
                                <div style="display: flex; align-items: center; gap: 15px;">
                                    <p style="margin: 0;">Assign company assets to staff.</p>
                                    <asp:LinkButton ID="lnkTimeline" runat="server" CssClass="btn-timeline-trigger"
                                        OnClick="lnkTimeline_Click" Visible="false">
                                        <i class="fas fa-stream"></i> Time Line
                                    </asp:LinkButton>
                                </div>
                            </div>
                            <div id="pnlModalTabs" class="modal-tabs" runat="server">
                                <asp:LinkButton ID="ModalTabMobile" CssClass="modal-tab active" runat="server"
                                    OnClick="ModalTab_Click" CommandArgument="mobile">MOBILE</asp:LinkButton>
                                <asp:LinkButton ID="ModalTabSystem" CssClass="modal-tab" runat="server"
                                    OnClick="ModalTab_Click" CommandArgument="system">SYSTEM</asp:LinkButton>
                            </div>
                        </div>
        <div class="modal-form" style="overflow-y: auto; flex: 1; min-height: 0;">
                            <asp:Panel ID="EmployeeSelectContainer" runat="server">
                                <div class="form-group">
                                    <asp:Label ID="EmployeeSectionLabel" runat="server" style="font-weight: 800; font-size: 0.75rem; color: #64748b; letter-spacing: 0.05em; margin-bottom: 8px; display: block;">ASSIGN TO EMPLOYEE</asp:Label>
                                    <div class="quick-search-wrapper" id="divQuickSearch" runat="server">
                                        <label style="font-size: 0.65rem; color: #94a3b8; margin-bottom: 4px;">SEARCH EMPLOYEE NAME</label>
                                        <asp:TextBox ID="txtEmployeeQuickSearch" CssClass="form-input" placeholder="Type name and press Enter..." runat="server" AutoPostBack="true" OnTextChanged="txtEmployeeQuickSearch_TextChanged"></asp:TextBox>
                                    </div>
                                    <asp:DropDownList ID="EmployeeSelect" CssClass="form-select" runat="server" style="margin-top: 10px;" AutoPostBack="true" OnSelectedIndexChanged="EmployeeSelect_SelectedIndexChanged">
                                        <asp:ListItem Text="Select Employee..." Value=""></asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                            </asp:Panel>

                            <asp:Panel ID="MobileFields" runat="server">
                                <div class="form-group">
                                    <label>OFFICIAL MOBILE NUMBER</label>
                                    <asp:TextBox ID="MobileNumberInput" placeholder="e.g., FYL-MOBILE-01" CssClass="form-input" runat="server"></asp:TextBox>
                                </div>
                                <div class="form-group" style="margin-top: 1.5rem;">
                                    <label>NUMBER ISSUED DATE</label>
                                    <asp:TextBox ID="MobileDateInput" TextMode="Date" CssClass="form-input" runat="server"></asp:TextBox>
                                </div>
                                <div class="form-group" style="margin-top: 1.5rem;">
                                    <label>HANDSET DETAILS</label>
                                    <asp:TextBox ID="MobileDeviceInput" placeholder="e.g., Samsung A54, Black" CssClass="form-input" runat="server"></asp:TextBox>
                                </div>
                            </asp:Panel>

                            <asp:Panel ID="SystemFields" runat="server">
                                <script>
                                    function promptCustomOption(dropdownId, labelName) {
                                        var newVal = prompt("Enter new " + labelName + ":");
                                        if (newVal && newVal.trim() !== "") {
                                            var ddl = document.getElementById(dropdownId);
                                            var option = document.createElement("option");
                                            option.text = newVal.trim();
                                            option.value = newVal.trim();
                                            ddl.add(option);
                                            ddl.value = newVal.trim();
                                        }
                                        return false;
                                    }
                                </script>
                                <div class="form-row">
                                    <div class="form-group"><label>ASSET TYPE</label>
                                        <div style="display: flex; gap: 8px;">
                                            <asp:DropDownList ID="SystemTypeDropdown" CssClass="form-select" runat="server" style="flex: 1;">
                                                <asp:ListItem Text="Select Type..." Value=""></asp:ListItem>
                                                <asp:ListItem Text="System" Value="System"></asp:ListItem>
                                                <asp:ListItem Text="Laptop" Value="Laptop"></asp:ListItem>
                                                <asp:ListItem Text="Monitor" Value="Monitor"></asp:ListItem>
                                                <asp:ListItem Text="Keyboard" Value="Keyboard"></asp:ListItem>
                                                <asp:ListItem Text="Mouse" Value="Mouse"></asp:ListItem>
                                                <asp:ListItem Text="Others" Value="Others"></asp:ListItem>
                                            </asp:DropDownList>
                                            <button type="button" class="btn-action btn-edit" style="width: 40px; height: 40px; display: flex; align-items: center; justify-content: center; border: 1px solid #e2e8f0; border-radius: 6px; cursor: pointer; background: #f8fafc;" onclick="return promptCustomOption('<%= SystemTypeDropdown.ClientID %>', 'Asset Type');"><i class="fas fa-plus"></i></button>
                                        </div>
                                    </div>
                                    <div class="form-group"><label>BRAND NAME</label>
                                        <div style="display: flex; gap: 8px;">
                                            <asp:DropDownList ID="SystemBrandDropdown" CssClass="form-select" runat="server" style="flex: 1;">
                                                <asp:ListItem Text="Select Brand..." Value=""></asp:ListItem>
                                                <asp:ListItem Text="Dell" Value="Dell"></asp:ListItem>
                                                <asp:ListItem Text="HP" Value="HP"></asp:ListItem>
                                                <asp:ListItem Text="Lenovo" Value="Lenovo"></asp:ListItem>
                                                <asp:ListItem Text="Apple" Value="Apple"></asp:ListItem>
                                                <asp:ListItem Text="Others" Value="Others"></asp:ListItem>
                                            </asp:DropDownList>
                                            <button type="button" class="btn-action btn-edit" style="width: 40px; height: 40px; display: flex; align-items: center; justify-content: center; border: 1px solid #e2e8f0; border-radius: 6px; cursor: pointer; background: #f8fafc;" onclick="return promptCustomOption('<%= SystemBrandDropdown.ClientID %>', 'Brand Name');"><i class="fas fa-plus"></i></button>
                                        </div>
                                    </div>
                                </div>
                                <div class="form-row" style="margin-top: 1.5rem;">
                                    <div class="form-group"><label>SYSTEM NUMBER (MODEL)</label>
                                        <asp:TextBox ID="SystemNumberInput" placeholder="e.g., FYL-PC-101" CssClass="form-input" runat="server"></asp:TextBox>
                                    </div>
                                    <div class="form-group" style="display:none;"><label>SERIAL NO</label>
                                        <asp:TextBox ID="SerialNumberInput" placeholder="e.g., SN12345678" CssClass="form-input" runat="server"></asp:TextBox>
                                    </div>
                                </div>
                                <div class="form-row" style="margin-top: 1.5rem;">
                                    <div class="form-group"><label>STATUS</label>
                                        <asp:DropDownList ID="SystemStatusDropdown" CssClass="form-select" runat="server">
                                            <asp:ListItem Text="Active" Value="Active"></asp:ListItem>
                                            <asp:ListItem Text="Inactive" Value="Inactive"></asp:ListItem>
                                            <asp:ListItem Text="Assigned" Value="Assigned"></asp:ListItem>
                                            <asp:ListItem Text="Repair" Value="Repair"></asp:ListItem>
                                            <asp:ListItem Text="Scrap" Value="Scrap"></asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                </div>
                            </asp:Panel>

                            <asp:Panel ID="BulkAssignFields" runat="server" Visible="false">
                                <div class="form-group" style="margin-bottom: 1.5rem;">
                                    <label>ASSIGNED DATE</label>
                                    <asp:TextBox ID="BulkAssignedDateInput" TextMode="DateTimeLocal" CssClass="form-input" runat="server"></asp:TextBox>
                                </div>
                                <div class="form-group" style="margin-bottom: 1.5rem;">
                                    <label>DESCRIPTION / REMARKS</label>
                                    <asp:TextBox ID="BulkDescriptionInput" placeholder="Enter details..." CssClass="form-input" runat="server" TextMode="MultiLine" Rows="3"></asp:TextBox>
                                </div>
                                <div class="form-group" style="margin-bottom: 1.5rem; background: #f8fafc; padding: 15px; border-radius: 8px; border: 1px solid #e2e8f0;">
                                    <asp:Label ID="lblSelectedAssets" runat="server" style="color: #475569; font-size: 0.9rem; line-height: 1.5;"></asp:Label>
                                </div>
                                <div class="form-group" style="display:none;">
                                    <label>UPLOAD DOCUMENT (OPTIONAL)</label>
                                    <asp:FileUpload ID="BulkUploadCV" CssClass="form-input" runat="server" style="padding: 0.65rem 1rem; line-height: 1.2;" />
                                </div>
                            </asp:Panel>
                            
                            <asp:Panel ID="ReturnFields" runat="server" Visible="false">
                                <div class="form-group" style="margin-bottom: 1.5rem;">
                                    <label>RETURN DATE</label>
                                    <asp:TextBox ID="ReturnDateInput" TextMode="DateTimeLocal" CssClass="form-input" runat="server"></asp:TextBox>
                                </div>
                                <div class="form-group" style="margin-bottom: 1.5rem;">
                                    <label>REMARKS / REASON</label>
                                    <asp:TextBox ID="ReturnRemarksInput" placeholder="Enter reason for return..." CssClass="form-input" runat="server" TextMode="MultiLine" Rows="3"></asp:TextBox>
                                </div>
                            </asp:Panel>
                        </div>
                        <div class="modal-footer" style="flex-shrink: 0;">
                            <asp:LinkButton ID="CloseAssignModal" CssClass="btn-cancel" runat="server"
                                OnClick="CloseModal_Click">Cancel</asp:LinkButton>
                            <asp:Button ID="BtnAssignAsset" CssClass="btn-assign-asset" runat="server"
                                Text="Assign Asset" OnClick="BtnAssignAsset_Click" />
                        </div>
                    </asp:Panel>
                </asp:Panel>

                <%-- Bulk Upload Modal --%>
                <asp:Panel ID="BulkUploadModal" CssClass="modal-overlay" Visible="false" runat="server">
                    <asp:Panel ID="BulkUploadModalContainer" CssClass="modal-container" runat="server" style="width: 550px; max-width: 95vw; max-height: 90vh; display: flex; flex-direction: column;">
                        <div class="modal-header" style="position: relative; flex-shrink: 0; padding: 20px 24px; border-bottom: 1px solid #f1f5f9; background: #fafafa; border-top-left-radius: 16px; border-top-right-radius: 16px;">
                            <asp:LinkButton ID="CloseBulkUploadModalTop" runat="server" OnClick="CloseBulkUploadModal_Click" 
                                style="position: absolute; right: 20px; top: 20px; color: #94a3b8; font-size: 1.2rem; text-decoration: none; cursor: pointer; z-index: 10;">
                                <i class="fas fa-times"></i>
                            </asp:LinkButton>
                            <div class="header-text">
                                <h2 style="margin: 0; font-size: 1.25rem; font-weight: 800; color: #1e293b; display: flex; align-items: center; gap: 8px;">
                                    <i class="fas fa-file-excel" style="color: #10b981;"></i> Bulk Import Assets
                                </h2>
                                <p style="margin: 4px 0 0 0; font-size: 0.85rem; color: #64748b;">
                                    Upload a CSV file to bulk import records.
                                </p>
                            </div>
                        </div>
                        <div class="modal-form" style="overflow-y: auto; flex: 1; padding: 24px; min-height: 0;">
                            <div class="form-group" style="margin-bottom: 20px;">
                                <label style="font-weight: 800; font-size: 0.75rem; color: #64748b; letter-spacing: 0.05em; margin-bottom: 8px; display: block;">SELECT ASSET REGISTRY</label>
                                <asp:DropDownList ID="ddlBulkUploadType" CssClass="form-select" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlBulkUploadType_SelectedIndexChanged" style="width: 100%; padding: 0.65rem 1rem; border: 1px solid #e2e8f0; border-radius: 8px; font-weight: 600; color: #1e293b; background-color: #fff;">
                                    <asp:ListItem Text="Mobile Registry" Value="mobile"></asp:ListItem>
                                    <asp:ListItem Text="Systems Registry" Value="systems"></asp:ListItem>
                                    <asp:ListItem Text="Inventory Registry" Value="inventory"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="form-group" style="margin-bottom: 24px;">
                                <label style="font-weight: 800; font-size: 0.75rem; color: #64748b; letter-spacing: 0.05em; margin-bottom: 8px; display: block;">CHOOSE CSV FILE</label>
                                <div style="position: relative; display: flex; align-items: center; border: 2px dashed #cbd5e1; border-radius: 12px; padding: 20px; background: #f8fafc; transition: border-color 0.2s ease;">
                                    <asp:FileUpload ID="fileCsvUpload" runat="server" style="font-size: 0.9rem; color: #475569; width: 100%; cursor: pointer;" />
                                </div>
                            </div>
                            <div style="background: #eff6ff; padding: 16px; border-radius: 12px; border: 1px solid #dbeafe; font-size: 0.85rem; color: #1e40af; line-height: 1.5;">
                                <div style="display: flex; align-items: center; gap: 8px; font-weight: 700; margin-bottom: 8px;">
                                    <i class="fas fa-info-circle"></i> CSV Header Requirements
                                </div>
                                <div style="background: #ffffff; padding: 10px 12px; border-radius: 8px; font-family: monospace; border: 1px solid #bfdbfe; font-size: 0.8rem; overflow-x: auto; white-space: nowrap; font-weight: 600; color: #0369a1; margin-bottom: 8px;">
                                    <asp:Label ID="lblCsvTemplateFormat" runat="server"></asp:Label>
                                </div>
                                <span style="display: block; font-size: 0.75rem; color: #2563eb; font-weight: 500;">
                                    * File must be a comma-separated values (CSV) file.
                                </span>
                            </div>
                        </div>
                        <div class="modal-footer" style="flex-shrink: 0; padding: 16px 24px; border-top: 1px solid #f1f5f9; background: #fafafa; display: flex; justify-content: flex-end; gap: 12px; border-bottom-left-radius: 16px; border-bottom-right-radius: 16px;">
                            <asp:LinkButton ID="CloseBulkUploadModal" CssClass="btn-cancel" runat="server" OnClick="CloseBulkUploadModal_Click" style="padding: 10px 20px; border-radius: 8px; border: 1px solid #e2e8f0; color: #64748b; text-decoration: none; font-weight: 600; display: inline-block; cursor: pointer; transition: all 0.2s;">Cancel</asp:LinkButton>
                            <asp:Button ID="BtnSubmitBulkUpload" runat="server" Text="Upload & Import" OnClick="BtnSubmitBulkUpload_Click" style="padding: 10px 24px; border-radius: 8px; background: #0ea5e9; border: none; color: white; font-weight: 700; cursor: pointer; box-shadow: 0 4px 6px -1px rgba(14, 165, 233, 0.3); transition: all 0.2s;" />
                        </div>
                    </asp:Panel>
                </asp:Panel>

                <%-- Delete Confirmation Modal --%>
                    <asp:Panel ID="DeleteModal" CssClass="modal-overlay" Visible="false" runat="server">
                        <asp:Panel ID="DeleteModalContainer" CssClass="modal-container delete-modal-override"
                            runat="server">
                            <div class="delete-icon-box"><i class="fas fa-exclamation-triangle"></i></div>
                            <h2 class="delete-modal-title">Confirm Deletion</h2>
                            <p class="delete-modal-text">Are you sure you want to delete this record? This action cannot
                                be undone.</p>
                            <div class="delete-modal-footer">
                                <asp:Button ID="BtnCancelDelete" CssClass="btn-cancel-delete" runat="server"
                                    Text="Cancel" OnClick="CloseModal_Click" />
                                <asp:Button ID="BtnConfirmDelete" CssClass="btn-confirm-delete" runat="server"
                                    Text="Delete Record" OnClick="BtnConfirmDelete_Click" />
                            </div>
                        </asp:Panel>
                    </asp:Panel>

                    <%-- Transfer Asset Modal --%>
                        <asp:Panel ID="TransferModal" CssClass="modal-overlay" Visible="false" runat="server">
                            <asp:Panel ID="TransferModalContainer" CssClass="modal-container" style="width: 550px; max-width: 95%;" runat="server">
                                <div class="modal-header">
                                    <div class="header-text">
                                        <h2>TRANSFER ASSET</h2>
                                        <asp:Label ID="TransferAssetId" runat="server" style="display: none;"></asp:Label>
                                    </div>
                                </div>
                                <div class="modal-form" style="overflow-y: auto; flex: 1; min-height: 0;">
                                    <div class="form-group">
                                        <label>NEW ASSET OWNER</label>
                                        <asp:DropDownList ID="EditTransferRecipient" CssClass="form-select"
                                            runat="server" AutoPostBack="true"
                                            OnSelectedIndexChanged="EditTransferRecipient_SelectedIndexChanged">
                                        </asp:DropDownList>
                                    </div>
                                    <asp:Panel ID="TargetEmployeeCard" CssClass="selected-employee-card" Visible="false"
                                        runat="server">
                                        <asp:Image ID="TargetEmployeeAvatar" CssClass="mobile-user-avatar"
                                            runat="server" />
                                        <div class="mobile-user-info">
                                            <asp:Label ID="TargetEmployeeName" CssClass="mobile-user-name"
                                                runat="server"></asp:Label>
                                            <asp:Label ID="TargetEmployeeRole" CssClass="mobile-user-role"
                                                runat="server"></asp:Label>
                                            <asp:Label ID="TargetEmployeeBranch" runat="server"
                                                style="font-size: 0.75rem; color: #64748b; font-weight: 500;">
                                            </asp:Label>
                                        </div>
                                    </asp:Panel>
                                </div>
                        <div class="modal-footer">
                                    <asp:LinkButton ID="CloseTransferModal" CssClass="btn-cancel" runat="server"
                                        OnClick="CloseModal_Click">Cancel</asp:LinkButton>
                                    <asp:Button ID="BtnConfirmTransfer" CssClass="btn-confirm-transfer" runat="server"
                                        Text="CONFIRM TRANSFER" OnClick="BtnConfirmTransfer_Click" />
                                </div>
                            </asp:Panel>
                        </asp:Panel>

                        <%-- Surrender Asset Modal --%>
                            <asp:Panel ID="SurrenderModal" CssClass="modal-overlay" Visible="false" runat="server">
                                <asp:Panel ID="SurrenderModalContainer"
                                    CssClass="modal-container surrender-modal-override" runat="server">
                                    <div class="surrender-icon-box"><i class="fas fa-undo"></i></div>
                                    <h2 class="surrender-modal-title">Confirm Surrender</h2>
                                    <p class="modal-text">Are you sure you want to surrender this asset? It will be
                                        marked as <strong>AVAILABLE</strong> and returned to the pool.</p>
                                    <div class="modal-footer surrender-modal-footer-override">
                                        <asp:LinkButton ID="CloseSurrenderModal"
                                            CssClass="btn-cancel surrender-cancel-override" runat="server"
                                            OnClick="CloseModal_Click">Cancel</asp:LinkButton>
                                        <asp:Button ID="BtnConfirmSurrender" CssClass="btn-confirm-surrender"
                                            runat="server" Text="Surrender" OnClick="BtnConfirmSurrender_Click" />
                                    </div>
                                </asp:Panel>
                            </asp:Panel>
        </asp:Panel>
    <script type="text/javascript">
                                    function toggleAllSystemCheckboxes(source) {
                                        checkboxes = document.querySelectorAll('.system-checkbox input[type="checkbox"]');
                                        for(var i=0; i<checkboxes.length; i++) {
                                            checkboxes[i].checked = source.checked;
                                        }
                                    }
                                </script>
    </asp:Content>