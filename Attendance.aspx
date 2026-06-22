<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Attendance.aspx.vb"
    Inherits="AttendanceHRSoftware.Attendance" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/Attendance.css?v=4">
        <style>
            .camera-section {
                background: #f8fafc;
                padding: 15px;
                border-radius: 12px;
                border: 1px solid #e2e8f0;
                margin-top: 10px;
            }

            .video-container {
                width: 100%;
                max-width: 320px;
                margin: 0 auto 15px;
                aspect-ratio: 4/3;
                background: #0f172a;
                border-radius: 12px;
                overflow: hidden;
                position: relative;
                box-shadow: inset 0 2px 4px 0 rgba(0, 0, 0, 0.06);
            }

            #webcam {
                width: 100%;
                height: 100%;
                object-fit: cover;
                transform: scaleX(-1);
            }

            .photo-preview {
                position: absolute;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                object-fit: cover;
                transform: scaleX(-1);
                z-index: 10;
            }

            .camera-controls {
                display: flex;
                gap: 12px;
                justify-content: center;
            }

            .btn-capture {
                padding: 10px 16px;
                border: none;
                border-radius: 8px;
                font-size: 0.9rem;
                font-weight: 700;
                cursor: pointer;
                display: flex;
                align-items: center;
                gap: 8px;
                transition: all 0.2s;
                color: white;
            }

            .btn-capture.btn-in {
                background: #10b981;
                box-shadow: 0 4px 6px -1px rgba(16, 185, 129, 0.2);
            }

            /* Enhanced Modal Header Styles */
            .modal-header-container {
                display: flex;
                align-items: center;
                justify-content: space-between;
                width: 100%;
            }

            .modal-header-actions {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .btn-reset {
                background: #f1f5f9;
                color: #64748b;
                border: 1px solid #e2e8f0;
                width: 32px;
                height: 32px;
                border-radius: 8px;
                display: flex;
                align-items: center;
                justify-content: center;
                transition: all 0.2s;
                cursor: pointer;
                text-decoration: none !important;
            }

            .btn-reset:hover {
                background: #fee2e2;
                color: #ef4444;
                border-color: #fecaca;
                transform: rotate(90deg);
            }

            .modal-close-x {
                font-size: 1.25rem;
                color: #94a3b8;
                cursor: pointer;
                transition: color 0.2s;
                background: none;
                border: none;
                padding: 4px;
            }

            .modal-close-x:hover {
                color: #475569;
            }

            .btn-capture.btn-lunch-in {
                background: #f59e0b;
                box-shadow: 0 4px 6px -1px rgba(245, 158, 11, 0.2);
            }

            .btn-capture.btn-lunch-out {
                background: #eab308;
                box-shadow: 0 4px 6px -1px rgba(234, 179, 8, 0.2);
                color: #451a03;
                /* Darker text for yellow background */
            }

            .btn-capture.btn-out {
                background: #f43f5e;
                box-shadow: 0 4px 6px -1px rgba(244, 63, 94, 0.2);
            }

            .btn-capture:hover {
                transform: translateY(-1px);
                filter: brightness(0.9);
            }

            /* Success Popup */
            .success-popup-overlay {
                display: none;
                position: fixed;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
                background: rgba(16, 185, 129, 0.95);
                color: white;
                padding: 30px;
                border-radius: 20px;
                text-align: center;
                z-index: 10000;
                box-shadow: 0 10px 25px rgba(0, 0, 0, 0.2);
                backdrop-filter: blur(10px);
                min-width: 250px;
                animation: popupFadeIn 0.3s ease-out;
            }

            @keyframes popupFadeIn {
                from {
                    opacity: 0;
                    transform: translate(-50%, -40%);
                }

                to {
                    opacity: 1;
                    transform: translate(-50%, -50%);
                }
            }

            .success-popup-overlay i {
                font-size: 4rem;
                margin-bottom: 15px;
                display: block;
            }

            /* Search Pill Styling */
            #txtStaffSearch {
                border: 1px solid #e2e8f0;
                transition: all 0.25s cubic-bezier(0.4, 0, 0.2, 1);
            }

            #txtStaffSearch:focus {
                border-color: #4f46e5 !important;
                background: #ffffff !important;
                box-shadow: 0 4px 12px -2px rgba(79, 70, 229, 0.15) !important;
                width: 100% !important;
                max-width: 300px !important;
            }

            .search-pill {
                transition: transform 0.2s;
            }

            .search-pill:focus-within {
                transform: translateY(-1px);
            }

            /* Grid cell adjustments */
            .table-container {
                overflow: auto;
                max-height: 75vh;
                width: 100%;
                background: white;
                border: 1px solid #eef2f6;
                border-radius: 12px;
                padding: 0;
                box-shadow: 0 5px 15px -3px rgba(0, 0, 0, 0.05);
                position: relative;
            }

            .is-today {
                background: #fdf2f2 !important;
                border-bottom: 3px solid #ef4444 !important;
                position: relative;
                z-index: 10;
            }

            .is-today .day-name {
                color: #dc2626 !important;
                font-weight: 800 !important;
            }

            .is-today .date-number {
                background: #ef4444;
                color: white;
                border-radius: 50%;
            }

            .day-name {
                font-size: 0.65rem;
                font-weight: 700;
                color: #64748b;
                display: block;
                margin-bottom: 2px;
                text-transform: uppercase;
                letter-spacing: 0.02em;
            }

            .date-number {
                font-size: 1rem;
                font-weight: 800;
                color: #1e293b;
                display: inline-block;
                width: 32px;
                height: 32px;
                line-height: 32px;
                transition: all 0.2s;
            }

            #attendanceTable {
                border-collapse: separate;
                border-spacing: 4px;
                /* Space vitu - space between columns */
                width: 2600px;
                /* Fixed width to allow horizontal scrolling for 31 days */
                table-layout: fixed;
            }

            #attendanceTable th,
            #attendanceTable td {
                width: 80px;
                min-width: 80px;
                padding: 4px;
                vertical-align: middle;
                text-align: center;
                border: none !important;
            }

            #attendanceTable th {
                position: sticky;
                top: 0;
                background: white;
                z-index: 20;
                box-shadow: 0 2px 4px -2px rgba(0, 0, 0, 0.1);
            }

            #attendanceTable th:first-child,
            #attendanceTable td:first-child {
                width: 200px;
                min-width: 200px;
                position: sticky;
                left: 0;
                background: white;
                z-index: 15;
                box-shadow: 4px 0 8px -4px rgba(0, 0, 0, 0.1);
                text-align: left;
            }

            #attendanceTable th:first-child {
                z-index: 30;
            }

            .status-pill {
                height: auto !important;
                min-height: 52px;
                width: 100%;
                padding: 6px 4px !important;
                line-height: 1.2 !important;
                font-size: 8.5px !important;
                display: flex !important;
                flex-direction: column;
                justify-content: center;
                align-items: center;
                text-align: center;
                white-space: normal !important;
                word-break: break-word;
                /* Better wrapping */
                border-radius: 8px;
                text-transform: uppercase;
                font-weight: 700;
                transition: all 0.2s ease;
                border: 1px solid transparent;
                overflow: hidden;
                box-sizing: border-box;
            }

            .status-present {
                background: #28A7451a;
                color: #28A745;
                border-color: #28A7454d;
            }

            .status-absent {
                background: #DC35451a;
                color: #DC3545;
                border-color: #DC35454d;
            }

            .status-holiday {
                background: #f5f3ff;
                color: #7c3aed;
                border-color: #ddd6fe;
            }

            .status-leave {
                background: #FD7E141a;
                color: #FD7E14;
                border-color: #FD7E144d;
            }

            .status-halfday {
                background: #FFC1071a;
                color: #FFC107;
                border-color: #FFC1074d;
            }

            .status-onduty {
                background: #007BFF1a;
                color: #007BFF;
                border-color: #007BFF4d;
            }

            .status-wfh {
                background: #6F42C11a;
                color: #6F42C1;
                border-color: #6F42C14d;
            }

            .status-na {
                background: #f1f5f9;
                color: #94a3b8;
                border-color: #e2e8f0;
            }

            .status-permission {
                background: #00B8D41a;
                color: #00B8D4;
                border-color: #00B8D44d;
            }

            .status-cl {
                background: #17A2B81a;
                color: #17A2B8;
                border-color: #17A2B84d;
            }

            .status-compoff {
                background: #6C757D1a;
                color: #6C757D;
                border-color: #6C757D4d;
            }

            .status-pill b {
                font-weight: 800;
                color: inherit;
                margin-bottom: 2px;
                font-size: 9px;
                opacity: 0.9;
            }

            .status-pill:hover {
                transform: translateY(-1px);
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            }

            .status-pill .time-row {
                display: block;
                width: 100%;
                border-bottom: 1px solid rgba(0, 0, 0, 0.04);
                padding: 1px 0;
            }

            .status-pill .time-row:last-child {
                border-bottom: none;
            }

            /* Success Popup Inside Camera */
            .inline-success-overlay {
                display: none;
                position: absolute;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
                background: #10b981;
                color: white;
                padding: 30px;
                border-radius: 20px;
                text-align: center;
                z-index: 100;
                width: 80%;
                height: 80%;
                flex-direction: column;
                justify-content: center;
                align-items: center;
                box-shadow: 0 10px 25px rgba(0, 0, 0, 0.2);
            }

            .inline-success-overlay i {
                font-size: 4rem;
                margin-bottom: 15px;
            }

            .inline-success-overlay h2 {
                margin: 0;
                font-size: 1.8rem;
                font-weight: 800;
            }

            .inline-success-overlay p {
                margin: 5px 0 0;
                font-size: 1.1rem;
                opacity: 0.9;
            }

            .btn-capture:disabled {
                background: #e2e8f0 !important;
                color: #94a3b8 !important;
                cursor: not-allowed !important;
                box-shadow: none !important;
                filter: none !important;
            }

            /* WFH Checkbox Styles */
            .wfh-checkbox-wrap {
                display: inline-flex;
                align-items: center;
                gap: 5px;
                margin-top: 4px;
                cursor: pointer;
                user-select: none;
            }

            .wfh-checkbox-wrap input[type="checkbox"] {
                width: 14px;
                height: 14px;
                accent-color: #6366f1;
                cursor: pointer;
                flex-shrink: 0;
            }

            .wfh-checkbox-wrap span {
                font-size: 0.6rem;
                font-weight: 700;
                color: #6366f1;
                text-transform: uppercase;
                letter-spacing: 0.04em;
                line-height: 1;
            }

            /* WFH Button in Modal */
            .status-opt[data-status="wfh"] {
                background: linear-gradient(135deg, #4f46e5, #7c3aed);
                color: white;
                border: none;
            }

            .status-opt[data-status="wfh"].active {
                background: linear-gradient(135deg, #3730a3, #6d28d9) !important;
                box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.35);
            }
        </style>
        <script>

            // WFH state stored per employee (client-side session)
            var wfhEnabledMap = {};

            function handleWFHCheckbox(chk) {
                var empId = chk.getAttribute('data-empid');
                var isChecked = chk.checked;
                wfhEnabledMap[empId] = isChecked;

                // Visual feedback: dim the label while saving
                var label = chk.parentElement.querySelector('span');
                if (label) label.style.opacity = '0.5';

                // Immediately persist to server. Use app-root URL so live/virtual paths work.
                var saveUrl = '<%= ResolveUrl("~/SetWFH.ashx") %>?empId=' + encodeURIComponent(empId) +
                    '&wfh=' + (isChecked ? '1' : '0') +
                    '&_=' + new Date().getTime();

                fetch(saveUrl, {
                    method: 'GET',
                    credentials: 'same-origin',
                    cache: 'no-store'
                })
                    .then(function(r) {
                        return r.text().then(function(text) {
                            if (!r.ok) throw new Error('HTTP ' + r.status + ': ' + text.substring(0, 120));
                            try {
                                return JSON.parse(text);
                            } catch (e) {
                                throw new Error('Invalid JSON from SetWFH.ashx: ' + text.substring(0, 120));
                            }
                        });
                    })
                    .then(function(data) {
                        console.log('[WFH] Saved:', data);
                        if (label) {
                            label.style.opacity = '1';
                            label.style.color = isChecked ? '#7c3aed' : '';
                            label.style.fontWeight = isChecked ? '700' : '';
                        }
                        if (!data.ok) {
                            console.error('[WFH] Save failed:', data.error);
                            chk.checked = !isChecked;
                            wfhEnabledMap[empId] = !isChecked;
                            alert('WFH save failed: ' + data.error);
                        }
                    })
                    .catch(function(err) {
                        console.error('[WFH] Fetch error:', err);
                        chk.checked = !isChecked;
                        wfhEnabledMap[empId] = !isChecked;
                        if (label) label.style.opacity = '1';
                        alert('WFH save failed. Please refresh and try again.');
                    });
            }

            function isWFHEnabled(empId) {
                if (typeof wfhEnabledMap[empId] !== 'undefined') {
                    return wfhEnabledMap[empId] === true;
                }
                var chk = document.querySelector('input.wfh-toggle[data-empid="' + empId + '"]');
                return chk ? chk.checked : false;
            }

            // Called before each day button click to set hfIsWFH hidden field
            // We intercept by overriding all day-button clicks via event delegation
            document.addEventListener('click', function (e) {
                // Find if the click is on a status-pill (day button)
                var pill = e.target.closest('.status-pill');
                if (!pill) return;
                var row = pill.closest('tr.emp-row');
                if (!row) return;
                var empId = row.getAttribute('data-empid');
                if (!empId) return;
                // Set hidden field value so server knows WFH state
                var hf = document.getElementById('hfIsWFH');
                if (hf) hf.value = isWFHEnabled(empId) ? '1' : '0';
            }, true);

            function showWFHButtons(isWFH) {
                // Always show all three status buttons: Present, On Duty, Work From Home
                var wfhBtn = document.querySelector('[data-status="wfh"]');
                var presentBtn = document.querySelector('[data-status="present"]');
                var onDutyBtn = document.querySelector('[data-status="onduty"]');
                if (presentBtn) presentBtn.style.display = '';
                if (onDutyBtn) onDutyBtn.style.display = '';
                if (wfhBtn) wfhBtn.style.display = '';
            }

            function scrollToToday() {
                const todayCol = document.querySelector('.is-today');
                const container = document.querySelector('.table-container');
                if (todayCol && container) {
                    const containerRect = container.getBoundingClientRect();
                    const todayColRect = todayCol.getBoundingClientRect();

                    // Calculate position to center the column
                    const scrollOffset = (todayColRect.left + container.scrollLeft) - containerRect.left - (containerRect.width / 2) + (todayColRect.width / 2);

                    container.scrollTo({
                        left: scrollOffset,
                        behavior: 'smooth'
                    });
                }
            }

            function filterStaff() {
                const input = document.getElementById('txtStaffSearch');
                const filter = input.value.toLowerCase().trim();
                const rows = document.querySelectorAll('.emp-row');
                let visibleCount = 0;

                rows.forEach(row => {
                    const name = (row.getAttribute('data-name') || '').toLowerCase();
                    const empId = (row.getAttribute('data-empid') || '').toLowerCase();

                    if (name.includes(filter) || empId.includes(filter)) {
                        row.style.display = '';
                        visibleCount++;
                    } else {
                        row.style.display = 'none';
                    }
                });

                // Manage "No Results" display if needed, but usually just empty is fine
            }

            document.addEventListener('DOMContentLoaded', function () {
                setTimeout(scrollToToday, 600);
            });

            function scrollToToday() {
                var today = new Date().getDate();
                var container = document.querySelector('.table-container');
                if (container) {
                    var todayHeader = document.querySelector('.col-day[data-day="' + today + '"]');
                    if (todayHeader) {
                        var scrollPos = todayHeader.offsetLeft - container.offsetWidth / 2 + todayHeader.offsetWidth / 2;
                        container.scrollLeft = scrollPos;
                    }
                }
                return true;
            }

            // Also run on Sys.WebForms partial postback (e.g. month change)
            if (typeof Sys !== 'undefined' && Sys.WebForms) {
                // Ensure modal is hidden if server says so
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function (sender, args) {
                    setTimeout(scrollToToday, 200);
                    // Re-apply filter if text exists
                    if (document.getElementById('txtStaffSearch') && document.getElementById('txtStaffSearch').value) {
                        filterStaff();
                    }
                });
            }
        </script>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <asp:HiddenField ID="hfFaceDescriptor" runat="server" />
        <asp:HiddenField ID="hfIsWFH" runat="server" Value="0" ClientIDMode="Static" />

        <%-- Attendance Update Modal --%>
            <asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Always">
                <Triggers>
                    <asp:PostBackTrigger ControlID="btnCloseX" />
                    <asp:PostBackTrigger ControlID="btnCancelModal" />
                    <asp:PostBackTrigger ControlID="btnSaveAttendance" />
                    <asp:PostBackTrigger ControlID="btnStatusPresent" />
                    <asp:PostBackTrigger ControlID="btnStatusAbsent" />
                    <asp:PostBackTrigger ControlID="btnStatusOnDuty" />
                    <asp:PostBackTrigger ControlID="btnStatusWFH" />
                    <asp:PostBackTrigger ControlID="btnResetInTime" />
                    <asp:PostBackTrigger ControlID="btnResetLunchIn" />
                    <asp:PostBackTrigger ControlID="btnResetLunchOut" />
                    <asp:PostBackTrigger ControlID="btnResetOutTime" />
                </Triggers>
                <ContentTemplate>
                    <asp:Panel ID="pnlModalOverlay" CssClass="modal-overlay" runat="server" Visible="False">
                        <div class="modal-content">
                            <div class="modal-header">
                                <div class="modal-header-container">
                                    <div>
                                        <h2 class="modal-title">Update Attendance</h2>
                                        <asp:Label ID="lblModalSubtitle" CssClass="modal-subtitle" runat="server">
                                        </asp:Label>
                                    </div>
                                    <div class="modal-header-actions">
                                        <asp:LinkButton ID="btnCloseX" runat="server" CssClass="modal-close-x"
                                            OnClick="btnCancelModal_Click">
                                            <i class="fas fa-times"></i>
                                        </asp:LinkButton>
                                    </div>
                                </div>
                            </div>
                            <asp:HiddenField ID="hfHasRecord" runat="server" Value="0" ClientIDMode="Static" />
                            <div class="modal-body" style="padding: 15px;">

                                <%-- READ-ONLY PUNCH TIME SUMMARY (shown when record already has times) --%>
                                    <asp:Panel ID="pnlViewSummary" runat="server" Visible="False">
                                        <div id="attendanceSummaryView"
                                            style="background:#f0fdf4; border:1px solid #bbf7d0; border-radius:14px; padding:18px 20px; margin-bottom:16px;">
                                            <div style="display:flex; align-items:center; gap:8px; margin-bottom:14px;">
                                                <i class="fas fa-clock" style="color:#16a34a; font-size:1.1rem;"></i>
                                                <span
                                                    style="font-weight:800; color:#15803d; font-size:0.95rem; letter-spacing:0.02em;">Employee
                                                    Punch Times</span>
                                            </div>
                                            <div style="display:grid; grid-template-columns:1fr 1fr; gap:10px;">
                                                <div
                                                    style="background:white; border-radius:10px; padding:12px 14px; border:1px solid #dcfce7; display:flex; flex-direction:column; gap:4px; position:relative;">
                                                    <div
                                                        style="display:flex; justify-content:space-between; align-items:center;">
                                                        <span
                                                            style="font-size:0.7rem; font-weight:800; color:#6b7280; text-transform:uppercase; letter-spacing:0.05em;">In
                                                            Time</span>
                                                        <asp:LinkButton runat="server" ID="btnResetInTime"
                                                            OnClick="btnResetField_Click" CommandArgument="InTime"
                                                            ToolTip="Reset In Time"
                                                            style="color:#94a3b8; font-size:0.75rem;"><i
                                                                class="fas fa-sync-alt"></i></asp:LinkButton>
                                                    </div>
                                                    <asp:Label ID="lblViewInTime" runat="server"
                                                        style="font-size:1.15rem; font-weight:800; color:#15803d;">
                                                        --:--
                                                    </asp:Label>
                                                    <div
                                                        style="font-size:0.65rem; color:#64748b; margin-top:4px; display:flex; align-items:center; gap:4px;">
                                                        <i class="fas fa-map-marker-alt" style="color:#f97316;"></i>
                                                        <asp:Label ID="lblViewInLocation" runat="server"
                                                            Text="No Location"></asp:Label>
                                                    </div>
                                                </div>
                                                <div
                                                    style="background:white; border-radius:10px; padding:12px 14px; border:1px solid #fef9c3; display:flex; flex-direction:column; gap:4px; position:relative;">
                                                    <div
                                                        style="display:flex; justify-content:space-between; align-items:center;">
                                                        <span
                                                            style="font-size:0.7rem; font-weight:800; color:#6b7280; text-transform:uppercase; letter-spacing:0.05em;">Lunch
                                                            In</span>
                                                        <asp:LinkButton runat="server" ID="btnResetLunchIn"
                                                            OnClick="btnResetField_Click" CommandArgument="LunchIn"
                                                            ToolTip="Reset Lunch In"
                                                            style="color:#94a3b8; font-size:0.75rem;"><i
                                                                class="fas fa-sync-alt"></i></asp:LinkButton>
                                                    </div>
                                                    <asp:Label ID="lblViewLunchIn" runat="server"
                                                        style="font-size:1.15rem; font-weight:800; color:#b45309;">
                                                        --:--
                                                    </asp:Label>
                                                    <div
                                                        style="font-size:0.65rem; color:#64748b; margin-top:4px; display:flex; align-items:center; gap:4px;">
                                                        <i class="fas fa-map-marker-alt" style="color:#f97316;"></i>
                                                        <asp:Label ID="lblViewLunchInLocation" runat="server"
                                                            Text="No Location"></asp:Label>
                                                    </div>
                                                </div>
                                                <div
                                                    style="background:white; border-radius:10px; padding:12px 14px; border:1px solid #fef9c3; display:flex; flex-direction:column; gap:4px; position:relative;">
                                                    <div
                                                        style="display:flex; justify-content:space-between; align-items:center;">
                                                        <span
                                                            style="font-size:0.7rem; font-weight:800; color:#6b7280; text-transform:uppercase; letter-spacing:0.05em;">Lunch
                                                            Out</span>
                                                        <asp:LinkButton runat="server" ID="btnResetLunchOut"
                                                            OnClick="btnResetField_Click" CommandArgument="LunchOut"
                                                            ToolTip="Reset Lunch Out"
                                                            style="color:#94a3b8; font-size:0.75rem;"><i
                                                                class="fas fa-sync-alt"></i></asp:LinkButton>
                                                    </div>
                                                    <asp:Label ID="lblViewLunchOut" runat="server"
                                                        style="font-size:1.15rem; font-weight:800; color:#b45309;">
                                                        --:--
                                                    </asp:Label>
                                                    <div
                                                        style="font-size:0.65rem; color:#64748b; margin-top:4px; display:flex; align-items:center; gap:4px;">
                                                        <i class="fas fa-map-marker-alt" style="color:#f97316;"></i>
                                                        <asp:Label ID="lblViewLunchOutLocation" runat="server"
                                                            Text="No Location"></asp:Label>
                                                    </div>
                                                </div>
                                                <div
                                                    style="background:white; border-radius:10px; padding:12px 14px; border:1px solid #fee2e2; display:flex; flex-direction:column; gap:4px; position:relative;">
                                                    <div
                                                        style="display:flex; justify-content:space-between; align-items:center;">
                                                        <span
                                                            style="font-size:0.7rem; font-weight:800; color:#6b7280; text-transform:uppercase; letter-spacing:0.05em;">Out
                                                            Time</span>
                                                        <asp:LinkButton runat="server" ID="btnResetOutTime"
                                                            OnClick="btnResetField_Click" CommandArgument="OutTime"
                                                            ToolTip="Reset Out Time"
                                                            style="color:#94a3b8; font-size:0.75rem;"><i
                                                                class="fas fa-sync-alt"></i></asp:LinkButton>
                                                    </div>
                                                    <asp:Label ID="lblViewOutTime" runat="server"
                                                        style="font-size:1.15rem; font-weight:800; color:#dc2626;">
                                                        --:--
                                                    </asp:Label>
                                                    <div
                                                        style="font-size:0.65rem; color:#64748b; margin-top:4px; display:flex; align-items:center; gap:4px;">
                                                        <i class="fas fa-map-marker-alt" style="color:#f97316;"></i>
                                                        <asp:Label ID="lblViewOutLocation" runat="server"
                                                            Text="No Location"></asp:Label>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </asp:Panel>

                                    <%-- EDIT SECTION (always present, shown when editing) --%>
                                        <div id="editSection">
                                            <div class="status-section">
                                                <span class="section-label"
                                                    style="margin-bottom: 10px; display: block;">Status</span>
                                                <div class="status-grid" style="margin-bottom: 15px;">
                                                    <asp:LinkButton ID="btnStatusPresent" runat="server" Text="Present"
                                                        CommandName="SetStatus" CommandArgument="present"
                                                        CssClass="status-opt" data-status="present"></asp:LinkButton>
                                                    <asp:LinkButton ID="btnStatusAbsent" runat="server" Text="Absent"
                                                        CommandName="SetStatus" CommandArgument="absent"
                                                        CssClass="status-opt" data-status="absent">
                                                    </asp:LinkButton>
                                                    <asp:LinkButton ID="btnStatusNA" runat="server" Text="N/A"
                                                        CommandName="SetStatus" CommandArgument="na"
                                                        CssClass="status-opt" data-status="na" Visible="False">
                                                    </asp:LinkButton>
                                                    <asp:LinkButton ID="btnStatusLeave" runat="server" Text="Leave"
                                                        CommandName="SetStatus" CommandArgument="leave"
                                                        CssClass="status-opt" data-status="leave" Visible="False">
                                                    </asp:LinkButton>
                                                    <asp:LinkButton ID="btnStatusHalfDay" runat="server" Text="Half Day"
                                                        CommandName="SetStatus" CommandArgument="halfday"
                                                        CssClass="status-opt" data-status="halfday" Visible="False">
                                                    </asp:LinkButton>
                                                    <asp:LinkButton ID="btnStatusOnDuty" runat="server" Text="On Duty"
                                                        CommandName="SetStatus" CommandArgument="onduty"
                                                        CssClass="status-opt" data-status="onduty"></asp:LinkButton>
                                                    <asp:LinkButton ID="btnStatusWFH" runat="server" Text="&#127968; Work From Home"
                                                        CommandName="SetStatus" CommandArgument="wfh"
                                                        CssClass="status-opt" data-status="wfh" style="display:none;">
                                                    </asp:LinkButton>
                                                </div>
                                            </div>

                                            <div class="times-edit-section">

                                                <asp:Panel ID="pnlSectionTime" CssClass="conditional-section"
                                                    runat="server" Visible="True">
                                                    <div class="form-row" style="margin-top: 15px;">
                                                        <div class="form-group">
                                                            <label>Lunch In Time</label>
                                                            <div class="input-with-icon">
                                                                <asp:TextBox ID="txtLunchStartTime" runat="server"
                                                                    CssClass="form-input" TextMode="Time"></asp:TextBox>
                                                                <i class="far fa-clock" style="cursor:pointer; pointer-events:auto;" onclick="document.getElementById('<%= txtLunchStartTime.ClientID %>').showPicker();"></i>
                                                            </div>
                                                        </div>
                                                        <div class="form-group">
                                                            <label>Lunch Out Time</label>
                                                            <div class="input-with-icon">
                                                                <asp:TextBox ID="txtLunchEndTime" runat="server"
                                                                    CssClass="form-input" TextMode="Time"></asp:TextBox>
                                                                <i class="far fa-clock" style="cursor:pointer; pointer-events:auto;" onclick="document.getElementById('<%= txtLunchEndTime.ClientID %>').showPicker();"></i>
                                                            </div>
                                                        </div>
                                                    </div>
                                                    <div class="form-row">
                                                        <div class="form-group">
                                                            <label>In Time</label>
                                                            <div class="input-with-icon">
                                                                <asp:TextBox ID="txtInTime" runat="server"
                                                                    CssClass="form-input" TextMode="Time">
                                                                </asp:TextBox>
                                                                <i class="far fa-clock" style="cursor:pointer; pointer-events:auto;"
                                                                    onclick="document.getElementById('<%= txtInTime.ClientID %>').showPicker();"></i>
                                                            </div>
                                                        </div>
                                                        <div class="form-group">
                                                            <label>Out Time</label>
                                                            <div class="input-with-icon">
                                                                <asp:TextBox ID="txtOutTime" runat="server"
                                                                    CssClass="form-input" TextMode="Time">
                                                                </asp:TextBox>
                                                                <i class="far fa-clock" style="cursor:pointer; pointer-events:auto;"
                                                                    onclick="document.getElementById('<%= txtOutTime.ClientID %>').showPicker();"></i>
                                                            </div>
                                                        </div>
                                                    </div>
                                            </div>
                    </asp:Panel>

                    <asp:Panel ID="pnlSectionLeave" CssClass="conditional-section" runat="server" Visible="False">
                        <div class="form-row">
                            <div class="form-group">
                                <label>From Date</label>
                                <div class="input-with-icon">
                                    <asp:TextBox ID="txtLeaveFromDate" runat="server" CssClass="form-input"
                                        TextMode="Date"></asp:TextBox>
                                    <i class="far fa-calendar-alt" style="cursor:pointer; pointer-events:auto;"
                                        onclick="document.getElementById('<%= txtLeaveFromDate.ClientID %>').showPicker();"></i>
                                </div>
                            </div>
                            <div class="form-group">
                                <label>To Date</label>
                                <div class="input-with-icon">
                                    <asp:TextBox ID="txtLeaveToDate" runat="server" CssClass="form-input"
                                        TextMode="Date"></asp:TextBox>
                                    <i class="far fa-calendar-alt" style="cursor:pointer; pointer-events:auto;"
                                        onclick="document.getElementById('<%= txtLeaveToDate.ClientID %>').showPicker();"></i>
                                </div>
                            </div>
                        </div>
                        <div class="form-group">
                            <label>Reason for Leave</label>
                            <asp:TextBox ID="txtLeaveReason" runat="server" CssClass="form-input"
                                Placeholder="e.g., Medical checkup">
                            </asp:TextBox>
                        </div>
                    </asp:Panel>

                    <asp:Panel ID="pnlSectionHalfDay" CssClass="conditional-section" runat="server" Visible="False">
                        <div class="form-group" style="margin-top: 12px;">
                            <label>Reason for Half Day</label>
                            <asp:TextBox ID="txtHalfDayReason" runat="server" CssClass="form-input"
                                Placeholder="e.g., Emergency at home">
                            </asp:TextBox>
                        </div>
                    </asp:Panel>

                    <asp:Panel ID="pnlSectionOnDuty" CssClass="conditional-section" runat="server" Visible="False">
                        <div class="form-row">
                            <div class="form-group">
                                <label>Purpose</label>
                                <asp:DropDownList ID="ddlOnDutyPurpose" runat="server" CssClass="form-select">
                                    <asp:ListItem Text="Select..." Value=""></asp:ListItem>
                                    <asp:ListItem Text="Client Meeting" Value="Client Meeting">
                                    </asp:ListItem>
                                    <asp:ListItem Text="Site Visit" Value="Site Visit">
                                    </asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="form-group">
                                <label>Reason</label>
                                <asp:DropDownList ID="ddlOnDutyReason" runat="server" CssClass="form-select">
                                    <asp:ListItem Text="Select a reason..." Value="">
                                    </asp:ListItem>
                                    <asp:ListItem Text="Requirement Gathering" Value="Requirement Gathering">
                                    </asp:ListItem>
                                    <asp:ListItem Text="Delivery" Value="Delivery">
                                    </asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>From Place</label>
                                <asp:TextBox ID="txtFromPlace" runat="server" CssClass="form-input"
                                    Placeholder="e.g., Office">
                                </asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>To Place</label>
                                <asp:TextBox ID="txtToPlace" runat="server" CssClass="form-input"
                                    Placeholder="e.g., Client Site">
                                </asp:TextBox>
                            </div>
                        </div>
                    </asp:Panel>
                    <div class="request-no-section"
                        style="margin-top: 15px; border-top: 1px dashed #e2e8f0; padding-top: 15px;">
                        <div class="form-group">
                            <label style="color: #6366f1; font-weight: 800;">Request Number</label>
                            <div class="input-with-icon">
                                <asp:TextBox ID="txtRequestNo" runat="server" CssClass="form-input"
                                    style="border-color: #e0e7ff; background: #f8faff;" Placeholder="e.g., REQ-001">
                                </asp:TextBox>
                                <i class="fas fa-hashtag" style="color: #6366f1;"></i>
                            </div>
                        </div>
                    </div> <%-- End of request-no-section --%>
                        </div> <%-- End of modal-body --%>

                            <div class="modal-footer">
                                <asp:Button ID="btnCancelModal" runat="server" Text="Cancel" CssClass="btn-cancel"
                                    OnClick="btnCancelModal_Click" />
                                <asp:Button ID="btnSaveAttendance" runat="server" Text="Save" CssClass="btn-save" />
                            </div>
                            </div> <%-- End of modal-content --%>
                                </asp:Panel>
                </ContentTemplate>
            </asp:UpdatePanel>

            <%-- IMPORT MODAL --%>
                <asp:UpdatePanel ID="upImport" runat="server">
                    <Triggers>
                        <asp:PostBackTrigger ControlID="btnDownloadSample" />
                    </Triggers>
                    <ContentTemplate>
                        <asp:Panel ID="pnlImportModal" runat="server" Visible="False" CssClass="modal-overlay">
                            <div class="modal-content" style="max-width: 450px;">
                                <div class="modal-header">
                                    <div class="modal-header-container">
                                        <div class="modal-title-group">
                                            <h2 class="modal-title">Import Attendance</h2>
                                            <p class="modal-subtitle">Upload CSV file to bulk update records</p>
                                        </div>
                                        <asp:LinkButton runat="server" ID="btnCloseImportModal"
                                            OnClick="btnCloseImportModal_Click" CssClass="modal-close-x">
                                            <i class="fas fa-times"></i>
                                        </asp:LinkButton>
                                    </div>
                                </div>
                                <div class="modal-body">
                                    <div style="display: flex; flex-direction: column; gap: 20px; padding: 10px 0;">
                                        <div
                                            style="background: #f0f9ff; border: 1px dashed #bae6fd; padding: 20px; border-radius: 12px; text-align: center;">
                                            <i class="fas fa-file-csv"
                                                style="font-size: 2.5rem; color: #0284c7; margin-bottom: 12px; display: block;"></i>
                                            <p style="font-size: 0.85rem; color: #0369a1; margin-bottom: 0;">
                                                Download
                                                our sample template to ensure your data is formatted correctly.</p>
                                        </div>

                                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                                            <asp:LinkButton ID="btnDownloadSample" runat="server"
                                                OnClick="btnDownloadSample_Click"
                                                style="background: #f8fafc; color: #475569; padding: 12px; border-radius: 10px; font-weight: 700; font-size: 0.85rem; text-decoration: none; border: 1px solid #e2e8f0; display: flex; flex-direction: column; align-items: center; gap: 8px; transition: all 0.2s;">
                                                <i class="fas fa-download" style="font-size: 1.1rem;"></i>
                                                <span>SAMPLE DATA</span>
                                            </asp:LinkButton>

                                            <a href="javascript:void(0);"
                                                onclick="document.getElementById('fileUploadCsv').click();"
                                                style="background: linear-gradient(135deg, #f97316, #ea580c); color: white; padding: 12px; border-radius: 10px; font-weight: 700; font-size: 0.85rem; text-decoration: none; border: none; display: flex; flex-direction: column; align-items: center; gap: 8px; box-shadow: 0 4px 12px rgba(249, 115, 22, 0.2); transition: all 0.2s;">
                                                <i class="fas fa-file-upload" style="font-size: 1.1rem;"></i>
                                                <span>UPLOAD CSV</span>
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </asp:Panel>
                    </ContentTemplate>
                </asp:UpdatePanel>

                <asp:UpdatePanel ID="upMain" runat="server" UpdateMode="Always">
                    <Triggers>
                        <asp:PostBackTrigger ControlID="btnDownload" />
                        <asp:PostBackTrigger ControlID="btnUploadSubmit" />
                    </Triggers>
                    <ContentTemplate>
                        <div class="container-fluid py-4">
                            <div class="row align-items-center mb-4 gy-3">
                                <div class="col-12 col-xl-2 col-lg-12 text-center text-xl-start">
                                    <div class="title-wrapper">
                                        <asp:Label ID="lblMonthDisplay" runat="server" CssClass="h3 fw-bold text-dark mb-0">
                                            February 2026</asp:Label>
                                    </div>
                                </div>

                                <div class="col-12 col-xl-10 col-lg-12">
                                    <div class="d-flex flex-wrap justify-content-center justify-content-xl-end align-items-center gap-2">
                                        <!-- Exit Staff Toggle -->
                                        <asp:LinkButton ID="btnToggleExitStaff" runat="server"
                                            OnClick="btnToggleExitStaff_Click" CssClass="summary-pill shadow-sm d-flex flex-grow-1 flex-md-grow-0 justify-content-center"
                                            style='<%# If(ShowExitStaff, "background:#fef2f2; color:#dc2626; border-color:#fee2e2;", "background:#f8fafc; color:#64748b; border-color:#e2e8f0;") & " padding:8px 14px; border-radius:10px; font-weight:700; font-size:0.8rem; align-items:center; gap:6px; height:42px; text-decoration:none;" %>'>
                                            <i class='<%# If(ShowExitStaff, "fas fa-user-check", "fas fa-user-slash") %>'></i>
                                            <span><%# If(ShowExitStaff, "ACTIVE STAFF" , "EXIT STAFF" ) %></span>
                                        </asp:LinkButton>

                                        <!-- Summary & Search Group -->
                                        <div class="search-pill shadow-sm flex-grow-1 flex-md-grow-0" style="position:relative; min-width:200px;">
                                            <i class="fas fa-search" style="position:absolute; left:12px; top:50%; transform:translateY(-50%); color:#94a3b8; font-size:0.8rem; z-index:5;"></i>
                                            <input type="text" id="txtStaffSearch" placeholder="Search name or ID..." onkeyup="filterStaff()" style="width:100%; padding:8px 12px 8px 32px; border-radius:10px; border:1px solid #e2e8f0; font-size:0.8rem; font-weight:600; outline:none; transition:all 0.2s; background:#f8fafc; color:#1e293b; height:42px;">
                                        </div>

                                        <div class="summary-pill shadow-sm d-flex flex-grow-1 flex-md-grow-0 justify-content-center" style="background:#f0f7ff; color:#2563eb; padding:8px 14px; border-radius:10px; font-weight:700; font-size:0.8rem; border:1px solid #e0e7ff; align-items:center; gap:6px; height:42px;">
                                            <i class="fas fa-users" style="font-size:0.9rem; opacity:0.7;"></i>
                                            <span>TOTAL: <asp:Label ID="lblTotalActiveStaff" runat="server">0</asp:Label></span>
                                        </div>

                                        <div class="summary-pill shadow-sm d-flex flex-grow-1 flex-md-grow-0 justify-content-center" style="background:#ecfdf5; color:#059669; padding:8px 14px; border-radius:10px; font-weight:700; font-size:0.8rem; border:1px solid #d1fae5; align-items:center; gap:6px; height:42px;">
                                            <i class="fas fa-user-check" style="font-size:0.9rem; opacity:0.7;"></i>
                                            <span>PRESENT: <asp:Label ID="lblPresentCount" runat="server">0</asp:Label></span>
                                        </div>

                                        <div class="summary-pill shadow-sm d-flex flex-grow-1 flex-md-grow-0 justify-content-center" style="background:#fef2f2; color:#dc2626; padding:8px 14px; border-radius:10px; font-weight:700; font-size:0.8rem; border:1px solid #fee2e2; align-items:center; gap:6px; height:42px;">
                                            <i class="fas fa-user-times" style="font-size:0.9rem; opacity:0.7;"></i>
                                            <span>ABSENT: <asp:Label ID="lblAbsentCount" runat="server">0</asp:Label></span>
                                        </div>

                                        <div class="calendar-nav d-flex align-items-center shadow-sm rounded-3 bg-white border h-100 flex-grow-1 flex-md-grow-0 justify-content-center" style="height: 42px !important;">
                                            <asp:LinkButton ID="btnPrevMonth" runat="server" CommandName="ChangeMonth" CommandArgument="-1" CssClass="nav-btn p-2 border-0 bg-transparent text-muted">
                                                <i class="fas fa-chevron-left"></i>
                                            </asp:LinkButton>
                                            <asp:LinkButton ID="btnNextMonth" runat="server" CommandName="ChangeMonth" CommandArgument="1" CssClass="nav-btn p-2 border-0 bg-transparent text-muted">
                                                <i class="fas fa-chevron-right"></i>
                                            </asp:LinkButton>
                                        </div>

                                        <div class="action-buttons d-flex gap-2 flex-grow-1 flex-md-grow-0">
                                            <asp:LinkButton ID="btnDownload" runat="server" CssClass="action-btn d-flex align-items-center justify-content-center gap-2 shadow-sm flex-grow-1" style="background:linear-gradient(135deg,#10b981,#059669); color:white; padding:8px 18px; border-radius:10px; font-weight:700; font-size:0.85rem; text-decoration:none; border:none; letter-spacing:0.5px; height:42px;" OnClientClick="window.isDownload = true;">
                                                <i class="fas fa-download"></i> <span>DOWNLOAD</span>
                                            </asp:LinkButton>

                                            <asp:LinkButton ID="btnOpenImportModal" runat="server" OnClick="btnOpenImportModal_Click" CssClass="action-btn d-flex align-items-center justify-content-center gap-2 shadow-sm flex-grow-1" style="background:linear-gradient(135deg,#f97316,#ea580c); color:white; padding:8px 18px; border-radius:10px; font-weight:700; font-size:0.85rem; text-decoration:none; border:none; letter-spacing:0.5px; height:42px;">
                                                <i class="fas fa-file-import"></i> <span>IMPORT</span>
                                            </asp:LinkButton>

                                            <asp:FileUpload ID="fileUploadCsv" runat="server" style="display:none;" onchange="document.getElementById('btnUploadSubmit').click();" ClientIDMode="Static" accept=".csv" />
                                        </div>
                                    </div>
                                    <asp:Button ID="btnUploadSubmit" runat="server" OnClick="btnUploadSubmit_Click" style="display:none;" ClientIDMode="Static" />
                                </div>
                            </div>

                            <div class="scroll-hint d-md-none text-center mb-2 animate-pulse"
                                style="font-size: 0.7rem; color: #94a3b8; font-weight: 600;">
                                <i class="fas fa-arrows-left-right me-1"></i> Swipe left or right to view more days
                            </div>

                            <div class="attendance-card shadow-sm border rounded-4 bg-white">
                                <div class="legend-section d-flex flex-wrap gap-2 gap-md-4 p-3 border-bottom bg-light align-items-center justify-content-center">
                                    <div class="legend-item d-flex align-items-center gap-2 small fw-bold text-muted">
                                        <div class="legend-box shadow-sm" style="background:#28A7451a; border:1px solid #28A7454d;"></div>
                                        <span style="color:#28A745;">Present</span>
                                    </div>
                                    <div class="legend-item d-flex align-items-center gap-2 small fw-bold text-muted">
                                        <div class="legend-box shadow-sm" style="background:#DC35451a; border:1px solid #DC35454d;"></div>
                                        <span style="color:#DC3545;">Absent</span>
                                    </div>
                                    <div class="legend-item d-flex align-items-center gap-2 small fw-bold text-muted">
                                        <div class="legend-box shadow-sm" style="background:#FD7E141a; border:1px solid #FD7E144d;"></div>
                                        <span style="color:#FD7E14;">Leave</span>
                                    </div>
                                    <div class="legend-item d-flex align-items-center gap-2 small fw-bold text-muted">
                                        <div class="legend-box shadow-sm" style="background:#007BFF1a; border:1px solid #007BFF4d;"></div>
                                        <span style="color:#007BFF;">On Duty</span>
                                    </div>
                                    <div class="legend-item d-flex align-items-center gap-2 small fw-bold text-muted">
                                        <div class="legend-box shadow-sm" style="background:#FFC1071a; border:1px solid #FFC1074d;"></div>
                                        <span style="color:#FFC107;">Half Day</span>
                                    </div>
                                    <div class="legend-item d-flex align-items-center gap-2 small fw-bold text-muted">
                                        <div class="legend-box shadow-sm" style="background:#6F42C11a; border:1px solid #6F42C14d;"></div>
                                        <span style="color:#6F42C1;">WFH</span>
                                    </div>
                                    <div class="legend-item d-flex align-items-center gap-2 small fw-bold text-muted">
                                        <div class="legend-box shadow-sm" style="background:#00B8D41a; border:1px solid #00B8D44d;"></div>
                                        <span style="color:#00B8D4;">Permission</span>
                                    </div>
                                    <div class="legend-item d-flex align-items-center gap-2 small fw-bold text-muted">
                                        <div class="legend-box shadow-sm" style="background:#17A2B81a; border:1px solid #17A2B84d;"></div>
                                        <span style="color:#17A2B8;">CL</span>
                                    </div>
                                    <div class="legend-item d-flex align-items-center gap-2 small fw-bold text-muted">
                                        <div class="legend-box shadow-sm" style="background:#6C757D1a; border:1px solid #6C757D4d;"></div>
                                        <span style="color:#6C757D;">CompOff</span>
                                    </div>
                                </div>
                                <div class="table-container p-0">
                                    <table id="attendanceTable" class="table">
                                        <thead>
                                            <tr id="tableHeadRow" runat="server">
                                                <th>Employee</th>
                                                <th id="thDay1" runat="server">1</th>
                                                <th id="thDay2" runat="server">2</th>
                                                <th id="thDay3" runat="server">3</th>
                                                <th id="thDay4" runat="server">4</th>
                                                <th id="thDay5" runat="server">5</th>
                                                <th id="thDay6" runat="server">6</th>
                                                <th id="thDay7" runat="server">7</th>
                                                <th id="thDay8" runat="server">8</th>
                                                <th id="thDay9" runat="server">9</th>
                                                <th id="thDay10" runat="server">10</th>
                                                <th id="thDay11" runat="server">11</th>
                                                <th id="thDay12" runat="server">12</th>
                                                <th id="thDay13" runat="server">13</th>
                                                <th id="thDay14" runat="server">14</th>
                                                <th id="thDay15" runat="server">15</th>
                                                <th id="thDay16" runat="server">16</th>
                                                <th id="thDay17" runat="server">17</th>
                                                <th id="thDay18" runat="server">18</th>
                                                <th id="thDay19" runat="server">19</th>
                                                <th id="thDay20" runat="server">20</th>
                                                <th id="thDay21" runat="server">21</th>
                                                <th id="thDay22" runat="server">22</th>
                                                <th id="thDay23" runat="server">23</th>
                                                <th id="thDay24" runat="server">24</th>
                                                <th id="thDay25" runat="server">25</th>
                                                <th id="thDay26" runat="server">26</th>
                                                <th id="thDay27" runat="server">27</th>
                                                <th id="thDay28" runat="server">28</th>
                                                <th id="thDay29" runat="server">29</th>
                                                <th id="thDay30" runat="server">30</th>
                                                <th id="thDay31" runat="server">31</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tableBody">
                                            <asp:Repeater ID="rptEmployees" runat="server">
                                                <ItemTemplate>
                                                    <tr class="emp-row" data-name='<%# Eval("Name") %>'
                                                        data-empid='<%# Eval("Id") %>'>
                                                        <td>
                                                            <div class="emp-cell">
                                                                <div class="emp-avatar <%# Eval(" AvatarCssClass") %>"
                                                                    style="overflow:hidden;">
                                                                    <%# GetAvatarHtml(Eval("PhotoPath"),
                                                                        Eval("Initials")) %>
                                                                </div>
                                                                <div class="emp-info">
                                                                    <div class="name">
                                                                        <%# Eval("Name") %>
                                                                    </div>
                                                                    <div class="role">
                                                                        <%# Eval("Role") %>
                                                                    </div>
                                                                    <div class="joining-date"
                                                                        style="font-size: 0.65rem; color: #94a3b8; font-weight: 600; margin-top: 2px;">
                                                                        <i class="fas fa-calendar-alt"
                                                                            style="margin-right: 4px; font-size: 0.6rem;"></i>
                                                                        Joined: <%# Eval("JoinedDate") %>
                                                                    </div>
                                                                    <div class="shift-time"
                                                                        style="font-size: 0.65rem; color: #6366f1; font-weight: 700; margin-top: 2px;">
                                                                        <i class="fas fa-clock"
                                                                            style="margin-right: 4px; font-size: 0.6rem;"></i>
                                                                        Shift: <%# GetShiftTime(Eval("Shift")) %>
                                                                    </div>
                                                                    <%-- WFH Checkbox --%>
                                                                    <label class="wfh-checkbox-wrap" onclick="event.stopPropagation();" title="Enable Work From Home mode for this employee">
                                                                        <input type="checkbox" class="wfh-toggle"
                                                                            data-empid='<%# Eval("Id") %>'
                                                                            <%# GetWFHCheckedAttr(Eval("Id")) %>
                                                                            onchange="handleWFHCheckbox(this)"
                                                                            autocomplete="off" />
                                                                        <span><i class="fas fa-home" style="margin-right:2px;"></i>WFH</span>
                                                                    </label>
                                                                </div>
                                                            </div>
                                                        </td>
                                                        <td id="tdDay1" runat="server">
                                                            <asp:LinkButton ID="btnDay1" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 1) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";1" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 1) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay2" runat="server">
                                                            <asp:LinkButton ID="btnDay2" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 2) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";2" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 2) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay3" runat="server">
                                                            <asp:LinkButton ID="btnDay3" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 3) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";3" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 3) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay4" runat="server">
                                                            <asp:LinkButton ID="btnDay4" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 4) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";4" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 4) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay5" runat="server">
                                                            <asp:LinkButton ID="btnDay5" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 5) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";5" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 5) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay6" runat="server">
                                                            <asp:LinkButton ID="btnDay6" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 6) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";6" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 6) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay7" runat="server">
                                                            <asp:LinkButton ID="btnDay7" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 7) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";7" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 7) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay8" runat="server">
                                                            <asp:LinkButton ID="btnDay8" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 8) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";8" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 8) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay9" runat="server">
                                                            <asp:LinkButton ID="btnDay9" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 9) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";9" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 9) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay10" runat="server">
                                                            <asp:LinkButton ID="btnDay10" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 10) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";10" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 10) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay11" runat="server">
                                                            <asp:LinkButton ID="btnDay11" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 11) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";11" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 11) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay12" runat="server">
                                                            <asp:LinkButton ID="btnDay12" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 12) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";12" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 12) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay13" runat="server">
                                                            <asp:LinkButton ID="btnDay13" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 13) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";13" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 13) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay14" runat="server">
                                                            <asp:LinkButton ID="btnDay14" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 14) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";14" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 14) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay15" runat="server">
                                                            <asp:LinkButton ID="btnDay15" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 15) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";15" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 15) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay16" runat="server">
                                                            <asp:LinkButton ID="btnDay16" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 16) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";16" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 16) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay17" runat="server">
                                                            <asp:LinkButton ID="btnDay17" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 17) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";17" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 17) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay18" runat="server">
                                                            <asp:LinkButton ID="btnDay18" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 18) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";18" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 18) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay19" runat="server">
                                                            <asp:LinkButton ID="btnDay19" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 19) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";19" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 19) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay20" runat="server">
                                                            <asp:LinkButton ID="btnDay20" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 20) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";20" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 20) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay21" runat="server">
                                                            <asp:LinkButton ID="btnDay21" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 21) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";21" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 21) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay22" runat="server">
                                                            <asp:LinkButton ID="btnDay22" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 22) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";22" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 22) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay23" runat="server">
                                                            <asp:LinkButton ID="btnDay23" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 23) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";23" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 23) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay24" runat="server">
                                                            <asp:LinkButton ID="btnDay24" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 24) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";24" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 24) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay25" runat="server">
                                                            <asp:LinkButton ID="btnDay25" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 25) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";25" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 25) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay26" runat="server">
                                                            <asp:LinkButton ID="btnDay26" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 26) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";26" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 26) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay27" runat="server">
                                                            <asp:LinkButton ID="btnDay27" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 27) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";27" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 27) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay28" runat="server">
                                                            <asp:LinkButton ID="btnDay28" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 28) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";28" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 28) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay29" runat="server">
                                                            <asp:LinkButton ID="btnDay29" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 29) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";29" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 29) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay30" runat="server">
                                                            <asp:LinkButton ID="btnDay30" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 30) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";30" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 30) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td id="tdDay31" runat="server">
                                                            <asp:LinkButton ID="btnDay31" runat="server"
                                                                CssClass='<%# "status-pill " & GetStatusCssClass(Container.DataItem, 31) %>'
                                                                CommandName="OpenModal"
                                                                CommandArgument='<%# Eval("Id") & ";31" %>'
                                                                OnCommand="OpenModal_Command">
                                                                <asp:Literal runat="server"
                                                                    Text='<%# GetCellDisplayText(Container.DataItem, 31) %>'>
                                                                </asp:Literal>
                                                            </asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                        </tbody>
                                    </table>
                                </div> <%-- End of table-container --%>
                            </div> <%-- End of attendance-table-card --%>
                        </div> <%-- End of container-fluid --%>
                    </ContentTemplate>
                </asp:UpdatePanel>

                <script type="text/javascript">
                    function showCustomPopup(message, titleText = "Not Allowed", iconClass = "fas fa-exclamation-circle", iconColor = "#f59e0b") {
                        let popupOverlay = document.createElement('div');
                        popupOverlay.style.position = 'fixed';
                        popupOverlay.style.top = '0';
                        popupOverlay.style.left = '0';
                        popupOverlay.style.width = '100vw';
                        popupOverlay.style.height = '100vh';
                        popupOverlay.style.backgroundColor = 'rgba(15, 23, 42, 0.6)';
                        popupOverlay.style.backdropFilter = 'blur(4px)';
                        popupOverlay.style.display = 'flex';
                        popupOverlay.style.justifyContent = 'center';
                        popupOverlay.style.alignItems = 'center';
                        popupOverlay.style.zIndex = '999999';
                        popupOverlay.style.opacity = '0';
                        popupOverlay.style.transition = 'opacity 0.3s ease';

                        let popupBox = document.createElement('div');
                        popupBox.style.backgroundColor = '#fff';
                        popupBox.style.padding = '30px 20px';
                        popupBox.style.borderRadius = '20px';
                        popupBox.style.textAlign = 'center';
                        popupBox.style.boxShadow = '0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04)';
                        popupBox.style.maxWidth = '360px';
                        popupBox.style.width = '90%';
                        popupBox.style.transform = 'scale(0.9)';
                        popupBox.style.transition = 'transform 0.3s cubic-bezier(0.34, 1.56, 0.64, 1)';

                        let icon = document.createElement('i');
                        icon.className = iconClass;
                        icon.style.fontSize = '3.5rem';
                        icon.style.color = iconColor;
                        icon.style.marginBottom = '15px';
                        icon.style.display = 'block';

                        let title = document.createElement('h3');
                        title.innerText = titleText;
                        title.style.margin = '0 0 12px 0';
                        title.style.color = '#1e293b';
                        title.style.fontSize = '1.25rem';
                        title.style.fontWeight = '800';

                        let msg = document.createElement('p');
                        msg.innerText = message;
                        msg.style.color = '#64748b';
                        msg.style.fontSize = '0.95rem';
                        msg.style.lineHeight = '1.5';
                        msg.style.margin = '0 0 25px 0';

                        let btn = document.createElement('button');
                        btn.innerText = 'Got it';
                        btn.style.backgroundColor = '#4f46e5';
                        btn.style.color = '#fff';
                        btn.style.border = 'none';
                        btn.style.padding = '12px 30px';
                        btn.style.borderRadius = '12px';
                        btn.style.fontWeight = '700';
                        btn.style.fontSize = '1rem';
                        btn.style.cursor = 'pointer';
                        btn.style.transition = 'background-color 0.2s';
                        btn.onmouseover = function () { btn.style.backgroundColor = '#4338ca'; };
                        btn.onmouseout = function () { btn.style.backgroundColor = '#4f46e5'; };

                        btn.onclick = function () {
                            popupOverlay.style.opacity = '0';
                            popupBox.style.transform = 'scale(0.9)';
                            setTimeout(() => {
                                if (popupOverlay.parentNode) {
                                    document.body.removeChild(popupOverlay);
                                }
                            }, 300);
                        };

                        popupBox.appendChild(icon);
                        popupBox.appendChild(title);
                        popupBox.appendChild(msg);
                        popupBox.appendChild(btn);
                        popupOverlay.appendChild(popupBox);
                        document.body.appendChild(popupOverlay);

                        setTimeout(() => {
                            popupOverlay.style.opacity = '1';
                            popupBox.style.transform = 'scale(1)';
                        }, 10);
                    }
                </script>
    </asp:Content>

