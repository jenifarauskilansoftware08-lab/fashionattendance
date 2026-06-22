<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empProfileSetting.aspx.vb" Inherits="AttendanceHRSoftware.empProfileSetting" MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        .profile-container {
            font-family: 'Outfit', sans-serif;
            padding: 2.5rem 0;
            animation: slideInUp 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        }

        @keyframes slideInUp {
            from { opacity: 0; transform: translateY(30px); }
            to { opacity: 1; transform: translateY(0); }
        }

        /* --- High Performance Glass Card --- */
        .glass-card {
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            border: 1px solid rgba(255, 255, 255, 0.5);
            border-radius: 2rem;
            box-shadow: 0 20px 50px rgba(0, 0, 0, 0.05);
            overflow: hidden;
            transition: all 0.4s ease;
        }

        /* --- Profile Hero Sidebar --- */
        .profile-sidebar {
            background: linear-gradient(180deg, #6366f1 0%, #4f46e5 100%);
            padding: 4rem 2rem;
            color: white;
            text-align: center;
            height: 100%;
            display: flex;
            flex-direction: column;
            align-items: center;
        }

        .avatar-outer {
            width: 140px;
            height: 140px;
            border-radius: 50%;
            border: 5px solid rgba(255, 255, 255, 0.2);
            padding: 5px;
            margin-bottom: 2rem;
            position: relative;
        }

        .avatar-inner {
            width: 100%;
            height: 100%;
            border-radius: 50%;
            object-fit: cover;
            border: 4px solid #fff;
            box-shadow: 0 10px 20px rgba(0, 0, 0, 0.2);
        }

        .user-main-title {
            font-size: 1.75rem;
            font-weight: 800;
            margin-bottom: 0.5rem;
            letter-spacing: -0.02em;
        }

        .user-subtitle {
            font-size: 0.95rem;
            opacity: 0.9;
            font-weight: 500;
            margin-bottom: 2rem;
        }

        .id-badge {
            background: rgba(255, 255, 255, 0.15);
            padding: 0.5rem 1rem;
            border-radius: 2rem;
            font-size: 0.85rem;
            font-weight: 700;
            letter-spacing: 0.05em;
            margin-bottom: 2.5rem;
            display: inline-block;
        }

        .btn-edit-trigger {
            background: #fff;
            color: #4f46e5;
            padding: 0.85rem 1.75rem;
            border-radius: 1.25rem;
            font-weight: 700;
            font-size: 0.9rem;
            border: none;
            transition: 0.3s;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.75rem;
            cursor: pointer;
        }

        .btn-edit-trigger:hover {
            transform: scale(1.05);
            box-shadow: 0 8px 15px rgba(0, 0, 0, 0.15);
            color: #6366f1;
        }

        /* --- Main Content Area --- */
        .profile-content {
            padding: 4rem 3rem;
        }

        .content-header {
            margin-bottom: 3rem;
        }

        .content-header h3 {
            font-size: 1.5rem;
            font-weight: 800;
            color: #1e293b;
            margin-bottom: 0.5rem;
        }

        .content-header .divider {
            width: 60px;
            height: 4px;
            background: #6366f1;
            border-radius: 2px;
        }

        /* --- Info Grid --- */
        .info-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 2.5rem;
        }

        .info-item {
            display: flex;
            align-items: flex-start;
            gap: 1.5rem;
        }

        /* --- Camera Styles --- */
        .btn-camera-start {
            background: linear-gradient(135deg, #059669, #10b981);
            color: #fff;
            border: none;
            padding: 0.6rem 1.25rem;
            border-radius: 12px;
            font-size: 0.9rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s ease;
            box-shadow: 0 4px 12px rgba(16, 185, 129, 0.3);
            margin-top: 1rem;
        }

        .btn-camera-start:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 15px rgba(16, 185, 129, 0.4);
        }

        .btn-camera-capture {
            background: linear-gradient(135deg, #2563eb, #3b82f6);
            color: #fff;
            border: none;
            padding: 0.6rem 1.25rem;
            border-radius: 12px;
            font-size: 0.9rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s ease;
            box-shadow: 0 4px 12px rgba(59, 130, 246, 0.3);
        }

        .btn-camera-cancel {
            background: linear-gradient(135deg, #dc2626, #ef4444);
            color: #fff;
            border: none;
            padding: 0.6rem 1.25rem;
            border-radius: 12px;
            font-size: 0.9rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s ease;
            box-shadow: 0 4px 12px rgba(239, 68, 68, 0.3);
        }

        .btn-remove-photo {
            background: rgba(255, 255, 255, 0.1);
            color: #fff;
            border: 1px solid rgba(255, 255, 255, 0.3);
            padding: 0.6rem 1.25rem;
            border-radius: 12px;
            font-size: 0.85rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;
            margin-top: 1rem;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            text-decoration: none;
        }

        .btn-remove-photo:hover {
            background: rgba(239, 68, 68, 0.9);
            border-color: transparent;
            transform: scale(1.02);
            color: #fff;
        }

        .camera-container {
            width: 200px;
            height: 200px;
            border-radius: 1.5rem;
            overflow: hidden;
            background: #000;
            position: relative;
            margin-bottom: 1rem;
            border: 4px solid rgba(255, 255, 255, 0.2);
            display: none;
        }

        #camera_video {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transform: scaleX(-1);
            -webkit-transform: scaleX(-1);
        }

        .hidden {
            display: none !important;
        }

        .btn-save-photo {
            background: #fff;
            color: #1e293b;
            padding: 0.75rem 1.5rem;
            border-radius: 12px;
            font-weight: 800;
            border: none;
            margin-top: 1rem;
            cursor: pointer;
            transition: 0.3s;
        }

        .btn-save-photo:hover {
            background: #f1f5f9;
            transform: scale(1.05);
        }

        .info-icon {
            width: 48px;
            height: 48px;
            background: #f1f5f9;
            border-radius: 1rem;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #6366f1;
            font-size: 1.25rem;
            transition: 0.3s;
        }

        .info-item:hover .info-icon {
            background: #6366f1;
            color: #fff;
            transform: translateY(-3px);
        }

        .info-label {
            font-size: 0.8rem;
            text-transform: uppercase;
            letter-spacing: 0.1em;
            font-weight: 700;
            color: #94a3b8;
            margin-bottom: 0.4rem;
        }

        .info-value {
            font-size: 1.1rem;
            font-weight: 700;
            color: #334155;
            line-height: 1.3;
        }

        /* --- Modern Form --- */
        .modern-form-overlay {
            padding: 2rem;
            animation: fadeIn 0.4s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        .form-group-custom {
            margin-bottom: 2rem;
        }

        .form-label-custom {
            display: block;
            font-weight: 700;
            font-size: 0.95rem;
            color: #1e293b;
            margin-bottom: 0.75rem;
        }

        .form-input-custom {
            width: 100%;
            background: #f8fafc;
            border: 2px solid #e2e8f0;
            padding: 1rem 1.25rem;
            border-radius: 1.25rem;
            font-size: 1rem;
            font-weight: 600;
            transition: all 0.2s;
        }

        .form-input-custom:focus {
            outline: none;
            border-color: #6366f1;
            background: #fff;
            box-shadow: 0 0 0 5px rgba(99, 102, 241, 0.1);
        }

        .form-actions {
            display: flex;
            justify-content: flex-end;
            gap: 1.5rem;
            margin-top: 1rem;
        }

        .btn-action {
            padding: 1rem 2.5rem;
            border-radius: 1.25rem;
            font-weight: 800;
            font-size: 0.95rem;
            border: none;
            cursor: pointer;
            transition: 0.3s;
        }

        .btn-cancel {
            background: #f1f5f9;
            color: #64748b;
        }

        .btn-save {
            background: #1e293b;
            color: #fff;
            box-shadow: 0 10px 20px rgba(0, 0, 0, 0.1);
        }

        .btn-save:hover {
            transform: translateY(-2px);
            box-shadow: 0 15px 25px rgba(0, 0, 0, 0.2);
            background: #000;
        }

        @media (max-width: 991px) {
            .info-grid { grid-template-columns: 1fr; }
            .profile-sidebar { padding: 3rem 1.5rem; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="profile-container container">
        <asp:UpdatePanel ID="upProfile" runat="server">
            <ContentTemplate>
                
                <div class="glass-card row g-0">
                    <!-- Column Left: Hero Sidebar -->
                    <div class="col-lg-4">
                        <div class="profile-sidebar">
                            <div class="avatar-outer">
                                <asp:Image ID="imgAvatar" runat="server" CssClass="avatar-inner" ImageUrl="https://ui-avatars.com/api/?name=User&background=6366f1&color=fff&size=300" />
                            </div>
                            <h2 class="user-main-title">
                                <asp:Label ID="lblUserName" runat="server" Text="Employee Name"></asp:Label>
                            </h2>
                            <p class="user-subtitle">
                                <asp:Label ID="lblDesignationShort" runat="server" Text="Role Description"></asp:Label>
                            </p>
                            <div class="id-badge">
                                <asp:Label ID="lblEmploymentID" runat="server" Text="ID: #-----"></asp:Label>
                            </div>

                            <asp:LinkButton ID="btnRemoveCurrentPhoto" runat="server" CssClass="btn-remove-photo" 
                                OnClick="btnRemoveCurrentPhoto_Click" OnClientClick="return confirm('Are you sure you want to remove your profile photo?');">
                                <i class="fas fa-trash-alt"></i> Remove Photo
                            </asp:LinkButton>

                            <asp:HiddenField ID="hfCapturedPhoto" runat="server" ClientIDMode="Static" />
                            
                            <!-- Camera Section -->
                            <div id="camera_section" runat="server" clientidmode="Static" style="margin-top: 1rem; display: flex; flex-direction: column; align-items: center;">
                                <div id="camera_preview_container" class="camera-container">
                                    <video id="camera_video" autoplay playsinline></video>
                                    <canvas id="camera_canvas" style="display: none;"></canvas>
                                </div>
                                
                                <p style="font-size: 0.9rem; opacity: 0.8; margin-bottom: 1rem;">Update your professional photo</p>
                                
                                <div style="display: flex; flex-direction: column; gap: 1rem; align-items: center;">
                                    
                                    <button type="button" class="btn-edit-trigger" id="btnStartCamera" onclick="startCamera()">
                                        <i class="fas fa-camera"></i> Take a Photo
                                    </button>
                                </div>

                                <div class="camera-actions" style="display: flex; gap: 0.75rem; flex-wrap: wrap; justify-content: center;">
                                    <button type="button" id="btnCapture" class="btn-camera-capture hidden" onclick="capturePhoto();">
                                        <i class="fa-solid fa-circle-dot"></i> Capture
                                    </button>
                                    <button type="button" id="btnCancelPhoto" class="btn-camera-cancel hidden" onclick="cancelPhoto();">
                                        <i class="fa-solid fa-xmark"></i> Cancel
                                    </button>
                                </div>

                                <asp:Button ID="btnSaveCapturedPhoto" runat="server" Text="Save Photo" CssClass="btn-save-photo hidden" 
                                    OnClick="btnSaveCapturedPhoto_Click" ClientIDMode="Static" />
                            </div>

                        </div>
                    </div>

                    <!-- Column Right: Details or Edit Form -->
                    <div class="col-lg-8">
                        <asp:Panel ID="pnlViewMode" runat="server">
                            <div class="profile-content">
                                <div class="content-header">
                                    <h3>Professional Identity</h3>
                                    <div class="divider"></div>
                                </div>

                                <div class="info-grid">
                                    <div class="info-item">
                                        <div class="info-icon"><i class="fa-solid fa-building-user"></i></div>
                                        <div>
                                            <div class="info-label">Current Branch</div>
                                            <div class="info-value"><asp:Label ID="lblBranch" runat="server" Text="----"></asp:Label></div>
                                        </div>
                                    </div>

                                    <div class="info-item">
                                        <div class="info-icon"><i class="fa-solid fa-sitemap"></i></div>
                                        <div>
                                            <div class="info-label">Department</div>
                                            <div class="info-value"><asp:Label ID="lblDepartment" runat="server" Text="----"></asp:Label></div>
                                        </div>
                                    </div>

                                    <div class="info-item">
                                        <div class="info-icon"><i class="fa-solid fa-briefcase"></i></div>
                                        <div>
                                            <div class="info-label">Designation</div>
                                            <div class="info-value"><asp:Label ID="lblDesignation" runat="server" Text="----"></asp:Label></div>
                                        </div>
                                    </div>

                                    <div class="info-item">
                                        <div class="info-icon"><i class="fa-solid fa-phone-volume"></i></div>
                                        <div>
                                            <div class="info-label">Official Primary No</div>
                                            <div class="info-value"><asp:Label ID="lblOfficialNo" runat="server" Text="----"></asp:Label></div>
                                        </div>
                                    </div>

                                    <div class="info-item">
                                        <div class="info-icon"><i class="fa-solid fa-calendar-check"></i></div>
                                        <div>
                                            <div class="info-label">Joining Date</div>
                                            <div class="info-value"><asp:Label ID="lblJoinedDate" runat="server" Text="----"></asp:Label></div>
                                        </div>
                                    </div>
                                    
                                    <div class="info-item">
                                        <div class="info-icon"><i class="fa-solid fa-signature"></i></div>
                                        <div>
                                            <div class="info-label">User ID (Login)</div>
                                            <div class="info-value"><asp:Label ID="lblLoginID" runat="server" Text="----"></asp:Label></div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </asp:Panel>


                    </div>
                </div>

            </ContentTemplate>
        </asp:UpdatePanel>
    </div>

    <script type="text/javascript">
        let cameraStream = null;

        function startCamera() {
            const video = document.getElementById('camera_video');
            const container = document.getElementById('camera_preview_container');
            const btnCapture = document.getElementById('btnCapture');
            const btnStart = document.getElementById('btnStartCamera');
            const btnCancel = document.getElementById('btnCancelPhoto');

            if (navigator.mediaDevices && navigator.mediaDevices.getUserMedia) {
                navigator.mediaDevices.getUserMedia({ video: true }).then(function (stream) {
                    cameraStream = stream;
                    video.srcObject = stream;
                    video.play();
                    container.style.display = 'block';
                    btnCapture.classList.remove('hidden');
                    btnCancel.classList.remove('hidden');
                    btnStart.classList.add('hidden');
                }).catch(function (err) {
                    alert("Could not access camera: " + err);
                });
            } else {
                alert("Camera not supported on this browser.");
            }
        }

        function capturePhoto() {
            const video = document.getElementById('camera_video');
            const canvas = document.getElementById('camera_canvas');
            const hfPhoto = document.getElementById('hfCapturedPhoto');
            const preview = document.querySelector('.avatar-inner');
            const container = document.getElementById('camera_preview_container');
            const btnCapture = document.getElementById('btnCapture');
            const btnSave = document.getElementById('btnSaveCapturedPhoto');
            const btnCancel = document.getElementById('btnCancelPhoto');

            if (video && canvas) {
                canvas.width = video.videoWidth;
                canvas.height = video.videoHeight;
                const context = canvas.getContext('2d');
                context.drawImage(video, 0, 0, canvas.width, canvas.height);

                const dataUrl = canvas.toDataURL('image/jpeg', 0.8);
                if (hfPhoto) hfPhoto.value = dataUrl;
                if (preview) preview.src = dataUrl;

                // Stop camera stream
                if (cameraStream) {
                    cameraStream.getTracks().forEach(track => track.stop());
                    cameraStream = null;
                }
                container.style.display = 'none';
                btnCapture.classList.add('hidden');
                btnSave.classList.remove('hidden');
                btnCancel.classList.remove('hidden');
            }
        }

        function cancelPhoto() {
            if (cameraStream) {
                cameraStream.getTracks().forEach(track => track.stop());
                cameraStream = null;
            }
            
            const container = document.getElementById('camera_preview_container');
            container.style.display = 'none';
            
            const btnCapture = document.getElementById('btnCapture');
            const btnStart = document.getElementById('btnStartCamera');
            const btnCancel = document.getElementById('btnCancelPhoto');
            const btnSave = document.getElementById('btnSaveCapturedPhoto');
            const hfPhoto = document.getElementById('hfCapturedPhoto');

            btnCapture.classList.add('hidden');
            btnCancel.classList.add('hidden');
            btnSave.classList.add('hidden');
            btnStart.classList.remove('hidden');
            
            // If user cancels, we might want to reload the original photo 
            // but for now just resetting the hidden field is enough.
            if (hfPhoto) hfPhoto.value = '';
        }

        // Re-init on partial postback
        function pageLoad() {
            // Any re-initialization logic if needed
        }
    </script>
</asp:Content>
