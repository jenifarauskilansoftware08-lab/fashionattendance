<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="TimeSheet.aspx.vb" Inherits="AttendanceHRSoftware.TimeSheet" MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>">
    <style>
        /* Shared Styles from empTimeSheet */
        .report-wrapper { padding: 24px; background: #f8fafc; min-height: calc(100vh - 100px); }
        .report-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
        .header-title h1 { font-size: 1.75rem; font-weight: 800; color: #1e293b; margin: 0; }
        .header-title p { color: #64748b; margin: 4px 0 0 0; font-size: 0.95rem; }
        .filters-container { background: white; padding: 20px; border-radius: 16px; box-shadow: 0 4px 15px rgba(0, 0, 0, 0.05); display: flex; gap: 20px; align-items: flex-end; margin-bottom: 24px; border: 1px solid #e2e8f0; flex-wrap: wrap; }
        .filter-item { display: flex; flex-direction: column; gap: 6px; }
        .filter-item label { font-size: 0.75rem; font-weight: 700; color: #475569; text-transform: uppercase; }
        .input-stylized { border: 1px solid #e2e8f0; border-radius: 10px; padding: 10px 14px; font-size: 0.9rem; background: #f8fafc; min-width: 180px; }
        .btn-action { display: flex; align-items: center; gap: 10px; padding: 11px 24px; border-radius: 10px; font-weight: 700; font-size: 0.9rem; cursor: pointer; text-decoration: none !important; border: none; }
        .btn-primary { background: #00a67d; color: white !important; }
        .btn-secondary { background: #d97706; color: white !important; }
        .table-card { background: white; border-radius: 16px; overflow: hidden; border: 1px solid #e2e8f0; box-shadow: 0 4px 15px rgba(0, 0, 0, 0.05); }
        .data-table { width: 100%; border-collapse: collapse; }
        .data-table th { background: #f1f5f9; padding: 16px; text-align: center; font-size: 0.75rem; color: #64748b; border-bottom: 2px solid #e2e8f0; }
        .data-table td { padding: 16px; text-align: center; border-bottom: 1px solid #f1f5f9; font-size: 0.9rem; }
        .status-badge { padding: 6px 12px; border-radius: 30px; font-size: 0.75rem; font-weight: 700; text-transform: uppercase; }
        .status-present { background: #dcfce7; color: #166534; }
        .status-absent { background: #fee2e2; color: #991b1b; }
        .status-not-marked { background: #f1f5f9; color: #64748b; }

        /* Dark Slate Table Header Theme */
        #LedgerTable thead {
            background: #2D3748 !important;
        }

        #LedgerTable th {
            position: relative;
            color: #ffffff !important;
            font-weight: 600 !important;
            background: #2D3748 !important;
            border-bottom: none !important;
        }

        #LedgerTable th span {
            color: #ffffff !important;
        }

        #LedgerTable .filter-trigger {
            color: #cbd5e1 !important;
        }

        #LedgerTable .filter-trigger:hover {
            color: #ffffff !important;
            background: rgba(255, 255, 255, 0.15) !important;
        }

        /* Resizer Styles */
        .resizer {
            position: absolute;
            top: 25%;
            right: 0;
            width: 6px;
            cursor: col-resize;
            user-select: none;
            height: 50%;
            z-index: 10;
            border-right: 2px solid #cbd5e1;
            transition: border-color 0.2s, height 0.2s, top 0.2s;
        }

        .resizer:hover, .resizing {
            border-right: 3px solid #00a67d; /* Green theme matching TimeSheet */
            height: 100%;
            top: 0;
        }

        .noselect {
            user-select: none;
        }

        /* Action Button */
        .action-btn {
            background: none;
            border: none;
            font-size: 1.1rem;
            cursor: pointer;
            color: #475569;
            transition: color 0.2s, transform 0.2s;
            padding: 4px 8px;
            border-radius: 6px;
            text-decoration: none !important;
            display: inline-block;
        }

        .action-btn:hover {
            color: #00a67d;
            background: #f1f5f9;
            transform: scale(1.15);
        }

        /* Modal Details View Overlay styles */
        .modal-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(15, 23, 42, 0.6);
            backdrop-filter: blur(4px);
            display: flex;
            align-items: center;
            justify-content: center;
            z-index: 9999;
            animation: fadeIn 0.2s ease-out;
        }

        .modal-box {
            background: white;
            border-radius: 20px;
            width: 550px;
            max-width: 90%;
            box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
            overflow: hidden;
            animation: slideUp 0.3s cubic-bezier(0.16, 1, 0.3, 1);
        }

        .modal-header {
            padding: 24px 24px 16px 24px;
            border-bottom: 1px solid #f1f5f9;
        }

        .modal-header h2 {
            margin: 0;
            font-size: 1.25rem;
            font-weight: 800;
            color: #1e293b;
        }

        .modal-header p {
            margin: 4px 0 0 0;
            font-size: 0.85rem;
            color: #64748b;
        }

        .modal-body {
            padding: 24px;
            max-height: 70vh;
            overflow-y: auto;
        }

        .modal-footer {
            padding: 16px 24px;
            background: #f8fafc;
            border-top: 1px solid #f1f5f9;
            display: flex;
            justify-content: flex-end;
            gap: 12px;
        }

        .modal-btn {
            padding: 10px 20px;
            border-radius: 10px;
            font-size: 0.875rem;
            font-weight: 600;
            border: none;
            cursor: pointer;
            transition: all 0.2s;
        }

        .modal-btn:hover {
            transform: translateY(-1px);
        }

        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        @keyframes slideUp {
            from { transform: translateY(20px); opacity: 0; }
            to { transform: translateY(0); opacity: 1; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="report-wrapper">
        <div class="report-header">
            <div class="header-title">
                                <a href="Attendance.aspx" style="color:#64748b; text-decoration:none; margin-right:12px; font-size:1.25rem; display:inline-flex; align-items:center; justify-content:center; width:36px; height:36px; border-radius:10px; transition:all .2s;" onmouseover="this.style.color='#0f172a';this.style.background='#f1f5f9';" onmouseout="this.style.color='#64748b';this.style.background='transparent';" title="Back to Attendance">
                    <i class="fas fa-arrow-left"></i>
                </a><h1>Time Sheet Report</h1>
                <p>Generate and view detailed attendance records for the entire team.</p>
            </div>
            <div>
                <asp:LinkButton ID="btnPrint" runat="server" CssClass="btn-action btn-secondary" OnClick="btnPrint_Click">
                    <i class="fas fa-print"></i> Print Report
                </asp:LinkButton>
            </div>
        </div>

        <div class="filters-container">
            <div class="filter-item">
                <label>Employee</label>
                <asp:DropDownList ID="ddlEmployeeFilter" runat="server" CssClass="input-stylized">
                </asp:DropDownList>
            </div>

            <div class="filter-item">
                <label>Start Date</label>
                <asp:TextBox ID="txtStartDate" runat="server" TextMode="Date" CssClass="input-stylized"></asp:TextBox>
            </div>

            <div class="filter-item">
                <label>End Date</label>
                <asp:TextBox ID="txtEndDate" runat="server" TextMode="Date" CssClass="input-stylized"></asp:TextBox>
            </div>

            <div class="filter-item">
                <asp:LinkButton ID="btnSearch" runat="server" CssClass="btn-action btn-primary" OnClick="btnSearch_Click">
                    <i class="fas fa-search"></i> Search
                </asp:LinkButton>
            </div>
        </div>

        <div class="table-card">
            <div class="table-responsive">
                <table class="data-table" id="LedgerTable">
                    <thead>
                        <tr>
                            <th style="text-align:left; padding-left:24px; cursor: default;">
                                <div class="col-filter-container">
                                    <span>Employee</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterEmp')"></i>
                                    <div id="filterEmp" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Employee..." onkeyup="filterLedgerTable(this, 0)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Date</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDate')"></i>
                                    <div id="filterDate" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Date..." onkeyup="filterLedgerTable(this, 1)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Status</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStatus')"></i>
                                    <div id="filterStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Status..." onkeyup="filterLedgerTable(this, 2)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>In Time</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterIn')"></i>
                                    <div id="filterIn" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search In Time..." onkeyup="filterLedgerTable(this, 3)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Out Time</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOut')"></i>
                                    <div id="filterOut" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Out Time..." onkeyup="filterLedgerTable(this, 4)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Work Duration</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterWorkDur')"></i>
                                    <div id="filterWorkDur" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Duration..." onkeyup="filterLedgerTable(this, 5)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Lunch Out</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterLunchOut')"></i>
                                    <div id="filterLunchOut" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Lunch Out..." onkeyup="filterLedgerTable(this, 6)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Lunch In</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterLunchIn')"></i>
                                    <div id="filterLunchIn" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Lunch In..." onkeyup="filterLedgerTable(this, 7)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Lunch Duration</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterLunchDur')"></i>
                                    <div id="filterLunchDur" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Lunch Dur..." onkeyup="filterLedgerTable(this, 8)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>OT Hours</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterOT')"></i>
                                    <div id="filterOT" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search OT Hours..." onkeyup="filterLedgerTable(this, 9)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default;">
                                <div class="col-filter-container">
                                    <span>Permission</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPerm')"></i>
                                    <div id="filterPerm" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Permission..." onkeyup="filterLedgerTable(this, 10)" />
                                    </div>
                                </div>
                            </th>
                            <th style="cursor: default; position: relative;" class="center-col">
                                <div class="col-filter-container" style="justify-content: flex-end; gap: 8px;">
                                    <span>ACTION</span>
                                    <i class="fas fa-cog filter-trigger" title="Customize Columns" onclick="toggleCustomizeMenu(event)"></i>
                                    <div id="customizeMenu" class="filter-dropdown customize-dropdown" onclick="event.stopPropagation()">
                                        <div class="customize-header">
                                            <span style="font-size: 0.8rem; font-weight: 700; color: #1e293b;">Customize Columns</span>
                                        </div>
                                        <div class="customize-body" style="text-align: left;">
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(0, this.checked)" />
                                                <span>Employee</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(1, this.checked)" />
                                                <span>Date</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(2, this.checked)" />
                                                <span>Status</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(3, this.checked)" />
                                                <span>In Time</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(4, this.checked)" />
                                                <span>Out Time</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(5, this.checked)" />
                                                <span>Work Duration</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(6, this.checked)" />
                                                <span>Lunch Out</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(7, this.checked)" />
                                                <span>Lunch In</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(8, this.checked)" />
                                                <span>Lunch Duration</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(9, this.checked)" />
                                                <span>OT Hours</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(10, this.checked)" />
                                                <span>Permission</span>
                                            </label>
                                            <label class="customize-option">
                                                <input type="checkbox" checked onchange="toggleColVisibility(11, this.checked)" />
                                                <span>ACTION</span>
                                            </label>
                                        </div>
                                    </div>
                                </div>
                            </th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptTimeSheet" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td style="text-align:left; padding-left:24px; font-weight:700;">
                                        <%# Eval("EmployeeName") %>
                                    </td>
                                    <td><%# Eval("AttendanceDate", "{0:dd-MM-yyyy}") %></td>
                                    <td>
                                        <div class="status-cell">
                                            <span class='status-badge status-<%# Eval("Status").ToString().Replace(" ", "").ToLower() %>'>
                                                <%# Eval("Status") %>
                                            </span>
                                            <%# If(Not String.IsNullOrEmpty(Eval("ApprovedBy").ToString()), 
                                                "<div style='font-size:0.7rem; color:#64748b; margin-top:4px;'>Approved by: <b>" & Eval("ApprovedBy") & "</b></div>" & 
                                                "<div style='font-size:0.65rem; color:#94a3b8;'>" & Eval("ApprovedAt") & "</div>", "") %>
                                        </div>
                                    </td>
                                    <td class="time-text"><%# Eval("InTime") %></td>
                                    <td class="time-text"><%# Eval("OutTime") %></td>
                                    <td class="duration-text"><%# GetWorkDuration(Eval("InTime"), Eval("OutTime")) %></td>
                                    <td class="time-text"><%# Eval("LunchOutTime") %></td>
                                    <td class="time-text"><%# Eval("LunchInTime") %></td>
                                    <td class="duration-text"><%# GetWorkDuration(Eval("LunchOutTime"), Eval("LunchInTime")) %></td>
                                    <td class="duration-text"><%# Eval("OTHours") %></td>
                                    <td><%# Eval("PermissionHours") %></td>
                                    <td class="text-end pe-4 center-col">
                                        <asp:LinkButton ID="BtnViewRow" runat="server" CssClass="action-btn"
                                            Text="&#128065;"
                                            CommandArgument='<%# Eval("EmployeeId") & ";" & Eval("AttendanceDate") %>'
                                            OnClick="BtnViewRow_Click" />
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <asp:Panel ID="viewModalOverlay" runat="server" CssClass="modal-overlay" style="display: none;">
        <div class="modal-box" style="border-top: 5px solid #00a67d;">
            <div class="modal-header">
                <div class="d-flex align-items-center gap-2">
                    <div style="width: 32px; height: 32px; background: #e6f6f2; border-radius: 8px; display: flex; align-items: center; justify-content: center; color: #00a67d;">
                        <i class="fas fa-eye"></i>
                    </div>
                    <h2 style="margin: 0; font-size: 1.25rem;">Attendance Details</h2>
                </div>
                <p>Detailed view of employee timesheet record.</p>
            </div>
            <div class="modal-body" style="padding: 10px 0;">
                <div class="d-flex align-items-center gap-3 mb-4 p-3 rounded-3" style="background: #f8fafc; border: 1px solid #f1f5f9;">
                    <div class="modal-avatar" style="width: 48px; height: 48px; border-radius: 50%; background: #00a67d; color: white; display: flex; align-items: center; justify-content: center; font-size: 1.2rem; font-weight: bold;">
                        <asp:Literal ID="litModalAvatar" runat="server"></asp:Literal>
                    </div>
                    <div>
                        <h4 style="margin: 0; font-weight: 700; color: #1e293b; font-size: 1rem;"><asp:Label ID="lblModalEmpName" runat="server"></asp:Label></h4>
                        <span style="font-size: 0.8rem; color: #64748b;">ID: <asp:Label ID="lblModalEmpId" runat="server"></asp:Label></span>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px;">
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Date</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalDate" runat="server"></asp:Label></span>
                    </div>
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Status</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalStatus" runat="server"></asp:Label></span>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px;">
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Shift</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 600;"><asp:Label ID="lblModalShift" runat="server"></asp:Label></span>
                    </div>
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Permission Hours</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 600;"><asp:Label ID="lblModalPermission" runat="server"></asp:Label></span>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 16px; margin-bottom: 16px; padding: 12px; background: #f8fafc; border-radius: 12px; border: 1px solid #f1f5f9;">
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">In Time</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalInTime" runat="server"></asp:Label></span>
                    </div>
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Out Time</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalOutTime" runat="server"></asp:Label></span>
                    </div>
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Work Duration</span>
                        <span style="font-size: 0.9rem; color: #10b981; font-weight: 700;"><asp:Label ID="lblModalWorkDuration" runat="server"></asp:Label></span>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 16px; margin-bottom: 16px; padding: 12px; background: #f8fafc; border-radius: 12px; border: 1px solid #f1f5f9;">
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Lunch Out</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalLunchOut" runat="server"></asp:Label></span>
                    </div>
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Lunch In</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalLunchIn" runat="server"></asp:Label></span>
                    </div>
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Lunch Duration</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalLunchDuration" runat="server"></asp:Label></span>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px;">
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">OT Hours</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalOTHours" runat="server"></asp:Label></span>
                    </div>
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Approved By</span>
                        <span style="font-size: 0.9rem; color: #1e293b; font-weight: 700;"><asp:Label ID="lblModalApprovedBy" runat="server"></asp:Label></span>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px;">
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">In Geolocation</span>
                        <span style="font-size: 0.85rem; color: #1e293b; font-weight: 500; display: block; line-height: 1.4;"><asp:Label ID="lblModalInLocation" runat="server"></asp:Label></span>
                    </div>
                    <div>
                        <span style="display: block; font-size: 0.75rem; color: #64748b; font-weight: 600; text-transform: uppercase; margin-bottom: 4px;">Out Geolocation</span>
                        <span style="font-size: 0.85rem; color: #1e293b; font-weight: 500; display: block; line-height: 1.4;"><asp:Label ID="lblModalOutLocation" runat="server"></asp:Label></span>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="modal-btn btn-save" style="background: #00a67d; color: white;" onclick="closeViewModal()">Close View</button>
            </div>
        </div>
    </asp:Panel>

    <script type="text/javascript">
        // Global table search event listener
        const tableSearchInput = document.getElementById('tableSearch');
        if (tableSearchInput) {
            tableSearchInput.addEventListener('keyup', function () {
                const filter = this.value.toUpperCase();
                const rows = document.querySelectorAll('#LedgerTable tbody tr');
                rows.forEach(row => {
                    const txtValue = row.textContent || row.innerText;
                    row.style.display = txtValue.toUpperCase().indexOf(filter) > -1 ? '' : 'none';
                });
            });
        }

        // Column-level hamburger filtering functions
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

        function filterLedgerTable(input, colIndex) {
            const filter = input.value.toUpperCase();
            const rows = document.querySelectorAll('#LedgerTable tbody tr');

            rows.forEach(row => {
                const td = row.getElementsByTagName('td')[colIndex];
                if (td) {
                    const txtValue = td.textContent || td.innerText;
                    row.style.display = txtValue.toUpperCase().indexOf(filter) > -1 ? '' : 'none';
                }
            });
        }

        // Column Customization Functions
        function toggleCustomizeMenu(e) {
            e.stopPropagation();
            const menu = document.getElementById('customizeMenu');
            const allDropdowns = document.querySelectorAll('.filter-dropdown');
            allDropdowns.forEach(d => {
                if (d !== menu) d.classList.remove('show');
            });
            menu.classList.toggle('show');
        }

        function toggleColVisibility(colIndex, show) {
            const table = document.getElementById('LedgerTable');
            if (!table) return;

            // Toggle header column
            const th = table.querySelector(`thead tr th:nth-child(${colIndex + 1})`);
            if (th) th.style.display = show ? '' : 'none';

            // Toggle body cells
            const rows = table.querySelectorAll('tbody tr');
            rows.forEach(row => {
                const td = row.querySelector(`td:nth-child(${colIndex + 1})`);
                if (td) td.style.display = show ? '' : 'none';
            });
        }

        // Close filter dropdowns when clicking outside
        document.addEventListener('click', function () {
            const allDropdowns = document.querySelectorAll('.filter-dropdown');
            allDropdowns.forEach(d => d.classList.remove('show'));
        });

        function closeViewModal() {
            const overlay = document.getElementById('<%= viewModalOverlay.ClientID %>');
            if (overlay) {
                overlay.style.display = 'none';
            }
        }

        window.onclick = function (event) {
            const viewOverlay = document.getElementById('<%= viewModalOverlay.ClientID %>');
            if (event.target == viewOverlay) closeViewModal();
        }

        document.addEventListener('DOMContentLoaded', function () {
            makeTableResizable('LedgerTable');
        });

        // Resizable columns logic
        function makeTableResizable(tableId) {
            const table = document.getElementById(tableId);
            if (!table) return;

            // 1. Get the current widths while layout is still auto (natural layout)
            const cols = table.querySelectorAll('thead th');
            const naturalWidths = Array.from(cols).map(col => {
                return col.offsetWidth > 0 ? col.offsetWidth : 120;
            });

            // 2. Set table-layout to fixed
            table.style.tableLayout = 'fixed';
            table.style.minWidth = '100%';

            // 3. Apply saved widths if any
            applyColumnWidths(tableId);

            // 4. Set the column widths to their natural widths if no saved width exists
            let totalWidth = 0;
            cols.forEach((col, idx) => {
                const isEmployee = (idx === 0);
                const minW = isEmployee ? 200 : 80;
                if (!col.style.width) {
                    let w = naturalWidths[idx];
                    if (w < minW) w = minW;
                    col.style.width = w + 'px';
                } else {
                    let w = parseInt(col.style.width, 10);
                    if (w < minW) {
                        w = minW;
                        col.style.width = w + 'px';
                    }
                }
                totalWidth += parseInt(col.style.width, 10);

                // Do not add resizer to the last column
                if (idx === cols.length - 1) return;

                // Remove existing resizer if any
                const existing = col.querySelector('.resizer');
                if (existing) existing.remove();

                const resizer = document.createElement('div');
                resizer.classList.add('resizer');
                col.appendChild(resizer);

                createResizableColumn(table, col, resizer);
            });

            // Lock the initial total width of the table
            table.style.width = totalWidth + 'px';
        }

        function createResizableColumn(table, col, resizer) {
            let x = 0;
            let w = 0;

            const mouseDownHandler = function (e) {
                x = e.clientX;
                const styles = window.getComputedStyle(col);
                w = parseInt(styles.width, 10);

                document.addEventListener('mousemove', mouseMoveHandler);
                document.addEventListener('mouseup', mouseUpHandler);

                resizer.classList.add('resizing');
                col.classList.add('noselect');
            };

            const mouseMoveHandler = function (e) {
                const dx = e.clientX - x;
                const newW = Math.max(80, w + dx);
                col.style.width = `${newW}px`;

                // Update total table width dynamically to prevent squishing
                let totalWidth = 0;
                const cols = table.querySelectorAll('thead th');
                cols.forEach(c => {
                    totalWidth += parseInt(c.style.width, 10) || c.offsetWidth;
                });
                table.style.width = totalWidth + 'px';
            };

            const mouseUpHandler = function () {
                document.removeEventListener('mousemove', mouseMoveHandler);
                document.removeEventListener('mouseup', mouseUpHandler);
                resizer.classList.remove('resizing');
                col.classList.remove('noselect');
                saveColumnWidths(table.id);
            };

            resizer.addEventListener('mousedown', mouseDownHandler);
        }

        function saveColumnWidths(tableId) {
            const table = document.getElementById(tableId);
            if (!table) return;
            const cols = table.querySelectorAll('thead th');
            const widths = [];
            cols.forEach((col, idx) => {
                const isEmployee = (idx === 0);
                const minW = isEmployee ? 200 : 80;
                let w = parseInt(col.style.width, 10) || col.offsetWidth;
                if (w < minW) w = minW;
                widths.push(w + 'px');
            });
            localStorage.setItem(`widths_${tableId}`, JSON.stringify(widths));
        }

        function applyColumnWidths(tableId) {
            const table = document.getElementById(tableId);
            if (!table) return;
            const saved = localStorage.getItem(`widths_${tableId}`);
            if (!saved) return;
            try {
                const widths = JSON.parse(saved);
                const cols = table.querySelectorAll('thead th');
                let total = 0;
                cols.forEach((col, idx) => {
                    if (widths[idx]) {
                        const isEmployee = (idx === 0);
                        const minW = isEmployee ? 200 : 80;
                        let w = parseInt(widths[idx], 10);
                        if (w < minW) w = minW;
                        col.style.width = w + 'px';
                        total += w;
                    }
                });
                if (total > 0) {
                    table.style.width = total + 'px';
                }
            } catch (e) {
                console.error('Error parsing saved column widths:', e);
            }
        }

        if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
            var prm = Sys.WebForms.PageRequestManager.getInstance();
            prm.add_endRequest(function () {
                makeTableResizable('LedgerTable');
            });
        }
    </script>
</asp:Content>

