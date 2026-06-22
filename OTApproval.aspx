<%@ Page Title="OT Approvals" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false"
    CodeBehind="OTApproval.aspx.vb" Inherits="AttendanceHRSoftware.OTApproval" %>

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
                background: rgba(255, 255, 255, 0.8);
                backdrop-filter: blur(12px);
                -webkit-backdrop-filter: blur(12px);
                border-radius: 16px;
                box-shadow: 0 4px 30px rgba(0, 0, 0, 0.03);
                overflow: hidden;
                border: 1px solid rgba(226, 232, 240, 0.8);
                margin-bottom: 24px;
            }

            .table-responsive {
                width: 100%;
                overflow-x: auto;
                -webkit-overflow-scrolling: touch;
            }

            .inventory-table {
                min-width: 1000px;
                width: 100%;
                display: flex;
                flex-direction: column;
            }

            .table-header {
                display: grid;
                background: #f8fafc;
                border-bottom: 1px solid #e2e8f0;
                padding: 14px 20px;
            }

            .inventory-row {
                display: grid;
                align-items: center;
                padding: 14px 20px;
                border-bottom: 1px solid #f1f5f9;
                transition: background-color 0.2s ease;
                background-color: #ffffff;
            }

            .inventory-row:hover {
                background-color: #f8fafc;
            }

            .inventory-row:last-child {
                border-bottom: none;
            }

            /* CSS Grid track definitions matching user request styling */
            .approval-grid {
                grid-template-columns: 1.2fr 2.2fr 1.2fr 1.5fr 1.2fr 2fr 2.2fr 1.4fr 1.4fr;
            }

            .history-grid {
                grid-template-columns: 1.2fr 2.2fr 1.2fr 1.5fr 1.2fr 2fr 2.2fr 1.4fr 1.6fr 1.2fr 1fr;
            }

            .col-header-item {
                display: flex;
                align-items: center;
                gap: 6px;
                font-weight: 700;
                color: #475569;
                font-size: 0.8rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                position: relative;
            }

            .emp-cell {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .avatar {
                width: 38px;
                height: 38px;
                border-radius: 50%;
                background: #f1f5f9;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: 700;
                color: #64748b;
                font-size: 0.95rem;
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
                font-size: 0.9rem;
            }

            .emp-id {
                font-size: 0.75rem;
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
                text-decoration: none !important;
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

            .empty-state {
                padding: 48px 24px;
                text-align: center;
                color: #64748b;
                background: white;
                border-radius: 16px;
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

            .badge-req {
                font-size: 0.75rem;
                padding: 2px 8px;
                border-radius: 9999px;
                font-weight: 600;
                background: #f1f5f9;
                color: #475569;
            }

            /* Custom Dropdowns */
            .filter-dropdown {
                display: none;
                position: absolute;
                top: 100%;
                left: 0;
                background: white;
                border: 1px solid #cbd5e1;
                padding: 10px;
                border-radius: 8px;
                box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
                z-index: 1000;
                min-width: 180px;
                margin-top: 5px;
            }

            .filter-dropdown.show {
                display: block;
            }

            .filter-dropdown input {
                width: 100%;
                padding: 6px 10px;
                border: 1px solid #cbd5e1;
                border-radius: 6px;
                font-size: 0.8rem;
                outline: none;
                font-weight: normal;
                text-transform: none;
                color: #0f172a;
            }

            .filter-trigger {
                cursor: pointer;
                width: 20px;
                height: 20px;
                border-radius: 4px;
                display: flex;
                align-items: center;
                justify-content: center;
                color: #94a3b8;
                transition: all 0.2s ease;
            }

            .filter-trigger:hover {
                background-color: #e2e8f0;
                color: #475569;
            }

            .customize-cols-container {
                position: relative;
                display: inline-block;
            }

            .btn-customize-cols {
                background: #f8fafc;
                border: 1px solid #cbd5e1;
                color: #64748b;
                width: 32px;
                height: 32px;
                border-radius: 8px;
                display: flex;
                align-items: center;
                justify-content: center;
                cursor: pointer;
                transition: all 0.2s ease;
            }

            .btn-customize-cols:hover {
                background: #e2e8f0;
                color: #0f172a;
            }

            .customize-cols-menu {
                display: none;
                position: absolute;
                top: 100%;
                right: 0;
                background: white;
                border: 1px solid #cbd5e1;
                border-radius: 12px;
                box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1);
                padding: 16px;
                z-index: 1100;
                min-width: 220px;
                margin-top: 8px;
            }

            .customize-cols-menu.show {
                display: block;
            }

            .customize-cols-title {
                font-size: 0.8rem;
                font-weight: 700;
                color: #475569;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                margin-bottom: 12px;
                padding-bottom: 6px;
                border-bottom: 1px solid #f1f5f9;
            }

            .col-custom-item {
                display: flex;
                align-items: center;
                gap: 8px;
                padding: 6px 0;
                font-size: 0.85rem;
                color: #334155;
                cursor: pointer;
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

            .modal-body {
                padding: 24px;
                display: flex;
                flex-direction: column;
                gap: 20px;
            }

            .modal-foot {
                padding: 16px 24px;
                background: #f8fafc;
                display: flex;
                justify-content: flex-end;
                border-top: 1px solid #f1f5f9;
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
                transition: all 0.2s;
                text-decoration: none;
                display: flex;
                align-items: center;
            }

            .btn-close-modal:hover {
                background: #f1f5f9;
                color: #1e293b;
            }

            .btn-modal-approve {
                padding: 10px 24px;
                border-radius: 10px;
                font-weight: 600;
                font-size: 0.9rem;
                cursor: pointer;
                transition: all 0.2s;
                text-decoration: none;
                display: flex;
                align-items: center;
                background: linear-gradient(135deg, #10b981 0%, #059669 100%);
                color: white;
                box-shadow: 0 4px 12px rgba(16, 185, 129, 0.2);
                border: none;
            }

            .btn-modal-approve:hover {
                transform: translateY(-2px);
                box-shadow: 0 6px 15px rgba(16, 185, 129, 0.3);
                color: white;
            }

            .btn-modal-reject {
                padding: 10px 24px;
                border-radius: 10px;
                font-weight: 600;
                font-size: 0.9rem;
                cursor: pointer;
                transition: all 0.2s;
                text-decoration: none;
                display: flex;
                align-items: center;
                background: #fff;
                color: #ef4444;
                border: 1.5px solid #fee2e2;
            }

            .btn-modal-reject:hover {
                background: #fef2f2;
                color: #dc2626;
                border-color: #fecaca;
            }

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

            .header-action-group {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .table-custom {
                width: 100%;
                border-collapse: collapse;
            }
            .table-custom th {
                background: #f8fafc;
                padding: 16px;
                color: #64748b;
                font-size: 0.8rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                font-weight: 600;
                border-bottom: 1px solid #e2e8f0;
                white-space: nowrap;
            }
            .table-custom td {
                padding: 16px;
                font-size: 0.95rem;
                color: #334155;
                border-bottom: 1px solid #e2e8f0;
                vertical-align: middle;
            }
            .table-custom tbody tr.approval-row:hover {
                background: #f1f5f9;
            }
            .table-custom tbody tr:last-child td {
                border-bottom: none;
            }

            @media (max-width: 768px) {
                .table-custom thead {
                    display: none;
                }
                .table-custom tbody tr.approval-row {
                    display: flex;
                    flex-direction: column;
                    background: #fff;
                    border: 1px solid #e2e8f0;
                    border-radius: 12px;
                    margin-bottom: 16px;
                    box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
                    padding: 0;
                }
                .table-custom tbody tr.approval-row:hover {
                    transform: translateY(-2px);
                    box-shadow: 0 8px 12px -1px rgba(0, 0, 0, 0.1);
                }
                .table-custom td {
                    display: flex;
                    justify-content: space-between;
                    align-items: center;
                    padding: 12px 16px;
                    border-bottom: 1px solid #f1f5f9;
                }
                .table-custom td:before {
                    content: attr(data-label);
                    font-size: 0.75rem;
                    font-weight: 700;
                    color: #64748b;
                    text-transform: uppercase;
                }
                .table-custom td:last-child {
                    justify-content: center;
                    background: #f8fafc;
                    border-radius: 0 0 12px 12px;
                }
                .table-custom td:last-child:before {
                    display: none;
                }
            }
        
            /* Column Filter Trigger and Dropdown Styles */
            .col-filter-container {
                display: flex;
                align-items: center;
                gap: 8px;
                position: relative;
                width: 100%;
            }

            .filter-trigger {
                cursor: pointer;
                width: 24px;
                height: 24px;
                background: #f1f5f9;
                border-radius: 6px;
                display: flex;
                align-items: center;
                justify-content: center;
                color: #64748b;
                transition: 0.2s;
                font-size: 0.8rem;
            }

            .filter-trigger:hover {
                background: #e2e8f0;
                color: #0f172a;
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
                text-transform: none;
                letter-spacing: normal;
                min-width: 180px;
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

        <div class="container-fluid py-4">
            <div class="approval-header">
                <div class="d-flex align-items-center gap-3">
                    <div style="display: flex; align-items: center; gap: 12px;">
                        <a href="RequestsNotification.aspx" class="btn btn-light" style="width: 40px; height: 40px; border-radius: 10px; display: flex; align-items: center; justify-content: center; border: 1px solid #e2e8f0; color: #64748b; transition: all 0.2s; text-decoration: none;"><i class="fas fa-arrow-left"></i></a>
                    <h1 class="approval-title" style="margin: 0;">OT Registration Approvals</h1>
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
                    <asp:UpdatePanel ID="upStats" runat="server" UpdateMode="Conditional">
<ContentTemplate>
<div class="header-stats" style="display: flex; gap: 15px;">
                    <div class="stat-item" style="background: #eef2ff; border: 1px solid #c7d2fe; padding: 4px 12px; border-radius: 8px; text-align: center; min-width: 120px;">
                        <div style="font-size: 0.65rem; font-weight: 800; color: #3730a3; text-transform: uppercase;">Total OT Requests</div>
                        <span style="font-size: 1.1rem; font-weight: 800; color: #312e81;"><asp:Literal ID="litTotalRequests" runat="server" Text="0"></asp:Literal></span>
                    </div>
                </div>
</ContentTemplate>
</asp:UpdatePanel>
        
                </div>    </div>

            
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
                                                <span>OT DATE</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppDate')"></i>
                                                <div id="filterAppDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="2" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_3">
                                            <div class="col-filter-container">
                                                <span>PUNCH TIMES</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppPunch')"></i>
                                                <div id="filterAppPunch" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="3" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_4">
                                            <div class="col-filter-container">
                                                <span>HOURS</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppHours')"></i>
                                                <div id="filterAppHours" class="filter-dropdown" onclick="event.stopPropagation()">
                                                    <input type="text" data-col="4" placeholder="Search..." onkeyup="filterApprovalTable('tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_5">
                                            <div class="col-filter-container">
                                                <span>REASON</span>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterAppReason')"></i>
                                                <div id="filterAppReason" class="filter-dropdown" onclick="event.stopPropagation()">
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
                                                <td data-label="OT DATE" class="fw-bold text-dark"><%# Eval("OTDate") %></td>
                                                <td data-label="PUNCH TIMES" style="font-size: 0.85rem; color: #475569; font-weight: 600;"><%# Eval("OTTime") %></td>
                                                <td data-label="HOURS" class="fw-bold text-primary"><%# Eval("OTHours") %></td>
                                                <td data-label="REASON"><%# Eval("Reason") %></td>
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
                                <p style="font-size: 0.875rem; color: #64748b; margin: 0; text-align: center;">There are no pending ot requests to approve.</p>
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
                                <asp:Panel ID="pnlEmptyHistory" runat="server" Visible="false">
                                    <div class="empty-state">
                                        <i class="fas fa-history"></i>
                                        <h3>No History Yet</h3>
                                        <p>Your processed requests will appear here once you approve or reject them.</p>
                                    </div>
                                </asp:Panel>

                                <asp:Panel ID="tableHistoryWrapper" runat="server" CssClass="table-responsive">
                                        
                                    <div class="inventory-table" id="tblHistory">
                                        <div class="table-header history-grid">
                                            <div class="col-header-item" id="th_his_0">Req No</div>
                                            <div class="col-header-item" id="th_his_1">
                                                Employee
                                                <div class="filter-trigger" onclick="toggleFilter(event, 'fd_his_1')">
                                                    <i class="fas fa-bars"></i>
                                                </div>
                                                <div class="filter-dropdown" id="fd_his_1">
                                                    <input type="text" data-col="1" placeholder="Search employee..." oninput="filterApprovalTable('tblHistory')">
                                                </div>
                                            </div>
                                            <div class="col-header-item" id="th_his_2">
                                                OT Date
                                                <div class="filter-trigger" onclick="toggleFilter(event, 'fd_his_2')">
                                                    <i class="fas fa-bars"></i>
                                                </div>
                                                <div class="filter-dropdown" id="fd_his_2">
                                                    <input type="text" data-col="2" placeholder="Search date..." oninput="filterApprovalTable('tblHistory')">
                                                </div>
                                            </div>
                                            <div class="col-header-item" id="th_his_3">Time</div>
                                            <div class="col-header-item" id="th_his_4">OT Hours</div>
                                            <div class="col-header-item" id="th_his_5">Reason</div>
                                            <div class="col-header-item" id="th_his_6">Details</div>
                                            <div class="col-header-item" id="th_his_7">Requested On</div>
                                            <div class="col-header-item" id="th_his_8">Processed By</div>
                                            <div class="col-header-item" id="th_his_9">Status</div>
                                            <div class="col-header-item" id="th_his_10">Action</div>
                                        </div>

                                        <asp:Repeater ID="rpApprovalHistory" runat="server" OnItemCommand="Repeater_ItemCommand">
                                            <ItemTemplate>
                                                <div class="inventory-row history-row history-grid">
                                                    <div class="col-val req-no-val"><%# Eval("RequestNo") %></div>
                                                    <div class="col-val">
                                                        <div class="emp-cell">
                                                            <div class="avatar">
                                                                <%# GetAvatarHtml(Eval("PhotoPath"), Eval("EmployeeName")) %>
                                                            </div>
                                                            <div>
                                                                <div class="emp-name"><%# Eval("EmployeeName") %></div>
                                                                <div class="emp-id"><%# Eval("EmployeeId") %> | <%# Eval("Branch") %></div>
                                                            </div>
                                                        </div>
                                                    </div>
                                                    <div class="col-val"><%# Eval("OTDate") %></div>
                                                    <div class="col-val"><%# Eval("OTTime") %></div>
                                                    <div class="col-val"><%# Eval("OTHours") %> hrs</div>
                                                    <div class="col-val"><%# Eval("Reason") %></div>
                                                    <div class="col-val" style="font-size:0.85rem;"><%# Eval("Details") %></div>
                                                    <div class="col-val" style="font-size:0.85rem; color:#64748b;"><%# Eval("RequestDateTime") %></div>
                                                    <div class="col-val">
                                                        <div style="font-weight:600; color:#0f172a;"><%# Eval("ProcessedBy") %></div>
                                                        <div style="font-size:0.75rem; color:#64748b;"><%# Eval("ProcessedAt") %></div>
                                                    </div>
                                                    <div class="col-val">
                                                        <div class='status-badge status-<%# Eval("UserStatus").ToString().ToLower() %>'>
                                                            <i class='fas <%# If(Eval("UserStatus").ToString() = "Approved", "fa-check-circle", "fa-times-circle") %>'></i>
                                                            <%# Eval("UserStatus") %>
                                                        </div>
                                                    </div>
                                                    <div class="col-val">
                                                        <asp:LinkButton ID="btnViewDetails" runat="server"
                                                            CssClass="btn-action"
                                                            style="background:#f8fafc; color:#64748b; border:1px solid #e2e8f0;"
                                                            CommandName="ShowModal"
                                                            CommandArgument='<%# Eval("RequestNo") %>'>
                                                            <i class="fas fa-eye"></i> View
                                                        </asp:LinkButton>
                                                    </div>
                                                </div>
                                            </ItemTemplate>
                                        </asp:Repeater>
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
                            <h3>Request Details</h3>
                        </div>
                        <div class="modal-body">
                            <!-- Request Info Card -->
                            <div class="modal-info-card">
                                <div class="info-item info-full">
                                    <div class="emp-cell">
                                        <div class="avatar">
                                            <asp:Literal ID="litModalAvatar" runat="server" />
                                        </div>
                                        <div>
                                            <div class="emp-name">
                                                <asp:Label ID="lblModalEmpName" runat="server" />
                                            </div>
                                            <div class="emp-id">
                                                <asp:Label ID="lblModalEmpIdBranch" runat="server" />
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="info-item">
                                    <span class="info-label">Req No</span>
                                    <span class="info-value">
                                        <asp:Label ID="lblModalReqNo" runat="server" />
                                    </span>
                                </div>
                                <div class="info-item">
                                    <span class="info-label">OT Date</span>
                                    <span class="info-value">
                                        <asp:Label ID="lblModalOTDate" runat="server" />
                                    </span>
                                </div>
                                <div class="info-item">
                                    <span class="info-label">OT Hours</span>
                                    <span class="info-value">
                                        <asp:Label ID="lblModalOTHours" runat="server" />
                                    </span>
                                </div>
                                <div class="info-item">
                                    <span class="info-label">Requested On</span>
                                    <span class="info-value">
                                        <asp:Label ID="lblModalRequestedOn" runat="server" />
                                    </span>
                                </div>
                                <div class="info-item info-full">
                                    <span class="info-label">Reason</span>
                                    <span class="info-value">
                                        <asp:Label ID="lblModalReason" runat="server" />
                                    </span>
                                </div>
                                <div class="info-item info-full">
                                    <span class="info-label">Details</span>
                                    <span class="info-value">
                                        <asp:Label ID="lblModalDetails" runat="server" />
                                    </span>
                                </div>
                                <div class="info-item info-full" id="divProcessedBy" runat="server" visible="false"
                                    style="border-top: 1px dashed #e2e8f0; padding-top: 12px; margin-top: 4px;">
                                    <span class="info-label">Processed By</span>
                                    <div class="info-value">
                                        <asp:Label ID="lblModalProcessedBy" runat="server" />
                                    </div>
                                    <div style="font-size: 0.8rem; color: #64748b; font-weight: normal;">
                                        <asp:Label ID="lblModalProcessedAt" runat="server" />
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="modal-foot" style="gap: 12px;">
                            <asp:LinkButton ID="btnCloseModal" runat="server" CssClass="btn-close-modal"
                                OnClick="btnCloseModal_Click">Close</asp:LinkButton>
                            <asp:LinkButton ID="btnModalReject" runat="server" CssClass="btn-modal-reject"
                                OnClick="btnModalReject_Click">
                                <i class="fas fa-times me-2"></i> Reject
                            </asp:LinkButton>
                            <asp:LinkButton ID="btnModalApprove" runat="server" CssClass="btn-modal-approve"
                                OnClick="btnModalApprove_Click">
                                <i class="fas fa-check me-2"></i> Approve
                            </asp:LinkButton>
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

            const defaultColumns = {
                approval: 8,
                history: 10
            };

            function getSavedVisibility(type, count) {
                const saved = localStorage.getItem(`cols_ot_${type}`);
                if (saved) {
                    try { return JSON.parse(saved); } catch (e) {}
                }
                return new Array(count).fill(true);
            }

            function saveVisibility(type, state) {
                localStorage.setItem(`cols_ot_${type}`, JSON.stringify(state));
            }

            function applySavedVisibility() {
                // Apply approval visibility
                const appVisibility = getSavedVisibility('approval', defaultColumns.approval);
                const appHeader = document.querySelector('.table-header.approval-grid');
                if (appHeader) {
                    for (let i = 2; i <= 7; i++) {
                        const th = document.getElementById(`th_app_${i}`);
                        if (th) {
                            th.style.display = appVisibility[i] ? '' : 'none';
                        }
                        const chk = document.getElementById(`chk_app_${i}`);
                        if (chk) chk.checked = appVisibility[i];
                    }

                    // Grid template calculation
                    let gridTemplate = "";
                    const widths = ['1.2fr', '2.2fr', '1.2fr', '1.5fr', '1.2fr', '2fr', '2.2fr', '1.4fr', '1.4fr'];
                    let visibleWidths = [];
                    for (let i = 0; i < widths.length; i++) {
                        if (i < 2 || i > 7 || appVisibility[i]) {
                            visibleWidths.push(widths[i]);
                        }
                    }
                    gridTemplate = visibleWidths.join(' ');
                    
                    appHeader.style.setProperty('grid-template-columns', gridTemplate, 'important');
                    document.querySelectorAll('.inventory-row.approval-row').forEach(row => {
                        row.style.setProperty('grid-template-columns', gridTemplate, 'important');
                        let visibleIdx = 0;
                        for (let i = 0; i < widths.length; i++) {
                            const td = row.children[i];
                            if (td) {
                                if (i < 2 || i > 7 || appVisibility[i]) {
                                    td.style.display = '';
                                } else {
                                    td.style.display = 'none';
                                }
                            }
                        }
                    });
                }

                // Apply history visibility
                const hisVisibility = getSavedVisibility('history', defaultColumns.history);
                const hisHeader = document.querySelector('.table-header.history-grid');
                if (hisHeader) {
                    for (let i = 2; i <= 9; i++) {
                        const th = document.getElementById(`th_his_${i}`);
                        if (th) {
                            th.style.display = hisVisibility[i] ? '' : 'none';
                        }
                        const chk = document.getElementById(`chk_his_${i}`);
                        if (chk) chk.checked = hisVisibility[i];
                    }

                    // Grid template calculation
                    let gridTemplate = "";
                    const widths = ['1.2fr', '2.2fr', '1.2fr', '1.5fr', '1.2fr', '2fr', '2.2fr', '1.4fr', '1.6fr', '1.2fr', '1fr'];
                    let visibleWidths = [];
                    for (let i = 0; i < widths.length; i++) {
                        if (i < 2 || i > 9 || hisVisibility[i]) {
                            visibleWidths.push(widths[i]);
                        }
                    }
                    gridTemplate = visibleWidths.join(' ');

                    hisHeader.style.setProperty('grid-template-columns', gridTemplate, 'important');
                    document.querySelectorAll('.inventory-row.history-row').forEach(row => {
                        row.style.setProperty('grid-template-columns', gridTemplate, 'important');
                        for (let i = 0; i < widths.length; i++) {
                            const td = row.children[i];
                            if (td) {
                                if (i < 2 || i > 9 || hisVisibility[i]) {
                                    td.style.display = '';
                                } else {
                                    td.style.display = 'none';
                                }
                            }
                        }
                    });
                }
            }

            function toggleColVisibility(type, colIndex, isVisible) {
                const vis = getSavedVisibility(type, defaultColumns[type]);
                vis[colIndex] = isVisible;
                saveVisibility(type, vis);
                applySavedVisibility();
            }

            function toggleCustomizeMenu(e, menuId) {
                if (e) e.stopPropagation();
                const menu = document.getElementById(menuId);
                const isShow = menu.classList.contains('show');
                closeAllDropdowns();
                if (!isShow) {
                    menu.classList.add('show');
                }
            }

            function toggleFilter(e, filterId) {
                if (e) e.stopPropagation();
                const dropdown = document.getElementById(filterId);
                const isShow = dropdown.classList.contains('show');
                closeAllDropdowns();
                if (!isShow) {
                    dropdown.classList.add('show');
                    setTimeout(() => {
                        const inp = dropdown.querySelector('input');
                        if (inp) inp.focus();
                    }, 50);
                }
            }

            function closeAllDropdowns() {
                document.querySelectorAll('.filter-dropdown').forEach(m => m.classList.remove('show'));
                document.querySelectorAll('.customize-cols-menu').forEach(m => m.classList.remove('show'));
            }

            document.addEventListener('click', function (e) {
                if (!e.target.closest('.filter-dropdown') && !e.target.closest('.filter-trigger') &&
                    !e.target.closest('.customize-cols-menu') && !e.target.closest('.btn-customize-cols')) {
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
                let header, inputs, rows;
                
                if (table.tagName && table.tagName.toLowerCase() === 'table') {
                    header = table.querySelector('thead');
                    inputs = header ? header.querySelectorAll('.filter-dropdown input') : [];
                    rows = table.querySelectorAll('tbody tr.approval-row');
                } else {
                    header = table.querySelector('.table-header');
                    inputs = header ? header.querySelectorAll('.filter-dropdown input') : [];
                    rows = table.querySelectorAll('.inventory-row.history-row');
                }
                
                let visibleRows = [];
                rows.forEach(row => {
                    let show = true;
                    inputs.forEach(inp => {
                        const filterVal = inp.value.toLowerCase().trim();
                        const colIdx = parseInt(inp.getAttribute('data-col'));
                        if (filterVal !== "") {
                            // Find cell based on structure
                            const cell = table.tagName && table.tagName.toLowerCase() === 'table' ? row.children[colIdx] : row.children[colIdx];
                            if (cell) {
                                const text = cell.textContent.toLowerCase() || cell.innerText.toLowerCase();
                                if (text.indexOf(filterVal) === -1) {
                                    show = false;
                                }
                            }
                        }
                    });
                    
                    if (show) {
                        visibleRows.push(row);
                    } else {
                        row.style.setProperty('display', 'none', 'important');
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
                const tableId = type === 'approval' ? 'tableApproval' : 'tblHistory';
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
                        row.style.setProperty('display', '', 'important');
                    } else {
                        row.style.setProperty('display', 'none', 'important');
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

            function initPage() { 
                filterApprovalTable('tableApproval');
                filterApprovalTable('tblHistory');
            }

            // Restore state on DOM Load & update panel updates
            document.addEventListener('DOMContentLoaded', initPage);
            if (typeof (Sys) !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(initPage);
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






