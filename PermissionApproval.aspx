<%@ Page Title="Permission Approvals" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false"
    CodeBehind="PermissionApproval.aspx.vb" Inherits="AttendanceHRSoftware.PermissionApproval" %>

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

            /* Removed approval-header in favor of bootstrap utility classes */

            .approval-title {
                font-size: 1.5rem;
                font-weight: 700;
                color: #1e293b;
            }

            .card-table {
                background: #fff;
                border-radius: 12px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
                border: 1px solid #e2e8f0;
            }
            .table-custom {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
                table-layout: fixed;
            }
            #tableApproval {
                min-width: 1350px;
            }
            #tableHistory {
                min-width: 1000px;
            }
            .table-custom th:nth-child(1), .table-custom td:nth-child(1) { width: 80px; }
            .table-custom th:nth-child(2), .table-custom td:nth-child(2) { width: 200px; }
            .table-custom th:nth-child(3), .table-custom td:nth-child(3) { width: 130px; }
            .table-custom th:nth-child(4), .table-custom td:nth-child(4) { width: 120px; }
            .table-custom th:nth-child(5), .table-custom td:nth-child(5) { width: 180px; }
            .table-custom th:nth-child(6), .table-custom td:nth-child(6) { width: 150px; }
            .table-custom th:nth-child(7), .table-custom td:nth-child(7) { width: 140px; }
            
            #tableApproval th:nth-child(8),
            #tableApproval td:nth-child(8) { width: 350px; }
            
            #tableHistory th:nth-child(8),
            #tableHistory td:nth-child(8) { width: 150px; }
            #tableHistory th:nth-child(9),
            #tableHistory td:nth-child(9) { width: 130px; }
            #tableHistory th:nth-child(10),
            #tableHistory td:nth-child(10) { width: 120px; }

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
                background: #fff7ed;
                color: #ea580c;
                border: 1px solid #ffedd5;
            }

            .btn-approve:hover {
                background: #f97316;
                color: white;
                border-color: #f97316;
            }

            .btn-reject {
                background: #fef2f2;
                color: #dc2626;
                border: 1px solid #fecaca;
            }

            .btn-reject:hover {
                background: #ef4444;
                color: white;
                border-color: #ef4444;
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

            .badge-req {
                font-size: 0.75rem;
                padding: 2px 8px;
                border-radius: 9999px;
                font-weight: 600;
                background: #f1f5f9;
                color: #475569;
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

                .approval-title {
                    font-size: 1.1rem;
                }
                
                .stat-card {
                    width: 100%;
                    justify-content: flex-start;
                }

                .table-custom {
                    min-width: 900px;
                    /* Ensure detail-heavy columns scroll */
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
                margin-top: 16px;
                border: 1px solid #e2e8f0;
                border-radius: 16px;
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

            /* Modal Request Info Card */
            .modal-info-card {
                background: #f8fafc;
                border: 1px solid #e2e8f0;
                border-radius: 12px;
                padding: 16px;
                margin-bottom: 24px;
                display: grid;
                grid-template-columns: repeat(2, 1fr);
                gap: 16px;
            }

            .info-item {
                display: flex;
                flex-direction: column;
                gap: 4px;
            }

            .info-label {
                font-size: 0.75rem;
                font-weight: 600;
                color: #64748b;
                text-transform: uppercase;
                letter-spacing: 0.025em;
            }

            .info-value {
                font-size: 0.95rem;
                font-weight: 700;
                color: #1e293b;
            }

            .info-full {
                grid-column: span 2;
            }

            /* Filter Styles */
            .filter-card-custom {
                background: #fff;
                border-radius: 12px;
                padding: 16px;
                border: 1px solid #e2e8f0;
                box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
            }

            .filter-item {
                display: flex;
                flex-direction: column;
                gap: 6px;
            }

            .filter-item label {
                font-size: 0.8rem;
                font-weight: 600;
                color: #64748b;
            }

            .form-control-custom {
                width: 100%;
                padding: 8px 12px;
                font-size: 0.9rem;
                border: 1px solid #e2e8f0;
                border-radius: 8px;
                background-color: #f8fafc;
                color: #1e293b;
                transition: all 0.2s;
            }

            .form-control-custom:focus {
                outline: none;
                border-color: #6366f1;
                background-color: #fff;
                box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1);
            }

            .btn-reset-custom {
                height: 38px;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                padding: 0 16px;
                background-color: #f1f5f9;
                color: #475569;
                border: 1px solid #e2e8f0;
                border-radius: 8px;
                font-size: 0.85rem;
                font-weight: 600;
                text-decoration: none !important;
                transition: all 0.2s;
            }

            .btn-reset-custom:hover {
                background-color: #e2e8f0;
                color: #1e293b;
            }

            .stat-card {
                background: #fff;
                padding: 10px 16px;
                border-radius: 12px;
                border: 1px solid #e2e8f0;
                display: flex;
                align-items: center;
                gap: 12px;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
                transition: transform 0.2s;
                min-width: 180px;
            }

            .stat-card:hover {
                transform: translateY(-1px);
            }

            .stat-icon {
                width: 32px;
                height: 32px;
                border-radius: 8px;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 0.9rem;
            }

            .stat-info {
                display: flex;
                flex-direction: column;
            }

            .stat-label {
                font-size: 0.7rem;
                font-weight: 600;
                color: #64748b;
                text-transform: uppercase;
                letter-spacing: 0.025em;
            }

            .stat-value {
                font-size: 1.1rem;
                font-weight: 700;
                color: #1e293b;
                line-height: 1.2;
            }

            /* Removed duplicate approval-header */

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

            .inventory-row {
                background: #ffffff;
                border-bottom: 1px solid #f1f5f9;
                transition: all 0.2s ease;
                align-items: center;
                font-size: 0.9rem;
                color: #334155;
                padding: 12px 16px;
            }

            .inventory-row:hover {
                background: #f8fafc;
                transform: translateY(-1px);
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.02);
            }

            .action-cell {
                text-align: right;
                vertical-align: middle;
            }

            .action-buttons-wrapper {
                display: flex;
                gap: 6px;
                align-items: center;
                justify-content: flex-end;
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

            .filter-dropdown.show {
                display: block !important;
            }
        </style>

        <div class="container-fluid py-4 px-3 px-md-4">
            <div class="approval-header" style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px;">
                <div style="display: flex; align-items: center; gap: 12px;">
                    <a href="RequestsNotification.aspx" style="color: #64748b; text-decoration: none; font-size: 1.4rem; transition: color 0.2s; flex-shrink: 0;" onmouseover="this.style.color='#0f172a'" onmouseout="this.style.color='#64748b'" title="Go Back"><i class="fas fa-arrow-left"></i></a>
                    <h1 class="approval-title" style="margin: 0;">Permission Approvals</h1>
                </div>

                <div class="d-flex gap-3" style="align-items: stretch;">
                    <div style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 8px 16px;">
                        <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                        <select onchange="changeRowsPerPage('approval', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                            <option value="5">5</option>
                            <option value="10" selected>10</option>
                            <option value="25">25</option>
                            <option value="50">50</option>
                        </select>
                    </div>
                    <asp:UpdatePanel ID="upStats" runat="server" UpdateMode="Conditional">
                        <ContentTemplate>
                            <div class="stat-item" style="background: #eef2ff; border: 1px solid #c7d2fe; padding: 8px 16px; border-radius: 12px; text-align: center; min-width: 120px; display: flex; flex-direction: column; justify-content: center;">
                                <div style="font-size: 0.65rem; font-weight: 800; color: #3730a3; text-transform: uppercase;">Total Permission Requests</div>
                                <span style="font-size: 1.25rem; font-weight: 800; color: #312e81;"><asp:Literal ID="litTotalPermissions" runat="server" Text="0"></asp:Literal></span>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </div>
            </div>

            
            <asp:UpdatePanel ID="upGlobalDateFilters" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="filter-card-custom mb-3" style="padding: 16px 18px;">
                        <div class="row g-3 align-items-end">
                            <div class="col-12 col-md-4">
                                <div class="filter-item">
                                    <label><i class="fas fa-calendar-day me-1"></i> Date</label>
                                    <asp:TextBox ID="txtGlobalDateFilter" runat="server"
                                        CssClass="form-control-custom" AutoPostBack="true"
                                        OnTextChanged="GlobalDateFilter_Changed"></asp:TextBox>
                                </div>
                            </div>
                            <div class="col-12 col-md-4">
                                <div class="filter-item">
                                    <label><i class="fas fa-calendar-alt me-1"></i> Month</label>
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
            </asp:UpdatePanel><asp:UpdatePanel ID="upApprovals" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    

                    <asp:Panel ID="tableApprovalWrapper" runat="server" CssClass="card-table" Visible="true">
                        <div class="table-responsive">
                        
                            <table id="tableApproval" class="table-custom">
                                <thead>
                                    <tr>
                                        <th id="th_app_0">
                                            <div class="col-filter-container">
                                                <span>REQ NO</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppReq')"></i>
                                                <div id="filterAppReq" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="0" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_1">
                                            <div class="col-filter-container">
                                                <span>EMPLOYEE</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppEmp')"></i>
                                                <div id="filterAppEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="1" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_2">
                                            <div class="col-filter-container">
                                                <span>PERMISSION DATE</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppDate')"></i>
                                                <div id="filterAppDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="2" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_3">
                                            <div class="col-filter-container">
                                                <span>REASON</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppReason')"></i>
                                                <div id="filterAppReason" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="3" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_4">
                                            <div class="col-filter-container">
                                                <span>DETAILS</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppDetails')"></i>
                                                <div id="filterAppDetails" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="4" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_5">
                                            <div class="col-filter-container">
                                                <span>HOURS</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppHours')"></i>
                                                <div id="filterAppHours" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="5" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_6">
                                            <div class="col-filter-container">
                                                <span>REQUESTED ON</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppReqOn')"></i>
                                                <div id="filterAppReqOn" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="6" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th class="actions-column">
                                            <div style="display: flex; justify-content: center; align-items: center;">
                                                <span>ACTIONS</span>
                                                <i class="fas fa-cog text-muted ms-2" style="font-size: 0.85rem;"></i>
                                            </div>
                                        </th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rpApprovals" runat="server" OnItemCommand="Repeater_ItemCommand">
                                        <ItemTemplate>
                                            <tr class="approval-row">
                                                <td data-label="REQ NO">
                                                    <strong><%# Eval("RequestNo") %></strong>
                                                </td>
                                                <td data-label="EMPLOYEE">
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
                                                <td data-label="PERMISSION DATE" class="fw-bold text-dark"><%# Eval("PermissionDate") %></td>
                                                <td data-label="REASON"><span><%# Eval("Reason") %></span></td>
                                                <td data-label="DETAILS"><span style="font-size:0.85rem;"><%# Eval("Details") %></span></td>
                                                <td data-label="HOURS" class="fw-bold text-primary"><%# Eval("PermissionHours") %></td>
                                                <td data-label="REQUESTED ON"><span style="font-size: 0.85rem; color:#64748b;"><%# Eval("RequestDateTime") %></span></td>
                                                <td data-label="ACTIONS">
                                                    <div style="display: flex; justify-content: flex-end; align-items: center; gap: 6px; flex-wrap: nowrap !important; width: 100%;">
                                                        <asp:PlaceHolder ID="phButtons" runat="server" Visible='<%# Eval("UserStatus").ToString() = "Pending" %>'>
                                                            
                                                            <asp:LinkButton ID="btnApproveDirect" runat="server" CssClass="btn-action btn-approve" CommandName="ApproveReq" CommandArgument='<%# Eval("RequestNo") %>'>
                                                                <i class="fas fa-check"></i> Approve
                                                            </asp:LinkButton>
                                                            <asp:LinkButton ID="btnRejectDirect" runat="server" CssClass="btn-action btn-reject" CommandName="RejectReq" CommandArgument='<%# Eval("RequestNo") %>' OnClientClick="return confirm('Are you sure you want to reject this request?');">
                                                                <i class="fas fa-times"></i> Reject
                                                            </asp:LinkButton>
                                                         <asp:LinkButton ID="btnQuery" runat="server" CssClass="btn-action" style="background:#f0f9ff;color:#0369a1;border:1px solid #e0f2fe;font-size:0.8rem;padding:4px 8px;border-radius:6px;text-decoration:none;" OnClientClick='<%# "return openQueryModal(""" & Eval("RequestNo") & """, this);" %>' data-reason='<%# HttpUtility.HtmlEncode(GetQueryReason(Container.DataItem)) %>'><i class="fas fa-question-circle"></i> Query</asp:LinkButton>

                                                            <asp:LinkButton ID="btnDeleteDirect" runat="server" CssClass="btn-action" style="background:#fef2f2; color:#ef4444; border:1px solid #fee2e2;" CommandName="DeleteReq" CommandArgument='<%# Eval("RequestNo") %>' Visible='<%# Convert.ToBoolean(Eval("IsDeletable")) %>' OnClientClick="return confirm('Are you sure you want to delete this request?');">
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
                                <p style="font-size: 0.875rem; color: #64748b; margin: 0; text-align: center;">There are no pending permission requests to approve.</p>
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
                                    <label><i class="fas fa-calendar-alt me-1"></i> Requested On</label>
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
            
            <div class="history-accordion open" id="historyAccordion">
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
                                                            <th id="th_his_0"><div class="col-filter-container"><span>Req No</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'filterHisReq')"></i><div id="filterHisReq" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="0" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_his_1"><div class="col-filter-container"><span>Employee</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'filterHisEmp')"></i><div id="filterHisEmp" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="1" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_his_2"><div class="col-filter-container"><span>Permission Date</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'filterHisDate')"></i><div id="filterHisDate" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="2" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_his_3"><div class="col-filter-container"><span>Reason</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'filterHisReason')"></i><div id="filterHisReason" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="3" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_his_4"><div class="col-filter-container"><span>Details</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'filterHisDetails')"></i><div id="filterHisDetails" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="4" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_his_5"><div class="col-filter-container"><span>Permission Hours</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'filterHisHours')"></i><div id="filterHisHours" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="5" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_his_6"><div class="col-filter-container"><span>Requested On</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'filterHisReqOn')"></i><div id="filterHisReqOn" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="6" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_his_7"><div class="col-filter-container"><span>Processed By</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'filterHisProc')"></i><div id="filterHisProc" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="7" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_his_8"><div class="col-filter-container"><span>Status</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event,'filterHisStatus')"></i><div id="filterHisStatus" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="8" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_his_9" style="text-align:right;"><div class="col-filter-container" style="justify-content:flex-end;"><span>Action</span><i class="fas fa-cog filter-trigger" onclick="toggleCustomizeMenu(event,'customizeHisMenu')"></i><div id="customizeHisMenu" class="filter-dropdown pull-right" onclick="event.stopPropagation()"><div class="dropdown-header-title">Customize Columns</div><div class="dropdown-checkbox-item"><input type="checkbox" id="chk_his_0" checked onclick="toggleColVisibility('history',0,this.checked)" /><label for="chk_his_0">Req No</label></div><div class="dropdown-checkbox-item"><input type="checkbox" id="chk_his_1" checked onclick="toggleColVisibility('history',1,this.checked)" /><label for="chk_his_1">Employee</label></div><div class="dropdown-checkbox-item"><input type="checkbox" id="chk_his_2" checked onclick="toggleColVisibility('history',2,this.checked)" /><label for="chk_his_2">Permission Date</label></div><div class="dropdown-checkbox-item"><input type="checkbox" id="chk_his_3" checked onclick="toggleColVisibility('history',3,this.checked)" /><label for="chk_his_3">Reason</label></div><div class="dropdown-checkbox-item"><input type="checkbox" id="chk_his_4" checked onclick="toggleColVisibility('history',4,this.checked)" /><label for="chk_his_4">Details</label></div><div class="dropdown-checkbox-item"><input type="checkbox" id="chk_his_5" checked onclick="toggleColVisibility('history',5,this.checked)" /><label for="chk_his_5">Permission Hours</label></div><div class="dropdown-checkbox-item"><input type="checkbox" id="chk_his_6" checked onclick="toggleColVisibility('history',6,this.checked)" /><label for="chk_his_6">Requested On</label></div><div class="dropdown-checkbox-item"><input type="checkbox" id="chk_his_7" checked onclick="toggleColVisibility('history',7,this.checked)" /><label for="chk_his_7">Processed By</label></div><div class="dropdown-checkbox-item"><input type="checkbox" id="chk_his_8" checked onclick="toggleColVisibility('history',8,this.checked)" /><label for="chk_his_8">Status</label></div><div class="dropdown-checkbox-item"><input type="checkbox" id="chk_his_9" checked onclick="toggleColVisibility('history',9,this.checked)" /><label for="chk_his_9">Action</label></div></div></div></th>
                                                        </tr>
                                                    </thead>
                                                    <tbody>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <tr class="history-row">
                                                        <td><span class="badge-req"><%# Eval("RequestNo") %></span></td>
                                                        <td>
                                                            <div class="emp-cell">
                                                                <div class="avatar"><%# GetAvatarHtml(Eval("PhotoPath"), Eval("EmployeeName")) %></div>
                                                                <div>
                                                                    <div class="emp-name"><%# Eval("EmployeeName") %></div>
                                                                    <div class="emp-id"><%# Eval("EmployeeId") %> | <%# Eval("Branch") %></div>
                                                                </div>
                                                            </div>
                                                        </td>
                                                        <td><span style="font-weight:600;"><%# Eval("PermissionDate") %></span></td>
                                                        <td><span><%# Eval("Reason") %></span></td>
                                                        <td><span style="font-size:0.85rem;"><%# Eval("Details") %></span></td>
                                                        <td><span><%# Eval("PermissionHours") %></span></td>
                                                        <td><span style="font-size:0.85rem; color:#64748b;"><%# Eval("RequestDateTime") %></span></td>
                                                        <td>
                                                            <div style="font-size:0.85rem; color:#0f172a; font-weight:600;"><%# Eval("ProcessedBy") %></div>
                                                            <div style="font-size:0.75rem; color:#64748b;"><%# Eval("ProcessedAt") %></div>
                                                        </td>
                                                        <td>
                                                            <div class='status-badge status-<%# Eval("UserStatus").ToString().ToLower().Replace(" ", "-") %>'><i class='fas <%# If(Eval("UserStatus").ToString() = "Approved", "fa-check-circle", "fa-times-circle") %>'></i> <%# Eval("UserStatus") %></div>
                                                        </td>
                                                        <td class="action-cell" data-label="Action">
                                                            <div class="action-buttons-wrapper">
                                                                <asp:LinkButton ID="btnViewHistory" runat="server" CssClass="btn-action" Style="background:#eff6ff;color:#3b82f6;border:1px solid #bfdbfe;" CommandName="ShowHistoryModal" CommandArgument='<%# Eval("RequestNo") %>' ToolTip="View Details"><i class="fas fa-eye"></i> View</asp:LinkButton>
                                                                <asp:LinkButton ID="btnApproveDirect" runat="server" CssClass="btn-action btn-approve" CommandName="ApproveReq" CommandArgument='<%# Eval("RequestNo") %>' CausesValidation="false" Visible="false">
                                                                    <i class="fas fa-check"></i> Approve
                                                                </asp:LinkButton>
                                                                <asp:LinkButton ID="btnRejectDirect" runat="server" CssClass="btn-action btn-reject" CommandName="RejectReq" CommandArgument='<%# Eval("RequestNo") %>' CausesValidation="false" OnClientClick="return confirm('Are you sure you want to reject this request?');" Visible="false">
                                                                    <i class="fas fa-times"></i> Reject
                                                                </asp:LinkButton>
                                                                
                                                                <asp:LinkButton ID="btnDeleteDirect" runat="server" CssClass="btn-action" style="background:#fef2f2;color:#ef4444;border:1px solid #fee2e2;" CommandName="DeleteReq" CommandArgument='<%# Eval("RequestNo") %>' CausesValidation="false" Visible="false" OnClientClick="return confirm('Are you sure you want to delete this request?');">
                                                                    <i class="fas fa-trash-alt"></i> Delete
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
                <asp:HiddenField ID="hfSelectedReqNo" runat="server" />
                <asp:Panel ID="pnlApprovalModal" runat="server" CssClass="modal-overlay" style="display:none;">
                    <div class="modal-content">
                        <div class="modal-head">
                            <h3>Multi-Level Approval Status</h3>
                            <asp:Label ID="lblProgress" runat="server" CssClass="progress-badge"
                                Text="0 / 5 STEPS COMPLETED" />
                        </div>
                        <div class="modal-body">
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
                        </div>
                        <div class="modal-foot">
                            <asp:LinkButton ID="btnCloseModal" runat="server" CssClass="btn-close-modal"
                                OnClick="btnCloseModal_Click">Close</asp:LinkButton>
                        </div>

                    </div>
                </asp:Panel>

                <asp:Panel ID="pnlHistoryModal" runat="server" CssClass="modal-overlay" style="display:none;">
                    <div class="modal-content">
                        <div class="modal-head">
                            <h3>Approval History Details</h3>
                        </div>
                        <div class="modal-body">
                            <!-- Request Info Card -->
                            <div class="modal-info-card">
                                <div class="info-item">
                                    <span class="info-label">Request No</span>
                                    <asp:Label ID="lblHistReqNo" runat="server" CssClass="info-value" />
                                </div>
                                <div class="info-item">
                                    <span class="info-label">Employee</span>
                                    <asp:Label ID="lblHistEmpName" runat="server" CssClass="info-value" />
                                </div>
                                <div class="info-item">
                                    <span class="info-label">Permission Date</span>
                                    <asp:Label ID="lblHistDate" runat="server" CssClass="info-value" />
                                </div>
                                <div class="info-item">
                                    <span class="info-label">Permission Hours</span>
                                    <asp:Label ID="lblHistHours" runat="server" CssClass="info-value" />
                                </div>
                                <div class="info-item info-full">
                                    <span class="info-label">Reason</span>
                                    <asp:Label ID="lblHistReason" runat="server" CssClass="info-value" />
                                </div>
                                <div class="info-item info-full">
                                    <span class="info-label">Details</span>
                                    <asp:Label ID="lblHistDetails" runat="server" CssClass="info-value" />
                                </div>
                            </div>

                            <div style="display: flex; flex-direction: column; gap: 12px;">
                                <asp:Repeater ID="rptHistoryStages" runat="server">
                                    <ItemTemplate>
                                        <div class="approval-level">
                                            <div class="level-info">
                                                <div class="level-avatar"
                                                    style='<%# "background:" & Eval("AvatarBg") %>'>
                                                    <%# Eval("AvatarTxt") %>
                                                </div>
                                                <div class="level-text">
                                                    <span class="level-label">
                                                        <%# Eval("StageLabel") %>
                                                    </span>
                                                    <span class="level-name">
                                                        <%# Eval("StageName") %>
                                                    </span>
                                                    <span class='<%# "status-text status-" & Eval("StatusClass") %>'>
                                                        <%# Eval("StatusText") %>
                                                    </span>
                                                </div>
                                            </div>
                                        </div>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </div>
                        </div>
                        <div class="modal-foot">
                            <asp:LinkButton ID="btnCloseHistory" runat="server" CssClass="btn-close-modal"
                                OnClick="btnCloseHistory_Click">Close</asp:LinkButton>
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

            function showHistoryModal() {
                const modal = document.getElementById('<%= pnlHistoryModal.ClientID %>');
                if (!modal) return;
                modal.style.display = 'flex';
                setTimeout(() => {
                    modal.classList.add('show');
                }, 10);
            }

            function closeHistoryModal() {
                const modal = document.getElementById('<%= pnlHistoryModal.ClientID %>');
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

            // Toggle dropdowns
            function toggleFilter(e, id) {
                if (e) e.stopPropagation();
                closeAllDropdowns();
                const dropdown = document.getElementById(id);
                if (dropdown) {
                    dropdown.classList.toggle('show');
                    if (dropdown.classList.contains('show')) {
                        const input = dropdown.querySelector('input');
                        if (input) setTimeout(() => input.focus(), 50);
                    }
                }
            }

            function toggleCustomizeMenu(e, id) {
                if (e) e.stopPropagation();
                closeAllDropdowns();
                const dropdown = document.getElementById(id);
                if (dropdown) {
                    dropdown.classList.toggle('show');
                }
            }

            function closeAllDropdowns() {
                document.querySelectorAll('.filter-dropdown').forEach(d => d.classList.remove('show'));
            }

            document.addEventListener('click', function (e) {
                if (!e.target.closest('.filter-dropdown') && !e.target.closest('.filter-trigger')) {
                    closeAllDropdowns();
                }
            });

            let paginationState = {
                approval: { currentPage: 1, rowsPerPage: 10, filteredRows: [], totalPages: 1 },
                history: { currentPage: 1, rowsPerPage: 10, filteredRows: [], totalPages: 1 }
            };

            function filterApprovalTable(tableId) {
                const table = document.getElementById(tableId);
                if (!table) return;
                
                const type = tableId === 'tableApproval' ? 'approval' : 'history';
                const headerRow = table.querySelector('thead tr');
                const inputs = headerRow ? headerRow.querySelectorAll('.filter-dropdown input[data-col]') : [];
                const rows = table.querySelectorAll('tbody tr.approval-row, tbody tr.history-row');
                
                const activeFilters = [];
                inputs.forEach(input => {
                    const col = parseInt(input.getAttribute('data-col'));
                    const val = input.value.toLowerCase().trim();
                    if (val) activeFilters.push({ col, val });
                });
                
                let visibleRows = [];
                rows.forEach(row => {
                    let show = true;
                    activeFilters.forEach(f => {
                        const cell = row.children[f.col];
                        if (cell && cell.textContent.toLowerCase().indexOf(f.val) === -1) show = false;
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
                const tableId = type === 'approval' ? 'tableApproval' : 'tableHistory';
                filterApprovalTable(tableId);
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

            // Column Visibility (localStorage)
            const storageKeys = { approval: 'perm_col_visibility_approval', history: 'perm_col_visibility_history' };
            const defaultColumns = { approval: 8, history: 10 };

            function getSavedVisibility(type, colCount) {
                const saved = localStorage.getItem(storageKeys[type]);
                if (saved) { try { return JSON.parse(saved); } catch (e) {} }
                return new Array(colCount).fill(true);
            }

            function toggleColVisibility(type, colIndex, isVisible) {
                const vis = getSavedVisibility(type, defaultColumns[type]);
                vis[colIndex] = isVisible;
                localStorage.setItem(storageKeys[type], JSON.stringify(vis));
                applySavedVisibility();
            }

            function applySavedVisibility() {
                // Approval table
                const appVis = getSavedVisibility('approval', defaultColumns.approval);
                for (let i = 0; i < defaultColumns.approval; i++) {
                    const th = document.getElementById(`th_app_${i}`);
                    if (th) th.style.display = appVis[i] ? '' : 'none';
                    const chk = document.getElementById(`chk_app_${i}`);
                    if (chk) chk.checked = appVis[i];
                }
                document.querySelectorAll('#tableApproval tbody tr.approval-row').forEach(row => {
                    for (let i = 0; i < defaultColumns.approval; i++) {
                        const td = row.children[i];
                        if (td) td.style.display = appVis[i] ? '' : 'none';
                    }
                });

                // History table
                const hisVis = getSavedVisibility('history', defaultColumns.history);
                for (let i = 0; i < defaultColumns.history; i++) {
                    const th = document.getElementById(`th_his_${i}`);
                    if (th) th.style.display = hisVis[i] ? '' : 'none';
                    const chk = document.getElementById(`chk_his_${i}`);
                    if (chk) chk.checked = hisVis[i];
                }
                document.querySelectorAll('#tableHistory tbody tr.history-row').forEach(row => {
                    for (let i = 0; i < defaultColumns.history; i++) {
                        const td = row.children[i];
                        if (td) td.style.display = hisVis[i] ? '' : 'none';
                    }
                });
            }

            function initPage() { 
                filterApprovalTable('tableApproval');
                filterApprovalTable('tableHistory');
            }

            document.addEventListener('DOMContentLoaded', initPage);

            if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () { initPage(); });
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






