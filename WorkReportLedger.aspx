<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="WorkReportLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.WorkReportLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <style>
            .report-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 25px;
                background: #fff;
                padding: 20px;
                border-radius: 12px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            }
            @media (max-width: 991px) {
                .report-header {
                    flex-direction: column;
                    align-items: flex-start;
                    gap: 15px;
                }
                .report-header > div {
                    justify-content: flex-start !important;
                }
            }

            .report-title {
                font-size: 1.5rem;
                font-weight: 700;
                color: #1e293b;
                margin: 0;
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .report-title i {
                color: #00a67d;
            }

            .report-grid-container {
                background: #fff;
                padding: 24px;
                border-radius: 12px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            }

            .table-custom {
                width: 100%;
                border-collapse: collapse;
                background: #fff;
            }

            .table-custom th {
                background: #f8fafc;
                padding: 12px 10px;
                text-align: center;
                font-weight: 700;
                color: #475569;
                border: 1px solid #e2e8f0;
                font-size: 0.75rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
            }

            .table-custom td {
                padding: 12px 10px;
                border: 1px solid #f1f5f9;
                color: #1e293b;
                font-weight: 500;
                font-size: 0.85rem;
                text-align: center;
                vertical-align: top;
                word-wrap: break-word;
            }

            /* Alignment Overrides */
            .table-custom th:nth-child(5), .table-custom td:nth-child(5), /* Emp Name */
            .table-custom th:nth-child(8), .table-custom td:nth-child(8), /* Designation */
            .table-custom th:nth-child(9), .table-custom td:nth-child(9), /* Dept */
            .table-custom th:nth-child(10), .table-custom td:nth-child(10) /* Summary */ {
                text-align: left;
            }

            /* Specific Column Widths */
            .table-custom th:nth-child(1) { width: 50px; }  /* S.No */
            .table-custom th:nth-child(2) { width: 80px; }  /* Req No */
            .table-custom th:nth-child(3) { width: 110px; } /* Date */
            .table-custom th:nth-child(4) { width: 100px; } /* Emp No */
            .table-custom th:nth-child(5) { width: 180px; } /* Employee Name */
            .table-custom th:nth-child(6) { width: 100px; } /* Time */
            .table-custom th:nth-child(7) { width: 120px; } /* Branch */
            .table-custom th:nth-child(8) { width: 150px; } /* Designation */
            .table-custom th:nth-child(9) { width: 130px; } /* Dept */
            .table-custom th:nth-child(10) { width: auto; min-width: 350px; } /* Summary */
            .table-custom th:nth-child(11) { width: 130px; } /* Query */
            .table-custom th:nth-child(12) { width: 80px; }  /* Action */

            .table-custom td:nth-child(10) {
                white-space: pre-line;
                line-height: 1.6;
                color: #475569;
                font-size: 0.8rem;
            }

            .table-custom tr:hover td {
                background: #fdfdfd;
            }

            .badge-branch {
                padding: 4px 10px;
                border-radius: 50px;
                font-size: 0.75rem;
                font-weight: 700;
                background: #f1f5f9;
                color: #475569;
            }

            .btn-view-report {
                background-color: #f0fdf4;
                color: #10b981;
                width: 38px;
                height: 38px;
                border-radius: 10px;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                border: none;
                cursor: pointer;
                transition: all 0.2s;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
            }

            .btn-view-report:hover {
                background-color: #10b981;
                color: white;
                transform: scale(1.1);
            }

            .btn-query-send {
                background-color: #fffbeb;
                color: #d97706;
                padding: 6px 12px;
                border-radius: 6px;
                font-size: 0.8rem;
                cursor: pointer;
                border: none;
                display: inline-flex;
                align-items: center;
                gap: 6px;
                transition: all 0.2s;
                font-weight: 600;
            }

            .btn-query-send:hover {
                background-color: #fde68a;
            }

            .btn-query-sent {
                background-color: #f0fdf4;
                color: #166534;
                padding: 6px 12px;
                border-radius: 6px;
                font-size: 0.8rem;
                cursor: default;
                border: none;
                display: inline-flex;
                align-items: center;
                gap: 6px;
                font-weight: 600;
                text-decoration: none !important;
            }

            /* Modal Overlay */
            .modal-overlay {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(15, 23, 42, 0.7);
                backdrop-filter: blur(5px);
                display: flex;
                align-items: center;
                justify-content: center;
                z-index: 1000;
                display: none;
            }

            .modal-overlay.show {
                display: flex;
                animation: fadeIn 0.3s ease;
            }

            @keyframes fadeIn {
                from {
                    opacity: 0;
                }

                to {
                    opacity: 1;
                }
            }

            .modal-card {
                background: #fff;
                width: 550px;
                border-radius: 16px;
                padding: 32px;
                box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1);
                position: relative;
                animation: slideUp 0.3s ease;
                max-height: 90vh;
                overflow-y: auto;
            }

            .modal-card::-webkit-scrollbar {
                width: 6px;
            }

            .modal-card::-webkit-scrollbar-track {
                background: #f1f5f9;
                border-radius: 10px;
            }

            .modal-card::-webkit-scrollbar-thumb {
                background: #cbd5e1;
                border-radius: 10px;
            }

            .modal-card::-webkit-scrollbar-thumb:hover {
                background: #94a3b8;
            }

            @keyframes slideUp {
                from {
                    transform: translateY(20px);
                }

                to {
                    transform: translateY(0);
                }
            }

            .form-title {
                font-size: 1.25rem;
                font-weight: 800;
                color: #1e293b;
                margin-bottom: 24px;
                border-bottom: 2px solid #f1f5f9;
                padding-bottom: 12px;
            }

            .form-row {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 20px;
                margin-bottom: 15px;
            }

            .modal-buttons {
                display: flex;
                justify-content: flex-end;
                gap: 12px;
                margin-top: 25px;
            }

            .btn-modal {
                padding: 10px 24px;
                border-radius: 8px;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.2s;
                border: none;
            }

            .btn-cancel {
                background: #f1f5f9;
                color: #64748b;
            }

            .btn-cancel:hover {
                background: #e2e8f0;
            }

            /* Filter Section Styles */
            .filter-section {
                background: #fff;
                padding: 20px;
                border-radius: 12px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
                margin-bottom: 25px;
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
                gap: 20px;
                align-items: end;
            }

            .filter-group {
                display: flex;
                flex-direction: column;
                gap: 8px;
            }

            .filter-group label {
                font-size: 0.75rem;
                font-weight: 700;
                color: #64748b;
                text-transform: uppercase;
                letter-spacing: 0.05em;
            }

            .filter-control {
                padding: 10px 14px;
                border: 1px solid #e2e8f0;
                border-radius: 8px;
                font-size: 0.9rem;
                color: #1e293b;
                font-weight: 500;
                transition: all 0.2s;
                width: 100%;
            }

            .filter-control:focus {
                outline: none;
                border-color: #00a67d;
                box-shadow: 0 0 0 3px rgba(0, 166, 125, 0.1);
            }

            .btn-filter-apply {
                background: #00a67d;
                color: #fff;
                padding: 10px 24px;
                border-radius: 8px;
                font-weight: 600;
                border: none;
                cursor: pointer;
                transition: all 0.2s;
                height: 42px;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 8px;
            }

            .btn-filter-apply:hover {
                background: #059669;
                transform: translateY(-1px);
            }

            .btn-filter-reset {
                background: #f1f5f9;
                color: #64748b;
                padding: 10px 18px;
                border-radius: 8px;
                font-weight: 600;
                border: none;
                cursor: pointer;
                height: 42px;
            }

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
            }

            .filter-popup.show {
                display: block;
                animation: slideDown 0.2s ease-out;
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
            }

            .filter-input:focus {
                border-color: #10b981;
            }

            .suggestions-list {
                margin-top: 8px;
                max-height: 200px;
                overflow-y: auto;
                border-top: 1px solid #f1f5f9;
                padding-top: 4px;
                background: white; /* Ensure background is solid white */
            }

            .suggestion-item {
                padding: 8px 12px;
                font-size: 0.85rem;
                cursor: pointer;
                border-radius: 6px;
                color: #1e293b !important; /* Force dark text color */
                background: white;
                transition: all 0.2s;
                text-align: left;
                font-weight: 500;
            }

            .suggestion-item:hover {
                background: #f0fdf4 !important;
                color: #10b981 !important;
            }

            .status-pill.status-permission {
                background-color: #4f46e5 !important;
                color: #ffffff !important;
                border: 1px solid #4338ca !important;
            }

            /* Employee Search Suggestions */
            .search-wrapper {
                position: relative;
                width: 100%;
            }

            .search-suggestions {
                position: absolute;
                top: 100%;
                left: 0;
                right: 0;
                background: white;
                border: 1px solid #e2e8f0;
                border-radius: 12px;
                margin-top: 8px;
                box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.1);
                z-index: 1000;
                max-height: 300px;
                overflow-y: auto;
                display: none;
                border: 1px solid #cbd5e1;
            }

            .search-suggestions.show {
                display: block;
                animation: slideDown 0.2s ease-out;
            }

            .suggestion-item {
                padding: 12px 16px;
                cursor: pointer;
                transition: all 0.2s;
                border-bottom: 1px solid #f1f5f9;
                display: flex;
                flex-direction: column;
                gap: 2px;
            }

            .suggestion-item:last-child {
                border-bottom: none;
            }

            .suggestion-item:hover {
                background: #f0fdf4;
            }

            .suggestion-name {
                font-weight: 700;
                color: #1e293b;
                font-size: 0.9rem;
            }

            .suggestion-meta {
                font-size: 0.7rem;
                color: #64748b;
                font-weight: 500;
            }

            .suggestion-item:hover .suggestion-name {
                color: #10b981;
            }

            /* Pager Style */
            .table-custom .pager-style {
                background: #ffffff !important;
                border-top: 1px solid #e2e8f0 !important;
            }
            .table-custom .pager-style td {
                padding: 15px !important;
                border: none !important;
            }
            .custom-pager .pager-btn-arrow {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                width: 36px;
                height: 36px;
                border-radius: 8px;
                border: 1px solid #cbd5e1;
                color: #475569;
                text-decoration: none;
                transition: all 0.2s;
                background: #ffffff;
            }
            .custom-pager .pager-btn-arrow:hover:not([disabled]):not(.aspNetDisabled) {
                background: #f1f5f9;
                border-color: #94a3b8;
                color: #1e293b;
            }
            .custom-pager .pager-btn-arrow[disabled],
            .custom-pager .pager-btn-arrow.aspNetDisabled {
                opacity: 0.4;
                cursor: not-allowed;
                background: #f8fafc;
                pointer-events: none;
            }
            .custom-pager .pager-number-active {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                width: 36px;
                height: 36px;
                border-radius: 8px;
                background: #00a67d;
                color: white;
                font-weight: 700;
                font-size: 0.9rem;
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4">
            <!-- Header Section -->
            <div class="report-header">
                <h1 class="report-title">
                    <i class="fas fa-file-invoice"></i> Work Entry Reports
                </h1>
                <div style="min-width: 0; flex-grow: 1; display: flex; justify-content: flex-end;">
                    <asp:UpdatePanel ID="upStats" runat="server" UpdateMode="Conditional" style="max-width: 100%;">
                    <ContentTemplate>
                    <div class="header-stats" style="display: flex; gap: 15px; overflow-x: auto; padding-bottom: 5px; max-width: 100%;">
                        <asp:LinkButton ID="btnTotalStaff" runat="server" OnClick="btnTotalStaff_Click" style="text-decoration:none; display:block;">
                            <div class="stat-item" style="background: #f8fafc; border: 1px solid #cbd5e1; padding: 8px 16px; border-radius: 12px; text-align: center; min-width: 100px; cursor: pointer; transition: transform 0.2s;">
                                <div style="font-size: 0.65rem; font-weight: 800; color: #475569; text-transform: uppercase;">Total Staff</div>
                                <asp:Label ID="lblTotalStaff" runat="server" Text="0" style="font-size: 1.25rem; font-weight: 800; color: #334155;"></asp:Label>
                            </div>
                        </asp:LinkButton>
                        <asp:LinkButton ID="btnPresents" runat="server" OnClick="btnPresents_Click" style="text-decoration:none; display:block;">
                            <div class="stat-item" style="background: #f0fdf4; border: 1px solid #bbf7d0; padding: 8px 16px; border-radius: 12px; text-align: center; min-width: 100px; cursor: pointer; transition: transform 0.2s;">
                                <div style="font-size: 0.65rem; font-weight: 800; color: #15803d; text-transform: uppercase;">Presents</div>
                                <asp:Label ID="lblPresents" runat="server" Text="0" style="font-size: 1.25rem; font-weight: 800; color: #166534;"></asp:Label>
                            </div>
                        </asp:LinkButton>
                        <asp:LinkButton ID="btnWorkReports" runat="server" OnClick="btnWorkReports_Click" style="text-decoration:none; display:block;">
                            <div class="stat-item" style="background: #f0f9ff; border: 1px solid #bae6fd; padding: 8px 16px; border-radius: 12px; text-align: center; min-width: 140px; cursor: pointer; transition: transform 0.2s;">
                                <div style="font-size: 0.65rem; font-weight: 800; color: #0369a1; text-transform: uppercase;">Work Reports Count</div>
                                <asp:Label ID="lblTodayWorkReports" runat="server" Text="0" style="font-size: 1.25rem; font-weight: 800; color: #075985;"></asp:Label>
                            </div>
                        </asp:LinkButton>
                        <asp:LinkButton ID="btnTotalReports" runat="server" OnClick="btnTotalReports_Click" style="text-decoration:none; display:block;">
                            <div class="stat-item" style="background: #eef2ff; border: 1px solid #c7d2fe; padding: 8px 16px; border-radius: 12px; text-align: center; min-width: 100px; cursor: pointer; transition: transform 0.2s;">
                                <div style="font-size: 0.65rem; font-weight: 800; color: #3730a3; text-transform: uppercase;">Total Reports</div>
                                <asp:Label ID="lblTotalReports" runat="server" Text="0" style="font-size: 1.25rem; font-weight: 800; color: #312e81;"></asp:Label>
                            </div>
                        </asp:LinkButton>
                        <asp:LinkButton ID="btnMissingReports" runat="server" OnClick="btnMissingReports_Click" style="text-decoration:none; display:block;">
                            <div class="stat-item" style="background: #fff1f2; border: 1px solid #fecdd3; padding: 8px 16px; border-radius: 12px; text-align: center; min-width: 100px; cursor: pointer; transition: transform 0.2s;">
                                <div style="font-size: 0.65rem; font-weight: 800; color: #be123c; text-transform: uppercase;">Missing Reports</div>
                                <asp:Label ID="lblMissingReports" runat="server" Text="0" style="font-size: 1.25rem; font-weight: 800; color: #9f1239;"></asp:Label>
                            </div>
                        </asp:LinkButton>
                    </div>
                    </ContentTemplate>
                    </asp:UpdatePanel>
                </div>
            </div>

            <!-- Data Scope Container -->
            <asp:UpdatePanel ID="upMain" runat="server">
                <ContentTemplate>
                    <!-- Filter Section -->
                    <div class="filter-section">
                        <div class="filter-group">
                            <label>From Date</label>
                            <asp:TextBox ID="txtFilterFromDate" runat="server" TextMode="Date" CssClass="filter-control"
                                AutoPostBack="true" OnTextChanged="FilterChanged"></asp:TextBox>
                        </div>
                        <div class="filter-group">
                            <label>To Date</label>
                            <asp:TextBox ID="txtFilterToDate" runat="server" TextMode="Date" CssClass="filter-control"
                                AutoPostBack="true" OnTextChanged="FilterChanged"></asp:TextBox>
                        </div>
                        <div class="filter-group">
                            <label>Branch</label>
                            <asp:DropDownList ID="ddlFilterBranch" runat="server" CssClass="filter-control"
                                AutoPostBack="true" OnSelectedIndexChanged="FilterChanged">
                            </asp:DropDownList>
                        </div>
                        <div class="filter-group">
                            <label>Designation</label>
                            <asp:DropDownList ID="ddlFilterDesignation" runat="server" CssClass="filter-control"
                                AutoPostBack="true" OnSelectedIndexChanged="FilterChanged">
                            </asp:DropDownList>
                        </div>
                        <div class="filter-group">
                            <label>Department</label>
                            <asp:DropDownList ID="ddlFilterDepartment" runat="server" CssClass="filter-control"
                                AutoPostBack="true" OnSelectedIndexChanged="FilterChanged">
                            </asp:DropDownList>
                        </div>
                        <div class="filter-group">
                            <label>Employee Name</label>
                            <div class="search-wrapper">
                                <asp:TextBox ID="txtFilterEmployeeName" runat="server" CssClass="filter-control"
                                    placeholder="Search name..." onkeyup="handleEmployeeSearch(this)" autocomplete="off">
                                </asp:TextBox>
                                <div id="empSuggestions" class="search-suggestions"></div>
                            </div>
                            <asp:HiddenField ID="hfSelectedEmpName" runat="server" OnValueChanged="FilterChanged" />
                        </div>
                        <div style="display: flex; gap: 10px;">
                            <asp:LinkButton ID="btnResetFilters" runat="server" CssClass="btn-filter-reset"
                                OnClick="btnResetFilters_Click">
                                <i class="fas fa-redo"></i> Reset
                            </asp:LinkButton>
                        </div>
                    </div>

                    <!-- Page Size Dropdown (Outside the card, on the right side) -->
                    <div class="d-flex justify-content-end align-items-center gap-2 mb-3">
                        <asp:DropDownList ID="ddlPageSize" runat="server" CssClass="filter-control py-1 px-2" style="width: auto; height: auto; font-size: 0.85rem;" AutoPostBack="True" OnSelectedIndexChanged="ddlPageSize_SelectedIndexChanged">
                            <asp:ListItem Text="5" Value="5"></asp:ListItem>
                            <asp:ListItem Text="10" Value="10" Selected="True"></asp:ListItem>
                            <asp:ListItem Text="25" Value="25"></asp:ListItem>
                            <asp:ListItem Text="50" Value="50"></asp:ListItem>
                            <asp:ListItem Text="100" Value="100"></asp:ListItem>
                        </asp:DropDownList>
                        <span class="text-muted small fw-bold">rows</span>
                    </div>

                    <!-- Grid Section -->
                    <div class="report-grid-container">
                        <div class="table-responsive">
                            <asp:GridView ID="gvWorkReports" runat="server" AutoGenerateColumns="False"
                                CssClass="table-custom" GridLines="None" OnRowCommand="gvWorkReports_RowCommand"
                                AllowPaging="True" PageSize="10" OnPageIndexChanging="gvWorkReports_PageIndexChanging">
                                <PagerSettings Visible="False" />
                                <Columns>
                                    <asp:TemplateField HeaderText="S.No">
                                        <ItemTemplate>
                                            <%# Container.DataItemIndex + 1 %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Req No 
                                                <i class="fas fa-bars" onclick="toggleFilterPopup(event, 'reqno')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_reqno" class="filter-popup">
                                                    <input type="text" class="filter-input" data-col="1" placeholder="Search..." onkeyup="filterGridView()" onclick="event.stopPropagation()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%# Eval("RequestNo") %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                DATE 
                                                <i class="fas fa-bars" onclick="toggleFilterPopup(event, 'date')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_date" class="filter-popup">
                                                    <input type="text" class="filter-input" data-col="2" placeholder="Search date..." onkeyup="filterGridView()" onclick="event.stopPropagation()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%# FormatDate(Eval("EntryDate")) %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Emp No 
                                                <i class="fas fa-bars" onclick="toggleFilterPopup(event, 'empno')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_empno" class="filter-popup">
                                                    <input type="text" class="filter-input" data-col="3" placeholder="Search..." onkeyup="filterGridView()" onclick="event.stopPropagation()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%# Eval("EmployeeNo") %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                EMPLOYEE NAME 
                                                <i class="fas fa-bars" onclick="toggleFilterPopup(event, 'emp')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_emp" class="filter-popup">
                                                    <input type="text" class="filter-input" data-col="4" placeholder="Search..." onkeyup="filterGridView()" onclick="event.stopPropagation()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%# Eval("EmployeeName") %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Time 
                                                <i class="fas fa-bars" onclick="toggleFilterPopup(event, 'time')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_time" class="filter-popup">
                                                    <input type="text" class="filter-input" data-col="5" placeholder="Search..." onkeyup="filterGridView()" onclick="event.stopPropagation()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%# FormatTime(Eval("EntryTime")) %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Branch 
                                                <i class="fas fa-bars" onclick="toggleFilterPopup(event, 'branch')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_branch" class="filter-popup">
                                                    <input type="text" class="filter-input" data-col="6" placeholder="Search..." onkeyup="filterGridView()" onclick="event.stopPropagation()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <span class="badge-branch">
                                                <%# Eval("Branch") %>
                                            </span>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Designation 
                                                <i class="fas fa-bars" onclick="toggleFilterPopup(event, 'designation')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_designation" class="filter-popup">
                                                    <input type="text" class="filter-input" data-col="7" placeholder="Search..." onkeyup="filterGridView()" onclick="event.stopPropagation()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%# Eval("Designation") %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Dept 
                                                <i class="fas fa-bars" onclick="toggleFilterPopup(event, 'dept')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_dept" class="filter-popup">
                                                    <input type="text" class="filter-input" data-col="8" placeholder="Search..." onkeyup="filterGridView()" onclick="event.stopPropagation()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%# Eval("Department") %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Summary 
                                                <i class="fas fa-bars" onclick="toggleFilterPopup(event, 'summary')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_summary" class="filter-popup">
                                                    <input type="text" class="filter-input" data-col="9" placeholder="Search..." onkeyup="filterGridView()" onclick="event.stopPropagation()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%# Eval("Summary") %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Query">
                                        <ItemTemplate>
                                            <asp:LinkButton runat="server"
                                                CssClass='<%# IIf(Eval("Status").ToString() = "Query Raised", "btn-query-sent", "btn-query-send") %>'
                                                CommandName="SendQuery" CommandArgument='<%# Eval("Id") %>'
                                                Enabled='<%# Eval("Status").ToString() <> "Query Raised" %>'>
                                                <i class='<%# IIf(Eval("Status").ToString() = "Query Raised", "fas fa-check-circle", "fas fa-paper-plane") %>'></i>
                                                <%# IIf(Eval("Status").ToString() = "Query Raised", "I sent it", "Query send") %>
                                            </asp:LinkButton>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container" style="justify-content: center; position: relative;">
                                                <span>Action</span>
                                                <i class="fas fa-cog filter-trigger" onclick="toggleCustomizePopup(event)" style="font-size: 0.8rem; color: #94a3b8; cursor: pointer; margin-left: 5px;"></i>
                                                <div id="popup_customize" class="filter-popup" style="left: auto; right: 0; min-width: 200px; padding: 12px; border-radius: 12px; background: white;" onclick="event.stopPropagation()">
                                                    <div class="dropdown-header-title" style="font-size: 0.7rem; font-weight: 800; color: #94a3b8; text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 8px; padding-bottom: 4px; border-bottom: 1px solid #f1f5f9; text-align: left;">Customize Columns</div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_1" checked onclick="toggleColVisibility(1, this.checked)" />
                                                        <label for="chk_col_1" style="cursor: pointer; margin: 0; font-weight: 500;">Req No</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_2" checked onclick="toggleColVisibility(2, this.checked)" />
                                                        <label for="chk_col_2" style="cursor: pointer; margin: 0; font-weight: 500;">Date</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_3" checked onclick="toggleColVisibility(3, this.checked)" />
                                                        <label for="chk_col_3" style="cursor: pointer; margin: 0; font-weight: 500;">Emp No</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_4" checked onclick="toggleColVisibility(4, this.checked)" />
                                                        <label for="chk_col_4" style="cursor: pointer; margin: 0; font-weight: 500;">Employee Name</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_5" checked onclick="toggleColVisibility(5, this.checked)" />
                                                        <label for="chk_col_5" style="cursor: pointer; margin: 0; font-weight: 500;">Time</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_6" checked onclick="toggleColVisibility(6, this.checked)" />
                                                        <label for="chk_col_6" style="cursor: pointer; margin: 0; font-weight: 500;">Branch</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_7" checked onclick="toggleColVisibility(7, this.checked)" />
                                                        <label for="chk_col_7" style="cursor: pointer; margin: 0; font-weight: 500;">Designation</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_8" checked onclick="toggleColVisibility(8, this.checked)" />
                                                        <label for="chk_col_8" style="cursor: pointer; margin: 0; font-weight: 500;">Dept</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_9" checked onclick="toggleColVisibility(9, this.checked)" />
                                                        <label for="chk_col_9" style="cursor: pointer; margin: 0; font-weight: 500;">Summary</label>
                                                    </div>
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <button type="button" class="btn-view-report" title="View Details"
                                                data-date='<%# FormatDate(Eval("EntryDate")) %>'
                                                data-time='<%# FormatTime(Eval("EntryTime")) %>'
                                                data-reqno='<%# Eval("RequestNo") %>'
                                                data-branch='<%# Eval("Branch") %>'
                                                data-dept='<%# Eval("Department") %>'
                                                data-empno='<%# Eval("EmployeeNo") %>'
                                                data-empname='<%# Eval("EmployeeName") %>'
                                                data-summary='<%# HttpUtility.HtmlEncode(Eval("Summary").ToString()) %>'
                                                onclick="openReportModal(this)">
                                                <i class="fas fa-eye"></i>
                                            </button>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                                <EmptyDataTemplate>
                                    <div style="text-align: center; padding: 40px; color: #94a3b8;">
                                        <i class="fas fa-folder-open"
                                            style="font-size: 3rem; display: block; margin-bottom: 20px;"></i>
                                        No staff reports recorded yet.
                                    </div>
                                </EmptyDataTemplate>
                            </asp:GridView>
                        </div>
                        
                        <!-- Custom Pager outside the table, on the right side -->
                        <asp:Panel ID="pnlPager" runat="server" CssClass="d-flex justify-content-end align-items-center mt-3">
                            <div class="custom-pager d-flex align-items-center gap-2">
                                <asp:LinkButton ID="btnPrev" runat="server" OnClick="btnPrev_Click" CssClass="pager-btn-arrow">
                                    <i class="fas fa-chevron-left"></i>
                                </asp:LinkButton>
                                <span class="pager-number-active">
                                    <asp:Label ID="lblPageIndex" runat="server"></asp:Label>
                                </span>
                                <asp:LinkButton ID="btnNext" runat="server" OnClick="btnNext_Click" CssClass="pager-btn-arrow">
                                    <i class="fas fa-chevron-right"></i>
                                </asp:LinkButton>
                            </div>
                        </asp:Panel>
                    </div>
                </ContentTemplate>
            </asp:UpdatePanel>
        </div>

        <!-- View Report Modal -->
        <div id="viewReportModal" class="modal-overlay">
            <div class="modal-card" style="width: 750px;">
                <div class="form-title">
                    <i class="fas fa-eye" style="color: #10b981; margin-right: 8px;"></i> View Work Entry
                </div>

                <div class="form-row" style="margin-bottom: 20px;">
                    <div>
                        <label
                            style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Employee
                            Name</label>
                        <div id="lblViewEmpName"
                            style="font-size: 1rem; font-weight: 600; color: #1e293b; margin-top: 4px;"></div>
                    </div>
                    <div>
                        <label
                            style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Employee
                            No</label>
                        <div id="lblViewEmpNo"
                            style="font-size: 1rem; font-weight: 600; color: #1e293b; margin-top: 4px;"></div>
                    </div>
                </div>

                <div class="form-row" style="margin-bottom: 20px;">
                    <div>
                        <label
                            style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Branch</label>
                        <div id="lblViewBranch"
                            style="font-size: 1rem; font-weight: 600; color: #1e293b; margin-top: 4px;"></div>
                    </div>
                    <div>
                        <label
                            style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Department</label>
                        <div id="lblViewDept"
                            style="font-size: 1rem; font-weight: 600; color: #1e293b; margin-top: 4px;"></div>
                    </div>
                </div>

                <div class="form-row" style="margin-bottom: 20px;">
                    <div>
                        <label
                            style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Date</label>
                        <div id="lblViewDate"
                            style="font-size: 1rem; font-weight: 600; color: #1e293b; margin-top: 4px;"></div>
                    </div>
                    <div>
                        <label
                            style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Time</label>
                        <div id="lblViewTime"
                            style="font-size: 1rem; font-weight: 600; color: #1e293b; margin-top: 4px;"></div>
                    </div>
                </div>

                <div class="form-row" style="margin-bottom: 20px;">
                    <div>
                        <label
                            style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Req
                            No</label>
                        <div id="lblViewReqNo"
                            style="font-size: 1rem; font-weight: 600; color: #10b981; background: #f0fdf4; padding: 6px 10px; border-radius: 6px; display: inline-block; margin-top: 4px;">
                        </div>
                    </div>
                    <div></div>
                </div>

                <div style="margin-bottom: 20px;">
                    <label
                        style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Summary
                        (Transcribed Text)</label>
                    <div id="lblViewSummary"
                        style="font-size: 0.95rem; font-weight: 500; color: #334155; line-height: 1.6; background: #f8fafc; border: 1px solid #e2e8f0; padding: 15px; border-radius: 8px; margin-top: 4px; min-height: 80px;">
                    </div>
                </div>

                <div class="modal-buttons" style="margin-top: 30px;">
                    <button type="button" class="btn-modal btn-cancel" onclick="closeViewReportModal()">Close</button>
                </div>
            </div>
        </div>

        <!-- Stats List Modal -->
        <div id="statsModal" class="modal-overlay">
            <div class="modal-card" style="width: 750px; padding:0; display:flex; flex-direction:column; max-height:80vh;">
                <asp:UpdatePanel ID="upMissing" runat="server" UpdateMode="Conditional">
                    <ContentTemplate>
                        <div id="statsModalHeader" runat="server" style="background: #be123c; padding: 20px 30px; display: flex; justify-content: space-between; align-items: center;">
                            <h2 id="statsModalTitle" runat="server" style="color: #fff; font-size: 1.1rem; font-weight: 800; margin: 0; text-transform: uppercase; letter-spacing: 1px;">
                                <i id="statsModalIcon" runat="server" class="fas fa-exclamation-circle" style="margin-right:8px;"></i> Missing Reports
                            </h2>
                            <button type="button" class="btn-close-modal" onclick="closeStatsModal()" style="background: rgba(255, 255, 255, 0.2); border: none; color: #fff; width: 32px; height: 32px; border-radius: 50%; display: flex; align-items: center; justify-content: center; cursor: pointer; transition: all 0.2s;">
                                <i class="fas fa-times"></i>
                            </button>
                        </div>
                        <div style="padding: 20px 30px; overflow-y: auto; flex:1;">
                            <div id="statsModalDesc" runat="server" style="font-size: 0.85rem; color: #64748b; margin-bottom: 15px; font-weight: 600;">
                                Staff list:
                            </div>
                            <asp:Repeater ID="rptMissingReports" runat="server">
                                <HeaderTemplate>
                                    <table style="width:100%; border-collapse:collapse; font-size:0.85rem;">
                                        <thead>
                                            <tr style="border-bottom: 2px solid #e2e8f0; color: #64748b; text-align: left;">
                                                <th style="padding: 10px; font-weight: 700; white-space: nowrap;">EMP NO</th>
                                                <th style="padding: 10px; font-weight: 700; white-space: nowrap;">NAME</th>
                                                <th style="padding: 10px; font-weight: 700; white-space: nowrap;">DESIGNATION</th>
                                                <th style="padding: 10px; font-weight: 700; white-space: nowrap;">DEPT</th>
                                                <th style="padding: 10px; font-weight: 700; white-space: nowrap;">BRANCH</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <tr style="border-bottom: 1px solid #f1f5f9;">
                                        <td style="padding: 10px; font-weight: 600; color: #475569; white-space: nowrap;"><%# Eval("EmpNo") %></td>
                                        <td style="padding: 10px; font-weight: 600; color: #1e293b; white-space: nowrap;"><%# Eval("Name") %></td>
                                        <td style="padding: 10px; color: #64748b; white-space: nowrap;"><%# Eval("Designation") %></td>
                                        <td style="padding: 10px; color: #64748b; white-space: nowrap;"><%# Eval("Dept") %></td>
                                        <td style="padding: 10px; color: #64748b; white-space: nowrap;"><%# Eval("Branch") %></td>
                                    </tr>
                                </ItemTemplate>
                                <FooterTemplate>
                                        </tbody>
                                    </table>
                                </FooterTemplate>
                            </asp:Repeater>
                            <asp:PlaceHolder ID="phNoMissing" runat="server" Visible="false">
                                <div id="statsEmptyMessage" runat="server" style="text-align:center; padding:30px; color:#10b981; font-weight:700;">
                                    <i id="statsEmptyIcon" runat="server" class="fas fa-check-circle" style="font-size:2rem; margin-bottom:10px; display:block;"></i>
                                    <span id="statsEmptyText" runat="server">All clear!</span>
                                </div>
                            </asp:PlaceHolder>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
        </div>

        <script>
            function showStatsModal() {
                document.getElementById('statsModal').classList.add('show');
            }
            function closeStatsModal() {
                document.getElementById('statsModal').classList.remove('show');
            }

            function openReportModal(btn) {
                viewReportDetails(
                    btn.getAttribute('data-date'),
                    btn.getAttribute('data-time'),
                    btn.getAttribute('data-reqno'),
                    btn.getAttribute('data-branch'),
                    btn.getAttribute('data-dept'),
                    btn.getAttribute('data-empno'),
                    btn.getAttribute('data-empname'),
                    btn.getAttribute('data-summary')
                );
            }

            function viewReportDetails(date, time, reqNo, branch, dept, empNo, empName, summary) {
                document.getElementById('lblViewDate').innerText = date;
                document.getElementById('lblViewTime').innerText = time;
                document.getElementById('lblViewReqNo').innerText = reqNo;
                document.getElementById('lblViewBranch').innerText = branch;
                document.getElementById('lblViewDept').innerText = dept;
                document.getElementById('lblViewEmpNo').innerText = empNo;
                document.getElementById('lblViewEmpName').innerText = empName;
                document.getElementById('lblViewSummary').innerText = summary;

                document.getElementById('viewReportModal').classList.add('show');
            }

            function closeViewReportModal() {
                document.getElementById('viewReportModal').classList.remove('show');
            }

            // Column Filter Logic
            function toggleFilterPopup(event, id) {
                event.stopPropagation();
                // Close all other popups first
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

            function filterGridView() {
                const grid = document.getElementById('<%= gvWorkReports.ClientID %>');
                if (!grid) return;
                
                const rows = grid.getElementsByTagName("tr");
                const headerRow = rows[0];
                if (!headerRow) return;
                
                // Get all inputs and their column indices
                const filterInputs = [];
                const inputs = headerRow.querySelectorAll('.filter-input');
                inputs.forEach(input => {
                    const colIndex = parseInt(input.getAttribute('data-col'));
                    const val = input.value.trim().toLowerCase();
                    if (!isNaN(colIndex)) {
                        filterInputs.push({ colIndex: colIndex, value: val });
                    }
                });
                
                // Filter rows starting from index 1 (skipping header)
                for (let i = 1; i < rows.length; i++) {
                    const row = rows[i];
                    if (row.cells.length === 0 || row.classList.contains('empty-row') || row.querySelector('td[colspan]')) continue;
                    
                    let show = true;
                    for (let f = 0; f < filterInputs.length; f++) {
                        const filter = filterInputs[f];
                        if (filter.value === "") continue;
                        
                        const cell = row.cells[filter.colIndex];
                        if (cell) {
                            const cellText = (cell.textContent || cell.innerText || "").trim().toLowerCase();
                            if (cellText.indexOf(filter.value) === -1) {
                                show = false;
                                break;
                            }
                        } else {
                            show = false;
                            break;
                        }
                    }
                    row.style.display = show ? "" : "none";
                }
            }

            // Customize Column State & Visibility Logic
            const TOTAL_COLUMNS = 12;

            function getSavedColState() {
                const saved = localStorage.getItem('cols_work_report');
                if (saved) {
                    try { return JSON.parse(saved); } catch (e) {}
                }
                return new Array(TOTAL_COLUMNS).fill(true);
            }

            function saveColState(colIndex, isVisible) {
                const state = getSavedColState();
                state[colIndex] = isVisible;
                localStorage.setItem('cols_work_report', JSON.stringify(state));
            }

            function toggleColVisibility(colIndex, isVisible) {
                const grid = document.getElementById('<%= gvWorkReports.ClientID %>');
                if (!grid) return;
                
                const rows = grid.getElementsByTagName("tr");
                for (let i = 0; i < rows.length; i++) {
                    const row = rows[i];
                    if (row.cells.length > colIndex) {
                        row.cells[colIndex].style.display = isVisible ? "" : "none";
                    }
                }
                saveColState(colIndex, isVisible);
            }

            function applySavedColState() {
                const state = getSavedColState();
                const grid = document.getElementById('<%= gvWorkReports.ClientID %>');
                if (!grid) return;
                
                const rows = grid.getElementsByTagName("tr");
                for (let i = 0; i < rows.length; i++) {
                    const row = rows[i];
                    for (let colIndex = 0; colIndex < TOTAL_COLUMNS; colIndex++) {
                        if (row.cells.length > colIndex) {
                            row.cells[colIndex].style.display = state[colIndex] ? "" : "none";
                        }
                    }
                }
                
                // Sync checkbox states in customize menu
                for (let colIndex = 1; colIndex <= 9; colIndex++) {
                    const chk = document.getElementById('chk_col_' + colIndex);
                    if (chk) chk.checked = state[colIndex];
                }
            }

            // Employee Search & Auto-fill Logic
            let searchTimeout;
            function handleEmployeeSearch(input) {
                clearTimeout(searchTimeout);
                const query = input.value.trim();
                const suggestionsBox = document.getElementById('empSuggestions');
                const hf = document.getElementById('<%= hfSelectedEmpName.ClientID %>');

                if (query.length < 1) {
                    suggestionsBox.classList.remove('show');
                    // If the input was cleared, reset the filter and refresh the grid
                    if (hf.value !== "") {
                        hf.value = "";
                        // Also reset other auto-filled filters
                        const ddlBranch = document.getElementById('<%= ddlFilterBranch.ClientID %>');
                        const ddlDesignation = document.getElementById('<%= ddlFilterDesignation.ClientID %>');
                        const ddlDept = document.getElementById('<%= ddlFilterDepartment.ClientID %>');
                        if (ddlBranch) ddlBranch.selectedIndex = 0;
                        if (ddlDesignation) ddlDesignation.selectedIndex = 0;
                        if (ddlDept) ddlDept.selectedIndex = 0;
                        
                        __doPostBack(hf.name, '');
                    }
                    return;
                }

                // Show searching state
                suggestionsBox.innerHTML = '<div style="padding: 12px; color: #94a3b8; font-size: 0.85rem; text-align: center;"><i class="fas fa-spinner fa-spin me-2"></i>Searching...</div>';
                suggestionsBox.classList.add('show');

                searchTimeout = setTimeout(() => {
                    PageMethods.GetEmployeeSuggestions(query, function(employees) {
                        if (employees && employees.length > 0) {
                            suggestionsBox.innerHTML = employees.map(emp => `
                                <div class="suggestion-item" onmousedown="selectEmployee('${emp.Name.replace(/'/g, "\\'")}', '${(emp.Branch || '').replace(/'/g, "\\'")}', '${(emp.Designation || '').replace(/'/g, "\\'")}', '${(emp.Department || '').replace(/'/g, "\\'")}')">
                                    <div class="suggestion-name">${emp.Name}</div>
                                    <div class="suggestion-meta">${emp.Designation || 'Staff'} | ${emp.Branch || 'Main'}</div>
                                </div>
                            `).join('');
                            suggestionsBox.classList.add('show');
                        } else {
                            suggestionsBox.innerHTML = '<div style="padding: 12px; color: #94a3b8; font-size: 0.85rem; text-align: center;">No matches found</div>';
                            suggestionsBox.classList.add('show');
                        }
                    }, function(err) {
                        console.error('Search error:', err);
                    });
                }, 300);
            }

            function selectEmployee(name, branch, designation, dept) {
                const input = document.getElementById('<%= txtFilterEmployeeName.ClientID %>');
                const hf = document.getElementById('<%= hfSelectedEmpName.ClientID %>');
                const ddlBranch = document.getElementById('<%= ddlFilterBranch.ClientID %>');
                const ddlDesignation = document.getElementById('<%= ddlFilterDesignation.ClientID %>');
                const ddlDept = document.getElementById('<%= ddlFilterDepartment.ClientID %>');

                input.value = name;
                hf.value = name;
                
                // Auto-fill other filters
                if (branch && ddlBranch) {
                    const branchLower = branch.toLowerCase();
                    const opt = Array.from(ddlBranch.options).find(o => o.value.toLowerCase() === branchLower || o.text.toLowerCase().includes(branchLower));
                    if (opt) ddlBranch.value = opt.value;
                    else ddlBranch.selectedIndex = 0;
                } else if (ddlBranch) {
                    ddlBranch.selectedIndex = 0;
                }
                
                if (designation && ddlDesignation) {
                    const desigLower = designation.toLowerCase();
                    const opt = Array.from(ddlDesignation.options).find(o => o.value.toLowerCase() === desigLower || o.text.toLowerCase().includes(desigLower));
                    if (opt) ddlDesignation.value = opt.value;
                    else ddlDesignation.selectedIndex = 0;
                }
                
                if (dept && ddlDept) {
                    const deptLower = dept.toLowerCase();
                    const opt = Array.from(ddlDept.options).find(o => o.value.toLowerCase() === deptLower || o.text.toLowerCase().includes(deptLower));
                    if (opt) ddlDept.value = opt.value;
                    else ddlDept.selectedIndex = 0;
                }

                document.getElementById('empSuggestions').classList.remove('show');
                
                // Trigger postback to filter the grid
                __doPostBack(hf.name, '');
            }

            // Close popups when clicking outside
            document.addEventListener('click', function(e) {
                if (!e.target.closest('.search-wrapper')) {
                    const sugg = document.getElementById('empSuggestions');
                    if (sugg) sugg.classList.remove('show');
                }
                document.querySelectorAll('.filter-popup').forEach(p => {
                    if (!p.contains(e.target) && !e.target.classList.contains('filter-trigger') && !e.target.closest('.filter-trigger')) {
                        p.classList.remove('show');
                    }
                });
            });

            document.addEventListener('DOMContentLoaded', function () {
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
