<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empWorkEntryReport.aspx.vb"
    Inherits="AttendanceHRSoftware.EmpWorkEntryReport" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <style>
            .report-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 25px;
                background: #fff;
                padding: 20px;
                border-radius: 12px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            }

            @media (max-width: 576px) {
                .report-header {
                    flex-direction: column;
                    gap: 15px;
                    text-align: center;
                    padding: 15px;
                }

                .report-title {
                    font-size: 1.25rem !important;
                    justify-content: center;
                }

                .btn-create-report {
                    width: 100%;
                    justify-content: center;
                }

                /* Mobile Modal Optimization */
                .modal-overlay {
                    padding: 0 !important;
                }

                .modal-card {
                    width: 100% !important;
                    height: 100vh !important;
                    max-width: none !important;
                    border-radius: 0 !important;
                    padding: 20px !important;
                    display: flex !important;
                    flex-direction: column !important;
                }

                .form-row {
                    grid-template-columns: 1fr;
                    gap: 12px;
                }

                .modal-buttons {
                    margin-top: auto !important;
                    padding-top: 20px !important;
                    flex-direction: row !important;
                    gap: 10px !important;
                }

                .btn-modal {
                    flex: 1 !important;
                    padding: 14px !important;
                    font-size: 0.95rem !important;
                }

                .voice-section {
                    padding: 12px !important;
                }

                .btn-record {
                    width: 100% !important;
                    justify-content: center;
                    padding: 12px !important;
                    /* Larger touch target */
                }

                .table-custom {
                    min-width: 600px;
                    /* Ensure horizontal scroll for report table */
                }

                .report-grid-container {
                    padding: 10px !important;
                    overflow-x: auto;
                }

                #ddlLanguage {
                    width: 100% !important;
                    margin-top: 5px !important;
                }

                .voice-section>div:first-child {
                    flex-direction: column !important;
                    align-items: flex-start !important;
                }
            }

            .report-title {
                font-size: 1.5rem;
                font-weight: 700;
                color: #1e293b;
                margin: 0;
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .report-title i {
                color: #00a67d;
            }

            .btn-create-report {
                background: #00a67d;
                color: white !important;
                padding: 10px 24px;
                border-radius: 8px;
                font-weight: 600;
                text-decoration: none !important;
                transition: all 0.3s;
                border: none;
                display: flex;
                align-items: center;
                gap: 8px;
            }

            .btn-create-report:hover {
                transform: translateY(-2px);
                box-shadow: 0 4px 12px rgba(0, 166, 125, 0.3);
            }

            .report-grid-container {
                background: #fff;
                padding: 24px;
                border-radius: 12px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            }

            .table-custom {
                width: 100%;
                border-collapse: separate;
                border-spacing: 0;
            }

            .table-custom th {
                background: #f8fafc;
                padding: 15px;
                text-align: left;
                font-weight: 700;
                color: #64748b;
                border-bottom: 2px solid #f1f5f9;
            }

            .table-custom td {
                padding: 15px;
                border-bottom: 1px solid #f1f5f9;
                color: #1e293b;
                font-weight: 500;
                font-size: 0.9rem;
            }

            .table-custom tr:hover td {
                background: #fdfdfd;
            }

            .voice-btn-play {
                background: #fee2e2;
                color: #ef4444;
                border: none;
                padding: 6px 12px;
                border-radius: 6px;
                font-size: 0.8rem;
                cursor: pointer;
            }

            .voice-btn-play:hover {
                background: #fecaca;
            }

            .badge-status-pending {
                background-color: #fef08a;
                color: #854d0e;
                padding: 4px 12px;
                border-radius: 50px;
                font-size: 0.75rem;
                font-weight: 700;
                display: inline-block;
            }

            .badge-status-query {
                background-color: #dcfce7;
                color: #166534;
                padding: 4px 12px;
                border-radius: 50px;
                font-size: 0.75rem;
                font-weight: 700;
                display: inline-block;
            }

            .btn-view-report {
                background-color: #f0fdf4;
                color: #10b981;
                width: 38px;
                height: 38px;
                border-radius: 10px;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                border: none;
                cursor: pointer;
                transition: all 0.2s;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
            }

            .btn-view-report:hover {
                background-color: #10b981;
                color: white;
                transform: scale(1.1);
            }

            .btn-delete-report {
                background-color: #fff1f2;
                color: #f43f5e;
                width: 38px;
                height: 38px;
                border-radius: 10px;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                border: none;
                cursor: pointer;
                transition: all 0.2s;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
                margin-left: 8px;
            }

            .btn-delete-report:hover {
                background-color: #f43f5e;
                color: white;
                transform: scale(1.1);
            }

            /* Modal Overlay */
            .modal-overlay {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(15, 23, 42, 0.7);
                backdrop-filter: blur(5px);
                display: flex;
                align-items: center;
                justify-content: center;
                z-index: 1000;
                display: none;
            }

            .modal-overlay.show {
                display: flex;
                animation: fadeIn 0.3s ease;
            }

            @keyframes fadeIn {
                from {
                    opacity: 0;
                }

                to {
                    opacity: 1;
                }
            }

            .modal-card {
                background: #fff;
                width: 550px;
                border-radius: 16px;
                padding: 32px;
                box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1);
                position: relative;
                animation: slideUp 0.3s ease;
                max-width: 95%;
                max-height: 90vh;
                overflow-y: auto;
            }

            @media (max-width: 576px) {
                .modal-card {
                    padding: 20px;
                }

                .form-row {
                    grid-template-columns: 1fr;
                    gap: 10px;
                }

                .modal-buttons {
                    flex-direction: column-reverse;
                }

                .btn-modal {
                    width: 100%;
                }
            }

            @keyframes slideUp {
                from {
                    transform: translateY(20px);
                }

                to {
                    transform: translateY(0);
                }
            }

            .form-title {
                font-size: 1.25rem;
                font-weight: 800;
                color: #1e293b;
                margin-bottom: 24px;
                border-bottom: 2px solid #f1f5f9;
                padding-bottom: 12px;
            }

            .form-row {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 20px;
                margin-bottom: 15px;
            }

            .form-group {
                margin-bottom: 15px;
            }

            .form-group label {
                display: block;
                font-size: 0.8rem;
                font-weight: 700;
                color: #64748b;
                text-transform: uppercase;
                letter-spacing: 0.5px;
                margin-bottom: 6px;
            }

            .form-input {
                width: 100%;
                padding: 10px 14px;
                border: 1.5px solid #e2e8f0;
                border-radius: 8px;
                font-size: 0.95rem;
                outline: none;
                transition: all 0.2s;
            }

            .form-input:focus {
                border-color: #00a67d;
                box-shadow: 0 0 0 3px rgba(0, 166, 125, 0.1);
            }

            .form-textarea {
                height: 80px;
                resize: none;
            }

            .voice-section {
                background: #f8fafc;
                padding: 15px;
                border-radius: 10px;
                border: 1px dashed #cbd5e1;
                text-align: center;
                margin-bottom: 15px;
            }

            .btn-record {
                background: #fff;
                border: 1.5px solid #ef4444;
                color: #ef4444;
                padding: 8px 20px;
                border-radius: 50px;
                font-weight: 600;
                cursor: pointer;
                display: inline-flex;
                align-items: center;
                gap: 8px;
                transition: all 0.2s;
            }

            .btn-record.recording {
                background: #ef4444;
                color: white;
                animation: pulse 1s infinite;
            }

            @keyframes pulse {
                0% {
                    box-shadow: 0 0 0 0 rgba(239, 68, 68, 0.4);
                }

                70% {
                    box-shadow: 0 0 0 10px rgba(239, 68, 68, 0);
                }

                100% {
                    box-shadow: 0 0 0 0 rgba(239, 68, 68, 0);
                }
            }

            .modal-buttons {
                display: flex;
                justify-content: flex-end;
                gap: 12px;
                margin-top: 25px;
            }

            .btn-modal {
                padding: 10px 24px;
                border-radius: 8px;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.2s;
                border: none;
            }

            .btn-cancel {
                background: #f1f5f9;
                color: #64748b;
            }

            .btn-cancel:hover {
                background: #e2e8f0;
            }

            .btn-submit {
                background: #00a67d;
                color: white;
            }

            .btn-submit:hover {
                background: #008f6b;
                transform: translateY(-1px);
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4">
            <!-- Header Section -->
            <div class="report-header">
                <h1 class="report-title">
                    <i class="fas fa-file-invoice"></i> Work Entry Report
                </h1>
                <button type="button" class="btn-create-report" onclick="openReportModal()">
                    <i class="fas fa-plus"></i> Create Report
                </button>
            </div>

            <!-- Grid Section -->
            <div class="report-grid-container">
                <asp:UpdatePanel ID="upReportGrid" runat="server">
                    <ContentTemplate>
                        <div class="table-responsive">
                            <asp:GridView ID="gvWorkReports" runat="server" AutoGenerateColumns="False"
                                CssClass="table-custom" GridLines="None">
                                <Columns>
                                    <asp:TemplateField HeaderText="S.No">
                                        <ItemTemplate>
                                            <%# Container.DataItemIndex + 1 %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:BoundField DataField="RequestNo" HeaderText="Req No" />
                                    <asp:TemplateField HeaderText="Date">
                                        <ItemTemplate>
                                            <%# FormatDate(Eval("EntryDate")) %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Time">
                                        <ItemTemplate>
                                            <%# FormatTime(Eval("EntryTime")) %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Status">
                                        <ItemTemplate>
                                            <span class='<%# GetStatusClass(Eval("Status")) %>'>
                                                <%# GetStatusText(Eval("Status")) %>
                                            </span>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Action">
                                        <ItemTemplate>
                                            <div class="d-flex">
                                                <button type="button" class="btn-view-report" title="View Details"
                                                    data-date='<%# FormatDate(Eval("EntryDate")) %>'
                                                    data-time='<%# FormatTime(Eval("EntryTime")) %>'
                                                    data-sno='<%# Eval("SNo") %>' data-summary='<%# Eval("Summary") %>'
                                                    onclick="viewReportDetails(this.getAttribute('data-date'), this.getAttribute('data-time'), this.getAttribute('data-sno'), this.getAttribute('data-summary'));">
                                                    <i class="fas fa-eye"></i>
                                                </button>

                                             </div>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                                <EmptyDataTemplate>
                                    <div style="text-align: center; padding: 40px; color: #94a3b8;">
                                        <i class="fas fa-folder-open"
                                            style="font-size: 3rem; display: block; margin-bottom: 20px;"></i>
                                        No reports found.
                                    </div>
                                </EmptyDataTemplate>
                            </asp:GridView>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
        </div>

        <!-- Create Report Modal -->
        <div id="reportModal" class="modal-overlay">
            <div class="modal-card">
                <div class="form-title">Create Work Entry Report</div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Request No</label>
                        <asp:TextBox ID="txtRequestNo" runat="server" CssClass="form-input" ReadOnly="true"
                            style="background:#f1f5f9; cursor:not-allowed;"></asp:TextBox>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Date</label>
                        <asp:TextBox ID="txtDate" runat="server" CssClass="form-input" TextMode="Date" style="pointer-events:none; background:#f1f5f9; cursor:not-allowed;" onkeydown="return false;" onclick="return false;"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>Time</label>
                        <asp:TextBox ID="txtTime" runat="server" CssClass="form-input" TextMode="Time" style="pointer-events:none; background:#f1f5f9; cursor:not-allowed;" onkeydown="return false;" onclick="return false;"></asp:TextBox>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>S.No</label>
                        <asp:TextBox ID="txtCNo" runat="server" CssClass="form-input" ReadOnly="true"
                            style="background:#f1f5f9; cursor:not-allowed;"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>Branch</label>
                        <asp:TextBox ID="txtBranch" runat="server" CssClass="form-input" ReadOnly="true"></asp:TextBox>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Employee No</label>
                        <asp:TextBox ID="txtEmpNo" runat="server" CssClass="form-input" ReadOnly="true"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>Department</label>
                        <asp:TextBox ID="txtDepartment" runat="server" CssClass="form-input" ReadOnly="true">
                        </asp:TextBox>
                    </div>
                </div>

                <div class="form-group">
                    <label>Employee Name</label>
                    <asp:TextBox ID="txtEmpName" runat="server" CssClass="form-input" ReadOnly="true"></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Select Speaking Language</label>
                    <select id="ddlLanguage" class="form-input" style="margin-bottom: 15px;">
                        <option value="Auto">Auto Detect</option>
                        <option value="Tamil">Tamil (&#2980;&#2990;&#3007;&#2996;&#3021;)</option>
                        <option value="English">English</option>
                        <option value="Hindi">Hindi (&#2361;&#2367;&#2344;&#2381;&#2342;&#2368;)</option>
                        <option value="Malayalam">Malayalam (&#3374;&#3378;&#3375;&#3390;&#3379;&#3330;)</option>
                        <option value="Kannada">Kannada (&#3221;&#3240;&#3277;&#3240;&#3233;)</option>
                        <option value="Telugu">Telugu (&#3108;&#3142;&#3122;&#3137;&#3095;&#3137;)</option>
                    </select>

                    <label>Record Voice & Summarize</label>

                    <div class="voice-section">

                        <button type="button" id="btnRecord" class="btn-record" onclick="toggleRecording()">
                            <i class="fas fa-microphone"></i> <span>Start Recording</span>
                        </button>

                        <div id="recordingStatus" style="font-size: 0.75rem; color: #64748b; margin-top: 8px;">
                            Click to record your work entry
                        </div>

                        <div style="margin-top: 20px; text-align: left;">
                            <label style="font-size: 0.7rem; font-weight: 800; color: #64748b;">
                                English Summary
                            </label>

                            <textarea id="txtSummarize" class="form-input form-textarea"
                                placeholder="English summary will appear here..." style="margin-top: 6px;"
                                oninput="syncSummary()"></textarea>
                        </div>
                    </div>

                    <asp:HiddenField ID="hfVoiceBase64" runat="server" />
                    <asp:HiddenField ID="hfSummary" runat="server" />
                </div>


                <div class="modal-buttons">
                    <button type="button" class="btn-modal btn-cancel" onclick="closeReportModal()">Cancel</button>
                    <button type="button" id="btnSubmitVisible" class="btn-modal btn-submit"
                        onclick="submitProcessBegin(this)">Submit</button>
                    <asp:Button ID="btnSubmitReport" runat="server" OnClick="btnSubmitReport_Click"
                        style="display:none;" />
                </div>
            </div>
        </div>

        <!-- View Report Modal -->
        <div id="viewReportModal" class="modal-overlay">
            <div class="modal-card" style="width: 500px;">
                <div class="form-title">
                    <i class="fas fa-eye" style="color: #10b981; margin-right: 8px;"></i> View Work Entry
                </div>

                <div class="form-row" style="margin-bottom: 20px;">
                    <div>
                        <label
                            style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Date</label>
                        <div id="lblViewDate"
                            style="font-size: 1rem; font-weight: 600; color: #1e293b; margin-top: 4px;"></div>
                    </div>
                    <div>
                        <label
                            style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Time</label>
                        <div id="lblViewTime"
                            style="font-size: 1rem; font-weight: 600; color: #1e293b; margin-top: 4px;"></div>
                    </div>
                </div>

                <div style="margin-bottom: 20px;">
                    <label
                        style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">S.No</label>
                    <div id="lblViewCNo"
                        style="font-size: 1rem; font-weight: 600; color: #10b981; background: #f0fdf4; padding: 8px 12px; border-radius: 6px; display: inline-block; margin-top: 4px;">
                    </div>
                </div>

                <div style="margin-bottom: 20px;">
                    <label
                        style="display: block; font-size: 0.75rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Summary
                        (Transcribed Text)</label>
                    <div id="lblViewSummary"
                        style="font-size: 0.95rem; font-weight: 500; color: #334155; line-height: 1.6; background: #f8fafc; border: 1px solid #e2e8f0; padding: 15px; border-radius: 8px; margin-top: 4px; min-height: 80px;">
                    </div>
                </div>

                <div class="modal-buttons" style="margin-top: 30px;">
                    <button type="button" class="btn-modal btn-cancel" onclick="closeViewReportModal()">Close</button>
                </div>
            </div>
        </div>

        <script>
            function openReportModal() {
                document.getElementById('reportModal').classList.add('show');
                const now = new Date();
                const year = now.getFullYear();
                const month = String(now.getMonth() + 1).padStart(2, '0');
                const day = String(now.getDate()).padStart(2, '0');
                const hours = String(now.getHours()).padStart(2, '0');
                const minutes = String(now.getMinutes()).padStart(2, '0');
                document.getElementById('<%= txtDate.ClientID %>').value = `${year}-${month}-${day}`;
                document.getElementById('<%= txtTime.ClientID %>').value = `${hours}:${minutes}`;
            }

            function closeReportModal() {
                if (recording) stopRecording();
                document.getElementById('reportModal').classList.remove('show');
            }

            function viewReportDetails(date, time, cno, summary) {
                document.getElementById('lblViewDate').innerText = date;
                document.getElementById('lblViewTime').innerText = time;
                document.getElementById('lblViewCNo').innerText = cno;
                document.getElementById('lblViewSummary').innerText = summary;
                document.getElementById('viewReportModal').classList.add('show');
            }

            function closeViewReportModal() {
                document.getElementById('viewReportModal').classList.remove('show');
            }
            // =============================
            // GLOBAL VARIABLES
            // =============================
            let mediaRecorder;
            let audioChunks = [];
            let recording = false;
            let mediaStream = null;
            let accumulatedTranscript = "";

            // =============================
            // MODAL FUNCTIONS
            // =============================
            function closeViewReportModal() {
                document.getElementById('viewReportModal').classList.remove('show');
            }

            // =============================
            // STATUS UI
            // =============================
            function setStatus(msg, color = "#64748b") {
                const status = document.getElementById('recordingStatus');
                if (status) {
                    status.innerHTML = msg;
                    status.style.color = color;
                }
            }

            // =============================
            // SUMMARY SYNC
            // =============================
            function syncSummary() {
                const summaryBox = document.getElementById('txtSummarize');
                const hfSummary = document.getElementById('<%= hfSummary.ClientID %>');
                if (summaryBox && hfSummary) {
                    const rawVal = summaryBox.value || "";
                    try {
                        hfSummary.value = btoa(unescape(encodeURIComponent(rawVal)));
                    } catch (e) {
                        hfSummary.value = rawVal;
                    }
                }
            }

            let recognition = null;


            // Map UI languages to Google Speech codes
            function getLangCode(uiLang) {
                if (uiLang.includes("Tamil")) return "ta-IN";
                if (uiLang.includes("Hindi")) return "hi-IN";
                if (uiLang.includes("Malayalam")) return "ml-IN";
                if (uiLang.includes("Kannada")) return "kn-IN";
                if (uiLang.includes("Telugu")) return "te-IN";
                return "en-IN";
            }

            async function toggleRecording() {
                const btn = document.getElementById('btnRecord');
                const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;

                if (!SpeechRecognition) {
                    alert("This browser does not support voice recording. Please use Google Chrome on Android.");
                    return;
                }

                if (!recording) {
                    try {
                        const summaryBox = document.getElementById("txtSummarize");
                        if (summaryBox) {
                            summaryBox.value = "";
                            syncSummary();
                        }
                        accumulatedTranscript = "";
                        recognition = new SpeechRecognition();
                        recognition.lang = getLangCode(document.getElementById('ddlLanguage').value);
                        recognition.continuous = true;
                        recognition.interimResults = true;

                        recognition.onstart = () => {
                            recording = true;
                            setStatus("Listening... (Will translate to English when stopped)", "#ef4444");
                            btn.classList.add('recording');
                            btn.querySelector('span').innerText = "Stop Recognition";
                        };

                        recognition.onresult = (event) => {
                            let fTranscript = "";
                            let iTranscript = "";
                            for (let i = 0; i < event.results.length; ++i) {
                                let transcript = event.results[i][0].transcript;
                                if (event.results[i].isFinal) {
                                    fTranscript += transcript;
                                } else {
                                    iTranscript += transcript;
                                }
                            }

                            const summaryBox = document.getElementById("txtSummarize");
                            if (summaryBox) {
                                summaryBox.value = (accumulatedTranscript + " " + fTranscript + iTranscript).trim();
                                syncSummary();
                            }
                        };

                        recognition.onerror = (event) => {
                            if (event.error === 'no-speech') {
                                setStatus("No speech detected. Please speak closer to microphone.", "#f59e0b");
                            } else if (event.error === 'network') {
                                setStatus("Network Connection Lag: Please click 'Start Recording' again.", "#ef4444");
                                stopRecording();
                            } else if (event.error === 'not-allowed') {
                                setStatus("Microphone blocked: Please allow microphone permission in browser settings.", "#ef4444");
                                stopRecording();
                            } else {
                                setStatus("Error: " + event.error, "#ef4444");
                                stopRecording();
                            }
                        };

                        recognition.onend = () => {
                            if (recording) {
                                const summaryBox = document.getElementById("txtSummarize");
                                if (summaryBox) {
                                    accumulatedTranscript = summaryBox.value;
                                }
                                try {
                                    recognition.start();
                                } catch (e) {
                                    // ignore
                                }
                            } else {
                                stopRecording();
                                const summaryBox = document.getElementById("txtSummarize");
                                if (summaryBox && summaryBox.value.trim().length > 1) {
                                    syncWithAI(summaryBox.value.trim());
                                }
                            }
                        };

                        recognition.start();

                    } catch (err) {
                        setStatus("Speech error: " + err.message, "#ef4444");
                        stopRecording();
                    }

                } else {
                    // Manual stop
                    if (recognition) {
                        recognition.stop();
                    }
                    stopRecording();
                }
            }

            function stopRecording() {
                recording = false;
                const btn = document.getElementById('btnRecord');
                if (btn) {
                    btn.classList.remove('recording');
                    btn.querySelector('span').innerText = "Start Recording";
                }
            }

            async function syncWithAI(transcript) {
                if (!transcript || transcript.trim().length < 2) return;

                setStatus("Translating to English...", "#f59e0b");

                try {
                    const formData = new FormData();
                    formData.append("transcript", transcript);
                    formData.append("language", document.getElementById('ddlLanguage').value);

                    const response = await fetch("empWorkEntryReport.aspx?action=summarize", {
                        method: "POST",
                        body: formData
                    });

                    const data = await response.json();

                    if (data.text) {
                        const summaryBox = document.getElementById("txtSummarize");
                        summaryBox.value = data.text;
                        syncSummary();

                        if (data.text.startsWith("Error:") || data.text.startsWith("Translation failed")) {
                            setStatus("Translation Failed", "#ef4444");
                        } else {
                            setStatus("Done: English Summary Ready", "#10b981");
                        }
                    }
                } catch (err) {
                    setStatus("Translation Error: " + err.message, "#ef4444");
                }
            }


            // =============================
            // SUBMIT PROCESS
            // =============================
            function submitProcessBegin(btn) {
                syncSummary();

                if (recording) {
                    alert("Please stop recording before submitting");
                    return;
                }

                btn.innerText = "Saving...";
                btn.disabled = true;

                const realBtn = document.getElementById('<%= btnSubmitReport.ClientID %>');

                if (realBtn) {
                    realBtn.click();
                }

                setTimeout(() => {
                    btn.innerText = "Submit";
                    btn.disabled = false;
                }, 5000);
            }
        </script>
    </asp:Content>