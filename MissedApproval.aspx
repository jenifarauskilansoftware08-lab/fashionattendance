<%@ Page Title="Missed Log Approvals" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false"
    CodeBehind="MissedApproval.aspx.vb" Inherits="AttendanceHRSoftware.MissedApproval" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="MainContent" Runat="Server">
        <script runat="server">
            Public Function GetQueryReason(dataItem As Object) As String
                If dataItem Is Nothing Then Return ""
                Try
                    If TypeOf dataItem Is System.Data.DataRowView Then
                        Dim drv = DirectCast(dataItem, System.Data.DataRowView)
                        If drv.Row.Table.Columns.Contains("QueryReason") Then
                            Return If(IsDBNull(drv("QueryReason")), "", drv("QueryReason").ToString())
                        End If
                    End If
                    Dim prop = dataItem.GetType().GetProperty("QueryReason")
                    If prop IsNot Nothing Then
                        Dim val = prop.GetValue(dataItem, Nothing)
                        Return If(val IsNot Nothing, val.ToString(), "")
                    End If
                Catch
                End Try
                Return ""
            End Function
        </script>
        <style>
            .approval-container {
                padding: 0;
            }

            .approval-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 24px;
            }

            .approval-title {
                font-size: 1.5rem;
                font-weight: 700;
                color: #1e293b;
            }

            .card-table {
                background: #fff;
                border-radius: 12px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
                overflow: hidden;
                border: 1px solid #e2e8f0;
            }

            .table-custom {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
            }

            .table-custom th {
                background: #f8fafc;
                padding: 16px;
                font-size: 0.85rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #64748b;
                font-weight: 600;
                border-bottom: 1px solid #e2e8f0;
            }

            .table-custom td {
                padding: 16px;
                font-size: 0.95rem;
                color: #334155;
                border-bottom: 1px solid #e2e8f0;
                vertical-align: middle;
            }

            .table-custom tbody tr:hover {
                background: #f1f5f9;
            }

            .table-custom tbody tr:last-child td {
                border-bottom: none;
            }

            .emp-cell {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .avatar {
                width: 56px;
                height: 56px;
                border-radius: 50%;
                background: #f1f5f9;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: 700;
                color: #64748b;
                font-size: 1rem;
                overflow: hidden;
                border: 2px solid #fff;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
                flex-shrink: 0;
            }

            .avatar-img {
                width: 100%;
                height: 100%;
                object-fit: cover;
            }

            .emp-name {
                font-weight: 600;
                color: #0f172a;
            }

            .emp-id {
                font-size: 0.8rem;
                color: #64748b;
            }

            .btn-action {
                display: inline-flex;
                align-items: center;
                gap: 4px;
                padding: 4px 10px;
                border-radius: 6px;
                white-space: nowrap;
                flex-shrink: 0;
                font-size: 0.75rem;
                font-weight: 600;
                border: none;
                cursor: pointer;
                transition: all 0.2s;
                text-decoration: none;
            }

            .btn-approve {
                background: #ecfdf5;
                color: #059669;
                border: 1px solid #a7f3d0;
            }

            .btn-approve:hover {
                background: #059669;
                color: white;
                border-color: #059669;
            }

            .btn-reject {
                background: #fef2f2;
                color: #dc2626;
                border: 1px solid #fca5a5;
            }

            .btn-reject:hover {
                background: #dc2626;
                color: white;
                border-color: #dc2626;
            }

            .empty-state {
                padding: 48px 24px;
                text-align: center;
                color: #64748b;
            }

            .empty-state i {
                font-size: 3rem;
                color: #cbd5e1;
                margin-bottom: 16px;
            }

            .status-badge {
                display: inline-flex;
                align-items: center;
                gap: 6px;
                padding: 6px 12px;
                border-radius: 9999px;
                font-size: 0.75rem;
                font-weight: 700;
                text-transform: uppercase;
            }

            .status-pending {
                background: #fef3c7;
                color: #92400e;
            }

            .status-approved {
                background: #dcfce7;
                color: #166534;
            }

            .status-rejected {
                background: #fee2e2;
                color: #991b1b;
            }

            /* Multi-Level Modal Styles */
            .modal-overlay {
                position: fixed;
                inset: 0;
                background: rgba(15, 23, 42, 0.6);
                backdrop-filter: blur(8px);
                z-index: 9999;
                display: none;
                align-items: center;
                justify-content: center;
                padding: 20px;
                opacity: 0;
                transition: opacity 0.3s ease;
            }

            .modal-overlay.show {
                display: flex;
                opacity: 1;
            }

            .modal-content {
                background: rgba(255, 255, 255, 0.95);
                width: 100%;
                max-width: 500px;
                border-radius: 24px;
                box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
                overflow: hidden;
                border: 1px solid rgba(255, 255, 255, 0.3);
                transform: translateY(20px);
                transition: transform 0.3s ease;
            }

            .modal-overlay.show .modal-content {
                transform: translateY(0);
            }

            .summary-card {
                background: #f8fafc;
                border-radius: 16px;
                padding: 20px;
                border: 1px solid #f1f5f9;
                display: flex;
                flex-direction: column;
                gap: 15px;
            }

            .summary-item {
                display: flex;
                flex-direction: column;
                gap: 4px;
            }

            .summary-label {
                font-size: 0.75rem;
                font-weight: 700;
                color: #94a3b8;
                text-transform: uppercase;
                letter-spacing: 0.05em;
            }

            .summary-value {
                font-size: 0.95rem;
                font-weight: 600;
                color: #1e293b;
            }

            .status-banner {
                padding: 15px;
                border-radius: 12px;
                display: flex;
                align-items: center;
                gap: 12px;
                font-weight: 700;
                font-size: 1rem;
            }

            .status-banner-approved {
                background: #dcfce7;
                color: #166534;
            }

            .status-banner-rejected {
                background: #fee2e2;
                color: #991b1b;
            }

            .modal-head {
                padding: 24px;
                background: linear-gradient(135deg, #6366f1, #a855f7);
                color: white;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            .modal-head h3 {
                margin: 0;
                font-size: 1.1rem;
                font-weight: 700;
                letter-spacing: -0.01em;
            }

            .progress-badge {
                background: rgba(255, 255, 255, 0.2);
                padding: 4px 12px;
                border-radius: 99px;
                font-size: 0.75rem;
                font-weight: 700;
                backdrop-filter: blur(4px);
            }

            .modal-body {
                padding: 24px;
                display: flex;
                flex-direction: column;
                gap: 20px;
            }

            .approval-level {
                display: flex;
                align-items: center;
                justify-content: space-between;
                padding: 12px 16px;
                background: #f8fafc;
                border-radius: 16px;
                border: 1px solid #f1f5f9;
                transition: all 0.2s;
            }

            .approval-level:hover {
                background: #fff;
                border-color: #e2e8f0;
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.03);
            }

            .level-info {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .level-avatar {
                width: 52px;
                height: 52px;
                border-radius: 14px;
                display: flex;
                align-items: center;
                justify-content: center;
                color: white;
                font-weight: 700;
                font-size: 0.9rem;
            }

            .level-text {
                display: flex;
                flex-direction: column;
            }

            .level-label {
                font-size: 0.7rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #64748b;
                font-weight: 700;
                margin-bottom: 2px;
            }

            .level-name {
                font-size: 0.95rem;
                color: #1e293b;
                font-weight: 600;
            }

            .level-actions {
                display: flex;
                gap: 8px;
            }

            .btn-mini {
                padding: 6px 12px;
                border-radius: 8px;
                font-size: 0.75rem;
                font-weight: 700;
                border: none;
                cursor: pointer;
                transition: all 0.2s;
            }

            .btn-mini-accept {
                background: #dcfce7;
                color: #15803d;
            }

            .btn-mini-accept:hover {
                background: #15803d;
                color: white;
            }

            .btn-mini-reject {
                background: #fee2e2;
                color: #dc2626;
            }

            .btn-mini-reject:hover {
                background: #dc2626;
                color: white;
            }

            .modal-foot {
                padding: 16px 24px;
                background: #f8fafc;
                display: flex;
                justify-content: flex-end;
                border-top: 1px solid #f1f5f9;
            }

            .btn-mini-disabled {
                background: #f1f5f9;
                color: #94a3b8;
                cursor: not-allowed;
                opacity: 0.6;
            }

            .status-text {
                font-size: 0.75rem;
                font-weight: 500;
                margin-top: 4px;
                display: block;
            }

            .status-approved {
                color: #10b981;
            }

            .status-rejected {
                color: #ef4444;
            }

            .btn-close-modal {
                padding: 8px 20px;
                border-radius: 10px;
                background: white;
                border: 1px solid #e2e8f0;
                color: #64748b;
                font-weight: 600;
                font-size: 0.85rem;
                cursor: pointer;
            }

            /* Responsive Optimizations */
            .table-responsive {
                width: 100%;
                overflow-x: auto;
                -webkit-overflow-scrolling: touch;
                
            }
            
            .table-custom thead {
                position: relative;
                z-index: 50;
            }

            @media (max-width: 768px) {
                .approval-container {
                    padding: 12px;
                }

                .approval-header {
                    flex-direction: column;
                    align-items: flex-start;
                    gap: 15px;
                    margin-bottom: 20px;
                    background: #fff;
                    padding: 20px;
                    border-radius: 12px;
                    box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
                }

                .approval-title {
                    font-size: 1.1rem;
                }

                .table-custom {
                    min-width: 850px;
                    /* Force scroll */
                }

                .table-custom th,
                .table-custom td {
                    padding: 12px 10px;
                    font-size: 0.85rem;
                }

                .emp-name {
                    font-size: 0.9rem;
                }

                .emp-id {
                    font-size: 0.75rem;
                }

                .modal-content {
                    width: 95%;
                    max-width: none;
                    margin: 0;
                    border-radius: 20px;
                }

                .modal-body {
                    padding: 15px;
                    gap: 12px;
                }

                .approval-level {
                    flex-direction: column;
                    align-items: flex-start;
                    gap: 12px;
                    padding: 15px;
                }

                .level-actions {
                    width: 100%;
                    justify-content: flex-end;
                }

                .btn-mini {
                    flex: 1;
                    text-align: center;
                    padding: 8px;
                }
            }

            /* Accordion Styles */
            .history-accordion {
                margin-top: 0;
                border: 1px solid #e2e8f0;
                border-radius: 16px;
                overflow: hidden;
                background: #fff;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
            }

            .accordion-header {
                padding: 20px 24px;
                background: #f8fafc;
                display: flex;
                justify-content: space-between;
                align-items: center;
                cursor: pointer;
                transition: background 0.2s;
                user-select: none;
            }

            .accordion-header:hover {
                background: #f1f5f9;
            }

            .accordion-title-group {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .accordion-title-group i {
                color: #6366f1;
                font-size: 1.1rem;
            }

            .accordion-header h2 {
                margin: 0;
                font-size: 1.1rem;
                font-weight: 700;
                color: #1e293b;
            }

            .accordion-icon {
                transition: transform 0.3s ease;
                color: #94a3b8;
            }

            .history-accordion.open .accordion-icon {
                transform: rotate(180deg);
            }

            .accordion-content {
                display: none;
                border-top: 1px solid #f1f5f9;
            }

            .history-accordion.open .accordion-content {
                display: block;
            }

            .history-accordion.open .accordion-header {
                background: #fff;
            }

            /* Filter Bar Styling */
            .filter-card-custom {
                background: #fff;
                padding: 24px;
                border-radius: 16px;
                border: 1px solid #e2e8f0;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.02);
            }

            .filter-item {
                margin-bottom: 0;
            }

            .filter-item label {
                font-size: 0.7rem;
                font-weight: 800;
                color: #94a3b8;
                text-transform: uppercase;
                margin-bottom: 8px;
                display: block;
                letter-spacing: 0.5px;
            }

            .form-control-custom {
                width: 100%;
                padding: 10px 16px;
                border-radius: 10px;
                border: 1px solid #e2e8f0;
                font-size: 0.9rem;
                color: #1e293b;
                background: #f8fafc;
                transition: all 0.2s;
                height: 45px;
            }

            .form-control-custom:focus {
                border-color: #6366f1;
                outline: none;
                background: #fff;
                box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1);
            }

            .btn-reset-custom {
                height: 45px;
                border-radius: 10px;
                background: #f1f5f9;
                color: #64748b;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: 700;
                font-size: 0.85rem;
                border: none;
                transition: all 0.2s;
            }

            .btn-reset-custom:hover {
                background: #e2e8f0;
                color: #475569;
            }

            /* NEW PRECISION DESIGN SYSTEM GRID CARD FLOW */
            .table-header {
                background: #f8fafc;
                border-bottom: 1px solid #e2e8f0;
                padding: 16px;
                font-size: 0.75rem;
                font-weight: 800;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #475569;
                user-select: none;
            }



            .action-cell {
                display: flex;
                gap: 8px;
                align-items: center;
                justify-content: flex-end;
                width: 100%;
                flex-wrap: wrap;
            }

            .col-filter-container {
                display: flex;
                align-items: center;
                gap: 8px;
                position: relative;
                user-select: none;
                cursor: pointer;
                font-size: 0.75rem;
                font-weight: 800;
                color: #475569;
                text-transform: uppercase;
                letter-spacing: 0.05em;
            }

            .filter-trigger {
                color: #94a3b8;
                cursor: pointer;
                transition: color 0.2s, transform 0.2s;
                font-size: 0.8rem;
            }

            .filter-trigger:hover {
                color: #6366f1;
                transform: scale(1.15);
            }

            .filter-dropdown {
                display: none;
                position: absolute;
                top: calc(100% + 10px);
                left: 0;
                background: white;
                border: 1px solid #e2e8f0;
                border-radius: 12px;
                box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.1);
                padding: 12px;
                z-index: 1000;
                min-width: 180px;
                text-transform: none;
                letter-spacing: normal;
            }

            .filter-dropdown.show {
                display: block;
            }

            .filter-dropdown.pull-right {
                left: auto;
                right: 0;
            }

            .filter-dropdown input[type="text"] {
                width: 100%;
                padding: 6px 10px;
                border: 1px solid #e2e8f0;
                border-radius: 6px;
                font-size: 0.8rem;
                outline: none;
                color: #1e293b;
                font-weight: 500;
            }

            .filter-dropdown input[type="text"]:focus {
                border-color: #6366f1;
                box-shadow: 0 0 0 2px rgba(99, 102, 241, 0.15);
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
            }

            .dropdown-checkbox-item {
                display: flex;
                align-items: center;
                gap: 8px;
                padding: 6px 4px;
                cursor: pointer;
                font-size: 0.8rem;
                color: #334155;
                font-weight: 600;
            }

            .dropdown-checkbox-item input[type="checkbox"] {
                cursor: pointer;
                accent-color: #6366f1;
            }

            .dropdown-checkbox-item label {
                cursor: pointer;
                margin: 0;
            }

            .dropdown-checkbox-item:hover {
                background: #f8fafc;
                border-radius: 4px;
            }
        </style>

        <div class="container-fluid py-4">
            <div class="approval-header" style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px;">
                <div style="display: flex; align-items: center;">
                    <div style="display: flex; align-items: center; gap: 12px;">
                        <a href="RequestsNotification.aspx" style="color: #64748b; text-decoration: none; margin-right: 15px; font-size: 1.4rem; transition: color 0.2s;" onmouseover="this.style.color='#0f172a'" onmouseout="this.style.color='#64748b'" title="Go Back">
                        <i class="fas fa-arrow-left"></i>
                    </a>
                    <h1 class="approval-title" style="margin: 0;">Missed Log Approvals</h1>
                    </div>
                </div>
                
                <div class="d-flex gap-3" style="align-items: stretch;">
                    <div style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 4px 12px;">
                        <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                        <select onchange="changeRowsPerPage('approval', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                            <option value="5">5</option>
                            <option value="10" selected>10</option>
                            <option value="25">25</option>
                            <option value="50">50</option>
                        </select>
                    </div>
                    <div class="header-stats" style="display: flex; gap: 15px;">
                    <div class="stat-item" style="background: #eef2ff; border: 1px solid #c7d2fe; padding: 4px 12px; border-radius: 8px; text-align: center; min-width: 120px;">
                        <div style="font-size: 0.65rem; font-weight: 800; color: #3730a3; text-transform: uppercase;">Total Missed Log Requests</div>
                        <asp:Label ID="lblTotalRequests" runat="server" Text="0" style="font-size: 1.1rem; font-weight: 800; color: #312e81;"></asp:Label>
                    </div>
                </div>
        
                </div>    </div>

            <asp:UpdatePanel ID="upGlobalDateFilters" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="filter-card-custom mb-3" style="padding: 16px 18px;">
                        <div class="row g-3 align-items-end">
                            <div class="col-12 col-md-3">
                                <div class="filter-item">
                                    <label><i class="fas fa-calendar-day me-1"></i> Attendance Date</label>
                                    <asp:TextBox ID="txtGlobalDateFilter" runat="server"
                                        CssClass="form-control-custom" AutoPostBack="true"
                                        OnTextChanged="GlobalDateFilter_Changed"></asp:TextBox>
                                </div>
                            </div>
                            <div class="col-12 col-md-3">
                                <div class="filter-item">
                                    <label><i class="fas fa-calendar-alt me-1"></i> Attendance Month</label>
                                    <asp:TextBox ID="txtGlobalMonthFilter" runat="server"
                                        CssClass="form-control-custom" AutoPostBack="true"
                                        OnTextChanged="GlobalDateFilter_Changed"></asp:TextBox>
                                </div>
                            </div>
                            <div class="col-12 col-md-2">
                                <div class="filter-item">
                                    <asp:LinkButton ID="btnClearGlobalDateFilter" runat="server" CssClass="btn-reset-custom w-100"
                                        OnClick="btnClearGlobalDateFilter_Click">
                                        <i class="fas fa-undo me-2"></i> Reset
                                    </asp:LinkButton>
                                </div>
                            </div>
                        </div>
                    </div>
                </ContentTemplate>
            </asp:UpdatePanel>

            <asp:UpdatePanel ID="upApprovals" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    

                    <asp:Panel ID="tableApprovalWrapper" runat="server" CssClass="card-table" Visible="true">
                        <div class="table-responsive">
                        
                            <table id="tableApproval" class="table-custom">
                                <thead>
                                    <tr class="table-header">
                                        <th id="th_app_0">
                                            <div class="col-filter-container">
                                                <span>Req No</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppReq')"></i>
                                                <div id="filterAppReq" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="0" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_1">
                                            <div class="col-filter-container">
                                                <span>Employee</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppEmp')"></i>
                                                <div id="filterAppEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="1" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_2">
                                            <div class="col-filter-container">
                                                <span>Attendance Date</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppDate')"></i>
                                                <div id="filterAppDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="2" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_3">
                                            <div class="col-filter-container">
                                                <span>In Time</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppIn')"></i>
                                                <div id="filterAppIn" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="3" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_4">
                                            <div class="col-filter-container">
                                                <span>Missed Out</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppOut')"></i>
                                                <div id="filterAppOut" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="4" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_5">
                                            <div class="col-filter-container">
                                                <span>Reason</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppReason')"></i>
                                                <div id="filterAppReason" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="5" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_6">
                                            <div class="col-filter-container">
                                                <span>Requested On</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppReqOn')"></i>
                                                <div id="filterAppReqOn" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="6" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_7" style="text-align: right;">
                                            <div class="col-filter-container" style="justify-content: flex-end;">
                                                <span>Actions</span>
                                                <i class="fas fa-cog filter-trigger" onclick="toggleCustomizeMenu(event, 'customizeAppMenu')"></i>
                                                <div id="customizeAppMenu" class="filter-dropdown pull-right" onclick="event.stopPropagation()">
                                                    <div class="dropdown-header-title">Customize Columns</div>
                                                    <div class="dropdown-checkbox-item">
                                                        <input type="checkbox" id="chk_app_0" checked onclick="toggleColVisibility('approval', 0, this.checked)" />
                                                        <label for="chk_app_0">Req No</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item">
                                                        <input type="checkbox" id="chk_app_1" checked onclick="toggleColVisibility('approval', 1, this.checked)" />
                                                        <label for="chk_app_1">Employee</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item">
                                                        <input type="checkbox" id="chk_app_2" checked onclick="toggleColVisibility('approval', 2, this.checked)" />
                                                        <label for="chk_app_2">Attendance Date</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item">
                                                        <input type="checkbox" id="chk_app_3" checked onclick="toggleColVisibility('approval', 3, this.checked)" />
                                                        <label for="chk_app_3">In Time</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item">
                                                        <input type="checkbox" id="chk_app_4" checked onclick="toggleColVisibility('approval', 4, this.checked)" />
                                                        <label for="chk_app_4">Missed Out</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item">
                                                        <input type="checkbox" id="chk_app_5" checked onclick="toggleColVisibility('approval', 5, this.checked)" />
                                                        <label for="chk_app_5">Reason</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item">
                                                        <input type="checkbox" id="chk_app_6" checked onclick="toggleColVisibility('approval', 6, this.checked)" />
                                                        <label for="chk_app_6">Requested On</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item">
                                                        <input type="checkbox" id="chk_app_7" checked onclick="toggleColVisibility('approval', 7, this.checked)" />
                                                        <label for="chk_app_7">Actions</label>
                                                    </div>
                                                </div>
                                            </div>
                                        </th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rpApprovals" runat="server" OnItemCommand="Repeater_ItemCommand">
                                        <ItemTemplate>
                                            <tr class="approval-row">
                                                <td>
                                                    <strong><%# Eval("RequestNo") %></strong>
                                                </td>
                                                <td>
                                                    <div class="emp-cell">
                                                        <div class="avatar">
                                                            <%# GetAvatarHtml(Eval("PhotoPath"), Eval("EmployeeName")) %>
                                                        </div>
                                                        <div>
                                                            <div class="emp-name"><%# Eval("EmployeeName") %></div>
                                                            <div class="emp-id"><%# Eval("EmployeeId") %> | <%# Eval("Branch") %></div>
                                                        </div>
                                                    </div>
                                                </td>
                                                <td>
                                                    <strong><%# Convert.ToDateTime(Eval("AttendanceDate")).ToString("dd MMM yyyy") %></strong>
                                                </td>
                                                <td>
                                                    <span><%# Eval("CurrentInTime") %></span>
                                                </td>
                                                <td>
                                                    <span style="color:#059669; font-weight:600;"><%# Eval("MissedOutTime") %></span>
                                                </td>
                                                <td>
                                                    <span><%# Eval("Reason") %></span>
                                                </td>
                                                <td>
                                                    <span style="font-size: 0.85rem; color:#64748b;"><%# Eval("RequestDate") %></span>
                                                </td>
                                                <td>
                                                    <div style="display: flex; justify-content: flex-end; align-items: center; gap: 6px; flex-wrap: nowrap !important; width: 100%;">
                                                        <asp:PlaceHolder ID="phButtons" runat="server" Visible='<%# Eval("UserStatus").ToString() = "Pending" %>'>
                                                            <asp:LinkButton ID="btnApproveDirect" runat="server" CssClass="btn-action btn-approve" CommandName="ApproveLog" CommandArgument='<%# Eval("Id") %>'>
                                                                <i class="fas fa-check"></i> Approve
                                                            </asp:LinkButton>
                                                            <asp:LinkButton ID="btnRejectDirect" runat="server" CssClass="btn-action btn-reject" CommandName="RejectLog" CommandArgument='<%# Eval("Id") %>' OnClientClick="return confirm('Are you sure you want to reject this request?');">
                                                                <i class="fas fa-times"></i> Reject
                                                            </asp:LinkButton>
                                                         <asp:LinkButton ID="btnQuery" runat="server" CssClass="btn-action" style="background:#f0f9ff;color:#0369a1;border:1px solid #e0f2fe;font-size:0.8rem;padding:4px 8px;border-radius:6px;text-decoration:none;" OnClientClick='<%# "return openQueryModal(""" & Eval("RequestNo") & """, this);" %>' data-reason='<%# HttpUtility.HtmlEncode(GetQueryReason(Container.DataItem)) %>'><i class="fas fa-question-circle"></i> Query</asp:LinkButton>

                                                            <asp:LinkButton ID="btnDeleteDirect" runat="server" CssClass="btn-action" style="background:#fef2f2; color:#ef4444; border:1px solid #fee2e2;" CommandName="DeleteLog" CommandArgument='<%# Eval("Id") %>' Visible='<%# Convert.ToBoolean(Eval("IsDeletable")) %>' OnClientClick="return confirm('Are you sure you want to delete this request?');">
                                                                <i class="fas fa-trash-alt"></i> Delete
                                                            </asp:LinkButton>
                                                        </asp:PlaceHolder>
                                                        <asp:PlaceHolder ID="phStatus" runat="server" Visible='<%# Eval("UserStatus").ToString() <> "Pending" %>'>
                                                            <div class='status-badge status-<%# Eval("UserStatus").ToString().ToLower() %>'>
                                                                <i class='fas <%# If(Eval("UserStatus").ToString() = "Approved", "fa-check-circle", "fa-times-circle") %>'></i>
                                                                <%# Eval("UserStatus") %>
                                                            </div>
                                                        </asp:PlaceHolder>
                                                    </div>
                                                </td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>


                            <asp:Panel ID="pnlEmptyApprovals" runat="server" Visible="false" style="border-top: 1px solid #f1f5f9; padding: 48px 24px; text-align: center; background: #ffffff;">
                                <i class="fas fa-check-circle" style="font-size: 2.5rem; color: #10b981; margin-bottom: 12px; display: block; text-align: center;"></i>
                                <h3 style="font-size: 1.1rem; font-weight: 700; color: #0f172a; margin: 0 0 4px 0; text-align: center;">All Caught Up!</h3>
                                <p style="font-size: 0.875rem; color: #64748b; margin: 0; text-align: center;">There are no pending missed log entries to approve.</p>
                            </asp:Panel>
                        
</div>

                    </asp:Panel>
                                
                        </div>
                    </asp:Panel>
                </ContentTemplate>
            </asp:UpdatePanel>

            
            
                        <div id="pag_approval_nav" style="display: flex; justify-content: flex-end; align-items: center; margin-top: 10px; margin-bottom: 20px;">
                <div style="display: flex; align-items: center; gap: 16px;">
                    <button onclick="changePage('approval', -1); return false;" id="btnPrev_approval" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #94a3b8; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-left"></i></button>
                    <span id="lblPage_approval" style="font-size: 0.95rem; font-weight: 600; color: #0f172a;">1 of 1</span>
                    <button onclick="changePage('approval', 1); return false;" id="btnNext_approval" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #0f172a; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-right"></i></button>
                </div>
            </div>

            <div style="display: flex; justify-content: flex-end; padding: 0 0 15px 0;">
                <div class="d-flex gap-3" style="align-items: stretch;">
                    <div id="pag_history_rows" style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 4px 12px;">
                        <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                        <select onchange="changeRowsPerPage('history', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                            <option value="5">5</option>
                            <option value="10" selected>10</option>
                            <option value="25">25</option>
                            <option value="50">50</option>
                        </select>
                    </div>
                    <div class="stat-item" style="background: #eef2ff; border: 1px solid #c7d2fe; padding: 4px 12px; border-radius: 8px; text-align: center; min-width: 120px; display: flex; flex-direction: column; justify-content: center;">
                        <div style="font-size: 0.65rem; font-weight: 800; color: #3730a3; text-transform: uppercase;">Total Approved</div>
                        <asp:Label ID="lblHistoryTotalCount" runat="server" Text="0" style="font-size: 1.1rem; font-weight: 800; color: #312e81;"></asp:Label>
                    </div>
                </div>
            </div>

            <!-- Approval History Filters -->
            <div class="filter-card-custom mt-4 mb-3">
                <asp:UpdatePanel ID="upHistoryFilters" runat="server">
                    <ContentTemplate>
                        <div class="row g-3 align-items-end">
                            
                            <div class="col-12 col-md-4">
                                <div class="filter-item">
                                    <label><i class="fas fa-calendar-day me-1"></i> Attendance Date</label>
                                    <asp:TextBox ID="txtDateFilter" runat="server"
                                        CssClass="form-control-custom" AutoPostBack="true"
                                        OnTextChanged="FilterHistory_Changed"></asp:TextBox>
                                </div>
                            </div>
                            <div class="col-12 col-md-4">
                                <div class="filter-item">
                                    <label><i class="fas fa-calendar-alt me-1"></i> Month</label>
                                    <asp:TextBox ID="txtHistoryMonthFilter" runat="server"
                                        CssClass="form-control-custom" AutoPostBack="true"
                                        OnTextChanged="FilterHistory_Changed"></asp:TextBox>
                                </div>
                            </div>
                            
                            <div class="col-12 col-md-2">
                                <div class="filter-item">
                                    <asp:LinkButton ID="btnClearFilter" runat="server" CssClass="btn-reset-custom w-100"
                                        OnClick="btnClearFilter_Click">
                                        <i class="fas fa-undo me-2"></i> Reset
                                    </asp:LinkButton>
                                </div>
                            </div>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
            <div class="history-accordion" id="historyAccordion" style="border-radius: 16px; margin-top: 0;">
                <div class="accordion-header" onclick="toggleHistory()">
                    <div class="accordion-title-group">
                        <i class="fas fa-history"></i>
                        <h2>Approval History</h2>
                    </div>
                    
                    <i class="fas fa-chevron-down accordion-icon"></i>
                </div>
                <div class="accordion-content">
                    
                    <div class="card-table" style="border: none; box-shadow: none; border-radius: 0;">
                        <asp:UpdatePanel ID="upHistory" runat="server" UpdateMode="Conditional">
                            <Triggers>                                <asp:AsyncPostBackTrigger ControlID="txtDateFilter" EventName="TextChanged" />
                                <asp:AsyncPostBackTrigger ControlID="txtHistoryMonthFilter" EventName="TextChanged" />                                <asp:AsyncPostBackTrigger ControlID="btnClearFilter" EventName="Click" />
                            </Triggers>
                            <ContentTemplate>
                                <asp:Panel ID="pnlEmptyHistory" runat="server" CssClass="empty-state" Visible="false">
                                    <i class="fas fa-history"></i>
                                    <h3>No History Yet</h3>
                                    <p>Your processed requests will appear here once you approve or reject them.</p>
                                </asp:Panel>

                                <asp:Panel ID="tableHistoryWrapper" runat="server" Visible="true">
                                    <div class="table-responsive">
                                     
                                         <table id="tableHistory" class="table-custom">
                                             <asp:Repeater ID="rpApprovalHistory" runat="server" OnItemCommand="Repeater_ItemCommand">
                                                 <HeaderTemplate>
                                                     <thead>
                                                         <tr class="table-header">
                                                             <th id="th_his_0">
                                                                 <div class="col-filter-container">
                                                                     <span>Req No</span>
                                                                     <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHisReq')"></i>
                                                                     <div id="filterHisReq" class="filter-dropdown" onclick="event.stopPropagation()">
                                                                         <input type="text" data-col="0" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" />
                                                                     </div>
                                                                 </div>
                                                             </th>
                                                             <th id="th_his_1">
                                                                 <div class="col-filter-container">
                                                                     <span>Employee</span>
                                                                     <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHisEmp')"></i>
                                                                     <div id="filterHisEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                                                         <input type="text" data-col="1" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" />
                                                                     </div>
                                                                 </div>
                                                             </th>
                                                             <th id="th_his_2">
                                                                 <div class="col-filter-container">
                                                                     <span>Attendance Date</span>
                                                                     <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHisDate')"></i>
                                                                     <div id="filterHisDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                                                         <input type="text" data-col="2" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" />
                                                                     </div>
                                                                 </div>
                                                             </th>
                                                             <th id="th_his_3">
                                                                 <div class="col-filter-container">
                                                                     <span>In Time</span>
                                                                     <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHisIn')"></i>
                                                                     <div id="filterHisIn" class="filter-dropdown" onclick="event.stopPropagation()">
                                                                         <input type="text" data-col="3" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" />
                                                                     </div>
                                                                 </div>
                                                             </th>
                                                             <th id="th_his_4">
                                                                 <div class="col-filter-container">
                                                                     <span>Missed Out</span>
                                                                     <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHisOut')"></i>
                                                                     <div id="filterHisOut" class="filter-dropdown" onclick="event.stopPropagation()">
                                                                         <input type="text" data-col="4" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" />
                                                                     </div>
                                                                 </div>
                                                             </th>
                                                             <th id="th_his_5">
                                                                 <div class="col-filter-container">
                                                                     <span>Reason</span>
                                                                     <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHisReason')"></i>
                                                                     <div id="filterHisReason" class="filter-dropdown" onclick="event.stopPropagation()">
                                                                         <input type="text" data-col="5" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" />
                                                                     </div>
                                                                 </div>
                                                             </th>
                                                             <th id="th_his_6">
                                                                 <div class="col-filter-container">
                                                                     <span>Requested On</span>
                                                                     <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHisReqOn')"></i>
                                                                     <div id="filterHisReqOn" class="filter-dropdown" onclick="event.stopPropagation()">
                                                                         <input type="text" data-col="6" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" />
                                                                     </div>
                                                                 </div>
                                                             </th>
                                                             <th id="th_his_7">
                                                                 <div class="col-filter-container">
                                                                     <span>Processed By</span>
                                                                     <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHisBy')"></i>
                                                                     <div id="filterHisBy" class="filter-dropdown" onclick="event.stopPropagation()">
                                                                         <input type="text" data-col="7" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" />
                                                                     </div>
                                                                 </div>
                                                             </th>
                                                             <th id="th_his_8">
                                                                 <div class="col-filter-container">
                                                                     <span>Status</span>
                                                                     <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHisStatus')"></i>
                                                                     <div id="filterHisStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                                                         <input type="text" data-col="8" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" />
                                                                     </div>
                                                                 </div>
                                                             </th>
                                                             <th id="th_his_9" style="text-align: right;">
                                                                 <div class="col-filter-container" style="justify-content: flex-end;">
                                                                     <span>Actions</span>
                                                                     <i class="fas fa-cog filter-trigger" onclick="toggleCustomizeMenu(event, 'customizeHisMenu')"></i>
                                                                     <div id="customizeHisMenu" class="filter-dropdown pull-right" onclick="event.stopPropagation()">
                                                                         <div class="dropdown-header-title">Customize Columns</div>
                                                                         <div class="dropdown-checkbox-item">
                                                                             <input type="checkbox" id="chk_his_0" checked onclick="toggleColVisibility('history', 0, this.checked)" />
                                                                             <label for="chk_his_0">Req No</label>
                                                                         </div>
                                                                         <div class="dropdown-checkbox-item">
                                                                             <input type="checkbox" id="chk_his_1" checked onclick="toggleColVisibility('history', 1, this.checked)" />
                                                                             <label for="chk_his_1">Employee</label>
                                                                         </div>
                                                                         <div class="dropdown-checkbox-item">
                                                                             <input type="checkbox" id="chk_his_2" checked onclick="toggleColVisibility('history', 2, this.checked)" />
                                                                             <label for="chk_his_2">Attendance Date</label>
                                                                         </div>
                                                                         <div class="dropdown-checkbox-item">
                                                                             <input type="checkbox" id="chk_his_3" checked onclick="toggleColVisibility('history', 3, this.checked)" />
                                                                             <label for="chk_his_3">In Time</label>
                                                                         </div>
                                                                         <div class="dropdown-checkbox-item">
                                                                             <input type="checkbox" id="chk_his_4" checked onclick="toggleColVisibility('history', 4, this.checked)" />
                                                                             <label for="chk_his_4">Missed Out</label>
                                                                         </div>
                                                                         <div class="dropdown-checkbox-item">
                                                                             <input type="checkbox" id="chk_his_5" checked onclick="toggleColVisibility('history', 5, this.checked)" />
                                                                             <label for="chk_his_5">Reason</label>
                                                                         </div>
                                                                         <div class="dropdown-checkbox-item">
                                                                             <input type="checkbox" id="chk_his_6" checked onclick="toggleColVisibility('history', 6, this.checked)" />
                                                                             <label for="chk_his_6">Requested On</label>
                                                                         </div>
                                                                         <div class="dropdown-checkbox-item">
                                                                             <input type="checkbox" id="chk_his_7" checked onclick="toggleColVisibility('history', 7, this.checked)" />
                                                                             <label for="chk_his_7">Processed By</label>
                                                                         </div>
                                                                         <div class="dropdown-checkbox-item">
                                                                             <input type="checkbox" id="chk_his_8" checked onclick="toggleColVisibility('history', 8, this.checked)" />
                                                                             <label for="chk_his_8">Status</label>
                                                                         </div>
                                                                         <div class="dropdown-checkbox-item">
                                                                             <input type="checkbox" id="chk_his_9" checked onclick="toggleColVisibility('history', 9, this.checked)" />
                                                                             <label for="chk_his_9">Actions</label>
                                                                         </div>
                                                                     </div>
                                                                 </div>
                                                             </th>
                                                         </tr>
                                                     </thead>
                                                     <tbody>
                                                 </HeaderTemplate>
                                                 <ItemTemplate>
                                                     <tr class="history-row">
                                                         <td>
                                                             <strong><%# Eval("RequestNo") %></strong>
                                                         </td>
                                                         <td>
                                                             <div class="emp-cell">
                                                                 <div class="avatar">
                                                                     <%# GetAvatarHtml(Eval("PhotoPath"), Eval("EmployeeName")) %>
                                                                 </div>
                                                                 <div>
                                                                     <div class="emp-name"><%# Eval("EmployeeName") %></div>
                                                                     <div class="emp-id"><%# Eval("EmployeeId") %> | <%# Eval("Branch") %></div>
                                                                 </div>
                                                             </div>
                                                         </td>
                                                         <td>
                                                             <strong><%# Convert.ToDateTime(Eval("AttendanceDate")).ToString("dd MMM yyyy") %></strong>
                                                         </td>
                                                         <td>
                                                             <span><%# Eval("CurrentInTime") %></span>
                                                         </td>
                                                         <td>
                                                             <span style="color:#059669; font-weight:600;"><%# Eval("MissedOutTime") %></span>
                                                         </td>
                                                         <td>
                                                             <span><%# Eval("Reason") %></span>
                                                         </td>
                                                         <td>
                                                             <span style="font-size: 0.85rem; color:#64748b;"><%# Eval("RequestDate") %></span>
                                                         </td>
                                                         <td>
                                                             <div style="font-size: 0.85rem; color:#0f172a; font-weight:600;"><%# Eval("ProcessedBy") %></div>
                                                             <div style="font-size: 0.75rem; color:#64748b;"><%# Eval("ProcessedAt") %></div>
                                                         </td>
                                                         <td>
                                                             <div class='status-badge status-<%# Eval("UserStatus").ToString().ToLower() %>'>
                                                                 <i class='fas <%# If(Eval("UserStatus").ToString() = "Approved", "fa-check-circle", "fa-times-circle") %>'></i>
                                                                 <%# Eval("UserStatus") %>
                                                             </div>
                                                         </td>
                                                         <td>
                                                             <div style="display: flex; justify-content: flex-end; align-items: center; gap: 6px; flex-wrap: nowrap !important; width: 100%;">
                                                                 <asp:LinkButton ID="btnViewDetails" runat="server" CssClass="btn-action" style="background:#f8fafc; color:#64748b; border:1px solid #e2e8f0;" CommandName="ShowModal" CommandArgument='<%# Eval("Id") %>'>
                                                                     <i class="fas fa-eye"></i> View
                                                                 </asp:LinkButton>
                                                             </div>
                                                         </td>
                                                     </tr>
                                                 </ItemTemplate>
                                                 <FooterTemplate>
                                                     </tbody>
                                                 </FooterTemplate>
                                             </asp:Repeater>
                                         </table>


                                     </div>

                                 </asp:Panel>
                            </ContentTemplate>
                        </asp:UpdatePanel>
                    </div>
<div id="pag_history_nav" style="position: relative; z-index: 10; display: flex; justify-content: flex-end; align-items: center; padding: 12px 0; margin-top: 10px;  background: transparent; border: none;">
    <div style="display: flex; align-items: center; gap: 16px;">
        <button onclick="changePage('history', -1); return false;" id="btnPrev_history" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #94a3b8; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-left"></i></button>
        <span id="lblPage_history" style="font-size: 0.95rem; font-weight: 600; color: #0f172a;">1 of 1</span>
        <button onclick="changePage('history', 1); return false;" id="btnNext_history" style="width: 36px; height: 36px; border-radius: 10px; border: 1px solid #e2e8f0; background: #fff; color: #0f172a; display: flex; justify-content: center; align-items: center; cursor: pointer; transition: all 0.2s;"><i class="fas fa-chevron-right"></i></button>
    </div>
</div>
                </div>
            </div>

            
        </div>

        
            <!-- Multi-Level Approval Modal -->
        <asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Conditional">
            <ContentTemplate>
                <asp:HiddenField ID="hfSelectedLogId" runat="server" />
                <asp:Panel ID="pnlApprovalModal" runat="server" CssClass="modal-overlay" style="display:none;">
                    <div class="modal-content">
                        <div class="modal-head">
                            <asp:Label ID="lblModalTitle" runat="server" Text="Request Details"
                                style="font-size: 1.1rem; font-weight: 700;" />
                            <asp:Label ID="lblProgress" runat="server" CssClass="progress-badge"
                                Text="0 / 5 STEPS COMPLETED" />
                        </div>
                        <div class="modal-body">
                            <!-- SUMMARY VIEW (For processed logs) -->
                            <asp:Panel ID="pnlSummaryView" runat="server" Visible="false">
                                <div class="summary-card">
                                    <div class="status-banner" id="divStatusBanner" runat="server">
                                        <i class="fas fa-check-circle" id="iStatusIcon" runat="server"></i>
                                        <asp:Label ID="lblFinalStatusText" runat="server" Text="APPROVED" />
                                    </div>

                                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                                        <div class="summary-item">
                                            <span class="summary-label">Attendance Date</span>
                                            <asp:Label ID="lblSummaryDate" runat="server" CssClass="summary-value" />
                                        </div>
                                        <div class="summary-item">
                                            <span class="summary-label">Request No</span>
                                            <asp:Label ID="lblSummaryReqNo" runat="server" CssClass="summary-value" />
                                        </div>
                                    </div>

                                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                                        <div class="summary-item">
                                            <span class="summary-label">Original In Time</span>
                                            <asp:Label ID="lblSummaryIn" runat="server" CssClass="summary-value" />
                                        </div>
                                        <div class="summary-item">
                                            <span class="summary-label">Missed Out Time</span>
                                            <asp:Label ID="lblSummaryOut" runat="server" CssClass="summary-value"
                                                style="color:#059669;" />
                                        </div>
                                    </div>

                                    <div class="summary-item">
                                        <span class="summary-label">Reason for Missed Log</span>
                                        <asp:Label ID="lblSummaryReason" runat="server" CssClass="summary-value"
                                            style="font-weight:500;" />
                                    </div>

                                    <div class="summary-item" style="border-top:1px dashed #e2e8f0; padding-top:15px;">
                                        <span class="summary-label">Processed By</span>
                                        <asp:Label ID="lblSummaryProcessedBy" runat="server" CssClass="summary-value" />
                                        <asp:Label ID="lblSummaryProcessedAt" runat="server"
                                            style="font-size:0.8rem; color:#64748b;" />
                                    </div>
                                </div>
                            </asp:Panel>

                            <!-- INTERACTIVE APPROVAL VIEW (For pending logs) -->
                            <asp:Panel ID="pnlApprovalFlow" runat="server">
                                <!-- Level 1: Peter -->
                                <div class="approval-level">
                                    <div class="level-info">
                                        <asp:Panel ID="pnlLevel1Status" runat="server" CssClass="level-avatar"
                                            style="background: #3b82f6;">M</asp:Panel>
                                        <div class="level-text">
                                            <span class="level-label">Primary Report</span>
                                            <span class="level-name">manager</span>
                                            <asp:Label ID="lblStatusL1" runat="server" CssClass="status-text"
                                                Visible="false" />
                                        </div>
                                    </div>
                                    <div class="level-actions">
                                        <asp:LinkButton ID="btnAcceptL1" runat="server" CommandName="AcceptL1"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-accept">Accept
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnRejectL1" runat="server" CommandName="RejectL1"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-reject">Reject
                                        </asp:LinkButton>
                                    </div>
                                </div>

                                <!-- Level 2: HR Manager -->
                                <div class="approval-level">
                                    <div class="level-info">
                                        <asp:Panel ID="pnlLevel2Status" runat="server" CssClass="level-avatar"
                                            style="background: #ec4899;">H</asp:Panel>
                                        <div class="level-text">
                                            <span class="level-label">Secondary Report</span>
                                            <span class="level-name">HRFDYL</span>
                                            <asp:Label ID="lblStatusL2" runat="server" CssClass="status-text"
                                                Visible="false" />
                                        </div>
                                    </div>
                                    <div class="level-actions">
                                        <asp:LinkButton ID="btnAcceptL2" runat="server" CommandName="AcceptL2"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-accept">Accept
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnRejectL2" runat="server" CommandName="RejectL2"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-reject">Reject
                                        </asp:LinkButton>
                                    </div>
                                </div>

                                <!-- Level 3: Divya (MD) -->
                                <div class="approval-level">
                                    <div class="level-info">
                                        <asp:Panel ID="pnlLevel3Status" runat="server" CssClass="level-avatar"
                                            style="background: #8b5cf6;">D</asp:Panel>
                                        <div class="level-text">
                                            <span class="level-label">Management Approval</span>
                                            <span class="level-name">divya28k (MD)</span>
                                            <asp:Label ID="lblStatusL3" runat="server" CssClass="status-text"
                                                Visible="false" />
                                        </div>
                                    </div>
                                    <div class="level-actions">
                                        <asp:LinkButton ID="btnAcceptL3" runat="server" CommandName="AcceptL3"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-accept">Accept
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnRejectL3" runat="server" CommandName="RejectL3"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-reject">Reject
                                        </asp:LinkButton>
                                    </div>
                                </div>

                                <!-- Level 4: Gopal (MD) -->
                                <div class="approval-level">
                                    <div class="level-info">
                                        <asp:Panel ID="pnlLevel4Status" runat="server" CssClass="level-avatar"
                                            style="background: #f59e0b;">G</asp:Panel>
                                        <div class="level-text">
                                            <span class="level-label">Executive Approval</span>
                                            <span class="level-name">Gopal28k (MD)</span>
                                            <asp:Label ID="lblStatusL4" runat="server" CssClass="status-text"
                                                Visible="false" />
                                        </div>
                                    </div>
                                    <div class="level-actions">
                                        <asp:LinkButton ID="btnAcceptL4" runat="server" CommandName="AcceptL4"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-accept">Accept
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnRejectL4" runat="server" CommandName="RejectL4"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-reject">Reject
                                        </asp:LinkButton>
                                    </div>
                                </div>

                                <!-- Level 5: Raja (Department Head) -->
                                <div class="approval-level">
                                    <div class="level-info">
                                        <asp:Panel ID="pnlLevel5Status" runat="server" CssClass="level-avatar"
                                            style="background: #10b981;">R</asp:Panel>
                                        <div class="level-text">
                                            <span class="level-label">HOD Approval</span>
                                            <span class="level-name">Rajafdyl (Department Head)</span>
                                            <asp:Label ID="lblStatusL5" runat="server" CssClass="status-text"
                                                Visible="false" />
                                        </div>
                                    </div>
                                    <div class="level-actions">
                                        <asp:LinkButton ID="btnAcceptL5" runat="server" CommandName="AcceptL5"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-accept">Accept
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnRejectL5" runat="server" CommandName="RejectL5"
                                            OnCommand="StageApproval_Command" CssClass="btn-mini btn-mini-reject">Reject
                                        </asp:LinkButton>
                                    </div>
                                </div>
                            </asp:Panel>
                        </div>
                        <div class="modal-foot">
                            <asp:LinkButton ID="btnCloseModal" runat="server" CssClass="btn-close-modal"
                                OnClick="btnCloseModal_Click">Close</asp:LinkButton>
                        </div>

                    </div>
                </asp:Panel>
            </ContentTemplate>
        </asp:UpdatePanel>

        <script>
            function showApprovalModal() {
                const modal = document.getElementById('<%= pnlApprovalModal.ClientID %>');
                if (!modal) return;
                modal.style.display = 'flex';
                setTimeout(() => {
                    modal.classList.add('show');
                }, 10);
            }

            function closeApprovalModal() {
                const modal = document.getElementById('<%= pnlApprovalModal.ClientID %>');
                if (!modal) return;
                modal.classList.remove('show');
                setTimeout(() => {
                    modal.style.display = 'none';
                }, 300);
            }

            function toggleHistory() {
                const acc = document.getElementById('historyAccordion');
                acc.classList.toggle('open');
                
            }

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

            function toggleCustomizeMenu(e, id) {
                e.stopPropagation();
                const menu = document.getElementById(id);
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => {
                    if (d !== menu) d.classList.remove('show');
                });
                menu.classList.toggle('show');
            }

            let paginationState = {
                approval: { currentPage: 1, rowsPerPage: 10, filteredRows: [], totalPages: 1 },
                history: { currentPage: 1, rowsPerPage: 10, filteredRows: [], totalPages: 1 }
            };

            function filterApprovalTable(wrapperId) {
                const wrapper = document.getElementById(wrapperId);
                if (!wrapper) return;

                const header = wrapper.querySelector('.table-header');
                const inputs = header.querySelectorAll('.filter-dropdown input');
                const isApp = wrapperId === 'tableApproval';
                const type = isApp ? 'approval' : 'history';
                const rows = wrapper.querySelectorAll(isApp ? '.approval-row' : '.history-row');

                let visibleRows = [];
                rows.forEach(row => {
                    let show = true;
                    inputs.forEach(input => {
                        const filterVal = input.value.trim().toLowerCase();
                        const colIdx = parseInt(input.getAttribute('data-col'));
                        if (filterVal && !isNaN(colIdx)) {
                            const cell = row.children[colIdx];
                            if (cell) {
                                const text = (cell.textContent || cell.innerText).trim().toLowerCase();
                                if (text.indexOf(filterVal) === -1) {
                                    show = false;
                                }
                            }
                        }
                    });
                    
                    if (show) {
                        visibleRows.push(row);
                    } else {
                        row.style.display = 'none';
                    }
                });
                
                const state = paginationState[type];
                state.filteredRows = visibleRows;
                state.totalPages = Math.ceil(visibleRows.length / state.rowsPerPage) || 1;
                
                if (state.currentPage > state.totalPages) {
                    state.currentPage = state.totalPages || 1;
                }
                
                renderPage(type);
            }

            function changeRowsPerPage(type, val) {
                paginationState[type].rowsPerPage = parseInt(val);
                paginationState[type].currentPage = 1;
                const wrapperId = type === 'approval' ? 'tableApproval' : 'tableHistory';
                filterApprovalTable(wrapperId);
            }

            function changePage(type, delta) {
                const state = paginationState[type];
                const newPage = state.currentPage + delta;
                if (newPage >= 1 && newPage <= state.totalPages) {
                    state.currentPage = newPage;
                    renderPage(type);
                }
            }

            function renderPage(type) {
                const state = paginationState[type];
                if (type === 'history') {
                    const lblHisTotal = document.getElementById('lblHistoryTotalCount');
                    if (lblHisTotal) {
                        const approvedCount = state.filteredRows.filter(row => row.querySelector('.status-approved') !== null || row.innerText.toLowerCase().includes('approved')).length;
                        lblHisTotal.innerText = approvedCount;
                    }
                }
                const startIdx = (state.currentPage - 1) * state.rowsPerPage;
                const endIdx = startIdx + state.rowsPerPage;
                
                state.filteredRows.forEach((row, idx) => {
                    if (idx >= startIdx && idx < endIdx) {
                        row.style.display = '';
                    } else {
                        row.style.display = 'none';
                    }
                });
                
                const lblPage = document.getElementById(`lblPage_${type}`);
                if (lblPage) {
                    lblPage.innerText = `${state.currentPage} of ${state.totalPages}`;
                }
                
                const btnPrev = document.getElementById(`btnPrev_${type}`);
                if (btnPrev) {
                    btnPrev.style.color = state.currentPage <= 1 ? '#cbd5e1' : '#64748b';
                    btnPrev.style.cursor = state.currentPage <= 1 ? 'not-allowed' : 'pointer';
                }
                
                const btnNext = document.getElementById(`btnNext_${type}`);
                if (btnNext) {
                    btnNext.style.color = state.currentPage >= state.totalPages ? '#cbd5e1' : '#0f172a';
                    btnNext.style.cursor = state.currentPage >= state.totalPages ? 'not-allowed' : 'pointer';
                }
                
                applySavedVisibility();
            }

            const defaultColumns = {
                approval: 8,
                history: 10
            };

            function getSavedVisibility(type, count) {
                const saved = localStorage.getItem(`cols_missed_${type}`);
                if (saved) {
                    try { return JSON.parse(saved); } catch (e) {}
                }
                return new Array(count).fill(true);
            }

            function saveVisibility(type, state) {
                localStorage.setItem(`cols_missed_${type}`, JSON.stringify(state));
            }

            function applySavedVisibility() {
                // Apply approval visibility
                const appVisibility = getSavedVisibility('approval', defaultColumns.approval);
                for (let i = 0; i < defaultColumns.approval; i++) {
                    const th = document.getElementById(`th_app_${i}`);
                    if (th) {
                        th.style.display = appVisibility[i] ? '' : 'none';
                    }
                    const chk = document.getElementById(`chk_app_${i}`);
                    if (chk) chk.checked = appVisibility[i];
                }

                document.querySelectorAll('#tableApproval .approval-row').forEach(row => {
                    for (let i = 0; i < defaultColumns.approval; i++) {
                        const td = row.children[i];
                        if (td) {
                            td.style.display = appVisibility[i] ? '' : 'none';
                        }
                    }
                });

                // Apply history visibility
                const hisVisibility = getSavedVisibility('history', defaultColumns.history);
                for (let i = 0; i < defaultColumns.history; i++) {
                    const th = document.getElementById(`th_his_${i}`);
                    if (th) {
                        th.style.display = hisVisibility[i] ? '' : 'none';
                    }
                    const chk = document.getElementById(`chk_his_${i}`);
                    if (chk) chk.checked = hisVisibility[i];
                }

                document.querySelectorAll('#tableHistory .history-row').forEach(row => {
                    for (let i = 0; i < defaultColumns.history; i++) {
                        const td = row.children[i];
                        if (td) {
                            td.style.display = hisVisibility[i] ? '' : 'none';
                        }
                    }
                });
            }

            function toggleColVisibility(type, colIndex, isVisible) {
                const vis = getSavedVisibility(type, defaultColumns[type]);
                vis[colIndex] = isVisible;
                saveVisibility(type, vis);
                applySavedVisibility();
            }

            function toIsoDate(value) {
                const text = (value || '').trim();
                const match = text.match(/^(\d{1,2})\/(\d{1,2})\/(\d{4})$/);
                if (!match) return text;

                const day = match[1].padStart(2, '0');
                const month = match[2].padStart(2, '0');
                return `${match[3]}-${month}-${day}`;
            }

            function toDisplayDate(value) {
                const text = (value || '').trim();
                const match = text.match(/^(\d{4})-(\d{2})-(\d{2})$/);
                if (!match) return text;

                return `${match[3]}/${match[2]}/${match[1]}`;
            }

            function attachDdMmDatePicker() {
                const ids = ['<%= txtGlobalDateFilter.ClientID %>', '<%= txtDateFilter.ClientID %>'];
                ids.forEach(id => {
                    const input = document.getElementById(id);
                    if (!input || input.dataset.ddMmPickerReady === '1') return;

                    input.dataset.ddMmPickerReady = '1';
                    input.placeholder = 'dd/mm/yyyy';

                    const openPicker = function () {
                        const isoValue = toIsoDate(input.value);
                        input.type = 'date';
                        if (/^\d{4}-\d{2}-\d{2}$/.test(isoValue)) {
                            input.value = isoValue;
                        }
                        if (typeof input.showPicker === 'function') {
                            try { input.showPicker(); } catch (e) { }
                        }
                    };

                    input.addEventListener('focus', openPicker);
                    input.addEventListener('click', openPicker);
                    input.addEventListener('change', function () {
                        input.type = 'text';
                        input.value = toDisplayDate(input.value);
                    }, true);
                    input.addEventListener('blur', function () {
                        input.type = 'text';
                        input.value = toDisplayDate(input.value);
                        input.placeholder = 'dd/mm/yyyy';
                    });
                });
            }


            document.addEventListener('DOMContentLoaded', function () {
                attachDdMmDatePicker();
                filterApprovalTable('tableApproval');
                filterApprovalTable('tableHistory');
            });

            // Close menus on click outside
            document.addEventListener('click', function (e) {
                if (!e.target.closest('.filter-dropdown') && !e.target.closest('.filter-trigger')) {
                    const allDropdowns = document.querySelectorAll('.filter-dropdown');
                    allDropdowns.forEach(d => d.classList.remove('show'));
                }
            });

            if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                var prm = Sys.WebForms.PageRequestManager.getInstance();
                prm.add_endRequest(function () {
                    attachDdMmDatePicker();
                    filterApprovalTable('tableApproval');
                    filterApprovalTable('tableHistory');
                });
            }
        </script>
    
    <!-- Query Modal -->
    <div id="queryModal" class="modal-overlay" style="display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.5); z-index:999999; justify-content:center; align-items:center;">
        <div class="modal-content" style="background:white; border-radius:12px; max-width:400px; width:100%; padding:24px; box-shadow:0 10px 25px rgba(0,0,0,0.2);">
            <h4 id="lblQueryModalTitle" style="margin-top:0; font-weight:700; color:#0f172a;"><i class="fas fa-question-circle" style="color:#0ea5e9; margin-right:8px;"></i> Raise Query</h4>
            <input type="hidden" id="hfQueryReqNo" />
            <div style="margin-top:16px;">
                <label style="font-size:0.875rem; font-weight:600; color:#475569; display:block; margin-bottom:8px;">Reason / Query Details</label>
                <textarea id="txtQueryReason" class="form-control" rows="4" style="width:100%; border:1px solid #cbd5e1; border-radius:8px; padding:12px; font-size:0.9rem;" placeholder="Type your query here..."></textarea>
            </div>
            <div id="divQueryTime" style="margin-top:16px; background:#f0f9ff; border:1px solid #bae6fd; padding:10px 14px; border-radius:8px; font-size:0.85rem; color:#0369a1; display:none;">
                <i class="far fa-clock" style="margin-right:6px;"></i><strong>Raised On:</strong> <span id="lblQueryTime"></span>
            </div>
            <div style="margin-top:24px; display:flex; justify-content:flex-end; gap:12px;">
                <button type="button" class="btn btn-light" style="padding:8px 16px; border-radius:8px; border:1px solid #e2e8f0; font-weight:600; cursor:pointer;" onclick="closeQueryModal()">Cancel</button>
                <button type="button" id="btnSubmitQuery" class="btn btn-primary" style="padding:8px 16px; border-radius:8px; background:#0ea5e9; color:white; border:none; font-weight:600; cursor:pointer;" onclick="submitQuery()">Submit Query</button>
            </div>
        </div>
    </div>
    
    <script>
                function openQueryModal(reqNo, btnElement) {
            document.getElementById('hfQueryReqNo').value = reqNo;
            var rawReason = btnElement ? (btnElement.getAttribute('data-reason') || '') : '';
            var reasonText = rawReason;
            var timeText = '';
            
            if (rawReason.indexOf('|||') > -1) {
                var parts = rawReason.split('|||');
                reasonText = parts[0];
                timeText = parts[1];
            }
            
            document.getElementById('txtQueryReason').value = reasonText;
            document.getElementById('txtQueryReason').disabled = false;
            document.getElementById('txtQueryReason').placeholder = 'Type your query here...';
            
            // Header
            document.getElementById('lblQueryModalTitle').innerHTML = '<i class="fas fa-question-circle" style="color:#0ea5e9; margin-right:8px;"></i> Raise Query';
            
            // Show time info if exists
            var timeDiv = document.getElementById('divQueryTime');
            var timeSpan = document.getElementById('lblQueryTime');
            if (timeText && timeDiv && timeSpan) {
                timeSpan.innerText = timeText;
                timeDiv.style.display = 'block';
            } else if (timeDiv) {
                timeDiv.style.display = 'none';
            }
            
            // Buttons
            document.getElementById('btnSubmitQuery').style.display = 'block';
            
            var modal = document.getElementById('queryModal');
            modal.style.display = 'flex';
            setTimeout(function() {
                modal.classList.add('show');
            }, 10);
            return false;
        }
        
        
        
        function closeQueryModal() {
            var modal = document.getElementById('queryModal');
            modal.classList.remove('show');
            setTimeout(function() {
                modal.style.display = 'none';
            }, 300);
        }
        
        function submitQuery() {
            var reqNo = document.getElementById('hfQueryReqNo').value;
            var reason = document.getElementById('txtQueryReason').value.trim();
            if(!reason) {
                alert('Please enter a query reason.');
                return;
            }
            
            var btn = document.getElementById('btnSubmitQuery');
            btn.innerText = 'Saving...';
            btn.disabled = true;
            
            fetch('SetQuery.ashx?reqNo=' + encodeURIComponent(reqNo) + '&reason=' + encodeURIComponent(reason))
                .then(function(r) { return r.json(); })
                .then(function(data) {
                    if(data.ok) {
                        window.location.reload();
                    } else {
                        alert('Error: ' + data.error);
                        btn.innerText = 'Submit Query';
                        btn.disabled = false;
                    }
                })
                .catch(function(err) {
                    alert('Network error.');
                    btn.innerText = 'Submit Query';
                    btn.disabled = false;
                });
        }
    </script>

</asp:Content>



