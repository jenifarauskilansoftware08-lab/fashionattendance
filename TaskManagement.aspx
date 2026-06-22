<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="TaskManagement.aspx.vb"
    Inherits="AttendanceHRSoftware.TaskManagement" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <style>
            .page-header-section {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 25px;
                background: #fff;
                padding: 24px;
                border-radius: 16px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
            }

            .page-title {
                font-size: 1.5rem;
                font-weight: 800;
                color: #1e293b;
                margin: 0;
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .page-title i {
                color: #6366f1;
            }

            /* Stats Cards */
            .stat-card {
                background: #fff;
                padding: 24px;
                border-radius: 20px;
                border: 1px solid #e2e8f0;
                display: flex;
                align-items: center;
                gap: 16px;
                transition: all 0.3s ease;
                height: 100%;
                margin-bottom: 20px;
            }

            .stat-card:hover {
                transform: translateY(-5px);
                box-shadow: 0 10px 20px -5px rgba(0, 0, 0, 0.05);
            }

            .stat-icon {
                width: 52px;
                height: 52px;
                border-radius: 14px;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.4rem;
            }

            .bg-indigo-light {
                background: #eef2ff;
                color: #6366f1;
            }

            .bg-amber-light {
                background: #fffbeb;
                color: #d97706;
            }

            .bg-emerald-light {
                background: #ecfdf5;
                color: #10b981;
            }

            .bg-rose-light {
                background: #fff1f2;
                color: #f43f5e;
            }

            .stat-info h4 {
                font-size: 0.75rem;
                font-weight: 700;
                color: #64748b;
                text-transform: uppercase;
                margin: 0 0 4px 0;
            }

            .stat-num {
                font-size: 1.25rem;
                font-weight: 800;
                color: #1e293b;
                margin: 0;
            }

            /* Filter Bar */
            .filter-bar-custom {
                background: #fff;
                padding: 24px;
                border-radius: 20px;
                border: 1px solid #e2e8f0;
                margin-bottom: 30px;
            }

            .filter-item {
                margin-bottom: 15px;
            }

            .filter-item label {
                font-size: 0.75rem;
                font-weight: 800;
                color: #94a3b8;
                text-transform: uppercase;
                margin-bottom: 8px;
                display: block;
            }

            .form-control-custom {
                width: 100%;
                padding: 12px 16px;
                border-radius: 12px;
                border: 1px solid #e2e8f0;
                font-size: 0.95rem;
                color: #1e293b;
                background: #f8fafc;
                transition: all 0.2s;
            }

            .form-control-custom:focus {
                border-color: #6366f1;
                outline: none;
                background: #fff;
            }

            .btn-primary-custom {
                background: #6366f1;
                color: #fff;
                padding: 10px 20px;
                border-radius: 10px;
                font-weight: 700;
                border: none;
                cursor: pointer;
                transition: all 0.2s;
                display: flex;
                align-items: center;
                gap: 8px;
            }

            .btn-primary-custom:hover {
                background: #4f46e5;
                transform: translateY(-1px);
            }

            /* Table Section */
            .table-card {
                background: #fff;
                border-radius: 20px;
                border: 1px solid #e2e8f0;
                overflow: hidden;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.02);
            }

            .table-mini {
                font-size: 0.8rem;
                margin-top: 10px;
                border-collapse: collapse;
            }

            .table-mini th {
                text-align: left;
                padding: 8px;
                border-bottom: 2px solid #f1f5f9;
                color: #64748b;
                font-weight: 800;
                text-transform: uppercase;
            }

            .table-mini td {
                padding: 8px;
                border-bottom: 1px solid #f1f5f9;
                color: #1e293b;
                font-weight: 600;
            }

            .table-header {
                padding: 24px 30px;
                border-bottom: 1px solid #f1f5f9;
                background: #fff;
                display: flex;
                flex-direction: row;
                justify-content: space-between;
                align-items: center;
            }



            .table-header h3 {
                font-size: 1.1rem;
                font-weight: 800;
                color: #1e293b;
                margin: 0;
            }

            .table-custom {
                width: 100%;
                border-collapse: separate;
                border-spacing: 0;
            }

            .table-custom th {
                padding: 16px 24px;
                text-align: left;
                font-size: 0.75rem;
                font-weight: 700;
                color: #64748b;
                text-transform: uppercase;
                background: #fafafa;
            }

            .table-custom td {
                padding: 18px 24px;
                border-bottom: 1px solid #f1f5f9;
                vertical-align: middle;
            }

            .priority-badge {
                padding: 4px 10px;
                border-radius: 50px;
                font-size: 0.7rem;
                font-weight: 800;
            }

            .priority-high {
                background: #fee2e2;
                color: #ef4444;
            }

            .priority-medium {
                background: #fff7ed;
                color: #f97316;
            }

            .priority-low {
                background: #f0fdf4;
                color: #22c55e;
            }

            .status-pill {
                padding: 6px 14px;
                border-radius: 8px;
                font-size: 0.7rem;
                font-weight: 800;
                white-space: nowrap !important;
                display: inline-block !important;
                min-width: 100px;
                text-transform: uppercase;
                letter-spacing: 0.5px;
                text-align: center;
            }

            .status-notstarted {
                background: #f1f5f9 !important;
                color: #475569 !important;
            }

            .status-inprogress {
                background: #fffbeb !important;
                color: #d97706 !important;
            }

            .status-completed {
                background: #dcfce7 !important;
                color: #166534 !important;
            }

            .status-done {
                background: #dcfce7 !important;
                color: #166534 !important;
            }

            .status-onhold {
                background: #fff1f2 !important;
                color: #e11d48 !important;
            }

            .emp-avatar {
                width: 42px;
                height: 42px;
                border-radius: 50%;
                background: #6366f1;
                color: white;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1rem;
                font-weight: 700;
                flex-shrink: 0;
                overflow: hidden;
            }

            .avatar-img {
                width: 100%;
                height: 100%;
                object-fit: cover;
            }

            .btn-action-view {
                color: #64748b;
                background: none;
                border: none;
                font-size: 1.1rem;
                cursor: pointer;
                transition: all 0.2s;
                padding: 6px;
            }

            .btn-action-view:hover {
                color: #6366f1;
                transform: scale(1.1);
            }

            /* Modal Styles */
            .modal-overlay {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(15, 23, 42, 0.6);
                backdrop-filter: blur(8px);
                display: none;
                align-items: center;
                justify-content: center;
                z-index: 9999999;
                opacity: 0;
                transition: all 0.3s ease;
            }

            .modal-overlay.show {
                display: flex;
                opacity: 1;
            }

            .modal-overlay > div {
                width: 100%;
                display: flex;
                justify-content: center;
                align-items: center;
            }

            .modal-card {
                background: #fff;
                width: 680px;
                max-width: 95%;
                border-radius: 20px;
                box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
                overflow: hidden;
                transform: translateY(30px);
                transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
                max-height: 85vh;
                display: flex;
                flex-direction: column;
            }

            .modal-overlay.show .modal-card {
                transform: translateY(0);
            }

            .modal-header {
                background: #6366f1;
                padding: 20px 30px;
                display: flex;
                justify-content: space-between;
                align-items: center;
                border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            }

            .modal-header h2 {
                color: #fff;
                font-size: 1.1rem;
                font-weight: 800;
                margin: 0;
                text-transform: uppercase;
                letter-spacing: 1px;
            }

            .btn-close-modal {
                background: rgba(255, 255, 255, 0.2);
                border: none;
                color: #fff;
                width: 32px;
                height: 32px;
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                cursor: pointer;
                transition: all 0.2s;
            }

            .btn-close-modal:hover {
                background: rgba(255, 255, 255, 0.3);
                transform: rotate(90deg);
            }

            .modal-body {
                padding: 30px;
                overflow-y: auto;
            }

            .form-label {
                display: block;
                font-size: 0.85rem;
                font-weight: 700;
                color: #475569;
                margin-bottom: 8px;
            }

            .form-input {
                width: 100%;
                padding: 12px 16px;
                border-radius: 12px;
                border: 1px solid #e2e8f0;
                background: #f8fafc;
                color: #1e293b;
                font-size: 0.95rem;
                font-weight: 500;
                transition: all 0.2s;
                margin-bottom: 20px;
            }

            .form-input:focus {
                outline: none;
                border-color: #6366f1;
                background: #fff;
                box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.1);
            }

            .form-grid {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 20px;
                margin-bottom: 20px;
            }

            .modern-radio-list {
                width: 100%;
            }

            .modern-radio-list label {
                margin-left: 8px;
                margin-right: 25px;
                font-weight: 600;
                color: #475569;
                cursor: pointer;
                font-size: 0.9rem;
            }

            .modern-radio-list td {
                padding-right: 20px;
            }

            .modern-radio-list input[type="radio"] {
                cursor: pointer;
                accent-color: #6366f1;
                transform: scale(1.1);
            }

            .btn-commit {
                width: 100%;
                background: #6366f1;
                color: #fff;
                padding: 16px;
                border-radius: 12px;
                font-size: 1rem;
                font-weight: 800;
                border: none;
                cursor: pointer;
                text-transform: uppercase;
                letter-spacing: 1px;
                transition: all 0.3s;
                margin-top: 10px;
                box-shadow: 0 10px 15px -3px rgba(99, 102, 241, 0.3);
            }

            .btn-commit:hover {
                background: #4f46e5;
                transform: translateY(-2px);
                box-shadow: 0 20px 25px -5px rgba(99, 102, 241, 0.4);
            }

            .btn-commit:active {
                transform: translateY(0);
            }

            /* Toast Notification */
            #customToast {
                position: fixed;
                bottom: 30px;
                right: 30px;
                background: #10b981;
                color: white;
                padding: 16px 24px;
                border-radius: 12px;
                box-shadow: 0 10px 15px -3px rgba(16, 185, 129, 0.4);
                display: flex;
                align-items: center;
                gap: 12px;
                font-weight: 700;
                z-index: 9999;
                transform: translateX(150%);
                transition: transform 0.4s cubic-bezier(0.34, 1.56, 0.64, 1);
            }

            #customToast.show {
                transform: translateX(0);
            }

            #customToast i {
                font-size: 1.5rem;
            }

            /* Timeline UI */
            .task-timeline {
                margin-top: 25px;
                padding-top: 20px;
                border-top: 1px solid #f1f5f9;
            }

            .timeline-item {
                position: relative;
                padding-left: 35px;
                padding-bottom: 20px;
            }

            .timeline-item::before {
                content: '';
                position: absolute;
                left: 0;
                top: 5px;
                width: 12px;
                height: 12px;
                border-radius: 50%;
                background: #e2e8f0;
                border: 3px solid #fff;
                box-shadow: 0 0 0 1px #e2e8f0;
                z-index: 2;
            }

            .timeline-item.active::before {
                background: #6366f1;
                box-shadow: 0 0 0 1px #6366f1;
            }

            .timeline-item::after {
                content: '';
                position: absolute;
                left: 5px;
                top: 5px;
                width: 2px;
                height: 100%;
                background: #e2e8f0;
                z-index: 1;
            }

            .timeline-item:last-child::after {
                display: none;
            }

            .timeline-content label {
                display: block;
                font-size: 0.65rem;
                font-weight: 800;
                color: #94a3b8;
                text-transform: uppercase;
                margin-bottom: 2px;
            }

            .timeline-content span {
                font-size: 0.85rem;
                font-weight: 700;
                color: #1e293b;
            }

            /* Header Search Popup */
            .header-search-container {
                display: flex;
                align-items: center;
                justify-content: space-between;
                width: 100%;
                gap: 10px;
            }

            .btn-header-hamburger {
                background: none;
                border: none;
                color: #64748b;
                cursor: pointer;
                padding: 4px 6px;
                border-radius: 6px;
                transition: all 0.2s;
                display: flex;
                align-items: center;
                justify-content: center;
            }

            .btn-header-hamburger:hover {
                background: #eef2ff;
                color: #6366f1;
            }

            .header-search-popup {
                position: absolute;
                top: 100%;
                right: 0;
                background: #fff;
                border: 1px solid #e2e8f0;
                border-radius: 12px;
                padding: 12px;
                box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1);
                z-index: 1000;
                min-width: 240px;
                display: none;
                margin-top: 8px;
                text-transform: none;
            }

            .header-search-popup.show {
                display: block;
                animation: slideDownPop 0.2s ease-out;
            }

            @keyframes slideDownPop {
                from { opacity: 0; transform: translateY(-10px); }
                to { opacity: 1; transform: translateY(0); }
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

            /* Pager Style */
            .table-custom .pager-style {
                background: #ffffff !important;
                border-top: 1px solid #e2e8f0 !important;
            }
            .table-custom .pager-style td {
                padding: 15px !important;
                border: none !important;
            }
            .table-custom .pager-style table {
                margin: 0 auto;
            }
            .table-custom .pager-style a,
            .table-custom .pager-style span {
                display: inline-block;
                padding: 6px 12px;
                margin: 0 4px;
                border-radius: 8px;
                border: 1px solid #cbd5e1;
                color: #475569;
                text-decoration: none;
                font-weight: 600;
                font-size: 0.85rem;
                transition: all 0.2s;
            }
            .table-custom .pager-style a:hover {
                background: #f1f5f9;
                border-color: #94a3b8;
                color: #1e293b;
            }
            .table-custom .pager-style span {
                background: #00a67d;
                border-color: #00a67d;
                color: white;
            }
            @media (max-width: 768px) {
                .page-header-section {
                    flex-direction: column;
                    align-items: flex-start;
                    gap: 15px;
                    padding: 15px;
                }

                .btn-primary-custom {
                    width: 100%;
                    justify-content: center;
                }

                .table-header {
                    flex-direction: column;
                    align-items: flex-start;
                    gap: 10px;
                    padding: 15px;
                }
            }

            @media (max-width: 576px) {
                .page-title {
                    font-size: 1.25rem;
                }
                .stat-card {
                    padding: 15px;
                    gap: 12px;
                }
                .stat-icon {
                    width: 45px;
                    height: 45px;
                    font-size: 1.2rem;
                }
                .stat-num {
                    font-size: 1.1rem;
                }
                .filter-bar-custom {
                    padding: 15px;
                }
                .table-custom th, .table-custom td {
                    padding: 12px 15px;
                    font-size: 0.7rem;
                }
                .form-control-custom {
                    padding: 10px 14px;
                    font-size: 0.85rem;
                }
                .modal-card {
                    width: 95% !important;
                    max-height: 90vh;
                    margin: 0 auto;
                }
                .modal-body, .modal-header {
                    padding: 20px;
                }
                .form-grid {
                    grid-template-columns: 1fr !important;
                    gap: 10px !important;
                }
                .modern-radio-list td {
                    display: block;
                    padding-bottom: 10px;
                }
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <asp:UpdatePanel ID="upMain" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
            <ContentTemplate>
                <div class="container-fluid py-4" style="background: #fdfdfd; min-height: 100vh;">
                    <!-- Page Header -->
                    <div class="page-header-section">
                        <h1 class="page-title">
                            <i class="fas fa-tasks"></i> Task Management
                        </h1>
                        <asp:LinkButton ID="btnCreateTask" runat="server" CssClass="btn-primary-custom"
                            OnClientClick="showCreateTaskModal(); return false;">
                            <i class="fas fa-plus-circle"></i> Create New Task
                        </asp:LinkButton>
                    </div>

                    <!-- Dashboard Stats -->
                    <div class="row g-4 mb-4">
                        <div class="col-12 col-md-6 col-lg-3">
                            <asp:LinkButton ID="btnShowTotal" runat="server" OnClick="ShowSummary_Click" CommandArgument="Total" style="text-decoration:none; display:block;">
                                <div class="stat-card mb-0">
                                    <div class="stat-icon bg-indigo-light"><i class="fas fa-clipboard-list"></i></div>
                                    <div class="stat-info">
                                        <h4>Total Tasks</h4>
                                        <p class="stat-num">
                                            <asp:Label ID="lblStatTotal" runat="server">0</asp:Label>
                                        </p>
                                    </div>
                                </div>
                            </asp:LinkButton>
                        </div>
                        <div class="col-12 col-md-6 col-lg-3">
                            <asp:LinkButton ID="btnShowProgress" runat="server" OnClick="ShowSummary_Click" CommandArgument="In Progress" style="text-decoration:none; display:block;">
                                <div class="stat-card mb-0">
                                    <div class="stat-icon bg-amber-light"><i class="fas fa-spinner fa-spin"></i></div>
                                    <div class="stat-info">
                                        <h4>In Progress</h4>
                                        <p class="stat-num">
                                            <asp:Label ID="lblStatProgress" runat="server">0</asp:Label>
                                        </p>
                                    </div>
                                </div>
                            </asp:LinkButton>
                        </div>
                        <div class="col-12 col-md-6 col-lg-3">
                            <asp:LinkButton ID="btnShowCompleted" runat="server" OnClick="ShowSummary_Click" CommandArgument="Completed" style="text-decoration:none; display:block;">
                                <div class="stat-card mb-0">
                                    <div class="stat-icon bg-emerald-light"><i class="fas fa-check-circle"></i></div>
                                    <div class="stat-info">
                                        <h4>Completed</h4>
                                        <p class="stat-num">
                                            <asp:Label ID="lblStatCompleted" runat="server">0</asp:Label>
                                        </p>
                                    </div>
                                </div>
                            </asp:LinkButton>
                        </div>
                        <div class="col-12 col-md-6 col-lg-3">
                            <asp:LinkButton ID="btnShowOverdue" runat="server" OnClick="ShowSummary_Click" CommandArgument="Overdue" style="text-decoration:none; display:block;">
                                <div class="stat-card mb-0">
                                    <div class="stat-icon bg-rose-light"><i class="fas fa-exclamation-triangle"></i></div>
                                    <div class="stat-info">
                                        <h4>Overdue</h4>
                                        <p class="stat-num">
                                            <asp:Label ID="lblStatOverdue" runat="server">0</asp:Label>
                                        </p>
                                    </div>
                                </div>
                            </asp:LinkButton>
                        </div>
                    </div>

                    <!-- Filter Bar -->
                    <div class="filter-bar-custom">
                        <div class="row align-items-end">
                            <div class="col-12 col-md-6 col-lg-4 filter-item">
                                <label>Staff Name</label>
                                <asp:TextBox ID="txtStaffFilter" runat="server" CssClass="form-control-custom"
                                    placeholder="Search name or ID..." AutoPostBack="true"
                                    OnTextChanged="FilterChanged"></asp:TextBox>
                            </div>
                            <div class="col-12 col-md-6 col-lg-3 filter-item">
                                <label>Branch</label>
                                <asp:DropDownList ID="ddlBranch" runat="server" CssClass="form-control-custom"
                                    AutoPostBack="true" OnSelectedIndexChanged="FilterChanged"></asp:DropDownList>
                            </div>
                            <div class="col-6 col-lg-2 filter-item">
                                <label>Start Date</label>
                                <asp:TextBox ID="txtFilterStartDate" runat="server" TextMode="Date"
                                    CssClass="form-control-custom" AutoPostBack="true" OnTextChanged="FilterChanged">
                                </asp:TextBox>
                            </div>
                            <div class="col-6 col-lg-2 filter-item">
                                <label>Due Date</label>
                                <asp:TextBox ID="txtFilterDueDate" runat="server" TextMode="Date"
                                    CssClass="form-control-custom" AutoPostBack="true" OnTextChanged="FilterChanged">
                                </asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <!-- Task Table -->
                    <div class="table-card">
                        <div class="table-header">
                            <h3>Current Task Directory</h3>
                            <div style="font-size: 0.8rem; color: #94a3b8; font-weight: 600;">
                                Showing <asp:Label ID="lblTaskCount" runat="server" Text="0"></asp:Label> active threads
                            </div>
                        </div>

                        <div class="table-responsive">
                            <asp:GridView ID="gvTasks" runat="server" AutoGenerateColumns="False"
                                CssClass="table-custom" GridLines="None" ShowHeaderWhenEmpty="true"
                                OnRowCommand="gvTasks_RowCommand" AllowPaging="True" PageSize="50" OnPageIndexChanging="gvTasks_PageIndexChanging">
                                <PagerStyle CssClass="pager-style" />
                                <Columns>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Request No
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'reqno')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_reqno" class="filter-popup" onclick="event.stopPropagation()">
                                                    <input type="text" class="filter-input" data-col="0" placeholder="Search..." onkeyup="filterGridView()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%# Eval("TaskId") %>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Left" Width="120px" />
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Staff Name
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'staffname')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_staffname" class="filter-popup" onclick="event.stopPropagation()">
                                                    <input type="text" class="filter-input" data-col="1" placeholder="Search..." onkeyup="filterGridView()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <div style="display: flex; align-items: center; gap: 12px;">
                                                <div class="emp-avatar">
                                                    <%# GetStaffAvatar(Eval("PhotoPath"), Eval("EmployeeName")) %>
                                                </div>
                                                <div style="display: flex; flex-direction: column;">
                                                    <span style="font-weight: 700; font-size: 0.90rem; color: #1e293b;">
                                                        <%# GetStaffName(Eval("EmployeeName")) %>
                                                    </span>
                                                    <span style="font-size: 0.75rem; color: #94a3b8;">
                                                        <%# Eval("EmployeeId") %>
                                                    </span>
                                                </div>
                                            </div>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Left" Width="220px" />
                                        <ItemStyle HorizontalAlign="Left" />
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Branch
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'branch')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_branch" class="filter-popup" onclick="event.stopPropagation()">
                                                    <input type="text" class="filter-input" data-col="2" placeholder="Search..." onkeyup="filterGridView()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <span style="font-weight: 600; font-size: 0.8rem; color: #475569;">
                                                <%# Eval("Branch") %>
                                            </span>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Left" Width="120px" />
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Org Info
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'orginfo')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_orginfo" class="filter-popup" onclick="event.stopPropagation()">
                                                    <input type="text" class="filter-input" data-col="3" placeholder="Search..." onkeyup="filterGridView()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <div style="display: flex; flex-direction: column;">
                                                <span style="font-weight: 600; font-size: 0.8rem; color: #1e293b;">
                                                    <%# Eval("Dept") %>
                                                </span>
                                                <span style="font-size: 0.7rem; color: #64748b;">
                                                    <%# Eval("Designation") %>
                                                </span>
                                            </div>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Left" Width="150px" />
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Task Title
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'tasktitle')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_tasktitle" class="filter-popup" onclick="event.stopPropagation()">
                                                    <input type="text" class="filter-input" data-col="4" placeholder="Search..." onkeyup="filterGridView()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%# Eval("TaskTitle") %>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Left" />
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Priority
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'priority')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_priority" class="filter-popup" onclick="event.stopPropagation()">
                                                    <input type="text" class="filter-input" data-col="5" placeholder="Search..." onkeyup="filterGridView()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <span
                                                class='<%# "priority-badge priority-" + Eval("Priority").ToString().ToLower() %>'>
                                                <%# Eval("Priority") %>
                                            </span>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" />
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Status
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'status')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_status" class="filter-popup" onclick="event.stopPropagation()">
                                                    <input type="text" class="filter-input" data-col="6" placeholder="Search..." onkeyup="filterGridView()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <span
                                                class='<%# "status-pill status-" + Eval("Status").ToString().ToLower().Replace(" ", "") %>'>
                                                <%# Eval("Status") %>
                                            </span>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Width="120px" />
                                        <ItemStyle HorizontalAlign="Center" />
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Progress
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'progress')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_progress" class="filter-popup" onclick="event.stopPropagation()">
                                                    <input type="text" class="filter-input" data-col="7" placeholder="Search..." onkeyup="filterGridView()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <div style="width: 100%; max-width: 60px; margin: 0 auto;">
                                                <div style="font-size: 0.8rem; font-weight: 800; color: #6366f1;">
                                                    <%# GetLatestProgress(Container.DataItem) %>%
                                                </div>
                                            </div>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Width="80px" />
                                        <ItemStyle HorizontalAlign="Center" />
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Created By
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'createdby')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_createdby" class="filter-popup" onclick="event.stopPropagation()">
                                                    <input type="text" class="filter-input" data-col="8" placeholder="Search..." onkeyup="filterGridView()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%# Eval("AssignedByName") %>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Left" Width="130px" />
                                        <ItemStyle Font-Size="11px" Font-Bold="true" ForeColor="#475569" />
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Start Date
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'startdate')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_startdate" class="filter-popup" onclick="event.stopPropagation()">
                                                    <input type="text" class="filter-input" data-col="9" placeholder="Search..." onkeyup="filterGridView()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <div style="font-size: 0.85rem; color: #64748b; font-weight: 500;">
                                                <%# FormatTaskDate(Eval("StartDate")) %>
                                            </div>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Width="110px" />
                                        <ItemStyle HorizontalAlign="Center" />
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container">
                                                Due Date
                                                <i class="fas fa-bars filter-trigger" onclick="toggleFilterPopup(event, 'duedate')" style="font-size: 0.7rem; color: #94a3b8; cursor: pointer;"></i>
                                                <div id="popup_duedate" class="filter-popup" onclick="event.stopPropagation()">
                                                    <input type="text" class="filter-input" data-col="10" placeholder="Search..." onkeyup="filterGridView()" />
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <div style='<%# GetDueDateStyle(Eval("Deadline"), Eval("Status")) %>'>
                                                <%# FormatTaskDate(Eval("Deadline")) %>
                                            </div>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Width="110px" />
                                        <ItemStyle HorizontalAlign="Center" />
                                    </asp:TemplateField>
                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            <div class="header-cell-container" style="justify-content: center; position: relative;">
                                                <span>Action</span>
                                                <i class="fas fa-cog filter-trigger" onclick="toggleCustomizePopup(event)" style="font-size: 0.8rem; color: #94a3b8; cursor: pointer; margin-left: 5px;"></i>
                                                <div id="popup_customize" class="filter-popup" style="left: auto; right: 0; min-width: 200px; padding: 12px; border-radius: 12px; background: white;" onclick="event.stopPropagation()">
                                                    <div class="dropdown-header-title" style="font-size: 0.7rem; font-weight: 800; color: #94a3b8; text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 8px; padding-bottom: 4px; border-bottom: 1px solid #f1f5f9; text-align: left;">Customize Columns</div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_0" checked onclick="toggleColVisibility(0, this.checked)" />
                                                        <label for="chk_col_0" style="cursor: pointer; margin: 0; font-weight: 500;">Request No</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_1" checked onclick="toggleColVisibility(1, this.checked)" />
                                                        <label for="chk_col_1" style="cursor: pointer; margin: 0; font-weight: 500;">Staff Name</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_2" checked onclick="toggleColVisibility(2, this.checked)" />
                                                        <label for="chk_col_2" style="cursor: pointer; margin: 0; font-weight: 500;">Branch</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_3" checked onclick="toggleColVisibility(3, this.checked)" />
                                                        <label for="chk_col_3" style="cursor: pointer; margin: 0; font-weight: 500;">Org Info</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_4" checked onclick="toggleColVisibility(4, this.checked)" />
                                                        <label for="chk_col_4" style="cursor: pointer; margin: 0; font-weight: 500;">Task Title</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_5" checked onclick="toggleColVisibility(5, this.checked)" />
                                                        <label for="chk_col_5" style="cursor: pointer; margin: 0; font-weight: 500;">Priority</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_6" checked onclick="toggleColVisibility(6, this.checked)" />
                                                        <label for="chk_col_6" style="cursor: pointer; margin: 0; font-weight: 500;">Status</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_7" checked onclick="toggleColVisibility(7, this.checked)" />
                                                        <label for="chk_col_7" style="cursor: pointer; margin: 0; font-weight: 500;">Progress</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_8" checked onclick="toggleColVisibility(8, this.checked)" />
                                                        <label for="chk_col_8" style="cursor: pointer; margin: 0; font-weight: 500;">Created By</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_9" checked onclick="toggleColVisibility(9, this.checked)" />
                                                        <label for="chk_col_9" style="cursor: pointer; margin: 0; font-weight: 500;">Start Date</label>
                                                    </div>
                                                    <div class="dropdown-checkbox-item" style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; font-size: 0.85rem; color: #334155; font-weight: 500; text-align: left;">
                                                        <input type="checkbox" id="chk_col_10" checked onclick="toggleColVisibility(10, this.checked)" />
                                                        <label for="chk_col_10" style="cursor: pointer; margin: 0; font-weight: 500;">Due Date</label>
                                                    </div>
                                                </div>
                                            </div>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <div style="display: flex; gap: 8px; justify-content: center;">
                                                <asp:LinkButton ID="btnViewTask" runat="server" CommandName="ViewTask"
                                                    CommandArgument='<%# Eval("TaskId") %>' CssClass="btn-action-view"
                                                    title="View Details"
                                                    style="background: rgba(99, 102, 241, 0.1); color: #6366f1;">
                                                    <i class="fas fa-eye"></i>
                                                </asp:LinkButton>
                                                <asp:LinkButton ID="btnEditTask" runat="server" CommandName="EditTask"
                                                    CommandArgument='<%# Eval("TaskId") %>' CssClass="btn-action-view"
                                                    title="Edit Task"
                                                    style="background: rgba(16, 185, 129, 0.1); color: #10b981;">
                                                    <i class="fas fa-edit"></i>
                                                </asp:LinkButton>
                                                <asp:LinkButton ID="btnReviewTransfer" runat="server"
                                                    CommandName="ReviewTransfer" CommandArgument='<%# Eval("TaskId") %>'
                                                    CssClass="btn-action-view"
                                                    Visible='<%# Eval("IsTransferPending") %>'
                                                    title="Transfer Requested"
                                                    style="background: rgba(245, 158, 11, 0.1); color: #f59e0b; width:auto; padding: 6px 12px; font-size: 0.75rem; font-weight: 800; border-radius: 8px;">
                                                    <i class="fas fa-exchange-alt"></i> Requested
                                                </asp:LinkButton>
                                            </div>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" />
                                    </asp:TemplateField>
                                </Columns>
                                <EmptyDataTemplate>
                                    <div style="text-align: center; padding: 60px; color: #94a3b8;">
                                        <i class="fas fa-folder-open"
                                            style="font-size: 4rem; display: block; margin-bottom: 24px; opacity: 0.3;"></i>
                                        <h4 style="margin:0;">Deployment Pending</h4>
                                        <p style="font-size: 0.85rem;">No active tasks assigned for the current filter
                                            criteria.</p>
                                    </div>
                                </EmptyDataTemplate>
                            </asp:GridView>
                        </div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>

        <!-- Delegate New Task Modal -->
        <div id="createTaskModal" class="modal-overlay">
            <asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="modal-card">
                        <div class="modal-header">
                            <h2>Delegate New Task</h2>
                            <button type="button" class="btn-close-modal" onclick="hideCreateTaskModal()">
                                <i class="fas fa-times"></i>
                            </button>
                        </div>
                        <div class="modal-body">
                            <div class="form-group">
                                <label class="form-label">Task Subject <span style="color: #ef4444; margin-left: 2px;">*</span></label>
                                <asp:TextBox ID="txtNewTaskTitle" runat="server" CssClass="form-input"
                                    placeholder="e.g. Prepare financial audit for Q2"></asp:TextBox>
                            </div>

                            <div class="form-grid">
                                <div class="form-group">
                                    <label class="form-label">Request No</label>
                                    <asp:TextBox ID="txtNewTaskNo" runat="server" CssClass="form-input" ReadOnly="true"
                                        style="background: #eef2ff; color: #6366f1; font-weight: 800; border-color: #c7d2fe;">
                                    </asp:TextBox>
                                </div>
                                <div class="form-group">
                                    <label class="form-label">Priority</label>
                                    <asp:DropDownList ID="ddlNewTaskPriority" runat="server" CssClass="form-input">
                                        <asp:ListItem>High</asp:ListItem>
                                        <asp:ListItem Selected="True">Medium</asp:ListItem>
                                        <asp:ListItem>Low</asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                            </div>

                            <div class="form-grid">
                                <div class="form-group">
                                    <label class="form-label">Start Date</label>
                                    <asp:TextBox ID="txtNewTaskStartDate" runat="server" TextMode="Date"
                                        CssClass="form-input"></asp:TextBox>
                                </div>
                                <div class="form-group">
                                    <label class="form-label">Due Date</label>
                                    <asp:TextBox ID="txtNewTaskDueDate" runat="server" TextMode="Date"
                                        CssClass="form-input"></asp:TextBox>
                                </div>
                            </div>

                            <div class="form-group"
                                style="margin-top: 15px; margin-bottom: 25px; background: #f8fafc; padding: 18px; border-radius: 14px; border: 1px dashed #c7d2fe;">
                                <label class="form-label"
                                    style="color: #6366f1; font-weight: 800; font-size: 0.8rem; margin-bottom: 12px; display: block;">
                                    <i class="fas fa-magic"></i> QUICK SEARCH & AUTO-FILL
                                </label>
                                <asp:TextBox ID="txtSearchAssignee" runat="server" CssClass="form-input"
                                    placeholder="Type staff name to fetch Dept, Desig & Branch..." AutoPostBack="true"
                                    OnTextChanged="txtSearchAssignee_TextChanged" list="dlAllStaff"
                                    style="margin-bottom: 0; border-color: #a5b4fc; background: #fff; box-shadow: 0 4px 6px -1px rgba(99, 102, 241, 0.1);">
                                </asp:TextBox>
                                <datalist id="dlAllStaff" runat="server" ClientIDMode="Static"></datalist>
                                <p style="font-size: 0.7rem; color: #94a3b8; margin-top: 8px; margin-bottom: 0;">
                                    Tip: Type name and click outside or press Enter to auto-fill.
                                </p>
                            </div>

                            <div class="form-grid">
                                <div class="form-group">
                                    <label class="form-label">Department</label>
                                    <asp:DropDownList ID="ddlNewTaskDepartment" runat="server" CssClass="form-input"
                                        AutoPostBack="true" OnSelectedIndexChanged="FilterStaff">
                                    </asp:DropDownList>
                                </div>
                                <div class="form-group">
                                    <label class="form-label">Designation</label>
                                    <asp:DropDownList ID="ddlNewTaskDesignation" runat="server" CssClass="form-input"
                                        AutoPostBack="true" OnSelectedIndexChanged="FilterStaff">
                                    </asp:DropDownList>
                                </div>
                            </div>

                            <div class="form-grid">
                                <div class="form-group">
                                    <label class="form-label">Assigned To</label>
                                    <asp:DropDownList ID="ddlNewTaskAssignee" runat="server" CssClass="form-input">
                                    </asp:DropDownList>
                                </div>
                                <div class="form-group">
                                    <label class="form-label">Branch Location</label>
                                    <asp:DropDownList ID="ddlNewTaskBranch" runat="server" CssClass="form-input">
                                    </asp:DropDownList>
                                </div>
                            </div>

                            <div class="form-group">
                                <label class="form-label">Task Status</label>
                                <asp:DropDownList ID="ddlNewTaskStatus" runat="server" CssClass="form-input">
                                    <asp:ListItem Selected="True">Not Started</asp:ListItem>
                                    <asp:ListItem>In Progress</asp:ListItem>
                                    <asp:ListItem>On Hold</asp:ListItem>
                                    <asp:ListItem>Completed</asp:ListItem>
                                </asp:DropDownList>
                            </div>

                            <div class="form-group">
                                <label class="form-label">Instruction / Goals <span style="color: #ef4444; margin-left: 2px;">*</span></label>
                                <asp:TextBox ID="txtNewTaskDesc" runat="server" TextMode="MultiLine" Rows="4"
                                    CssClass="form-input" placeholder="Step-by-step instructions or goals..."
                                    style="resize: none;"></asp:TextBox>
                            </div>

                            <asp:LinkButton ID="btnCommitTask" runat="server" CssClass="btn-commit"
                                OnClick="btnCommitTask_Click">
                                Commit Action Item
                            </asp:LinkButton>
                        </div>
                    </div>
                </ContentTemplate>
            </asp:UpdatePanel>
        </div>

        <!-- View Task Modal -->
        <div id="viewTaskModal" class="modal-overlay">
            <asp:UpdatePanel ID="upView" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="modal-card" style="max-width: 500px;">
                        <div class="modal-header" style="background: #4f46e5;">
                            <h2>Task Details - <asp:Literal ID="litViewID" runat="server"></asp:Literal>
                            </h2>
                            <button type="button" class="btn-close-modal" aria-label="Close modal"
                                onclick="hideViewTaskModal()">X</button>
                        </div>
                        <div class="modal-body" style="background: #fff; padding: 25px;">
                            <div style="margin-bottom: 20px; border-bottom: 1px solid #f1f5f9; padding-bottom: 15px;">
                                <label
                                    style="font-size: 0.75rem; color: #64748b; font-weight: 700; text-transform: uppercase;">Task
                                    Subject</label>
                                <h3 style="margin: 5px 0; color: #1e293b;">
                                    <asp:Literal ID="litViewSubject" runat="server"></asp:Literal>
                                </h3>
                            </div>
                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 20px;">
                                <div>
                                    <label style="font-size: 0.7rem; color: #94a3b8; font-weight: 600;">ASSIGNED
                                        TO</label>
                                    <p style="margin: 0; font-weight: 700; color: #1e293b;">
                                        <asp:Literal ID="litViewStaff" runat="server"></asp:Literal>
                                    </p>
                                </div>
                                <div>
                                    <label
                                        style="font-size: 0.7rem; color: #94a3b8; font-weight: 600;">DEPARTMENT</label>
                                    <p style="margin: 0; font-weight: 700; color: #1e293b;">
                                        <asp:Literal ID="litViewDept" runat="server"></asp:Literal>
                                    </p>
                                </div>
                                <div>
                                    <label style="font-size: 0.7rem; color: #94a3b8; font-weight: 600;">DUE DATE</label>
                                    <p style="margin: 0; font-weight: 700; color: #ef4444;">
                                        <asp:Literal ID="litViewDue" runat="server"></asp:Literal>
                                    </p>
                                </div>
                                <div>
                                    <label style="font-size: 0.7rem; color: #94a3b8; font-weight: 600;">STATUS</label>
                                    <p style="margin: 0;"><span
                                            style="background: #f1f5f9; padding: 4px 10px; border-radius: 6px; font-weight: 700; font-size: 0.8rem;">
                                            <asp:Literal ID="litViewStatus" runat="server"></asp:Literal>
                                        </span></p>
                                </div>
                            </div>
                            <div
                                style="background: #f8fafc; padding: 15px; border-radius: 12px; border: 1px solid #e2e8f0; font-size: 0.85rem; color: #475569; line-height: 1.5; margin-bottom: 20px;">
                                <asp:Literal ID="litViewDesc" runat="server"></asp:Literal>
                            </div>

                            <!-- Dynamic Timeline Section -->
                            <div class="task-timeline" style="margin-top: 25px;">
                                <label
                                    style="font-size: 0.75rem; color: #64748b; font-weight: 700; text-transform: uppercase; margin-bottom: 20px; display: block;">
                                    Task Activity Timeline</label>

                                <asp:Repeater ID="rptTaskTimeline" runat="server">
                                    <ItemTemplate>
                                        <div
                                            class='<%# If(Eval("IsMilestone"), "timeline-item milestone", "timeline-item activity") %> active'>
                                            <div class="timeline-content">
                                                <label style="color: #6366f1;">
                                                    <%# Eval("EventTitle") %>
                                                </label>
                                                <span style="display: block; font-size: 0.85rem; margin-bottom: 4px;">
                                                    <%# Eval("EventDescription") %>
                                                </span>
                                                <div style="font-size: 0.75rem; color: #94a3b8; font-weight: 600;">
                                                    <i class="far fa-clock"></i>
                                                    <%# Eval("EventDate", "{0:dd MMM hh:mm tt}" ) %>
                                                        <span style="margin-left: 10px; color: #475569;">
                                                            <i class="far fa-user"></i>
                                                            <%# Eval("PerformedBy") %>
                                                        </span>
                                                </div>
                                                <div id="divRemarks" runat="server"
                                                    visible='<%# Not String.IsNullOrEmpty(Convert.ToString(Eval("Remarks"))) %>'
                                                    style="margin-top: 8px; padding: 10px; background: #f8fafc; border-radius: 8px; border-left: 3px solid #6366f1; font-size: 0.8rem; color: #475569; line-height: 1.4;">
                                                    <i class="fas fa-quote-left"
                                                        style="font-size: 0.6rem; color: #6366f1; margin-right: 5px; opacity: 0.5;"></i>
                                                    <%# Eval("Remarks") %>
                                                </div>
                                                <div id="divAttachment" runat="server"
                                                    visible='<%# Not String.IsNullOrEmpty(Convert.ToString(Eval("AttachmentPath"))) %>'
                                                    style="margin-top: 10px;">
                                                    <asp:HyperLink runat="server"
                                                        NavigateUrl='<%# Eval("AttachmentPath") %>' Target="_blank"
                                                        style="text-decoration:none;">
                                                        <asp:PlaceHolder runat="server"
                                                            Visible='<%# Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".jpg") Or Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".jpeg") Or Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".png") %>'>
                                                            <img src='<%# Eval("AttachmentPath") %>'
                                                                style="max-width: 150px; max-height: 100px; border-radius: 8px; border: 1px solid #e2e8f0; transition: transform 0.2s;"
                                                                onmouseover="this.style.transform='scale(1.05)'"
                                                                onmouseout="this.style.transform='scale(1)'" />
                                                        </asp:PlaceHolder>
                                                        <asp:PlaceHolder runat="server"
                                                            Visible='<%# Not (Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".jpg") Or Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".jpeg") Or Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".png")) %>'>
                                                            <div
                                                                style="display:inline-flex; align-items:center; gap:8px; padding:6px 12px; background:#eef2ff; color:#6366f1; border-radius:6px; font-size:0.75rem; font-weight:700;">
                                                                <i class="fas fa-paperclip"></i> View Attachment
                                                            </div>
                                                        </asp:PlaceHolder>
                                                    </asp:HyperLink>
                                                </div>
                                            </div>
                                        </div>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </div>
                            <button type="button" class="btn-commit" onclick="hideViewTaskModal()"
                                style="background: #64748b; margin-top: 25px;">CLOSE VIEW</button>
                        </div> <!-- end modal-body -->
                    </div> <!-- end modal-card -->
                </ContentTemplate>
            </asp:UpdatePanel>
        </div> <!-- end modal-overlay -->

        <!-- Transfer Task Modal (for review) -->
        <div id="transferModal" class="modal-overlay">
            <asp:UpdatePanel ID="upTransfer" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="modal-card">
                        <div class="modal-header" style="background: #4f46e5;">
                            <h2>Transfer Request - Review</h2>
                            <button type="button" class="btn-close-modal" onclick="hideTransferModal()">X</button>
                        </div>
                        <div class="modal-body">
                            <asp:Literal ID="litTransferTaskId" runat="server" Visible="false"></asp:Literal>
                            <div
                                style="background: #f8fafc; padding: 15px; border-radius: 12px; border: 1px solid #e2e8f0; margin-bottom: 20px;">
                                <label
                                    style="font-size: 0.7rem; color: #64748b; font-weight: 800; text-transform: uppercase;">Task
                                    Being Transferred</label>
                                <div style="display: flex; align-items: center; gap: 10px; margin-top: 5px;">
                                    <span
                                        style="background: #eef2ff; color: #6366f1; padding: 4px 10px; border-radius: 6px; font-weight: 800; font-size: 0.85rem;">
                                        <asp:Literal ID="litTransferTaskNo" runat="server"></asp:Literal>
                                    </span>
                                    <span style="font-weight: 700; color: #1e293b;">
                                        <asp:Literal ID="litTransferTitle" runat="server"></asp:Literal>
                                    </span>
                                </div>
                            </div>

                            <div class="form-group">
                                <label class="form-label">Transfer Type</label>
                                <asp:RadioButtonList ID="rblTransferType" runat="server" RepeatDirection="Horizontal"
                                    CssClass="modern-radio-list" AutoPostBack="true"
                                    OnSelectedIndexChanged="TransferTypeChanged" style="width:100%;">
                                    <asp:ListItem Text="Assign to Staff" Value="Staff" Selected="True"></asp:ListItem>
                                    <asp:ListItem Text="Escalate to Admin" Value="Admin"></asp:ListItem>
                                </asp:RadioButtonList>
                            </div>

                            <div class="form-grid">
                                <div class="form-group">
                                    <label class="form-label">Target Department</label>
                                    <asp:DropDownList ID="ddlTransferDept" runat="server" CssClass="form-input"
                                        AutoPostBack="true" OnSelectedIndexChanged="DeptChanged"></asp:DropDownList>
                                </div>
                                <div class="form-group">
                                    <label class="form-label">Assign to Staff</label>
                                    <asp:DropDownList ID="ddlTransferStaff" runat="server" CssClass="form-input">
                                    </asp:DropDownList>
                                </div>
                            </div>

                            <div class="form-group">
                                <label class="form-label">Staff Request Reason</label>
                                <asp:TextBox ID="txtTransferReason" runat="server" TextMode="MultiLine" Rows="3"
                                    CssClass="form-input" placeholder="..." readonly="true" style="background:#f1f5f9;">
                                </asp:TextBox>
                            </div>

                            <div class="alert alert-warning"
                                style="font-size: 0.8rem; font-weight: 600; padding: 12px; border-radius: 10px; margin-bottom: 20px;">
                                <i class="fas fa-info-circle"></i> Once transferred, the task status will reset to "Not
                                Started" for the new owner.
                            </div>

                            <asp:LinkButton ID="btnConfirmTransfer" runat="server" OnClick="btnConfirmTransfer_Click"
                                CssClass="btn-commit">
                                COMPLETE TRANSFER
                            </asp:LinkButton>
                        </div>
                    </div>
                </ContentTemplate>
            </asp:UpdatePanel>
        </div>

        <!-- Custom Toast Notification -->
        <div id="customToast">
            <i class="fas fa-check-circle"></i>
            <span id="toastMessage">Task successfully delegated!</span>
        </div>

        <!-- Summary List Modal -->
        <div id="summaryModal" class="modal-overlay">
            <asp:UpdatePanel ID="upSummary" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="modal-card" style="width: 800px; max-width: 95vw;">
                        <div class="modal-header" id="summaryHeader" runat="server" style="background: #6366f1;">
                            <h2 id="summaryTitle" runat="server">Task Summary</h2>
                            <button type="button" class="btn-close-modal" onclick="hideSummaryModal()">X</button>
                        </div>
                        <div class="modal-body">
                            <div class="table-responsive">
                                <table class="table-mini w-100">
                                    <thead>
                                        <tr>
                                            <th>Staff</th>
                                            <th>Task Title</th>
                                            <th>Due Date</th>
                                            <th>Status</th>
                                            <th>Branch</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <asp:Repeater ID="rptSummary" runat="server">
                                            <ItemTemplate>
                                                <tr>
                                                    <td>
                                                        <div style="display:flex; align-items:center; gap:8px;">
                                                            <div class="emp-avatar" style="width:30px; height:30px; font-size:0.8rem;">
                                                                <%# GetStaffAvatar(Eval("PhotoPath"), Eval("EmployeeName")) %>
                                                            </div>
                                                            <span><%# GetStaffName(Eval("EmployeeName")) %></span>
                                                        </div>
                                                    </td>
                                                    <td style="font-weight:700;"><%# Eval("TaskTitle") %></td>
                                                    <td><%# Eval("Deadline", "{0:dd MMM yyyy}") %></td>
                                                    <td>
                                                        <span class='<%# "status-pill status-" + Eval("Status").ToString().ToLower().Replace(" ", "") %>' style="font-size:0.6rem; min-width:70px;">
                                                            <%# Eval("Status") %>
                                                        </span>
                                                    </td>
                                                    <td style="font-size:0.7rem; color:#64748b;"><%# Eval("Branch") %></td>
                                                </tr>
                                            </ItemTemplate>
                                        </asp:Repeater>
                                        <asp:PlaceHolder ID="phEmptySummary" runat="server" Visible="false">
                                            <tr>
                                                <td colspan="5" style="text-align:center; padding:40px; color:#94a3b8;">
                                                    <i class="fas fa-folder-open" style="font-size:2rem; display:block; margin-bottom:10px;"></i>
                                                    No tasks found for this category.
                                                </td>
                                            </tr>
                                        </asp:PlaceHolder>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </ContentTemplate>
            </asp:UpdatePanel>
        </div>

        <script>
            function showSummaryModal() {
                if (typeof hideLoader === 'function') hideLoader();
                const modal = document.getElementById('summaryModal');
                modal.style.display = 'flex';
                setTimeout(() => modal.classList.add('show'), 10);
            }

            function hideSummaryModal() {
                const modal = document.getElementById('summaryModal');
                modal.classList.remove('show');
                setTimeout(() => modal.style.display = 'none', 300);
            }

            function showCreateTaskModal() {
                if (typeof hideLoader === 'function') hideLoader();
                const modal = document.getElementById('createTaskModal');
                modal.style.display = 'flex';
                setTimeout(() => modal.classList.add('show'), 10);
            }

            function hideCreateTaskModal() {
                const modal = document.getElementById('createTaskModal');
                modal.classList.remove('show');
                setTimeout(() => modal.style.display = 'none', 300);
            }

            function showViewTaskModal() {
                if (typeof hideLoader === 'function') hideLoader();
                const modal = document.getElementById('viewTaskModal');
                modal.style.display = 'flex';
                setTimeout(() => modal.classList.add('show'), 10);
            }

            function hideViewTaskModal() {
                const modal = document.getElementById('viewTaskModal');
                modal.classList.remove('show');
                setTimeout(() => modal.style.display = 'none', 300);
            }

            function showTransferModal() {
                if (typeof hideLoader === 'function') hideLoader();
                const modal = document.getElementById('transferModal');
                modal.style.display = 'flex';
                setTimeout(() => modal.classList.add('show'), 10);
            }

            function hideTransferModal() {
                const modal = document.getElementById('transferModal');
                modal.classList.remove('show');
                setTimeout(() => modal.style.display = 'none', 300);
            }

            function showCustomToast(message, isError = false) {
                const toast = document.getElementById('customToast');
                const msgSpan = document.getElementById('toastMessage');
                msgSpan.innerText = message;

                if (isError) {
                    toast.style.background = '#ef4444';
                    toast.style.boxShadow = '0 10px 15px -3px rgba(239, 68, 68, 0.4)';
                    toast.querySelector('i').className = 'fas fa-exclamation-circle';
                } else {
                    toast.style.background = '#10b981';
                    toast.style.boxShadow = '0 10px 15px -3px rgba(16, 185, 129, 0.4)';
                    toast.querySelector('i').className = 'fas fa-check-circle';
                }

                toast.classList.add('show');
                setTimeout(() => {
                    toast.classList.remove('show');
                }, 4000);
            }

            // Column Filter Logic Variables
            let lastFilterPopup = null;
            let lastFilterValue = '';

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
                const grid = document.getElementById('<%= gvTasks.ClientID %>');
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
                const saved = localStorage.getItem('cols_task_mgmt');
                if (saved) {
                    try { return JSON.parse(saved); } catch (e) {}
                }
                return new Array(TOTAL_COLUMNS).fill(true);
            }

            function saveColState(colIndex, isVisible) {
                const state = getSavedColState();
                state[colIndex] = isVisible;
                localStorage.setItem('cols_task_mgmt', JSON.stringify(state));
            }

            function toggleColVisibility(colIndex, isVisible) {
                const grid = document.getElementById('<%= gvTasks.ClientID %>');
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
                const grid = document.getElementById('<%= gvTasks.ClientID %>');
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
                for (let colIndex = 0; colIndex <= 10; colIndex++) {
                    const chk = document.getElementById('chk_col_' + colIndex);
                    if (chk) chk.checked = state[colIndex];
                }
            }

            // Close popups when clicking outside
            document.addEventListener('click', function(e) {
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
                    if (lastFilterPopup) {
                        const popup = document.getElementById(lastFilterPopup);
                        if (popup) {
                            popup.classList.add('show');
                            const input = popup.querySelector('input');
                            if (input) {
                                input.focus();
                                input.value = lastFilterValue;
                                input.setSelectionRange(input.value.length, input.value.length);
                            }
                        }
                        lastFilterPopup = null;
                    }
                });
            }
        </script>
    </asp:Content>