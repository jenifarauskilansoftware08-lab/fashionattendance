<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Dashboard.aspx.vb" Inherits="AttendanceHRSoftware.Dashboard"
    MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/Dashboard.css?v=2">
        <link rel="stylesheet" href="Content/Attendance.css">
        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4">
            <div
                class="content-header d-flex flex-column flex-md-row justify-content-between align-items-md-end mb-4 gap-3">
                <div class="dashboard-title">
                    <h1 class="h3 mb-1 text-dark fw-bold">
                        <asp:Label ID="DashboardTitleLabel" runat="server" Text="Dashboard"></asp:Label>
                    </h1>
                    <p class="text-muted mb-0">
                        <asp:Label ID="DashboardWelcomeLabel" runat="server"
                            Text="Welcome back, here's what's happening today."></asp:Label>
                    </p>
                </div>
                <div class="header-actions d-flex align-items-center gap-3">
                    <button class="btn btn-primary d-flex align-items-center gap-2" onclick="showDailyReportModal(); return false;" style="background: linear-gradient(135deg, #10b981, #059669); border: none; font-weight: 600; padding: 10px 20px; border-radius: 12px; box-shadow: 0 4px 6px rgba(16, 185, 129, 0.2);">
                        <i class="fas fa-file-alt"></i> Show Report
                    </button>
                    <div class="date-display shadow-sm">
                        <asp:Label ID="CurrentDateLabel" runat="server" ClientIDMode="Static">Monday, February 23, 2026
                        </asp:Label>
                    </div>
                </div>
            </div>

            <!-- Active branch filter badge -->
            <asp:Panel ID="pnlBranchBadge" runat="server" Visible="false" CssClass="mb-3">
                <span
                    style="display:inline-flex;align-items:center;gap:8px;background:#e0f7f0;color:#00a67d;font-weight:600;font-size:0.85rem;padding:6px 14px;border-radius:999px;">
                    <i class="fas fa-location-dot"></i>
                    <asp:Label ID="lblBranchFilterActive" runat="server"></asp:Label>
                    &nbsp;<a href="#" onclick="selectBranch('All Branches'); return false;" style="color:#00a67d;font-weight:700;text-decoration:none;"
                        title="Clear filter">&#x2715; Clear</a>
                </span>
            </asp:Panel>

            <!-- Stats Grid -->
            <div class="row g-3 mb-4">
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #eef2ff; color: #4f46e5;"><i
                                class="fas fa-users"></i></div>
                        <div class="stat-info">
                            <div class="label">Total Staff</div>
                            <asp:Label ID="TotalStaffValue" runat="server" CssClass="value text-dark fw-bold"
                                ClientIDMode="Static">124</asp:Label>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #ecfdf5; color: #10b981;"><i
                                class="fas fa-user-check"></i></div>
                        <div class="stat-info">
                            <div class="label">Present Today</div>
                            <asp:Label ID="PresentTodayValue" runat="server" CssClass="value text-dark fw-bold"
                                ClientIDMode="Static">108</asp:Label>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #fff7ed; color: #f59e0b;"><i
                                class="fas fa-user-clock"></i></div>
                        <div class="stat-info">
                            <div class="label">On Leave</div>
                            <asp:Label ID="OnLeaveValue" runat="server" CssClass="value text-dark fw-bold"
                                ClientIDMode="Static">8</asp:Label>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #f0fdfa; color: #14b8a6;"><i
                                class="fas fa-briefcase"></i></div>
                        <div class="stat-info">
                            <div class="label">Staff On Duty</div>
                            <asp:Label ID="StaffOnDutyValue" runat="server" CssClass="value text-dark fw-bold"
                                ClientIDMode="Static">12</asp:Label>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #fef2f2; color: #ef4444;"><i
                                class="fas fa-user-times"></i></div>
                        <div class="stat-info">
                            <div class="label">Absent Today</div>
                            <asp:Label ID="AbsentTodayValue" runat="server" CssClass="value text-dark fw-bold"
                                ClientIDMode="Static">0</asp:Label>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #fff1f2; color: #be123c;"><i
                                class="fas fa-exclamation-circle"></i></div>
                        <div class="stat-info">
                            <div class="label">Late Arrivals</div>
                            <asp:Label ID="LateArrivalsValue" runat="server" CssClass="value text-dark fw-bold"
                                ClientIDMode="Static">5</asp:Label>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #f5f3ff; color: #7c3aed;"><i
                                class="fas fa-user-clock"></i></div>
                        <div class="stat-info">
                            <div class="label">Permission Requests</div>
                            <asp:Label ID="PermissionTodayValue" runat="server" CssClass="value text-dark fw-bold"
                                ClientIDMode="Static">0</asp:Label>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Dashboard Layout -->
            <div class="row g-4">
                <div class="col-12 col-xl-8">
                    <div class="card border-0 shadow-sm h-100">
                        <div
                            class="card-header bg-transparent border-0 pt-4 px-4 d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-3">
                            <div class="card-title h5 mb-0 fw-bold text-dark">Daily Attendance Analytics</div>
                            <div class="calendar-nav shadow-sm bg-white border">
                                <asp:LinkButton ID="PrevMonthButton" runat="server" CssClass="nav-btn"
                                    OnClientClick="changeMonth(-1); return false;">
                                    <i class="fas fa-chevron-left"></i>
                                </asp:LinkButton>
                                <asp:Label ID="CurrentMonthDisplayLabel" runat="server" CssClass="month-display"
                                    ClientIDMode="Static">February 2026</asp:Label>
                                <asp:LinkButton ID="NextMonthButton" runat="server" CssClass="nav-btn"
                                    OnClientClick="changeMonth(1); return false;">
                                    <i class="fas fa-chevron-right"></i>
                                </asp:LinkButton>
                            </div>
                        </div>
                        <div class="card-body p-4">
                            <div style="height: 350px; width: 100%;">
                                <canvas id="attendanceChart"></canvas>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-xl-4">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-transparent border-0 pt-4 px-4">
                            <div class="card-title h5 mb-0 fw-bold text-dark">
                                <i class="fas fa-bell me-2 text-primary-teal"></i>Notifications
                            </div>
                        </div>
                        <div class="card-body p-4">
                            <div class="notification-list">
                                <asp:Repeater ID="rptNotifications" runat="server">
                                    <ItemTemplate>
                                        <div class="notif-item d-flex align-items-center">
                                            <div class='<%# "avatar-box " & Eval("AvatarCssClass") %> shadow-sm me-3'
                                                style='width: 48px; height: 48px; border-radius: 50%; overflow: hidden; display: flex; align-items: center; justify-content: center; font-size: 0.95rem; font-weight: 700; color: white; flex-shrink: 0;'>
                                                <asp:Image ID="imgNotifAvatar" runat="server" 
                                                    ImageUrl='<%# Eval("PhotoUrl") %>' 
                                                    Visible='<%# Not String.IsNullOrEmpty(Convert.ToString(Eval("PhotoUrl"))) %>'
                                                    Style="width: 100%; height: 100%; object-fit: cover;" />
                                                <asp:Label ID="lblNotifInitials" runat="server" 
                                                    Text='<%# Eval("Initials") %>'
                                                    Visible='<%# String.IsNullOrEmpty(Convert.ToString(Eval("PhotoUrl"))) %>' />
                                            </div>
                                            <div class="notif-content flex-grow-1">
                                                <div class="notif-name fw-bold text-dark small mb-0">
                                                    <%# Eval("Name") %>
                                                </div>
                                                <div class="notif-desc text-muted smaller d-block mt-1"
                                                    style="font-size: 0.8rem;">
                                                    <%# Eval("Message") %>
                                                </div>
                                            </div>
                                            <div class="notif-time text-muted smaller ms-2"
                                                style="font-size: 0.75rem; white-space: nowrap;">
                                                <%# Eval("Time") %>
                                            </div>
                                        </div>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </div>
                        </div>
                    </div>
                </div>
        </div>
        


        <div id="staffModal" class="dashboard-modal shadow-lg border" style="display:none;">
            <div class="modal-header-glass d-flex justify-content-between align-items-center">
                <div>
                    <h5 id="modalTitle" class="mb-0 fw-bold text-dark">Staff Details</h5>
                    <span id="modalSubtitle" class="text-muted smaller fw-bold">Daily Report</span>
                </div>
                <button type="button" class="btn-close-neon" onclick="closeStaffModal()">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div class="modal-search-box px-3 py-2 border-bottom">
                <div class="position-relative">
                    <i class="fas fa-search position-absolute start-0 top-50 translate-middle-y ms-3 text-muted"></i>
                    <input type="text" id="staffListSearch" class="form-control ps-5 rounded-pill border-light bg-light" placeholder="Search staff...">
                </div>
            </div>
            <div id="staffModalBody" class="modal-body-scroll p-0" style="max-height: 650px; overflow-y: auto;">
                <div id="staffListContainer" class="p-3">
                    <!-- Dynamic list here -->
                </div>
                <div id="modalLoading" class="text-center py-5" style="display:none;">
                    <div class="spinner-border text-primary-teal" role="status"></div>
                </div>
            </div>
        </div>
        <div id="modalOverlay" class="modal-backdrop-blur" style="display:none;" onclick="closeStaffModal()"></div>

        <div id="reportModal" class="dashboard-modal shadow-lg border-0" style="display:none; z-index: 10002; width: 95%; max-width: 800px; border-radius: 24px; overflow: hidden;">
            <div class="modal-header-glass d-flex justify-content-between align-items-center" style="background: linear-gradient(135deg, #f8fafc, #f1f5f9); padding: 24px 32px; border-bottom: 1px solid #e2e8f0;">
                <div class="d-flex align-items-center gap-3">
                    <div class="shadow-sm" style="width: 48px; height: 48px; border-radius: 12px; background: #ecfdf5; color: #10b981; display: flex; align-items: center; justify-content: center; font-size: 1.5rem;">
                        <i class="fab fa-whatsapp"></i>
                    </div>
                    <div>
                        <h4 class="mb-1 fw-bold text-dark" style="letter-spacing: -0.5px;">Today Report</h4>
                    </div>
                </div>
                <button type="button" class="btn-close-neon" onclick="closeDailyReportModal()" style="width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center;">
                    <i class="fas fa-times fs-5"></i>
                </button>
            </div>
            <div class="modal-body p-4 p-md-5" style="background: #f8fafc; max-height: 60vh; overflow-y: auto;">
                <div class="report-paper shadow-sm" style="background: #ffffff; border-radius: 16px; padding: 32px; border: 1px solid #e2e8f0; position: relative;">
                    <!-- Decorative header line -->
                    <div style="position: absolute; top: 0; left: 0; width: 100%; height: 6px; background: linear-gradient(90deg, #10b981, #3b82f6); border-top-left-radius: 16px; border-top-right-radius: 16px;"></div>
                    <div id="divDailyReport" style="white-space: pre-wrap; font-family: 'Segoe UI', system-ui, sans-serif; font-size: 1rem; color: #1e293b; line-height: 1.7; word-break: break-word;"></div>
                </div>
            </div>
            <div class="modal-footer px-4 py-4 d-flex justify-content-end gap-3" style="background: #ffffff; border-top: 1px solid #e2e8f0;">
                <button type="button" class="btn btn-light fw-bold text-muted px-4 py-2" onclick="closeDailyReportModal()" style="border-radius: 12px; border: 1px solid #cbd5e1; transition: all 0.2s;">Cancel</button>
                <button type="button" class="btn btn-success fw-bold d-flex align-items-center gap-2 px-5 py-2 shadow-sm" onclick="copyDailyReport()" id="btnCopyReport" style="border-radius: 12px; font-size: 1.05rem; background: linear-gradient(135deg, #10b981, #059669); border: none; transition: all 0.2s;">
                    <i class="fas fa-copy"></i> Copy Report
                </button>
            </div>
        </div>
        <div id="reportOverlay" class="modal-backdrop-blur" style="display:none; z-index: 10001;" onclick="closeDailyReportModal()"></div>

        <asp:HiddenField ID="hdnChartData" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="hfDailyReport" runat="server" ClientIDMode="Static" />

        <style>
            .stat-card { cursor: pointer; transition: 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275); }
            .stat-card:hover { transform: translateY(-8px) scale(1.02) !important; box-shadow: 0 12px 24px rgba(0,0,0,0.1) !important; border-color: #0ea5e9 !important; }
            .stat-card:active { transform: translateY(-2px) scale(1.0); }

            /* DASHBOARD MODAL STYLES */
            .dashboard-modal { position: fixed; top: 50%; left: 50%; transform: translate(-50%, -50%); width: 90%; max-width: 700px; background: rgba(255,255,255,0.98); border-radius: 20px; z-index: 10001; box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25); }
            .modal-backdrop-blur { position: fixed; inset: 0; background: rgba(0,0,0,0.3); backdrop-filter: blur(8px); z-index: 10000; }
            .modal-header-glass { padding: 20px 24px; border-bottom: 1px solid #f1f5f9; background: white; border-top-left-radius: 20px; border-top-right-radius: 20px; }
            .modal-body-scroll::-webkit-scrollbar { width: 5px; }
            .modal-body-scroll::-webkit-scrollbar-thumb { background: #e2e8f0; border-radius: 10px; }
            .btn-close-neon { background: #f1f5f9; border: none; width: 32px; height: 32px; border-radius: 10px; color: #64748b; transition: 0.2s; }
            .btn-close-neon:hover { background: #fee2e2; color: #ef4444; }

            .staff-detail-item { display: flex; align-items: center; gap: 20px; padding: 16px 24px; border-radius: 12px; transition: 0.2s; border-bottom: 1px solid #f8fafc; }
            .staff-detail-item:hover { background: #f8fafc; transform: translateX(5px); }
            .staff-detail-item .staff-img { width: 56px; height: 56px; border-radius: 50%; border: 3px solid white; box-shadow: 0 4px 6px rgba(0,0,0,0.05); flex-shrink: 0; object-fit: cover; }
            .staff-detail-item .staff-initials { width: 56px; height: 56px; border-radius: 50%; background: #0ea5e9; color: white; display: flex; align-items: center; justify-content: center; font-weight: 700; font-size: 1.2rem; flex-shrink: 0; }
            .staff-detail-item .staff-name { font-weight: 700; color: #1e293b; font-size: 1.1rem; margin-bottom: 4px; }
            .staff-detail-item .staff-meta { font-size: 0.85rem; color: #64748b; font-weight: 500; }
            .staff-detail-item .tag-extra { font-size: 0.7rem; background: #f1f5f9; color: #0ea5e9; padding: 2px 8px; border-radius: 6px; font-weight: 700; }
        </style>

        <script>
            function showDailyReportModal() {
                const reportContent = document.getElementById('hfDailyReport').value;
                
                // Format for UI preview: replace *text* with <strong>text</strong>
                const formattedHtml = reportContent.replace(/\*(.*?)\*/g, '<strong>$1</strong>');
                document.getElementById('divDailyReport').innerHTML = formattedHtml;
                
                document.getElementById('reportModal').style.display = 'block';
                document.getElementById('reportOverlay').style.display = 'block';
                document.getElementById('btnCopyReport').innerHTML = '<i class="fas fa-copy"></i> Copy Report';
                document.getElementById('btnCopyReport').style.background = 'linear-gradient(135deg, #10b981, #059669)';
            }

            function closeDailyReportModal() {
                document.getElementById('reportModal').style.display = 'none';
                document.getElementById('reportOverlay').style.display = 'none';
            }

            function copyDailyReport() {
                const textToCopy = document.getElementById('hfDailyReport').value;
                navigator.clipboard.writeText(textToCopy).then(() => {
                    const btn = document.getElementById('btnCopyReport');
                    btn.innerHTML = '<i class="fas fa-check-circle"></i> Copied!';
                    btn.style.background = 'linear-gradient(135deg, #475569, #334155)';
                    setTimeout(() => {
                        btn.innerHTML = '<i class="fas fa-copy"></i> Copy Report';
                        btn.style.background = 'linear-gradient(135deg, #10b981, #059669)';
                    }, 2000);
                });
            }

            function showStaffDetails(category, title) {
                const modal = document.getElementById('staffModal');
                const overlay = document.getElementById('modalOverlay');
                const container = document.getElementById('staffListContainer');
                const loading = document.getElementById('modalLoading');
                
                document.getElementById('modalTitle').innerText = title;
                document.getElementById('modalSubtitle').innerText = "Loading " + title + "...";
                
                container.innerHTML = "";
                loading.style.display = "block";
                modal.style.display = "block";
                overlay.style.display = "block";

                // Get branch filter from URL if present
                const urlParams = new URLSearchParams(window.location.search);
                const branch = urlParams.get('branch') || '';

                // Get current page URL without query string for WebMethod call
                const pageUrl = window.location.pathname.split('?')[0];
                
                fetch(pageUrl + '/GetStaffDetails', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ category: category, branchFilter: branch })
                })
                .then(res => res.json())
                .then(data => {
                    loading.style.display = "none";
                    if (data.d && data.d.success) {
                        const emps = data.d.employees;
                        document.getElementById('modalSubtitle').innerText = emps.length + " Staff Members Found";
                        
                        if (emps.length === 0) {
                            container.innerHTML = "<div class='text-center py-5 text-muted'>No staff members found in this category.</div>";
                            return;
                        }

                        let html = "";
                        emps.forEach(emp => {
                            const photoHtml = emp.Photo 
                                ? `<img src="${emp.Photo}" class="staff-img">`
                                : `<div class="staff-initials ${emp.AvatarCss}">${emp.Initials}</div>`;
                            
                            html += `
                                <div class="staff-detail-item">
                                    ${photoHtml}
                                    <div class="flex-grow-1">
                                        <div class="staff-name">${emp.Name}</div>
                                        <div class="staff-meta">${emp.Dept} | ${emp.Branch}</div>
                                    </div>
                                    ${emp.Extra ? `<div class="tag-extra">${emp.Extra}</div>` : ""}
                                </div>`;
                        });
                        container.innerHTML = html;
                        
                        // Setup inner search
                        document.getElementById('staffListSearch').oninput = function() {
                            const q = this.value.toLowerCase();
                            document.querySelectorAll('.staff-detail-item').forEach(item => {
                                const name = item.querySelector('.staff-name').innerText.toLowerCase();
                                item.style.display = name.includes(q) ? 'flex' : 'none';
                            });
                        };
                    } else {
                        container.innerHTML = "<div class='alert alert-danger mx-3 my-3'>Error loading data.</div>";
                    }
                })
                .catch(err => {
                    loading.style.display = "none";
                    container.innerHTML = "<div class='alert alert-danger mx-3 my-3'>Network error.</div>";
                    console.error(err);
                });
            }

            function closeStaffModal() {
                document.getElementById('staffModal').style.display = "none";
                document.getElementById('modalOverlay').style.display = "none";
                document.getElementById('staffListSearch').value = "";
            }

            // Stat Card Event Listeners
            document.addEventListener('DOMContentLoaded', () => {
                const cards = [
                    { id: 'TotalStaffValue', cat: 'total', title: 'Total Staff' },
                    { id: 'PresentTodayValue', cat: 'present', title: 'Present Today' },
                    { id: 'OnLeaveValue', cat: 'leave', title: 'On Leave' },
                    { id: 'StaffOnDutyValue', cat: 'onduty', title: 'Staff On Duty' },
                    { id: 'AbsentTodayValue', cat: 'absent', title: 'Absent Today' },
                    { id: 'LateArrivalsValue', cat: 'late', title: 'Late Arrivals' },
                    { id: 'PermissionTodayValue', cat: 'permission', title: 'Permission Requests' }
                ];
                
                cards.forEach(c => {
                    const el = document.getElementById(c.id);
                    if (el) {
                        const card = el.closest('.stat-card');
                        if (card) {
                            card.onclick = () => showStaffDetails(c.cat, c.title);
                            card.title = "Click to view " + c.title;
                        }
                    }
                });
            });
            const dateOptions = { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' };
            const dateLabel = document.getElementById('CurrentDateLabel');
            if (dateLabel) dateLabel.textContent = new Date().toLocaleDateString('en-US', dateOptions);

            let attendanceChart;
            const totalLabelsPlugin = {
                id: 'totalLabels',
                afterDatasetsDraw(chart) {
                    const { ctx, scales } = chart;
                    const x = scales.x, y = scales.y;
                    if (!x || !y) return;
                    ctx.save();
                    ctx.textAlign = 'center';
                    ctx.textBaseline = 'bottom';
                    ctx.font = '700 12px "Inter", sans-serif';
                    ctx.fillStyle = '#64748b';
                    chart.data.labels.forEach((label, i) => {
                        let total = 0;
                        for (let j = 0; j < chart.data.datasets.length; j++) total += chart.data.datasets[j].data[i] || 0;
                        const xPos = x.getPixelForValue(label);
                        const yPos = y.getPixelForValue(total);
                        if (total > 0) ctx.fillText(total, xPos, yPos - 8);
                    });
                    ctx.restore();
                }
            };

            function getDaysInMonth(m, y) { return new Date(y, parseInt(m) + 1, 0).getDate(); }

            let dashDate = new Date();
            let currentViewMonth = dashDate.getMonth(), currentViewYear = dashDate.getFullYear();
            const monthsNames = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

            let allChartData = {};

            function loadChartData() {
                try {
                    const raw = document.getElementById('hdnChartData');
                    if (raw && raw.value) allChartData = JSON.parse(raw.value);
                } catch (e) { console.error("Could not parse chart data", e); }
            }

            function initChart(monthIndex, year) {
                const canvas = document.getElementById('attendanceChart');
                if (!canvas) return;
                const ctx = canvas.getContext('2d');
                const daysCount = getDaysInMonth(monthIndex, year);
                const labels = Array.from({ length: daysCount }, (_, i) => (i + 1).toString());
                const displayEl = document.getElementById('CurrentMonthDisplayLabel');
                if (displayEl) displayEl.textContent = monthsNames[monthIndex] + ' ' + year;
                if (attendanceChart) attendanceChart.destroy();
                const mKey = year + "-" + monthIndex;
                const mData = allChartData[mKey] || {};
                const branchKeys = Object.keys(mData);

                const backgroundColors = [
                    '#059669', '#10b981', '#6366f1', '#f59e0b',
                    '#ef4444', '#8b5cf6', '#ec4899', '#06b6d4',
                    '#3b82f6', '#f97316', '#a855f7', '#64748b'
                ];

                let safeSlice = (arr) => {
                    let res = Array.from(arr || []);
                    while (res.length < daysCount) res.push(0);
                    return res.slice(0, daysCount);
                };

                const datasets = branchKeys.map((branch, index) => ({
                    label: branch,
                    data: safeSlice(mData[branch]),
                    backgroundColor: backgroundColors[index % backgroundColors.length],
                    maxBarThickness: 30
                }));

                attendanceChart = new Chart(ctx, {
                    type: 'bar',
                    data: { labels, datasets },
                    options: {
                        responsive: true, maintainAspectRatio: false, animation: { duration: 750 },
                        scales: {
                            x: { stacked: true, grid: { display: false } },
                            y: { stacked: true, beginAtZero: true, suggestedMax: 140, ticks: { stepSize: 20 }, grid: { color: '#f1f5f9' } }
                        },
                        plugins: {
                            legend: { position: 'bottom', labels: { usePointStyle: true, padding: 20 } },
                            tooltip: { mode: 'index', intersect: false }
                        }
                    },
                    plugins: [totalLabelsPlugin]
                });
            }

            function changeMonth(delta) {
                currentViewMonth += delta;
                if (currentViewMonth > 11) { currentViewMonth = 0; currentViewYear++; }
                else if (currentViewMonth < 0) { currentViewMonth = 11; currentViewYear--; }
                initChart(currentViewMonth, currentViewYear);
            }

            window.addEventListener('load', () => {
                loadChartData();
                initChart(currentViewMonth, currentViewYear);
            });
        </script>
    </asp:Content>