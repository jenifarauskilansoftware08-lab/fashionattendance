<%@ Page Title="Half Day Approvals" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false"
    CodeBehind="HalfDayApproval.aspx.vb" Inherits="AttendanceHRSoftware.HalfDayApproval" %>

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
                border-collapse: separate;
                border-spacing: 0 8px;
                margin-top: -8px;
            }

            .table-custom th {
                background: #f8fafc;
                color: #64748b;
                font-weight: 700;
                font-size: 0.75rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                padding: 12px 16px;
                border-bottom: 2px solid #e2e8f0;
                white-space: nowrap;
            }

            .table-custom td {
                background: #ffffff;
                padding: 16px;
                vertical-align: middle;
                border-top: 1px solid #f1f5f9;
                border-bottom: 1px solid #f1f5f9;
                color: #334155;
                font-size: 0.9rem;
            }

            .table-custom td:first-child {
                border-left: 1px solid #f1f5f9;
                border-top-left-radius: 12px;
                border-bottom-left-radius: 12px;
            }

            .table-custom td:last-child {
                border-right: 1px solid #f1f5f9;
                border-top-right-radius: 12px;
                border-bottom-right-radius: 12px;
            }

            .table-custom tr.approval-row, .table-custom tr.history-row {
                box-shadow: 0 2px 4px rgba(0,0,0,0.02);
                transition: all 0.2s ease;
            }

            .table-custom tr.approval-row:hover, .table-custom tr.history-row:hover {
                transform: translateY(-2px);
                box-shadow: 0 4px 12px rgba(0,0,0,0.05);
            }

            .col-filter-container {
                display: flex;
                align-items: center;
                justify-content: flex-start; gap: 8px;
                position: relative;
            }

            .header-content {
                display: flex;
                align-items: center;
                gap: 8px;
                cursor: pointer;
                user-select: none;
                flex-grow: 1;
            }

            .filter-trigger {
                color: #94a3b8;
                cursor: pointer;
                padding: 4px;
                border-radius: 4px;
                transition: all 0.2s;
            }

            .filter-trigger:hover, .filter-trigger.active {
                color: #3b82f6;
                background: #eff6ff;
            }

            .filter-dropdown {
                display: none;
                position: absolute;
                top: 100%;
                left: 0;
                margin-top: 8px;
                background: white;
                border: 1px solid #e2e8f0;
                border-radius: 8px;
                padding: 8px;
                box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1);
                z-index: 50;
                min-width: 200px;
            }

            .filter-dropdown.show {
                display: block;
            }

            .filter-input {
                width: 100%;
                padding: 8px 12px;
                border: 1px solid #cbd5e1;
                border-radius: 6px;
                font-size: 0.85rem;
                outline: none;
            }

            .filter-input:focus {
                border-color: #3b82f6;
                box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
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
                .table-custom thead {
                    display: none;
                }
                
                .table-custom tr {
                    display: block;
                    margin-bottom: 1rem;
                    background: white;
                    border-radius: 12px;
                    border: 1px solid #e2e8f0;
                    padding: 8px;
                }
                
                .table-custom td {
                    display: flex;
                    justify-content: space-between;
                    align-items: center;
                    padding: 12px 8px;
                    border: none !important;
                    border-bottom: 1px solid #f1f5f9 !important;
                    text-align: right;
                }
                
                .table-custom td:last-child {
                    border-bottom: none !important;
                }
                
                .table-custom td::before {
                    content: attr(data-label);
                    font-weight: 700;
                    color: #64748b;
                    font-size: 0.75rem;
                    text-transform: uppercase;
                }

                .table-custom td > div {
                    text-align: right;
                }

                .emp-cell {
                    flex-direction: row-reverse;
                }

                .emp-cell > div {
                    text-align: right;
                }
                
                .actions-column {
                    justify-content: flex-end;
                }
                
                .approval-container {
                    padding: 0;
                }
                
                .stat-card {
                    width: 100%;
                    justify-content: flex-start;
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



            /* Responsive CSS Grid Table Framework */
            .card-table-wrapper {
                display: flex;
                flex-direction: column;
                width: 100%;
                background: #ffffff;
            }

            .table-header {
                display: grid;
                background: #f8fafc;
                padding: 14px 24px;
                font-size: 0.75rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #64748b;
                font-weight: 700;
                border-bottom: 1px solid #e2e8f0;
                align-items: center;
            }

            .table-body {
                display: flex;
                flex-direction: column;
            }

            .inventory-row {
                display: grid;
                padding: 16px 24px;
                font-size: 0.9rem;
                color: #334155;
                border-bottom: 1px solid #f1f5f9;
                align-items: center;
                background: #ffffff;
                transition: all 0.2s ease;
            }

            .inventory-row:hover {
                background: #f8fafc;
            }

            .inventory-row:last-child {
                border-bottom: none;
            }

            /* Custom Grid Templates for Half Day */
            .approval-grid {
                grid-template-columns: 1.2fr 2.5fr 1.8fr 1.5fr 2fr 2fr 2.5fr !important;
            }

            .history-grid {
                grid-template-columns: 1.2fr 2.5fr 1.8fr 1.5fr 1.5fr 2fr 1.5fr !important;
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

            @media (max-width: 1024px) {
                .approval-grid, .history-grid {
                    grid-template-columns: 1fr !important;
                    gap: 0;
                    padding: 0 !important;
                }
                
                .table-header {
                    display: none; /* Hide header on mobile view */
                }
                
                .inventory-row {
                    border-radius: 12px;
                    margin: 16px;
                    padding: 16px !important;
                    border: 1px solid #e2e8f0;
                    box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);
                    background: #fff;
                }

                .inventory-row > div {
                    display: flex;
                    justify-content: space-between;
                    align-items: flex-start;
                    padding: 10px 0;
                    border-bottom: 1px dashed #f1f5f9;
                    gap: 16px;
                }

                .inventory-row > div:last-child {
                    border-bottom: none;
                    margin-top: 8px;
                    padding-bottom: 0;
                }

                .inventory-row > div::before {
                    content: attr(data-label);
                    font-weight: 700;
                    color: #64748b;
                    font-size: 0.75rem;
                    text-transform: uppercase;
                    flex-shrink: 0;
                    margin-top: 2px;
                }
                
                .inventory-row > div > * {
                    text-align: right;
                }
                
                .emp-cell {
                    flex-direction: row-reverse;
                    text-align: right;
                    gap: 12px;
                }

                .action-cell {
                    flex-direction: column;
                    align-items: stretch !important;
                    justify-content: center !important;
                    gap: 10px;
                }

                .action-cell::before {
                    display: none !important;
                }

                .action-cell .btn-action, 
                .action-cell .status-badge {
                    width: 100%;
                    justify-content: center;
                }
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
            }

            /* HSL Color Tailored Dropdown Filter Systems */
            .col-filter-container {
                display: inline-flex;
                align-items: center;
                gap: 8px;
                position: relative;
                width: max-content;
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
                transition: all 0.2s ease;
                font-size: 0.75rem;
            }

            .filter-trigger:hover {
                background: #e2e8f0;
                color: #0f172a;
            }

            .filter-dropdown {
                display: none;
                position: absolute;
                top: calc(100% + 8px);
                left: 0;
                background: #ffffff;
                border: 1px solid #cbd5e1;
                padding: 12px;
                border-radius: 10px;
                box-shadow: 0 10px 25px -5px rgba(0,0,0,0.1), 0 8px 10px -6px rgba(0,0,0,0.05);
                z-index: 1000;
                min-width: 220px;
                text-transform: none;
                font-weight: normal;
            }

            .filter-dropdown.pull-right {
                left: auto;
                right: 0;
            }

            .filter-dropdown.show {
                display: block;
                animation: slideDown 0.2s cubic-bezier(0.16, 1, 0.3, 1);
            }

            .filter-dropdown input[type="text"] {
                width: 100%;
                padding: 8px 12px;
                border: 1px solid #cbd5e1;
                border-radius: 6px;
                white-space: nowrap;
                flex-shrink: 0;
                font-size: 0.85rem;
                outline: none;
                color: #0f172a;
                background: #f8fafc;
                transition: all 0.2s ease;
            }

            .filter-dropdown input[type="text"]:focus {
                border-color: #f97316;
                background: #ffffff;
                box-shadow: 0 0 0 3px rgba(249, 115, 22, 0.15);
            }

            /* Customizer Panel styles */
            .dropdown-header-title {
                font-size: 0.75rem;
                font-weight: 700;
                color: #94a3b8;
                text-transform: uppercase;
                margin-bottom: 8px;
                letter-spacing: 0.05em;
            }

            .dropdown-checkbox-item {
                display: flex;
                align-items: center;
                gap: 8px;
                padding: 6px 0;
                cursor: pointer;
            }

            .dropdown-checkbox-item input[type="checkbox"] {
                width: 16px;
                height: 16px;
                accent-color: #f97316;
                cursor: pointer;
            }

            .dropdown-checkbox-item label {
                font-size: 0.85rem;
                color: #334155;
                margin: 0;
                cursor: pointer;
                font-weight: 500;
            }

            @keyframes slideDown {
                from { opacity: 0; transform: translateY(-4px); }
                to { opacity: 1; transform: translateY(0); }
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
                color: #ef4444;
                border: 1px solid #fee2e2;
            }

            .btn-reject:hover {
                background: #ef4444;
                color: white;
                border-color: #ef4444;
            }

            .btn-view-history {
                background: #f0f9ff;
                color: #0369a1;
                border: 1px solid #e0f2fe;
            }

            .btn-view-history:hover {
                background: #0ea5e9;
                color: white;
                border-color: #0ea5e9;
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

            .status-waiting {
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
                background: linear-gradient(135deg, #f97316, #ea580c);
                color: white;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            .modal-head h3 {
                margin: 0;
                font-size: 1.1rem;
                font-weight: 700;
            }

            .progress-badge {
                background: rgba(255, 255, 255, 0.2);
                padding: 4px 12px;
                border-radius: 99px;
                font-size: 0.75rem;
                font-weight: 700;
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
                color: #64748b;
                font-weight: 700;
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
            }

            .btn-mini-accept {
                background: #dcfce7;
                color: #15803d;
            }

            .btn-mini-reject {
                background: #fee2e2;
                color: #dc2626;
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

            /* Accordion Styles */
            .history-accordion {
                margin-top: 16px;
                border: 1px solid #e2e8f0;
                border-radius: 16px;
                background: #fff;
            }

            .accordion-header {
                padding: 20px 24px;
                background: #f8fafc;
                display: flex;
                justify-content: space-between;
                align-items: center;
                cursor: pointer;
            }

            .accordion-title-group {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .accordion-title-group i {
                color: #f97316;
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

            /* Modal Info Card Styles */
            .modal-info-card {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 12px;
            }

            .info-item {
                background: #f8fafc;
                border-radius: 10px;
                padding: 12px 14px;
                display: flex;
                flex-direction: column;
                gap: 4px;
            }

            .info-item.info-full {
                grid-column: 1 / -1;
            }

            .info-label {
                font-size: 0.72rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #94a3b8;
                font-weight: 700;
            }

            .info-value {
                font-size: 0.95rem;
                font-weight: 600;
                color: #1e293b;
            }
        </style>

        <div class="container-fluid py-4 px-3 px-md-4">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center mb-4 gap-3">
                <div style="display: flex; align-items: center; gap: 12px;">
                    <a href="RequestsNotification.aspx" style="color: #64748b; text-decoration: none; margin-right: 15px; font-size: 1.4rem; transition: color 0.2s;" onmouseover="this.style.color='#0f172a'" onmouseout="this.style.color='#64748b'" title="Go Back"><i class="fas fa-arrow-left"></i></a>
                    <h1 class="approval-title m-0">Half Day Approvals</h1>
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
                        <div style="font-size: 0.65rem; font-weight: 800; color: #3730a3; text-transform: uppercase;">Total Half Day Requests</div>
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
                                                <div class="header-content" onclick="sortTable('tableApproval', 0)">
                                                    <span>REQ NO</span>
                                                    
                                                </div>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterApp0')"></i>
                                                  <div id="filterApp0" class="filter-dropdown" onclick="event.stopPropagation()">
                                                      <input type="text" class="filter-input" data-col="0" placeholder="Filter Req No..." onkeyup="filterApprovalTable(this, 'tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_1">
                                            <div class="col-filter-container">
                                                <div class="header-content" onclick="sortTable('tableApproval', 1)">
                                                    <span>EMPLOYEE</span>
                                                    
                                                </div>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterApp1')"></i>
                                                  <div id="filterApp1" class="filter-dropdown" onclick="event.stopPropagation()">
                                                      <input type="text" class="filter-input" data-col="1" placeholder="Filter Employee..." onkeyup="filterApprovalTable(this, 'tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_2">
                                            <div class="col-filter-container">
                                                <div class="header-content" onclick="sortTable('tableApproval', 2)">
                                                    <span>HALF DAY DATE</span>
                                                    
                                                </div>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterApp2')"></i>
                                                  <div id="filterApp2" class="filter-dropdown" onclick="event.stopPropagation()">
                                                      <input type="text" class="filter-input" data-col="2" placeholder="Filter Date..." onkeyup="filterApprovalTable(this, 'tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_3">
                                            <div class="col-filter-container">
                                                <div class="header-content" onclick="sortTable('tableApproval', 3)">
                                                    <span>SESSION</span>
                                                    
                                                </div>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterApp3')"></i>
                                                  <div id="filterApp3" class="filter-dropdown" onclick="event.stopPropagation()">
                                                      <input type="text" class="filter-input" data-col="3" placeholder="Filter Session..." onkeyup="filterApprovalTable(this, 'tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_4">
                                            <div class="col-filter-container">
                                                <div class="header-content" onclick="sortTable('tableApproval', 4)">
                                                    <span>REASON</span>
                                                    
                                                </div>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterApp4')"></i>
                                                  <div id="filterApp4" class="filter-dropdown" onclick="event.stopPropagation()">
                                                      <input type="text" class="filter-input" data-col="4" placeholder="Filter Reason..." onkeyup="filterApprovalTable(this, 'tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th id="th_app_5">
                                            <div class="col-filter-container">
                                                <div class="header-content" onclick="sortTable('tableApproval', 5)">
                                                    <span>REQUESTED ON</span>
                                                    
                                                </div>
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterApp5')"></i>
                                                  <div id="filterApp5" class="filter-dropdown" onclick="event.stopPropagation()">
                                                      <input type="text" class="filter-input" data-col="5" placeholder="Filter Request Date..." onkeyup="filterApprovalTable(this, 'tableApproval')" />
                                                </div>
                                            </div>
                                        </th>
                                        <th class="actions-column">
                                            <div style="display: flex; justify-content: center; align-items: center;">
                                                <span>ACTIONS</span>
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
                                                                                                <td data-label="HALF DAY DATE" class="fw-bold text-dark"><%# Eval("HalfDayDate") %></td>
                                                <td data-label="SESSION"><%# Eval("Session") %></td>
                                                <td data-label="REASON"><%# Eval("Reason") %></td>
                                                <td data-label="REQUESTED ON"><span style="font-size: 0.85rem; color:#64748b;"><%# Eval("RequestDateTime") %></span></td>
                                                <td data-label="ACTIONS">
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
                                <p style="font-size: 0.875rem; color: #64748b; margin: 0; text-align: center;">There are no pending half day requests to approve.</p>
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
                    <div id="pag_history_rows" onclick="event.stopPropagation()" style="display: flex; align-items: center; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 8px 16px;">
                        <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Rows:</span>
                        <select onchange="changeRowsPerPage('history', this.value)" style="margin-left: 8px; border: 1px solid #cbd5e1; border-radius: 6px; padding: 4px 8px; font-size: 0.85rem; color: #0f172a; outline: none; cursor: pointer;">
                            <option value="5">5</option>
                            <option value="10" selected>10</option>
                            <option value="25">25</option>
                            <option value="50">50</option>
                        </select>
                    </div>
                    <div class="stat-item" onclick="event.stopPropagation()" style="background: #eef2ff; border: 1px solid #c7d2fe; padding: 8px 16px; border-radius: 12px; text-align: center; min-width: 120px; display: flex; flex-direction: column; justify-content: center;">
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
            <asp:UpdatePanel ID="upHistory" runat="server" UpdateMode="Conditional">
<ContentTemplate>
<div class="history-accordion open" id="historyAccordion">
                <div class="accordion-header" onclick="toggleHistory()">
                    <div class="accordion-title-group">
                        <i class="fas fa-history"></i>
                        <h2>Approval History</h2>
                    </div>
                    
                    <i class="fas fa-chevron-down accordion-icon"></i>
                </div>
                <div class="accordion-content">
                    
                            <asp:Panel ID="pnlEmptyHistory" runat="server" CssClass="empty-state" Visible="false">
                                <i class="fas fa-info-circle"></i>
                                <h3>No History</h3>
                                <p>There is no processed half day history available.</p>
                            </asp:Panel>

                            <asp:Panel ID="tableHistoryWrapper" runat="server" Visible="true">
                                <div class="table-responsive">
                                    <asp:Repeater ID="rpApprovalHistory" runat="server" OnItemCommand="Repeater_ItemCommand">
                                        <HeaderTemplate>
                                    
                                                <table id="tableHistory" class="table-custom">
                                                    <thead>
                                                        <tr>
                                                            <th id="th_hist_0"><div class="col-filter-container"><span>Req No</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistReq')"></i><div id="filterHistReq" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="0" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_1"><div class="col-filter-container"><span>Employee</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistEmp')"></i><div id="filterHistEmp" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="1" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_2"><div class="col-filter-container"><span>Date</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistDate')"></i><div id="filterHistDate" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="2" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_3"><div class="col-filter-container"><span>Reason</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistReason')"></i><div id="filterHistReason" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="3" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_4"><div class="col-filter-container"><span>Status</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistStatus')"></i><div id="filterHistStatus" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="4" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_5"><div class="col-filter-container"><span>Processed By</span><i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterHistProcessed')"></i><div id="filterHistProcessed" class="filter-dropdown" onclick="event.stopPropagation()"><input type="text" data-col="5" placeholder="Search..." onkeyup="filterApprovalTable('tableHistory')" /></div></div></th>
                                                            <th id="th_hist_6" style="text-align: right;">
                                                                <div class="col-filter-container" style="justify-content: flex-end;">
                                                                    <span>Action</span>
                                                                    <i class="fas fa-cog filter-trigger" onclick="toggleCustomizeMenu(event, 'customizeHistMenu')"></i>
                                                                    <div id="customizeHistMenu" class="filter-dropdown pull-right" onclick="event.stopPropagation()">
                                                                        <div class="dropdown-header-title">Customize Columns</div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_0" checked onclick="toggleColVisibility('history', 0, this.checked)" /><label for="chk_hist_0">Req No</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_1" checked onclick="toggleColVisibility('history', 1, this.checked)" /><label for="chk_hist_1">Employee</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_2" checked onclick="toggleColVisibility('history', 2, this.checked)" /><label for="chk_hist_2">Date</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_3" checked onclick="toggleColVisibility('history', 3, this.checked)" /><label for="chk_hist_3">Reason</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_4" checked onclick="toggleColVisibility('history', 4, this.checked)" /><label for="chk_hist_4">Status</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_5" checked onclick="toggleColVisibility('history', 5, this.checked)" /><label for="chk_hist_5">Processed By</label></div>
                                                                        <div class="dropdown-checkbox-item"><input type="checkbox" id="chk_hist_6" checked onclick="toggleColVisibility('history', 6, this.checked)" /><label for="chk_hist_6">Action</label></div>
                                                                    </div>
                                                                </div>
                                                            </th>
                                                        </tr>
                                                    </thead>
                                                    <tbody>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                                        <tr class="history-row">
                                                            <td data-label="REQ NO"><span class="badge-req"><%# Eval("RequestNo") %></span></td>
                                                            <td data-label="EMPLOYEE"><span style="font-weight:600;"><%# Eval("EmployeeName") %></span></td>
                                                            <td data-label="DATE"><span><%# Eval("Duration") %></span></td>
                                                            <td data-label="REASON"><span><%# Eval("Reason") %></span></td>
                                                            <td data-label="STATUS">
                                                                <div class='status-badge status-<%# Eval("UserStatus").ToString().ToLower().Replace(" ", "-") %>'>
                                                                    <i class='fas <%# If(Eval("UserStatus").ToString() = "Approved", "fa-check-circle", If(Eval("UserStatus").ToString().Contains("Waiting"), "fa-clock", "fa-times-circle")) %>'></i>
                                                                    <%# Eval("UserStatus") %>
                                                                </div>
                                                            </td>
                                                            <td data-label="PROCESSED BY">
                                                                <div>
                                                                    <div style="font-size: 0.85rem; color:#0f172a; font-weight:600;"><%# Eval("ProcessedBy") %></div>
                                                                    <div style="font-size: 0.75rem; color:#64748b;"><%# Eval("ProcessedAt") %></div>
                                                                 </div>
                                                            </td>
                                                            <td data-label="ACTION" class="action-cell">
                                                                <div class="action-buttons-wrapper">
                                                                    <asp:LinkButton ID="btnShowHistoryModal" runat="server" CommandName="ShowHistoryModal" CommandArgument='<%# Eval("RequestNo") %>' CssClass="btn-action btn-view-history" style="background: #f8fafc; color: #475569; border: 1px solid #e2e8f0;">
                                                                        <i class="fas fa-eye"></i> View
                                                                    </asp:LinkButton>
                                                                    <asp:LinkButton ID="btnApproveDirect" runat="server" CssClass="btn-action btn-approve" CommandName="ApproveReq" CommandArgument='<%# Eval("RequestNo") %>' CausesValidation="false" Visible="false">
                                                                        <i class="fas fa-check"></i> Approve
                                                                    </asp:LinkButton>
                                                                    <asp:LinkButton ID="btnRejectDirect" runat="server" CssClass="btn-action btn-reject" CommandName="RejectReq" CommandArgument='<%# Eval("RequestNo") %>' CausesValidation="false" OnClientClick="return confirm('Are you sure you want to reject this request?');" Visible="false">
                                                                        <i class="fas fa-times"></i> Reject
                                                                    </asp:LinkButton>
                                                                    
                                                                    <asp:LinkButton ID="btnDeleteDirect" runat="server" CssClass="btn-action" style="background:#fef2f2; color:#ef4444; border:1px solid #fee2e2;" CommandName="DeleteReq" CommandArgument='<%# Eval("RequestNo") %>' CausesValidation="false" Visible="false" OnClientClick="return confirm('Are you sure you want to delete this request?');">
                                                                        <i class="fas fa-trash-alt"></i> Delete
                                                                    </asp:LinkButton>
                                                                </div>
                                                            </td>
                                                        </tr>
                                        </ItemTemplate>
                                        <FooterTemplate>
                                                    </tbody>
                                                </table>

                                        </FooterTemplate>
                                    </asp:Repeater>
                                </div>

                            </asp:Panel>
                        </div>
                    </div>
</ContentTemplate>
</asp:UpdatePanel>

            
        </div>

        <!-- Approval Modal (Simplified for Half Day) -->
        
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
                                    <span class="info-label">Half Day Date</span>
                                    <span class="info-value">
                                        <asp:Label ID="lblModalDate" runat="server" />
                                    </span>
                                </div>
                                <div class="info-item">
                                    <span class="info-label">Shift / Timing</span>
                                    <span class="info-value">
                                        <asp:Label ID="lblModalTiming" runat="server" />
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
                var modal = document.getElementById('<%= pnlApprovalModal.ClientID %>');
                if (modal) {
                    modal.style.display = 'flex'; 
                    modal.classList.add('show'); 
                }
            }
            function closeApprovalModal() { 
                var modal = document.getElementById('<%= pnlApprovalModal.ClientID %>');
                if (modal) {
                    modal.style.display = 'none'; 
                    modal.classList.remove('show'); 
                }
            }
            function toggleHistory() { 
                var accordion = document.getElementById('historyAccordion');
                if (accordion) accordion.classList.toggle('open'); 
            }

            // HSL Filter & Customization System
            function toggleFilter(e, id) {
                if (e) e.stopPropagation();
                var dropdown = document.getElementById(id);
                var wasShow = dropdown.classList.contains('show');
                
                // Hide all dropdowns
                document.querySelectorAll('.filter-dropdown').forEach(d => d.classList.remove('show'));
                
                if (!wasShow) {
                    dropdown.classList.add('show');
                    var inp = dropdown.querySelector('input');
                    if (inp) setTimeout(() => inp.focus(), 50);
                }
            }

            function toggleCustomizeMenu(e, id) {
                if (e) e.stopPropagation();
                var dropdown = document.getElementById(id);
                var wasShow = dropdown.classList.contains('show');
                
                // Hide all dropdowns
                document.querySelectorAll('.filter-dropdown').forEach(d => d.classList.remove('show'));
                
                if (!wasShow) {
                    dropdown.classList.add('show');
                }
            }

            // Close menus on clicking outside
            document.addEventListener('click', function(e) {
                if (!e.target.closest('.filter-dropdown') && !e.target.closest('.filter-trigger')) {
                    document.querySelectorAll('.filter-dropdown').forEach(d => d.classList.remove('show'));
                }
            });

            // Column visibility engine
            function toggleColVisibility(type, colIdx, visible) {
                var storageKey = 'halfday_' + type + '_col_' + colIdx;
                localStorage.setItem(storageKey, visible ? 'true' : 'false');
                applyColumnState(type, colIdx, visible);
            }

            function applyColumnState(type, colIdx, visible) {
                var displayVal = visible ? '' : 'none';
                
                // Update header cells
                var headerCell = document.getElementById(type === 'approval' ? 'th_app_' + colIdx : 'th_hist_' + colIdx);
                if (headerCell) headerCell.style.display = displayVal;
                
                // Update row cells
                var rows = document.querySelectorAll(type === 'approval' ? '.approval-row' : '.history-row');
                rows.forEach(row => {
                    var cell = row.children[colIdx];
                    if (cell) cell.style.display = displayVal;
                });
                
                // Update checkbox states
                var chk = document.getElementById(type === 'approval' ? 'chk_app_' + colIdx : 'chk_hist_' + colIdx);
                if (chk) chk.checked = visible;
            }

            function restoreColumnsState() {
                // Restore approval columns
                for (var i = 0; i <= 6; i++) {
                    var saved = localStorage.getItem('halfday_approval_col_' + i);
                    if (saved !== null) {
                        applyColumnState('approval', i, saved === 'true');
                    }
                }
                
                // Restore history columns
                for (var i = 0; i <= 6; i++) {
                    var saved = localStorage.getItem('halfday_history_col_' + i);
                    if (saved !== null) {
                        applyColumnState('history', i, saved === 'true');
                    }
                }
            }

            let paginationState = {
                approval: { currentPage: 1, rowsPerPage: 10, filteredRows: [], totalPages: 1 },
                history: { currentPage: 1, rowsPerPage: 10, filteredRows: [], totalPages: 1 }
            };

            function filterApprovalTable(tableId) {
                const table = document.getElementById(tableId);
                if (!table) return;
                
                const type = tableId === 'tableApproval' ? 'approval' : 'history';
                const header = table.querySelector('thead');
                const inputs = header.querySelectorAll('.filter-dropdown input');
                const rows = table.querySelectorAll('tbody tr.approval-row, tbody tr.history-row');
                
                let visibleRows = [];
                rows.forEach(row => {
                    let show = true;
                    inputs.forEach(inp => {
                        const filterVal = inp.value.toLowerCase().trim();
                        const colIdx = parseInt(inp.getAttribute('data-col'));
                        if (filterVal !== "") {
                            const cell = row.children[colIdx];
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
                
                restoreColumnsState();
            }

            function initPage() { 
                filterApprovalTable('tableApproval');
                filterApprovalTable('tableHistory');
            }

            // Initialize Page Lifecycle event handlers for UpdatePanels
            document.addEventListener("DOMContentLoaded", function() {
                initPage();
            });

            if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                var prm = Sys.WebForms.PageRequestManager.getInstance();
                prm.add_endRequest(function () {
                    initPage();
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








