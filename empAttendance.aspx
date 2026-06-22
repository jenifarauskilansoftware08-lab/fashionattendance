<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empAttendance.aspx.vb"
    Inherits="AttendanceHRSoftware.empAttendance" MasterPageFile="~/Site.Master" EnableEventValidation="false" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/Attendance.css?v=4">
        <!-- Flatpickr for dd/mm/yyyy date pickers -->
                <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        <style>
            :root {
                --primary: #1e293b;
                --accent: #d97706;
                /* Upload CSV Orange */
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

            @media screen and (max-width: 480px) {
                .flatpickr-calendar {
                    width: 280px !important;
                    left: 50% !important;
                    margin-left: -140px !important;
                    /* Half of 280px to center */
                    font-size: 13px !important;
                    box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1) !important;
                }

                .flatpickr-days {
                    width: 280px !important;
                }

                .dayContainer {
                    width: 280px !important;
                    min-width: 280px !important;
                    max-width: 280px !important;
                }

                .flatpickr-day {
                    max-width: 40px !important;
                    /* Slightly more room */
                    height: 38px !important;
                    line-height: 38px !important;
                    font-size: 0.85rem !important;
                }

                .flatpickr-innerContainer {
                    width: 280px !important;
                }

                .flatpickr-rContainer {
                    width: 280px !important;
                }

                .flatpickr-weekday {
                    font-size: 11px !important;
                }
            }

            /* Better Date/Time Input Focus and hide native icons */
            input[type="date"]::-webkit-inner-spin-button,
            input[type="date"]::-webkit-clear-button,
            input[type="date"]::-webkit-calendar-picker-indicator,
            input[type="time"]::-webkit-inner-spin-button,
            input[type="time"]::-webkit-clear-button,
            input[type="time"]::-webkit-calendar-picker-indicator {
                display: none;
                -webkit-appearance: none;
            }

            body {
                background-color: var(--bg-main);
                color: var(--text-main);
                font-family: 'Outfit', 'Inter', sans-serif;
            }

            .attendance-container {
                padding: 30px;
                max-width: 1600px;
                margin: 0 auto;
            }

            /* Header Section */
            .header-flex {
                display: grid;
                grid-template-columns: 1fr auto 1fr;
                align-items: center;
                margin-bottom: 25px;
            }

            .header-flex .header-actions {
                grid-column: 3;
                justify-self: end;
            }

            .header-flex .month-nav-container {
                grid-column: 2;
                display: flex;
                align-items: center;
                gap: 15px;
            }

            .month-display {
                font-size: 2.4rem;
                font-weight: 800;
                color: #1e293b;
                letter-spacing: -1px;
                min-width: 280px;
                text-align: center;
            }

            /* Dashboard Style Header */
            .content-header {
                display: flex;
                justify-content: space-between;
                align-items: flex-end;
                margin-bottom: 24px;
            }

            .dashboard-title h1 {
                font-size: 1.75rem;
                margin-bottom: 4px;
            }

            .dashboard-title p {
                color: var(--text-muted);
                margin-bottom: 0;
            }

            .date-display {
                background: #fef3c7;
                color: #d97706;
                padding: 8px 16px;
                border-radius: 10px;
                font-weight: 600;
                font-size: 0.9rem;
                white-space: nowrap;
                box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
            }

            @media (max-width: 768px) {
                .content-header {
                    flex-direction: column !important;
                    align-items: flex-start !important;
                    gap: 15px !important;
                }

                .header-actions {
                    width: 100% !important;
                    flex-direction: column !important;
                    align-items: stretch !important;
                }

                .date-display {
                    width: 100% !important;
                    justify-content: center !important;
                    text-align: center !important;
                }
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

                .mle-title {
                    font-size: 1.4rem !important;
                }

                .mle-desc {
                    font-size: 0.9rem !important;
                }

                .mle-readonly-input,
                .mle-input,
                .mle-select {
                    font-size: 0.85rem !important;
                }

                .mle-form-title {
                    font-size: 1.2rem !important;
                }

                .req-type-pill {
                    font-size: 0.75rem !important;
                    padding: 8px 10px !important;
                }
            }

            .header-actions {
                display: flex;
                gap: 12px;
                align-items: center;
            }

            .nav-btn {
                width: 42px;
                height: 42px;
                display: flex;
                align-items: center;
                justify-content: center;
                background: white;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                color: var(--text-muted);
                cursor: pointer;
                transition: all 0.2s;
                text-decoration: none;
            }

            .nav-btn:hover {
                border-color: var(--success);
                color: var(--success);
                transform: translateY(-1px);
            }

            .btn-action {
                height: 42px;
                padding: 0 20px;
                border-radius: 12px;
                font-weight: 700;
                font-size: 0.9rem;
                display: flex;
                align-items: center;
                gap: 8px;
                cursor: pointer;
                transition: all 0.2s;
                border: 1px solid transparent;
                text-decoration: none;
                text-transform: uppercase;
                letter-spacing: 0.5px;
            }

            .btn-download {
                background: white;
                border: 1px solid var(--border-color);
                color: #475569;
            }

            .btn-download:hover {
                background: #f1f5f9;
                border-color: #cbd5e1;
            }

            .btn-upload {
                background: #d97706;
                /* Matches the image orange */
                color: white;
                box-shadow: 0 4px 12px rgba(217, 119, 6, 0.2);
            }

            .btn-upload:hover {
                background: #b45309;
                transform: translateY(-1px);
            }

            .btn-apply {
                background: #6366f1;
                /* Professional Indigo */
                color: white !important;
                box-shadow: 0 4px 12px rgba(99, 102, 241, 0.2);
            }

            .btn-apply:hover {
                background: #4f46e5;
                transform: translateY(-1px);
                box-shadow: 0 6px 15px rgba(99, 102, 241, 0.3);
            }

            /* Bootstrap custom colour helpers */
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

            .btn-primary-orange {
                background: #d97706;
                border-color: #d97706;
                box-shadow: 0 4px 12px rgba(217, 119, 6, 0.2);
            }

            .btn-primary-orange:hover {
                background: #b45309;
                border-color: #b45309;
                transform: translateY(-1px);
            }

            .btn-teal {
                background: #0d9488;
                border-color: #0d9488;
                color: white !important;
                box-shadow: 0 4px 12px rgba(13, 148, 136, 0.2);
            }

            .btn-teal:hover {
                background: #0f766e;
                border-color: #0f766e;
                transform: translateY(-1px);
            }

            /* â”€â”€ Missed Log Entry Popup â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€ */
            .mle-overlay {
                position: fixed;
                inset: 0;
                background: rgba(15, 23, 42, 0.72);
                backdrop-filter: blur(6px);
                display: flex;
                align-items: flex-start;
                /* Start from top to allow scroll */
                justify-content: center;
                z-index: 99999;
                overflow-y: auto;
                /* Enable scrolling on the overlay */
                padding: 40px 0;
            }

            .mle-card {
                background: #fff;
                border-radius: 32px;
                padding: 48px 40px;
                max-width: 520px;
                width: calc(100% - 32px);
                box-shadow: 0 40px 80px rgba(0, 0, 0, 0.15);
                text-align: center;
                animation: mle-pop 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275) both;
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

            .mle-icon {
                width: 86px;
                height: 86px;
                background: #fff3c4;
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                margin: 0 auto 32px;
                font-size: 2.2rem;
                color: #d97706;
            }

            .mle-title {
                font-size: 1.8rem;
                font-weight: 800;
                color: #1e293b;
                margin-bottom: 12px;
                letter-spacing: -0.5px;
            }

            .mle-desc {
                font-size: 1.05rem;
                color: #64748b;
                line-height: 1.5;
                margin-bottom: 32px;
            }

            .mle-desc strong {
                color: #ef4444;
                display: block;
                margin-bottom: 8px;
                font-weight: 700;
            }

            .mle-prev-info {
                background: #fffbeb;
                border: 1.5px solid #fef3c7;
                border-radius: 16px;
                padding: 16px 20px;
                margin-bottom: 32px;
                font-size: 1rem;
                color: #92400e;
                display: flex;
                align-items: center;
                gap: 15px;
                text-align: left;
            }

            .mle-prev-info i {
                font-size: 1.5rem;
                color: #92400e;
            }

            .mle-btn-entry {
                display: inline-flex;
                align-items: center;
                gap: 12px;
                background: #ed8936;
                color: #fff !important;
                border: none;
                border-radius: 16px;
                padding: 18px 32px;
                font-size: 1.1rem;
                font-weight: 800;
                cursor: pointer;
                width: 100%;
                justify-content: center;
                transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
                box-shadow: 0 10px 25px rgba(237, 137, 54, 0.3);
                text-decoration: none;
            }

            .mle-btn-entry:hover {
                background: #dd6b20;
                transform: translateY(-2px);
                box-shadow: 0 15px 35px rgba(237, 137, 54, 0.45);
            }

            /* Second panel â€” the fill form */
            .mle-form-panel {
                display: none;
                text-align: left;
                animation: mle-pop 0.3s ease both;
            }

            .mle-form-panel.show {
                display: block;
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

            .mle-field label {
                display: block;
                font-size: 0.82rem;
                font-weight: 700;
                color: #374151;
                margin-bottom: 6px;
                text-transform: uppercase;
                letter-spacing: 0.04em;
            }

            .mle-field {
                margin-bottom: 18px;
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
                color: #fff;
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
            }

            .mle-readonly-input {
                width: 100%;
                padding: 12px 15px;
                border: 1.5px solid #e2e8f0;
                border-radius: 12px;
                font-size: 0.95rem;
                font-weight: 700;
                color: #475569;
                background: #f8fafc;
                cursor: default;
                box-shadow: inset 0 2px 4px rgba(0, 0, 0, 0.02);
                border-left: 4px solid #6366f1;
                /* Accent borderline for info fields */
            }

            .mle-readonly-input:focus {
                outline: none;
                border-color: #cbd5e1;
            }

            .mle-btn-send:hover {
                background: linear-gradient(135deg, #059669, #047857);
                transform: translateY(-2px);
                box-shadow: 0 10px 26px rgba(16, 185, 129, 0.35);
            }

            .mle-back-link {
                display: block;
                text-align: center;
                margin-top: 14px;
                font-size: 0.82rem;
                color: #94a3b8;
                cursor: pointer;
                text-decoration: underline;
            }

            .mle-back-link:hover {
                color: #64748b;
            }

            /* Success tick */
            .mle-success {
                text-align: center;
                display: none;
                animation: mle-pop 0.3s ease both;
            }

            /* Add Reason Button & Input Row */
            .reason-add-row {
                display: flex;
                gap: 10px;
                margin-bottom: 12px;
                background: #f8fafc;
                padding: 10px;
                border-radius: 12px;
                border: 1px dashed #cbd5e1;
            }

            .btn-add-reason {
                background: linear-gradient(135deg, #6366f1, #4f46e5);
                color: white;
                border: none;
                border-radius: 10px;
                width: 42px;
                height: 42px;
                display: flex;
                align-items: center;
                justify-content: center;
                cursor: pointer;
                transition: all 0.2s ease;
                flex-shrink: 0;
                box-shadow: 0 4px 10px rgba(99, 102, 241, 0.2);
            }

            .btn-add-reason:hover {
                background: #4338ca;
                transform: scale(1.05);
                box-shadow: 0 6px 15px rgba(99, 102, 241, 0.3);
            }

            .btn-add-reason i {
                font-size: 1.1rem;
            }

            /* Custom dropdown styling for Permission Reason */
            .mle-select-with-add {
                border-top-left-radius: 0;
                border-top-right-radius: 0;
            }

            .perm-reason-header {
                font-size: 0.7rem;
                font-weight: 800;
                color: #94a3b8;
                text-transform: uppercase;
                letter-spacing: 0.1em;
                margin-bottom: 6px;
                margin-top: 4px;
                display: block;
            }

            .mle-success.show {
                display: block;
            }

            .mle-tick {
                font-size: 3.5rem;
                color: #10b981;
                margin-bottom: 14px;
            }

            .mle-success-title {
                font-size: 1.2rem;
                font-weight: 800;
                color: #1e293b;
                margin-bottom: 8px;
            }

            .mle-success-sub {
                font-size: 0.88rem;
                color: #64748b;
            }

            /* Permission Type Pills */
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

            /* Employee Info Bar */
            .emp-info-bar {
                background: white;
                padding: 15px 25px;
                border-radius: 16px;
                border: 1px solid var(--border-color);
                display: flex;
                align-items: center;
                gap: 20px;
                margin-bottom: 25px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            }

            .emp-profile-avatar {
                width: 54px;
                height: 54px;
                border-radius: 14px;
                background: #f1f5f9;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.4rem;
                font-weight: 700;
                color: #1e293b;
                border: 2px solid #e2e8f0;
            }

            .emp-details {
                display: flex;
                flex-direction: column;
                gap: 4px;
            }

            .emp-name {
                font-size: 1.1rem;
                font-weight: 700;
                color: #0f172a;
            }

            .emp-meta {
                display: flex;
                gap: 15px;
                font-size: 0.8rem;
                color: #64748b;
                font-weight: 500;
            }

            .emp-meta i {
                color: var(--accent);
                margin-right: 4px;
            }

            /* Legend Section */
            .legend-bar {
                background: white;
                padding: 15px 30px;
                border-radius: 16px 16px 0 0;
                border: 1px solid var(--border-color);
                border-bottom: none;
                display: flex;
                gap: 15px;
                align-items: center;
                flex-wrap: wrap;
                justify-content: center;
            }

            .legend-item {
                display: flex;
                align-items: center;
                gap: 10px;
                font-size: 0.85rem;
                font-weight: 600;
                color: var(--text-muted);
            }

            .legend-color {
                width: 18px;
                height: 18px;
                border-radius: 6px;
                border: 1px solid transparent;
            }

            .l-present {
                background: #28A7451a;
                border-color: #28A7454d;
            }

            .l-absent {
                background: #DC35451a;
                border-color: #DC35454d;
            }

            .l-leave {
                background: #FD7E141a;
                border-color: #FD7E144d;
            }

            .l-onduty {
                background: #007BFF1a;
                border-color: #007BFF4d;
            }

            .l-halfday {
                background: #FFC1071a;
                border-color: #FFC1074d;
            }

            .l-permission {
                background: #00B8D41a;
                border-color: #00B8D44d;
            }

            .l-holiday {
                background: #f5f3ff;
                border-color: #8b5cf6;
            }

            /* Calendar Grid Layout */
            .calendar-grid {
                display: grid;
                grid-template-columns: repeat(7, 1fr);
                border: 1px solid var(--border-color);
                background: white;
                width: 100%;
                /* Remove overflow:hidden to allow scroll wrapper to work */
            }

            .cal-day-header {
                padding: 15px;
                text-align: center;
                background: #f8fafc;
                border-bottom: 2px solid #e2e8f0;
                font-weight: 800;
                font-size: 0.8rem;
                color: #64748b;
                text-transform: uppercase;
            }

            .cal-day-box {
                min-height: 120px;
                padding: 10px;
                border-right: 1px solid #f1f5f9;
                border-bottom: 1px solid #f1f5f9;
                position: relative;
                transition: all 0.2s;
                text-decoration: none;
                display: flex;
                flex-direction: column;
                gap: 8px;
            }

            .cal-day-box:nth-child(7n) {
                border-right: none;
            }

            .cal-day-box:hover {
                background: #f8fafc;
                z-index: 5;
                box-shadow: inset 0 0 0 2px var(--success);
            }

            .cal-date-num {
                font-size: 1.1rem;
                font-weight: 800;
                color: #94a3b8;
                margin-bottom: 5px;
            }

            .cal-day-box.not-current {
                background: #fdfdfd;
                opacity: 0.4;
            }

            .cal-status-tag {
                padding: 4px 8px;
                border-radius: 6px;
                font-size: 0.7rem;
                font-weight: 800;
                text-align: center;
                text-transform: uppercase;
            }

            .cal-time-row {
                display: flex;
                flex-direction: row;
                gap: 10px;
                flex-wrap: wrap;
            }

            .cal-time-info {
                font-size: 0.7rem;
                color: #475569;
                white-space: nowrap;
            }

            .cal-time-info b {
                color: #1e293b;
                margin-right: 4px;
            }

            /* Day Cell Colors */
            .box-present {
                background: #28A7451a !important;
                border: 1.5px solid #28A7454d !important;
            }

            .box-absent {
                background: #DC35451a !important;
                border: 1.5px solid #DC35454d !important;
            }

            .box-leave {
                background: #FD7E141a !important;
                border: 1.5px solid #FD7E144d !important;
            }

            .box-onduty {
                background: #007BFF1a !important;
                border: 1.5px solid #007BFF4d !important;
            }

            .box-halfday {
                background: #FFC1071a !important;
                border: 1.5px solid #FFC1074d !important;
            }

            .box-wfh {
                background: #6F42C11a !important;
                border: 1.5px solid #6F42C14d !important;
            }

            .box-cl {
                background: #17A2B81a !important;
                border: 1.5px solid #17A2B84d !important;
            }

            .box-missedlog {
                background: #fff7ed !important;
                border: 1.5px solid #f97316 !important;
            }

            .box-permission {
                background: #00B8D41a !important;
                border: 1.5px solid #00B8D44d !important;
            }

            .box-holiday {
                background: #f5f3ff !important;
                border: 1.5px solid #8b5cf6 !important;
            }

            .box-compoff {
                background: #6C757D1a !important;
                border: 1.5px solid #6C757D4d !important;
            }

            .box-na {
                background: #f1f5f9 !important;
                border: 1.5px solid #e2e8f0 !important;
            }

            .text-present {
                color: #28A745;
            }

            .text-absent {
                color: #DC3545;
            }

            .text-leave {
                color: #FD7E14;
            }

            .text-onduty {
                color: #007BFF;
            }

            .text-halfday {
                color: #FFC107;
            }

            .text-missedlog {
                color: #c2410c;
            }

            .text-wfh {
                color: #6F42C1;
            }

            .text-permission {
                color: #00B8D4;
            }

            .text-cl {
                color: #17A2B8;
            }

            .text-holiday {
                color: #6d28d9;
            }

            .text-compoff {
                color: #6C757D;
            }

            .text-na {
                color: #94a3b8;
            }

            .cal-day-box.is-today {
                background: #fff9f5;
                box-shadow: inset 0 0 0 2px var(--accent);
            }

            .cal-day-box.is-today .cal-date-num {
                color: var(--accent);
            }

            /* Today Blink Animation for Mobile */
            @keyframes todayBlink {
                0% {
                    box-shadow: inset 0 0 0 2px var(--accent);
                    transform: scale(1);
                }

                50% {
                    box-shadow: inset 0 0 0 3px #d97706, 0 0 15px rgba(217, 119, 6, 0.4);
                    transform: scale(1.02);
                }

                100% {
                    box-shadow: inset 0 0 0 2px var(--accent);
                    transform: scale(1);
                }
            }

            .is-today-mobile-blink {
                animation: todayBlink 2s infinite ease-in-out;
                z-index: 10;
                position: relative;
            }

            @media (max-width: 1024px) {
                .cal-day-box {
                    min-height: 100px;
                    padding: 8px;
                }

                .cal-date-num {
                    font-size: 0.9rem;
                }
            }

            @media (max-width: 768px) {
                .attendance-container {
                    padding: 15px;
                }

                .header-flex {
                    display: flex;
                    flex-direction: column;
                    gap: 15px;
                    text-align: center;
                }

                .month-display {
                    font-size: 1.8rem;
                    min-width: unset;
                }

                .emp-info-bar {
                    flex-direction: column;
                    padding: 20px;
                    text-align: center;
                    gap: 12px;
                }

                .emp-meta {
                    flex-wrap: wrap;
                    justify-content: center;
                    gap: 10px;
                }

                .legend-bar {
                    padding: 15px;
                    gap: 10px;
                }

                .legend-item {
                    font-size: 0.75rem;
                }

                .cal-day-box {
                    min-height: 90px;
                    padding: 8px;
                    gap: 6px;
                }

                .calendar-grid {
                    min-width: 900px;
                    /* Enable horizontal scroll on mobile */
                }

                .cal-date-num {
                    font-size: 1.1rem;
                    font-weight: 800;
                    margin-bottom: 4px;
                }

                .cal-status-tag {
                    display: block;
                    /* Show status words on mobile */
                }

                .cal-time-row {
                    flex-direction: column;
                    gap: 3px;
                }

                .cal-time-info {
                    font-size: 0.65rem;
                    line-height: 1.3;
                }

                .cal-time-info b {
                    display: inline;
                    /* Show IN/OUT/LUNCH labels on mobile */
                    font-size: 0.6rem;
                    color: #64748b;
                }

                .mle-card {
                    padding: 30px 20px;
                    width: calc(100% - 20px);
                }

                .mle-prev-info {
                    flex-direction: column;
                    text-align: center;
                    gap: 12px;
                }
            }

            /* Camera and Modal UI Adjustments */
            .camera-section {
                background: white;
                border-radius: 12px;
                border: 1px solid var(--border-color);
                padding: 15px;
                margin-bottom: 20px;
            }

            #webcam {
                width: 100%;
                border-radius: 8px;
                transform: scaleX(-1);
                background: #000;
                height: 240px;
            }

            /* Avatar Colors for Initials */
            .emp-avatar-default {
                background: #f1f5f9;
                color: #64748b;
            }

            /* Custom avatar colors to match image */
            .emp-avatar-D {
                background: #f1f5f9;
                color: #1e293b;
                border: 2px solid #e2e8f0;
            }

            @media (max-width: 991px) {
                .modal-overlay.show {
                    padding: 0 !important;
                    background: #ffffff !important;
                    align-items: stretch !important;
                    position: fixed !important;
                    top: 0 !important;
                    left: 0 !important;
                    width: 100vw !important;
                    height: 100vh !important;
                    z-index: 100000 !important;
                }

                .modal-content {
                    width: 100vw !important;
                    height: 100vh !important;
                    margin: 0 !important;
                    border-radius: 0 !important;
                    box-shadow: none !important;
                    max-width: none !important;
                    display: flex !important;
                    flex-direction: column !important;
                }

                .modal-header {
                    padding: 10px !important;
                    border-bottom: 1px solid #f1f5f9 !important;
                }

                .modal-body {
                    padding: 8px !important;
                    flex: 1 !important;
                    display: flex !important;
                    flex-direction: column !important;
                    justify-content: flex-start !important;
                }

                .video-container {
                    width: calc(100% + 16px) !important;
                    margin: 0 -8px 20px -8px !important;
                    height: 450px !important;
                }

                #webcam {
                    height: 100% !important;
                }

                .camera-controls {
                    display: flex !important;
                    gap: 10px !important;
                    margin-top: 0 !important;
                    padding: 5px 10px !important;
                    background: transparent !important;
                }

                .camera-controls:first-of-type {
                    margin-top: auto !important;
                    padding-top: 15px !important;
                }

                .camera-controls:last-of-type {
                    padding-bottom: 25px !important;
                }

                .btn-capture {
                    padding: 10px 8px !important;
                    font-size: 0.85rem !important;
                    border-radius: 10px !important;
                }

                .modal-title {
                    font-size: 1.2rem !important;
                }

                .modal-subtitle {
                    font-size: 0.8rem !important;
                }

                [id*="btnCloseHeader"] {
                    top: 10px !important;
                    right: 10px !important;
                }

                #webcam,
                #faceOverlay {
                    object-fit: fill !important;
                }
            }

            /* WFH Button Style */
            .status-opt[data-status="wfh"] {
                background: linear-gradient(135deg, #4f46e5, #7c3aed);
                color: white;
                border: none;
            }

            .status-opt[data-status="wfh"].active {
                background: linear-gradient(135deg, #3730a3, #6d28d9) !important;
                box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.35);
            }
        /* ===== Custom Clock Time Picker ===== */
        .clk-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,0.5);z-index:999999;justify-content:center;align-items:center;}
        .clk-overlay.show{display:flex;}
        .clk-picker{background:#fff;border-radius:16px;width:290px;box-shadow:0 8px 32px rgba(0,0,0,0.25);overflow:hidden;font-family:'Outfit','Inter',sans-serif;}
        .clk-header{background:#6366f1;padding:20px 24px 16px;color:#fff;}
        .clk-header-lbl{font-size:0.65rem;font-weight:700;letter-spacing:.1em;opacity:.75;text-transform:uppercase;margin-bottom:6px;}
        .clk-time-row{display:flex;align-items:center;gap:2px;}
        .clk-h,.clk-m{font-size:3.2rem;font-weight:700;cursor:pointer;border-radius:8px;padding:0 6px;line-height:1;}
        .clk-h.on,.clk-m.on{background:rgba(255,255,255,.25);}
        .clk-colon{font-size:2.8rem;font-weight:700;opacity:.8;}
        .clk-ampm{display:flex;flex-direction:column;margin-left:10px;gap:3px;}
        .clk-ampm span{font-size:.8rem;font-weight:700;cursor:pointer;padding:4px 8px;border-radius:6px;opacity:.55;}
        .clk-ampm span.on{opacity:1;background:rgba(255,255,255,.25);}
        .clk-face-wrap{padding:20px;display:flex;justify-content:center;}
        .clk-face{width:220px;height:220px;border-radius:50%;background:#f1f5f9;position:relative;}
        .clk-dot{width:8px;height:8px;background:#6366f1;border-radius:50%;position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);z-index:2;}
        .clk-hand{position:absolute;width:2px;background:#6366f1;bottom:50%;left:50%;transform-origin:bottom center;border-radius:2px 2px 0 0;z-index:1;margin-left:-1px;}
        .clk-hand-tip{position:absolute;width:32px;height:32px;background:#6366f1;border-radius:50%;top:0;left:50%;transform:translate(-50%,-50%);z-index:2;}
        .clk-num{position:absolute;width:34px;height:34px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:.85rem;font-weight:600;color:#1e293b;cursor:pointer;transform:translate(-50%,-50%);transition:background .15s,color .15s;user-select:none;}
        .clk-num:hover{background:#e0e7ff;color:#4338ca;}
        .clk-num.on{background:#6366f1;color:#fff;}
        .clk-btns{display:flex;justify-content:flex-end;padding:8px 16px 16px;gap:8px;}
        .clk-btn{padding:8px 20px;border:none;background:none;font-size:.85rem;font-weight:700;cursor:pointer;border-radius:8px;color:#6366f1;font-family:inherit;}
        .clk-btn:hover{background:#eef2ff;}
        .clk-btn.ok{background:#6366f1;color:#fff;}
        .clk-btn.ok:hover{background:#4f46e5;}

        </style>
        <script type="text/javascript"
            src="https://cdn.jsdelivr.net/npm/@vladmandic/face-api/dist/face-api.min.js"></script>
        <script type="text/javascript">
            let stream = null;
            let pendingTime = null;
            let pendingType = null;
            let pendingSuccess = null;
            let modelsLoaded = false;
            let faceMatcher = null;
            let faceMatched = false;
            let detectionLoopId = null;
            let alertTimeoutId = null; // For managing unique alerts

            // Helper to show placeholder messages
            function showPlaceholder(msg = "Loading...") {
                const placeholder = document.getElementById('cameraPlaceholder');
                if (placeholder) {
                    placeholder.style.display = 'flex';
                    placeholder.style.background = '#1e293b';
                    placeholder.innerHTML = `
                        <div style="text-align:center; padding:20px;">
                            <i class="fas fa-spinner fa-spin" style="font-size:3.5rem; color:#94a3b8; margin-bottom:20px;"></i><br/>
                            <div style="color:#94a3b8; font-size:12px; margin-top:15px; font-family:sans-serif;">${msg}</div>
                        </div>`;
                }
            }

            // Helper to handle camera errors and display appropriate messages
            function handleCameraError(err) {
                const placeholder = document.getElementById('cameraPlaceholder');
                if (!placeholder) return;

                console.error("Camera Init Error:", err.name, err.message);

                let errorTitle = "Camera Error";
                let errorDetails = `Error: ${err.message}`;
                let iconClass = "fas fa-exclamation-triangle";
                let iconColor = "#f87171";

                if (err.name === 'NotAllowedError' || err.name === 'PermissionDeniedError') {
                    errorTitle = "Camera Permission Denied";
                    errorDetails = "Browser la camera access block aagirukku.<br/>Address bar la ðŸ”’ icon â†’ Site Settings â†’ Camera â†’ Allow pannunga.";
                    iconClass = "fas fa-lock";
                    iconColor = "#f59e0b";
                } else if (err.name === 'NotReadableError' || err.name === 'TrackStartError') {
                    errorTitle = "Camera Device in Use";
                    errorDetails = "Another application or tab is already using your camera. Please close other apps and try again.";
                    iconClass = "fas fa-video-slash";
                } else if (err.name === 'NotFoundError') {
                    errorTitle = "No Camera Found";
                    errorDetails = "No camera found on this device. Please check your hardware connection.";
                    iconClass = "fas fa-video-slash";
                }

                placeholder.style.background = '#1e293b';
                placeholder.style.display = 'flex';
                placeholder.innerHTML = `
                    <div style="text-align:center; padding:20px; font-family:sans-serif;">
                        <i class="${iconClass}" style="font-size:3rem; color:${iconColor}; margin-bottom:15px; display:block;"></i>
                        <div style="font-size:1rem; font-weight:800; color:#fff; margin-bottom:8px;">${errorTitle}</div>
                        <div style="font-size:0.78rem; color:#94a3b8; margin-bottom:16px; line-height:1.5;">${errorDetails}</div>
                        <button type="button" onclick="startCamera()"
                            style="background:#10b981; color:white; padding:10px 24px; border:none; border-radius:10px; font-weight:700; cursor:pointer; font-size:0.95rem;">
                            <i class="fas fa-redo"></i> Retry
                        </button>
                    </div>`;
            }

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

                // Trigger animation
                setTimeout(() => {
                    popupOverlay.style.opacity = '1';
                    popupBox.style.transform = 'scale(1)';
                }, 10);
            }


            // Helper for unique alerts
            function showUniqueAlert(message, type = "info") {
                const alertBox = document.getElementById('cameraAlertBox');
                if (!alertBox) return;

                clearTimeout(alertTimeoutId);

                alertBox.innerHTML = `<div class="alert-${type}">${message}</div>`;
                alertBox.style.display = 'block';

                alertTimeoutId = setTimeout(() => {
                    alertBox.style.display = 'none';
                }, 5000);
            }

            async function loadFaceModels() {
                try {
                    const MODEL_URL = 'https://cdn.jsdelivr.net/npm/@vladmandic/face-api/model';
                    showPlaceholder("Loading AI Models...");
                    await Promise.all([
                        faceapi.nets.tinyFaceDetector.loadFromUri(MODEL_URL),
                        faceapi.nets.faceLandmark68TinyNet.loadFromUri(MODEL_URL),
                        faceapi.nets.faceRecognitionNet.loadFromUri(MODEL_URL)
                    ]);
                    modelsLoaded = true;
                    console.log("Face-api models loaded");

                    // Initialize Face Matcher if we have a stored descriptor
                    const hfStoredDesc = document.getElementById('hfStoredFaceDescriptor');
                    let storedDescStr = hfStoredDesc ? hfStoredDesc.value : "";
                    console.log("Checking stored descriptor. Length:", storedDescStr.length);

                    if ((!storedDescStr || storedDescStr.length < 20)) {
                        const hfPhoto = document.getElementById('hfEmpPhotoPath');
                        const photoPath = hfPhoto ? hfPhoto.value : "";
                        if (photoPath) {
                            console.log("Face data missing. Attempting to recover from photo:", photoPath);
                            const img = document.getElementById('imgStoredPhoto');
                            if (img) {
                                faceMatcher = "loading";
                                let imgProcessed = false;
                                const processImg = async () => {
                                    if (imgProcessed) return;
                                    imgProcessed = true;
                                    try {
                                        // Lower scoreThreshold for stored photo face detection (photo may be small or dim)
                                        const detection = await faceapi.detectSingleFace(img, new faceapi.TinyFaceDetectorOptions({ inputSize: 128, scoreThreshold: 0.3 })).withFaceLandmarks(true).withFaceDescriptor();
                                        if (detection) {
                                            console.log("Successfully recovered face data from photo.");
                                            const labeledDescriptor = new faceapi.LabeledFaceDescriptors(
                                                document.getElementById('hfEmployeeName').value || 'Employee',
                                                [detection.descriptor]
                                            );
                                            faceMatcher = new faceapi.FaceMatcher([labeledDescriptor], 0.45);
                                            // Update hidden field so we don't repeat this in current session
                                            hfStoredDesc.value = JSON.stringify(Array.from(detection.descriptor));
                                            // Restart camera now that faceMatcher is ready
                                            const modal = document.getElementById('<%= pnlModalOverlay.ClientID %>');
                                            if (modal && modal.classList.contains('show')) {
                                                startCamera();
                                            }
                                        } else {
                                            faceMatcher = "error";
                                            console.warn("Could not find face in stored photo. Scanning without match verification.");
                                        }
                                    } catch (err) {
                                        faceMatcher = "error";
                                        console.error("Photo Recovery Error:", err);
                                    }
                                };
                                img.onload = processImg;
                                img.onerror = () => {
                                    if (imgProcessed) return;
                                    imgProcessed = true;
                                    faceMatcher = "photo-error";
                                    console.warn("Stored profile photo could not be loaded:", photoPath);
                                };
                                // Removed crossOrigin="anonymous" to allow same-origin local files
                                img.src = photoPath;
                                
                                if (img.complete) {
                                    if (img.naturalWidth === 0) {
                                        if (!imgProcessed) {
                                            imgProcessed = true;
                                            faceMatcher = "photo-error";
                                        }
                                    } else {
                                        processImg();
                                    }
                                }
                            }
                        }
                    } else if (storedDescStr && storedDescStr.length > 20) {
                        try {
                            const descArr = JSON.parse(storedDescStr);
                            const labeledDescriptor = new faceapi.LabeledFaceDescriptors(
                                document.getElementById('hfEmployeeName').value || 'Employee',
                                [new Float32Array(descArr)]
                            );
                            faceMatcher = new faceapi.FaceMatcher([labeledDescriptor], 0.45);
                            console.log("Face Matcher initialized from DB.");
                        } catch (e) {
                            console.error("FaceMatcher Init Error:", e);
                        }
                    }
                    // Only restart camera if modal is active
                    const modal = document.getElementById('<%= pnlModalOverlay.ClientID %>');
                    if (modal && modal.classList.contains('show')) {
                        startCamera();
                    }
                } catch (err) {
                    console.error("Model load failure:", err);
                    showPlaceholder("Error: AI models could not be loaded. Please check your internet connection.");
                }
            }
            loadFaceModels();

            window.onerror = function (msg, url, line) {
                console.error("Global JS Error: " + msg + " at " + line);
                const placeholder = document.getElementById('cameraPlaceholder');
                if (placeholder) {
                    placeholder.style.display = 'flex';
                    placeholder.innerHTML = `<span style="color:#ef4444; font-size:10px;">Error: ${msg}</span>`;
                }
                return false;
            };

            async function startCamera() {
                console.log("startCamera [DESIGN] initiated");
                const video = document.getElementById('webcam');
                const photoPreview = document.getElementById('photoPreview');
                const placeholder = document.getElementById('cameraPlaceholder');
                const inlinePopup = document.getElementById('inlineSuccessPopup');
                const overlay = document.getElementById('faceOverlay');

                if (!video || !placeholder) return;

                if (!modelsLoaded) {
                    loadFaceModels(); // This will trigger startCamera after loading
                    return;
                }

                try {
                    if (inlinePopup) inlinePopup.style.display = 'none';
                    if (photoPreview) photoPreview.style.display = 'none';
                    const matchRes = document.getElementById('faceMatchResult');
                    if (matchRes) matchRes.style.display = 'none';
                    video.style.display = 'block';
                    if (overlay) overlay.style.display = 'block';

                    showPlaceholder("Connecting...");

                    // Stop any current stream
                    if (stream) {
                        console.log("Stopping old stream");
                        stream.getTracks().forEach(t => t.stop());
                        stream = null;
                    }
                    if (detectionLoopId) {
                        cancelAnimationFrame(detectionLoopId);
                        detectionLoopId = null;
                    }

                    if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
                        placeholder.innerHTML = `<div style="color:#f87171; padding:20px; text-align:center;"><b>HTTPS Required</b><br/>Camera is blocked on insecure sites.</div>`;
                        return;
                    }

                    showPlaceholder("Awaiting Permission...");
                    console.log("Requesting GUM...");

                    // Use lower resolution on mobile for faster performance
                    const isMobile = /Mobi|Android|iPhone/i.test(navigator.userAgent);
                    stream = await navigator.mediaDevices.getUserMedia({
                        video: {
                            facingMode: 'user',
                            width:  { ideal: isMobile ? 320 : 640 },
                            height: { ideal: isMobile ? 240 : 480 }
                        }
                    });

                    console.log("Stream granted");
                    showPlaceholder("Starting Video Feed...");
                    video.srcObject = stream;

                    video.onloadedmetadata = async () => {
                        console.log("Metadata ready, attempting play...");
                        try {
                            await video.play();
                            placeholder.style.display = 'none';
                            console.log("Camera playing successfully");

                            if (overlay) {
                                overlay.width = video.videoWidth;
                                overlay.height = video.videoHeight;
                                faceapi.matchDimensions(overlay, { width: video.videoWidth, height: video.videoHeight });
                            }
                            startIdentificationLoop();

                        } catch (e) {
                            console.error("Autoplay fail:", e);
                            showPlaceholder("Click to enable feed");
                        }
                    };

                } catch (err) {
                    handleCameraError(err);
                }
            }

            function showSuccessPopup(empName, time, label) {
                const inlinePopup = document.getElementById('inlineSuccessPopup');
                const nameEl = document.getElementById('inlineSuccessName');
                const timeEl = document.getElementById('inlineSuccessTime');

                if (nameEl) nameEl.innerText = empName;
                if (timeEl) timeEl.innerText = label + ": " + time;

                // Hide video and show popup
                const webcam = document.getElementById('webcam');
                const placeholder = document.getElementById('cameraPlaceholder');
                const overlay = document.getElementById('faceOverlay');
                if (webcam) webcam.style.display = 'none';
                if (placeholder) placeholder.style.display = 'none';
                if (overlay) overlay.style.display = 'none';
                if (inlinePopup) inlinePopup.style.display = 'flex';

                // NOTE: Data is already saved by SetStatus_Click â†’ btnSaveAttendance_Click
                // (triggered via presentBtn.click() in onSuccessfulCapture).
                // We do NOT click btnSaveAttendance again here â€” that would fire a second
                // postback with empty form fields after the UpdatePanel refresh, causing the
                // saved attendance record to be overwritten with blank values.
            }

            function stopCamera() {
                if (stream) {
                    try {
                        stream.getTracks().forEach(track => track.stop());
                    } catch (e) { }
                    stream = null;
                }
                if (detectionLoopId) {
                    clearTimeout(detectionLoopId);
                    detectionLoopId = null;
                }
                const overlay = document.getElementById('faceOverlay');
                if (overlay) {
                    const ctx = overlay.getContext('2d');
                    ctx.clearRect(0, 0, overlay.width, overlay.height);
                    overlay.style.display = 'none';
                }
                const matchResult = document.getElementById('faceMatchResult');
                if (matchResult) matchResult.style.display = 'none';
                faceMatched = false;
            }

            function isFaceMatcherReady() {
                return faceMatcher && typeof faceMatcher.findBestMatch === 'function';
            }

            async function startIdentificationLoop() {
                const video       = document.getElementById('webcam');
                const overlay     = document.getElementById('faceOverlay');
                const matchResult = document.getElementById('faceMatchResult');
                const matchInfo   = document.getElementById('lblMatchInfo');
                const empId       = document.getElementById('hfEmployeeId').value   || 'ID';
                const empName     = document.getElementById('hfEmployeeName').value || 'Employee';

                if (!video || !overlay || !modelsLoaded) return;
                const ctx         = overlay.getContext('2d');
                const displaySize = { width: video.videoWidth, height: video.videoHeight };

                // â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
                //  SHARED STATE  (written by detection loop, read by draw loop)
                // â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
                let lastBox       = null;       // latest confirmed face bounding box
                let lastLabel     = '';
                let lastColor     = '#fbbf24';
                let matchedFrames = 0;
                let missedDetects = 0;
                const CONFIRM_THRESHOLD = 2;    // consecutive detections â†’ GREEN
                const MISS_THRESHOLD    = 10;   // consecutive misses â†’ reset box

                // â”€â”€ No-photo guard helper â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                function showNoPhotoMessage() {
                    if (matchResult && matchInfo) {
                        // If still loading/analyzing, show subtle message, not error
                        if (faceMatcher === "loading") {
                            matchResult.style.display = 'flex';
                            matchResult.style.background = 'rgba(30,41,59,0.85)';
                            matchResult.style.border     = '1.5px solid #64748b';
                            matchInfo.innerText = 'â³ Analyzing Profile Photo...';
                            return;
                        }
                        // Only show the upload message if there's truly no photo
                        if (faceMatcher === null || faceMatcher === undefined) {
                            matchResult.style.display = 'flex';
                            matchResult.style.background = 'rgba(100,116,139,0.95)';
                            matchResult.style.border     = '1.5px solid #94a3b8';
                            matchInfo.innerText = 'ðŸ“· Upload Profile Photo to enable attendance';
                        } else if (faceMatcher === "error") {
                            matchResult.style.display = 'flex';
                            matchResult.style.background = 'rgba(100,116,139,0.95)';
                            matchResult.style.border     = '1.5px solid #94a3b8';
                            matchInfo.innerText = 'âš ï¸ No clear face in Profile Photo. Please re-upload.';
                        } else if (faceMatcher === "photo-error") {
                            matchResult.style.display = 'flex';
                            matchResult.style.background = 'rgba(100,116,139,0.95)';
                            matchResult.style.border     = '1.5px solid #94a3b8';
                            matchInfo.innerText = 'âš ï¸ Profile Photo file not loading. Please re-upload.';
                        }
                    }
                }

                // â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
                //  DRAW LOOP  â€” runs at ~60 fps via requestAnimationFrame
                //  Only reads shared state; never waits for AI detection.
                //  This means the canvas is NEVER blank mid-detection.
                // â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
                let drawLoopId = null;
                function drawLoop() {
                    if (!stream) return;
                    ctx.clearRect(0, 0, overlay.width, overlay.height);

                    if (lastBox) {
                        const fade = Math.max(0.3,
                            1 - (missedDetects / Math.max(1, MISS_THRESHOLD)));

                        ctx.globalAlpha = fade;

                        // Bounding box
                        ctx.strokeStyle = lastColor;
                        ctx.lineWidth   = 4;
                        ctx.beginPath();
                        ctx.roundRect(lastBox.x, lastBox.y, lastBox.width, lastBox.height, 10);
                        ctx.stroke();

                        // Label pill (only when not fading)
                        if (lastLabel && fade > 0.5) {
                            ctx.fillStyle = lastColor;
                            ctx.font      = '800 15px Inter, sans-serif';
                            const tw = ctx.measureText(lastLabel).width;
                            ctx.beginPath();
                            ctx.roundRect(lastBox.x, lastBox.y - 34, tw + 22, 28, [7, 7, 0, 0]);
                            ctx.fill();
                            ctx.fillStyle = '#ffffff';
                            ctx.fillText(lastLabel, lastBox.x + 11, lastBox.y - 14);
                        }

                        ctx.globalAlpha = 1;
                    }

                    drawLoopId = requestAnimationFrame(drawLoop);
                }
                drawLoopId = requestAnimationFrame(drawLoop);

                // â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
                //  DETECTION LOOP  â€” runs every 300 ms via setTimeout
                //  Does the heavy AI work; updates shared state when done.
                //  Does NOT touch the canvas directly.
                // â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
                let detecting = false;   // prevent overlapping calls

                async function detectLoop() {
                    if (!stream) return;

                    if (!isFaceMatcherReady()) {
                        // No profile photo â€“ show message, clear box
                        lastBox  = null;
                        faceMatched   = false;
                        matchedFrames = 0;
                        missedDetects = 0;
                        showNoPhotoMessage();
                    } else if (!detecting && !video.paused && !video.ended) {
                        detecting = true;
                        try {
                            const detection = await faceapi
                                .detectSingleFace(video,
                                    new faceapi.TinyFaceDetectorOptions(
                                        { inputSize: 128, scoreThreshold: 0.4 }))
                                .withFaceLandmarks(true)
                                .withFaceDescriptor();

                            if (!detection) {
                                // â”€â”€ Miss â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                                missedDetects++;
                                if (missedDetects >= MISS_THRESHOLD) {
                                    lastBox       = null;
                                    lastLabel     = '';
                                    lastColor     = '#fbbf24';
                                    faceMatched   = false;
                                    matchedFrames = 0;
                                    if (matchResult) matchResult.style.display = 'none';
                                }
                                // else: draw loop keeps showing the cached box (fading)

                            } else {
                                // â”€â”€ Hit â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                                missedDetects     = 0;
                                currentDescriptor = detection.descriptor;

                                const resized = faceapi.resizeResults(detection, displaySize);
                                lastBox = resized.detection.box;   // â† draw loop will pick this up

                                const bestMatch = faceMatcher.findBestMatch(detection.descriptor);
                                let label, color;

                                if (bestMatch.label !== 'unknown' && bestMatch.distance < 0.45) {
                                    matchedFrames++;
                                    if (matchedFrames >= CONFIRM_THRESHOLD) faceMatched = true;
                                    label = `${empName} (${empId})`;
                                    color = '#22c55e';
                                } else {
                                    matchedFrames = Math.max(0, matchedFrames - 1);
                                    if (matchedFrames === 0) faceMatched = false;
                                    label = faceMatched ? `${empName} (${empId})` : 'Face not matched';
                                    color = faceMatched ? '#22c55e' : '#ef4444';
                                }

                                lastLabel = label;
                                lastColor = color;

                                // Update the bottom result bar (DOM, not canvas)
                                if (matchResult && matchInfo) {
                                    matchResult.style.display    = 'flex';
                                    matchResult.style.background = faceMatched
                                        ? 'rgba(22,101,52,0.95)' : 'rgba(185,28,28,0.95)';
                                    matchResult.style.border     = `1.5px solid ${color}`;
                                    matchInfo.innerText = label;
                                }
                            }
                        } catch (err) {
                            console.error('Detection error:', err);
                        }
                        detecting = false;
                    }

                    if (stream) {
                        // Mobile: 200ms interval for battery/CPU savings; Desktop: 100ms
                        const isMobile = /Mobi|Android|iPhone/i.test(navigator.userAgent);
                        detectionLoopId = setTimeout(detectLoop, isMobile ? 200 : 100);
                    }
                }

                // Override stopCamera to also cancel the draw loop
                const _origStop = stopCamera;
                stopCamera = function () {
                    if (drawLoopId) { cancelAnimationFrame(drawLoopId); drawLoopId = null; }
                    _origStop();
                };

                detectLoop();   // start detection
            }

            let currentDescriptor = null; // To store the last detected descriptor

            async function captureAttendance(type) {
                if (pendingSuccess) return;

                // Profile photo à®‡à®²à¯à®²à®¾à®® capture allow à®‡à®²à¯à®²à¯ˆ
                if (!isFaceMatcherReady()) {
                    showUniqueAlert("Please upload your Profile Photo first to use face attendance.", "error");
                    return;
                }

                if (!faceMatched) {
                    showUniqueAlert("Face not recognized! Please align your face in the camera.", "error");
                    return;
                }
                const video = document.getElementById('webcam');
                const canvas = document.getElementById('photoCanvas');
                const photoPreview = document.getElementById('photoPreview');
                const hfFace = document.getElementById('hfFaceDescriptor');

                if (video && canvas) {
                    canvas.width = video.videoWidth;
                    canvas.height = video.videoHeight;
                    const ctx = canvas.getContext('2d');
                    ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
                    photoPreview.src = canvas.toDataURL('image/jpeg');
                    photoPreview.style.display = 'block';
                    video.style.display = 'none';

                    // Store current detection descriptor for database persistence
                    if (currentDescriptor && hfFace) {
                        hfFace.value = JSON.stringify(Array.from(currentDescriptor));
                        console.log("Captured face descriptor for server storage");
                    }

                    const now = new Date();
                    const hours = now.getHours() % 12 || 12;
                    const timeStr = hours.toString().padStart(2, '0') + ':' + now.getMinutes().toString().padStart(2, '0') + ' ' + (now.getHours() >= 12 ? 'PM' : 'AM');
                    onSuccessfulCapture(type, timeStr);
                }
            }

            function onSuccessfulCapture(type, timeStr) {
                pendingTime = timeStr;
                pendingType = type;
                const inTimeInput = document.getElementById('<%= txtInTime.ClientID %>');
                const outTimeInput = document.getElementById('<%= txtOutTime.ClientID %>');
                const lunchInInput = document.getElementById('<%= txtLunchStartTime.ClientID %>');
                const lunchOutInput = document.getElementById('<%= txtLunchEndTime.ClientID %>');
                const presentBtn = document.getElementById('<%= btnStatusPresent.ClientID %>');

                if (type === 'in' && inTimeInput) inTimeInput.value = timeStr;
                else if (type === 'out' && outTimeInput) outTimeInput.value = timeStr;
                else if (type === 'lunch-in' && lunchInInput) lunchInInput.value = timeStr;
                else if (type === 'lunch-out' && lunchOutInput) lunchOutInput.value = timeStr;

                const btnMap = { 'in': 'btnCaptureIn', 'out': 'btnCaptureOut', 'lunch-in': 'btnLunchIn', 'lunch-out': 'btnLunchOut' };
                const clickedBtn = document.getElementById(btnMap[type]);
                const displayLabel = (type === 'in' ? 'In: ' : (type === 'out' ? 'Out: ' : (type === 'lunch-in' ? 'L.In: ' : 'L.Out: '))) + timeStr;
                freezeBtn(clickedBtn, displayLabel + " (Saving...)");

                const finishCapture = () => {
                    let empName = document.getElementById('hfEmployeeName').value || 'Employee';
                    if (presentBtn) {
                        pendingSuccess = { name: empName, time: timeStr, label: type.includes('lunch') ? "Lunch" : "Attendance" };
                        presentBtn.click();
                    }
                };

                if (navigator.geolocation) {
                    const locFields = { 'in': 'hfInLocation', 'out': 'hfOutLocation', 'lunch-in': 'hfLunchInLocation', 'lunch-out': 'hfLunchOutLocation' };
                    navigator.geolocation.getCurrentPosition(async (pos) => {
                        try {
                            const res = await fetch(`https://nominatim.openstreetmap.org/reverse?format=json&lat=${pos.coords.latitude}&lon=${pos.coords.longitude}`);
                            const data = await res.json();
                            document.getElementById(locFields[type]).value = data.display_name || "Location Saved";
                        } catch (e) {
                            console.error("Location fetch error", e);
                            document.getElementById(locFields[type]).value = `Lat: ${pos.coords.latitude}, Lon: ${pos.coords.longitude}`;
                        } finally {
                            finishCapture();
                        }
                    }, (err) => {
                        console.error("Geolocation omitted", err);
                        finishCapture();
                    }, {
                        enableHighAccuracy: false,
                        timeout: 5000,
                        maximumAge: 60000
                    });
                } else {
                    finishCapture();
                }
            }

            // Convert 24h "HH:mm" to "hh:mm AM/PM"
            function time24to12(t) {
                if (!t) return '';
                // Already 12h (e.g. "09:15 AM")
                if (t.includes('AM') || t.includes('PM')) return t;
                const parts = t.split(':');
                if (parts.length < 2) return t;
                let h = parseInt(parts[0], 10);
                const m = parts[1].substring(0, 2);
                const ampm = h >= 12 ? 'PM' : 'AM';
                h = h % 12 || 12;
                return h.toString().padStart(2, '0') + ':' + m + ' ' + ampm;
            }

            // Helper: show a badge with a value
            function showBadge(badgeId, valId, prefix, rawTime) {
                const badge = document.getElementById(badgeId);
                const val = document.getElementById(valId);
                if (badge && val && rawTime) {
                    val.textContent = prefix + time24to12(rawTime);
                    badge.style.display = 'inline-flex';

                    // Late check for In Time (after 10:00 AM)
                    if (badgeId === 'badgeInTime') {
                        let h = 0, m = 0;
                        const t = rawTime.trim().toUpperCase();
                        if (t.includes('AM') || t.includes('PM')) {
                            const parts = t.split(' ');
                            const timeParts = parts[0].split(':');
                            h = parseInt(timeParts[0]);
                            m = parseInt(timeParts[1]);
                            if (t.includes('PM') && h < 12) h += 12;
                            if (t.includes('AM') && h === 12) h = 0;
                        } else {
                            const parts = t.split(':');
                            h = parseInt(parts[0]);
                            m = parseInt(parts[1]);
                        }

                        if (h > 10 || (h === 10 && m > 0)) {
                            badge.style.background = '#fee2e2'; // Light red
                            badge.style.color = '#dc2626';     // Dark red
                            badge.style.borderColor = '#fecaca';
                        } else {
                            badge.style.background = '#dcfce7'; // Light green
                            badge.style.color = '#166534';     // Dark green
                            badge.style.borderColor = '#bbf7d0';
                        }
                    }
                }

                // Also update location from hidden field if available
                const locMap = { 'badgeInTime': 'hfInLocation', 'badgeLunchIn': 'hfLunchInLocation', 'badgeLunchOut': 'hfLunchOutLocation', 'badgeOutTime': 'hfOutLocation' };
                const hfId = locMap[badgeId];
                if (hfId) {
                    const locVal = document.getElementById(hfId).value;
                    const locText = badge.querySelector('.loc-text');
                    if (locText && locVal) locText.textContent = locVal;
                }
            }

            // Sync with ASP.NET PostBacks and Modal Visibility
            function initFaceCapture() {
                console.log("initFaceCapture [START]");
                const modal = document.getElementById('<%= pnlModalOverlay.ClientID %>');
                const inTimeInput = document.getElementById('<%= txtInTime.ClientID %>');
                const outTimeInput = document.getElementById('<%= txtOutTime.ClientID %>');
                const lunchInInput = document.getElementById('<%= txtLunchStartTime.ClientID %>');
                const lunchOutInput = document.getElementById('<%= txtLunchEndTime.ClientID %>');

                const btnIn = document.getElementById('btnCaptureIn');
                const btnLunchIn = document.getElementById('btnLunchIn');
                const btnLunchOut = document.getElementById('btnLunchOut');
                const btnOut = document.getElementById('btnCaptureOut');

                // 0. Restore pending values (from previous capture before postback)
                if (pendingTime && pendingType) {
                    console.log("Restoring pending time", { pendingType, pendingTime });
                    let target = (pendingType === 'in' ? inTimeInput : (pendingType === 'out' ? outTimeInput : (pendingType === 'lunch-in' ? lunchInInput : lunchOutInput)));
                    if (target) target.value = pendingTime;

                    // Immediately freeze/unlock for the UI before states are calculated
                    if (pendingType === 'in') {
                        freezeBtn(btnIn, 'In: ' + pendingTime);
                        enableBtn('btnLunchIn');
                        enableBtn('btnCaptureOut');
                    } else if (pendingType === 'lunch-in') {
                        freezeBtn(btnLunchIn, 'L.In: ' + pendingTime);
                        enableBtn('btnLunchOut');
                    } else if (pendingType === 'lunch-out') {
                        freezeBtn(btnLunchOut, 'L.Out: ' + pendingTime);
                        enableBtn('btnCaptureOut');
                    } else if (pendingType === 'out') {
                        freezeBtn(btnOut, 'Out: ' + pendingTime);
                    }

                    pendingTime = null;
                    pendingType = null;
                }


                // State discovery from hidden TextBox values
                const hasIn = inTimeInput && inTimeInput.value && inTimeInput.value.trim() !== "" && inTimeInput.value.trim() !== "-";
                const hasLunchIn = lunchInInput && lunchInInput.value && lunchInInput.value.trim() !== "" && lunchInInput.value.trim() !== "-";
                const hasLunchOut = lunchOutInput && lunchOutInput.value && lunchOutInput.value.trim() !== "" && lunchOutInput.value.trim() !== "-";
                const hasOut = outTimeInput && outTimeInput.value && outTimeInput.value.trim() !== "" && outTimeInput.value.trim() !== "-";

                console.log("initFaceCapture: detected states from inputs", { hasIn, hasLunchIn, hasLunchOut, hasOut });

                // 1. Reset all to fresh labels and enabled state initially
                resetBtn('btnCaptureIn', '<i class="fas fa-camera"></i> In Time');
                resetBtn('btnLunchIn', '<i class="fas fa-hamburger"></i> Lunch In');
                resetBtn('btnLunchOut', '<i class="fas fa-utensils"></i> Lunch Out');
                resetBtn('btnCaptureOut', '<i class="fas fa-camera"></i> Out Time');

                // 2. Initially disable everything except "In"
                disableBtn('btnLunchIn');
                disableBtn('btnLunchOut');
                disableBtn('btnCaptureOut');

                // 3. Chain through statuses:
                if (hasIn) {
                    console.log("Freezing In Time");
                    const timeDisp = time24to12(inTimeInput.value);
                    freezeBtn(btnIn, 'In: ' + timeDisp);
                    showBadge('badgeInTime', 'badgeInTimeVal', 'In: ', inTimeInput.value);
                    enableBtn('btnLunchIn'); // Unlock Lunch In
                    enableBtn('btnCaptureOut'); // Unlock Out Time
                } else {
                    hideBadge('badgeInTime');
                }

                if (hasLunchIn) {
                    console.log("Freezing Lunch In");
                    const timeDisp = time24to12(lunchInInput.value);
                    freezeBtn(btnLunchIn, 'L.In: ' + timeDisp);
                    showBadge('badgeLunchIn', 'badgeLunchInVal', '', lunchInInput.value);
                    enableBtn('btnLunchOut'); // Unlock Lunch Out
                } else {
                    hideBadge('badgeLunchIn');
                }

                if (hasLunchOut) {
                    console.log("Freezing Lunch Out");
                    const timeDisp = time24to12(lunchOutInput.value);
                    freezeBtn(btnLunchOut, 'L.Out: ' + timeDisp);
                    showBadge('badgeLunchOut', 'badgeLunchOutVal', '', lunchOutInput.value);
                    enableBtn('btnCaptureOut'); // Unlock Out Time
                } else {
                    hideBadge('badgeLunchOut');
                }

                if (hasOut) {
                    console.log("Freezing Out Time");
                    const timeDisp = time24to12(outTimeInput.value);
                    freezeBtn(btnOut, 'Out: ' + timeDisp);
                    showBadge('badgeOutTime', 'badgeOutTimeVal', 'Out: ', outTimeInput.value);

                    // If Out is marked, everything else should be frozen
                    if (btnIn) freezeBtn(btnIn, 'In: ' + time24to12(inTimeInput.value));
                    if (btnLunchIn) freezeBtn(btnLunchIn, 'L.In: ' + time24to12(lunchInInput.value));
                    if (btnLunchOut) freezeBtn(btnLunchOut, 'L.Out: ' + time24to12(lunchOutInput.value));
                } else {
                    hideBadge('badgeOutTime');
                }

                if (pendingSuccess) {
                    showSuccessPopup(pendingSuccess.name, pendingSuccess.time, pendingSuccess.label);
                    pendingSuccess = null;
                }

                if (modal) {
                    // Only restart camera if not in success mode
                    const inlinePopup = document.getElementById('inlineSuccessPopup');
                    if (!inlinePopup || inlinePopup.style.display !== 'flex') {
                        startCamera();
                    }

                    if (!modal.classList.contains('show')) {
                        modal.classList.add('show');
                    }
                    observer.disconnect();
                    observer.observe(modal, { attributes: true });
                } else {
                    stopCamera();
                    const inlinePopup = document.getElementById('inlineSuccessPopup');
                    if (inlinePopup) inlinePopup.style.display = 'none';
                }
            }

            function freezeBtn(btn, label) {
                if (!btn) return;
                btn.disabled = true;
                btn.style.opacity = '0.55';
                btn.style.cursor = 'not-allowed';
                btn.innerHTML = '<i class="fas fa-check"></i> ' + label;
            }

            function disableBtn(id, label) {
                const btn = document.getElementById(id);
                if (!btn) return;
                btn.disabled = true;
                btn.style.opacity = '0.5';
                btn.style.cursor = 'not-allowed';
                if (label) btn.innerHTML = label;
            }

            function enableBtn(id) {
                const btn = document.getElementById(id);
                if (!btn) return;
                btn.disabled = false;
                btn.style.opacity = '1';
                btn.style.cursor = 'pointer';
            }

            function resetBtn(id, label) {
                const btn = document.getElementById(id);
                if (!btn) return;
                btn.disabled = false;
                btn.style.opacity = '1';
                btn.style.cursor = 'pointer';
                btn.innerHTML = label;
            }

            function hideBadge(id) {
                const el = document.getElementById(id);
                if (el) el.style.display = 'none';
            }


            // Monitor changes
            const observer = new MutationObserver((mutations) => {
                const modal = document.getElementById('<%= pnlModalOverlay.ClientID %>');
                if (modal && modal.classList.contains('show')) {
                    if (!stream) startCamera();
                } else {
                    stopCamera();
                }
            });

            document.addEventListener('DOMContentLoaded', () => {
                initFaceCapture();
                checkAutoOpenRequest();
            });

            function pageLoad() {
                setTimeout(initFaceCapture, 100);
                checkAutoOpenRequest();
            }

            function checkAutoOpenRequest() {
                if (window.userClosedModal) return;

                const urlParams = new URLSearchParams(window.location.search);
                const reqParam = urlParams.get('req');
                if (reqParam) {
                    const overlay = document.getElementById('applyReqOverlay');
                    if (overlay && overlay.style.display !== 'flex') {
                        openApplyReq();
                        setTimeout(() => {
                            const ddl = document.getElementById('<%= reqDetails.ClientID %>');
                            if (ddl) {
                                if (reqParam === 'leave') {
                                    ddl.value = 'Leave';
                                    if (typeof reqCheckOther === 'function') reqCheckOther(ddl);
                                    if (typeof toggleLeaveSelection === 'function') toggleLeaveSelection('full');
                                } else if (reqParam === 'permission') {
                                    ddl.value = 'Permission';
                                    if (typeof reqCheckOther === 'function') reqCheckOther(ddl);
                                } else if (reqParam === 'halfday') {
                                    ddl.value = 'Leave';
                                    if (typeof reqCheckOther === 'function') reqCheckOther(ddl);
                                    if (typeof toggleLeaveSelection === 'function') toggleLeaveSelection('half');
                                }
                            }
                        }, 250);
                    }
                }
            }

            function openApplyReq() {
                // Reset Request Type dropdown
                const ddl = document.getElementById('<%= reqDetails.ClientID %>');
                if (ddl) {
                    ddl.selectedIndex = 0;
                    // Trigger panel visibility logic
                    if (typeof reqCheckOther === 'function') reqCheckOther(ddl);
                }

                // Clear all input fields in the request form
                const fieldsToClear = [
                    '<%= reqOtherText.ClientID %>', '<%= reqPermDate.ClientID %>',
                    '<%= reqPermDetails.ClientID %>', '<%= reqLeaveFromDate.ClientID %>',
                    '<%= reqLeaveToDate.ClientID %>', '<%= reqHalfDayDate.ClientID %>', '<%= reqLeaveDetails.ClientID %>', '<%= reqOnDutyFromDate.ClientID %>',
                    '<%= reqOnDutyToDate.ClientID %>', '<%= reqOnDutyDetails.ClientID %>', '<%= reqLateDate.ClientID %>',
                    '<%= reqLateTime.ClientID %>', '<%= reqLateDetails.ClientID %>', '<%= reqOTDate.ClientID %>',
                    '<%= reqOTHours.ClientID %>', '<%= reqOTDetails.ClientID %>', '<%= reqTCDate.ClientID %>',
                    '<%= reqTCCurrentIn.ClientID %>', '<%= reqTCCurrentOut.ClientID %>', '<%= reqTCNewIn.ClientID %>',
                    '<%= reqTCNewOut.ClientID %>', '<%= reqAdvAmount.ClientID %>', '<%= reqAdvDetails.ClientID %>',
                    '<%= txtNewPersonalReason.ClientID %>', '<%= txtNewLeaveReason.ClientID %>',
                    '<%= txtNewOnDutyReason.ClientID %>', '<%= txtNewLateReason.ClientID %>',
                    '<%= txtNewOTReason.ClientID %>', '<%= txtNewTCReason.ClientID %>', '<%= txtNewAdvReason.ClientID %>'
                ];

                fieldsToClear.forEach(id => {
                    const el = document.getElementById(id);
                    if (el) el.value = '';
                });

                // Reset specific dropdowns to first item
                const ddlsToReset = [
                    '<%= reqPermReason.ClientID %>', '<%= reqPermFrom.ClientID %>', '<%= reqPermTo.ClientID %>',
                    '<%= reqHalfDayFrom.ClientID %>', '<%= reqHalfDayTo.ClientID %>',
                    '<%= reqLeaveReason.ClientID %>', '<%= reqOnDutyReason.ClientID %>',
                    '<%= reqLateReason.ClientID %>', '<%= reqOTReason.ClientID %>', '<%= reqTCReason.ClientID %>',
                    '<%= reqTCAttType.ClientID %>', '<%= reqAdvReason.ClientID %>', '<%= reqAdvRepayMonths.ClientID %>',
                    '<%= reqAdvRepayMode.ClientID %>'
                ];
                ddlsToReset.forEach(id => {
                    const el = document.getElementById(id);
                    if (el) el.selectedIndex = 0;
                });

                document.getElementById('applyReqOverlay').style.display = 'flex';
                updateReqTime();
                initDatePickers();
                if (typeof updateSummaryData === 'function') updateSummaryData();
            }

            function initDatePickers() {
                if (typeof flatpickr === 'function') {
                    // Clean up existing instances to prevent duplicates
                    document.querySelectorAll('.datepicker, .timepicker').forEach(function (el) {
                        if (el._flatpickr) el._flatpickr.destroy();
                    });

                    flatpickr('.datepicker', {
                        dateFormat: 'Y-m-d',
                        altInput: true,
                        altFormat: 'd/m/Y',
                        allowInput: true,
                        disableMobile: true
                    });

                    // Initialize custom clock pickers
                    initClockPickers();
                }
            }
        </script>
        <script>
        (function(){
            var ov=null,curInput=null,view='h',sH=12,sM=0,sP='AM';
            function build(){
                ov=document.createElement('div');
                ov.className='clk-overlay';
                ov.innerHTML='<div class="clk-picker" onclick="event.stopPropagation()">'+
                '<div class="clk-header"><div class="clk-header-lbl">SELECT TIME</div>'+
                '<div class="clk-time-row">'+
                '<span class="clk-h on" id="clkH" onclick="CLP.sv(\'h\')">12</span>'+
                '<span class="clk-colon">:</span>'+
                '<span class="clk-m" id="clkM" onclick="CLP.sv(\'m\')">00</span>'+
                '<div class="clk-ampm"><span id="clkAM" onclick="CLP.sp(\'AM\')">AM</span><span id="clkPM" onclick="CLP.sp(\'PM\')">PM</span></div>'+
                '</div></div>'+
                '<div class="clk-face-wrap"><div class="clk-face" id="clkFace">'+
                '<div class="clk-dot"></div><div class="clk-hand" id="clkHand"><div class="clk-hand-tip"></div></div>'+
                '</div></div>'+
                '<div class="clk-btns">'+
                '<button class="clk-btn" onclick="CLP.close()">CANCEL</button>'+
                '<button class="clk-btn ok" onclick="CLP.ok()">OK</button>'+
                '</div></div>';
                document.body.appendChild(ov);
                ov.addEventListener('click',function(){CLP.close();});
            }
            function upd(){
                var h=document.getElementById('clkH'),m=document.getElementById('clkM');
                var am=document.getElementById('clkAM'),pm=document.getElementById('clkPM');
                if(h){h.textContent=(sH<10?'0':'')+sH;h.className='clk-h'+(view==='h'?' on':'');}
                if(m){m.textContent=(sM<10?'0':'')+sM;m.className='clk-m'+(view==='m'?' on':'');}
                if(am){am.className=sP==='AM'?'on':'';}
                if(pm){pm.className=sP==='PM'?'on':'';}
            }
            function draw(){
                var face=document.getElementById('clkFace');
                var hand=document.getElementById('clkHand');
                if(!face)return;
                face.querySelectorAll('.clk-num').forEach(function(n){n.remove();});
                var R=110,nR=80;
                if(view==='h'){
                    for(var i=1;i<=12;i++){
                        var a=(i*30-90)*Math.PI/180;
                        var n=document.createElement('div');
                        n.className='clk-num'+(sH===i?' on':'');
                        n.textContent=i;
                        n.style.left=(R+nR*Math.cos(a))+'px';
                        n.style.top=(R+nR*Math.sin(a))+'px';
                        (function(v){n.addEventListener('click',function(e){e.stopPropagation();sH=v;CLP.sv('m');});})(i);
                        face.appendChild(n);
                    }
                    if(hand){hand.style.height=(nR-2)+'px';hand.style.transform='translateX(-50%) rotate('+(sH*30)+'deg)';}
                }else{
                    var steps=[0,5,10,15,20,25,30,35,40,45,50,55];
                    steps.forEach(function(i){
                        var a=(i*6-90)*Math.PI/180;
                        var n=document.createElement('div');
                        n.className='clk-num'+(sM===i?' on':'');
                        n.textContent=(i<10?'0':'')+i;
                        n.style.left=(R+nR*Math.cos(a))+'px';
                        n.style.top=(R+nR*Math.sin(a))+'px';
                        (function(v){n.addEventListener('click',function(e){e.stopPropagation();sM=v;upd();draw();});})(i);
                        face.appendChild(n);
                    });
                    if(hand){hand.style.height=(nR-2)+'px';hand.style.transform='translateX(-50%) rotate('+(sM*6)+'deg)';}
                }
                upd();
            }
            window.CLP={
                open:function(el){
                    if(!ov)build();
                    curInput=el;
                    var val=el.value;
                    var parts=val.match(/([0-9]+):([0-9]+)\s*(AM|PM)/i);
                    if(parts){sH=parseInt(parts[1]);sM=parseInt(parts[2]);sP=parts[3].toUpperCase();}
                    else{var nw=new Date();sH=nw.getHours()%12||12;sM=0;sP=nw.getHours()>=12?'PM':'AM';}
                    view='h';ov.classList.add('show');setTimeout(draw,30);
                },
                sv:function(v){view=v;draw();},
                sp:function(p){sP=p;upd();},
                ok:function(){
                    if(curInput){
                        curInput.value=(sH<10?'0':'')+sH+':'+(sM<10?'0':'')+sM+' '+sP;
                        curInput.dispatchEvent(new Event('change'));
                        if(typeof calcPermHours==='function')calcPermHours();
                        if(typeof updateSummaryData==='function')updateSummaryData();
                    }
                    ov.classList.remove('show');
                },
                close:function(){ov.classList.remove('show');}
            };
            window.initClockPickers=function(){
                document.querySelectorAll('.timepicker').forEach(function(el){
                    if(el.readOnly||el.dataset.clkBound)return;
                    el.dataset.clkBound='1';
                    el.readOnly=true;
                    el.style.cursor='pointer';
                    el.addEventListener('click',function(){CLP.open(el);});
                });
            };
        })();
        </script>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        

            <%-- Single UpdatePanel wrapping both Modal and Calendar to prevent cross-panel update errors --%>
                <asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Always">
                    <ContentTemplate>
<asp:HiddenField ID="hfFaceDescriptor" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="hfStoredFaceDescriptor" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="hfEmployeeName" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="hfEmployeeId" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="hfEmpPhotoPath" runat="server" ClientIDMode="Static" />
        <img id="imgStoredPhoto" style="display:none;" />
        <asp:HiddenField ID="hfHasRecord" runat="server" />
        <asp:HiddenField ID="hfInLocation" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="hfLunchInLocation" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="hfLunchOutLocation" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="hfOutLocation" runat="server" ClientIDMode="Static" />

        <%-- View-summary panel used by code-behind to display punched times (hidden from user) --%>
            <asp:Panel ID="pnlViewSummary" runat="server" Visible="False" style="display:none;">
                <asp:Label ID="lblViewInTime" runat="server" />
                <asp:Label ID="lblViewLunchIn" runat="server" />
                <asp:Label ID="lblViewLunchOut" runat="server" />
                <asp:Label ID="lblViewOutTime" runat="server" />
            </asp:Panel>

                        <asp:Panel ID="pnlModalOverlay" CssClass="modal-overlay" runat="server" Visible="False">
                            <div class="modal-content">
                                <div class="modal-header"
                                    style="position: relative; border: none; background: transparent; padding: 25px 25px 0;">
                                    <asp:LinkButton ID="btnCloseHeader" runat="server" OnClick="btnCancelModal_Click"
                                        style="position: absolute; top: 15px; right: 15px; font-size: 1.5rem; color: #94a3b8; text-decoration: none; transition: color 0.2s;"
                                        onmouseover="this.style.color='#ef4444';"
                                        onmouseout="this.style.color='#94a3b8';">
                                        <i class="fas fa-times"></i>
                                    </asp:LinkButton>
                                    <div class="modal-title-container" style="margin-right: 40px;">
                                        <h2 class="modal-title" style="margin-bottom: 4px;">Daily Attendance</h2>
                                        <asp:Label ID="lblModalSubtitle" CssClass="modal-subtitle" runat="server"
                                            style="display: block; font-size: 0.85rem; color: #64748b; font-weight: 500;">
                                        </asp:Label>
                                    </div>
                                </div>
                                <div class="modal-body" style="padding: 25px;">
                                    <div class="status-section">
                                        <span class="section-label"
                                            style="margin-bottom: 10px; display: block;">Status</span>
                                        <div class="status-grid" style="margin-bottom: 15px;">
                                            <asp:LinkButton ID="btnStatusPresent" runat="server" Text="Present"
                                                CommandName="SetStatus" CommandArgument="present"
                                                CssClass="status-opt active" data-status="present"></asp:LinkButton>
                                            <asp:LinkButton ID="btnStatusAbsent" runat="server" Text="Absent"
                                                CommandName="SetStatus" CommandArgument="absent" CssClass="status-opt"
                                                data-status="absent" style="display:none;"></asp:LinkButton>
                                            <asp:LinkButton ID="btnStatusLeave" runat="server" Text="Leave"
                                                CommandName="SetStatus" CommandArgument="leave" CssClass="status-opt"
                                                data-status="leave" style="display:none;"></asp:LinkButton>
                                            <asp:LinkButton ID="btnStatusHalfDay" runat="server" Text="Half Day"
                                                CommandName="SetStatus" CommandArgument="halfday" CssClass="status-opt"
                                                data-status="halfday" style="display:none;"></asp:LinkButton>
                                            <asp:LinkButton ID="btnStatusOnDuty" runat="server" Text="On Duty"
                                                CommandName="SetStatus" CommandArgument="onduty" CssClass="status-opt"
                                                data-status="onduty"></asp:LinkButton>
                                            <asp:LinkButton ID="btnStatusWFH" runat="server" Text="&#127968; Work From Home"
                                                CommandName="SetStatus" CommandArgument="wfh" CssClass="status-opt"
                                                data-status="wfh"></asp:LinkButton>
                                        </div>

                                        <asp:Panel ID="pnlCameraSection" runat="server" Visible="True">
                                            <div class="camera-section">
                                                <div class="video-container" id="cameraContainer"
                                                    style="position:relative; overflow:hidden;">
                                                    <video id="webcam" autoplay playsinline muted
                                                        style="width:100%; height:100%; object-fit:cover;"></video>
                                                    <canvas id="faceOverlay"
                                                        style="position:absolute; top:0; left:0; width:100%; height:100%; pointer-events:none; z-index:10;"></canvas>
                                                    <div id="faceMatchResult"
                                                        style="position:absolute; bottom:15px; left:50%; transform:translateX(-50%); z-index:20; background:rgba(0,0,0,0.6); padding:4px 12px; border-radius:20px; color:white; font-size:0.8rem; font-weight:700; display:none; align-items:center; gap:6px; white-space:nowrap;">
                                                        <i class="fas fa-id-card"></i> <span id="lblMatchInfo"></span>
                                                    </div>
                                                    <canvas id="photoCanvas" style="display:none;"></canvas>
                                                    <img id="photoPreview" class="photo-preview"
                                                        style="display:none;" />
                                                    <div id="cameraPlaceholder"
                                                        style="position:absolute; top:0; left:0; width:100%; height:100%; display:flex; align-items:center; justify-content:center; background:#1e293b; color:white; flex-direction:column; z-index:99!important; text-align:center;">
                                                        <i class="fas fa-video-slash"
                                                            style="font-size:3.5rem; color:#94a3b8; margin-bottom:20px;"></i>
                                                        <button type="button" onclick="startCamera()"
                                                            style="background:#10b981; color:white; padding:12px 30px; border:none; border-radius:10px; font-weight:700; cursor:pointer; font-size:1.1rem; box-shadow:0 4px 6px rgba(16,185,129,0.3);">
                                                            Start Camera
                                                        </button>
                                                    </div>
                                                    <div id="inlineSuccessPopup" class="inline-success-overlay">
                                                        <i class="fas fa-check-circle"></i>
                                                        <h2 id="inlineSuccessName">Employee</h2>
                                                        <p id="inlineSuccessTime">Time: 09:00 AM</p>
                                                    </div>
                                                </div>
                                                <div class="camera-controls">
                                                    <button type="button" id="btnCaptureIn" class="btn-capture btn-in"
                                                        onclick="captureAttendance('in')">
                                                        <i class="fas fa-camera"></i> In Time
                                                    </button>
                                                    <button type="button" id="btnLunchIn" class="btn-capture"
                                                        style="background: #f59e0b;"
                                                        onclick="captureAttendance('lunch-in')">
                                                        <i class="fas fa-hamburger"></i> Lunch In
                                                    </button>
                                                </div>
                                                <div class="camera-controls" style="margin-top: 10px;">
                                                    <button type="button" id="btnLunchOut" class="btn-capture"
                                                        style="background: #fbbf24; color: #b45309;"
                                                        onclick="captureAttendance('lunch-out')">
                                                        <i class="fas fa-utensils"></i> Lunch Out
                                                    </button>
                                                    <button type="button" id="btnCaptureOut" class="btn-capture btn-out"
                                                        onclick="captureAttendance('out')">
                                                        <i class="fas fa-camera"></i> Out Time
                                                    </button>
                                                </div>
                                            </div>
                                        </asp:Panel>

                                        <asp:Panel ID="pnlSectionTime" CssClass="conditional-section" runat="server"
                                            Visible="True">
                                            <%-- Time inputs hidden from user â€” captured via camera buttons only --%>
                                                <div style="display:none;">
                                                    <asp:TextBox ID="txtInTime" runat="server" CssClass="form-input">
                                                    </asp:TextBox>
                                                    <asp:TextBox ID="txtOutTime" runat="server" CssClass="form-input">
                                                    </asp:TextBox>
                                                    <asp:TextBox ID="txtLunchStartTime" runat="server"></asp:TextBox>
                                                    <asp:TextBox ID="txtLunchEndTime" runat="server"></asp:TextBox>
                                                </div>
                                                <%-- Time badges shown below camera buttons after capture --%>
                                                    <div id="timeBadgeRow"
                                                        style="display:flex; gap:12px; flex-wrap:wrap; margin-top:8px;">
                                                        <span id="badgeInTime"
                                                            style="display:none; flex-direction:column; align-items:flex-start; gap:2px; background:#dcfce7; color:#166534; padding:8px 16px; border-radius:14px; font-weight:700; font-size:0.85rem; border:1px solid #bbf7d0;">
                                                            <div style="display:flex; align-items:center; gap:6px;">
                                                                <i class="fas fa-check-circle"></i> <span
                                                                    id="badgeInTimeVal"></span>
                                                            </div>
                                                            <div id="badgeInTimeLoc"
                                                                style="font-size:0.65rem; color:#15803d; font-weight:500; display:flex; align-items:center; gap:4px; margin-left:20px;">
                                                                <i class="fas fa-map-marker-alt"
                                                                    style="font-size:0.6rem;"></i>
                                                                <span class="loc-text">Locating...</span>
                                                            </div>
                                                        </span>
                                                        <span id="badgeLunchIn"
                                                            style="display:none; flex-direction:column; align-items:flex-start; gap:2px; background:#fef3c7; color:#92400e; padding:8px 16px; border-radius:14px; font-weight:700; font-size:0.85rem; border:1px solid #fde68a;">
                                                            <div style="display:flex; align-items:center; gap:6px;">
                                                                <i class="fas fa-check-circle"></i> Lunch In: <span
                                                                    id="badgeLunchInVal"></span>
                                                            </div>
                                                            <div id="badgeLunchInLoc"
                                                                style="font-size:0.65rem; color:#b45309; font-weight:500; display:flex; align-items:center; gap:4px; margin-left:20px;">
                                                                <i class="fas fa-map-marker-alt"
                                                                    style="font-size:0.6rem;"></i>
                                                                <span class="loc-text">Locating...</span>
                                                            </div>
                                                        </span>
                                                        <span id="badgeLunchOut"
                                                            style="display:none; flex-direction:column; align-items:flex-start; gap:2px; background:#fef3c7; color:#b45309; padding:8px 16px; border-radius:14px; font-weight:700; font-size:0.85rem; border:1px solid #fde68a;">
                                                            <div style="display:flex; align-items:center; gap:6px;">
                                                                <i class="fas fa-check-circle"></i> Lunch Out: <span
                                                                    id="badgeLunchOutVal"></span>
                                                            </div>
                                                            <div id="badgeLunchOutLoc"
                                                                style="font-size:0.65rem; color:#b45309; font-weight:500; display:flex; align-items:center; gap:4px; margin-left:20px;">
                                                                <i class="fas fa-map-marker-alt"
                                                                    style="font-size:0.6rem;"></i>
                                                                <span class="loc-text">Locating...</span>
                                                            </div>
                                                        </span>
                                                        <span id="badgeOutTime"
                                                            style="display:none; flex-direction:column; align-items:flex-start; gap:2px; background:#fee2e2; color:#991b1b; padding:8px 16px; border-radius:14px; font-weight:700; font-size:0.85rem; border:1px solid #fecaca;">
                                                            <div style="display:flex; align-items:center; gap:6px;">
                                                                <i class="fas fa-check-circle"></i> <span
                                                                    id="badgeOutTimeVal"></span>
                                                            </div>
                                                            <div id="badgeOutTimeLoc"
                                                                style="font-size:0.65rem; color:#b91c1c; font-weight:500; display:flex; align-items:center; gap:4px; margin-left:20px;">
                                                                <i class="fas fa-map-marker-alt"
                                                                    style="font-size:0.6rem;"></i>
                                                                <span class="loc-text">Locating...</span>
                                                            </div>
                                                        </span>
                                                    </div>
                                        </asp:Panel>

                                        <asp:Panel ID="pnlSectionLeave" CssClass="conditional-section" runat="server"
                                            Visible="False">
                                            <div class="form-row">
                                                <div class="form-group">
                                                    <label>From Date</label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="txtLeaveFromDate" runat="server"
                                                            CssClass="form-input datepicker" placeholder="dd/mm/yyyy" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                </div>
                                                <div class="form-group">
                                                    <label>To Date</label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="txtLeaveToDate" runat="server"
                                                            CssClass="form-input datepicker" placeholder="dd/mm/yyyy" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="form-group">
                                                <label>Reason for Leave</label>
                                                <asp:TextBox ID="txtLeaveReason" runat="server" CssClass="form-input"
                                                    Placeholder="e.g., Medical checkup"></asp:TextBox>
                                            </div>
                                        </asp:Panel>

                                        <asp:Panel ID="pnlSectionHalfDay" CssClass="conditional-section" runat="server"
                                            Visible="False">
                                            <div class="form-group" style="margin-top: 12px;">
                                                <label>Reason for Half Day</label>
                                                <asp:TextBox ID="txtHalfDayReason" runat="server" CssClass="form-input"
                                                    Placeholder="e.g., Emergency at home"></asp:TextBox>
                                            </div>
                                        </asp:Panel>

                                        <asp:Panel ID="pnlSectionOnDuty" CssClass="conditional-section" runat="server"
                                            Visible="False">
                                            <!-- Row 1: Purpose & Add Purpose -->
                                            <div class="form-row">
                                                <div class="form-group" style="flex:1;">
                                                    <label>Purpose</label>
                                                    <asp:DropDownList ID="ddlOnDutyPurpose" runat="server"
                                                        CssClass="form-select">
                                                        <asp:ListItem Text="Select..." Value=""></asp:ListItem>
                                                        <asp:ListItem Text="Client Meeting" Value="Client Meeting">
                                                        </asp:ListItem>
                                                        <asp:ListItem Text="Site Visit" Value="Site Visit">
                                                        </asp:ListItem>
                                                        <asp:ListItem Text="Banking" Value="Banking"></asp:ListItem>
                                                        <asp:ListItem Text="Purchase" Value="Purchase"></asp:ListItem>
                                                    </asp:DropDownList>
                                                </div>
                                                <div class="form-group" style="flex:1;">
                                                    <label>Add New Purpose</label>
                                                    <div style="display:flex; gap:8px;">
                                                        <asp:TextBox ID="txtNewOnDutyPurpose" runat="server"
                                                            CssClass="form-input" Placeholder="Type and click +">
                                                        </asp:TextBox>
                                                        <asp:LinkButton ID="btnAddOnDutyPurpose" runat="server"
                                                            CssClass="btn-save"
                                                            Style="padding:8px 12px; width:auto; border-radius:8px;"
                                                            OnClick="btnAddOnDutyPurpose_Click">
                                                            <i class="fas fa-plus"></i>
                                                        </asp:LinkButton>
                                                    </div>
                                                </div>
                                            </div>

                                            <!-- Row 2: In/Out Times -->
                                            <div class="form-row">
                                                <div class="form-group">
                                                    <label>In Time</label>
                                                    <asp:TextBox ID="txtOnDutyInTime" runat="server"
                                                        CssClass="form-input" TextMode="Time"></asp:TextBox>
                                                </div>
                                                <div class="form-group">
                                                    <label>Out Time</label>
                                                    <asp:TextBox ID="txtOnDutyOutTime" runat="server"
                                                        CssClass="form-input" TextMode="Time"></asp:TextBox>
                                                </div>
                                            </div>

                                            <!-- Row 3: Places -->
                                            <div class="form-row">
                                                <div class="form-group">
                                                    <label>From Place</label>
                                                    <asp:TextBox ID="txtFromPlace" runat="server" CssClass="form-input"
                                                        Placeholder="e.g., Office"></asp:TextBox>
                                                </div>
                                                <div class="form-group">
                                                    <label>To Place</label>
                                                    <asp:TextBox ID="txtToPlace" runat="server" CssClass="form-input"
                                                        Placeholder="e.g., Client Site"></asp:TextBox>
                                                </div>
                                                </div>
                                        </asp:Panel>

                                        <%-- WFH: Simple In/Out time entry (no camera required) --%>
                                        <asp:Panel ID="pnlSectionWFH" CssClass="conditional-section" runat="server" Visible="False">
                                            <div style="background:linear-gradient(135deg,#f5f3ff,#ede9fe); border:1px solid #c4b5fd; border-radius:12px; padding:16px; margin-top:10px;">
                                                <div style="display:flex; align-items:center; gap:10px; margin-bottom:14px;">
                                                    <div style="width:32px; height:32px; background:linear-gradient(135deg,#4f46e5,#7c3aed); border-radius:8px; display:flex; align-items:center; justify-content:center;">
                                                        <i class="fas fa-home" style="color:white; font-size:0.9rem;"></i>
                                                    </div>
                                                    <span style="font-weight:700; color:#4f46e5; font-size:0.95rem;">Work From Home &mdash; Enter your work hours</span>
                                                </div>
                                                <div class="form-row">
                                                    <div class="form-group">
                                                        <label style="color:#4f46e5; font-weight:600;">
                                                            <i class="fas fa-clock" style="margin-right:5px;"></i>In Time
                                                        </label>
                                                        <div class="input-with-icon">
                                                            <asp:TextBox ID="txtWFHInTime" runat="server"
                                                                CssClass="form-input" TextMode="Time"
                                                                style="border-color:#c4b5fd; background:#faf5ff; cursor:pointer;"
                                                                onclick="this.showPicker()"></asp:TextBox>
                                                            <i class="fas fa-clock" style="color:#7c3aed; cursor:pointer; pointer-events:auto;"
                                                                onclick="document.getElementById('<%= txtWFHInTime.ClientID %>').showPicker();"></i>
                                                        </div>
                                                    </div>
                                                    <div class="form-group">
                                                        <label style="color:#4f46e5; font-weight:600;">
                                                            <i class="fas fa-clock" style="margin-right:5px;"></i>Out Time
                                                        </label>
                                                        <div class="input-with-icon">
                                                            <asp:TextBox ID="txtWFHOutTime" runat="server"
                                                                CssClass="form-input" TextMode="Time"
                                                                style="border-color:#c4b5fd; background:#faf5ff; cursor:pointer;"
                                                                onclick="this.showPicker()"></asp:TextBox>
                                                            <i class="fas fa-clock" style="color:#7c3aed; cursor:pointer; pointer-events:auto;"
                                                                onclick="document.getElementById('<%= txtWFHOutTime.ClientID %>').showPicker();"></i>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </asp:Panel>

                                    </div>
                                </div>
                                <asp:Panel ID="pnlModalFooter" runat="server" CssClass="modal-footer">
                                    <asp:Button ID="btnCancelModal" runat="server" Text="Cancel"
                                        CssClass="btn-cancel" />
                                    <asp:Button ID="btnSaveAttendance" runat="server" Text="Save" CssClass="btn-save" />
                                </asp:Panel>
                            </div>
                        </asp:Panel>
                        <%-- Calendar section merged into same UpdatePanel --%>
                            <div class="container-fluid py-4">
                                <div
                                    class="content-header d-flex flex-column flex-md-row justify-content-between align-items-md-end mb-4 gap-3">
                                    <div class="dashboard-title">
                                        <h1 class="h3 mb-1 text-dark fw-bold">Attendance Entry</h1>
                                        <p class="text-muted mb-0">View and manage your attendance records and requests.
                                        </p>
                                    </div>
                                    <div class="header-actions d-flex gap-2 align-items-center">
                                        <asp:LinkButton ID="btnApplyRequest" runat="server"
                                            CssClass="btn btn-primary-indigo text-white d-flex align-items-center gap-2 shadow-sm py-2 px-3 fw-bold rounded-3"
                                            OnClientClick="openApplyReq(); return false;">
                                            <i class="fas fa-paper-plane"></i> <span>APPLY REQUEST</span>
                                        </asp:LinkButton>
                                        <div class="date-display shadow-sm">
                                            <asp:Label ID="CurrentDateLabel" runat="server" ClientIDMode="Static">
                                                Monday, February 23, 2026</asp:Label>
                                        </div>
                                    </div>
                                </div>

                                <div
                                    class="header-section d-flex flex-column flex-md-row justify-content-center align-items-center mb-4">
                                    <div
                                        class="month-nav-container d-flex align-items-center justify-content-center gap-2">
                                        <asp:LinkButton ID="btnPrevMonth" runat="server" CommandName="ChangeMonth"
                                            CommandArgument="-1" CssClass="nav-btn shadow-sm">
                                            <i class="fas fa-chevron-left"></i>
                                        </asp:LinkButton>
                                        <asp:Label ID="lblMonthDisplay" runat="server"
                                            CssClass="h3 fw-bold text-dark mx-3 mb-0 text-center"
                                            style="min-width: 200px;">March 2026</asp:Label>
                                        <asp:LinkButton ID="btnNextMonth" runat="server" CommandName="ChangeMonth"
                                            CommandArgument="1" CssClass="nav-btn shadow-sm">
                                            <i class="fas fa-chevron-right"></i>
                                        </asp:LinkButton>
                                    </div>
                                </div>

                                <div
                                    class="emp-info-bar d-none d-sm-flex shadow-sm border p-3 rounded-4 bg-white align-items-center gap-3 mb-4">
                                    <div class="emp-profile-avatar shadow-sm d-flex align-items-center justify-content-center fw-bold text-primary bg-light rounded-circle"
                                        style="width:60px; height:60px; font-size:1.2rem; border: 2px solid #e2e8f0;">
                                        <asp:Literal ID="litEmpInitials" runat="server">UV</asp:Literal>
                                    </div>
                                    <div class="emp-details text-center text-sm-start flex-grow-1">
                                        <div class="emp-name h5 fw-bold text-dark mb-1">
                                            <asp:Literal ID="litEmpName" runat="server">Uva</asp:Literal>
                                        </div>
                                        <div
                                            class="emp-meta d-flex flex-wrap justify-content-center justify-content-sm-start gap-3">
                                            <span class="small text-muted fw-semibold"><i
                                                    class="fas fa-id-badge text-primary me-1"></i>
                                                <asp:Literal ID="litEmpId" runat="server">-</asp:Literal>
                                            </span>
                                            <span class="small text-muted fw-semibold"><i
                                                    class="fas fa-briefcase text-primary me-1"></i>
                                                <asp:Literal ID="litEmpRole" runat="server">-</asp:Literal>
                                            </span>
                                            <span class="small text-muted fw-semibold"><i
                                                    class="fas fa-location-dot text-primary me-1"></i>
                                                <asp:Literal ID="litEmpBranch" runat="server">-</asp:Literal>
                                            </span>
                                        </div>
                                    </div>
                                </div>

                                <div class="attendance-card shadow-sm border rounded-4 overflow-hidden bg-white">
                                    <div class="legend-bar p-3 border-bottom d-grid d-sm-flex flex-wrap gap-3 align-items-center bg-light"
                                        style="grid-template-columns: repeat(2, 1fr);">
                                        <div class="legend-item small fw-bold text-muted">
                                            <div class="legend-color l-present me-2 shadow-sm"></div> Present
                                        </div>
                                        <div class="legend-item small fw-bold text-muted">
                                            <div class="legend-color l-absent me-2 shadow-sm"></div> Absent
                                        </div>
                                        <div class="legend-item small fw-bold text-muted">
                                            <div class="legend-color l-leave me-2 shadow-sm"></div> Leave
                                        </div>
                                        <div class="legend-item small fw-bold text-muted">
                                            <div class="legend-color l-onduty me-2 shadow-sm"></div> On Duty
                                        </div>
                                        <div class="legend-item small fw-bold text-muted">
                                            <div class="legend-color l-halfday me-2 shadow-sm"></div> Half Day
                                        </div>
                                        <div class="legend-item small fw-bold text-muted">
                                            <div class="legend-color me-2 shadow-sm" style="background:#6F42C11a; border-color:#6F42C14d;"></div> WFH
                                        </div>
                                        <div class="legend-item small fw-bold text-muted">
                                            <div class="legend-color l-missed me-2 shadow-sm"
                                                style="background:#fff7ed; border-color:#f97316;"></div> Missed Log
                                        </div>
                                        <div class="legend-item small fw-bold text-muted">
                                            <div class="legend-color l-cl me-2 shadow-sm"
                                                style="background:#17A2B81a; border-color:#17A2B84d;"></div> CL
                                        </div>
                                        <div class="legend-item small fw-bold text-muted">
                                            <div class="legend-color l-permission me-2 shadow-sm"></div> Permission
                                        </div>
                                        <div class="legend-item small fw-bold text-muted">
                                            <div class="legend-color me-2 shadow-sm" style="background:#6C757D1a; border-color:#6C757D4d;"></div> Comp Off
                                        </div>
                                        <div class="legend-item small fw-bold text-muted">
                                            <div class="legend-color l-holiday me-2 shadow-sm"></div> Holiday
                                        </div>
                                    </div>
                                    <div class="table-responsive">
                                        <div class="calendar-grid p-0">
                                            <div
                                                class="cal-day-header small fw-bold text-uppercase py-3 bg-light border-bottom">
                                                Sun
                                            </div>
                                            <div
                                                class="cal-day-header small fw-bold text-uppercase py-3 bg-light border-bottom">
                                                Mon
                                            </div>
                                            <div
                                                class="cal-day-header small fw-bold text-uppercase py-3 bg-light border-bottom">
                                                Tue
                                            </div>
                                            <div
                                                class="cal-day-header small fw-bold text-uppercase py-3 bg-light border-bottom">
                                                Wed
                                            </div>
                                            <div
                                                class="cal-day-header small fw-bold text-uppercase py-3 bg-light border-bottom">
                                                Thu
                                            </div>
                                            <div
                                                class="cal-day-header small fw-bold text-uppercase py-3 bg-light border-bottom">
                                                Fri
                                            </div>
                                            <div
                                                class="cal-day-header small fw-bold text-uppercase py-3 bg-light border-bottom">
                                                Sat
                                            </div>

                                            <asp:Repeater ID="rptCalendar" runat="server">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="btnDay" runat="server"
                                                        CssClass='<%# GetCalendarDayCss(Container.DataItem) %>'
                                                        CommandName="OpenModal"
                                                        CommandArgument='<%# Eval("DayNumber") %>'
                                                        OnCommand="OpenModal_Calendar_Command"
                                                        Enabled='<%# Eval("IsCurrentMonth") %>'>

                                                        <div class="cal-date-num">
                                                            <%# Eval("DayNumber") %>
                                                        </div>

                                                        <asp:Literal runat="server"
                                                            Text='<%# GetCalendarStatusHtml(Container.DataItem) %>'>
                                                        </asp:Literal>
                                                    </asp:LinkButton>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <!-- MISSED LOG ENTRY BLOCKING POPUP -->
                            <asp:HiddenField ID="hfMissedDate" runat="server" />
                            <asp:HiddenField ID="hfMissedInTime" runat="server" />
                            <asp:HiddenField ID="hfMissedOutTime" runat="server" />
                            <asp:HiddenField ID="hfMissedReason" runat="server" />
                            <asp:Button ID="btnSaveMissedLog" runat="server" Style="display:none;"
                                OnClick="btnSaveMissedLog_Click" />


                            <div id="mleOverlay" class="mle-overlay" style="display:none;">
                                <div class="mle-card">
                                    <button class="mle-close-btn" onclick="mleCloseOverlay(); return false;"
                                        title="Close">
                                        <i class="fas fa-times"></i>
                                    </button>
                                    <div id="mlePanel1">
                                        <div class="mle-icon"><i class="fas fa-clock"></i></div>
                                        <div class="mle-title">Incomplete Log Detected</div>
                                        <div class="mle-desc">
                                            <strong>Login not allowed.</strong>
                                            Your previous day logout was not recorded.<br>
                                            Please submit your missed log entry to continue.
                                        </div>
                                        <div class="mle-prev-info">
                                            <i class="fas fa-calendar-alt"></i>
                                            <div>
                                                <span style="font-weight:800; color:#1e293b;" id="mlePrevDate">Previous
                                                    day</span>
                                                <span style="margin: 0 8px; color: #cbd5e1;">&mdash;</span>
                                                In: <span id="mlePrevIn" style="font-weight:600;">&mdash;</span>
                                                <span style="margin: 0 10px; color: #cbd5e1;">|</span>
                                                Out: <span style="color:#ef4444; font-weight:700;">Not recorded</span>
                                            </div>
                                        </div>
                                        <button class="mle-btn-entry" onclick="mleShowForm(); return false;">
                                            <i class="fas fa-edit"></i> Missed Log Entry
                                        </button>
                                    </div>
                                    <div id="mlePanel2" class="mle-form-panel">
                                        <div class="mle-form-title">&#x1F4DD; Missed Log Entry</div>
                                        <div class="mle-form-sub">Fill in the details for your missed logout.</div>
                                        <div class="mle-field">
                                            <label><i class="fas fa-sign-out-alt me-1"></i>Last Log Out Time</label>
                                            <input type="text" id="mleOutTime" class="mle-input timepicker" placeholder="Select Time" />
                                        </div>
                                        <div class="mle-field">
                                            <label><i class="fas fa-question-circle me-1"></i>Reason for Missed
                                                Log</label>
                                            <select id="mleReason" class="mle-select"
                                                onchange="mleReasonChange(this.value)">
                                                <option value="">&mdash; Select Reason &mdash;</option>
                                                <option value="Forgotten">Forgotten</option>
                                                <option value="OT">OT (Overtime)</option>
                                                <option value="Late Night">Late Night</option>
                                                <option value="Other">Other</option>
                                            </select>
                                        </div>
                                        <div id="mleOtherBox" class="mle-field mle-other-box">
                                            <label><i class="fas fa-pen me-1"></i>Describe Reason</label>
                                            <textarea id="mleOtherText" class="mle-textarea"
                                                placeholder="Type your reason here..."></textarea>
                                        </div>
                                        <button class="mle-btn-send" onclick="mleSend(); return false;">
                                            <i class="fas fa-paper-plane"></i> Send
                                        </button>
                                        <span class="mle-back-link" onclick="mleBackToPanel1()">&larr; Go back</span>
                                    </div>
                                    <div id="mleSuccess" class="mle-success">
                                        <div class="mle-tick"><i class="fas fa-check-circle"></i></div>
                                        <div class="mle-success-title">Log Entry Submitted!</div>
                                        <div class="mle-success-sub">Your missed logout has been recorded.<br>Page will
                                            reload
                                            now...
                                        </div>
                                    </div>
                                    <div id="mlePending" class="mle-success" style="display:none; text-align:center;">
                                        <div class="mle-tick" style="color:#f59e0b;"><i
                                                class="fas fa-hourglass-half"></i></div>
                                        <div class="mle-success-title">Submission Pending</div>
                                        <div class="mle-success-sub">You have already submitted a missed log entry for
                                            this day.<br>
                                            <strong>Please wait for admin approval</strong> to continue with current day
                                            login.
                                        </div>
                                        <button class="mle-btn-entry" style="background:#64748b; margin-top:20px;"
                                            onclick="mleCloseOverlay(); return false;">
                                            <i class="fas fa-times"></i> Close
                                        </button>
                                    </div>
                                </div>
                            </div>

                            <!-- APPLY REQUEST MODAL -->
                            <div id="applyReqOverlay" class="mle-overlay" style="display:none;">
                                <div class="mle-card" style="max-width:500px; padding:30px;">
                                    <button class="mle-close-btn"
                                        onclick="document.getElementById('applyReqOverlay').style.display='none'; window.userClosedModal=true; return false;"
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
                                        <div class="mle-form-sub">Please fill in the details below to submit your
                                            approval
                                            request to the administration.</div>

                                        <div class="mle-field">
                                            <label
                                                style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Employee
                                                Name</label>
                                            <asp:TextBox ID="reqEmpName" runat="server" CssClass="mle-readonly-input"
                                                ReadOnly="true" />
                                        </div>
                                        <div class="mle-row">
                                            <div style="flex:1;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Employee
                                                    ID</label>
                                                <asp:TextBox ID="reqEmpId" runat="server" CssClass="mle-readonly-input"
                                                    ReadOnly="true" />
                                            </div>
                                            <div style="flex:1;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Branch</label>
                                                <asp:TextBox ID="reqBranch" runat="server" CssClass="mle-readonly-input"
                                                    ReadOnly="true" />
                                            </div>
                                        </div>
                                        <div class="mle-row">
                                            <div style="flex:1;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Request
                                                    No</label>
                                                <asp:TextBox ID="reqNo" runat="server" CssClass="mle-readonly-input"
                                                    style="border-left-color:#d97706; color:#d97706;" ReadOnly="true" />
                                            </div>
                                            <div style="flex:1;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Date
                                                    &amp;
                                                    Time</label>
                                                <asp:TextBox ID="reqDateTime" runat="server"
                                                    CssClass="mle-readonly-input" ReadOnly="true" />
                                            </div>
                                        </div>
                                        <div class="mle-field">
                                            <label
                                                style="font-size:0.8rem; font-weight:700; color:#475569; text-transform:uppercase;">Request
                                                Details <span style="color:red;">*</span></label>
                                            <asp:DropDownList ID="reqDetails" runat="server" CssClass="mle-select"
                                                onchange="reqCheckOther(this)">
                                                <asp:ListItem Text="-- Select Request Type --" Value="" />
                                                <asp:ListItem Text="Permission" Value="Permission" />
                                                <asp:ListItem Text="On Leave" Value="Leave" />
                                                <asp:ListItem Text="Onduty" Value="Onduty" />
                                                <asp:ListItem Text="Late Arrival" Value="Late Arrival" />
                                                <asp:ListItem Text="OT Reg" Value="OT Reg" />
                                                <asp:ListItem Text="Time Change" Value="Time Change" />
                                                <asp:ListItem Text="Advance Request" Value="Advance Request" />
                                                <asp:ListItem Text="Comp Off" Value="Comp Off" />
                                                <asp:ListItem Text="Others" Value="Others" />
                                            </asp:DropDownList>
                                        </div>
                                        <div id="reqPermissionPanel"
                                            style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px; background:#f8fafc;">

                                            <!-- Sub-selection toggle -->
                                            <div class="mle-field" style="margin-bottom:20px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#64748b; text-transform:uppercase;">Permission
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
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#64748b;">Permission
                                                        Date</label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="reqPermDate" runat="server"
                                                            CssClass="mle-input datepicker" placeholder="dd/mm/yyyy" onkeypress="return restrictAlphabets(event, 'errPermDate')" oninput="enforceNoAlphabets(this, 'errPermDate')" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                    <span id="errPermDate" style="display:none; color:#ef4444; font-size:0.7rem; font-weight:600; margin-top:4px;">Alphabets are not allowed in Date field.</span>
                                                </div>
                                                <div class="mle-field">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#64748b;">Permission
                                                        Reason</label>

                                                    <span class="perm-reason-header">Add New Reason (Optional)</span>
                                                    <div class="reason-add-row">
                                                        <div style="flex:1; display:flex; flex-direction:column;">
                                                            <asp:TextBox ID="txtNewPersonalReason" runat="server"
                                                                CssClass="mle-input" style="width:100%;"
                                                                Placeholder="Type reason and click +" onkeypress="return restrictNumbers(event, 'errPermReason')" oninput="enforceNoNumbers(this, 'errPermReason')" />
                                                            <span id="errPermReason" style="display:none; color:#ef4444; font-size:0.7rem; font-weight:600; margin-top:4px;">Numbers are not allowed in Reason field.</span>
                                                        </div>
                                                        <asp:LinkButton ID="btnAddPermReason" runat="server"
                                                            CssClass="btn-add-reason"
                                                            OnClientClick="return triggerAddReason('Permission');"
                                                            OnClick="btnAddCustomReason_Click">
                                                            <i class="fas fa-plus"></i>
                                                        </asp:LinkButton>
                                                    </div>

                                                    <span class="perm-reason-header">Select From List</span>
                                                    <asp:DropDownList ID="reqPermReason" runat="server"
                                                        CssClass="mle-select">
                                                        <asp:ListItem Text="-- Select Request Reason --" Value="" />
                                                        <asp:ListItem Text="Sick" Value="Sick" />
                                                        <asp:ListItem Text="Traffic" Value="Traffic" />
                                                        <asp:ListItem Text="Personal Work" Value="Personal" />
                                                        <asp:ListItem Text="Emergency" Value="Emergency" />
                                                    </asp:DropDownList>
                                                </div>
                                                <div class="mle-field">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#64748b;">Details</label>
                                                    <asp:TextBox ID="reqPermDetails" runat="server" CssClass="mle-input"
                                                        Placeholder="Enter additional details..." />
                                                </div>
                                            </div>
                                            <div id="permHoursContainer"
                                                style="border:1px solid #eef2f6; border-radius:12px; padding:15px; background:white; text-align:center;">
                                                <h6
                                                    style="color:#64748b; font-size:0.8rem; font-weight:700; margin-bottom:15px; text-transform:uppercase;">
                                                    Permission Hours</h6>

                                                <div style="display:flex; gap:10px; margin-bottom:15px;">
                                                    <div
                                                        style="flex:1; background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:8px 12px; text-align:left;">
                                                        <label
                                                            style="font-size:0.7rem; font-weight:700; color:#475569; display:block; margin-bottom:2px;">From
                                                            (Time)</label>
                                                        <asp:TextBox ID="reqPermFrom" runat="server"
                                                            CssClass="mle-input timepicker"
                                                            style="border:none; padding:0; height:auto; background:transparent; font-weight:600;"
                                                            placeholder="Select Time" onchange="calcPermHours()" onkeypress="return restrictTimeAlphabets(event)" oninput="enforceTimeAlphabets(this)" />
                                                    </div>
                                                    <div
                                                        style="flex:1; background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:8px 12px; text-align:left;">
                                                        <label
                                                            style="font-size:0.7rem; font-weight:700; color:#475569; display:block; margin-bottom:2px;">To
                                                            (Time)</label>
                                                        <asp:TextBox ID="reqPermTo" runat="server" CssClass="mle-input timepicker"
                                                            style="border:none; padding:0; height:auto; background:transparent; font-weight:600;"
                                                            placeholder="Select Time" onchange="calcPermHours()" onkeypress="return restrictTimeAlphabets(event)" oninput="enforceTimeAlphabets(this)" />
                                                    </div>
                                                </div>

                                                <div id="permSummaryCard"
                                                    style="border:1px solid #e2e8f0; border-radius:10px; background:#f8fafc; text-align:left; overflow:hidden;">
                                                    <div style="padding:10px 15px;">
                                                        <div
                                                            style="display:flex; justify-content:space-between; margin-bottom:8px; border-bottom:1px dashed #cbd5e1; padding-bottom:6px;">
                                                            <span
                                                                style="font-size:0.8rem; font-weight:600; color:#1e293b;">Request
                                                                No:</span>
                                                            <span id="lblSummaryPermReqNo"
                                                                style="font-size:0.8rem; font-weight:700; color:#6366f1;">-</span>
                                                        </div>
                                                        <div
                                                            style="display:flex; justify-content:space-between; margin-bottom:4px;">
                                                            <span
                                                                style="font-size:0.8rem; font-weight:600; color:#1e293b;">Allowed
                                                                Hours:</span>
                                                            <span
                                                                style="font-size:0.8rem; font-weight:700; color:#475569;">2.0
                                                                Hours</span>
                                                        </div>
                                                        <div style="display:flex; justify-content:space-between;">
                                                            <span
                                                                style="font-size:0.8rem; font-weight:600; color:#1e293b;">Taken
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
                                            style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px; line-height:1.5;">

                                            <!-- Leave Type Sub-selection -->
                                            <div class="mle-field" style="margin-bottom:20px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#64748b; text-transform:uppercase;">Selection
                                                    Type</label>
                                                <div style="display:flex; gap:10px; margin-top:8px;">
                                                    <div onclick="toggleLeaveSelection('full')" id="btnLeaveFull"
                                                        class="req-type-pill active">
                                                        <i class="fas fa-calendar-check"></i> Full Day
                                                    </div>
                                                    <div onclick="toggleLeaveSelection('half')" id="btnLeaveHalf"
                                                        class="req-type-pill">
                                                        <i class="fas fa-adjust"></i> Half Day
                                                    </div>
                                                </div>
                                                <asp:HiddenField ID="hfReqLeaveType" runat="server" Value="Full Day" />
                                            </div>

                                            <div class="mle-row">
                                                <div style="flex:1;">
                                                    <label id="lblFromDate"
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">From
                                                        Date <span style="color:red;">*</span></label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="reqLeaveFromDate" runat="server"
                                                            CssClass="mle-input datepicker" placeholder="dd/mm/yyyy"
                                                            onchange="calcLeaveDays()" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                </div>
                                                <div style="flex:1;" id="divLeaveToDateCol">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">To
                                                        Date <span style="color:red;">*</span></label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="reqLeaveToDate" runat="server"
                                                            CssClass="mle-input datepicker" placeholder="dd/mm/yyyy"
                                                            onchange="calcLeaveDays()" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                    <div id="divCalcDays"
                                                        style="text-align:right; font-size:0.75rem; font-weight:600; color:#64748b; margin-top:4px;">
                                                        <span id="lblAutoCalcDays">0 Days</span> <span
                                                            style="font-weight:400;">(Auto
                                                            Calculate)</span>
                                                    </div>
                                                </div>
                                            </div>

                                            <!-- Half Day Date Selection -->
                                            <div class="mle-field" id="divHalfDayDateRow"
                                                style="display:none; margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Date
                                                    <span style="color:red;">*</span></label>
                                                <div class="input-with-icon">
                                                    <asp:TextBox ID="reqHalfDayDate" runat="server"
                                                        CssClass="mle-input datepicker" placeholder="dd/mm/yyyy" />
                                                    <i class="far fa-calendar-alt"></i>
                                                </div>
                                            </div>

                                            <!-- Half Day Timing (Only visible for Half Day) -->
                                            <div id="divHalfDaySettings" style="display:none; margin-bottom:20px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Half
                                                    Day Timing</label>
                                                <div style="display:grid; grid-template-columns:repeat(3, 1fr); gap:8px; margin-top:8px;">
                                                    <div onclick="toggleHalfDayShift('first')" id="btnShiftFirst"
                                                        class="req-type-pill active" style="padding:10px 8px;">
                                                        <i class="fas fa-sun"></i> First Half
                                                    </div>
                                                    <div onclick="toggleHalfDayShift('second')" id="btnShiftSecond"
                                                        class="req-type-pill" style="padding:10px 8px;">
                                                        <i class="fas fa-cloud-sun"></i> Second Half
                                                    </div>
                                                    <div onclick="toggleHalfDayShift('custom')" id="btnShiftCustom"
                                                        class="req-type-pill" style="padding:10px 8px;">
                                                        <i class="fas fa-sliders-h"></i> Custom
                                                    </div>
                                                </div>
                                                <div id="divHalfDayCustomTime" style="display:none; gap:15px; margin-top:10px;">
                                                    <div style="flex:1;">
                                                        <span
                                                            style="font-size:0.65rem; color:#64748b; font-weight:600;">From
                                                            Time</span>
                                                        <asp:TextBox ID="reqHalfDayFrom" runat="server"
                                                            CssClass="mle-input timepicker"
                                                            style="padding:10px;"
                                                            placeholder="Select Time" />
                                                    </div>
                                                    <div style="flex:1;">
                                                        <span
                                                            style="font-size:0.65rem; color:#64748b; font-weight:600;">To
                                                            Time</span>
                                                        <asp:TextBox ID="reqHalfDayTo" runat="server"
                                                            CssClass="mle-input timepicker"
                                                            style="padding:10px;"
                                                            placeholder="Select Time" />
                                                    </div>
                                                </div>
                                                <asp:HiddenField ID="hfHalfDayShift" runat="server" Value="First Half" />
                                            </div>

                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Total
                                                    Days</label>
                                                <div
                                                    style="display:flex; align-items:center; border:1px solid #e2e8f0; border-radius:10px; padding:11px 14px; background:#fff;">
                                                    <span
                                                        style="font-weight:700; color:#475569; flex:1; text-transform:uppercase;">LEAVE</span>
                                                    <span id="txtLeaveTotalDays"
                                                        style="font-weight:700; color:#0f172a;">0
                                                        Days</span>
                                                </div>
                                                <asp:HiddenField ID="reqLeaveDaysHidden" runat="server" />
                                            </div>
                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Leave
                                                    Reason <span style="color:red;">*</span></label>

                                                <span class="perm-reason-header">Add New Reason (Optional)</span>
                                                <div class="reason-add-row">
                                                    <asp:TextBox ID="txtNewLeaveReason" runat="server"
                                                        CssClass="mle-input" style="flex:1;"
                                                        Placeholder="Type reason and click +" />
                                                    <asp:LinkButton ID="btnAddLeaveReason" runat="server"
                                                        CssClass="btn-add-reason"
                                                        OnClientClick="return triggerAddReason('Leave');"
                                                        OnClick="btnAddCustomReason_Click">
                                                        <i class="fas fa-plus"></i>
                                                    </asp:LinkButton>
                                                </div>

                                                <span class="perm-reason-header">Select From List</span>
                                                <asp:DropDownList ID="reqLeaveReason" runat="server"
                                                    CssClass="mle-select">
                                                    <asp:ListItem Text="-- Select Reason --" Value="" />
                                                    <asp:ListItem Text="Sick Leave" Value="Sick Leave" />
                                                    <asp:ListItem Text="Casual Leave" Value="Casual Leave" />
                                                    <asp:ListItem Text="Personal Emergency"
                                                        Value="Personal Emergency" />
                                                    <asp:ListItem Text="Maternity/Paternity Leave"
                                                        Value="Maternity Leave" />
                                                    <asp:ListItem Text="Home Town Visiting"
                                                        Value="Home Town Visiting" />
                                                    <asp:ListItem Text="Other Reason..." Value="Other" />
                                                </asp:DropDownList>
                                            </div>
                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Details</label>
                                                <asp:TextBox ID="reqLeaveDetails" runat="server" CssClass="mle-textarea"
                                                    Placeholder="Enter additional details..." />
                                            </div>
                                            <div class="mle-field">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Attachment
                                                    (Optional)</label>
                                                <div style="border:1.5px dashed #cbd5e1; border-radius:10px; padding:15px; background:#f8fafc; text-align:center; cursor:pointer;"
                                                    onclick="document.getElementById('<%= reqLeaveAttachment.ClientID %>').click()">
                                                    <i class="fas fa-cloud-upload-alt"
                                                        style="color:#64748b; font-size:1.2rem; margin-bottom:5px;"></i>
                                                    <div style="font-weight:600; color:#1e293b; font-size:0.85rem;">
                                                        Upload Document
                                                    </div>
                                                    <div style="font-size:0.7rem; color:#64748b; margin-top:2px;">
                                                        (Attach medical
                                                        certificate or supporting document)</div>
                                                </div>
                                                <asp:FileUpload ID="reqLeaveAttachment" runat="server"
                                                    style="display:none;" />
                                            </div>

                                            <div id="leaveSummaryCard"
                                                style="border:1px solid #e2e8f0; border-radius:12px; background:#f8fafc; overflow:hidden; margin-top:15px;">
                                                <div style="padding:15px;">
                                                    <div
                                                        style="display:flex; justify-content:space-between; margin-bottom:8px; border-bottom:1px dashed #cbd5e1; padding-bottom:6px;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Request
                                                            No:</span>
                                                        <span id="lblSummaryLeaveReqNo"
                                                            style="font-size:0.8rem; font-weight:700; color:#6366f1;">-</span>
                                                    </div>
                                                    <div
                                                        style="display:flex; justify-content:space-between; margin-bottom:4px;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Allowed
                                                            Leaves:</span>
                                                        <span
                                                            style="font-size:0.8rem; font-weight:700; color:#475569;">1.5
                                                            Days/Month</span>
                                                    </div>
                                                    <div style="display:flex; justify-content:space-between;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Requested
                                                            Days:</span>
                                                        <span id="txtSummaryLeaveDays"
                                                            style="font-size:0.8rem; font-weight:700; color:#475569;">0
                                                            Days</span>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <div id="reqOndutyPanel"
                                            style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px; line-height:1.5;">
                                            <div class="mle-row">
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">From
                                                        Date <span style="color:red;">*</span></label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="reqOnDutyFromDate" runat="server"
                                                            CssClass="mle-input datepicker" placeholder="dd/mm/yyyy"
                                                            onchange="calcOnDutyDays()" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                </div>
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">To
                                                        Date <span style="color:red;">*</span></label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="reqOnDutyToDate" runat="server"
                                                            CssClass="mle-input datepicker" placeholder="dd/mm/yyyy"
                                                            onchange="calcOnDutyDays()" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                    <div
                                                        style="text-align:right; font-size:0.75rem; font-weight:600; color:#64748b; margin-top:4px;">
                                                        <span id="lblAutoCalcOnDutyDays">0 Days</span> <span
                                                            style="font-weight:400;">(Auto
                                                            Calculate)</span>
                                                    </div>
                                                    <asp:HiddenField ID="reqOnDutyDaysHidden" runat="server" />
                                                </div>
                                            </div>
                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">On
                                                    Duty Reason <span style="color:red;">*</span></label>

                                                <span class="perm-reason-header">Add New Reason (Optional)</span>
                                                <div class="reason-add-row">
                                                    <asp:TextBox ID="txtNewOnDutyReason" runat="server"
                                                        CssClass="mle-input" style="flex:1;"
                                                        Placeholder="Type reason and click +" />
                                                    <asp:LinkButton ID="btnAddOnDutyReason" runat="server"
                                                        CssClass="btn-add-reason"
                                                        OnClientClick="return triggerAddReason('Onduty');"
                                                        OnClick="btnAddCustomReason_Click">
                                                        <i class="fas fa-plus"></i>
                                                    </asp:LinkButton>
                                                </div>

                                                <span class="perm-reason-header">Select From List</span>
                                                <asp:DropDownList ID="reqOnDutyReason" runat="server"
                                                    CssClass="mle-select">
                                                    <asp:ListItem Text="-- Select Reason --" Value="" />
                                                    <asp:ListItem Text="Client Meeting" Value="Client Meeting" />
                                                    <asp:ListItem Text="Site Visit" Value="Site Visit" />
                                                    <asp:ListItem Text="Training" Value="Training" />
                                                    <asp:ListItem Text="Official Event" Value="Official Event" />
                                                    <asp:ListItem Text="Marketing Work" Value="Marketing Work" />
                                                    <asp:ListItem Text="Other Reason..." Value="Other" />
                                                </asp:DropDownList>
                                            </div>
                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Details</label>
                                                <asp:TextBox ID="reqOnDutyDetails" runat="server"
                                                    CssClass="mle-textarea" Placeholder="Enter additional details..." />
                                            </div>
                                            <div class="mle-field">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Attachment
                                                    (Optional)</label>
                                                <div style="border:1.5px dashed #cbd5e1; border-radius:10px; padding:15px; background:#f8fafc; text-align:center; cursor:pointer;"
                                                    onclick="document.getElementById('<%= reqOnDutyAttachment.ClientID %>').click()">
                                                    <i class="fas fa-cloud-upload-alt"
                                                        style="color:#64748b; font-size:1.2rem; margin-bottom:5px;"></i>
                                                    <div style="font-weight:600; color:#1e293b; font-size:0.85rem;">
                                                        Upload Document
                                                    </div>
                                                    <div style="font-size:0.7rem; color:#64748b; margin-top:2px;">
                                                        (Attach supporting
                                                        documents, if any)</div>
                                                </div>
                                                <asp:FileUpload ID="reqOnDutyAttachment" runat="server"
                                                    style="display:none;" />
                                            </div>

                                            <div id="ondutySummaryCard"
                                                style="border:1px solid #e2e8f0; border-radius:12px; background:#f8fafc; overflow:hidden; margin-top:15px;">
                                                <div style="padding:15px;">
                                                    <div
                                                        style="display:flex; justify-content:space-between; margin-bottom:8px; border-bottom:1px dashed #cbd5e1; padding-bottom:6px;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Request
                                                            No:</span>
                                                        <span id="lblSummaryODReqNo"
                                                            style="font-size:0.8rem; font-weight:700; color:#6366f1;">-</span>
                                                    </div>
                                                    <div style="display:flex; justify-content:space-between;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Duration:</span>
                                                        <span id="txtSummaryODDays"
                                                            style="font-size:0.8rem; font-weight:700; color:#475569;">0
                                                            Days</span>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <div id="reqLateArrivalPanel"
                                            style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px; line-height:1.5;">
                                            <div class="mle-row">
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Late
                                                        Date <span style="color:red;">*</span></label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="reqLateDate" runat="server"
                                                            CssClass="mle-input datepicker" placeholder="dd/mm/yyyy" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                </div>
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Arrival
                                                        Time <span style="color:red;">*</span></label>
                                                    <asp:TextBox ID="reqLateTime" runat="server" CssClass="mle-input timepicker"
                                                        placeholder="Select Time" onchange="updateSummaryData()" />
                                                </div>
                                            </div>
                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Reason
                                                    for Late <span style="color:red;">*</span></label>

                                                <span class="perm-reason-header">Add New Reason (Optional)</span>
                                                <div class="reason-add-row">
                                                    <asp:TextBox ID="txtNewLateReason" runat="server"
                                                        CssClass="mle-input" style="flex:1;"
                                                        Placeholder="Type reason and click +" />
                                                    <asp:LinkButton ID="btnAddLateReason" runat="server"
                                                        CssClass="btn-add-reason"
                                                        OnClientClick="return triggerAddReason('Late');"
                                                        OnClick="btnAddCustomReason_Click">
                                                        <i class="fas fa-plus"></i>
                                                    </asp:LinkButton>
                                                </div>

                                                <span class="perm-reason-header">Select From List</span>
                                                <asp:DropDownList ID="reqLateReason" runat="server"
                                                    CssClass="mle-select">
                                                    <asp:ListItem Text="-- Select Reason --" Value="" />
                                                    <asp:ListItem Text="Traffic Jam" Value="Traffic" />
                                                    <asp:ListItem Text="Weather Conditions"
                                                        Value="Weather Conditions" />
                                                    <asp:ListItem Text="Vehicle Breakdown" Value="Vehicle Breakdown" />
                                                    <asp:ListItem Text="Personal Work" Value="Personal Work" />
                                                    <asp:ListItem Text="Personal Emergency"
                                                        Value="Personal Emergency" />
                                                    <asp:ListItem Text="Other Reason..." Value="Other" />
                                                </asp:DropDownList>
                                            </div>
                                            <div class="mle-field">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Details</label>
                                                <asp:TextBox ID="reqLateDetails" runat="server" CssClass="mle-textarea"
                                                    Placeholder="Enter additional details..." />
                                            </div>

                                            <div id="lateSummaryCard"
                                                style="border:1px solid #e2e8f0; border-radius:12px; background:#f8fafc; overflow:hidden; margin-top:15px;">
                                                <div style="padding:15px;">
                                                    <div
                                                        style="display:flex; justify-content:space-between; margin-bottom:8px; border-bottom:1px dashed #cbd5e1; padding-bottom:6px;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Request
                                                            No:</span>
                                                        <span id="lblSummaryLateReqNo"
                                                            style="font-size:0.8rem; font-weight:700; color:#6366f1;">-</span>
                                                    </div>
                                                    <div style="display:flex; justify-content:space-between;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Arrival
                                                            Time:</span>
                                                        <span id="txtSummaryLateTime"
                                                            style="font-size:0.8rem; font-weight:700; color:#475569;">-</span>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <div id="reqOtRegPanel"
                                            style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px; line-height:1.5;">
                                            <div class="mle-row">
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">OT
                                                        Date <span style="color:red;">*</span></label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="reqOTDate" runat="server"
                                                            CssClass="mle-input datepicker" placeholder="dd/mm/yyyy" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                </div>
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Total
                                                        OT Duration <span style="color:red;">*</span></label>
                                                    <div style="display:flex; gap:10px;">
                                                        <asp:TextBox ID="reqOTHours" runat="server" CssClass="mle-input"
                                                            type="number" min="0" Placeholder="Hrs"
                                                            oninput="updateSummaryData()" style="flex:1;" />
                                                        <asp:TextBox ID="reqOTMinutes" runat="server"
                                                            CssClass="mle-input" type="number" min="0" max="59"
                                                            Placeholder="Mins" oninput="updateSummaryData()"
                                                            style="flex:1;" />
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">OT
                                                    Reason <span style="color:red;">*</span></label>

                                                <span class="perm-reason-header">Add New Reason (Optional)</span>
                                                <div class="reason-add-row">
                                                    <asp:TextBox ID="txtNewOTReason" runat="server" CssClass="mle-input"
                                                        style="flex:1;" Placeholder="Type reason and click +" />
                                                    <asp:LinkButton ID="btnAddOTReason" runat="server"
                                                        CssClass="btn-add-reason"
                                                        OnClientClick="return triggerAddReason('OT');"
                                                        OnClick="btnAddCustomReason_Click">
                                                        <i class="fas fa-plus"></i>
                                                    </asp:LinkButton>
                                                </div>

                                                <span class="perm-reason-header">Select From List</span>
                                                <asp:DropDownList ID="reqOTReason" runat="server" CssClass="mle-select">
                                                    <asp:ListItem Text="-- Select Reason --" Value="" />
                                                    <asp:ListItem Text="Extra Workload" Value="Extra Workload" />
                                                    <asp:ListItem Text="Project Deadline" Value="Project Deadline" />
                                                    <asp:ListItem Text="Covering Shift" Value="Covering Shift" />
                                                    <asp:ListItem Text="Weekend Support" Value="Weekend Support" />
                                                    <asp:ListItem Text="Urgent Pending Work"
                                                        Value="Urgent Pending Work" />
                                                    <asp:ListItem Text="Other Reason..." Value="Other" />
                                                </asp:DropDownList>
                                            </div>
                                            <div class="mle-field">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Details</label>
                                                <asp:TextBox ID="reqOTDetails" runat="server" CssClass="mle-textarea"
                                                    Placeholder="Enter additional details..." />
                                            </div>

                                            <div id="otSummaryCard"
                                                style="border:1px solid #e2e8f0; border-radius:12px; background:#f8fafc; overflow:hidden; margin-top:15px;">
                                                <div style="padding:15px;">
                                                    <div
                                                        style="display:flex; justify-content:space-between; margin-bottom:8px; border-bottom:1px dashed #cbd5e1; padding-bottom:6px;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Request
                                                            No:</span>
                                                        <span id="lblSummaryOTReqNo"
                                                            style="font-size:0.8rem; font-weight:700; color:#6366f1;">-</span>
                                                    </div>
                                                    <div style="display:flex; justify-content:space-between;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Requested
                                                            Hours:</span>
                                                        <span id="txtSummaryOTHours"
                                                            style="font-size:0.8rem; font-weight:700; color:#475569;">0
                                                            Hours</span>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- TIME CHANGE PANEL -->
                                        <div id="reqTimeChangePanel"
                                            style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px; line-height:1.5;">
                                            <div class="mle-row">
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Date
                                                        <span style="color:red;">*</span></label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="reqTCDate" runat="server"
                                                            CssClass="mle-input datepicker" placeholder="dd/mm/yyyy" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                </div>
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Attendance
                                                        Type</label>
                                                    <asp:DropDownList ID="reqTCAttType" runat="server"
                                                        CssClass="mle-select" onchange="updateSummaryData()">
                                                        <asp:ListItem Text="-- Select --" Value="" />
                                                        <asp:ListItem Text="Present" Value="Present" />
                                                        <asp:ListItem Text="Half Day" Value="Half Day" />
                                                        <asp:ListItem Text="On Duty" Value="On Duty" />
                                                    </asp:DropDownList>
                                                </div>
                                            </div>
                                            <div
                                                style="border:1px solid #eef2f6; border-radius:12px; padding:15px; background:#f8fafc; margin-bottom:12px;">
                                                <h6
                                                    style="color:#64748b; font-size:0.8rem; font-weight:700; margin-bottom:12px; text-transform:uppercase;">
                                                    Current Time (as recorded)</h6>
                                                <div style="display:flex; gap:10px;">
                                                    <div
                                                        style="flex:1; background:#fff; border:1px solid #e2e8f0; border-radius:10px; padding:8px 12px;">
                                                        <label
                                                            style="font-size:0.7rem; font-weight:700; color:#475569; display:block; margin-bottom:2px;">Current
                                                            In Time</label>
                                                        <asp:TextBox ID="reqTCCurrentIn" runat="server"
                                                            CssClass="mle-input"
                                                            style="border:none; padding:0; height:auto; background:transparent; font-weight:600; cursor:default;"
                                                            placeholder="No Record" ReadOnly="true" />
                                                    </div>
                                                    <div
                                                        style="flex:1; background:#fff; border:1px solid #e2e8f0; border-radius:10px; padding:8px 12px;">
                                                        <label
                                                            style="font-size:0.7rem; font-weight:700; color:#475569; display:block; margin-bottom:2px;">Current
                                                            Out Time</label>
                                                        <asp:TextBox ID="reqTCCurrentOut" runat="server"
                                                            CssClass="mle-input"
                                                            style="border:none; padding:0; height:auto; background:transparent; font-weight:600; cursor:default;"
                                                            placeholder="No Record" ReadOnly="true" />
                                                    </div>
                                                </div>
                                            </div>
                                            <div
                                                style="border:1px solid #eef2f6; border-radius:12px; padding:15px; background:#fff8ed; margin-bottom:12px;">
                                                <h6
                                                    style="color:#d97706; font-size:0.8rem; font-weight:700; margin-bottom:12px; text-transform:uppercase;">
                                                    Request New Time</h6>
                                                <div style="display:flex; gap:10px;">
                                                    <div
                                                        style="flex:1; background:#fff; border:1px solid #fed7aa; border-radius:10px; padding:8px 12px;">
                                                        <label
                                                            style="font-size:0.7rem; font-weight:700; color:#d97706; display:block; margin-bottom:2px;">New
                                                            In Time <span style="color:red;">*</span></label>
                                                        <asp:TextBox ID="reqTCNewIn" runat="server" CssClass="mle-input timepicker"
                                                            style="border:none; padding:0; height:auto; background:transparent; font-weight:600;"
                                                            placeholder="Select Time" />
                                                    </div>
                                                    <div
                                                        style="flex:1; background:#fff; border:1px solid #fed7aa; border-radius:10px; padding:8px 12px;">
                                                        <label
                                                            style="font-size:0.7rem; font-weight:700; color:#d97706; display:block; margin-bottom:2px;">New
                                                            Out Time</label>
                                                        <asp:TextBox ID="reqTCNewOut" runat="server"
                                                            CssClass="mle-input timepicker"
                                                            style="border:none; padding:0; height:auto; background:transparent; font-weight:600;"
                                                            placeholder="Select Time" />
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Reason
                                                    for Time Change <span style="color:red;">*</span></label>

                                                <span class="perm-reason-header">Add New Reason (Optional)</span>
                                                <div class="reason-add-row">
                                                    <asp:TextBox ID="txtNewTCReason" runat="server" CssClass="mle-input"
                                                        style="flex:1;" Placeholder="Type reason and click +" />
                                                    <asp:LinkButton ID="btnAddTCReason" runat="server"
                                                        CssClass="btn-add-reason"
                                                        OnClientClick="return triggerAddReason('TC');"
                                                        OnClick="btnAddCustomReason_Click">
                                                        <i class="fas fa-plus"></i>
                                                    </asp:LinkButton>
                                                </div>

                                                <span class="perm-reason-header">Select From List</span>
                                                <asp:DropDownList ID="reqTCReason" runat="server" CssClass="mle-select">
                                                    <asp:ListItem Text="-- Select Reason --" Value="" />
                                                    <asp:ListItem Text="Delay in login due to unavoidable circumstances"
                                                        Value="Delay in login due to unavoidable circumstances" />
                                                    <asp:ListItem Text="Missed punch due to technical issue"
                                                        Value="Missed punch due to technical issue" />
                                                    <asp:ListItem Text="Worked beyond shift, requesting time correction"
                                                        Value="Worked beyond shift, requesting time correction" />
                                                    <asp:ListItem Text="Incorrect time recorded, requesting update"
                                                        Value="Incorrect time recorded, requesting update" />
                                                </asp:DropDownList>
                                            </div>

                                            <div id="tcSummaryCard"
                                                style="border:1px solid #e2e8f0; border-radius:12px; background:#f8fafc; overflow:hidden; margin-top:15px;">
                                                <div style="padding:15px;">
                                                    <div
                                                        style="display:flex; justify-content:space-between; margin-bottom:8px; border-bottom:1px dashed #cbd5e1; padding-bottom:6px;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Request
                                                            No:</span>
                                                        <span id="lblSummaryTCReqNo"
                                                            style="font-size:0.8rem; font-weight:700; color:#6366f1;">-</span>
                                                    </div>
                                                    <div style="display:flex; justify-content:space-between;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Type:</span>
                                                        <span id="txtSummaryTCType"
                                                            style="font-size:0.8rem; font-weight:700; color:#475569;">-</span>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>


                                        <!-- ADVANCE REQUEST PANEL -->
                                        <div id="reqAdvancePanel"
                                            style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px; line-height:1.5;">
                                            <div
                                                style="background:linear-gradient(135deg,#fef3c7,#fff8ed); border-radius:10px; padding:12px 15px; margin-bottom:15px; display:flex; align-items:center; gap:10px;">
                                                <span style="font-size:1.5rem; color:#d97706;"><i
                                                        class="fas fa-coins"></i></span>
                                                <div>
                                                    <div style="font-weight:700; color:#92400e; font-size:0.9rem;">
                                                        Salary Advance Request</div>
                                                    <div style="font-size:0.75rem; color:#b45309;">Fill in the details
                                                        below. Approval is subject to management review.</div>
                                                </div>
                                            </div>
                                            <div class="mle-row" id="divFullDayDateRow">
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Advance
                                                        Amount (&#8377;) <span style="color:red;">*</span></label>
                                                    <asp:TextBox ID="reqAdvAmount" runat="server" CssClass="mle-input"
                                                        Placeholder="e.g. 5000" TextMode="Number"
                                                        oninput="updateSummaryData()" />
                                                </div>
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Repayment
                                                        Period <span style="color:red;">*</span></label>
                                                    <asp:DropDownList ID="reqAdvRepayMonths" runat="server"
                                                        CssClass="mle-select">
                                                        <asp:ListItem Text="-- Select Months --" Value="" />
                                                        <asp:ListItem Text="1 Month" Value="1" />
                                                        <asp:ListItem Text="2 Months" Value="2" />
                                                        <asp:ListItem Text="3 Months" Value="3" />
                                                        <asp:ListItem Text="4 Months" Value="4" />
                                                        <asp:ListItem Text="6 Months" Value="6" />
                                                        <asp:ListItem Text="12 Months" Value="12" />
                                                    </asp:DropDownList>
                                                </div>
                                            </div>
                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Repayment
                                                    Mode</label>
                                                <asp:DropDownList ID="reqAdvRepayMode" runat="server"
                                                    CssClass="mle-select">
                                                    <asp:ListItem Text="-- Select Mode --" Value="" />
                                                    <asp:ListItem Text="Monthly Deduction from Salary"
                                                        Value="Salary Deduction" />
                                                    <asp:ListItem Text="Cash Repayment" Value="Cash" />
                                                    <asp:ListItem Text="Bank Transfer" Value="Bank Transfer" />
                                                </asp:DropDownList>
                                            </div>

                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Reason
                                                    for Advance <span style="color:red;">*</span></label>

                                                <span class="perm-reason-header">Add New Reason (Optional)</span>
                                                <div class="reason-add-row">
                                                    <asp:TextBox ID="txtNewAdvReason" runat="server"
                                                        CssClass="mle-input" style="flex:1;"
                                                        Placeholder="Type reason and click +" />
                                                    <asp:LinkButton ID="btnAddAdvReason" runat="server"
                                                        CssClass="btn-add-reason"
                                                        OnClientClick="return triggerAddReason('Advance');"
                                                        OnClick="btnAddCustomReason_Click">
                                                        <i class="fas fa-plus"></i>
                                                    </asp:LinkButton>
                                                </div>

                                                <span class="perm-reason-header">Select From List</span>
                                                <asp:DropDownList ID="reqAdvReason" runat="server"
                                                    CssClass="mle-select">
                                                    <asp:ListItem Text="-- Select Reason --" Value="" />
                                                    <asp:ListItem Text="Medical Emergency" Value="Medical" />
                                                    <asp:ListItem Text="Education Fees" Value="Education" />
                                                    <asp:ListItem Text="House Rent" Value="House Rent" />
                                                    <asp:ListItem Text="Travel Expenses" Value="Travel" />
                                                    <asp:ListItem Text="Personal Work" Value="Personal" />
                                                    <asp:ListItem Text="Other Reason..." Value="Other" />
                                                </asp:DropDownList>
                                            </div>

                                            <div class="mle-field">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Additional
                                                    Details</label>
                                                <asp:TextBox ID="reqAdvDetails" runat="server" CssClass="mle-textarea"
                                                    TextMode="MultiLine"
                                                    Placeholder="Enter additional details if any..." />
                                            </div>

                                            <div id="advSummaryCard"
                                                style="border:1px solid #e2e8f0; border-radius:12px; background:#f8fafc; overflow:hidden; margin-top:15px;">
                                                <div style="padding:15px;">
                                                    <div
                                                        style="display:flex; justify-content:space-between; margin-bottom:8px; border-bottom:1px dashed #cbd5e1; padding-bottom:6px;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Request
                                                            No:</span>
                                                        <span id="lblSummaryAdvReqNo"
                                                            style="font-size:0.8rem; font-weight:700; color:#6366f1;">-</span>
                                                    </div>
                                                    <div style="display:flex; justify-content:space-between;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Amount:</span>
                                                        <span id="txtSummaryAdvAmount"
                                                            style="font-size:0.8rem; font-weight:700; color:#475569;">&#8377;0</span>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <div id="reqCompOffPanel"
                                            style="display:none; border:1px solid #e2e8f0; border-radius:12px; padding:15px; margin-bottom:18px; line-height:1.5;">
                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Comp-Off Worked Date <span style="color:red;">*</span></label>
                                                <div class="input-with-icon">
                                                    <asp:TextBox ID="reqCompOffWorkedDate" runat="server"
                                                        CssClass="mle-input datepicker" placeholder="dd/mm/yyyy" />
                                                    <i class="far fa-calendar-alt"></i>
                                                </div>
                                            </div>
                                            <div class="mle-row">
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Leave From Date <span style="color:red;">*</span></label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="reqCompOffFromDate" runat="server"
                                                            CssClass="mle-input datepicker" placeholder="dd/mm/yyyy"
                                                            onchange="calcCompOffDays()" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                </div>
                                                <div style="flex:1;">
                                                    <label
                                                        style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Leave To Date <span style="color:red;">*</span></label>
                                                    <div class="input-with-icon">
                                                        <asp:TextBox ID="reqCompOffToDate" runat="server"
                                                            CssClass="mle-input datepicker" placeholder="dd/mm/yyyy"
                                                            onchange="calcCompOffDays()" />
                                                        <i class="far fa-calendar-alt"></i>
                                                    </div>
                                                    <div
                                                        style="text-align:right; font-size:0.75rem; font-weight:600; color:#64748b; margin-top:4px;">
                                                        <span id="lblAutoCalcCompOffDays">0 Days</span> <span
                                                            style="font-weight:400;">(Auto Calculate)</span>
                                                    </div>
                                                    <asp:HiddenField ID="reqCompOffDaysHidden" runat="server" />
                                                </div>
                                            </div>
                                            <div class="mle-field" style="margin-bottom:15px;">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Reason <span style="color:red;">*</span></label>

                                                <span class="perm-reason-header">Add New Reason (Optional)</span>
                                                <div class="reason-add-row">
                                                    <asp:TextBox ID="txtNewCompOffReason" runat="server"
                                                        CssClass="mle-input" style="flex:1;"
                                                        Placeholder="Type reason and click +" />
                                                    <asp:LinkButton ID="btnAddCompOffReason" runat="server"
                                                        CssClass="btn-add-reason"
                                                        OnClientClick="return triggerAddReason('CompOff');"
                                                        OnClick="btnAddCustomReason_Click">
                                                        <i class="fas fa-plus"></i>
                                                    </asp:LinkButton>
                                                </div>

                                                <span class="perm-reason-header">Select From List</span>
                                                <asp:DropDownList ID="reqCompOffReason" runat="server"
                                                    CssClass="mle-select">
                                                    <asp:ListItem Text="-- Select Reason --" Value="" />
                                                    <asp:ListItem Text="Worked on Weekend" Value="Worked on Weekend" />
                                                    <asp:ListItem Text="Worked on Holiday" Value="Worked on Holiday" />
                                                    <asp:ListItem Text="Extra Shift" Value="Extra Shift" />
                                                    <asp:ListItem Text="Other Reason..." Value="Other" />
                                                </asp:DropDownList>
                                            </div>
                                            <div class="mle-field">
                                                <label
                                                    style="font-size:0.75rem; font-weight:700; color:#475569; text-transform:uppercase;">Details</label>
                                                <asp:TextBox ID="reqCompOffDetails" runat="server" CssClass="mle-textarea"
                                                    Placeholder="Enter additional details..." />
                                            </div>

                                            <div id="compOffSummaryCard"
                                                style="border:1px solid #e2e8f0; border-radius:12px; background:#f8fafc; overflow:hidden; margin-top:15px;">
                                                <div style="padding:15px;">
                                                    <div
                                                        style="display:flex; justify-content:space-between; margin-bottom:8px; border-bottom:1px dashed #cbd5e1; padding-bottom:6px;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Request No:</span>
                                                        <span id="lblSummaryCompOffReqNo"
                                                            style="font-size:0.8rem; font-weight:700; color:#6366f1;">-</span>
                                                    </div>
                                                    <div style="display:flex; justify-content:space-between;">
                                                        <span
                                                            style="font-size:0.8rem; font-weight:600; color:#1e293b;">Duration:</span>
                                                        <span id="txtSummaryCompOffDays"
                                                            style="font-size:0.8rem; font-weight:700; color:#475569;">0 Days</span>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <div id="reqOtherBox" class="mle-field mle-other-box" style="margin-top:-5px;">
                                            <label
                                                style="font-size:0.8rem; font-weight:700; color:#475569; text-transform:uppercase;">Please
                                                Specify Details <span style="color:red;">*</span></label>
                                            <asp:TextBox ID="reqOtherText" runat="server" CssClass="mle-textarea"
                                                TextMode="MultiLine" Placeholder="Type your specific request here...">
                                            </asp:TextBox>
                                        </div>
                                        <asp:HiddenField ID="hfNewReasonCategory" runat="server" />
                                        <asp:HiddenField ID="hfNewReasonText" runat="server" />
                                        <asp:HiddenField ID="hfCustomReasonsJson" runat="server" />

                                        <asp:LinkButton ID="btnSubmitRequest" runat="server"
                                            CssClass="mle-btn-send mt-4" style="padding:15px;"
                                            OnClientClick="return valReq();" OnClick="btnSubmitRequest_Click">
                                            <i class="fas fa-check-circle me-2"></i> <span id="btnSubmitText">Submit to
                                                Approval</span>
                                        </asp:LinkButton>
                                    </div>
                                </div>
                            </div>

                            <!-- UNIQUE CUSTOM ALERT MODAL -->
                            <div id="uniqueAlertOverlay" class="mle-overlay" style="display:none; z-index:200000;">
                                <div class="mle-card" style="max-width:400px; padding:40px 30px; border-radius:40px;">
                                    <div id="uniqueAlertIcon" class="mle-icon"
                                        style="background:#fee2e2; color:#ef4444; width:70px; height:70px; font-size:1.8rem;">
                                        <i class="fas fa-exclamation-triangle"></i>
                                    </div>
                                    <div id="uniqueAlertTitle" class="mle-title"
                                        style="font-size:1.4rem; margin-bottom:10px;">Attention</div>
                                    <div id="uniqueAlertMessage" class="mle-desc"
                                        style="margin-bottom:30px; font-size:1rem;">Your message goes here.</div>
                                    <button class="mle-btn-entry" onclick="closeUniqueAlert(); return false;"
                                        style="background:#1e293b; box-shadow:0 10px 20px rgba(30,41,59,0.2);">
                                        Got it
                                    </button>
                                </div>
                            </div>
                            </div>
                            </div>
                            </div>
                    </ContentTemplate>
                </asp:UpdatePanel>

                <script type="text/javascript">
                    function updateReqTime() {
                        var now = new Date();
                        var pad = function (n) { return n < 10 ? '0' + n : n; };

                        var hours = now.getHours();
                        var ampm = hours >= 12 ? 'PM' : 'AM';
                        hours = hours % 12;
                        hours = hours ? hours : 12; // the hour '0' should be '12'

                        var formatted = pad(now.getDate()) + '/' + pad(now.getMonth() + 1) + '/' + now.getFullYear() + ' ' + pad(hours) + ':' + pad(now.getMinutes()) + ' ' + ampm;
                        var el = document.getElementById('<%= reqDateTime.ClientID %>');
                        if (el) el.value = formatted;
                    }

                    function calcOnDutyDays() {
                        var fromStr = document.getElementById('<%= reqOnDutyFromDate.ClientID %>').value;
                        var toStr = document.getElementById('<%= reqOnDutyToDate.ClientID %>').value;
                        var lblCalc = document.getElementById('lblAutoCalcOnDutyDays');
                        var hdnTotal = document.getElementById('<%= reqOnDutyDaysHidden.ClientID %>');

                        if (fromStr && toStr) {
                            var d1 = new Date(fromStr);
                            var d2 = new Date(toStr);
                            
                            var diffDays = 0;
                            var currentDate = new Date(d1);
                            
                            // Loop through dates and count non-Sundays
                            while (currentDate <= d2) {
                                if (currentDate.getDay() !== 0) { // 0 is Sunday
                                    diffDays++;
                                }
                                currentDate.setDate(currentDate.getDate() + 1);
                            }

                            if (diffDays > 0) {
                                lblCalc.innerHTML = diffDays + " Days";
                                hdnTotal.value = diffDays;
                            } else {
                                lblCalc.innerHTML = "0 Days";
                                hdnTotal.value = "0";
                            }
                        } else {
                            lblCalc.innerHTML = "0 Days";
                            hdnTotal.value = "0";
                        }
                        updateSummaryData();
                    }

                    function calcCompOffDays() {
                        var fromStr = document.getElementById('<%= reqCompOffFromDate.ClientID %>').value;
                        var toStr = document.getElementById('<%= reqCompOffToDate.ClientID %>').value;
                        var lblCalc = document.getElementById('lblAutoCalcCompOffDays');
                        var hdnTotal = document.getElementById('<%= reqCompOffDaysHidden.ClientID %>');

                        if (fromStr && toStr) {
                            var d1 = new Date(fromStr);
                            var d2 = new Date(toStr);
                            
                            var diffDays = 0;
                            var currentDate = new Date(d1);
                            
                            // Loop through dates and count non-Sundays
                            while (currentDate <= d2) {
                                if (currentDate.getDay() !== 0) { // 0 is Sunday
                                    diffDays++;
                                }
                                currentDate.setDate(currentDate.getDate() + 1);
                            }

                            if (diffDays > 0) {
                                lblCalc.innerHTML = diffDays + " Days";
                                hdnTotal.value = diffDays;
                            } else {
                                lblCalc.innerHTML = "0 Days";
                                hdnTotal.value = "0";
                            }
                        } else {
                            lblCalc.innerHTML = "0 Days";
                            hdnTotal.value = "0";
                        }
                        updateSummaryData();
                    }

                    function calcLeaveDays() {
                        var fromStr = document.getElementById('<%= reqLeaveFromDate.ClientID %>').value;
                        var toStr = document.getElementById('<%= reqLeaveToDate.ClientID %>').value;
                        var lblCalc = document.getElementById('lblAutoCalcDays');
                        var lblTotal = document.getElementById('txtLeaveTotalDays');
                        var hdnTotal = document.getElementById('<%= reqLeaveDaysHidden.ClientID %>');

                        if (fromStr && toStr) {
                            var d1 = new Date(fromStr);
                            var d2 = new Date(toStr);
                            
                            var diffDays = 0;
                            var currentDate = new Date(d1);
                            
                            // Loop through dates and count non-Sundays
                            while (currentDate <= d2) {
                                if (currentDate.getDay() !== 0) { // 0 is Sunday
                                    diffDays++;
                                }
                                currentDate.setDate(currentDate.getDate() + 1);
                            }

                            if (diffDays > 0) {
                                lblCalc.innerHTML = diffDays + " Days";
                                lblTotal.innerHTML = diffDays + " Days";
                                hdnTotal.value = diffDays;
                            } else {
                                lblCalc.innerHTML = "0 Days";
                                lblTotal.innerHTML = "0 Days";
                                hdnTotal.value = "0";
                            }
                        } else {
                            lblCalc.innerHTML = "0 Days";
                            lblTotal.innerHTML = "0 Days";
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
                        var compOffPanel = document.getElementById('reqCompOffPanel');

                        // Reset panels
                        otherBox.classList.remove('show');
                        permPanel.style.display = 'none';
                        leavePanel.style.display = 'none';
                        ondutyPanel.style.display = 'none';
                        latePanel.style.display = 'none';
                        otPanel.style.display = 'none';
                        if (compOffPanel) compOffPanel.style.display = 'none';
                        if (tcPanel) tcPanel.style.display = 'none';
                        var advPanel = document.getElementById('reqAdvancePanel');
                        if (advPanel) advPanel.style.display = 'none';

                        if (selectObj.value === 'Others') {
                            otherBox.classList.add('show');
                        } else if (selectObj.value === 'Comp Off') {
                            if (compOffPanel) compOffPanel.style.display = 'block';
                        } else if (selectObj.value === 'Permission') {
                            permPanel.style.display = 'block';
                            togglePermType('duty'); // Default to duty
                        } else if (selectObj.value === 'Leave') {
                            leavePanel.style.display = 'block';
                            toggleLeaveSelection('full'); // Default to full day
                        } else if (selectObj.value === 'Onduty') {
                            ondutyPanel.style.display = 'block';
                        } else if (selectObj.value === 'Late Arrival') {
                            latePanel.style.display = 'block';
                        } else if (selectObj.value === 'OT Reg') {
                            otPanel.style.display = 'block';
                        } else if (selectObj.value === 'Time Change') {
                            if (tcPanel) {
                                tcPanel.style.display = 'block';
                                updateShiftTimes();
                            }
                        } else if (selectObj.value === 'Advance Request') {
                            if (advPanel) advPanel.style.display = 'block';
                        } else {
                            tbOther.value = "";
                        }

                        // Re-init pickers for newly shown panel
                        initDatePickers();
                        updateSummaryData();
                    }

                    // Toggles between Duty and Personal Permission
                    function togglePermType(type) {
                        var btnDuty = document.getElementById('btnPermDuty');
                        var btnPersonal = document.getElementById('btnPermPersonal');
                        var ddlReason = document.getElementById('<%= reqPermReason.ClientID %>');
                        var hfType = document.getElementById('<%= hfPermType.ClientID %>');
                        var hoursContainer = document.getElementById('permHoursContainer');
                        var summaryCard = document.getElementById('permSummaryCard');
                        var hfJson = document.getElementById('<%= hfCustomReasonsJson.ClientID %>');

                        hfType.value = type === 'duty' ? 'Duty' : 'Personal';
                        var category = type === 'duty' ? 'PermissionDuty' : 'PermissionPersonal';

                        if (type === 'duty') {
                            btnDuty.classList.add('active');
                            btnPersonal.classList.remove('active');
                            if (hoursContainer) hoursContainer.style.display = 'block';
                            if (summaryCard) summaryCard.style.display = 'block';
                        } else {
                            btnPersonal.classList.add('active');
                            btnDuty.classList.remove('active');
                            if (hoursContainer) hoursContainer.style.display = 'block';
                            if (summaryCard) summaryCard.style.display = 'block';
                        }
                        calcPermHours();

                        // Load reasons from JSON
                        ddlReason.innerHTML = '';
                        var defaultOpt = document.createElement('option');
                        defaultOpt.text = '-- Select Request Reason --';
                        defaultOpt.value = '';
                        ddlReason.add(defaultOpt);

                        try {
                            var reasonsObj = JSON.parse(hfJson.value);
                            var list = reasonsObj[category] || [];
                            list.forEach(function (r) {
                                var o = document.createElement('option');
                                o.text = r;
                                o.value = r;
                                ddlReason.add(o);
                            });
                        } catch (e) { console.error('Error parsing reasons JSON', e); }
                    }

                    function toggleLeaveSelection(type) {
                        var btnFull = document.getElementById('btnLeaveFull');
                        var btnHalf = document.getElementById('btnLeaveHalf');
                        var hfLeaveType = document.getElementById('<%= hfReqLeaveType.ClientID %>');

                        var txtFrom = document.getElementById('<%= reqLeaveFromDate.ClientID %>');
                        var divFullDates = txtFrom ? txtFrom.closest('.mle-row') : null;
                        var divHalfDate = document.getElementById('divHalfDayDateRow');
                        var divHalfTiming = document.getElementById('divHalfDaySettings');
                        var lblTotal = document.getElementById('txtLeaveTotalDays');
                        var hdnTotal = document.getElementById('<%= reqLeaveDaysHidden.ClientID %>');

                        if (type === 'full') {
                            btnFull.classList.add('active');
                            btnHalf.classList.remove('active');
                            hfLeaveType.value = "Full Day";

                            if (divFullDates) divFullDates.style.display = '';
                            if (divHalfDate) divHalfDate.style.display = 'none';
                            if (divHalfTiming) divHalfTiming.style.display = 'none';
                            calcLeaveDays();
                        } else {
                            btnFull.classList.remove('active');
                            btnHalf.classList.add('active');
                            hfLeaveType.value = "Half Day";

                            if (divFullDates) divFullDates.style.display = 'none';
                            if (divHalfDate) divHalfDate.style.display = '';
                            if (divHalfTiming) divHalfTiming.style.display = 'block';
                            toggleHalfDayShift('first');
                            lblTotal.innerHTML = "0.5 Days";
                            hdnTotal.value = "0.5";
                        }
                    }

                    function toggleHalfDayShift(shift) {
                        var btnFirst = document.getElementById('btnShiftFirst');
                        var btnSecond = document.getElementById('btnShiftSecond');
                        var btnCustom = document.getElementById('btnShiftCustom');
                        var customTime = document.getElementById('divHalfDayCustomTime');
                        var hfShift = document.getElementById('<%= hfHalfDayShift.ClientID %>');
                        var fromEl = document.getElementById('<%= reqHalfDayFrom.ClientID %>');
                        var toEl = document.getElementById('<%= reqHalfDayTo.ClientID %>');
                        function setHalfDayTime(el, value) {
                            if (!el) return;
                            if (el._flatpickr) {
                                el._flatpickr.setDate(value, false, "H:i");
                            } else {
                                el.value = value;
                            }
                        }

                        if (shift === 'first') {
                            if (btnFirst) btnFirst.classList.add('active');
                            if (btnSecond) btnSecond.classList.remove('active');
                            if (btnCustom) btnCustom.classList.remove('active');
                            if (customTime) customTime.style.display = 'none';
                            if (hfShift) hfShift.value = "First Half";
                            setHalfDayTime(fromEl, "09:30");
                            setHalfDayTime(toEl, "13:30");
                        } else if (shift === 'second') {
                            if (btnFirst) btnFirst.classList.remove('active');
                            if (btnSecond) btnSecond.classList.add('active');
                            if (btnCustom) btnCustom.classList.remove('active');
                            if (customTime) customTime.style.display = 'none';
                            if (hfShift) hfShift.value = "Second Half";
                            setHalfDayTime(fromEl, "14:00");
                            setHalfDayTime(toEl, "18:00");
                        } else {
                            if (btnFirst) btnFirst.classList.remove('active');
                            if (btnSecond) btnSecond.classList.remove('active');
                            if (btnCustom) btnCustom.classList.add('active');
                            if (customTime) customTime.style.display = 'flex';
                            if (hfShift) hfShift.value = "Custom";
                        }
                    }

                    function triggerAddReason(category) {
                        var txtId = '';
                        if (category === 'Permission') {
                            var hfType = document.getElementById('<%= hfPermType.ClientID %>').value;
                            category = (hfType === 'Personal' ? 'PermissionPersonal' : 'PermissionDuty');
                            txtId = '<%= txtNewPersonalReason.ClientID %>';
                        } else if (category === 'Leave') {
                            txtId = '<%= txtNewLeaveReason.ClientID %>';
                        } else if (category === 'Onduty') {
                            txtId = '<%= txtNewOnDutyReason.ClientID %>';
                        } else if (category === 'Late') {
                            txtId = '<%= txtNewLateReason.ClientID %>';
                        } else if (category === 'OT') {
                            txtId = '<%= txtNewOTReason.ClientID %>';
                        } else if (category === 'TC') {
                            txtId = '<%= txtNewTCReason.ClientID %>';
                        } else if (category === 'Advance') {
                            txtId = '<%= txtNewAdvReason.ClientID %>';
                        } else if (category === 'CompOff') {
                            txtId = '<%= txtNewCompOffReason.ClientID %>';
                        }

                        var txtInput = document.getElementById(txtId);
                        var val = txtInput.value.trim();
                        if (!val) {
                            alert('Please enter a reason to add.');
                            return false;
                        }

                        document.getElementById('<%= hfNewReasonCategory.ClientID %>').value = category;
                        document.getElementById('<%= hfNewReasonText.ClientID %>').value = val;
                        return true;
                    }

                    // Keeping individual functions for backward compatibility if needed, 
                    // but they now just trigger the server-side save.
                    function addCustomReason() { if (triggerAddReason('Permission')) document.getElementById('<%= btnAddPermReason.ClientID %>').click(); }
                    function addCustomLeaveReason() { if (triggerAddReason('Leave')) document.getElementById('<%= btnAddLeaveReason.ClientID %>').click(); }
                    function addCustomOnDutyReason() { if (triggerAddReason('Onduty')) document.getElementById('<%= btnAddOnDutyReason.ClientID %>').click(); }
                    function addCustomLateReason() { if (triggerAddReason('Late')) document.getElementById('<%= btnAddLateReason.ClientID %>').click(); }
                    function addCustomOTReason() { if (triggerAddReason('OT')) document.getElementById('<%= btnAddOTReason.ClientID %>').click(); }
                    function addCustomTCReason() { if (triggerAddReason('TC')) document.getElementById('<%= btnAddTCReason.ClientID %>').click(); }
                    function addCustomAdvReason() { if (triggerAddReason('Advance')) document.getElementById('<%= btnAddAdvReason.ClientID %>').click(); }
                    function addCustomCompOffReason() { if (triggerAddReason('CompOff')) document.getElementById('<%= btnAddCompOffReason.ClientID %>').click(); }

                    function updateSummaryData() {
                        var reqNum = document.getElementById('<%= reqNo.ClientID %>').value;

                        // Update all Request No labels
                        var labels = ['lblSummaryPermReqNo', 'lblSummaryLeaveReqNo', 'lblSummaryODReqNo',
                            'lblSummaryLateReqNo', 'lblSummaryOTReqNo', 'lblSummaryTCReqNo', 'lblSummaryAdvReqNo', 'lblSummaryCompOffReqNo'];
                        labels.forEach(function (id) {
                            var el = document.getElementById(id);
                            if (el) el.textContent = reqNum;
                        });

                        // Update specific field values in summaries
                        var leaveDaysH = document.getElementById('<%= reqLeaveDaysHidden.ClientID %>');
                        if (leaveDaysH) {
                            var lblLeaveDays = document.getElementById('txtSummaryLeaveDays');
                            if (lblLeaveDays) lblLeaveDays.textContent = (leaveDaysH.value || "0") + " Days";
                        }

                        var odDaysH = document.getElementById('<%= reqOnDutyDaysHidden.ClientID %>');
                        if (odDaysH) {
                            var lblODDays = document.getElementById('txtSummaryODDays');
                            if (lblODDays) lblODDays.textContent = (odDaysH.value || "0") + " Days";
                        }

                        var lateTimeEl = document.getElementById('<%= reqLateTime.ClientID %>');
                        if (lateTimeEl) {
                            var lblLateTime = document.getElementById('txtSummaryLateTime');
                            if (lblLateTime) lblLateTime.textContent = lateTimeEl.value || "-";
                        }

                        var otHoursEl = document.getElementById('<%= reqOTHours.ClientID %>');
                        var otMinsEl = document.getElementById('<%= reqOTMinutes.ClientID %>');
                        if (otHoursEl || otMinsEl) {
                            var lblOTHours = document.getElementById('txtSummaryOTHours');
                            var h = otHoursEl && otHoursEl.value ? otHoursEl.value : "0";
                            var m = otMinsEl && otMinsEl.value ? otMinsEl.value : "0";
                            if (lblOTHours) lblOTHours.textContent = h + " Hrs " + m + " Mins";
                        }

                        var tcTypeEl = document.getElementById('<%= reqTCAttType.ClientID %>');
                        if (tcTypeEl) {
                            var lblTCType = document.getElementById('txtSummaryTCType');
                            if (lblTCType) lblTCType.textContent = tcTypeEl.value || "-";
                        }

                        var advAmountEl = document.getElementById('<%= reqAdvAmount.ClientID %>');
                        if (advAmountEl) {
                            var lblAdvAmount = document.getElementById('txtSummaryAdvAmount');
                            if (lblAdvAmount) lblAdvAmount.textContent = "\u20B9" + (advAmountEl.value || "0");
                        }

                        var compOffDaysH = document.getElementById('<%= reqCompOffDaysHidden.ClientID %>');
                        if (compOffDaysH) {
                            var lblCompOffDays = document.getElementById('txtSummaryCompOffDays');
                            if (lblCompOffDays) lblCompOffDays.textContent = (compOffDaysH.value || "0") + " Days";
                        }
                    }

                    function updateShiftTimes() {
                        var inTime = document.getElementById('<%= hfShiftInTime.ClientID %>').value;
                        var outTime = document.getElementById('<%= hfShiftOutTime.ClientID %>').value;

                        var tcIn = document.getElementById('<%= reqTCCurrentIn.ClientID %>');
                        var tcOut = document.getElementById('<%= reqTCCurrentOut.ClientID %>');

                        if (tcIn && inTime) tcIn.value = inTime;
                        if (tcOut && outTime) tcOut.value = outTime;
                    }

                    function valReq() {
                        var ddl = document.getElementById('<%= reqDetails.ClientID %>');
                        if (ddl.value === "") {
                            alert("Please select a Request Detail type.");
                            ddl.focus();
                            return false;
                        }
                        if (ddl.value === "Leave") {
                            var hfLeaveType = document.getElementById('<%= hfReqLeaveType.ClientID %>').value;
                            if (hfLeaveType === "Half Day") {
                                if (!document.getElementById('<%= reqHalfDayDate.ClientID %>').value) {
                                    alert("Please select Date for Half Day.");
                                    return false;
                                }
                                var hdShift = document.getElementById('<%= hfHalfDayShift.ClientID %>').value;
                                if (hdShift === "Custom") {
                                    if (!document.getElementById('<%= reqHalfDayFrom.ClientID %>').value) {
                                        alert("Please select Half Day From Time.");
                                        return false;
                                    }
                                    if (!document.getElementById('<%= reqHalfDayTo.ClientID %>').value) {
                                        alert("Please select Half Day To Time.");
                                        return false;
                                    }
                                }
                            } else {
                                if (!document.getElementById('<%= reqLeaveFromDate.ClientID %>').value) {
                                    alert("Please select Leave From Date.");
                                    return false;
                                }
                                if (!document.getElementById('<%= reqLeaveToDate.ClientID %>').value) {
                                    alert("Please select Leave To Date.");
                                    return false;
                                }
                            }
                            if (document.getElementById('<%= reqLeaveReason.ClientID %>').value === "") {
                                alert("Please select a Leave Reason.");
                                return false;
                            }
                        } else if (ddl.value === "Onduty") {
                            if (!document.getElementById('<%= reqOnDutyFromDate.ClientID %>').value) {
                                alert("Please select On Duty From Date.");
                                return false;
                            }
                            if (!document.getElementById('<%= reqOnDutyToDate.ClientID %>').value) {
                                alert("Please select On Duty To Date.");
                                return false;
                            }
                            if (document.getElementById('<%= reqOnDutyReason.ClientID %>').value === "") {
                                alert("Please select an On Duty Reason.");
                                return false;
                            }
                        } else if (ddl.value === "Late Arrival") {
                            if (!document.getElementById('<%= reqLateDate.ClientID %>').value) {
                                alert("Please select Late Date.");
                                return false;
                            }
                            if (!document.getElementById('<%= reqLateTime.ClientID %>').value) {
                                alert("Please select Arrival Time.");
                                return false;
                            }
                            if (document.getElementById('<%= reqLateReason.ClientID %>').value === "") {
                                alert("Please select a Reason for being late.");
                                return false;
                            }
                        } else if (ddl.value === "OT Reg") {
                            if (!document.getElementById('<%= reqOTDate.ClientID %>').value) {
                                alert("Please select OT Date.");
                                return false;
                            }
                            var otH = document.getElementById('<%= reqOTHours.ClientID %>').value;
                            var otM = document.getElementById('<%= reqOTMinutes.ClientID %>').value;
                            if (!otH && !otM) {
                                alert("Please enter OT Duration (Hours or Minutes).");
                                return false;
                            }
                            if (document.getElementById('<%= reqOTReason.ClientID %>').value === "") {
                                alert("Please select an OT Reason.");
                                return false;
                            }
                        } else if (ddl.value === "Comp Off") {
                            if (!document.getElementById('<%= reqCompOffWorkedDate.ClientID %>').value) {
                                alert("Please select Comp-Off Worked Date.");
                                return false;
                            }
                            if (!document.getElementById('<%= reqCompOffFromDate.ClientID %>').value) {
                                alert("Please select Leave From Date.");
                                return false;
                            }
                            if (!document.getElementById('<%= reqCompOffToDate.ClientID %>').value) {
                                alert("Please select Leave To Date.");
                                return false;
                            }
                            if (document.getElementById('<%= reqCompOffReason.ClientID %>').value === "") {
                                alert("Please select a Reason for Comp Off.");
                                return false;
                            }
                        } else if (ddl.value === "Others") {
                            var tbOther = document.getElementById('<%= reqOtherText.ClientID %>');
                            if (tbOther.value.trim() === "") {

                                alert("Please specify your details for " + ddl.value + ".");
                                tbOther.focus();
                                return false;
                            }
                        } else if (ddl.value === "Time Change") {
                            if (!document.getElementById('<%= reqTCDate.ClientID %>').value) {
                                alert("Please select a date for Time Change.");
                                return false;
                            }
                            if (!document.getElementById('<%= reqTCNewIn.ClientID %>').value) {
                                alert("Please enter the New In Time.");
                                return false;
                            }
                            if (document.getElementById('<%= reqTCReason.ClientID %>').value === "") {
                                alert("Please select a Reason for Time Change.");
                                return false;
                            }
                        }

                        if (ddl.value === "Permission") {
                            var pDate = document.getElementById('<%= reqPermDate.ClientID %>');
                            var pReason = document.getElementById('<%= reqPermReason.ClientID %>');
                            var pFrom = document.getElementById('<%= reqPermFrom.ClientID %>');
                            var pTo = document.getElementById('<%= reqPermTo.ClientID %>');

                            if (!pDate.value) { showUniqueAlert("Please select Permission Date.", "warning"); pDate.focus(); return false; }
                            if (!pReason.value) { showUniqueAlert("Please select Permission Reason.", "warning"); pReason.focus(); return false; }
                            if (!pFrom.value) { showUniqueAlert("Please select From Time.", "warning"); pFrom.focus(); return false; }
                            if (!pTo.value) { showUniqueAlert("Please select To Time.", "warning"); pTo.focus(); return false; }

                            // 2-Hour Validation
                            var fParts = pFrom.value.split(':');
                            var tParts = pTo.value.split(':');
                            var fMins = parseInt(fParts[0]) * 60 + parseInt(fParts[1]);
                            var tMins = parseInt(tParts[0]) * 60 + parseInt(tParts[1]);
                            var diffMins = tMins - fMins;
                            if (diffMins < 0) diffMins += 24 * 60;
                            var diffHrs = diffMins / 60;

                            if (diffHrs > 2) {
                                showUniqueAlert("Permission cannot exceed 2 hours. If you need more time, please apply for a 'Half Day' via the attendance grid.", "warning");
                                return false;
                            }
                        }
                        return true;
                    }

                    function parseTimeStr(timeStr) {
                        if (!timeStr) return 0;
                        var match = timeStr.match(/(\d+):(\d+)\s*(AM|PM)?/i);
                        if (!match) return 0;
                        var h = parseInt(match[1]);
                        var m = parseInt(match[2]);
                        var ampm = match[3] ? match[3].toUpperCase() : null;
                        if (ampm === 'PM' && h < 12) h += 12;
                        if (ampm === 'AM' && h === 12) h = 0;
                        return h * 60 + m;
                    }

                    function calcPermHours() {
                        var fromVal = document.getElementById('<%= reqPermFrom.ClientID %>').value;
                        var toVal = document.getElementById('<%= reqPermTo.ClientID %>').value;
                        var txtTaken = document.getElementById('txtTakenHours');
                        var txtExtra = document.getElementById('txtExtraHours');
                        var exceedBox = document.getElementById('permExceedBox');

                        if (fromVal && toVal) {
                            var fMins = parseTimeStr(fromVal);
                            var tMins = parseTimeStr(toVal);

                            var diffMins = tMins - fMins;
                            if (diffMins < 0) diffMins += 24 * 60; // Next day

                            var diffHrs = diffMins / 60;
                            txtTaken.innerText = diffHrs.toFixed(1) + " Hours";

                            if (diffHrs > 2) {
                                var extra = diffHrs - 2;
                                txtExtra.innerText = extra.toFixed(1);
                                exceedBox.style.display = 'flex';
                            } else {
                                exceedBox.style.display = 'none';
                            }
                        } else {
                            txtTaken.innerText = "0 Hours";
                            exceedBox.style.display = 'none';
                        }
                    }


                    // â”€â”€ Missed Log Entry helpers (called by server via ScriptManager on day click) â”€â”€
                    function mleShowOverlay(dateStr, inTimeStr, isPending) {
                        var overlay = document.getElementById('mleOverlay');
                        var panel1 = document.getElementById('mlePanel1');
                        var panel2 = document.getElementById('mlePanel2');
                        var success = document.getElementById('mleSuccess');
                        var pending = document.getElementById('mlePending');

                        document.getElementById('mlePrevDate').textContent = dateStr;
                        document.getElementById('mlePrevIn').textContent = inTimeStr || '\u2014';

                        // Reset all panels to hidden state
                        panel1.style.display = 'none';
                        panel2.classList.remove('show');
                        success.classList.remove('show');
                        pending.classList.remove('show');

                        // Clear inline style overrides so CSS classes can work
                        panel2.style.display = '';
                        success.style.display = '';
                        pending.style.display = '';

                        if (isPending) {
                            pending.classList.add('show');
                        } else {
                            panel1.style.display = 'block';
                        }

                        overlay.style.display = 'flex';
                    }

                    function mleCloseOverlay() {
                        document.getElementById('mleOverlay').style.display = 'none';
                    }

                    function mleShowForm() {
                        document.getElementById('mlePanel1').style.display = 'none';
                        document.getElementById('mlePanel2').classList.add('show');
                        initClockPickers();
                    }
                    function mleBackToPanel1() { document.getElementById('mlePanel2').classList.remove('show'); document.getElementById('mlePanel1').style.display = 'block'; }
                    function mleReasonChange(val) { document.getElementById('mleOtherBox').classList.toggle('show', val === 'Other'); }

                    function mleSend() {
                        var outTime = document.getElementById('mleOutTime').value;
                        var reason = document.getElementById('mleReason').value;
                        var other = document.getElementById('mleOtherText').value.trim();
                        if (!outTime) { showUniqueAlert('Please enter the last log out time.', 'warning'); return; }
                        if (!reason) { showUniqueAlert('Please select a reason.', 'warning'); return; }
                        if (reason === 'Other' && !other) { showUniqueAlert('Please describe your reason.', 'warning'); return; }
                        document.getElementById('<%= hfMissedOutTime.ClientID %>').value = outTime;
                        document.getElementById('<%= hfMissedReason.ClientID %>').value = reason === 'Other' ? other : reason;
                        document.getElementById('mlePanel2').classList.remove('show');
                        document.getElementById('mleSuccess').classList.add('show');
                        setTimeout(function () { document.getElementById('<%= btnSaveMissedLog.ClientID %>').click(); }, 1400);
                    }

                    // â”€â”€ Unique Custom Alert helpers â”€â”€
                    function showUniqueAlert(msg, type) {
                        const overlay = document.getElementById('uniqueAlertOverlay');
                        const messageEl = document.getElementById('uniqueAlertMessage');
                        const iconBox = document.getElementById('uniqueAlertIcon');
                        const icon = iconBox.querySelector('i');
                        const titleEl = document.getElementById('uniqueAlertTitle');

                        messageEl.textContent = msg;

                        if (type === 'warning' || type === 'error') {
                            iconBox.style.background = '#fee2e2';
                            iconBox.style.color = '#ef4444';
                            icon.className = 'fas fa-exclamation-triangle';
                            titleEl.textContent = 'Attention';
                        } else {
                            iconBox.style.background = '#dcfce7';
                            iconBox.style.color = '#10b981';
                            icon.className = 'fas fa-check-circle';
                            titleEl.textContent = 'Success';
                        }

                        overlay.style.display = 'flex';
                    }

                    function closeUniqueAlert() {
                        document.getElementById('uniqueAlertOverlay').style.display = 'none';
                    }

                    // â”€â”€ Scroll to Today on Mobile â”€â”€
                    window.addEventListener('load', function () {
                        if (window.innerWidth < 768) {
                            setTimeout(function () {
                                var todayCell = document.querySelector('.cal-day-box.is-today');
                                if (todayCell) {
                                    todayCell.scrollIntoView({ behavior: 'smooth', block: 'center' });
                                    todayCell.classList.add('is-today-mobile-blink');
                                }
                            }, 500); // Small delay to ensure layout is ready
                        }
                    });

                    // Update Current Date Label in Header
                    const attendanceDateOptions = { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' };
                    const attendanceDateLabel = document.getElementById('CurrentDateLabel');
                    if (attendanceDateLabel) attendanceDateLabel.textContent = new Date().toLocaleDateString('en-US', attendanceDateOptions);

                    // Restrict input functions
                    function restrictAlphabets(e, errorId) {
                        var charCode = (e.which) ? e.which : e.keyCode;
                        if ((charCode >= 65 && charCode <= 90) || (charCode >= 97 && charCode <= 122)) {
                            if (errorId) {
                                document.getElementById(errorId).style.display = 'block';
                                setTimeout(function() { document.getElementById(errorId).style.display = 'none'; }, 2000);
                            }
                            return false;
                        }
                        return true;
                    }

                    function restrictNumbers(e, errorId) {
                        var charCode = (e.which) ? e.which : e.keyCode;
                        if (charCode >= 48 && charCode <= 57) {
                            if (errorId) {
                                document.getElementById(errorId).style.display = 'block';
                                setTimeout(function() { document.getElementById(errorId).style.display = 'none'; }, 2000);
                            }
                            return false;
                        }
                        return true;
                    }

                    function restrictTimeAlphabets(e) {
                        var charCode = (e.which) ? e.which : e.keyCode;
                        // Allow a/p/m/A/P/M for AM/PM format, but block other alphabets
                        if ((charCode >= 65 && charCode <= 90) || (charCode >= 97 && charCode <= 122)) {
                            var charStr = String.fromCharCode(charCode).toUpperCase();
                            if (charStr !== 'A' && charStr !== 'P' && charStr !== 'M') {
                                return false;
                            }
                        }
                        return true;
                    }

                    function enforceNoAlphabets(inputEl, errorId) {
                        var originalValue = inputEl.value;
                        var newValue = originalValue.replace(/[a-zA-Z]/g, '');
                        if (originalValue !== newValue) {
                            inputEl.value = newValue;
                            if (errorId) {
                                document.getElementById(errorId).style.display = 'block';
                                setTimeout(function() { document.getElementById(errorId).style.display = 'none'; }, 2000);
                            }
                        }
                    }

                    function enforceNoNumbers(inputEl, errorId) {
                        var originalValue = inputEl.value;
                        var newValue = originalValue.replace(/[0-9]/g, '');
                        if (originalValue !== newValue) {
                            inputEl.value = newValue;
                            if (errorId) {
                                document.getElementById(errorId).style.display = 'block';
                                setTimeout(function() { document.getElementById(errorId).style.display = 'none'; }, 2000);
                            }
                        }
                    }

                    function enforceTimeAlphabets(inputEl) {
                        var originalValue = inputEl.value;
                        // Allow A, P, M (case insensitive), block all other letters
                        var newValue = originalValue.replace(/[b-ln-oq-zB-LN-OQ-Z]/g, '');
                        if (originalValue !== newValue) {
                            inputEl.value = newValue;
                        }
                    }
                </script>
    </asp:Content>

