<%@ Page Title="Requests Notification" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false"
    CodeBehind="RequestsNotification.aspx.vb" Inherits="AttendanceHRSoftware.RequestsNotification" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="MainContent" Runat="Server">
        <style>
            .req-container {
                padding: 24px;
                max-width: 1400px;
                margin: 0 auto;
            }

            .req-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 24px;
            }

            .req-title {
                font-size: 1.5rem;
                font-weight: 700;
                color: #1e293b;
            }

            .notif-card {
                background: #fff;
                border-radius: 12px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
                padding: 20px;
                margin-bottom: 20px;
                border: 1px solid #e2e8f0;
                display: flex;
                justify-content: space-between;
                align-items: center;
                transition: transform 0.2s;
            }

            .notif-card:hover {
                transform: translateY(-2px);
                box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
            }

            .notif-info {
                display: flex;
                align-items: center;
                gap: 15px;
            }

            .notif-icon {
                width: 48px;
                height: 48px;
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.25rem;
            }

            .bg-missed {
                background: #fef3c7;
                color: #d97706;
            }

            .bg-permission {
                background: #e0f2fe;
                color: #0284c7;
            }

            .bg-leave {
                background: #fee2e2;
                color: #dc2626;
            }

            .bg-onduty {
                background: #eef2ff;
                color: #4f46e5;
            }

            .bg-late {
                background: #fff7ed;
                color: #ea580c;
            }

            .bg-late {
                background: #fff7ed;
                color: #ea580c;
            }

            .bg-ot {
                background: #fdf2f8;
                color: #be185d;
            }

            .bg-tc {
                background: #f0fdfa;
                color: #0d9488;
            }

            .bg-advance {
                background: #ecfdf5;
                color: #059669;
            }

            .bg-half-day {
                background: #fdf2f2;
                color: #ef4444;
            }

            .bg-compoff {
                background: #f3e8ff;
                color: #9333ea;
            }

            .notif-text .title {
                display: block;
                font-size: 1rem;
                font-weight: 700;
                color: #1e293b;
            }

            .notif-text .subtitle {
                display: block;
                font-size: 0.85rem;
                color: #64748b;
            }

            .count-badge {
                background: #f1f5f9;
                padding: 6px 16px;
                border-radius: 999px;
                font-weight: 700;
                color: #475569;
                font-size: 0.9rem;
            }

            .btn-view {
                background: #1e293b;
                color: #fff;
                padding: 8px 20px;
                border-radius: 8px;
                text-decoration: none;
                font-size: 0.85rem;
                font-weight: 600;
                transition: background 0.2s;
            }

            .btn-view:hover {
                background: #0f172a;
                color: #fff;
            }
        </style>

        <div class="req-container">
            <div class="req-header">
                <h1 class="req-title">Requests Notification</h1>
            </div>

            <div class="row g-4">
                <!-- Missed Log -->
                <div class="col-12 col-md-6">
                    <div class="notif-card">
                        <div class="notif-info">
                            <div class="notif-icon bg-missed">
                                <i class="fas fa-edit"></i>
                            </div>
                            <div class="notif-text">
                                <span class="title">Missed Log Requests</span>
                                <span class="subtitle">Pending logs waiting for approval</span>
                            </div>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="count-badge">
                                <asp:Literal ID="litMissedCount" runat="server">0</asp:Literal> Pending
                            </span>
                            <a href="MissedApproval.aspx" class="btn-view">View All</a>
                        </div>
                    </div>
                </div>

                <!-- Permission -->
                <div class="col-12 col-md-6">
                    <div class="notif-card">
                        <div class="notif-info">
                            <div class="notif-icon bg-permission">
                                <i class="fas fa-user-clock"></i>
                            </div>
                            <div class="notif-text">
                                <span class="title">Permission Requests</span>
                                <span class="subtitle">Short-term permission approvals</span>
                            </div>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="count-badge">
                                <asp:Literal ID="litPermCount" runat="server">0</asp:Literal> Pending
                            </span>
                            <a href="PermissionApproval.aspx" class="btn-view">View All</a>
                        </div>
                    </div>
                </div>

                <!-- Time Change Requests -->
                <div class="col-12 col-md-6">
                    <div class="notif-card">
                        <div class="notif-info">
                            <div class="notif-icon bg-tc">
                                <i class="fas fa-clock-rotate-left"></i>
                            </div>
                            <div class="notif-text">
                                <span class="title">Time Change Requests</span>
                                <span class="subtitle">Log time adjustment approvals</span>
                            </div>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="count-badge">
                                <asp:Literal ID="litTCCount" runat="server">0</asp:Literal> Pending
                            </span>
                            <a href="TimeChangeApproval.aspx" class="btn-view">View All</a>
                        </div>
                    </div>
                </div>

                <!-- Advance Requests -->
                <div class="col-12 col-md-6">
                    <div class="notif-card">
                        <div class="notif-info">
                            <div class="notif-icon bg-advance">
                                <i class="fas fa-hand-holding-dollar"></i>
                            </div>
                            <div class="notif-text">
                                <span class="title">Advance Requests</span>
                                <span class="subtitle">Salary advance approvals</span>
                            </div>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="count-badge">
                                <asp:Literal ID="litAdvCount" runat="server">0</asp:Literal> Pending
                            </span>
                            <a href="AdvanceApproval.aspx" class="btn-view">View All</a>
                        </div>
                    </div>
                </div>

                <!-- Leave -->
                <div class="col-12 col-md-6">
                    <div class="notif-card">
                        <div class="notif-info">
                            <div class="notif-icon bg-leave">
                                <i class="fas fa-calendar-times"></i>
                            </div>
                            <div class="notif-text">
                                <span class="title">Leave Requests</span>
                                <span class="subtitle">Employee leave applications</span>
                            </div>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="count-badge">
                                <asp:Literal ID="litLeaveCount" runat="server">0</asp:Literal> Pending
                            </span>
                            <a href="LeaveApproval.aspx" class="btn-view">View All</a>
                        </div>
                    </div>
                </div>

                <!-- On Duty -->
                <div class="col-12 col-md-6">
                    <div class="notif-card">
                        <div class="notif-info">
                            <div class="notif-icon bg-onduty">
                                <i class="fas fa-briefcase"></i>
                            </div>
                            <div class="notif-text">
                                <span class="title">On Duty Requests</span>
                                <span class="subtitle">Official work duties</span>
                            </div>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="count-badge">
                                <asp:Literal ID="litOnDutyCount" runat="server">0</asp:Literal> Pending
                            </span>
                            <a href="OnDutyApproval.aspx" class="btn-view">View All</a>
                        </div>
                    </div>
                </div>

                <!-- Late Arrival -->
                <div class="col-12 col-md-6">
                    <div class="notif-card">
                        <div class="notif-info">
                            <div class="notif-icon bg-late">
                                <i class="fas fa-running"></i>
                            </div>
                            <div class="notif-text">
                                <span class="title">Late Arrival Requests</span>
                                <span class="subtitle">Employee late arrivals</span>
                            </div>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="count-badge">
                                <asp:Literal ID="litLateCount" runat="server">0</asp:Literal> Pending
                            </span>
                            <a href="LateApproval.aspx" class="btn-view">View All</a>
                        </div>
                    </div>
                </div>

                <!-- OT Reg -->
                <div class="col-12 col-md-6">
                    <div class="notif-card">
                        <div class="notif-info">
                            <div class="notif-icon bg-ot">
                                <i class="fas fa-clock"></i>
                            </div>
                            <div class="notif-text">
                                <span class="title">OT Reg Requests</span>
                                <span class="subtitle">Overtime registration approvals</span>
                            </div>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="count-badge">
                                <asp:Literal ID="litOTCount" runat="server">0</asp:Literal> Pending
                            </span>
                            <a href="OTApproval.aspx" class="btn-view">View All</a>
                        </div>
                    </div>
                </div>

                <!-- Half Day -->
                <div class="col-12 col-md-6">
                    <div class="notif-card">
                        <div class="notif-info">
                            <div class="notif-icon bg-half-day">
                                <i class="fas fa-adjust"></i>
                            </div>
                            <div class="notif-text">
                                <span class="title">Half Day Requests</span>
                                <span class="subtitle">Employee half day requests</span>
                            </div>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="count-badge">
                                <asp:Literal ID="litHalfDayCount" runat="server">0</asp:Literal> Pending
                            </span>
                            <a href="HalfDayApproval.aspx" class="btn-view">View All</a>
                        </div>
                    </div>
                </div>

                <!-- Comp Off -->
                <div class="col-12 col-md-6">
                    <div class="notif-card">
                        <div class="notif-info">
                            <div class="notif-icon bg-compoff">
                                <i class="fas fa-calendar-check"></i>
                            </div>
                            <div class="notif-text">
                                <span class="title">Comp Off Requests</span>
                                <span class="subtitle">Compensatory off approvals</span>
                            </div>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="count-badge">
                                <asp:Literal ID="litCompOffCount" runat="server">0</asp:Literal> Pending
                            </span>
                            <a href="CompOffApproval.aspx" class="btn-view">View All</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>