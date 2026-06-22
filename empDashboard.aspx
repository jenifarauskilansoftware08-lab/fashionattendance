<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empDashboard.aspx.vb"
    Inherits="AttendanceHRSoftware.empDashboard" MasterPageFile="~/Site.Master" EnableEventValidation="false" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/Dashboard.css">
        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
        <!-- Flatpickr for dd/mm/yyyy date pickers -->
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        <style>
            :root {
                --primary: #1e293b;
                --accent: #d97706;
                --success: #10b981;
                --danger: #f43f5e;
                --text-main: #1e293b;
                --text-muted: #64748b;
                --bg-main: #f8fafc;
                --border-color: #e2e8f0;
            }

            .flatpickr-calendar {
                z-index: 100000 !important;
            }

            .btn-apply {
                background: #6366f1;
                color: white !important;
                box-shadow: 0 4px 12px rgba(99, 102, 241, 0.2);
            }

            .btn-apply:hover {
                background: #4f46e5;
                transform: translateY(-1px);
                box-shadow: 0 6px 15px rgba(99, 102, 241, 0.3);
            }

            .btn-primary-indigo {
                background: #6366f1;
                border-color: #6366f1;
                box-shadow: 0 4px 12px rgba(99, 102, 241, 0.2);
            }

            .btn-primary-indigo:hover {
                background: #4f46e5;
                border-color: #4f46e5;
                transform: translateY(-1px);
            }

            /* Reuse modal styles from Attendance */
            .mle-overlay {
                position: fixed;
                inset: 0;
                background: rgba(15, 23, 42, 0.85);
                /* Darker solid background for better perf */
                display: flex;
                align-items: flex-start;
                justify-content: center;
                z-index: 99999;
                overflow-y: auto;
                padding: 40px 0;
                transition: opacity 0.3s ease;
            }

            @media (min-width: 768px) {
                .mle-overlay {
                    background: rgba(15, 23, 42, 0.72);
                    backdrop-filter: blur(6px);
                }
            }

            .mle-card {
                background: #fff;
                border-radius: 32px;
                padding: 48px 40px;
                max-width: 520px;
                width: calc(100% - 32px);
                box-shadow: 0 40px 80px rgba(0, 0, 0, 0.15);
                text-align: center;
                position: relative;
                border: 1px solid rgba(0, 0, 0, 0.05);
            }

            .mle-close-btn {
                position: absolute;
                top: 24px;
                right: 24px;
                background: transparent;
                border: none;
                color: #94a3b8;
                font-size: 1.5rem;
                cursor: pointer;
                border-radius: 50%;
                width: 40px;
                height: 40px;
                display: flex;
                align-items: center;
                justify-content: center;
                transition: all 0.2s;
            }

            .mle-close-btn:hover {
                background: #f1f5f9;
                color: #1e293b;
                transform: rotate(90deg);
            }

            .mle-form-title {
                font-size: 1.15rem;
                font-weight: 800;
                color: #1e293b;
                margin-bottom: 4px;
            }

            .mle-form-sub {
                font-size: 0.83rem;
                color: #64748b;
                margin-bottom: 22px;
            }

            .mle-field {
                margin-bottom: 18px;
                text-align: left;
            }

            .mle-field label {
                display: block;
                font-size: 0.82rem;
                font-weight: 700;
                color: #374151;
                margin-bottom: 6px;
                text-transform: uppercase;
                letter-spacing: 0.04em;
            }

            .mle-input,
            .mle-select,
            .mle-textarea {
                width: 100%;
                padding: 11px 14px;
                border: 1.5px solid #e2e8f0;
                border-radius: 10px;
                font-size: 0.9rem;
                color: #1e293b;
                background: #f8fafc;
                outline: none;
                transition: border-color 0.2s, box-shadow 0.2s;
                box-sizing: border-box;
            }

            .mle-input:focus,
            .mle-select:focus,
            .mle-textarea:focus {
                border-color: #d97706;
                background: #fff;
                box-shadow: 0 0 0 3px rgba(217, 119, 6, 0.12);
            }

            .mle-textarea {
                height: 90px;
                resize: none;
            }

            .mle-other-box {
                display: none;
            }

            .mle-other-box.show {
                display: block;
            }

            .mle-btn-send {
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 8px;
                background: linear-gradient(135deg, #10b981, #059669);
                color: #ffffff !important;
                border: none;
                border-radius: 12px;
                padding: 13px 24px;
                font-size: 0.95rem;
                font-weight: 700;
                cursor: pointer;
                width: 100%;
                transition: all 0.2s;
                box-shadow: 0 6px 18px rgba(16, 185, 129, 0.25);
                margin-top: 4px;
                text-decoration: none !important;
            }

            .mle-btn-send:hover {
                background: linear-gradient(135deg, #059669, #047857);
                color: #ffffff !important;
                transform: translateY(-2px);
                box-shadow: 0 10px 26px rgba(16, 185, 129, 0.35);
            }

            .req-type-pill {
                flex: 1;
                padding: 10px 15px;
                border-radius: 12px;
                background: #f1f5f9;
                border: 1.5px solid #e2e8f0;
                color: #64748b;
                font-size: 0.85rem;
                font-weight: 700;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 8px;
                cursor: pointer;
                transition: all 0.2s;
            }

            .req-type-pill:hover {
                background: #e2e8f0;
                border-color: #cbd5e1;
            }

            .req-type-pill.active {
                background: #6366f1;
                border-color: #6366f1;
                color: white;
                box-shadow: 0 4px 12px rgba(99, 102, 241, 0.25);
            }

            .mle-row {
                display: flex;
                gap: 16px;
                margin-bottom: 18px;
            }

            @media (max-width: 576px) {
                .mle-card {
                    padding: 30px 20px !important;
                    border-radius: 24px !important;
                    width: calc(100% - 20px) !important;
                }

                .mle-row {
                    flex-direction: column !important;
                    gap: 12px !important;
                    margin-bottom: 12px !important;
                }

                .mle-form-title {
                    font-size: 1.25rem !important;
                }

                .mle-input,
                .mle-select,
                .mle-textarea {
                    padding: 12px !important;
                    font-size: 0.85rem !important;
                }

                .req-type-pill {
                    font-size: 0.75rem !important;
                    padding: 12px 10px !important;
                    text-align: center;
                }

                .request-scroll-wrapper {
                    padding-bottom: 10px !important;
                }
            }

            .btn-add-reason {
                background: #10b981;
                color: white;
                border: none;
                border-radius: 10px;
                min-width: 44px;
                height: 44px;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.2rem;
                cursor: pointer;
                transition: all 0.2s;
            }

            .btn-add-reason:hover {
                background: #059669;
                transform: scale(1.05);
            }

            .input-with-icon {
                position: relative;
            }

            .input-with-icon i {
                position: absolute;
                right: 12px;
                top: 50%;
                transform: translateY(-50%);
                color: #94a3b8;
                pointer-events: none;
            }

            /* Request Status Mini Cards */
            .request-scroll-wrapper::-webkit-scrollbar {
                height: 4px;
            }

            .request-scroll-wrapper::-webkit-scrollbar-thumb {
                background: #e2e8f0;
                border-radius: 10px;
            }

            .request-mini-card {
                background: white;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                padding: 12px 16px;
                min-width: 170px;
                flex-shrink: 0;
                transition: all 0.2s;
                display: flex;
                flex-direction: column;
            }

            .request-mini-card:hover {
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
                transform: translateY(-2px);
                border-color: #cbd5e1;
            }

            .badge-request-type {
                font-size: 0.65rem;
                padding: 2px 8px;
                border-radius: 20px;
                font-weight: 800;
                text-transform: uppercase;
                letter-spacing: 0.02em;
            }

            .type-permission {
                background: #eff6ff;
                color: #2563eb;
            }

            .type-leave {
                background: #fef2f2;
                color: #dc2626;
            }

            .type-onduty {
                background: #f0fdf4;
                color: #16a34a;
            }

            .type-late {
                background: #fffbeb;
                color: #d97706;
            }

            .type-ot {
                background: #faf5ff;
                color: #9333ea;
            }

            .type-time {
                background: #f0fdfa;
                color: #0d9488;
            }

            .type-advance {
                background: #ecfdf5;
                color: #059669;
            }

            .type-others {
                background: #f8fafc;
                color: #475569;
            }

            .status-dot {
                width: 10px;
                height: 10px;
                border-radius: 50%;
                display: inline-block;
            }

            .dot-pending {
                background: #f59e0b;
                box-shadow: 0 0 0 3px rgba(245, 158, 11, 0.2);
            }

            .dot-approved {
                background: #10b981;
                box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.2);
            }

            .dot-rejected {
                background: #ef4444;
                box-shadow: 0 0 0 3px rgba(239, 68, 68, 0.2);
            }

            .req-no {
                font-size: 0.85rem;
                font-weight: 700;
                color: #1e293b;
                margin-top: 8px;
            }

            .req-date {
                font-size: 0.72rem;
                color: #64748b;
            }

            .req-status-text {
                font-size: 0.7rem;
                font-weight: 700;
                text-transform: uppercase;
                margin-top: 6px;
            }

            .text-pending {
                color: #d97706;
            }

            .text-approved {
                color: #059669;
            }

            .text-rejected {
                color: #dc2626;
            }
        </style>
        <script type="text/javascript">
            function openApplyReq() {
                document.getElementById('applyReqOverlay').style.display = 'flex';
                updateReqTime();
                initDatePickers();
                if (typeof updateSummaryData === 'function') updateSummaryData();
            }

            function initDatePickers() {
                if (typeof flatpickr === 'function') {
                    document.querySelectorAll(".datepicker").forEach(function (el) {
                        if (el._flatpickr) el._flatpickr.destroy();
                    });

                    flatpickr(".datepicker", {
                        dateFormat: "Y-m-d",
                        altInput: true,
                        altFormat: "d/m/Y",
                        allowInput: true,
                        disableMobile: true
                    });
                }
            }

            function openApplyReq() {
                updateReqTime();
                document.getElementById('applyReqOverlay').style.display = 'flex';
            }

            function updateReqTime() {
                var now = new Date();
                var pad = function (n) { return n < 10 ? '0' + n : n; };
                var hours = now.getHours();
                var ampm = hours >= 12 ? 'PM' : 'AM';
                hours = hours % 12;
                hours = hours ? hours : 12;
                var formatted = pad(now.getDate()) + '/' + pad(now.getMonth() + 1) + '/' + now.getFullYear() + ' ' + pad(hours) + ':' + pad(now.getMinutes()) + ' ' + ampm;
                var el = document.getElementById('<%= reqDateTime.ClientID %>');
                if (el) el.value = formatted;
            }

            function calcOnDutyDays() {
                var fromStr = document.getElementById('<%= reqOnDutyFromDate.ClientID %>').value;
                var toStr = document.getElementById('<%= reqOnDutyToDate.ClientID %>').value;
                var lblCalc = document.getElementById('txtOnDutyTotalDays');
                var hdnTotal = document.getElementById('<%= reqOnDutyDaysHidden.ClientID %>');
                if (fromStr && toStr) {
                    var d1 = new Date(fromStr);
                    var d2 = new Date(toStr);
                    var diff = (d2 - d1) / (1000 * 60 * 60 * 24) + 1;
                    if (diff > 0) { if (lblCalc) lblCalc.innerHTML = diff + " Days"; hdnTotal.value = diff; }
                    else { if (lblCalc) lblCalc.innerHTML = "0 Days"; hdnTotal.value = "0"; }
                } else { if (lblCalc) lblCalc.innerHTML = "0 Days"; hdnTotal.value = "0"; }
                updateSummaryData();
            }

            function calcLeaveDays() {
                var fromStr = document.getElementById('<%= reqLeaveFromDate.ClientID %>').value;
                var toStr = document.getElementById('<%= reqLeaveToDate.ClientID %>').value;
                var lblTotal = document.getElementById('txtLeaveTotalDays');
                var hdnTotal = document.getElementById('<%= reqLeaveDaysHidden.ClientID %>');
                if (fromStr && toStr) {
                    var d1 = new Date(fromStr);
                    var d2 = new Date(toStr);
                    var diff = (d2 - d1) / (1000 * 60 * 60 * 24) + 1;
                    if (diff > 0) {
                        if (lblTotal) lblTotal.innerHTML = diff + " Days";
                        hdnTotal.value = diff;
                    } else {
                        if (lblTotal) lblTotal.innerHTML = "0 Days";
                        hdnTotal.value = "0";
                    }
                } else {
                    if (lblTotal) lblTotal.innerHTML = "0 Days";
                    hdnTotal.value = "0";
                }
                updateSummaryData();
            }

            function reqCheckOther(selectObj) {
                var otherBox = document.getElementById('reqOtherBox');
                var tbOther = document.getElementById('<%= reqOtherText.ClientID %>');
                var permPanel = document.getElementById('reqPermissionPanel');
                var leavePanel = document.getElementById('reqLeavePanel');
                var ondutyPanel = document.getElementById('reqOndutyPanel');
                var latePanel = document.getElementById('reqLateArrivalPanel');
                var otPanel = document.getElementById('reqOtRegPanel');
                var tcPanel = document.getElementById('reqTimeChangePanel');
                var advPanel = document.getElementById('reqAdvancePanel');

                // Reset panels
                if (otherBox) otherBox.style.display = 'none';
                if (permPanel) permPanel.style.display = 'none';
                if (leavePanel) leavePanel.style.display = 'none';
                if (ondutyPanel) ondutyPanel.style.display = 'none';
                if (latePanel) latePanel.style.display = 'none';
                if (otPanel) otPanel.style.display = 'none';
                if (tcPanel) tcPanel.style.display = 'none';
                if (advPanel) advPanel.style.display = 'none';

                if (selectObj.value === 'Others') {
                    if (otherBox) otherBox.style.display = 'block';
                } else if (selectObj.value === 'Permission') {
                    if (permPanel) permPanel.style.display = 'block';
                    togglePermType('duty');
                } else if (selectObj.value === 'Leave') {
                    if (leavePanel) leavePanel.style.display = 'block';
                } else if (selectObj.value === 'Onduty') {
                    if (ondutyPanel) ondutyPanel.style.display = 'block';
                } else if (selectObj.value === 'Late Arrival') {
                    if (latePanel) latePanel.style.display = 'block';
                } else if (selectObj.value === 'OT Reg') {
                    if (otPanel) otPanel.style.display = 'block';
                } else if (selectObj.value === 'Time Change') {
                    if (tcPanel) tcPanel.style.display = 'block';
                } else if (selectObj.value === 'Advance Request') {
                    if (advPanel) advPanel.style.display = 'block';
                } else {
                    if (tbOther) tbOther.value = "";
                }
                updateSummaryData();
            }

            function togglePermType(type) {
                var btnDuty = document.getElementById('btnPermDuty');
                var btnPersonal = document.getElementById('btnPermPersonal');
                var reasonBox = document.getElementById('personalReasonBox');
                var ddlReason = document.getElementById('<%= reqPermReason.ClientID %>');
                var hfType = document.getElementById('<%= hfPermType.ClientID %>');
                var summaryCard = document.getElementById('permSummaryCard');

                hfType.value = type === 'duty' ? 'Duty' : 'Personal';

                if (type === 'duty') {
                    if (btnDuty) btnDuty.classList.add('active');
                    if (btnPersonal) btnPersonal.classList.remove('active');
                    if (reasonBox) reasonBox.style.display = 'none';
                    if (summaryCard) summaryCard.style.display = 'block';
                } else {
                    if (btnPersonal) btnPersonal.classList.add('active');
                    if (btnDuty) btnDuty.classList.remove('active');
                    if (reasonBox) reasonBox.style.display = 'flex';
                    if (summaryCard) summaryCard.style.display = 'none';
                }
            }

            function addCustomReason() {
                var txtInput = document.getElementById('<%= txtNewPersonalReason.ClientID %>');
                var ddlReason = document.getElementById('<%= reqPermReason.ClientID %>');
                var val = txtInput.value.trim();
                if (val) {
                    var o = document.createElement('option');
                    o.text = val; o.value = val;
                    ddlReason.add(o); ddlReason.value = val;
                    txtInput.value = '';
                }
            }

            function updateSummaryData() {
                var reqNum = document.getElementById('<%= reqNo.ClientID %>').value;
                var permReqNo = document.getElementById('lblSummaryPermReqNo');
                if (permReqNo) permReqNo.textContent = reqNum;
                calcPermHours();
            }

            function calcPermHours() {
                var fromVal = document.getElementById('<%= reqPermFrom.ClientID %>').value;
                var toVal = document.getElementById('<%= reqPermTo.ClientID %>').value;
                var txtTaken = document.getElementById('txtTakenHours');
                var txtExtra = document.getElementById('txtExtraHours');
                var exceedBox = document.getElementById('permExceedBox');

                if (fromVal && toVal && txtTaken) {
                    var fParts = fromVal.split(':');
                    var tParts = toVal.split(':');
                    var fMins = parseInt(fParts[0]) * 60 + parseInt(fParts[1]);
                    var tMins = parseInt(tParts[0]) * 60 + parseInt(tParts[1]);
                    var diffMins = tMins - fMins;
                    if (diffMins < 0) diffMins += 24 * 60;
                    var diffHrs = diffMins / 60;
                    txtTaken.innerText = diffHrs.toFixed(1) + " Hours";
                    if (diffHrs > 1.5) {
                        if (txtExtra) txtExtra.innerText = (diffHrs - 1.5).toFixed(1);
                        if (exceedBox) exceedBox.style.display = 'flex';
                    } else {
                        if (exceedBox) exceedBox.style.display = 'none';
                    }
                }
            }

            function valReq() {
                var ddl = document.getElementById('<%= reqDetails.ClientID %>');
                if (ddl.value === "") { alert("Please select a Request Detail type."); return false; }
                if (ddl.value === "Permission") {
                    if (!document.getElementById('<%= reqPermDate.ClientID %>').value) { alert("Please select Permission Date."); return false; }
                    if (!document.getElementById('<%= reqPermFrom.ClientID %>').value) { alert("Please select From Time."); return false; }
                    if (!document.getElementById('<%= reqPermTo.ClientID %>').value) { alert("Please select To Time."); return false; }
                }
                return true;
            }
        </script>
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
                <div class="header-actions">
                    <a href="empAttendance.aspx"
                        class="btn btn-primary-indigo fw-bold shadow-sm d-flex align-items-center justify-content-center text-white"
                        style="border-radius: 10px; font-size: 0.9rem; padding: 8px 16px;">
                        <i class="fas fa-user-check me-2"></i> Attendance
                    </a>
                    <div class="date-display shadow-sm"
                        style="display: flex; align-items: center; justify-content: center; gap: 8px;">
                        <asp:LinkButton ID="PrevMonthButton" runat="server" CssClass="text-decoration-none" style="color: var(--primary-orange); padding: 0 4px;">
                            <i class="fas fa-chevron-left"></i>
                        </asp:LinkButton>
                        <asp:Label ID="CurrentDateLabel" runat="server" ClientIDMode="Static">Monday, February 23, 2026
                        </asp:Label>
                        <asp:LinkButton ID="NextMonthButton" runat="server" CssClass="text-decoration-none" style="color: var(--primary-orange); padding: 0 4px;">
                            <i class="fas fa-chevron-right"></i>
                        </asp:LinkButton>
                    </div>
                </div>
            </div>



            <!-- Stats Overview Cards -->
            <div class="row g-3 mb-4">
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #eef2ff; color: #4f46e5;">
                            <i class="fas fa-calendar-check"></i>
                        </div>
                        <div class="stat-info">
                            <div class="label">Days Present</div>
                            <asp:Label ID="lblDaysPresent" runat="server" CssClass="value text-dark fw-bold">0
                            </asp:Label>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #ecfdf5; color: #10b981;">
                            <i class="fas fa-clock"></i>
                        </div>
                        <div class="stat-info">
                            <div class="label">Avg In-Time</div>
                            <asp:Label ID="lblAvgInTime" runat="server" CssClass="value text-dark fw-bold">09:00
                            </asp:Label>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #fff7ed; color: #f59e0b;">
                            <i class="fas fa-plane-departure"></i>
                        </div>
                        <div class="stat-info">
                            <div class="label">Leaves Taken</div>
                            <asp:Label ID="lblLeavesTaken" runat="server" CssClass="value text-dark fw-bold">0
                            </asp:Label>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #f0fdfa; color: #14b8a6;">
                            <i class="fas fa-business-time"></i>
                        </div>
                        <div class="stat-info">
                            <div class="label">On Duty Days</div>
                            <asp:Label ID="lblOnDutyDays" runat="server" CssClass="value text-dark fw-bold">0
                            </asp:Label>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-lg-4 col-xl">
                    <div class="stat-card shadow-sm border-0 h-100">
                        <div class="stat-icon" style="background-color: #fef2f2; color: #ef4444;">
                            <i class="fas fa-running"></i>
                        </div>
                        <div class="stat-info">
                            <div class="label">Late Days</div>
                            <asp:Label ID="lblLateDays" runat="server" CssClass="value text-dark fw-bold">0</asp:Label>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Dashboard Layout -->
            <div class="row g-4">
                <div class="col-12 col-xl-8">
                    <!-- Profile Card -->
                    <div class="card profile-card border-0 shadow-sm h-100">
                        <div class="card-header bg-transparent border-0 pt-4 px-4">
                            <div class="card-title h5 mb-0 fw-bold text-dark">
                                <i class="fas fa-id-card-alt me-2 text-primary-teal"></i>Your Official ID File
                            </div>
                        </div>
                        <div class="card-body p-4">
                            <div class="profile-main-layout">
                                <div class="profile-pic-side mb-3 mb-md-0">
                                    <asp:Image ID="imgEmployeePhoto" runat="server" loading="lazy"
                                        CssClass="dashboard-profile-img rounded-3 shadow-sm"
                                        ImageUrl="https://ui-avatars.com/api/?name=User&background=f1f5f9&color=1e293b" />
                                </div>
                                <div class="profile-details-grid">
                                    <div class="info-group">
                                        <label class="small text-uppercase fw-bold text-muted mb-1 d-block">Employee
                                            ID</label>
                                        <asp:Label ID="lblEmpID" runat="server" CssClass="h6 fw-bold text-dark">-
                                        </asp:Label>
                                    </div>
                                    <div class="info-group">
                                        <label
                                            class="small text-uppercase fw-bold text-muted mb-1 d-block">Designation</label>
                                        <asp:Label ID="lblDesignation" runat="server" CssClass="h6 fw-bold text-dark">-
                                        </asp:Label>
                                    </div>
                                    <div class="info-group">
                                        <label
                                            class="small text-uppercase fw-bold text-muted mb-1 d-block">Department</label>
                                        <asp:Label ID="lblDepartment" runat="server" CssClass="h6 fw-bold text-dark">-
                                        </asp:Label>
                                    </div>
                                    <div class="info-group">
                                        <label
                                            class="small text-uppercase fw-bold text-muted mb-1 d-block">Branch</label>
                                        <asp:Label ID="lblBranch" runat="server" CssClass="h6 fw-bold text-dark">-
                                        </asp:Label>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div
                            class="card-footer bg-transparent border-top mx-4 py-3 px-0 d-flex flex-column flex-sm-row justify-content-between gap-2">
                            <span class="small text-muted fw-semibold d-flex align-items-center">
                                <i class="fas fa-calendar-alt me-2 text-primary-teal"></i>
                                <span>Joined: <asp:Literal ID="litDOJ" runat="server">-</asp:Literal></span>
                            </span>
                            <span class="small text-muted fw-semibold d-flex align-items-center">
                                <i class="fas fa-clock me-2 text-primary-teal"></i>
                                <span>Shift: <asp:Literal ID="litShift" runat="server">-</asp:Literal></span>
                            </span>
                        </div>
                    </div>
                </div>

                <div class="col-12 col-xl-4">
                    <!-- Notifications Card -->
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-transparent border-0 pt-4 px-4">
                            <div class="card-title h5 mb-0 fw-bold text-dark">
                                <i class="fas fa-bell me-2 text-primary-teal"></i>Your Recent Pulse
                            </div>
                        </div>
                        <div class="card-body p-4">
                            <div class="notification-list">
                                <asp:Repeater ID="rptUserActivity" runat="server">
                                    <ItemTemplate>
                                        <div
                                            class="notif-item pb-3 mb-3 border-bottom d-flex justify-content-between align-items-start">
                                            <div class="notif-content">
                                                <div class="notif-name fw-bold text-dark mb-1">
                                                    <%# Eval("Action") %>
                                                </div>
                                                <div class="notif-desc small text-muted">
                                                    <%# Eval("Details") %>
                                                </div>
                                            </div>
                                            <div class="notif-time small text-muted ms-2">
                                                <%# Eval("PulseDate") %>
                                            </div>
                                        </div>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </div>
                            <div class="text-center mt-3">
                                <a href="empAttendance.aspx"
                                    class="text-primary-teal fw-bold text-decoration-none small">
                                    View Full Attendance History &rarr;
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- APPLY REQUEST MODAL (Reused from empAttendance) -->
        <asp:UpdatePanel ID="upRequest" runat="server" UpdateMode="Conditional">
            <ContentTemplate>
                <div id="applyReqOverlay" class="mle-overlay" style="display:none;">
                    <div class="mle-card" style="max-width:500px; padding:30px;">
                        <button class="mle-close-btn"
                            onclick="document.getElementById('applyReqOverlay').style.display='none'; return false;"
                            title="Close">
                            <i class="fas fa-times"></i>
                        </button>
                        <div id="applyReqPanel">
                            <div class="mle-form-title"
                                style="font-size:1.4rem; font-weight:800; color:#1e293b; margin-bottom:5px;">
                                <i class="fas fa-file-signature text-primary me-2"></i> Request Form
                            </div>
                            <div style="display:none;">
                                <asp:HiddenField ID="hfShiftInTime" runat="server" />
                                <asp:HiddenField ID="hfShiftOutTime" runat="server" />
                            </div>
                            <div class="mle-form-sub">Please fill in the details below to submit your approval request.
                            </div>

                            <div class="mle-field">
                                <label>Employee Name</label>
                                <asp:TextBox ID="reqEmpName" runat="server" CssClass="mle-input" ReadOnly="true"
                                    BackColor="#f1f5f9" />
                            </div>
                            <div class="mle-row">
                                <div style="flex:1;">
                                    <label>Employee ID</label>
                                    <asp:TextBox ID="reqEmpId" runat="server" CssClass="mle-input" ReadOnly="true"
                                        BackColor="#f1f5f9" />
                                </div>
                                <div style="flex:1;">
                                    <label>Branch</label>
                                    <asp:TextBox ID="reqBranch" runat="server" CssClass="mle-input" ReadOnly="true"
                                        BackColor="#f1f5f9" />
                                </div>
                            </div>
                            <div class="mle-row">
                                <div style="flex:1;">
                                    <label>Request No</label>
                                    <asp:TextBox ID="reqNo" runat="server" CssClass="mle-input" ReadOnly="true"
                                        BackColor="#f1f5f9" Font-Bold="true" ForeColor="#d97706" />
                                </div>
                                <div style="flex:1;">
                                    <label>Date &amp; Time</label>
                                    <asp:TextBox ID="reqDateTime" runat="server" CssClass="mle-input" ReadOnly="true"
                                        BackColor="#f1f5f9" />
                                </div>
                            </div>
                            <div class="mle-field">
                                <label>Request Details <span style="color:red;">*</span></label>
                                <asp:DropDownList ID="reqDetails" runat="server" CssClass="mle-select"
                                    onchange="reqCheckOther(this)">
                                    <asp:ListItem Text="-- Select Request Type --" Value="" />
                                    <asp:ListItem Text="Permission" Value="Permission" />
                                    <asp:ListItem Text="Leave" Value="Leave" />
                                    <asp:ListItem Text="Onduty" Value="Onduty" />
                                    <asp:ListItem Text="Late Arrival" Value="Late Arrival" />
                                    <asp:ListItem Text="OT Reg" Value="OT Reg" />
                                    <asp:ListItem Text="Time Change" Value="Time Change" />
                                    <asp:ListItem Text="Advance Request" Value="Advance Request" />
                                    <asp:ListItem Text="Others" Value="Others" />
                                </asp:DropDownList>
                            </div>

                            <!-- Dynamic Panels -->
                            <div id="reqPermissionPanel"
                                style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px; background:#f8fafc;">

                                <!-- Sub-selection toggle -->
                                <div class="mle-field" style="margin-bottom:20px;">
                                    <label
                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Permission
                                        Type</label>
                                    <div style="display:flex; gap:10px; margin-top:8px;">
                                        <div onclick="togglePermType('duty')" id="btnPermDuty"
                                            class="req-type-pill active">
                                            <i class="fas fa-briefcase"></i> Duty Permission
                                        </div>
                                        <div onclick="togglePermType('personal')" id="btnPermPersonal"
                                            class="req-type-pill">
                                            <i class="fas fa-user-tag"></i> Personal Permission
                                        </div>
                                    </div>
                                    <asp:HiddenField ID="hfPermType" runat="server" Value="Duty" />
                                </div>

                                <div id="permFieldsContainer">
                                    <div class="mle-field">
                                        <label style="font-size:0.75rem; font-weight:700; color:#475569;">Permission
                                            Date</label>
                                        <div class="input-with-icon">
                                            <asp:TextBox ID="reqPermDate" runat="server" CssClass="mle-input datepicker"
                                                placeholder="dd/mm/yyyy" />
                                            <i class="far fa-calendar-alt"></i>
                                        </div>
                                    </div>
                                    <div class="mle-field">
                                        <label style="font-size:0.75rem; font-weight:700; color:#475569;">Permission
                                            Reason</label>
                                        <div id="personalReasonBox" style="display:none; gap:10px; margin-bottom:10px;">
                                            <asp:TextBox ID="txtNewPersonalReason" runat="server" CssClass="mle-input"
                                                style="flex:1;" Placeholder="e.g., Bag, Phone" />
                                            <button type="button" class="btn-add-reason" onclick="addCustomReason()">
                                                <i class="fas fa-plus"></i>
                                            </button>
                                        </div>
                                        <asp:DropDownList ID="reqPermReason" runat="server" CssClass="mle-select">
                                            <asp:ListItem Text="-- Select Reason --" Value="" />
                                            <asp:ListItem Text="Sick" Value="Sick" />
                                            <asp:ListItem Text="Traffic" Value="Traffic" />
                                            <asp:ListItem Text="Personal" Value="Personal" />
                                        </asp:DropDownList>
                                    </div>
                                    <div class="mle-field">
                                        <label
                                            style="font-size:0.75rem; font-weight:700; color:#475569;">Details</label>
                                        <asp:TextBox ID="reqPermDetails" runat="server" CssClass="mle-input"
                                            Placeholder="Enter additional details..." />
                                    </div>
                                </div>
                                <div id="permHoursContainer"
                                    style="border:1px solid #eef2f6; border-radius:12px; padding:15px; background:white; text-align:center;">
                                    <h6
                                        style="color:#475569; font-size:0.8rem; font-weight:700; margin-bottom:15px; text-transform:uppercase;">
                                        Permission Hours</h6>

                                    <div style="display:flex; gap:10px; margin-bottom:15px;">
                                        <div
                                            style="flex:1; background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:8px 12px; text-align:left;">
                                            <label
                                                style="font-size:0.7rem; font-weight:700; color:#475569; display:block; margin-bottom:2px;">From
                                                (Time)</label>
                                            <asp:TextBox ID="reqPermFrom" runat="server" CssClass="mle-input"
                                                style="border:none; padding:0; height:auto; background:transparent; font-weight:600;"
                                                TextMode="Time" onchange="calcPermHours()" />
                                        </div>
                                        <div
                                            style="flex:1; background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:8px 12px; text-align:left;">
                                            <label
                                                style="font-size:0.7rem; font-weight:700; color:#475569; display:block; margin-bottom:2px;">To
                                                (Time)</label>
                                            <asp:TextBox ID="reqPermTo" runat="server" CssClass="mle-input"
                                                style="border:none; padding:0; height:auto; background:transparent; font-weight:600;"
                                                TextMode="Time" onchange="calcPermHours()" />
                                        </div>
                                    </div>

                                    <div id="permSummaryCard"
                                        style="border:1px solid #e2e8f0; border-radius:10px; background:#f8fafc; text-align:left; overflow:hidden;">
                                        <div style="padding:10px 15px;">
                                            <div
                                                style="display:flex; justify-content:space-between; margin-bottom:8px; border-bottom:1px dashed #cbd5e1; padding-bottom:6px;">
                                                <span style="font-size:0.8rem; font-weight:600; color:#1e293b;">Request
                                                    No:</span>
                                                <span id="lblSummaryPermReqNo"
                                                    style="font-size:0.8rem; font-weight:700; color:#6366f1;">-</span>
                                            </div>
                                            <div
                                                style="display:flex; justify-content:space-between; margin-bottom:4px;">
                                                <span style="font-size:0.8rem; font-weight:600; color:#1e293b;">Allowed
                                                    Hours:</span>
                                                <span style="font-size:0.8rem; font-weight:700; color:#475569;">1.5
                                                    Hours</span>
                                            </div>
                                            <div style="display:flex; justify-content:space-between;">
                                                <span style="font-size:0.8rem; font-weight:600; color:#1e293b;">Taken
                                                    Hours:</span>
                                                <span id="txtTakenHours"
                                                    style="font-size:0.8rem; font-weight:700; color:#475569;">0
                                                    Hours</span>
                                            </div>
                                        </div>
                                        <div id="permExceedBox"
                                            style="display:none; padding:8px 15px; background:#fff1f2; border-top:1px solid #ffe4e6; color:#e11d48; font-size:0.75rem; font-weight:700; align-items:center; gap:8px;">
                                            <i class="fas fa-exclamation-circle"></i>
                                            <span>Extra Hours: <span id="txtExtraHours">0</span> Hours
                                                (Exceeded
                                                Limit)</span>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div id="reqLeavePanel"
                                style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px;">
                                <div class="mle-row">
                                    <div style="flex:1;">
                                        <label>From Date</label>
                                        <div class="input-with-icon">
                                            <asp:TextBox ID="reqLeaveFromDate" runat="server"
                                                CssClass="mle-input datepicker" placeholder="dd/mm/yyyy"
                                                onchange="calcLeaveDays()" />
                                            <i class="far fa-calendar-alt"></i>
                                        </div>
                                    </div>
                                    <div style="flex:1;">
                                        <label>To Date</label>
                                        <div class="input-with-icon">
                                            <asp:TextBox ID="reqLeaveToDate" runat="server"
                                                CssClass="mle-input datepicker" placeholder="dd/mm/yyyy"
                                                onchange="calcLeaveDays()" />
                                            <i class="far fa-calendar-alt"></i>
                                        </div>
                                    </div>
                                </div>
                                <div class="mle-field">
                                    <label>Total Days</label>
                                    <div
                                        style="border:1px solid #e2e8f0; border-radius:10px; padding:11px 14px; background:#f8fafc; font-weight:700;">
                                        LEAVE: <span id="txtLeaveTotalDays">0 Days</span>
                                    </div>
                                    <asp:HiddenField ID="reqLeaveDaysHidden" runat="server" />
                                </div>
                                <div class="mle-field">
                                    <label>Reason</label>
                                    <asp:DropDownList ID="reqLeaveReason" runat="server" CssClass="mle-select">
                                        <asp:ListItem Text="-- Select Reason --" Value="" />
                                        <asp:ListItem Text="Sick Leave" Value="Sick Leave" />
                                        <asp:ListItem Text="Casual Leave" Value="Casual Leave" />
                                        <asp:ListItem Text="Personal Emergency" Value="Personal Emergency" />
                                    </asp:DropDownList>
                                </div>
                                <div class="mle-field">
                                    <label>Details</label>
                                    <asp:TextBox ID="reqLeaveDetails" runat="server" CssClass="mle-textarea"
                                        Placeholder="Additional details..." />
                                </div>
                            </div>

                            <div id="reqOndutyPanel"
                                style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px;">
                                <div class="mle-row">
                                    <div style="flex:1;">
                                        <label>From Date</label>
                                        <div class="input-with-icon">
                                            <asp:TextBox ID="reqOnDutyFromDate" runat="server"
                                                CssClass="mle-input datepicker" placeholder="dd/mm/yyyy"
                                                onchange="calcOnDutyDays()" />
                                            <i class="far fa-calendar-alt"></i>
                                        </div>
                                    </div>
                                    <div style="flex:1;">
                                        <label>To Date</label>
                                        <div class="input-with-icon">
                                            <asp:TextBox ID="reqOnDutyToDate" runat="server"
                                                CssClass="mle-input datepicker" placeholder="dd/mm/yyyy"
                                                onchange="calcOnDutyDays()" />
                                            <i class="far fa-calendar-alt"></i>
                                        </div>
                                    </div>
                                </div>
                                <div class="mle-field">
                                    <label>On Duty Reason</label>
                                    <asp:DropDownList ID="reqOnDutyReason" runat="server" CssClass="mle-select">
                                        <asp:ListItem Text="-- Select Reason --" Value="" />
                                        <asp:ListItem Text="Client Meeting" Value="Client Meeting" />
                                        <asp:ListItem Text="Site Visit" Value="Site Visit" />
                                    </asp:DropDownList>
                                    <asp:HiddenField ID="reqOnDutyDaysHidden" runat="server" />
                                </div>
                                <div class="mle-field">
                                    <label>Details</label>
                                    <asp:TextBox ID="reqOnDutyDetails" runat="server" CssClass="mle-textarea"
                                        Placeholder="Additional details..." />
                                </div>
                            </div>

                            <div id="reqLateArrivalPanel"
                                style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px;">
                                <div class="mle-row">
                                    <div style="flex:1;">
                                        <label>Late Date</label>
                                        <div class="input-with-icon">
                                            <asp:TextBox ID="reqLateDate" runat="server" CssClass="mle-input datepicker"
                                                placeholder="dd/mm/yyyy" />
                                            <i class="far fa-calendar-alt"></i>
                                        </div>
                                    </div>
                                    <div style="flex:1;">
                                        <label>Arrival Time</label>
                                        <asp:TextBox ID="reqLateTime" runat="server" CssClass="mle-input"
                                            TextMode="Time" onchange="updateSummaryData()" />
                                    </div>
                                </div>
                                <div class="mle-field">
                                    <label>Reason</label>
                                    <asp:DropDownList ID="reqLateReason" runat="server" CssClass="mle-select">
                                        <asp:ListItem Text="-- Select Reason --" Value="" />
                                        <asp:ListItem Text="Traffic" Value="Traffic" />
                                        <asp:ListItem Text="Weather" Value="Weather" />
                                    </asp:DropDownList>
                                </div>
                            </div>

                            <div id="reqOtRegPanel"
                                style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px;">
                                <div class="mle-row">
                                    <div style="flex:1;">
                                        <label>OT Date</label>
                                        <div class="input-with-icon">
                                            <asp:TextBox ID="reqOTDate" runat="server" CssClass="mle-input datepicker"
                                                placeholder="dd/mm/yyyy" />
                                            <i class="far fa-calendar-alt"></i>
                                        </div>
                                    </div>
                                    <div style="flex:1;">
                                        <label>Total OT Duration <span style="color:red;">*</span></label>
                                        <div style="display:flex; gap:10px;">
                                            <asp:TextBox ID="reqOTHours" runat="server" CssClass="mle-input"
                                                type="number" min="0" Placeholder="Hrs" oninput="updateSummaryData()"
                                                style="flex:1;" />
                                            <asp:TextBox ID="reqOTMinutes" runat="server" CssClass="mle-input"
                                                type="number" min="0" max="59" Placeholder="Mins"
                                                oninput="updateSummaryData()" style="flex:1;" />
                                        </div>
                                    </div>
                                </div>
                                <div class="mle-field">
                                    <label>Reason</label>
                                    <asp:DropDownList ID="reqOTReason" runat="server" CssClass="mle-select">
                                        <asp:ListItem Text="-- Select Reason --" Value="" />
                                        <asp:ListItem Text="Extra Workload" Value="Extra Workload" />
                                        <asp:ListItem Text="Project Deadline" Value="Project Deadline" />
                                    </asp:DropDownList>
                                </div>
                            </div>

                            <div id="reqTimeChangePanel"
                                style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px;">
                                <div style="display:flex; gap:16px; margin-bottom:15px;">
                                    <div style="flex:1;">
                                        <label>Date</label>
                                        <div class="input-with-icon">
                                            <asp:TextBox ID="reqTCDate" runat="server" CssClass="mle-input datepicker"
                                                placeholder="dd/mm/yyyy" />
                                            <i class="far fa-calendar-alt"></i>
                                        </div>
                                    </div>
                                    <div style="flex:1;">
                                        <label>Attendance Type</label>
                                        <asp:DropDownList ID="reqTCAttType" runat="server" CssClass="mle-select"
                                            onchange="updateSummaryData()">
                                            <asp:ListItem Text="-- Select --" Value="" />
                                            <asp:ListItem Text="Present" Value="Present" />
                                            <asp:ListItem Text="Half Day" Value="Half Day" />
                                        </asp:DropDownList>
                                    </div>
                                </div>
                                <div style="display:flex; gap:10px; margin-bottom:12px;">
                                    <div style="flex:1;">
                                        <label>New In Time</label>
                                        <asp:TextBox ID="reqTCNewIn" runat="server" CssClass="mle-input"
                                            TextMode="Time" />
                                    </div>
                                    <div style="flex:1;">
                                        <label>New Out Time</label>
                                        <asp:TextBox ID="reqTCNewOut" runat="server" CssClass="mle-input"
                                            TextMode="Time" />
                                    </div>
                                </div>
                                <div class="mle-field">
                                    <label>Reason</label>
                                    <asp:DropDownList ID="reqTCReason" runat="server" CssClass="mle-select">
                                        <asp:ListItem Text="-- Select Reason --" Value="" />
                                        <asp:ListItem Text="Missed punch" Value="Missed punch" />
                                        <asp:ListItem Text="Technical issue" Value="Technical issue" />
                                    </asp:DropDownList>
                                </div>
                            </div>

                            <div id="reqAdvancePanel"
                                style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px;">
                                <div style="display:flex; gap:16px; margin-bottom:15px;">
                                    <div style="flex:1;">
                                        <label>Advance Amount (&#8377;)</label>
                                        <asp:TextBox ID="reqAdvAmount" runat="server" CssClass="mle-input" type="number"
                                            oninput="updateSummaryData()" />
                                    </div>
                                    <div style="flex:1;">
                                        <label>Repayment Months</label>
                                        <asp:DropDownList ID="reqAdvRepayMonths" runat="server" CssClass="mle-select">
                                            <asp:ListItem Text="1 Month" Value="1" />
                                            <asp:ListItem Text="3 Months" Value="3" />
                                            <asp:ListItem Text="6 Months" Value="6" />
                                        </asp:DropDownList>
                                    </div>
                                </div>
                                <div class="mle-field">
                                    <label>Reason</label>
                                    <asp:TextBox ID="reqAdvReason" runat="server" CssClass="mle-textarea"
                                        Placeholder="Why do you need the advance?" />
                                </div>
                            </div>

                            <div id="reqOtherBox" class="mle-field mle-other-box">
                                <label>Specify Other</label>
                                <asp:TextBox ID="reqOtherText" runat="server" CssClass="mle-textarea"
                                    TextMode="MultiLine" Placeholder="Type your request here..."></asp:TextBox>
                            </div>

                            <asp:LinkButton ID="btnSubmitRequest" runat="server" CssClass="mle-btn-send mt-4"
                                style="padding:15px;" OnClientClick="return valReq();" OnClick="btnSubmitRequest_Click">
                                <i class="fas fa-check-circle me-2"></i> Submit Request
                            </asp:LinkButton>
                        </div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
        </div>

        <script>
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
            function genData(d, b, v) { return Array.from({ length: d }, () => Math.floor(b + (Math.random() * v * 2) - v)); }

            let currentViewMonth = 1, currentViewYear = 2026;
            const monthsNames = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

            function initChart(monthIndex, year) {
                const canvas = document.getElementById('attendanceChart');
                if (!canvas) return;
                const ctx = canvas.getContext('2d');
                const daysCount = getDaysInMonth(monthIndex, year);
                const labels = Array.from({ length: daysCount }, (_, i) => (i + 1).toString());
                const displayEl = document.getElementById('CurrentMonthDisplayLabel');
                if (displayEl) displayEl.textContent = monthsNames[monthIndex] + ' ' + year;
                if (attendanceChart) attendanceChart.destroy();
                attendanceChart = new Chart(ctx, {
                    type: 'bar',
                    data: {
                        labels, datasets: [
                            { label: 'Coimbatore', data: genData(daysCount, 30, 10), backgroundColor: '#059669', maxBarThickness: 30 },
                            { label: 'Chennai', data: genData(daysCount, 45, 10), backgroundColor: '#10b981', maxBarThickness: 30 },
                            { label: 'Hyderabad', data: genData(daysCount, 67, 10), backgroundColor: '#6366f1', maxBarThickness: 30 },
                            { label: 'Bengaluru', data: genData(daysCount, 15, 5), backgroundColor: '#f59e0b', maxBarThickness: 30 },
                            { label: 'Pune', data: genData(daysCount, 25, 8), backgroundColor: '#ec4899', maxBarThickness: 30 }
                        ]
                    },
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

            window.addEventListener('load', () => initChart(currentViewMonth, currentViewYear));
        </script>
    </asp:Content>