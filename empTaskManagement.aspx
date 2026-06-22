<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empTaskManagement.aspx.vb"
    Inherits="AttendanceHRSoftware.empTaskManagement" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap"
            rel="stylesheet">
        <style>
            :root {
                --primary-bg: #f5f7fb;
                --card-bg: #ffffff;
                --accent-indigo: #4f46e5;
                --accent-amber: #f59e0b;
                --accent-emerald: #10b981;
                --accent-rose: #ef4444;
                --text-dark: #0f172a;
                --text-muted: #64748b;
                --border-color: #f1f5f9;
            }

            .dashboard-container {
                background-color: var(--primary-bg);
                padding: 32px;
                min-height: 100vh;
                font-family: 'Outfit', sans-serif;
            }

            /* Top Header */
            .page-header {
                margin-bottom: 40px;
                padding: 40px;
                background: linear-gradient(135deg, #ffffff 0%, #f1f5f9 100%);
                border-radius: 32px;
                border: 1px solid #fff;
                box-shadow: 0 10px 30px -15px rgba(0, 0, 0, 0.05);
            }

            .page-header h1 {
                font-size: 2.5rem;
                font-weight: 800;
                color: var(--text-dark);
                margin: 0 0 8px 0;
                letter-spacing: -1px;
            }

            .page-header p {
                color: var(--text-muted);
                margin: 0;
                font-size: 1.1rem;
                font-weight: 500;
            }

            /* Stats Cards - New Premium Look */
            .stat-card-v2 {
                background: #fff;
                padding: 24px;
                border-radius: 20px;
                border: 1px solid rgba(241, 245, 249, 0.5);
                display: flex;
                align-items: center;
                gap: 20px;
                transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
                height: 100%;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.02), 0 2px 4px -1px rgba(0, 0, 0, 0.01);
            }

            .stat-card-v2:hover {
                transform: translateY(-8px) scale(1.02);
                box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.05), 0 10px 10px -5px rgba(0, 0, 0, 0.02);
                border-color: var(--accent-indigo);
            }

            .stat-icon-v2 {
                width: 60px;
                height: 60px;
                border-radius: 18px;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.6rem;
                flex-shrink: 0;
                transition: all 0.3s;
            }

            .stat-card-v2:hover .stat-icon-v2 {
                transform: rotate(-10deg);
            }

            .btn-commit:hover {
                transform: translateY(-2px);
                opacity: 0.9;
            }

            .table-mini {
                font-size: 0.8rem;
                margin-bottom: 15px;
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
                font-weight: 500;
            }

            .filter-panel {
                background: #fff;
                padding: 24px;
                border-radius: 20px;
                border: 1px solid var(--border-color);
                margin-bottom: 30px;
            }

            .search-box-wrap {
                position: relative;
                flex: 1;
                min-width: 250px;
            }

            .search-box-wrap i {
                position: absolute;
                left: 14px;
                top: 50%;
                transform: translateY(-50%);
                color: var(--text-muted);
            }

            .modern-input {
                width: 100%;
                padding: 10px 14px 10px 42px;
                background: var(--primary-bg);
                border: 1px solid transparent;
                border-radius: 12px;
                font-size: 0.9rem;
                transition: all 0.2s;
            }

            .modern-input:focus {
                background: #fff;
                border-color: var(--accent-indigo);
                box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.1);
                outline: none;
            }

            .filter-group {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .filter-group label {
                font-size: 0.75rem;
                font-weight: 800;
                color: var(--text-muted);
                text-transform: uppercase;
            }

            /* Section Heads */
            .section-header {
                margin-bottom: 20px;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            .section-header h2 {
                font-size: 1.1rem;
                font-weight: 800;
                color: var(--text-dark);
                margin: 0;
            }

            /* Task Cards */
            .task-grid-repeater {
                display: grid;
                grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
                gap: 24px;
                margin-bottom: 40px;
            }

            .meta-deadline {
                font-size: 0.8rem;
                font-weight: 700;
            }

            .meta-status-text {
                font-weight: 800;
                font-size: 0.8rem;
            }

            .line-clamp-2 {
                display: -webkit-box;
                -webkit-line-clamp: 2;
                -webkit-box-orient: vertical;
                overflow: hidden;
                line-clamp: 2;
            }

            .task-card-v2 {
                background: #fff;
                border-radius: 24px;
                border: 1px solid var(--border-color);
                padding: 28px;
                position: relative;
                transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
                display: flex;
                flex-direction: column;
            }

            .task-card-v2:hover {
                box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.08);
                transform: translateY(-6px);
                border-color: rgba(79, 70, 229, 0.2);
            }

            .card-top {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 16px;
            }

            .task-id-badge {
                background: var(--primary-bg);
                color: var(--text-muted);
                font-size: 0.72rem;
                font-weight: 800;
                padding: 4px 10px;
                border-radius: 8px;
            }

            .task-title-v2 {
                font-size: 1.15rem;
                font-weight: 800;
                color: var(--text-dark);
                margin-bottom: 12px;
                line-height: 1.4;
            }

            .assigned-by {
                display: flex;
                align-items: center;
                gap: 8px;
                color: var(--text-muted);
                font-size: 0.82rem;
                margin-bottom: 16px;
            }

            .meta-row {
                display: flex;
                gap: 20px;
                margin-bottom: 20px;
                padding-top: 15px;
                border-top: 1px dashed var(--border-color);
            }

            .meta-item {
                display: flex;
                flex-direction: column;
                gap: 4px;
            }

            .meta-item label {
                font-size: 0.65rem;
                font-weight: 700;
                color: var(--text-muted);
                text-transform: uppercase;
            }

            .meta-item span {
                font-size: 0.85rem;
                font-weight: 700;
                color: var(--text-dark);
                display: flex;
                align-items: center;
                gap: 6px;
            }

            .progress-bar-wrap {
                height: 6px;
                background: var(--border-color);
                border-radius: 10px;
                margin-bottom: 24px;
                overflow: hidden;
                display: block;
            }

            .progress-fill {
                height: 100%;
                background: var(--accent-indigo);
                border-radius: 10px;
                width: 0%;
            }

            .card-actions {
                display: grid;
                grid-template-columns: 1fr 1fr 1fr;
                gap: 8px;
                margin-top: 20px;
            }



            .btn-card {
                padding: 8px 10px;
                border-radius: 10px;
                font-size: 0.72rem;
                font-weight: 700;
                text-align: center;
                border: 1.5px solid #f8fafc;
                background: #f8fafc;
                color: #475569;
                cursor: pointer;
                transition: all 0.2s;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 8px;
                text-decoration: none !important;
            }

            .btn-card i {
                font-size: 1rem;
            }

            .btn-card:hover {
                background: #fff;
                border-color: var(--accent-indigo);
                color: var(--accent-indigo);
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            }

            .btn-card-primary {
                background: var(--accent-indigo);
                border-color: var(--accent-indigo);
                color: #fff;
            }

            .btn-card-primary:hover {
                background: #4338ca;
                color: #fff;
                transform: scale(1.02);
            }

            /* Status & Priority Badges */
            .badge-status {
                padding: 4px 10px;
                border-radius: 50px;
                font-size: 0.65rem;
                font-weight: 800;
                text-transform: uppercase;
            }

            .status-pill-indigo {
                background: #eef2ff;
                color: #4f46e5;
            }

            .status-pill-amber {
                background: #fffbeb;
                color: #d97706;
            }

            .status-pill-emerald {
                background: #ecfdf5;
                color: #059669;
            }

            .status-pill-rose {
                background: #fff1f2;
                color: #f43f5e;
            }

            /* Modal Overlays */
            .modal-overlay {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(15, 23, 42, 0.6);
                backdrop-filter: blur(6px);
                display: none;
                align-items: center;
                justify-content: center;
                z-index: 2000;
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
                width: 650px;
                max-width: 95%;
                border-radius: 24px;
                box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
                max-height: 85vh;
                display: flex;
                flex-direction: column;
                overflow: hidden;
                transform: translateY(20px);
                transition: all 0.3s;
            }

            .modal-overlay.show .modal-card {
                transform: translateY(0);
            }

            .m-header {
                background: var(--accent-indigo);
                padding: 20px 24px;
                display: flex;
                justify-content: space-between;
                align-items: center;
                color: #fff;
            }

            .m-body {
                padding: 24px;
                overflow-y: auto;
            }

            .btn-commit {
                width: 100%;
                background: var(--accent-indigo);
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
            }

            .btn-commit:hover {
                background: #4f46e5;
                transform: translateY(-2px);
            }

            /* Priority Colors */
            .prio-high {
                background: #fff1f2;
                color: #f43f5e;
            }

            .prio-medium {
                background: #fffbeb;
                color: #d97706;
            }

            .prio-low {
                background: #ecfdf5;
                color: #10b981;
            }

            .btn-transfer-badge {
                width: 26px;
                height: 26px;
                border-radius: 6px;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                background: #f1f5f9;
                color: #64748b;
                border: 1px solid #e2e8f0;
                cursor: pointer;
                transition: all 0.2s;
                margin-left: 8px;
                text-decoration: none !important;
            }

            .btn-transfer-badge:hover {
                background: #6366f1;
                color: #fff;
                border-color: #6366f1;
                transform: rotate(15deg);
            }
            @media (max-width: 576px) {
                .card-actions {
                    grid-template-columns: 1fr;
                }

                .modern-filter-bar {
                    padding: 20px;
                }

                .section-header {
                    flex-direction: column;
                    align-items: flex-start;
                    gap: 10px;
                }

                .page-header {
                    padding: 20px;
                    margin-bottom: 20px;
                }
                
                .page-header h1 {
                    font-size: 1.8rem;
                }

                .stat-card-v2 {
                    padding: 15px;
                    gap: 12px;
                }

                .stat-icon-v2 {
                    width: 45px;
                    height: 45px;
                    font-size: 1.2rem;
                }

                .stat-val {
                    font-size: 1.2rem !important;
                }

                .filter-panel {
                    padding: 15px;
                }

                .dashboard-container {
                    padding: 15px;
                }

                .modal-card {
                    width: 95% !important;
                    margin: 0 auto;
                }

                .m-header {
                    padding: 15px;
                }

                .m-body {
                    padding: 15px;
                }
                
                table[id*="rblTransferType"] td {
                    display: block;
                    padding-bottom: 10px;
                }
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <asp:UpdatePanel ID="upMain" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
            <ContentTemplate>
                <div class="dashboard-container">
                    <!-- Page Title -->
                    <div class="page-header">
                        <h1>My Tasks</h1>
                        <p>Track, update, and manage your assigned tasks efficiently.</p>
                    </div>

                    <!-- Stats Strip -->
                    <div class="row g-4 mb-4">
                        <div class="col-12 col-sm-6 col-lg-3">
                            <div class="stat-card-v2">
                                <div class="stat-icon-v2" style="background: #eef2ff; color: #6366f1;">
                                    <i class="fas fa-tasks"></i>
                                </div>
                                <div class="stat-info">
                                    <h4
                                        style="font-size:0.65rem; color:var(--text-muted); font-weight:800; text-transform:uppercase; margin-bottom:4px;">
                                        Total Assigned</h4>
                                    <p class="stat-val"
                                        style="font-size:1.5rem; font-weight:800; color:var(--text-dark); margin:0;">
                                        <asp:Label ID="lblStatTotal" runat="server">0</asp:Label>
                                    </p>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-sm-6 col-lg-3">
                            <div class="stat-card-v2">
                                <div class="stat-icon-v2" style="background: #fffbeb; color: #d97706;">
                                    <i class="fas fa-spinner fa-spin"></i>
                                </div>
                                <div class="stat-info">
                                    <h4
                                        style="font-size:0.65rem; color:var(--text-muted); font-weight:800; text-transform:uppercase; margin-bottom:4px;">
                                        In Progress</h4>
                                    <p class="stat-val"
                                        style="font-size:1.5rem; font-weight:800; color:var(--text-dark); margin:0;">
                                        <asp:Label ID="lblStatProgress" runat="server">0</asp:Label>
                                    </p>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-sm-6 col-lg-3">
                            <div class="stat-card-v2">
                                <div class="stat-icon-v2" style="background: #ecfdf5; color: #10b981;">
                                    <i class="fas fa-check-circle"></i>
                                </div>
                                <div class="stat-info">
                                    <h4
                                        style="font-size:0.65rem; color:var(--text-muted); font-weight:800; text-transform:uppercase; margin-bottom:4px;">
                                        Completed</h4>
                                    <p class="stat-val"
                                        style="font-size:1.5rem; font-weight:800; color:var(--text-dark); margin:0;">
                                        <asp:Label ID="lblStatCompleted" runat="server">0</asp:Label>
                                    </p>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-sm-6 col-lg-3">
                            <div class="stat-card-v2">
                                <div class="stat-icon-v2" style="background: #fff1f2; color: #f43f5e;">
                                    <i class="fas fa-exclamation-triangle"></i>
                                </div>
                                <div class="stat-info">
                                    <h4
                                        style="font-size:0.65rem; color:var(--text-muted); font-weight:800; text-transform:uppercase; margin-bottom:4px;">
                                        Overdue</h4>
                                    <p class="stat-val"
                                        style="font-size:1.5rem; font-weight:800; color:var(--text-dark); margin:0;">
                                        <asp:Label ID="lblStatOverdue" runat="server">0</asp:Label>
                                    </p>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Filters -->
                    <div class="filter-panel mb-5">
                        <div class="row g-3 align-items-center">
                            <div class="col-12 col-lg-5">
                                <div class="search-box-wrap" style="margin:0;">
                                    <i class="fas fa-search"></i>
                                    <asp:TextBox ID="txtTaskSearch" runat="server" CssClass="modern-input"
                                        placeholder="Search by task title..." AutoPostBack="true"
                                        OnTextChanged="FilterChanged"></asp:TextBox>
                                </div>
                            </div>
                            <div class="col-12 col-md-4 col-lg-2">
                                <div class="filter-group" style="margin:0;">
                                    <label>Priority</label>
                                    <asp:DropDownList ID="ddlFilterPriority" runat="server" CssClass="modern-input"
                                        style="padding-left:14px;" AutoPostBack="true"
                                        OnSelectedIndexChanged="FilterChanged">
                                        <asp:ListItem Text="All Priorities" Value="" />
                                        <asp:ListItem Text="High" Value="High" />
                                        <asp:ListItem Text="Medium" Value="Medium" />
                                        <asp:ListItem Text="Low" Value="Low" />
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="col-6 col-md-4 col-lg-2">
                                <div class="filter-group" style="margin:0;">
                                    <label>From</label>
                                    <asp:TextBox ID="txtFilterStartDate" runat="server" TextMode="Date"
                                        CssClass="modern-input" style="padding-left:14px;" AutoPostBack="true"
                                        OnTextChanged="FilterChanged"></asp:TextBox>
                                </div>
                            </div>
                            <div class="col-6 col-md-4 col-lg-2">
                                <div class="filter-group" style="margin:0;">
                                    <label>Due date</label>
                                    <asp:TextBox ID="txtFilterDueDate" runat="server" TextMode="Date"
                                        CssClass="modern-input" style="padding-left:14px;" AutoPostBack="true"
                                        OnTextChanged="FilterChanged"></asp:TextBox>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Priority Tasks Section -->
                    <div class="section-header">
                        <h2>My Active Tasks</h2>
                    </div>
                    <div class="row g-4 mb-5">
                        <asp:Repeater ID="rptPriorityTasks" runat="server" OnItemCommand="rptTasks_ItemCommand">
                            <ItemTemplate>
                                <div class="col-12 col-md-6 col-xl-4">
                                    <div class="task-card-v2 h-100">
                                        <div class="card-top">
                                            <span class="task-id-badge">
                                                <%# Eval("TaskId") %>
                                            </span>
                                            <div style="display: flex; align-items: center;">
                                                <span class='<%# GetPriorityBadgeClass(Eval("Priority")) %>'>
                                                    <%# Eval("Priority") %>
                                                </span>
                                                <asp:LinkButton ID="btnBatchTransfer" runat="server"
                                                    CommandName="Transfer" CommandArgument='<%# Eval("TaskId") %>'
                                                    CssClass="btn-transfer-badge" title="Transfer Task"
                                                    Visible='<%# Not Eval("IsTransferPending") %>'>
                                                    <i class="fas fa-exchange-alt"></i>
                                                </asp:LinkButton>
                                                <span class="badge"
                                                    style="background: rgba(245, 158, 11, 0.1); color: #f59e0b; font-size: 0.65rem; font-weight: 800; padding: 4px 8px; border-radius: 6px; margin-left:8px;"
                                                    title="Transfer Pending Review" runat="server"
                                                    visible='<%# Eval("IsTransferPending") %>'>
                                                    <i class="fas fa-clock"></i> Requested
                                                </span>
                                            </div>
                                        </div>
                                        <h3 class="task-title-v2">
                                            <%# Eval("TaskTitle") %>
                                        </h3>
                                        <div class="assigned-by">
                                            <i class="fas fa-user-shield"></i>
                                            <%# If(Eval("AssignedBy") IsNot Nothing AndAlso Eval("AssignedBy").ToString() <> "", AttendanceHRSoftware.UserHelper.GetAdminDisplayName(Eval("AssignedBy").ToString()), "Management") %>
                                        </div>
                                        <div class="progress-bar-wrap">
                                            <div class="progress-fill" style='<%# GetProgressStyle(Eval("Status")) %>'>
                                            </div>
                                        </div>
                                        <div class="meta-row">
                                            <div class="meta-item">
                                                <label>Due Date</label>
                                                <span
                                                    style='<%# GetDueDateStyleExpression(Eval("Deadline"), Eval("Status")) %>'>
                                                    <i class="far fa-calendar-alt"></i>
                                                    <%# FormatTaskDate(Eval("Deadline")) %>
                                                </span>
                                            </div>
                                            <div class="meta-item">
                                                <label>Status</label>
                                                <span><i class="fas fa-circle"
                                                        style='<%# GetStatusColorExpression(Eval("Status")) %>'></i>
                                                    <%# Eval("Status") %>
                                                </span>
                                            </div>
                                        </div>
                                        <div class="card-actions">
                                            <asp:LinkButton runat="server" CommandName="View"
                                                CommandArgument='<%# Eval("TaskId") %>' CssClass="btn-card">
                                                <i class="fas fa-eye"></i> View Details
                                            </asp:LinkButton>
                                            <asp:LinkButton runat="server" CommandName="Start"
                                                CommandArgument='<%# Eval("TaskId") %>' CssClass="btn-card"
                                                Visible='<%# Eval("Status").ToString() = "Not Started" %>'
                                                style="background: #e0f2fe; color: #0369a1; border-color: #bae6fd;">
                                                <i class="fas fa-play"></i> Start Task
                                            </asp:LinkButton>
                                            <asp:LinkButton runat="server" CommandName="Update"
                                                CommandArgument='<%# Eval("TaskId") %>'
                                                CssClass="btn-card btn-card-primary"
                                                Enabled='<%# Not Eval("IsTransferPending") %>'
                                                style='<%# If(Eval("IsTransferPending"), "opacity:0.5; cursor:not-allowed;", "") %>'>
                                                <i class="fas fa-edit"></i> Update
                                            </asp:LinkButton>
                                        </div>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>

                    <!-- My Completed Tasks Section -->
                    <div class="section-header">
                        <h2>My Completed Tasks</h2>
                        <span style="font-size: 0.85rem; color: var(--text-muted); font-weight: 700;">
                            TOTAL: <asp:Literal ID="litTaskCount" runat="server">0</asp:Literal> TASKS
                        </span>
                    </div>
                    <div class="row g-4 mb-4">
                        <asp:Repeater ID="rptAllTasks" runat="server" OnItemCommand="rptTasks_ItemCommand">
                            <ItemTemplate>
                                <div class="col-12 col-md-6 col-xl-4">
                                    <div class="task-card-v2 h-100" style="border-left: 4px solid #10b981;">
                                        <div class="card-top" style="margin-bottom: 12px;">
                                            <span class="task-id-badge">
                                                <%# Eval("TaskId") %>
                                            </span>
                                            <span class='<%# GetStatusBadgeClass(Eval("Status")) %>'>
                                                <%# Eval("Status") %>
                                            </span>
                                        </div>
                                        <h3 class="task-title-v2 line-clamp-2" style="font-size:0.95rem;">
                                            <%# Eval("TaskTitle") %>
                                        </h3>
                                        <div class="assigned-by" style="font-size:0.75rem; margin-bottom:12px;">
                                            <i class="fas fa-user-shield"></i>
                                            <%# If(Eval("AssignedBy") IsNot Nothing AndAlso Eval("AssignedBy").ToString() <> "", AttendanceHRSoftware.UserHelper.GetAdminDisplayName(Eval("AssignedBy").ToString()), Eval("Branch")) %>
                                        </div>
                                        <div class="meta-row">
                                            <div class="meta-item">
                                                <label style="font-size:0.6rem;">Deadline</label>
                                                <span class="meta-deadline"
                                                    style='<%# GetDueDateStyleExpression(Eval("Deadline"), Eval("Status")) %>'>
                                                    <i class="far fa-calendar-check" style="margin-right:4px;"></i>
                                                    <%# FormatTaskDate(Eval("Deadline")) %>
                                                </span>
                                            </div>
                                            <div class="meta-item">
                                                <label style="font-size:0.6rem;">Status</label>
                                                <span class="meta-status-text"><i class="fas fa-circle-check"
                                                        style='<%# GetStatusColorExpression(Eval("Status")) %>; font-size:0.75rem; margin-right:4px;'></i>
                                                    <%# Eval("Status") %>
                                                </span>
                                            </div>
                                        </div>
                                        <div class="card-actions" style="margin-top:auto;">
                                            <asp:LinkButton runat="server" CommandName="View"
                                                CommandArgument='<%# Eval("TaskId") %>' CssClass="btn-card"
                                                style="width:100%; justify-content:center; padding:8px; font-size:0.85rem;">
                                                <i class="fas fa-eye"></i> View Details
                                            </asp:LinkButton>
                                        </div>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>


                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <div
                            style="text-align:center; padding:80px 20px; background:#fff; border-radius:24px; border:1px dashed var(--border-color); margin-bottom:40px;">
                            <div
                                style="width:80px; height:80px; background:var(--primary-bg); color:var(--accent-indigo); border-radius:50%; display:flex; align-items:center; justify-content:center; margin:0 auto 24px; font-size:2rem;">
                                <i class="fas fa-clipboard-check"></i>
                            </div>
                            <h2 style="font-size:1.5rem; font-weight:800; color:var(--text-dark); margin-bottom:8px;">
                                All caught up!</h2>
                            <p style="color:var(--text-muted); font-weight:600;">You don't have any pending tasks at the
                                moment.</p>
                        </div>
                    </asp:PlaceHolder>

                    <!-- Upload Modal -->
                    <div id="uploadModal" class="modal-overlay">
                        <div class="modal-card">
                            <div class="m-header" style="background:var(--accent-amber);">
                                <h2 style="font-size:1rem; font-weight:800; margin:0;">UPLOAD FILE</h2>
                                <button type="button" onclick="hideUploadModal()"
                                    style="background:none; border:none; color:#fff; font-size:1.2rem; cursor:pointer; font-weight:800;">X</button>
                            </div>
                            <div class="m-body">
                                <div style="margin-bottom: 20px;">
                                    <label class="form-label">Task ID</label>
                                    <div style="font-weight: 700; color: var(--text-dark);">
                                        <asp:Literal ID="litUploadTaskID" runat="server"></asp:Literal>
                                    </div>
                                </div>
                                <div style="margin-bottom: 20px;">
                                    <label class="form-label">Choose File</label>
                                    <asp:FileUpload ID="fuTaskFile" runat="server" CssClass="form-control"
                                        style="width:100%; padding:10px; border:1px solid var(--border-color); border-radius:8px;" />
                                </div>
                                <asp:Button ID="btnUploadFile" runat="server" Text="SUBMIT FILE" CssClass="btn-commit"
                                    style="background:var(--accent-amber);" OnClick="btnUploadFile_Click" />
                            </div>
                        </div>
                    </div>

                    <!-- Update Task Modal -->
                    <div id="updateTaskModal" class="modal-overlay">
                        <asp:UpdatePanel ID="upUpdate" runat="server" UpdateMode="Conditional">
                            <ContentTemplate>
                                <div class="modal-card">
                                    <div class="m-header">
                                        <h2
                                            style="font-size:1rem; font-weight:800; margin:0; text-transform:uppercase;">
                                            Update Progress</h2>
                                        <button type="button" class="btn-close-modal" onclick="hideUpdateTaskModal()"
                                            style="background:none; border:none; color:#fff; font-size:1.2rem; cursor:pointer; font-weight:800;">X</button>
                                    </div>
                                    <div class="m-body">
                                        <div style="margin-bottom: 20px;">
                                            <label class="form-label">Task ID</label>
                                            <div style="font-weight: 700; color: var(--text-dark);">
                                                <asp:Literal ID="litEditID" runat="server"></asp:Literal>
                                            </div>
                                        </div>
                                        <div style="margin-bottom: 20px;">
                                            <label class="form-label">Subject</label>
                                            <div style="font-weight: 800; color: var(--accent-indigo);">
                                                <asp:Literal ID="litEditTitle" runat="server"></asp:Literal>
                                            </div>
                                        </div>
                                        <div style="margin-bottom: 20px;">
                                            <label class="form-label">Progress Status</label>
                                            <asp:DropDownList ID="ddlEditStatus" runat="server" CssClass="form-control"
                                                style="width:100%; padding:12px; border-radius:12px; border:1px solid var(--border-color); background:var(--primary-bg);">
                                                <asp:ListItem>Not Started</asp:ListItem>
                                                <asp:ListItem>In Progress</asp:ListItem>
                                                <asp:ListItem>On Hold</asp:ListItem>
                                                <asp:ListItem>Completed</asp:ListItem>
                                            </asp:DropDownList>
                                        </div>
                                        <div
                                            style="background: var(--primary-bg); padding: 15px; border-radius: 12px; border: 1px solid var(--border-color); margin-bottom: 20px;">
                                            <label
                                                style="font-size: 0.65rem; color: var(--text-muted); font-weight: 800; display: block; margin-bottom: 5px;">INSTRUCTIONS</label>
                                            <p
                                                style="margin: 0; font-size: 0.85rem; line-height: 1.6; color: var(--text-dark);">
                                                <asp:Literal ID="litEditDesc" runat="server"></asp:Literal>
                                            </p>
                                        </div>

                                        <div style="margin-bottom: 20px;">
                                            <div
                                                style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px;">
                                                <label class="form-label"
                                                    style="margin: 0; font-size: 0.75rem; color: var(--text-muted);">TASK
                                                    TIMELINE</label>
                                                <asp:LinkButton ID="btnAddLog" runat="server" OnClick="btnAddLog_Click"
                                                    style="font-size: 0.75rem; color: #6366f1; text-decoration: none; font-weight: 700;">
                                                    <i class="fas fa-plus-circle"></i> ADD UPDATE
                                                </asp:LinkButton>
                                            </div>
                                            <asp:GridView ID="gvLogHistory" runat="server" AutoGenerateColumns="False"
                                                CssClass="table-mini" Width="100%"
                                                OnRowCommand="gvLogHistory_RowCommand" GridLines="None"
                                                ShowHeaderWhenEmpty="true">
                                                <Columns>
                                                    <asp:BoundField DataField="LogDate" HeaderText="Date & Time"
                                                        DataFormatString="{0:dd MMM hh:mm tt}" />
                                                    <asp:BoundField DataField="CreatedBy" HeaderText="By"
                                                        ItemStyle-Font-Bold="true" />
                                                    <asp:BoundField DataField="ProgressPercentage" HeaderText="%"
                                                        ItemStyle-HorizontalAlign="Center"
                                                        HeaderStyle-HorizontalAlign="Center" />
                                                    <asp:TemplateField HeaderText="Attach"
                                                        ItemStyle-HorizontalAlign="Center">
                                                        <ItemTemplate>
                                                            <asp:HyperLink runat="server"
                                                                NavigateUrl='<%# Eval("AttachmentPath") %>'
                                                                Visible='<%# Not String.IsNullOrEmpty(Eval("AttachmentPath")) %>'
                                                                Target="_blank" style="text-decoration:none;">
                                                                <asp:PlaceHolder runat="server"
                                                                    Visible='<%# Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".jpg") Or Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".jpeg") Or Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".png") %>'>
                                                                    <img src='<%# Eval("AttachmentPath") %>'
                                                                        style="width: 30px; height: 30px; object-fit: cover; border-radius: 4px; border: 1px solid #e2e8f0;" />
                                                                </asp:PlaceHolder>
                                                                <asp:PlaceHolder runat="server"
                                                                    Visible='<%# Not (Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".jpg") Or Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".jpeg") Or Convert.ToString(Eval("AttachmentPath")).ToLower().EndsWith(".png")) %>'>
                                                                    <i class="fas fa-paperclip"
                                                                        style="color: #6366f1;"></i>
                                                                </asp:PlaceHolder>
                                                            </asp:HyperLink>
                                                        </ItemTemplate>
                                                    </asp:TemplateField>
                                                    <asp:TemplateField ItemStyle-HorizontalAlign="Right">
                                                        <ItemTemplate>
                                                            <asp:LinkButton runat="server" CommandName="EditLog"
                                                                CommandArgument='<%# Eval("LogId") %>'
                                                                style="color: #64748b;">
                                                                <i class="fas fa-edit"></i>
                                                            </asp:LinkButton>
                                                        </ItemTemplate>
                                                    </asp:TemplateField>
                                                </Columns>
                                                <EmptyDataTemplate>
                                                    <div
                                                        style="font-size: 0.75rem; color: #94a3b8; text-align: center; padding: 10px; background: #f8fafc; border-radius: 8px;">
                                                        No updates recorded yet.</div>
                                                </EmptyDataTemplate>
                                            </asp:GridView>
                                        </div>

                                        <asp:LinkButton ID="btnUpdateCommit" runat="server" CssClass="btn-commit"
                                            OnClick="btnUpdateCommit_Click">
                                            SAVE PROGRESS
                                        </asp:LinkButton>
                                    </div>
                                </div>
                            </ContentTemplate>
                        </asp:UpdatePanel>
                    </div>

                    <!-- Progress Log Sub-Modal -->
                    <div id="logModal" class="modal-overlay" style="z-index: 3000 !important;">
                        <asp:UpdatePanel ID="upLog" runat="server" UpdateMode="Conditional">
                            <ContentTemplate>
                                <div class="modal-card" style="width: 420px;">
                                    <div class="m-header" style="background:#6366f1;">
                                        <h2 style="font-size:0.9rem; font-weight: 800;">PROGRESS RECORD</h2>
                                        <button type="button" class="btn-close-modal"
                                            style="background: none; border: none; color: white; font-size: 1.5rem;"
                                            onclick="hideLogModal()">X</button>
                                    </div>
                                    <div class="m-body" style="padding: 25px;">
                                        <asp:HiddenField ID="hfLogId" runat="server" />
                                        <div style="margin-bottom: 20px;">
                                            <label class="form-label">Recorded At</label>
                                            <asp:TextBox ID="txtLogDateTime" runat="server" CssClass="form-control"
                                                ReadOnly="true"
                                                style="width: 100%; padding: 12px; border-radius: 12px; border: 1px solid var(--border-color); background: #f8fafc; color: #64748b; font-weight: 600;">
                                            </asp:TextBox>
                                        </div>
                                        <div style="margin-bottom: 25px;">
                                            <label class="form-label">Progress Level (%)</label>
                                            <asp:TextBox ID="txtLogProgressValue" runat="server" CssClass="form-control"
                                                placeholder="e.g. 50"
                                                style="width: 100%; padding: 12px; border-radius: 12px; border: 1px solid var(--border-color); font-weight: 700; color: #1e293b;">
                                            </asp:TextBox>
                                        </div>
                                        <div style="margin-bottom: 25px;">
                                            <label class="form-label">Progress Description</label>
                                            <asp:TextBox ID="txtLogDescription" runat="server" CssClass="form-control"
                                                TextMode="MultiLine" Rows="3" placeholder="What did you work on?..."
                                                style="width: 100%; padding: 12px; border-radius: 12px; border: 1px solid var(--border-color); font-weight: 500; color: #1e293b; resize: none;">
                                            </asp:TextBox>
                                        </div>
                                        <div style="margin-bottom: 25px;">
                                            <label class="form-label">Attachment (Image/PDF)</label>
                                            <asp:FileUpload ID="fuLogFile" runat="server" CssClass="form-control"
                                                style="width: 100%; padding: 10px; border-radius: 12px; border: 1px solid var(--border-color); font-size: 0.85rem;" />
                                        </div>
                                        <div style="display: flex; gap: 12px;">
                                            <button type="button" class="btn-commit" onclick="hideLogModal()"
                                                style="background: #94a3b8; box-shadow: none;">CANCEL</button>
                                            <asp:LinkButton ID="btnSaveLog" runat="server" CssClass="btn-commit"
                                                OnClick="btnSaveLog_Click">
                                                CONFIRM
                                            </asp:LinkButton>
                                        </div>
                                    </div>
                                </div>
                            </ContentTemplate>
                            <Triggers>
                                <asp:PostBackTrigger ControlID="btnSaveLog" />
                            </Triggers>
                        </asp:UpdatePanel>
                    </div>

                    <!-- View Task Modal -->
                    <div id="viewTaskModal" class="modal-overlay">
                        <asp:UpdatePanel ID="upView" runat="server" UpdateMode="Conditional">
                            <ContentTemplate>
                                <div class="modal-card">
                                    <div class="m-header" style="background:#475569;">
                                        <h2 style="font-size:1rem; font-weight:800; margin:0;">TASK DETAILS</h2>
                                        <button type="button" onclick="hideViewTaskModal()"
                                            style="background:none; border:none; color:#fff; font-size:1.2rem; cursor:pointer; font-weight:800;">X</button>
                                    </div>
                                    <div class="m-body">
                                        <div style="margin-bottom: 20px;">
                                            <label class="form-label">Task Title</label>
                                            <h3 style="margin:0; font-weight:800;">
                                                <asp:Literal ID="litViewTitle" runat="server"></asp:Literal>
                                            </h3>
                                        </div>
                                        <div
                                            style="display:grid; grid-template-columns:1fr 1fr; gap:15px; margin-bottom:20px;">
                                            <div>
                                                <label class="form-label">Priority</label>
                                                <div style="font-weight:700;">
                                                    <asp:Literal ID="litViewPriority" runat="server"></asp:Literal>
                                                </div>
                                            </div>
                                            <div>
                                                <label class="form-label">Status</label>
                                                <div style="font-weight:700;">
                                                    <asp:Literal ID="litViewStatus" runat="server"></asp:Literal>
                                                </div>
                                            </div>
                                        </div>
                                        <div
                                            style="display:grid; grid-template-columns:1fr 1fr; gap:15px; margin-bottom:20px;">
                                            <div>
                                                <label class="form-label">Started At</label>
                                                <div style="font-weight:700; color:var(--accent-indigo);">
                                                    <asp:Literal ID="litViewStartedAt" runat="server"></asp:Literal>
                                                </div>
                                            </div>
                                        </div>
                                        <div style="margin-bottom: 20px;">
                                            <label class="form-label">Full Instructions</label>
                                            <div
                                                style="background:var(--primary-bg); padding:15px; border-radius:12px; border:1px solid var(--border-color); color:var(--text-dark); line-height:1.6; font-size:0.9rem;">
                                                <asp:Literal ID="litViewDesc" runat="server"></asp:Literal>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </ContentTemplate>
                        </asp:UpdatePanel>
                    </div>
                </div>
            </ContentTemplate>
            <Triggers>
                <asp:PostBackTrigger ControlID="btnUploadFile" />
            </Triggers>
        </asp:UpdatePanel>
        <!-- Transfer Task Modal -->
        <div id="transferModal" class="modal-overlay">
            <asp:UpdatePanel ID="upTransfer" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="modal-card">
                        <div class="m-header" style="background: #4f46e5;">
                            <h2 style="font-size: 1rem; font-weight: 800; margin: 0; text-transform: uppercase;">
                                Transfer Task</h2>
                            <button type="button" onclick="hideTransferModal()"
                                style="background:none; border:none; color:#fff; font-size:1.2rem; cursor:pointer; font-weight:800;">X</button>
                        </div>
                        <div class="m-body">
                            <div class="row g-3">
                                <div class="col-12">
                                    <label class="form-label"
                                        style="font-size: 0.7rem; font-weight: 800; color: #64748b; text-transform: uppercase;">Task
                                        being transferred</label>
                                    <div
                                        style="background: #f8fafc; padding: 12px; border-radius: 10px; border: 1px solid #f1f5f9; display: flex; align-items: center; gap: 10px;">
                                        <span style="font-weight: 800; color: #4f46e5;">
                                            <asp:Literal ID="litTransferTaskId" runat="server" />
                                        </span>
                                        <span style="color: #cbd5e1;">|</span>
                                        <span style="font-weight: 600; color: #334155;">
                                            <asp:Literal ID="litTransferTitle" runat="server" />
                                        </span>
                                    </div>
                                </div>

                                <div class="col-12">
                                    <label class="form-label"
                                        style="font-size: 0.7rem; font-weight: 800; color: #64748b; text-transform: uppercase;">Select
                                        Action Type</label>
                                    <div
                                        style="background: #f8fafc; padding: 10px; border-radius: 12px; border: 1px solid #f1f5f9;">
                                        <asp:RadioButtonList ID="rblTransferType" runat="server"
                                            RepeatDirection="Horizontal" AutoPostBack="true"
                                            OnSelectedIndexChanged="TransferTypeChanged"
                                            style="width: 100%; font-weight: 700; color: #475569;">
                                            <asp:ListItem Text="&nbsp;Assign to Staff&nbsp;&nbsp;&nbsp;" Value="Staff"
                                                Selected="True"></asp:ListItem>
                                            <asp:ListItem Text="&nbsp;Escalate to Admin" Value="Admin"></asp:ListItem>
                                        </asp:RadioButtonList>
                                    </div>
                                </div>

                                <div class="col-md-6">
                                    <label class="form-label"
                                        style="font-size: 0.7rem; font-weight: 800; color: #64748b; text-transform: uppercase;">Target
                                        Department</label>
                                    <asp:DropDownList ID="ddlTransferDept" runat="server" CssClass="modern-input"
                                        style="padding-left:14px;" AutoPostBack="true"
                                        OnSelectedIndexChanged="DeptChanged">
                                        <asp:ListItem Text="All Departments" Value=""></asp:ListItem>
                                    </asp:DropDownList>
                                </div>

                                <div class="col-md-6">
                                    <label class="form-label"
                                        style="font-size: 0.7rem; font-weight: 800; color: #64748b; text-transform: uppercase;">Assign
                                        To Staff</label>
                                    <asp:DropDownList ID="ddlTransferStaff" runat="server" CssClass="modern-input"
                                        style="padding-left:14px;">
                                    </asp:DropDownList>
                                </div>

                                <div class="col-12">
                                    <label class="form-label"
                                        style="font-size: 0.7rem; font-weight: 800; color: #64748b; text-transform: uppercase;">Reason
                                        for Transfer</label>
                                    <asp:TextBox ID="txtTransferReason" runat="server" CssClass="modern-input"
                                        TextMode="MultiLine" Rows="3"
                                        placeholder="Explain why this task is being reassigned..."
                                        style="padding-left:14px;"></asp:TextBox>
                                </div>
                            </div>

                            <div style="margin-top: 24px;">
                                <asp:LinkButton ID="btnConfirmTransfer" runat="server" CssClass="btn-commit"
                                    OnClick="btnConfirmTransfer_Click">
                                    COMPLETE TRANSFER
                                </asp:LinkButton>
                            </div>
                        </div>
                    </div>
                </ContentTemplate>
            </asp:UpdatePanel>
        </div>

        <script>
            function showModal(modalId) {
                const modal = document.getElementById(modalId);
                modal.style.display = 'flex';
                setTimeout(() => modal.classList.add('show'), 10);
            }

            function hideModal(modalId) {
                const modal = document.getElementById(modalId);
                modal.classList.remove('show');
                setTimeout(() => modal.style.display = 'none', 300);
            }

            function showUploadModal() { showModal('uploadModal'); }
            function hideUploadModal() { hideModal('uploadModal'); }
            function showUpdateTaskModal() { document.getElementById('updateTaskModal').classList.add('show'); }
            function hideUpdateTaskModal() { document.getElementById('updateTaskModal').classList.remove('show'); }

            function showLogModal() { document.getElementById('logModal').classList.add('show'); }
            function hideLogModal() { document.getElementById('logModal').classList.remove('show'); }

            function showViewTaskModal() { document.getElementById('viewTaskModal').classList.add('show'); }
            function hideViewTaskModal() { hideModal('viewTaskModal'); }
            function showTransferModal() { showModal('transferModal'); }
            function hideTransferModal() { hideModal('transferModal'); }
        </script>
    </asp:Content>