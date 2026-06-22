<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="ActiveStaff.aspx.vb"
    Inherits="AttendanceHRSoftware.ActiveStaff" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/ActiveStaff.css?v=<%= DateTime.Now.Ticks %>">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <link href="Content/LeaveLedger.css?v=<%= DateTime.Now.Ticks %>" rel="stylesheet" />
        <style>
            .char-counter {
                font-size: 0.7rem;
                font-weight: 700;
                color: #94a3b8;
                text-align: right;
                margin-top: 4px;
                transition: color 0.2s;
            }

            .invalid-phone {
                border-color: #ef4444 !important;
                box-shadow: 0 0 0 3px rgba(239, 68, 68, 0.1) !important;
            }

            .invalid-counter {
                color: #ef4444 !important;
            }

            .valid-counter {
                color: #22c55e !important;
            }

            .hidden {
                display: none !important;
            }

            .modal-overlay {
                display: flex !important;
                z-index: 2000 !important;
            }

            .modal-overlay.hidden {
                display: none !important;
            }

            /* Document Upload Styles */
            .doc-row {
                background: #f8fafc;
                padding: 1rem;
                border-radius: 12px;
                border: 1px solid #e2e8f0 !important;
                margin-bottom: 1rem !important;
                position: relative;
            }

            .btn-remove-doc {
                color: #ef4444;
                font-size: 1.1rem;
                transition: transform 0.2s;
                cursor: pointer;
            }

            .btn-remove-doc:hover {
                transform: scale(1.1);
            }

            .btnAddDoc {
                background: #f1f5f9;
                color: #475569;
                border: 2px dashed #cbd5e1;
                width: 100%;
                padding: 0.75rem;
                border-radius: 10px;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.2s;
                margin-top: 1rem;
            }

            .btnAddDoc:hover {
                background: #e2e8f0;
                border-color: #94a3b8;
                color: #1e293b;
            }

            .btn-view-doc {
                background: #ecfdf5;
                color: #059669;
                padding: 0.3rem 0.8rem;
                border-radius: 6px;
                font-size: 0.8rem;
                font-weight: 600;
                text-decoration: none;
                border: 1px solid #10b981;
                display: inline-block;
            }

            .btn-camera-start {
                background: linear-gradient(135deg, #059669, #10b981);
                color: #fff;
                border: none;
                padding: 0.5rem 1.1rem;
                border-radius: 10px;
                font-size: 0.88rem;
                font-weight: 700;
                cursor: pointer;
                transition: all 0.2s ease;
                box-shadow: 0 2px 8px rgba(16, 185, 129, 0.35);
                letter-spacing: 0.02em;
            }

            .btn-camera-start:hover {
                background: linear-gradient(135deg, #047857, #059669);
                box-shadow: 0 4px 12px rgba(16, 185, 129, 0.5);
                transform: translateY(-1px);
            }

            .btn-camera-capture {
                background: linear-gradient(135deg, #2563eb, #3b82f6);
                color: #fff;
                border: none;
                padding: 0.5rem 1.1rem;
                border-radius: 10px;
                font-size: 0.88rem;
                font-weight: 700;
                cursor: pointer;
                transition: all 0.2s ease;
                box-shadow: 0 2px 8px rgba(59, 130, 246, 0.35);
            }

            .btn-camera-capture:hover {
                background: linear-gradient(135deg, #1d4ed8, #2563eb);
                box-shadow: 0 4px 12px rgba(59, 130, 246, 0.5);
                transform: translateY(-1px);
            }

            .btn-camera-cancel {
                background: linear-gradient(135deg, #dc2626, #ef4444);
                color: #fff;
                border: none;
                padding: 0.5rem 1.1rem;
                border-radius: 10px;
                font-size: 0.88rem;
                font-weight: 700;
                cursor: pointer;
                transition: all 0.2s ease;
                box-shadow: 0 2px 8px rgba(239, 68, 68, 0.35);
            }

            .btn-camera-cancel:hover {
                background: linear-gradient(135deg, #b91c1c, #dc2626);
                box-shadow: 0 4px 12px rgba(239, 68, 68, 0.5);
                transform: translateY(-1px);
            }

            /* Card Table CSS Styles */
            .ledger-table-container {
                background: white;
                border-radius: 20px;
                border: 1px solid #f1f5f9;
                overflow-x: auto;
                box-shadow: 0 4px 20px rgba(0, 0, 0, 0.03);
                margin-bottom: 24px;
            }

            .list-header {
                display: grid;
                grid-template-columns: 0.6fr 1.2fr 1.2fr 1fr 2.2fr 1.2fr 1fr 1fr 1.2fr 1fr 1.2fr;
                padding: 18px 24px;
                background: #fff9f5;
                border-bottom: 1px solid #fee6d3;
                align-items: center;
                min-width: 1600px;
            }

            .list-header span {
                font-size: 0.75rem;
                font-weight: 800;
                text-transform: uppercase;
                color: #b45309;
                letter-spacing: 0.1em;
            }

            .entry-card {
                display: grid;
                grid-template-columns: 0.6fr 1.2fr 1.2fr 1fr 2.2fr 1.2fr 1fr 1fr 1.2fr 1fr 1.2fr;
                padding: 16px 24px;
                align-items: center;
                border-bottom: 1px solid #f8fafc;
                transition: background-color 0.2s;
                background: white;
                min-width: 1600px;
            }

            .entry-card:last-child {
                border-bottom: none;
            }

            .entry-card:hover {
                background-color: #f8fafc;
            }

            .val-cell {
                font-size: 0.9rem;
                font-weight: 600;
                color: #475569;
            }
        </style>
        <script type="text/javascript"
            src="https://cdn.jsdelivr.net/npm/@vladmandic/face-api/dist/face-api.min.js"></script>
        <script type="text/javascript">
            window.modelsLoaded = false;
            async function loadFaceModels() {
                try {
                    const MODEL_URL = 'https://cdn.jsdelivr.net/npm/@vladmandic/face-api/model';
                    await Promise.all([
                        faceapi.nets.ssdMobilenetv1.loadFromUri(MODEL_URL),
                        faceapi.nets.faceLandmark68Net.loadFromUri(MODEL_URL),
                        faceapi.nets.faceRecognitionNet.loadFromUri(MODEL_URL)
                    ]);
                    window.modelsLoaded = true;
                    console.log("Face models loaded for ActiveStaff");
                } catch (err) {
                    console.error("Face model load failed:", err);
                }
            }
            loadFaceModels();

            function toggleFilter(e, id) {
                e.stopPropagation();
                const dropdown = document.getElementById(id);
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => {
                    if (d !== dropdown) d.classList.remove('show');
                });
                dropdown.classList.toggle('show');
                if (dropdown.classList.contains('show')) {
                    const input = dropdown.querySelector('input') || dropdown.querySelector('select') || dropdown.querySelector('textarea');
                    if (input) input.focus();
                }
            }

            function filterTable(input, colIndex) {
                const filter = input.value.toUpperCase();
                const cards = document.querySelectorAll('.entry-card.employee-row');

                cards.forEach(card => {
                    const child = card.children[colIndex];
                    if (child) {
                        const txtValue = child.textContent || child.innerText;
                        card.style.display = txtValue.toUpperCase().indexOf(filter) > -1 ? '' : 'none';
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

            let activeCols = [true, true, true, true, true, true, true, true, true, true, true];
            const colWidths = ['0.6fr', '1.2fr', '1.2fr', '1fr', '2.2fr', '1.2fr', '1fr', '1fr', '1.2fr', '1fr', '1.2fr'];

            function toggleCardColVisibility(colIndex, show) {
                activeCols[colIndex] = show;
                applySavedVisibility();
            }

            function applySavedVisibility() {
                // Update the CSS Grid column template dynamically
                const newGridTemplate = activeCols.map((active, index) => active ? colWidths[index] : '').filter(val => val !== '').join(' ');

                // Set grid template on the header
                const header = document.querySelector('.list-header');
                if (header) {
                    header.style.gridTemplateColumns = newGridTemplate;
                }

                // Set grid template on all cards
                const cards = document.querySelectorAll('.entry-card.employee-row');
                cards.forEach(card => {
                    card.style.gridTemplateColumns = newGridTemplate;
                });

                // Toggle display on header cells
                activeCols.forEach((active, index) => {
                    const headerCell = document.getElementById('th_col_' + index);
                    if (headerCell) {
                        headerCell.style.display = active ? '' : 'none';
                    }
                });

                // Toggle display on body cells
                cards.forEach(card => {
                    activeCols.forEach((active, index) => {
                        const cell = card.children[index];
                        if (cell) {
                            cell.style.display = active ? '' : 'none';
                        }
                    });
                });
            }

            // Close dropdowns when clicking outside
            document.addEventListener('click', function () {
                const allDropdowns = document.querySelectorAll('.filter-dropdown');
                allDropdowns.forEach(d => d.classList.remove('show'));
            });

            function openNewStaffPopup(branch) {
                document.getElementById('hfPopupBranch').value = branch;
                document.getElementById('btnTriggerNew').click();
            }

            function openRelievedStaffPopup(branch) {
                document.getElementById('hfPopupBranch').value = branch;
                document.getElementById('btnTriggerRelieved').click();
            }
        </script>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Conditional">
            <ContentTemplate>
                <asp:HiddenField ID="hfCurrentStep" runat="server" Value="1" />
                <asp:HiddenField ID="hfSelectedEmployeeId" runat="server" />
                <asp:HiddenField ID="hfIsModalOpen" runat="server" Value="0" ClientIDMode="Static" />
                <asp:HiddenField ID="hfFaceDescriptor" runat="server" ClientIDMode="Static" />
                <asp:HiddenField ID="hfPopupBranch" runat="server" ClientIDMode="Static" />
                <asp:Button ID="btnTriggerNew" runat="server" IDMode="Static" ClientIDMode="Static" style="display:none;" UseSubmitBehavior="false" />
                <asp:Button ID="btnTriggerRelieved" runat="server" IDMode="Static" ClientIDMode="Static" style="display:none;" UseSubmitBehavior="false" />
                <div class="stats-row" style="grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));">
                    <div class="stat-wrapper">
                        <asp:LinkButton ID="btnStatCard1" runat="server" CommandName="ViewBranchPopup" CommandArgument="All" OnCommand="StatCard_Command" style="text-decoration:none; color:inherit; display:block;">
                            <div class="stat-card-inner">
                                <div class="stat-header">
                                    <div class="icon-circle"><i class="fas fa-users"></i></div>
                                    <asp:Label ID="lblStatTitle1" runat="server" CssClass="stat-title"
                                        Text="Live active staff">
                                    </asp:Label>
                                </div>
                                <div class="stat-main-value">
                                    <asp:Label ID="lblStatValue1" runat="server" CssClass="value-large" Text="0">
                                    </asp:Label>
                                    <asp:Label ID="lblStatSub1" runat="server" CssClass="value-sub"
                                        Text="Personnel on payroll">
                                    </asp:Label>
                                </div>
                            </div>
                        </asp:LinkButton>
                        <div class="stat-footer-external"><i class="fas fa-user-clock"></i>
                            <asp:Label ID="lblStatFooter1" runat="server" Text="NEW: 0 | RELIEVED: 0"></asp:Label>
                        </div>
                    </div>
                    <div class="stat-wrapper">
                        <asp:LinkButton ID="btnStatCard3" runat="server" CommandName="ViewBranchPopup" CommandArgument="Coimbatore" OnCommand="StatCard_Command" style="text-decoration:none; color:inherit; display:block;">
                            <div class="stat-card-inner">
                                <div class="stat-header">
                                    <div class="icon-circle"><i class="fas fa-building"></i></div>
                                    <asp:Label ID="lblStatTitle3" runat="server" CssClass="stat-title"
                                        Text="Head Office (Coimbatore)">
                                    </asp:Label>
                                </div>
                                <div class="stat-main-value">
                                    <asp:Label ID="lblStatValue3" runat="server" CssClass="value-large" Text="0">
                                    </asp:Label>
                                    <asp:Label ID="lblStatSub3" runat="server" CssClass="value-sub"
                                        Text="Active staff members">
                                    </asp:Label>
                                </div>
                            </div>
                        </asp:LinkButton>
                        <div class="stat-footer-external"><i class="fas fa-user-clock"></i>
                            <asp:Label ID="lblStatFooter3" runat="server" Text="NEW: 0 | RELIEVED: 0"></asp:Label>
                        </div>
                    </div>
                    <div class="stat-wrapper">
                        <asp:LinkButton ID="btnStatCard4" runat="server" CommandName="ViewBranchPopup" CommandArgument="Hyderabad" OnCommand="StatCard_Command" style="text-decoration:none; color:inherit; display:block;">
                            <div class="stat-card-inner">
                                <div class="stat-header">
                                    <div class="icon-circle"><i class="fas fa-store"></i></div>
                                    <asp:Label ID="lblStatTitle4" runat="server" CssClass="stat-title" Text="HYDERABAD">
                                    </asp:Label>
                                </div>
                                <div class="stat-main-value">
                                    <asp:Label ID="lblStatValue4" runat="server" CssClass="value-large" Text="0">
                                    </asp:Label>
                                    <asp:Label ID="lblStatSub4" runat="server" CssClass="value-sub"
                                        Text="Active staff members">
                                    </asp:Label>
                                </div>
                            </div>
                        </asp:LinkButton>
                        <div class="stat-footer-external"><i class="fas fa-user-clock"></i>
                            <asp:Label ID="lblStatFooter4" runat="server" Text="NEW: 0 | RELIEVED: 0"></asp:Label>
                        </div>
                    </div>
                    <div class="stat-wrapper">
                        <asp:LinkButton ID="btnStatCard5" runat="server" CommandName="ViewBranchPopup" CommandArgument="Chennai" OnCommand="StatCard_Command" style="text-decoration:none; color:inherit; display:block;">
                            <div class="stat-card-inner">
                                <div class="stat-header">
                                    <div class="icon-circle"><i class="fas fa-city"></i></div>
                                    <asp:Label ID="lblStatTitle5" runat="server" CssClass="stat-title" Text="CHENNAI">
                                    </asp:Label>
                                </div>
                                <div class="stat-main-value">
                                    <asp:Label ID="lblStatValue5" runat="server" CssClass="value-large" Text="0">
                                    </asp:Label>
                                    <asp:Label ID="lblStatSub5" runat="server" CssClass="value-sub"
                                        Text="Active staff members">
                                    </asp:Label>
                                </div>
                            </div>
                        </asp:LinkButton>
                        <div class="stat-footer-external"><i class="fas fa-user-clock"></i>
                            <asp:Label ID="lblStatFooter5" runat="server" Text="NEW: 0 | RELIEVED: 0"></asp:Label>
                        </div>
                    </div>
                    <div class="stat-wrapper">
                        <asp:LinkButton ID="btnStatCard6" runat="server" CommandName="ViewBranchPopup" CommandArgument="Bengaluru" OnCommand="StatCard_Command" style="text-decoration:none; color:inherit; display:block;">
                            <div class="stat-card-inner">
                                <div class="stat-header">
                                    <div class="icon-circle"><i class="fas fa-mountain"></i></div>
                                    <asp:Label ID="lblStatTitle6" runat="server" CssClass="stat-title" Text="BENGALURU">
                                    </asp:Label>
                                </div>
                                <div class="stat-main-value">
                                    <asp:Label ID="lblStatValue6" runat="server" CssClass="value-large" Text="0">
                                    </asp:Label>
                                    <asp:Label ID="lblStatSub6" runat="server" CssClass="value-sub"
                                        Text="Active staff members">
                                    </asp:Label>
                                </div>
                            </div>
                        </asp:LinkButton>
                        <div class="stat-footer-external"><i class="fas fa-user-clock"></i>
                            <asp:Label ID="lblStatFooter6" runat="server" Text="NEW: 0 | RELIEVED: 0"></asp:Label>
                        </div>
                    </div>
                    <div class="stat-wrapper">
                        <asp:LinkButton ID="btnStatCard7" runat="server" CommandName="ViewBranchPopup" CommandArgument="Pune" OnCommand="StatCard_Command" style="text-decoration:none; color:inherit; display:block;">
                            <div class="stat-card-inner">
                                <div class="stat-header">
                                    <div class="icon-circle" style="background: #fdf2f8; color: #db2777;"><i
                                            class="fas fa-location-arrow"></i></div>
                                    <asp:Label ID="lblStatTitle7" runat="server" CssClass="stat-title" Text="PUNE">
                                    </asp:Label>
                                </div>
                                <div class="stat-main-value">
                                    <asp:Label ID="lblStatValue7" runat="server" CssClass="value-large" Text="0">
                                    </asp:Label>
                                    <asp:Label ID="lblStatSub7" runat="server" CssClass="value-sub"
                                        Text="Active staff members">
                                    </asp:Label>
                                </div>
                            </div>
                        </asp:LinkButton>
                        <div class="stat-footer-external"><i class="fas fa-user-clock"></i>
                            <asp:Label ID="lblStatFooter7" runat="server" Text="NEW: 0 | RELIEVED: 0"></asp:Label>
                        </div>
                    </div>
                </div>

                <!-- Employee Table Card Section -->
                <div style="background:white; border-radius:24px; padding:2rem; box-shadow:0 4px 20px rgba(0,0,0,0.05); border:1px solid #f1f5f9; margin-bottom:2rem;">
                    <div class="row align-items-center mb-4 gy-3">
                        <div class="col-12 col-lg-5 text-center text-lg-start">
                            <h2 style="margin: 0; font-size: 1.5rem; font-weight: 800; color: #1e293b;">Staff Directory</h2>
                            <p style="margin: 0; font-size: 0.9rem; color: #64748b;">Manage your workforce across all branches.</p>
                        </div>
                        <div class="col-12 col-lg-7">
                            <div class="d-flex flex-wrap justify-content-center justify-content-lg-end align-items-center gap-3">
                                <div class="input-with-icon flex-grow-1 flex-md-grow-0" style="position: relative; min-width: 250px;">
                                    <asp:TextBox ID="txtSearchTable" runat="server" placeholder="Search staff..."
                                        style="padding: 0.6rem 1rem 0.6rem 2.5rem; border: 1px solid #e2e8f0; border-radius: 12px; width: 100%;"
                                        AutoPostBack="true" OnTextChanged="txtSearchTable_TextChanged">
                                    </asp:TextBox>
                                    <i class="fas fa-search" style="position: absolute; left: 1rem; top: 50%; transform: translateY(-50%); color: #94a3b8;"></i>
                                </div>
                                <asp:Button ID="btnAddStaff" runat="server" CssClass="btn-add-staff flex-grow-1 flex-md-grow-0 justify-content-center" Text="Add New Staff"
                                    OnClick="btnAddStaff_Click" UseSubmitBehavior="false"
                                    OnClientClick="document.getElementById('addStaffModal').classList.remove('hidden');" />
                            </div>
                        </div>
                    </div>
                    <div class="ledger-table-container">
                        <div class="list-header">
                            <div id="th_col_0">
                                <span>Sno</span>
                            </div>
                            <div id="th_col_1">
                                <div class="col-filter-container">
                                    <span>Joining Date</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDoj')"></i>
                                    <div id="filterDoj" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <asp:TextBox ID="txtFilterDoj" runat="server" placeholder="Select date range..." AutoPostBack="true" OnTextChanged="txtSearchTable_TextChanged"></asp:TextBox>
                                    </div>
                                </div>
                            </div>
                            <div id="th_col_2">
                                <div class="col-filter-container">
                                    <span>Date of Birth</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDob')"></i>
                                    <div id="filterDob" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <asp:TextBox ID="txtFilterDob" runat="server" placeholder="Select date range..." AutoPostBack="true" OnTextChanged="txtSearchTable_TextChanged"></asp:TextBox>
                                    </div>
                                </div>
                            </div>
                            <div id="th_col_3">
                                <div class="col-filter-container">
                                    <span>Elp id</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterElp')"></i>
                                    <div id="filterElp" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search Elp id..." onkeyup="filterTable(this, 3)" />
                                    </div>
                                </div>
                            </div>
                            <div id="th_col_4">
                                <div class="col-filter-container">
                                    <span>Employee name</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterName')"></i>
                                    <div id="filterName" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search name..." onkeyup="filterTable(this, 4)" />
                                    </div>
                                </div>
                            </div>
                            <div id="th_col_5">
                                <div class="col-filter-container">
                                    <span>Official no</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterPhone')"></i>
                                    <div id="filterPhone" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search phone..." onkeyup="filterTable(this, 5)" />
                                    </div>
                                </div>
                            </div>
                            <div id="th_col_6">
                                <div class="col-filter-container">
                                    <span>Branch</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterBranch')"></i>
                                    <div id="filterBranch" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search branch..." onkeyup="filterTable(this, 6)" />
                                    </div>
                                </div>
                            </div>
                            <div id="th_col_7">
                                <div class="col-filter-container">
                                    <span>Department</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDept')"></i>
                                    <div id="filterDept" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search department..." onkeyup="filterTable(this, 7)" />
                                    </div>
                                </div>
                            </div>
                            <div id="th_col_8">
                                <div class="col-filter-container">
                                    <span>Designation</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterDesig')"></i>
                                    <div id="filterDesig" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search designation..." onkeyup="filterTable(this, 8)" />
                                    </div>
                                </div>
                            </div>
                            <div id="th_col_9">
                                <div class="col-filter-container">
                                    <span>Status</span>
                                    <i class="fas fa-bars filter-trigger" onclick="toggleFilter(event, 'filterStatus')"></i>
                                    <div id="filterStatus" class="filter-dropdown" onclick="event.stopPropagation()">
                                        <input type="text" placeholder="Search status..." onkeyup="filterTable(this, 9)" />
                                    </div>
                                </div>
                            </div>
                            <div id="th_col_10" style="display: flex; justify-content: flex-end; align-items: center; width: 100%;">
                                <div class="col-filter-container" style="justify-content: flex-end;">
                                    <span>Action</span>
                                    <i class="fas fa-cog filter-trigger" onclick="toggleCustomizeMenu(event)"></i>
                                    <div id="customizeMenu" class="filter-dropdown pull-right" onclick="event.stopPropagation()">
                                        <div class="dropdown-header-title">Customize Columns</div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="col_0" checked onclick="toggleCardColVisibility(0, this.checked)" />
                                            <label for="col_0">Sno</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="col_1" checked onclick="toggleCardColVisibility(1, this.checked)" />
                                            <label for="col_1">Joining Date</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="col_2" checked onclick="toggleCardColVisibility(2, this.checked)" />
                                            <label for="col_2">Date of Birth</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="col_3" checked onclick="toggleCardColVisibility(3, this.checked)" />
                                            <label for="col_3">Elp ID</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="col_4" checked onclick="toggleCardColVisibility(4, this.checked)" />
                                            <label for="col_4">Employee name</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="col_5" checked onclick="toggleCardColVisibility(5, this.checked)" />
                                            <label for="col_5">Official no</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="col_6" checked onclick="toggleCardColVisibility(6, this.checked)" />
                                            <label for="col_6">Branch</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="col_7" checked onclick="toggleCardColVisibility(7, this.checked)" />
                                            <label for="col_7">Department</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="col_8" checked onclick="toggleCardColVisibility(8, this.checked)" />
                                            <label for="col_8">Designation</label>
                                        </div>
                                        <div class="dropdown-checkbox-item">
                                            <input type="checkbox" id="col_9" checked onclick="toggleCardColVisibility(9, this.checked)" />
                                            <label for="col_9">Status</label>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <asp:Repeater ID="rptStaffList" runat="server" EnableViewState="false"
                            OnItemCommand="rptStaffList_ItemCommand">
                            <ItemTemplate>
                                <div class="entry-card employee-row">
                                    <div data-label="Sno" class="val-cell">
                                        <span style="font-weight: 700; color: #64748b;">
                                            <%# Container.ItemIndex + 1 %>
                                        </span>
                                    </div>
                                    <div data-label="Joining Date" class="val-cell">
                                        <span style="font-weight: 600;">
                                            <%# Eval("DateOfJoining", "{0:yyyy-MM-dd}" ) %>
                                        </span>
                                    </div>
                                    <div data-label="Date of Birth" class="val-cell">
                                        <span style="font-weight: 600; color: #64748b;">
                                            <%# Eval("DateOfBirth", "{0:yyyy-MM-dd}" ) %>
                                        </span>
                                    </div>
                                    <div data-label="Elp id" class="val-cell">
                                        <span class="grid-id-badge">
                                            <%# Eval("EmploymentID") %>
                                        </span>
                                    </div>
                                    <div data-label="Employee name" class="val-cell">
                                        <div class="grid-name-stack">
                                            <span class="grid-name-main">
                                                <%# If(String.IsNullOrEmpty(Eval("FirstName").ToString()),
                                                    Eval("FullName"), Eval("FirstName") & " " &
                                                    Eval("LastName")) %>
                                            </span>
                                            <span class="grid-name-sub">
                                                <%# Eval("PersonalEmail") %>
                                            </span>
                                        </div>
                                    </div>
                                    <div data-label="Official no" class="val-cell">
                                        <%# Eval("OfficialNumber") %>
                                    </div>
                                    <div data-label="Branch" class="val-cell">
                                        <%# Eval("Branch") %>
                                    </div>
                                    <div data-label="Department" class="val-cell">
                                        <%# Eval("Department") %>
                                    </div>
                                    <div data-label="Designation" class="val-cell">
                                        <%# Eval("Designation") %>
                                    </div>
                                    <div data-label="Status" class="val-cell">
                                        <div style="display: flex; flex-direction: column; align-items: flex-start;">
                                            <span class='status-badge <%# GetStatusClass(Eval("IsActive")) %>'>
                                                <%# GetStatusDisplayName(Eval("IsActive")) %>
                                            </span>
                                            <%# GetRelievedDateDisplay(Eval("IsActive"), Eval("RelievedDate"),
                                                Eval("DateOfJoining")) %>
                                        </div>
                                    </div>
                                    <div data-label="Action" class="val-cell" style="text-align: right; display: flex; justify-content: flex-end;">
                                        <div style="display: flex; gap: 8px; justify-content: flex-end;">
                                            <asp:LinkButton ID="btnViewRow" runat="server"
                                                CssClass="btn-grid-action btn-grid-view" CommandName="View"
                                                CommandArgument='<%# Eval("Id") %>' Title="View"
                                                OnClientClick="document.getElementById('viewEmployeeModal').classList.remove('hidden');">
                                                <i class="fas fa-eye"></i>
                                            </asp:LinkButton>
                                            <asp:LinkButton ID="btnEditRow" runat="server"
                                                CssClass="btn-grid-action btn-grid-edit" CommandName="Edit"
                                                CommandArgument='<%# Eval("Id") %>' Title="Edit"
                                                OnClientClick="document.getElementById('addStaffModal').classList.remove('hidden');">
                                                <i class="fas fa-edit"></i>
                                            </asp:LinkButton>
                                            <asp:LinkButton ID="btnDeleteRow" runat="server"
                                                CssClass="btn-grid-action btn-grid-delete"
                                                CommandName="DeleteStaff" CommandArgument='<%# Eval("Id") %>'
                                                Title="Delete"
                                                OnClientClick="return confirm('Are you sure you want to delete this staff member?');">
                                                <i class="fas fa-trash-alt"></i>
                                            </asp:LinkButton>
                                        </div>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </div>

                <%-- Branch Staff Modal --%>
                <div id="branchStaffModal" class="modal-overlay hidden" runat="server" clientidmode="Static">
                    <div class="modal-container view-modal" style="max-width: 1100px;">
                        <div class="modal-header-premium">
                            <div class="header-main">
                                <i class="fas fa-building" style="font-size: 1.5rem; color: #d97706;"></i>
                                <div>
                                    <h2 style="margin: 0; font-size: 1.25rem; color: #1e293b;">
                                        <asp:Label ID="lblBranchModalTitle" runat="server" Text="Active Staff"></asp:Label>
                                    </h2>
                                    <p style="margin: 0; font-size: 0.85rem; color: #64748b;">
                                        <asp:Label ID="lblBranchModalDesc" runat="server" Text="Personnel currently active in this branch"></asp:Label>
                                    </p>
                                </div>
                            </div>
                            <asp:Button ID="btnCloseBranchModal" runat="server" CssClass="btn-settings" Text="&#x2715;"
                                OnClick="btnCloseBranchModal_Click" UseSubmitBehavior="false" OnClientClick="document.getElementById('branchStaffModal').classList.add('hidden');" />
                        </div>
                        <div class="modal-body-scrollable" style="padding: 1.5rem; max-height: 70vh; overflow-y: auto;">
                            <div class="table-responsive" style="width: 100%; overflow-x: auto; background: white; border-radius: 16px; border: 1px solid #e2e8f0;">
                                <table class="management-table" style="width: 100%; border-collapse: collapse;">
                                    <thead>
                                        <tr style="background: #f8fafc; border-bottom: 2px solid #e2e8f0;">
                                            <th style="padding: 12px 16px; text-align: left; font-size: 0.8rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Sno</th>
                                            <th style="padding: 12px 16px; text-align: left; font-size: 0.8rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Emp ID</th>
                                            <th style="padding: 12px 16px; text-align: left; font-size: 0.8rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Employee Name</th>
                                            <th style="padding: 12px 16px; text-align: left; font-size: 0.8rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Official No</th>
                                            <th style="padding: 12px 16px; text-align: left; font-size: 0.8rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Department</th>
                                            <th style="padding: 12px 16px; text-align: left; font-size: 0.8rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Designation</th>
                                            <th style="padding: 12px 16px; text-align: center; font-size: 0.8rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <asp:Repeater ID="rptBranchStaff" runat="server" EnableViewState="true" OnItemCommand="rptBranchStaff_ItemCommand">
                                            <ItemTemplate>
                                                <tr style="border-bottom: 1px solid #f1f5f9;">
                                                    <td style="padding: 12px 16px; font-weight: 700; color: #64748b;">
                                                        <%# Container.ItemIndex + 1 %>
                                                    </td>
                                                    <td style="padding: 12px 16px;">
                                                        <span class="grid-id-badge" style="background:#f1f5f9; color:#334155; padding:4px 8px; border-radius:6px; font-weight:600; font-size:0.85rem;">
                                                            <%# Eval("EmploymentID") %>
                                                        </span>
                                                    </td>
                                                    <td style="padding: 12px 16px;">
                                                        <div class="grid-name-stack">
                                                            <span class="grid-name-main" style="font-weight:600; color:#1e293b; display:block;">
                                                                <%# If(String.IsNullOrEmpty(Eval("FirstName").ToString()), Eval("FullName"), Eval("FirstName") & " " & Eval("LastName")) %>
                                                            </span>
                                                            <span class="grid-name-sub" style="font-size:0.8rem; color:#64748b; display:block;">
                                                                <%# Eval("PersonalEmail") %>
                                                            </span>
                                                        </div>
                                                    </td>
                                                    <td style="padding: 12px 16px; color:#475569; font-weight:500;">
                                                        <%# Eval("OfficialNumber") %>
                                                    </td>
                                                    <td style="padding: 12px 16px; color:#475569; font-weight:500;">
                                                        <%# Eval("Department") %>
                                                    </td>
                                                    <td style="padding: 12px 16px; color:#475569; font-weight:500;">
                                                        <%# Eval("Designation") %>
                                                    </td>
                                                    <td style="padding: 12px 16px; text-align:center;">
                                                        <asp:LinkButton ID="btnBranchEditRow" runat="server"
                                                            CssClass="btn-grid-action btn-grid-edit" CommandName="Edit"
                                                            CommandArgument='<%# Eval("Id") %>' Title="Edit"
                                                            OnClientClick="document.getElementById('branchStaffModal').classList.add('hidden'); document.getElementById('addStaffModal').classList.remove('hidden');">
                                                            <i class="fas fa-edit"></i>
                                                        </asp:LinkButton>
                                                    </td>
                                                </tr>
                                            </ItemTemplate>
                                        </asp:Repeater>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>



                        <%-- Add New Staff Modal --%>
                            <div id="addStaffModal" class="modal-overlay hidden" runat="server" clientidmode="Static">
                                <div class="modal-container">
                                    <div class="modal-sidebar">
                                        <div class="sidebar-header">
                                            <asp:Label ID="lblModalSidebarTitle" runat="server" Text="Add New Employee"
                                                CssClass="h2-like"></asp:Label>
                                            <asp:Label ID="lblModalSidebarSubtitle" runat="server" Text="Step 1 of 4">
                                            </asp:Label>
                                        </div>
                                        <div class="steps-nav">
                                            <div class="step-item active"><span class="step-number">1</span>
                                                <asp:Label ID="lblStep1Label" runat="server" CssClass="step-label"
                                                    Text="Personal Info">
                                                </asp:Label>
                                            </div>
                                            <div class="step-item"><span class="step-number">2</span>
                                                <asp:Label ID="lblStep2Label" runat="server" CssClass="step-label"
                                                    Text="Employment">
                                                </asp:Label>
                                            </div>
                                            <div class="step-item"><span class="step-number">3</span>
                                                <asp:Label ID="lblStep3Label" runat="server" CssClass="step-label"
                                                    Text="Financial">
                                                </asp:Label>
                                            </div>
                                            <div class="step-item"><span class="step-number">4</span>
                                                <asp:Label ID="lblStep5Label" runat="server" CssClass="step-label"
                                                    Text="Onboarding">
                                                </asp:Label>
                                            </div>
                                        </div>
                                        <div class="sidebar-footer">
                                            <div class="help-box">
                                                <asp:Literal ID="litHelpBoxText" runat="server"
                                                    Text="Need help? Check our &lt;a href='#'&gt;HR Guidelines&lt;/a&gt; for new member registration.">
                                                </asp:Literal>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="modal-main">
                                        <div class="modal-top-bar">
                                            <div class="form-header">
                                                <asp:Label ID="lblModalFormTitle" runat="server"
                                                    Text="Personal Information" CssClass="h2-like"></asp:Label>
                                                <asp:Label ID="lblModalFormSubtitle" runat="server"
                                                    Text="Please fill in the basic identity details for the new staff member.">
                                                </asp:Label>
                                            </div>
                                            <asp:Button ID="btnCloseAddStaffModal" runat="server"
                                                CssClass="btn-settings" Text="&#x2715;" EnableViewState="false"
                                                UseSubmitBehavior="false" />
                                        </div>
                                        <div class="modal-body-scrollable">
                                            <div class="form-layout step-content" id="step1" runat="server"
                                                clientidmode="Static">
                                                <div class="form-column">
                                                    <%-- Auto-Generated: Serial No + Created Date --%>
                                                        <div class="form-row">
                                                            <div class="form-group">
                                                                <asp:Label ID="lblSerialNo" runat="server"
                                                                    Text="Serial No">
                                                                </asp:Label>
                                                                <asp:TextBox ID="txtSerialNo" runat="server"
                                                                    ReadOnly="true" placeholder="Auto-Generated"
                                                                    style="background:#fef3c7; color:#92400e; font-weight:700; cursor:not-allowed;">
                                                                </asp:TextBox>
                                                            </div>
                                                            <div class="form-group">
                                                                <asp:Label ID="lblCreatedDate" runat="server"
                                                                    Text="Created Date">
                                                                </asp:Label>
                                                                <asp:TextBox ID="txtCreatedDate" runat="server"
                                                                    ReadOnly="true" TextMode="Date"
                                                                    style="background:#fef3c7; color:#92400e; font-weight:700; cursor:not-allowed;">
                                                                </asp:TextBox>
                                                            </div>
                                                        </div>
                                                        <div class="form-row">
                                                            <div class="form-group">
                                                                <asp:Label ID="lblFirstName" runat="server"
                                                                    Text="First Name">
                                                                </asp:Label>
                                                                <asp:TextBox ID="txtModalFirstName" runat="server"
                                                                    placeholder="First Name">
                                                                </asp:TextBox>
                                                            </div>
                                                            <div class="form-group">
                                                                <asp:Label ID="lblLastName" runat="server"
                                                                    Text="Last Name">
                                                                </asp:Label>
                                                                <asp:TextBox ID="txtModalLastName" runat="server"
                                                                    placeholder="Last Name">
                                                                </asp:TextBox>
                                                            </div>
                                                        </div>
                                                        <div class="form-row">
                                                            <div class="form-group">
                                                                <asp:Label ID="lblOfficialNumber" runat="server"
                                                                    Text="Official Number">
                                                                </asp:Label>
                                                                <asp:TextBox ID="txtOfficialNumber" runat="server"
                                                                    placeholder="e.g., 9876543210" MaxLength="10"
                                                                    onkeypress="return (event.charCode >= 48 && event.charCode <= 57)"
                                                                    oninput="validatePhone(this, 'officialCount')">
                                                                </asp:TextBox>
                                                                <div id="officialCount" class="char-counter">0/10</div>
                                                            </div>
                                                            <div class="form-group">
                                                                <asp:Label ID="lblPersonalNumber" runat="server"
                                                                    Text="Personal Number">
                                                                </asp:Label>
                                                                <asp:TextBox ID="txtPersonalNumber" runat="server"
                                                                    placeholder="Personal Phone Number" MaxLength="10"
                                                                    onkeypress="return (event.charCode >= 48 && event.charCode <= 57)"
                                                                    oninput="validatePhone(this, 'personalCount')">
                                                                </asp:TextBox>
                                                                <div id="personalCount" class="char-counter">0/10</div>
                                                            </div>
                                                        </div>
                                                        <div class="form-row">
                                                            <div class="form-group">
                                                                <asp:Label ID="lblPersonalGmail" runat="server"
                                                                    Text="Personal Email">
                                                                </asp:Label>
                                                                <asp:TextBox ID="txtPersonalGmail" runat="server"
                                                                    placeholder="e.g., example@domain.com"
                                                                    TextMode="Email">
                                                                </asp:TextBox>
                                                            </div>
                                                            <div class="form-group">
                                                                <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                                </asp:Label>
                                                                <asp:DropDownList ID="ddlGender" runat="server">
                                                                    <asp:ListItem Text="Select..." Value="">
                                                                    </asp:ListItem>
                                                                    <asp:ListItem Text="Male" Value="Male">
                                                                    </asp:ListItem>
                                                                    <asp:ListItem Text="Female" Value="Female">
                                                                    </asp:ListItem>
                                                                </asp:DropDownList>
                                                            </div>
                                                        </div>
                                                        <div class="form-row">
                                                            <div class="form-group">
                                                                <asp:Label ID="lblDateOfJoining" runat="server"
                                                                    Text="Date of Joining">
                                                                </asp:Label>
                                                                 <asp:TextBox ID="txtModalDoj" runat="server"
                                                                    TextMode="Date" placeholder="DD-MM-YYYY">
                                                                 </asp:TextBox>
                                                            </div>
                                                            <div class="form-group" id="relievedDateGroup"
                                                                style="display:none;">
                                                                <asp:Label ID="lblRelievedDate" runat="server"
                                                                    Text="Relieved Date">
                                                                </asp:Label>
                                                                <asp:TextBox ID="txtRelievedDate" runat="server"
                                                                    TextMode="Date">
                                                                </asp:TextBox>
                                                            </div>
                                                            <div class="form-group">
                                                                <asp:Label ID="lblMaritalStatus" runat="server"
                                                                    Text="Marital Status">
                                                                </asp:Label>
                                                                <asp:DropDownList ID="ddlMaritalStatus" runat="server">
                                                                    <asp:ListItem Text="Select..." Value="">
                                                                    </asp:ListItem>
                                                                    <asp:ListItem Text="Single" Value="Single">
                                                                    </asp:ListItem>
                                                                    <asp:ListItem Text="Married" Value="Married">
                                                                    </asp:ListItem>
                                                                </asp:DropDownList>
                                                            </div>
                                                        </div>
                                                        <div class="form-row">
                                                            <div class="form-group">
                                                                <asp:Label ID="lblDateOfBirth" runat="server"
                                                                    Text="Date of Birth">
                                                                </asp:Label>
                                                                 <asp:TextBox ID="txtDateOfBirth" runat="server"
                                                                    TextMode="Date" placeholder="DD-MM-YYYY">
                                                                 </asp:TextBox>
                                                            </div>
                                                            <div class="form-group">
                                                                <asp:Label ID="lblModalTemporaryAddress" runat="server"
                                                                    Text="Temporary Address">
                                                                </asp:Label>
                                                                <asp:TextBox ID="txtModalTemporaryAddress"
                                                                    runat="server" TextMode="MultiLine" Rows="2"
                                                                    placeholder="Current Address">
                                                                </asp:TextBox>
                                                            </div>
                                                        </div>
                                                        <div class="form-row">
                                                            <div class="form-group">
                                                                <asp:Label ID="lblModalPermanentAddress" runat="server"
                                                                    Text="Permanent Address">
                                                                </asp:Label>
                                                                <asp:TextBox ID="txtModalPermanentAddress"
                                                                    runat="server" TextMode="MultiLine" Rows="2"
                                                                    placeholder="Permanent Address">
                                                                </asp:TextBox>
                                                            </div>
                                                        </div>
                                                        <div class="reference-info-section">
                                                            <div class="section-divider">Contact Information</div>
                                                            <p class="section-subtitle">Add Employee Emergency Contacts
                                                            </p>

                                                            <div class="emergency-contact-primary"
                                                                style="display: flex; flex-direction: column; gap: 1.25rem;">
                                                                <p class="sub-section-title">Primary Emergency Contact
                                                                </p>
                                                                <div class="form-row">
                                                                    <div class="form-group">
                                                                        <label>Name</label>
                                                                        <asp:TextBox ID="txtSecondaryEmergencyName"
                                                                            runat="server" CssClass="form-control"
                                                                            placeholder="Enter Full Name">
                                                                        </asp:TextBox>
                                                                    </div>
                                                                    <div class="form-group">
                                                                        <label>Phone Number <span
                                                                                class="text-danger">*</span></label>
                                                                        <div class="input-with-icon-left">
                                                                            <i class="fas fa-phone-alt"></i>
                                                                            <asp:TextBox ID="txtSecondaryEmergencyPhone"
                                                                                runat="server" CssClass="form-control"
                                                                                placeholder="9876543210" MaxLength="10"
                                                                                onkeypress="return (event.charCode >= 48 && event.charCode <= 57)"
                                                                                oninput="validatePhone(this, 'emergencyCount1')">
                                                                            </asp:TextBox>
                                                                        </div>
                                                                        <div id="emergencyCount1" class="char-counter">
                                                                            0/10</div>
                                                                    </div>
                                                                </div>
                                                                <div class="form-row">
                                                                    <div class="form-group">
                                                                        <label>Phone Number</label>
                                                                        <div class="input-with-icon-left">
                                                                            <i class="fas fa-phone-alt"></i>
                                                                            <asp:TextBox ID="txtSecondaryPhone2"
                                                                                runat="server" CssClass="form-control"
                                                                                placeholder="9876543210" MaxLength="10"
                                                                                onkeypress="return (event.charCode >= 48 && event.charCode <= 57)"
                                                                                oninput="validatePhone(this, 'emergencyCount2')">
                                                                            </asp:TextBox>
                                                                        </div>
                                                                        <div id="emergencyCount2" class="char-counter">
                                                                            0/10</div>
                                                                    </div>
                                                                    <div class="form-group">
                                                                        <label>Relationship <span
                                                                                class="text-danger">*</span></label>
                                                                        <asp:DropDownList ID="ddlSecondaryRelationship"
                                                                            runat="server" CssClass="form-control">
                                                                            <asp:ListItem Text="Select Relationship"
                                                                                Value="">
                                                                            </asp:ListItem>
                                                                            <asp:ListItem Text="Parent" Value="Parent">
                                                                            </asp:ListItem>
                                                                            <asp:ListItem Text="Spouse" Value="Spouse">
                                                                            </asp:ListItem>
                                                                            <asp:ListItem Text="Sibling"
                                                                                Value="Sibling">
                                                                            </asp:ListItem>
                                                                            <asp:ListItem Text="Friend" Value="Friend">
                                                                            </asp:ListItem>
                                                                            <asp:ListItem Text="Other" Value="Other">
                                                                            </asp:ListItem>
                                                                        </asp:DropDownList>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                </div>
                                                <div class="photo-column">
                                                    <asp:Label ID="lblEmployeePhoto" runat="server"
                                                        Text="Employee Photo">
                                                    </asp:Label>
                                                    <div class="photo-upload-area" id="modal_photo_area" runat="server"
                                                        clientidmode="Static">
                                                        <asp:FileUpload ID="fuStaffProfilePhoto" runat="server"
                                                            CssClass="hidden" onchange="previewEmployeePhoto(this);"
                                                            ClientIDMode="Static" />
                                                        <asp:HiddenField ID="hfCapturedPhoto" runat="server"
                                                            ClientIDMode="Static" EnableViewState="false" />


                                                        <div class="upload-placeholder" id="photo_placeholder"><i
                                                                class="far fa-user"></i>
                                                        </div>
                                                        <asp:Image ID="imgModalPhotoPreview" runat="server"
                                                            CssClass="hidden photo-preview-img"
                                                            AlternateText="Profile Preview" ClientIDMode="Static" />

                                                        <!-- Camera Preview -->
                                                        <div id="camera_preview_container" class="hidden"
                                                            style="width: 100%; height: 100%; position: absolute; top: 0; left: 0; z-index: 5; background: #000; border-radius: 12px; overflow: hidden;">
                                                            <video id="camera_video" autoplay playsinline
                                                                style="width: 100%; height: 100%; object-fit: cover;"></video>
                                                            <canvas id="camera_canvas" style="display: none;"></canvas>
                                                        </div>

                                                        <asp:Label ID="lblDragPhoto" runat="server"
                                                            Text="Live Photo Preview" ClientIDMode="Static">
                                                        </asp:Label>
                                                        <asp:Label ID="lblPhotoSub" runat="server" CssClass="sub"
                                                            Text="Capture real-time photo" ClientIDMode="Static">
                                                        </asp:Label>
                                                    </div>
                                                    <div class="photo-actions"
                                                        style="margin-top: 0.75rem; display: flex; gap: 0.5rem; flex-wrap: wrap; align-items: center;">
                                                        <asp:LinkButton ID="btnStartCamera" runat="server"
                                                            CssClass="btn-camera-start"
                                                            OnClientClick="return startCamera();">
                                                            <i class="fas fa-camera"></i> Start Camera
                                                        </asp:LinkButton>
                                                        <button type="button" id="btnCapture"
                                                            class="btn-camera-capture hidden"
                                                            onclick="capturePhoto();"><i class="fas fa-camera"></i>
                                                            Capture</button>
                                                        <button type="button" id="btnCancelPhoto"
                                                            class="btn-camera-cancel hidden" onclick="cancelPhoto();"><i
                                                                class="fas fa-times"></i>
                                                            Cancel</button>
                                                        <button type="button" id="btnScanFace"
                                                            class="btn-camera-start hidden" style="background:#6366f1;"
                                                            onclick="manualScanFace();"><i class="fas fa-search"></i>
                                                            Scan Face Data</button>
                                                        <span id="faceStatus"
                                                            style="font-size:0.75rem; font-weight:700; display:none; align-items:center; gap:4px;"></span>
                                                    </div>
                                                </div>
                                            </div>

                                            <div class="form-layout full-width step-content hidden" id="step2"
                                                runat="server" clientidmode="Static">
                                                <div class="full-width-column">
                                                    <div class="section-header">
                                                        <asp:Label ID="lblEmploymentDetailsHeader" runat="server"
                                                            Text="Employment Details &amp; Assets" CssClass="h3-like">
                                                        </asp:Label>
                                                    </div>
                                                    <asp:UpdatePanel ID="upStep2Fields" runat="server"
                                                        UpdateMode="Conditional">
                                                        <ContentTemplate>
                                                            <div class="form-row">
                                                                <div class="form-group">
                                                                    <asp:Label ID="lblDepartment" runat="server"
                                                                        Text="Department">
                                                                    </asp:Label>
                                                                    <asp:DropDownList ID="ddlDepartment" runat="server"
                                                                        AutoPostBack="true">
                                                                        <asp:ListItem Text="Select..." Value="">
                                                                        </asp:ListItem>
                                                                    </asp:DropDownList>
                                                                </div>
                                                                <div class="form-group">
                                                                    <asp:Label ID="lblDesignation" runat="server"
                                                                        Text="Designation">
                                                                    </asp:Label>
                                                                    <asp:DropDownList ID="ddlModalDesignation"
                                                                        runat="server">
                                                                        <asp:ListItem Text="Select Department first..."
                                                                            Value="">
                                                                        </asp:ListItem>
                                                                    </asp:DropDownList>
                                                                </div>
                                                            </div>
                                                            <div class="form-row">
                                                                <div class="form-group">
                                                                    <asp:Label ID="lblBranch" runat="server"
                                                                        Text="Branch">
                                                                    </asp:Label>
                                                                    <asp:DropDownList ID="ddlModalBranch" runat="server"
                                                                        AutoPostBack="true">
                                                                    </asp:DropDownList>
                                                                </div>
                                                                <div class="form-group">
                                                                    <asp:Label ID="lblShift" runat="server"
                                                                        Text="Shift">
                                                                    </asp:Label>
                                                                    <asp:DropDownList ID="ddlShift" runat="server">
                                                                        <asp:ListItem Text="Select..." Value="">
                                                                        </asp:ListItem>
                                                                        <asp:ListItem Text="9.00 Am to 6.00 Pm"
                                                                            Value="9.00 Am to 6.00 Pm">
                                                                        </asp:ListItem>
                                                                        <asp:ListItem Text="9.30 Am to 6.30 Pm"
                                                                            Value="9.30 Am to 6.30 Pm">
                                                                        </asp:ListItem>
                                                                        <asp:ListItem Text="10.00 Am to 7.00 Pm"
                                                                            Value="10.00 Am to 7.00 Pm">
                                                                        </asp:ListItem>
                                                                    </asp:DropDownList>
                                                                </div>
                                                            </div>
                                                        </ContentTemplate>
                                                    </asp:UpdatePanel>
                                                    <div class="form-row">
                                                        <div class="form-group">
                                                            <asp:Label ID="lblEmployeeType" runat="server"
                                                                Text="Employee Type">
                                                            </asp:Label>
                                                            <asp:DropDownList ID="ddlEmployeeType" runat="server">
                                                                <asp:ListItem Text="Full-Time" Value="Full-Time">
                                                                </asp:ListItem>
                                                                <asp:ListItem Text="Contract" Value="Contract">
                                                                </asp:ListItem>
                                                                <asp:ListItem Text="Intern" Value="Intern">
                                                                </asp:ListItem>
                                                            </asp:DropDownList>
                                                        </div>
                                                    </div>
                                                    <div class="form-row">
                                                        <div class="form-group">
                                                            <asp:Label ID="lblProbationMonths" runat="server"
                                                                Text="Probation (Months)">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtProbationMonths" runat="server"
                                                                Text="3">
                                                            </asp:TextBox>
                                                        </div>
                                                        <div class="form-group">
                                                            <asp:Label ID="lblInterviewedBy" runat="server"
                                                                Text="Interviewed By">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtInterviewedBy" runat="server"
                                                                placeholder="Interviewer Name"></asp:TextBox>
                                                        </div>
                                                    </div>
                                                    <div class="form-group" style="margin-top:0.5rem;">
                                                        <asp:Label ID="lblAppointmentDetails" runat="server"
                                                            Text="Appointment Details">
                                                        </asp:Label>
                                                        <asp:TextBox ID="txtAppointmentDetails" runat="server"
                                                            placeholder="e.g., Ref: FYL/2024/101"></asp:TextBox>
                                                    </div>
                                                    <div class="form-row" style="margin-top:0.5rem;">
                                                        <div class="form-group">
                                                            <asp:Label ID="lblEmploymentID" runat="server"
                                                                Text="Employment ID">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtEmploymentID" runat="server"
                                                                placeholder="Enter Employment ID"></asp:TextBox>
                                                        </div>
                                                        <div class="form-group">
                                                            <asp:Label ID="lblRights" runat="server" Text="Rights">
                                                            </asp:Label>
                                                            <asp:DropDownList ID="ddlRights" runat="server">
                                                                <asp:ListItem Text="Select..." Value="">
                                                                </asp:ListItem>
                                                                <asp:ListItem Text="Super Admin" Value="Super Admin">
                                                                </asp:ListItem>
                                                                <asp:ListItem Text="HRFDYL" Value="HRFDYL">
                                                                </asp:ListItem>
                                                                <asp:ListItem Text="Staff" Value="Staff">
                                                                </asp:ListItem>
                                                            </asp:DropDownList>
                                                        </div>
                                                    </div>
                                                    <div class="form-row">
                                                        <div class="form-group">
                                                            <div style="display:flex; align-items:center; gap:0.5rem;">
                                                                <asp:Label ID="lblCreateID" runat="server"
                                                                    Text="Create ID" style="margin:0;"></asp:Label>
                                                                <input type="checkbox" id="chkFetchFromEmpID"
                                                                    runat="server" clientidmode="Static"
                                                                    style="width:14px; height:14px; accent-color:#d97706; cursor:pointer;"
                                                                    onclick="handleFetchFromEmpID(this)" />
                                                            </div>
                                                            <asp:TextBox ID="txtCreateID" runat="server"
                                                                placeholder="Enter ID">
                                                            </asp:TextBox>
                                                        </div>
                                                        <div class="form-group">
                                                            <asp:Label ID="lblSetPin" runat="server" Text="Set Pin">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtSetPin" runat="server"
                                                                placeholder="Enter PIN">
                                                            </asp:TextBox>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>

                                            <div class="form-layout full-width step-content hidden" id="step3"
                                                runat="server" clientidmode="Static">
                                                <div class="full-width-column">
                                                    <div class="section-header">
                                                        <asp:Label ID="lblFinancialInfoHeader" runat="server"
                                                            Text="Financial Information" CssClass="h3-like">
                                                        </asp:Label>
                                                    </div>
                                                    <div
                                                        style="display:grid; grid-template-columns:repeat(3,1fr); gap:1rem; width:100%; margin-bottom:1.25rem;">
                                                        <div style="display:flex; flex-direction:column; gap:0.4rem;">
                                                            <asp:Label ID="lblBaseSalary" runat="server"
                                                                Text="Base Salary (&#8377;)"
                                                                style="font-size:0.7rem; font-weight:800; color:#64748b; text-transform:uppercase; letter-spacing:0.05em;">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtBaseSalary" runat="server" Text="0"
                                                                style="padding:0.5rem 0.75rem; border:1.5px solid #e2e8f0; border-radius:8px; font-size:0.95rem; font-weight:700; text-align:right; background:#f8fafc; width:100%; box-sizing:border-box;"
                                                                oninput="calcSalaryBreakdown(this.value)">
                                                            </asp:TextBox>
                                                        </div>
                                                        <div style="display:flex; flex-direction:column; gap:0.4rem;">
                                                            <asp:Label ID="lblPerDay" runat="server"
                                                                Text="Per Day (&#8377;)"
                                                                style="font-size:0.7rem; font-weight:800; color:#64748b; text-transform:uppercase; letter-spacing:0.05em;">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtPerDay" runat="server" Text="0"
                                                                ReadOnly="true"
                                                                style="padding:0.5rem 0.75rem; border:1.5px solid #bbf7d0; border-radius:8px; font-size:0.95rem; font-weight:700; text-align:right; background:#f0fdf4; color:#15803d; width:100%; box-sizing:border-box;">
                                                            </asp:TextBox>
                                                        </div>
                                                        <div style="display:flex; flex-direction:column; gap:0.4rem;">
                                                            <asp:Label ID="lblPerHour" runat="server"
                                                                Text="Per Hour (&#8377;)"
                                                                style="font-size:0.7rem; font-weight:800; color:#64748b; text-transform:uppercase; letter-spacing:0.05em;">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtPerHour" runat="server" Text="0"
                                                                ReadOnly="true"
                                                                style="padding:0.5rem 0.75rem; border:1.5px solid #bbf7d0; border-radius:8px; font-size:0.95rem; font-weight:700; text-align:right; background:#f0fdf4; color:#15803d; width:100%; box-sizing:border-box;">
                                                            </asp:TextBox>
                                                        </div>
                                                    </div>
                                                    <div class="eligibility-well">
                                                        <label class="checkbox-group">
                                                            <asp:CheckBox ID="chkESIEligible" runat="server" />
                                                            <span>ESI Eligible</span>
                                                        </label>
                                                        <label class="checkbox-group">
                                                            <asp:CheckBox ID="chkPFEligible" runat="server" />
                                                            <span>PF Eligible</span>
                                                        </label>
                                                    </div>
                                                    <div class="section-divider" style="margin-top:1.5rem;">Bank Account
                                                        Details</div>
                                                    <div class="form-row">
                                                        <div class="form-group">
                                                            <asp:Label ID="lblAccountHolderName" runat="server"
                                                                Text="Account Holder Name">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtAccountHolderName" runat="server"
                                                                placeholder="As per Bank Record"></asp:TextBox>
                                                        </div>
                                                        <div class="form-group">
                                                            <asp:Label ID="lblAccountType" runat="server"
                                                                Text="Account Type">
                                                            </asp:Label>
                                                            <asp:DropDownList ID="ddlAccountType" runat="server">
                                                                <asp:ListItem Text="Savings" Value="Savings">
                                                                </asp:ListItem>
                                                                <asp:ListItem Text="Current" Value="Current">
                                                                </asp:ListItem>
                                                            </asp:DropDownList>
                                                        </div>
                                                    </div>
                                                    <div class="form-row">
                                                        <div class="form-group">
                                                            <asp:Label ID="lblBankName" runat="server" Text="Bank Name">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtBankName" runat="server"
                                                                placeholder="e.g. HDFC, SBI">
                                                            </asp:TextBox>
                                                        </div>
                                                        <div class="form-group">
                                                            <asp:Label ID="lblAccountNumber" runat="server"
                                                                Text="Account Number">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtAccountNumber" runat="server"
                                                                placeholder="Enter Account Number"></asp:TextBox>
                                                        </div>
                                                    </div>
                                                    <div class="form-row">
                                                        <div class="form-group">
                                                            <asp:Label ID="lblIFSCCode" runat="server" Text="IFSC Code">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtIFSCCode" runat="server"
                                                                placeholder="e.g. HDFC0001234">
                                                            </asp:TextBox>
                                                        </div>
                                                        <div class="form-group">
                                                            <asp:Label ID="lblPANNumber" runat="server"
                                                                Text="PAN Number">
                                                            </asp:Label>
                                                            <asp:TextBox ID="txtPANNumber" runat="server"
                                                                placeholder="Enter PAN Number">
                                                            </asp:TextBox>
                                                        </div>
                                                    </div>
                                                    <div class="section-divider" style="margin-top:2rem;">
                                                        <asp:Label ID="lblDocumentsHeader" runat="server"
                                                            Text="Document Uploads" CssClass="h3-like">
                                                        </asp:Label>
                                                    </div>
                                                    <asp:UpdatePanel ID="upDocuments" runat="server"
                                                        UpdateMode="Conditional">
                                                        <ContentTemplate>
                                                            <div id="document_list_container">
                                                                <asp:Repeater ID="rptDocuments" runat="server">
                                                                    <ItemTemplate>
                                                                        <div class="form-row doc-row">
                                                                            <div class="form-group" style="flex:1;">
                                                                                <asp:Label ID="lblDocNameLabel"
                                                                                    runat="server" Text="Document Name">
                                                                                </asp:Label>
                                                                                <asp:TextBox ID="txtDocName"
                                                                                    runat="server"
                                                                                    Text='<%# Eval("DocName") %>'
                                                                                    placeholder="e.g. Aadhaar, Degree">
                                                                                </asp:TextBox>
                                                                                <asp:HiddenField ID="hfDocId"
                                                                                    runat="server"
                                                                                    Value='<%# Eval("Id") %>' />
                                                                                <asp:HiddenField ID="hfFilePath"
                                                                                    runat="server"
                                                                                    Value='<%# Eval("FilePath") %>' />
                                                                            </div>
                                                                            <div class="form-group" style="flex:1;">
                                                                                <asp:Label ID="Label1" runat="server"
                                                                                    Text="Upload File">
                                                                                </asp:Label>
                                                                                <div
                                                                                    style="display:flex; align-items:center; gap:0.5rem;">
                                                                                    <asp:FileUpload ID="fuDoc"
                                                                                        runat="server"
                                                                                        onchange="previewDocument(this)" />
                                                                                    <asp:HyperLink ID="lnkViewDoc"
                                                                                        runat="server" Target="_blank"
                                                                                        style='<%# If(String.IsNullOrEmpty(Eval("FilePath").ToString()), "display:none;", "display:inline-block;") %>'
                                                                                        NavigateUrl='<%# If(Not String.IsNullOrEmpty(Eval("FilePath").ToString()), "~/" & Eval("FilePath"), "#") %>'
                                                                                        CssClass="btn-view-doc">
                                                                                        <i class="far fa-eye"
                                                                                            style="margin-right:4px;"></i>View
                                                                                    </asp:HyperLink>
                                                                                </div>
                                                                            </div>
                                                                            <div style="margin-top:1.5rem;">
                                                                                <asp:LinkButton ID="btnRemoveDoc"
                                                                                    runat="server"
                                                                                    OnClick="btnRemoveDoc_Click"
                                                                                    CommandArgument='<%# Container.ItemIndex %>'
                                                                                    CssClass="btn-remove-doc">
                                                                                    <i class="fas fa-trash"></i>
                                                                                </asp:LinkButton>
                                                                            </div>
                                                                        </div>
                                                                    </ItemTemplate>
                                                                </asp:Repeater>
                                                            </div>
                                                            <asp:Button ID="btnAddDocument" runat="server"
                                                                Text="+ Add More Document" CssClass="btnAddDoc"
                                                                OnClick="btnAddDocument_Click"
                                                                UseSubmitBehavior="false" />
                                                        </ContentTemplate>
                                                    </asp:UpdatePanel>
                                                </div>
                                            </div>


                                            <div class="form-layout full-width step-content hidden" id="step4"
                                                runat="server" clientidmode="Static">
                                                <div class="full-width-column">
                                                    <div class="section-header">
                                                        <asp:Label ID="lblOnboardingDetailsHeader" runat="server"
                                                            Text="Onboarding Details" CssClass="h3-like">
                                                        </asp:Label>
                                                    </div>
                                                    <div class="onboarding-well">
                                                        <div class="ready-to-onboard">
                                                            <div class="success-icon-large"><i class="fas fa-check"></i>
                                                            </div>
                                                            <asp:Label ID="lblReadyToOnboardTitle" runat="server"
                                                                Text="Ready to Onboard" CssClass="h4-like">
                                                            </asp:Label>
                                                            <asp:Label ID="lblReadyToOnboardSubtitle" runat="server"
                                                                Text="Review all steps before clicking 'Complete' to save the staff record.">
                                                            </asp:Label>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                        <div
                                            style="display:flex; justify-content:space-between; padding-top:1.5rem; border-top:1px solid #f1f5f9;">
                                            <div style="display:flex; align-items:center; gap:1rem;">
                                                <asp:Button ID="btnCancelModal" runat="server"
                                                    CssClass="btn-exit-cancel" Text="Cancel" EnableViewState="false"
                                                    UseSubmitBehavior="false" />
                                                <div class="verified-toggle-container" id="verified_footer_container"
                                                    runat="server" clientidmode="Static">
                                                    <label class="professional-checkbox-wrapper">
                                                        <input type="checkbox" id="chkVerified" runat="server"
                                                            class="custom-checkbox" />
                                                        <div class="checkbox-visual">
                                                            <i class="fas fa-check-circle verified-tick"></i>
                                                            <span class="verified-label">Verified</span>
                                                        </div>
                                                    </label>
                                                </div>
                                                <div class="active-toggle-container" id="active_footer_container"
                                                    runat="server" clientidmode="Static">
                                                    <label class="checkbox-group">
                                                        <asp:CheckBox ID="chkIsStaffActive" runat="server"
                                                            Checked="true" onclick="toggleActiveStatus(this)" />
                                                        <span class="active-status-label" id="lblActiveStatus">
                                                            <i class="fas fa-circle status-dot"
                                                                style="color: #22c55e; font-size: 8px; margin-right: 4px;"></i>
                                                            <span class="status-text">Active</span>
                                                        </span>
                                                    </label>
                                                </div>
                                            </div>
                                            <div style="display:flex; gap:1rem;">
                                                <asp:Button ID="btnPrevStep" runat="server"
                                                    CssClass="btn-prev-step hidden" Text="Previous"
                                                    EnableViewState="false" UseSubmitBehavior="false" />
                                                <asp:Button ID="btnSaveStaff" runat="server"
                                                    CssClass="btn-next-step hidden" Text="Complete Registration"
                                                    OnClick="btnSaveStaff_Click" UseSubmitBehavior="false"
                                                    CausesValidation="false" OnClientClick="showLoader();" />

                                                <asp:Button ID="btnSaveContinue" runat="server" CssClass="btn-next-step"
                                                    Text="Save &amp; Continue" EnableViewState="false"
                                                    OnClientClick="return handleRegistrationStep();" />
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

        <%-- View Employee Details Modal --%>
            <div id="viewEmployeeModal" class="modal-overlay hidden" runat="server" clientidmode="Static">
                <div class="modal-container view-modal">
                    <div class="modal-header-premium">
                        <div class="header-main">
                            <i class="fas fa-id-card-alt" style="font-size: 1.5rem; color: #d97706;"></i>
                            <div>
                                <h2 style="margin: 0; font-size: 1.25rem; color: #1e293b;">
                                    Employee Details</h2>
                                <p style="margin: 0; font-size: 0.85rem; color: #64748b;">
                                    Viewing complete profile
                                    for <asp:Label ID="lblViewEmpNameHeader" runat="server" Font-Bold="true">
                                    </asp:Label>
                                </p>
                            </div>
                        </div>
                        <asp:Button ID="btnCloseViewModal" runat="server" CssClass="btn-settings" Text="&#x2715;"
                            OnClientClick="document.getElementById('viewEmployeeModal').classList.add('hidden'); return false;" />
                    </div>
                    <div class="modal-body-scrollable" style="padding: 1.5rem;">
                        <div class="view-grid" style="display: grid; gap: 2rem;">

                            <!-- Employee Photo Section -->
                            <div class="view-section"
                                style="display:flex; align-items:center; gap:1.5rem; background:linear-gradient(135deg,#fffbeb,#fef3c7); border-radius:16px; padding:1.25rem 1.5rem; border:1px solid #fde68a;">
                                <div id="viewPhotoPlaceholder" runat="server" clientidmode="Static"
                                    style="width:90px; height:90px; border-radius:50%; background:#e2e8f0; display:flex; align-items:center; justify-content:center; flex-shrink:0;">
                                    <i class="far fa-user" style="font-size:2.2rem; color:#94a3b8;"></i>
                                </div>
                                <asp:Image ID="imgViewEmployeePhoto" runat="server"
                                    style="width:90px; height:90px; border-radius:50%; object-fit:cover; border:3px solid #d97706; flex-shrink:0; display:block;"
                                    AlternateText="Employee Photo" Visible="false" />
                                <div>
                                    <p
                                        style="margin:0; font-size:0.7rem; font-weight:700; color:#92400e; text-transform:uppercase; letter-spacing:0.05em;">
                                        Employee Photo</p>
                                    <asp:Label ID="lblViewEmpPhotoName" runat="server"
                                        style="font-size:1.1rem; font-weight:700; color:#1e293b; display:block; margin-top:0.25rem;">
                                    </asp:Label>
                                    <asp:Label ID="lblViewEmpPhotoDept" runat="server"
                                        style="font-size:0.85rem; color:#64748b; display:block;">
                                    </asp:Label>
                                </div>
                            </div>

                            <!-- Personal Section -->
                            <div class="view-section">
                                <h3 class="view-section-title"
                                    style="font-size: 0.9rem; color: #d97706; border-bottom: 2px solid #fef3c7; padding-bottom: 0.5rem; margin-bottom: 1rem;">
                                    <i class="fas fa-user-circle"></i> Personal Information
                                </h3>
                                <div class="view-info-container"
                                    style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem;">
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">First
                                            Name</label>
                                        <asp:Label ID="lblViewFirstName" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Last
                                            Name</label>
                                        <asp:Label ID="lblViewLastName" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Official
                                            Phone</label>
                                        <asp:Label ID="lblViewOfficialPhone" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Personal
                                            Phone</label>
                                        <asp:Label ID="lblViewPhone" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Email</label>
                                        <asp:Label ID="lblViewEmail" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">DOB</label>
                                        <asp:Label ID="lblViewDOB" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Gender</label>
                                        <asp:Label ID="lblViewGender" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Marital
                                            Status</label>
                                        <asp:Label ID="lblViewMaritalStatus" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Reference
                                            ID</label>
                                        <asp:Label ID="lblViewReferenceID" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item" style="grid-column: span 2;">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Primary
                                            Emergency Contact</label>
                                        <asp:Label ID="lblViewPrimaryEmergencyName" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b; display: block;">
                                        </asp:Label>
                                        <asp:Label ID="lblViewPrimaryEmergencyPhone" runat="server"
                                            style="font-size: 0.9rem; color: #64748b; font-weight: 500;">
                                        </asp:Label>
                                    </div>

                                    <div class="view-item"
                                        style="grid-column: span 3; border-top: 1px solid #f1f5f9; padding-top: 1rem; margin-top: 0.5rem;">
                                        <p
                                            style="margin:0 0 0.75rem 0; font-size:0.75rem; font-weight:700; color:#d97706; text-transform:uppercase;">
                                            Secondary Emergency Contact</p>
                                        <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem;">
                                            <div>
                                                <label
                                                    style="display: block; font-size: 0.65rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Name</label>
                                                <asp:Label ID="lblViewSecondaryEmergencyName" runat="server"
                                                    style="font-size: 0.95rem; font-weight: 600; color: #1e293b;">
                                                </asp:Label>
                                            </div>
                                            <div>
                                                <label
                                                    style="display: block; font-size: 0.65rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Phone(s)</label>
                                                <asp:Label ID="lblViewSecondaryPhone" runat="server"
                                                    style="font-size: 0.95rem; font-weight: 600; color: #1e293b; display: block;">
                                                </asp:Label>
                                                <asp:Label ID="lblViewSecondaryPhone2" runat="server"
                                                    style="font-size: 0.85rem; color: #64748b; font-weight: 500;">
                                                </asp:Label>
                                            </div>
                                            <div>
                                                <label
                                                    style="display: block; font-size: 0.65rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Relationship</label>
                                                <asp:Label ID="lblViewSecondaryRelationship" runat="server"
                                                    style="font-size: 0.95rem; font-weight: 600; color: #1e293b;">
                                                </asp:Label>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="view-item" style="grid-column: span 2;">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Permanent
                                            Address</label>
                                        <asp:Label ID="lblViewAddress" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item" style="grid-column: span 3;">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Temporary
                                            Address</label>
                                        <asp:Label ID="lblViewTempAddress" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                </div>
                            </div>

                            <!-- Employment Section -->
                            <div class="view-section">
                                <h3 class="view-section-title"
                                    style="font-size: 0.9rem; color: #d97706; border-bottom: 2px solid #fef3c7; padding-bottom: 0.5rem; margin-bottom: 1rem;">
                                    <i class="fas fa-briefcase"></i> Employment Details
                                </h3>
                                <div class="view-info-container"
                                    style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem;">
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Employee
                                            ID</label>
                                        <asp:Label ID="lblViewEmpID" runat="server"
                                            style="background: #fef3c7; color: #d97706; padding: 4px 12px; border-radius: 8px; font-weight: 700;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Designation</label>
                                        <asp:Label ID="lblViewDesignation" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Department</label>
                                        <asp:Label ID="lblViewDept" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Branch</label>
                                        <asp:Label ID="lblViewBranch" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">DOJ</label>
                                        <asp:Label ID="lblViewDOJ" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item" id="viewRelievedDateContainer" runat="server">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Relieved
                                            Date</label>
                                        <asp:Label ID="lblViewRelievedDate" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #ef4444;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Status</label>
                                        <asp:Label ID="lblViewStatus" runat="server"
                                            style="font-size: 0.9rem; font-weight: 700; color: #22c55e;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Employee
                                            Type</label>
                                        <asp:Label ID="lblViewEmpType" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Probation</label>
                                        <asp:Label ID="lblViewProbation" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Interviewed
                                            By</label>
                                        <asp:Label ID="lblViewInterviewer" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Appointment</label>
                                        <asp:Label ID="lblViewAppointment" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Rights</label>
                                        <asp:Label ID="lblViewRights" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">ID
                                            / PIN</label>
                                        <asp:Label ID="lblViewIDPIN" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Create
                                            ID</label>
                                        <asp:Label ID="lblViewCreateID" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                </div>
                            </div>

                            <!-- Financial Section -->
                            <div class="view-section">
                                <h3 class="view-section-title"
                                    style="font-size: 0.9rem; color: #d97706; border-bottom: 2px solid #fef3c7; padding-bottom: 0.5rem; margin-bottom: 1rem;">
                                    <i class="fas fa-wallet"></i> Financial Information
                                </h3>
                                <div class="view-info-container"
                                    style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem;">
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Base
                                            Salary</label>
                                        <asp:Label ID="lblViewSalary" runat="server"
                                            style="font-size: 1.1rem; font-weight: 800; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Per
                                            Day</label>
                                        <asp:Label ID="lblViewPerDay" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Per
                                            Hour</label>
                                        <asp:Label ID="lblViewPerHour" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">ESI
                                            Eligibility</label>
                                        <asp:Label ID="lblViewESI" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">PF
                                            Eligibility</label>
                                        <asp:Label ID="lblViewPF" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Account
                                            Holder</label>
                                        <asp:Label ID="lblViewAccHolder" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Account
                                            Type</label>
                                        <asp:Label ID="lblViewAccType" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Account
                                            No</label>
                                        <asp:Label ID="lblViewAccNo" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">Bank
                                            Name</label>
                                        <asp:Label ID="lblViewBank" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">IFSC
                                            Code</label>
                                        <asp:Label ID="lblViewIFSC" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                    <div class="view-item">
                                        <label
                                            style="display: block; font-size: 0.7rem; font-weight: 700; color: #94a3b8; text-transform: uppercase;">PAN
                                            Number</label>
                                        <asp:Label ID="lblViewPAN" runat="server"
                                            style="font-size: 1rem; font-weight: 600; color: #1e293b;">
                                        </asp:Label>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <%-- Exit Protocol Modal --%>
                <div id="exitModal" class="modal-overlay hidden" runat="server" clientidmode="Static">
                    <div class="modal-container">
                        <div class="modal-sidebar">
                            <div class="sidebar-header">
                                <div class="exit-icon-box"><i class="fas fa-sign-out-alt"></i>
                                </div>
                                <asp:Label ID="lblExitProtocolTitle" runat="server" Text="Exit Protocol"
                                    CssClass="h2-like"></asp:Label>
                                <asp:Label ID="lblExitEmployeeName" runat="server" Text="Official relieving process">
                                </asp:Label>
                            </div>
                            <div class="steps-nav">
                                <div class="step-item exit-step active" data-step="1"><span class="step-number">1</span>
                                    <asp:Label ID="lblExitStep1Label" runat="server" CssClass="step-label"
                                        Text="Timeline &amp; Document">
                                    </asp:Label>
                                </div>
                                <div class="step-item exit-step" data-step="2"><span class="step-number">2</span>
                                    <asp:Label ID="lblExitStep2Label" runat="server" CssClass="step-label"
                                        Text="Compliance Check">
                                    </asp:Label>
                                </div>
                                <div class="step-item exit-step" data-step="3"><span class="step-number">3</span>
                                    <asp:Label ID="lblExitStep3Label" runat="server" CssClass="step-label"
                                        Text="Inventory Handover">
                                    </asp:Label>
                                </div>
                                <div class="step-item exit-step" data-step="4"><span class="step-number">4</span>
                                    <asp:Label ID="lblExitStep4Label" runat="server" CssClass="step-label"
                                        Text="Final Verification">
                                    </asp:Label>
                                </div>
                            </div>
                            <div class="sidebar-footer">
                                <div class="help-box">
                                    <asp:Label ID="lblExitProtocolHelpSub" runat="server"
                                        Text="Ensure all company assets are collected before issuing the relieving letter.">
                                    </asp:Label>
                                </div>
                            </div>
                        </div>
                        <div class="modal-main">
                            <div
                                style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:2rem;">
                                <div>
                                    <asp:Label ID="lblExitFormTitle" runat="server" Text="Timeline &amp; Documentation"
                                        CssClass="h2-like">
                                    </asp:Label>
                                    <asp:Label ID="lblExitFormSubtitle" runat="server"
                                        Text="Set the relieving date and issue necessary documents.">
                                    </asp:Label>
                                </div>
                                <asp:Button ID="btnCloseExitModal" runat="server" CssClass="btn-close-exit"
                                    Text="&#x2715;" EnableViewState="false" UseSubmitBehavior="false" />
                            </div>
                            <div class="modal-body-scrollable">
                                <div class="exit-step-content" id="exitStep1" runat="server" clientidmode="Static">
                                    <div class="form-row">
                                        <div class="form-group">
                                            <asp:Label ID="lblDateOfRelieving" runat="server" Text="DATE OF RELIEVING">
                                            </asp:Label>
                                            <asp:TextBox ID="txtDateOfRelieving" runat="server" TextMode="Date">
                                            </asp:TextBox>
                                        </div>
                                        <div class="form-group">
                                            <div class="eligibility-well"><label class="checkbox-group">
                                                    <asp:CheckBox ID="chkIssueExperienceLetter" runat="server" />
                                                    <span>Issue Experience Letter</span>
                                                </label></div>
                                        </div>
                                    </div>
                                </div>
                                <div class="exit-step-content hidden" id="exitStep2" runat="server"
                                    clientidmode="Static">
                                    <div class="toggle-card">
                                        <div class="toggle-info">
                                            <asp:Label ID="lblBalanceSalary" runat="server" Text="Balance Salary"
                                                CssClass="strong-like">
                                            </asp:Label>
                                        </div>
                                        <label class="switch"><input type="checkbox" checked="checked" runat="server"
                                                id="chkBalanceSalary" /><span class="slider round"></span></label>
                                    </div>
                                    <div class="toggle-row">
                                        <div class="toggle-card">
                                            <div class="toggle-info">
                                                <asp:Label ID="lblServedNoticePeriod" runat="server"
                                                    Text="Served Notice Period" CssClass="strong-like">
                                                </asp:Label>
                                            </div>
                                            <label class="switch"><input type="checkbox" checked="checked"
                                                    runat="server" id="chkServedNoticePeriod" /><span
                                                    class="slider round"></span></label>
                                        </div>
                                        <div class="toggle-card">
                                            <div class="toggle-info">
                                                <asp:Label ID="lblOfficialNoticeIssued" runat="server"
                                                    Text="Official Notice Issued" CssClass="strong-like">
                                                </asp:Label>
                                            </div>
                                            <label class="switch"><input type="checkbox" runat="server"
                                                    id="chkOfficialNoticeIssued" /><span
                                                    class="slider round"></span></label>
                                        </div>
                                    </div>
                                </div>
                                <div class="exit-step-content hidden" id="exitStep3" runat="server"
                                    clientidmode="Static">
                                    <div class="inventory-card">
                                        <div class="form-row">
                                            <div class="form-group">
                                                <asp:Label ID="lblMobileTransferTo" runat="server"
                                                    Text="Mobile - TRANSFER TO">
                                                </asp:Label>
                                                <asp:DropDownList ID="ddlMobileTransferTo" runat="server">
                                                    <asp:ListItem Text="Select..." Value="">
                                                    </asp:ListItem>
                                                </asp:DropDownList>
                                            </div>
                                            <div class="form-group">
                                                <asp:Label ID="lblMobileTransferDate" runat="server"
                                                    Text="TRANSFER DATE">
                                                </asp:Label>
                                                <asp:TextBox ID="txtMobileTransferDate" runat="server" TextMode="Date">
                                                </asp:TextBox>
                                            </div>
                                        </div>
                                        <div class="form-row">
                                            <div class="form-group">
                                                <asp:Label ID="lblSystemTransferTo" runat="server"
                                                    Text="System - TRANSFER TO">
                                                </asp:Label>
                                                <asp:DropDownList ID="ddlSystemTransferTo" runat="server">
                                                    <asp:ListItem Text="Select..." Value="">
                                                    </asp:ListItem>
                                                </asp:DropDownList>
                                            </div>
                                            <div class="form-group">
                                                <asp:Label ID="lblSystemTransferDate" runat="server"
                                                    Text="TRANSFER DATE">
                                                </asp:Label>
                                                <asp:TextBox ID="txtSystemTransferDate" runat="server" TextMode="Date">
                                                </asp:TextBox>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="exit-step-content hidden" id="exitStep4" runat="server"
                                    clientidmode="Static">
                                    <div class="form-group">
                                        <asp:TextBox ID="txtNotes" runat="server" TextMode="MultiLine" Rows="5"
                                            placeholder="Physical keys returned, ID badge collected, any specific remarks...">
                                        </asp:TextBox>
                                    </div>
                                    <div class="secure-verify-card">
                                        <div class="secure-icon-box"><i class="fas fa-shield-alt"></i></div>
                                        <div>
                                            <asp:Label ID="lblSecureIdentityVerification" runat="server"
                                                Text="Secure Identity Verification" CssClass="h3-like">
                                            </asp:Label>
                                            <asp:Label ID="lblSecureContentP" runat="server"
                                                Text="To finalize the exit, please authenticate using a One-Time Password sent to the registered mobile number.">
                                            </asp:Label>
                                            <div class="otp-request-row">
                                                <asp:Label ID="lblMaskedPhone" runat="server" CssClass="masked-phone"
                                                    Text="+91 98*** **234"></asp:Label>
                                                <asp:Button ID="btnRequestOtp" runat="server" CssClass="btn-request-otp"
                                                    Text="Request OTP" EnableViewState="false" UseSubmitBehavior="false"
                                                    OnClientClick="return false;" />
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div
                                style="display:flex; justify-content:space-between; padding-top:1.5rem; border-top:1px solid #f1f5f9;">
                                <div>
                                    <asp:Button ID="btnExitCancel" runat="server" CssClass="btn-exit-cancel"
                                        Text="Cancel" EnableViewState="false" UseSubmitBehavior="false" />
                                </div>
                                <div style="display:flex; gap:1rem;">
                                    <asp:Button ID="btnExitPrev" runat="server" CssClass="btn-exit-prev hidden"
                                        Text="Previous" EnableViewState="false" UseSubmitBehavior="false" />
                                    <asp:Button ID="btnExitContinue" runat="server" CssClass="btn-exit-continue"
                                        Text="Continue" EnableViewState="false" UseSubmitBehavior="false" />
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </ContentTemplate>
            <Triggers>
                <asp:PostBackTrigger ControlID="btnSaveStaff" />
            </Triggers>
        </asp:UpdatePanel>

                <script type="text/javascript">

                    function pageLoad() {
                        // Re-initialize all logic on every partial postback
                        initStaffModalLogic();
                    }

                    function initStaffModalLogic() {
                        const hfCurrentStep = document.getElementById('<%= hfCurrentStep.ClientID %>');
                        const hfIsModalOpen = document.getElementById('hfIsModalOpen');
                        const modal = document.getElementById('<%= addStaffModal.ClientID %>');

                        if (!hfCurrentStep || !modal) return;

                        // Sync currentStep from hidden field
                        let currentStep = parseInt(hfCurrentStep.value) || 1;
                        const totalSteps = 4;

                        // UI Elements
                        const lblModalFormTitle = document.getElementById('<%= lblModalFormTitle.ClientID %>');
                        const lblSidebarSubtitle = document.getElementById('<%= lblModalSidebarSubtitle.ClientID %>');
                        const btnPrev = document.getElementById('<%= btnPrevStep.ClientID %>');
                        const btnSaveContinue = document.getElementById('<%= btnSaveContinue.ClientID %>');
                        const btnSaveStaff = document.getElementById('<%= btnSaveStaff.ClientID %>');

                        // Show/Hide Modal based on hidden field
                        if (hfIsModalOpen && hfIsModalOpen.value === "1") {
                            modal.classList.remove('hidden');
                        } else {
                            modal.classList.add('hidden');
                        }

                        function updateStepUI() {
                            // Update sidebar step info
                            if (lblSidebarSubtitle) lblSidebarSubtitle.textContent = 'Step ' + currentStep + ' of ' + totalSteps;

                            // Update Modal Title based on step
                            if (lblModalFormTitle) {
                                switch (currentStep) {
                                    case 1: lblModalFormTitle.textContent = "Personal Information"; break;
                                    case 2: lblModalFormTitle.textContent = "Employment Details"; break;
                                    case 3: lblModalFormTitle.textContent = "Financial Information"; break;
                                    case 4: lblModalFormTitle.textContent = "Onboarding Confirmation"; break;
                                }
                            }

                            // Show/Hide step contents
                            document.querySelectorAll('.step-content').forEach((el, idx) => {
                                el.classList.toggle('hidden', (idx + 1) !== currentStep);
                            });

                            // Update step indicators
                            document.querySelectorAll('#' + modal.id + ' .step-item').forEach((item, i) => {
                                item.classList.remove('active', 'completed');
                                const num = item.querySelector('.step-number');
                                if (i + 1 === currentStep) {
                                    item.classList.add('active');
                                    if (num) {
                                        num.textContent = i + 1;
                                        num.style.background = '#d97706';
                                        num.style.color = 'white';
                                    }
                                } else if (i + 1 < currentStep) {
                                    item.classList.add('completed');
                                    if (num) {
                                        num.innerHTML = '<i class="fas fa-check"></i>';
                                        num.style.background = '#22c55e';
                                        num.style.color = 'white';
                                    }
                                } else {
                                    if (num) {
                                        num.textContent = i + 1;
                                        num.style.background = '#e2e8f0';
                                        num.style.color = '#64748b';
                                    }
                                }
                            });

                            // Toggle Footer Buttons & Status
                            if (btnPrev) {
                                if (currentStep === 1) btnPrev.classList.add('hidden');
                                else btnPrev.classList.remove('hidden');
                            }
                            if (btnSaveContinue) {
                                btnSaveContinue.classList.toggle('hidden', currentStep === totalSteps);
                            }
                            if (btnSaveStaff) {
                                btnSaveStaff.classList.toggle('hidden', currentStep !== totalSteps);
                            }

                            const vContainer = document.getElementById('verified_footer_container');
                            const aContainer = document.getElementById('active_footer_container');
                            if (vContainer) vContainer.classList.toggle('hidden', currentStep !== 1);
                            if (aContainer) aContainer.classList.toggle('hidden', currentStep !== 2);

                            // Sync hidden field
                            hfCurrentStep.value = currentStep;
                        }

                        function validateStep1() {
                            const fields = [
                                { id: '<%= txtModalFirstName.ClientID %>', name: 'First Name' },
                                { id: '<%= txtModalLastName.ClientID %>', name: 'Last Name' },
                                { id: '<%= txtOfficialNumber.ClientID %>', name: 'Official Number' },
                                { id: '<%= txtPersonalNumber.ClientID %>', name: 'Personal Number' },
                                { id: '<%= txtPersonalGmail.ClientID %>', name: 'Personal Email' },
                                { id: '<%= ddlGender.ClientID %>', name: 'Gender' },
                                { id: '<%= txtModalDoj.ClientID %>', name: 'Date of Joining' },
                                { id: '<%= ddlMaritalStatus.ClientID %>', name: 'Marital Status' },
                                { id: '<%= txtDateOfBirth.ClientID %>', name: 'Date of Birth' },
                                { id: '<%= txtModalTemporaryAddress.ClientID %>', name: 'Temporary Address' },
                                { id: '<%= txtModalPermanentAddress.ClientID %>', name: 'Permanent Address' },
                                { id: '<%= txtSecondaryEmergencyName.ClientID %>', name: 'Primary Emergency Contact Name' },
                                { id: '<%= txtSecondaryEmergencyPhone.ClientID %>', name: 'Primary Emergency Contact Phone' },
                                { id: '<%= ddlSecondaryRelationship.ClientID %>', name: 'Relationship' }
                            ];

                            for (let i = 0; i < fields.length; i++) {
                                const el = document.getElementById(fields[i].id);
                                if (el) {
                                    let val = el.value.trim();
                                    if (val === "" || val === null) {
                                        alert('Please fill the ' + fields[i].name);
                                        el.focus();
                                        return false;
                                    }
                                }
                            }
                            return true;
                        }

                        // Attach Navigation Listeners
                        window.handleRegistrationStep = function () {
                            if (currentStep === 1) {
                                if (!validateStep1()) return false;
                            }

                            if (currentStep < totalSteps) {
                                currentStep++;
                                updateStepUI();
                                return false; // Prevent PostBack
                            }
                            return false;
                        };

                        // Initialize UI
                        updateStepUI();


                        if (btnPrev) {
                            btnPrev.onclick = function (e) {
                                e.preventDefault();
                                if (currentStep > 1) {
                                    currentStep--;
                                    updateStepUI();
                                }
                                return false;
                            };
                        }

                        // Photo Upload Logic
                        const fuPhoto = document.getElementById('<%= fuStaffProfilePhoto.ClientID %>');
                        const photoArea = document.getElementById('modal_photo_area');

                        // File upload click removed per request to use Live Photo only

                        window.previewEmployeePhoto = async function (input) {
                            if (input.files && input.files[0]) {
                                const reader = new FileReader();
                                reader.onload = async function (e) {
                                    const preview = document.getElementById('imgModalPhotoPreview');
                                    const placeholder = document.getElementById('photo_placeholder');
                                    const dragLbl = document.getElementById('lblDragPhoto');
                                    const subLbl = document.getElementById('lblPhotoSub');
                                    const hfFace = document.getElementById('hfFaceDescriptor');

                                    if (preview) { preview.src = e.target.result; preview.classList.remove('hidden'); }
                                    if (placeholder) placeholder.classList.add('hidden');
                                    if (dragLbl) dragLbl.classList.add('hidden');
                                    if (subLbl) subLbl.classList.add('hidden');

                                    // Auto-detect face from uploaded image
                                    if (window.modelsLoaded) {
                                        try {
                                            const img = new Image();
                                            img.src = e.target.result;
                                            img.onload = async () => {
                                                const detection = await faceapi.detectSingleFace(img).withFaceLandmarks().withFaceDescriptor();
                                                if (detection && hfFace) {
                                                    hfFace.value = JSON.stringify(Array.from(detection.descriptor));
                                                    console.log("Face descriptor captured from manual upload");
                                                    updateFaceStatus(true);
                                                } else {
                                                    console.warn("No face detected in uploaded image");
                                                    updateFaceStatus(false);
                                                }
                                            };
                                        } catch (err) {
                                            console.error("Manual face detection error:", err);
                                        }
                                    }
                                };
                                reader.readAsDataURL(input.files[0]);
                            }
                        };

                        // Exit Modal Logic
                        const exitModal = document.getElementById('<%= exitModal.ClientID %>');
                        const btnExitContinue = document.getElementById('<%= btnExitContinue.ClientID %>');
                        const btnExitPrev = document.getElementById('<%= btnExitPrev.ClientID %>');
                        let currentExitStep = 1;

                        if (btnExitContinue) {
                            btnExitContinue.onclick = function (e) {
                                e.preventDefault();
                                if (currentExitStep < 4) {
                                    currentExitStep++;
                                    updateExitUI();
                                } else {
                                    exitModal.classList.add('hidden');
                                }
                                return false;
                            };
                        }
                        if (btnExitPrev) {
                            btnExitPrev.onclick = function (e) {
                                e.preventDefault();
                                if (currentExitStep > 1) { currentExitStep--; updateExitUI(); }
                                return false;
                            };
                        }

                        function updateExitUI() {
                            document.querySelectorAll('.exit-step-content').forEach((el, idx) => {
                                el.classList.toggle('hidden', (idx + 1) !== currentExitStep);
                            });
                            document.querySelectorAll('.exit-step').forEach((item, i) => {
                                item.classList.remove('active', 'completed');
                                const num = item.querySelector('.step-number');
                                if (i + 1 === currentExitStep) { item.classList.add('active'); if (num) num.textContent = i + 1; }
                                else if (i + 1 < currentExitStep) { item.classList.add('completed'); if (num) num.innerHTML = '<i class="fas fa-check"></i>'; }
                                else { if (num) num.textContent = i + 1; }
                            });
                            if (btnExitPrev) btnExitPrev.classList.toggle('hidden', currentExitStep === 1);
                            if (btnExitContinue) btnExitContinue.textContent = currentExitStep === 4 ? 'Complete' : 'Continue';
                        }

                        // Close Modal Handlers
                        const btnCancelModal = document.getElementById('<%= btnCancelModal.ClientID %>');
                        const btnCloseAddStaffModal = document.getElementById('<%= btnCloseAddStaffModal.ClientID %>');
                        [btnCancelModal, btnCloseAddStaffModal].forEach(btn => {
                            if (btn) btn.onclick = function (e) {
                                e.preventDefault();
                                if (hfIsModalOpen) hfIsModalOpen.value = "0";
                                modal.classList.add('hidden');
                                return false;
                            };
                        });

                        const btnExitCancel = document.getElementById('<%= btnExitCancel.ClientID %>');
                        const btnCloseExitModal = document.getElementById('<%= btnCloseExitModal.ClientID %>');
                        [btnExitCancel, btnCloseExitModal].forEach(btn => {
                            if (btn) btn.onclick = function (e) { e.preventDefault(); exitModal.classList.add('hidden'); return false; };
                        });

                        // Initial UI Sync
                        updateStepUI();

                        // Auto-detect face from existing photo if descriptor is missing
                        setTimeout(async () => {
                            const hfFace = document.getElementById('hfFaceDescriptor');
                            const previewImg = document.getElementById('imgModalPhotoPreview');

                            // Check existing descriptor
                            if (hfFace && hfFace.value && hfFace.value.length > 20) {
                                updateFaceStatus(true);
                            } else {
                                updateFaceStatus(false);
                                if (previewImg && previewImg.src && !previewImg.classList.contains('hidden')) {
                                    const btnScan = document.getElementById('btnScanFace');
                                    if (btnScan) btnScan.classList.remove('hidden');
                                }
                            }

                            if (window.modelsLoaded && hfFace && (!hfFace.value || hfFace.value.length < 20) && previewImg && previewImg.src && !previewImg.classList.contains('hidden')) {
                                try {
                                    // Wait for image to be fully loaded
                                    if (!previewImg.complete) {
                                        await new Promise(resolve => { previewImg.onload = resolve; previewImg.onerror = resolve; });
                                    }
                                    if (previewImg.naturalWidth > 0) {
                                        const detection = await faceapi.detectSingleFace(previewImg).withFaceLandmarks().withFaceDescriptor();
                                        if (detection) {
                                            hfFace.value = JSON.stringify(Array.from(detection.descriptor));
                                            console.log("Face descriptor auto-generated from existing photo");
                                            updateFaceStatus(true);
                                            const btnScan = document.getElementById('btnScanFace');
                                            if (btnScan) btnScan.classList.add('hidden');
                                        }
                                    }
                                } catch (e) {
                                    console.warn("Auto-detection failed:", e);
                                }
                            }
                        }, 1000);
                    }

                    // Global Utility Functions
                    window.validatePhone = function (input, counterId) {
                        const counter = document.getElementById(counterId);
                        const val = input.value.replace(/\D/g, ''); // Keep only digits
                        input.value = val;

                        const len = val.length;
                        if (counter) {
                            counter.textContent = len + '/10';
                            if (len === 10) {
                                counter.className = 'char-counter valid-counter';
                                input.classList.remove('invalid-phone');
                            } else {
                                counter.className = 'char-counter invalid-counter';
                                input.classList.add('invalid-phone');
                            }
                        }
                    };

                    window.previewDocument = function (input) {
                        const parent = input.parentElement;
                        const link = parent.querySelector('.btn-view-doc');
                        if (input.files && input.files[0]) {
                            const file = input.files[0];
                            const url = URL.createObjectURL(file);
                            if (link) {
                                link.href = url;
                                link.style.display = 'inline-block';
                            }
                        }
                    };

                    let cameraStream = null;

                    window.startCamera = function () {
                        const video = document.getElementById('camera_video');
                        const container = document.getElementById('camera_preview_container');
                        const btnCapture = document.getElementById('btnCapture');
                        const btnStart = document.getElementById('<%= btnStartCamera.ClientID %>');
                        const btnCancel = document.getElementById('btnCancelPhoto');

                        if (navigator.mediaDevices && navigator.mediaDevices.getUserMedia) {
                            navigator.mediaDevices.getUserMedia({ video: true }).then(function (stream) {
                                cameraStream = stream;
                                video.srcObject = stream;
                                video.play();
                                if (container) container.classList.remove('hidden');
                                if (btnCapture) btnCapture.classList.remove('hidden');
                                if (btnCancel) btnCancel.classList.remove('hidden');
                                if (btnStart) btnStart.classList.add('hidden');
                            }).catch(function (err) {
                                alert("Could not access camera: " + err);
                            });
                        } else {
                            alert("Camera not supported on this browser.");
                        }
                        return false;
                    };

                    window.capturePhoto = async function () {
                        const video = document.getElementById('camera_video');
                        const canvas = document.getElementById('camera_canvas');
                        const hfPhoto = document.getElementById('hfCapturedPhoto');
                        const preview = document.getElementById('imgModalPhotoPreview');
                        const container = document.getElementById('camera_preview_container');
                        const placeholder = document.getElementById('photo_placeholder');
                        const btnCapture = document.getElementById('btnCapture');
                        const btnStart = document.getElementById('<%= btnStartCamera.ClientID %>');
                        const btnCancel = document.getElementById('btnCancelPhoto');
                        const dragLbl = document.getElementById('lblDragPhoto');
                        const subLbl = document.getElementById('lblPhotoSub');
                        const hfFace = document.getElementById('hfFaceDescriptor');

                        if (video && canvas) {
                            // Capture face descriptor if possible
                            if (window.modelsLoaded) {
                                try {
                                    const detection = await faceapi.detectSingleFace(video).withFaceLandmarks().withFaceDescriptor();
                                    if (detection && hfFace) {
                                        hfFace.value = JSON.stringify(Array.from(detection.descriptor));
                                        console.log("Face descriptor captured successfully");
                                        updateFaceStatus(true);
                                    } else {
                                        console.warn("No face detected for descriptor capture");
                                        updateFaceStatus(false);
                                    }
                                } catch (e) {
                                    console.error("Face capture error:", e);
                                }
                            }

                            canvas.width = video.videoWidth;
                            canvas.height = video.videoHeight;
                            const context = canvas.getContext('2d');
                            context.drawImage(video, 0, 0, canvas.width, canvas.height);

                            const dataUrl = canvas.toDataURL('image/jpeg', 0.6);
                            if (hfPhoto) hfPhoto.value = dataUrl;
                            if (preview) {
                                preview.src = dataUrl;
                                preview.classList.remove('hidden');
                            }
                            if (placeholder) placeholder.classList.add('hidden');
                            if (dragLbl) dragLbl.classList.add('hidden');
                            if (subLbl) subLbl.classList.add('hidden');

                            // Stop camera stream
                            if (cameraStream) {
                                cameraStream.getTracks().forEach(track => track.stop());
                                cameraStream = null;
                            }
                            if (container) container.classList.add('hidden');
                            if (btnCapture) btnCapture.classList.add('hidden');
                            // Keep Cancel visible so user can retake
                            if (btnCancel) btnCancel.classList.remove('hidden');
                            if (btnStart) btnStart.classList.add('hidden');
                        }
                    };

                    window.cancelPhoto = function () {
                        // Stop camera if still running
                        if (cameraStream) {
                            cameraStream.getTracks().forEach(track => track.stop());
                            cameraStream = null;
                        }
                        // Hide camera container and preview
                        const container = document.getElementById('camera_preview_container');
                        if (container) container.classList.add('hidden');
                        const preview = document.getElementById('imgModalPhotoPreview');
                        if (preview) { preview.src = ''; preview.classList.add('hidden'); }
                        // Clear captured photo
                        const hfPhoto = document.getElementById('hfCapturedPhoto');
                        if (hfPhoto) hfPhoto.value = '';
                        // Restore placeholder
                        ['photo_placeholder', 'lblDragPhoto', 'lblPhotoSub'].forEach(function (id) {
                            const el = document.getElementById(id);
                            if (el) el.classList.remove('hidden');
                        });
                        // Show Start Camera, hide Capture and Cancel
                        const btnStart = document.getElementById('<%= btnStartCamera.ClientID %>');
                        if (btnStart) btnStart.classList.remove('hidden');
                        const btnCapture = document.getElementById('btnCapture');
                        if (btnCapture) btnCapture.classList.add('hidden');
                        const btnCancel = document.getElementById('btnCancelPhoto');
                        if (btnCancel) btnCancel.classList.add('hidden');
                        updateFaceStatus(false);
                    };

                    window.updateFaceStatus = function (hasData) {
                        const el = document.getElementById('faceStatus');
                        if (!el) return;
                        el.style.display = 'flex';
                        if (hasData) {
                            el.style.color = '#16a34a';
                            el.innerHTML = '<i class="fas fa-check-circle"></i> Face Data OK';
                        } else {
                            el.style.color = '#dc2626';
                            el.innerHTML = '<i class="fas fa-times-circle"></i> No Face Data';
                        }
                    };

                    window.manualScanFace = async function () {
                        if (!window.modelsLoaded) { alert("Models not loaded yet. Please wait."); return; }
                        const previewImg = document.getElementById('imgModalPhotoPreview');
                        const hfFace = document.getElementById('hfFaceDescriptor');
                        if (!previewImg || previewImg.classList.contains('hidden')) { alert("Please upload or capture a photo first."); return; }

                        try {
                            const detection = await faceapi.detectSingleFace(previewImg).withFaceLandmarks().withFaceDescriptor();
                            if (detection && hfFace) {
                                hfFace.value = JSON.stringify(Array.from(detection.descriptor));
                                updateFaceStatus(true);
                                document.getElementById('btnScanFace').classList.add('hidden');
                                alert("Face data generated successfully!");
                            } else {
                                alert("Could not detect a face in this photo. Please try a different photo or use the camera.");
                                updateFaceStatus(false);
                            }
                        } catch (e) {
                            console.error(e);
                            alert("Scan failed: " + e.message);
                        }
                    };

                    window.calcSalaryBreakdown = function (val) {
                        const monthly = parseFloat(val) || 0;
                        const pd = document.getElementById('<%= txtPerDay.ClientID %>');
                        const ph = document.getElementById('<%= txtPerHour.ClientID %>');
                        if (pd) pd.value = (monthly / 26).toFixed(2);
                        if (ph) ph.value = (monthly / 26 / 8).toFixed(2);
                    };

                    window.handleFetchFromEmpID = function (chk) {
                        const createIdTxt = document.getElementById('<%= txtCreateID.ClientID %>');
                        const empIdTxt = document.getElementById('<%= txtEmploymentID.ClientID %>');
                        if (chk.checked && createIdTxt && empIdTxt) createIdTxt.value = empIdTxt.value;
                    };

                    window.resetStaffForm = function () {
                        const modal = document.getElementById('addStaffModal');
                        if (!modal) return;

                        // Clear inputs EXCEPT read-only ones (Serial No, Created Date)
                        modal.querySelectorAll('input[type="text"], input[type="email"], textarea, input[type="tel"], input[type="phone"]').forEach(el => {
                            if (!el.readOnly) {
                                el.value = '';
                                el.classList.remove('invalid-phone');
                            }
                        });

                        // Reset counters
                        modal.querySelectorAll('.char-counter').forEach(el => {
                            el.textContent = '0/10';
                            el.className = 'char-counter';
                        });

                        modal.querySelectorAll('select').forEach(el => el.selectedIndex = 0);

                        const hfId = document.getElementById('<%= hfSelectedEmployeeId.ClientID %>');
                        if (hfId) hfId.value = '';
                        const hfCaptured = document.getElementById('hfCapturedPhoto');
                        if (hfCaptured) hfCaptured.value = '';

                        const hfStep = document.getElementById('<%= hfCurrentStep.ClientID %>');
                        if (hfStep) hfStep.value = "1";
                        const hfOpen = document.getElementById('hfIsModalOpen');
                        if (hfOpen) hfOpen.value = "1";

                        // Reset Photo Preview
                        const preview = document.getElementById('imgModalPhotoPreview');
                        if (preview) { preview.src = ''; preview.classList.add('hidden'); }
                        const relievedGroup = document.getElementById('relievedDateGroup');
                        if (relievedGroup) relievedGroup.style.display = 'none';

                        ['photo_placeholder', 'lblDragPhoto', 'lblPhotoSub'].forEach(id => {
                            const el = document.getElementById(id);
                            if (el) el.classList.remove('hidden');
                        });

                        // Close camera preview if open
                        const container = document.getElementById('camera_preview_container');
                        if (container) container.classList.add('hidden');
                        const btnCapture = document.getElementById('btnCapture');
                        if (btnCapture) btnCapture.classList.add('hidden');
                        const btnStart = document.getElementById('<%= btnStartCamera.ClientID %>');
                        if (btnStart) btnStart.classList.remove('hidden');

                        if (cameraStream) {
                            cameraStream.getTracks().forEach(track => track.stop());
                            cameraStream = null;
                        }

                        // Re-initialize logic
                        initStaffModalLogic();
                    };

                    window.toggleActiveStatus = function (chk) {
                        const dot = document.querySelector('.status-dot');
                        const text = document.querySelector('.status-text');
                        const relievedGroup = document.getElementById('relievedDateGroup');
                        const relDateTxt = document.getElementById('<%= txtRelievedDate.ClientID %>');

                        if (dot && text) {
                            dot.style.color = chk.checked ? '#22c55e' : '#ef4444';
                            text.innerText = chk.checked ? 'Active' : 'Inactive';
                            text.style.color = chk.checked ? '' : '#ef4444';
                        }
                        if (relievedGroup) {
                            relievedGroup.style.display = chk.checked ? 'none' : 'block';
                            if (!chk.checked && relDateTxt && !relDateTxt.value) {
                                const now = new Date();
                                const day = ("0" + now.getDate()).slice(-2);
                                const month = ("0" + (now.getMonth() + 1)).slice(-2);
                                const today = now.getFullYear() + "-" + (month) + "-" + (day);
                                relDateTxt.value = today;
                            }
                        }
                    };

                    // Handle AJAX errors and log to console as requested
                    // Global error handler for catching unhandled exceptions in the console as requested
                    window.onerror = function (msg, url, line, col, error) {
                        console.group("Global Client Error");
                        console.error("Message:", msg);
                        console.error("Source:", url + ":" + line + ":" + col);
                        if (error) console.error("Stack:", error.stack);
                        console.groupEnd();
                    };

                    // Log form submission attempts
                    const mainForm = document.getElementById('form1');
                    if (mainForm) {
                        const originalSubmit = mainForm.onsubmit;
                        mainForm.onsubmit = function (e) {
                            console.log("Form submission triggered at " + new Date().toLocaleTimeString());
                            if (originalSubmit) return originalSubmit.apply(this, arguments);
                            return true;
                        };
                    }





                </script>
                <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
                <script>
                    document.addEventListener('DOMContentLoaded', function () {
                        initFilterDatePickers();
                    });

                    function initFilterDatePickers() {
                        const dojEl = document.getElementById("<%= txtFilterDoj.ClientID %>");
                        if (dojEl) {
                            flatpickr(dojEl, {
                                mode: "range",
                                dateFormat: "Y-m-d",
                                allowInput: true,
                                onReady: function (selectedDates, dateStr, instance) {
                                    const container = instance.calendarContainer;
                                    const btnContainer = document.createElement("div");
                                    btnContainer.style.display = "flex";
                                    btnContainer.style.justifyContent = "space-between";
                                    btnContainer.style.padding = "8px 12px";
                                    btnContainer.style.borderTop = "1px solid #e2e8f0";
                                    btnContainer.style.background = "#f8fafc";

                                    const clearBtn = document.createElement("button");
                                    clearBtn.type = "button";
                                    clearBtn.textContent = "Clear";
                                    clearBtn.style.padding = "4px 10px";
                                    clearBtn.style.border = "1px solid #cbd5e1";
                                    clearBtn.style.borderRadius = "6px";
                                    clearBtn.style.background = "white";
                                    clearBtn.style.fontSize = "0.75rem";
                                    clearBtn.style.fontWeight = "600";
                                    clearBtn.style.color = "#64748b";
                                    clearBtn.style.cursor = "pointer";
                                    clearBtn.onclick = function () {
                                        instance.clear();
                                        instance.close();
                                        setTimeout(function () { __doPostBack('<%= txtFilterDoj.UniqueID %>', ''); }, 10);
                                    };

                                    const todayBtn = document.createElement("button");
                                    todayBtn.type = "button";
                                    todayBtn.textContent = "Today";
                                    todayBtn.style.padding = "4px 10px";
                                    todayBtn.style.border = "none";
                                    todayBtn.style.borderRadius = "6px";
                                    todayBtn.style.background = "#d97706";
                                    todayBtn.style.fontSize = "0.75rem";
                                    todayBtn.style.fontWeight = "600";
                                    todayBtn.style.color = "white";
                                    todayBtn.style.cursor = "pointer";
                                    todayBtn.onclick = function () {
                                        const today = new Date();
                                        instance.setDate([today, today], true);
                                        instance.close();
                                    };

                                    btnContainer.appendChild(clearBtn);
                                    btnContainer.appendChild(todayBtn);
                                    container.appendChild(btnContainer);
                                },
                                onChange: function (selectedDates, dateStr, instance) {
                                    if (selectedDates.length === 2) {
                                        setTimeout(function () { __doPostBack('<%= txtFilterDoj.UniqueID %>', ''); }, 10);
                                    }
                                }
                            });
                        }

                        const dobEl = document.getElementById("<%= txtFilterDob.ClientID %>");
                        if (dobEl) {
                            flatpickr(dobEl, {
                                mode: "range",
                                dateFormat: "Y-m-d",
                                allowInput: true,
                                onReady: function (selectedDates, dateStr, instance) {
                                    const container = instance.calendarContainer;
                                    const btnContainer = document.createElement("div");
                                    btnContainer.style.display = "flex";
                                    btnContainer.style.justifyContent = "space-between";
                                    btnContainer.style.padding = "8px 12px";
                                    btnContainer.style.borderTop = "1px solid #e2e8f0";
                                    btnContainer.style.background = "#f8fafc";

                                    const clearBtn = document.createElement("button");
                                    clearBtn.type = "button";
                                    clearBtn.textContent = "Clear";
                                    clearBtn.style.padding = "4px 10px";
                                    clearBtn.style.border = "1px solid #cbd5e1";
                                    clearBtn.style.borderRadius = "6px";
                                    clearBtn.style.background = "white";
                                    clearBtn.style.fontSize = "0.75rem";
                                    clearBtn.style.fontWeight = "600";
                                    clearBtn.style.color = "#64748b";
                                    clearBtn.style.cursor = "pointer";
                                    clearBtn.onclick = function () {
                                        instance.clear();
                                        instance.close();
                                        setTimeout(function () { __doPostBack('<%= txtFilterDob.UniqueID %>', ''); }, 10);
                                    };

                                    const todayBtn = document.createElement("button");
                                    todayBtn.type = "button";
                                    todayBtn.textContent = "Today";
                                    todayBtn.style.padding = "4px 10px";
                                    todayBtn.style.border = "none";
                                    todayBtn.style.borderRadius = "6px";
                                    todayBtn.style.background = "#d97706";
                                    todayBtn.style.fontSize = "0.75rem";
                                    todayBtn.style.fontWeight = "600";
                                    todayBtn.style.color = "white";
                                    todayBtn.style.cursor = "pointer";
                                    todayBtn.onclick = function () {
                                        const today = new Date();
                                        instance.setDate([today, today], true);
                                        instance.close();
                                    };

                                    btnContainer.appendChild(clearBtn);
                                    btnContainer.appendChild(todayBtn);
                                    container.appendChild(btnContainer);
                                },
                                onChange: function (selectedDates, dateStr, instance) {
                                    if (selectedDates.length === 2) {
                                        setTimeout(function () { __doPostBack('<%= txtFilterDob.UniqueID %>', ''); }, 10);
                                    }
                                }
                            });
                        }
                    }

                    if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                        var prm = Sys.WebForms.PageRequestManager.getInstance();
                        prm.add_endRequest(function () {
                            initFilterDatePickers();
                            applySavedVisibility();
                        });
                    }
                </script>
    </asp:Content>
