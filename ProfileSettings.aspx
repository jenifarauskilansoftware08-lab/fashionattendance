<%@ Page Language="vb" AutoEventWireup="false" MasterPageFile="~/Site.Master" CodeBehind="ProfileSettings.aspx.vb" Inherits="AttendanceHRSoftware.ProfileSettings" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        :root {
            --primary-teal: #00a67d;
            --primary-orange: #d97706;
            --primary-orange-light: #fff7ed;
            --bg-light: #f4f7fe;
            --text-dark: #1e293b;
            --text-muted: #64748b;
            --border-color: #e2e8f0;
            --card-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05);
            --font-family: 'Inter', sans-serif;
            --success-green: #0bb783;
            --danger-red: #d63d50;
        }

        .profile-wrapper {
            width: 100%;
            display: flex;
            flex-direction: column;
            gap: 24px;
            padding: 0 10px;
        }

        .card {
            background: white;
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);
            border: 1px solid var(--border-color);
            height: 100%;
        }

        .btn {
            border: none;
            border-radius: 10px;
            padding: 12px 24px;
            font-weight: 600;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            font-family: var(--font-family);
            text-decoration: none;
            white-space: nowrap;
        }

        .btn-primary { background-color: var(--primary-orange); color: white; }
        .btn-primary:hover { transform: translateY(-2px); box-shadow: 0 4px 12px rgba(217,119,6,0.2); }
        .btn-outline { background-color: transparent; border: 1px solid #e2e8f0; color: var(--text-muted); }
        .btn-outline:hover { background-color: #f8fafc; color: var(--primary-orange); border-color: var(--primary-orange); }

        .header-section { margin-bottom: 8px; }
        .header-title-group h1 { font-size: 28px; font-weight: 800; color: var(--text-dark); letter-spacing: -0.02em; }
        .header-title-group span { font-size: 15px; color: var(--text-muted); }

        .hero-card { 
            display: flex; 
            flex-direction: row; 
            justify-content: space-between; 
            align-items: center; 
            padding: 32px;
            background: white;
        }
        
        .user-info-side { display: flex; align-items: center; gap: 28px; }
        .avatar-circle {
            width: 100px; height: 100px; border-radius: 50%; background-color: #f0fdf4;
            display: flex; align-items: center; justify-content: center; font-size: 32px;
            font-weight: 700; color: var(--primary-teal); border: 2px solid #dcfce7;
            overflow: hidden;
        }
        .avatar-circle img { width: 100%; height: 100%; object-fit: cover; }
        
        .user-meta h2 { font-size: 24px; font-weight: 800; color: var(--text-dark); margin-bottom: 8px; }
        .meta-tags { display: flex; gap: 20px; font-size: 13px; color: var(--text-muted); font-weight: 500; }
        .meta-tag { display: flex; align-items: center; gap: 8px; }

        .grid-section { display: grid; grid-template-columns: repeat(3, 1fr); gap: 24px; }
        
        .card-header { display: flex; align-items: center; gap: 14px; margin-bottom: 24px; padding-bottom: 18px; border-bottom: 1px solid #f1f5f9; }
        .card-header i { color: var(--primary-teal); background-color: #f0fdf4; width: 36px; height: 36px; display: flex; align-items: center; justify-content: center; border-radius: 10px; font-size: 16px; }
        .card-header h3 { font-size: 17px; font-weight: 700; color: var(--text-dark); margin: 0; }

        .details-list { display: flex; flex-direction: column; gap: 18px; }
        .detail-item { display: flex; justify-content: space-between; align-items: center; font-size: 14px; }
        .detail-label { color: var(--text-muted); font-weight: 500; }
        .detail-value { font-weight: 600; color: var(--text-dark); text-align: right; }

        .permission-item { display: flex; justify-content: space-between; align-items: center; background: #f8fafc; padding: 14px 18px; border-radius: 12px; margin-bottom: 14px; border: 1px solid #f1f5f9; }
        .permission-label { font-size: 14px; font-weight: 600; color: var(--text-dark); }
        
        .switch { position: relative; display: inline-block; width: 44px; height: 24px; }
        .switch input { opacity: 0; width: 0; height: 0; }
        .slider { position: absolute; cursor: pointer; top: 0; left: 0; right: 0; bottom: 0; background-color: #e2e8f0; transition: .4s; border-radius: 34px; }
        .slider:before { position: absolute; content: ""; height: 18px; width: 18px; left: 3px; bottom: 3px; background-color: white; transition: .4s; border-radius: 50%; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        input:checked + .slider { background-color: var(--primary-teal); }
        input:checked + .slider:before { transform: translateX(20px); }

        .security-bar { 
            grid-column: span 3; 
            display: flex; 
            flex-direction: row;
            justify-content: space-between; 
            align-items: center; 
            padding: 24px 32px;
        }
        
        .security-items { display: flex; gap: 48px; flex: 1; }
        .security-item { display: flex; flex-direction: column; gap: 6px; }
        .sec-label { font-size: 11px; font-weight: 700; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.05em; }
        .sec-value { font-size: 15px; font-weight: 600; color: var(--text-dark); display: flex; align-items: center; gap: 8px; }
        
        .security-actions { display: flex; gap: 16px; align-items: center; }

        @media (max-width: 1200px) { .grid-section { grid-template-columns: repeat(2, 1fr); } .security-bar { grid-column: span 2; } }
        @media (max-width: 900px) { 
            .hero-card, .security-bar { flex-direction: column; align-items: flex-start; gap: 24px; }
            .grid-section { grid-template-columns: 1fr; } 
            .security-bar { grid-column: span 1; }
            .user-info-side { flex-direction: column; align-items: flex-start; gap: 16px; }
            .security-items { flex-direction: column; gap: 20px; }
        }

        .modal-overlay { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(15, 23, 42, 0.4); backdrop-filter: blur(8px); z-index: 9999; display: flex; align-items: center; justify-content: center; }
        .modal-card { background: white; padding: 40px; border-radius: 24px; width: 100%; max-width: 480px; box-shadow: 0 25px 50px -12px rgba(0,0,0,0.25); border: 1px solid var(--border-color); }
        
        .form-group { display: flex; flex-direction: column; gap: 10px; margin-bottom: 20px; }
        .form-group label { font-size: 14px; font-weight: 600; color: var(--text-dark); }
        .form-input { padding: 12px 16px; border: 1px solid var(--border-color); border-radius: 12px; font-size: 15px; outline: none; transition: all 0.2s; background: #f8fafc; }
        .form-input:focus { border-color: var(--primary-teal); background: white; box-shadow: 0 0 0 4px rgba(0,166,125,0.1); }
        
        .edit-grid { display: grid; grid-template-columns: 1fr 2.5fr; gap: 40px; }
        .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 24px; }
    </style>
</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">
    <div class="profile-wrapper">
        <div class="header-section">
            <div class="header-title-group">
                <h1>User Profile</h1>
                <span>Manage your personal information and security settings</span>
            </div>
        </div>

        <asp:Panel ID="pnlViewMode" runat="server">
            <div class="card hero-card" style="margin-bottom: 24px;">
                <div class="user-info-side">
                    <div class="avatar-circle">
                        <asp:Image ID="imgAvatar" runat="server" ImageUrl="https://ui-avatars.com/api/?name=HRFDYL&background=00a67d&color=fff" />
                    </div>
                    <div class="user-meta">
                        <asp:Label ID="lblUserName" runat="server" Text="HRFDYL" style="display:block; margin-bottom:6px; font-size:24px; font-weight:800; color:var(--text-dark);"></asp:Label>
                        <div class="meta-tags">
                            <span class="meta-tag"><i class="fas fa-id-badge"></i> ID: <asp:Label ID="lblUserID" runat="server" Text="HRFDYL"></asp:Label></span>
                            <span class="meta-tag"><i class="fas fa-calendar-alt"></i> Joined: <asp:Label ID="lblUserJoinDate" runat="server" Text="Jan 2024"></asp:Label></span>
                        </div>
                    </div>
                </div>
                <div class="hero-actions">
                    <asp:LinkButton ID="btnEditProfile" runat="server" CssClass="btn btn-primary" OnClick="btnEditProfile_Click">
                        <i class="fas fa-edit"></i> Edit Profile
                    </asp:LinkButton>
                </div>
            </div>

            <div class="grid-section">
                <div class="card">
                    <div class="card-header"><i class="fas fa-building"></i><h3>Company Details</h3></div>
                    <div class="details-list">
                        <div class="detail-item"><span class="detail-label">Organization</span><span class="detail-value"><asp:Label ID="lblOrganization" runat="server"></asp:Label></span></div>
                        <div class="detail-item"><span class="detail-label">Head Office</span><span class="detail-value"><asp:Label ID="lblPrimaryBranch" runat="server"></asp:Label></span></div>
                        <div class="detail-item"><span class="detail-label">GST No</span><span class="detail-value"><asp:Label ID="lblGstNo" runat="server"></asp:Label></span></div>
                        <div class="detail-item"><span class="detail-label">CIN No</span><span class="detail-value"><asp:Label ID="lblCinNo" runat="server"></asp:Label></span></div>
                        <div class="detail-item"><span class="detail-label">Contact No</span><span class="detail-value"><asp:Label ID="lblContactNo" runat="server"></asp:Label></span></div>
                        <div class="detail-item"><span class="detail-label">Email</span><span class="detail-value"><asp:Label ID="lblEmail" runat="server"></asp:Label></span></div>
                    </div>
                </div>

                <div class="card">
                    <div class="card-header"><i class="fas fa-user-shield"></i><h3>Admin Permissions</h3></div>
                    <div class="permissions-list">
                        <div class="permission-item"><span class="permission-label">Manage Payroll</span><label class="switch"><asp:CheckBox ID="chkManagePayroll" runat="server" Checked="true" /><span class="slider"></span></label></div>
                        <div class="permission-item"><span class="permission-label">User Provisioning</span><label class="switch"><asp:CheckBox ID="chkUserProvisioning" runat="server" Checked="true" /><span class="slider"></span></label></div>
                        <div class="permission-item"><span class="permission-label">System Settings</span><label class="switch"><asp:CheckBox ID="chkGlobalSystemSettings" runat="server" Checked="true" /><span class="slider"></span></label></div>
                        <div class="permission-item"><span class="permission-label">Export Reports</span><label class="switch"><asp:CheckBox ID="chkExportComplianceReports" runat="server" Checked="true" /><span class="slider"></span></label></div>
                    </div>
                </div>

                <div class="card">
                    <div class="card-header"><i class="fas fa-chart-line"></i><h3>System Summary</h3></div>
                    <div style="display:flex; flex-direction:column; align-items:center; gap:24px; padding-top:10px;">
                        <div style="width:130px; height:130px; border-radius:50%; border:10px solid #f1f5f9; border-top-color:var(--primary-teal); display:flex; align-items:center; justify-content:center; flex-direction:column; box-shadow: inset 0 2px 4px rgba(0,0,0,0.05);">
                            <span style="font-size:28px; font-weight:800; color:var(--primary-teal);"><asp:Label ID="lblUptime" runat="server" Text="98%"></asp:Label></span>
                            <span style="font-size:11px; font-weight:700; color:var(--text-muted); opacity: 0.8;">UPTIME</span>
                        </div>
                        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px; width:100%;">
                            <div style="background:#f8fafc; padding:16px; border-radius:14px; border: 1px solid #f1f5f9;">
                                <span style="font-size:11px; color:var(--text-muted); display:block; font-weight:700; text-transform:uppercase; margin-bottom:4px;">Branches</span>
                                <span style="font-size:18px; font-weight:800; color:var(--text-dark);"><asp:Label ID="lblBranchCount" runat="server" Text="4 Active"></asp:Label></span>
                            </div>
                            <div style="background:#f8fafc; padding:16px; border-radius:14px; border: 1px solid #f1f5f9;">
                                <span style="font-size:11px; color:var(--text-muted); display:block; font-weight:700; text-transform:uppercase; margin-bottom:4px;">Staff</span>
                                <span style="font-size:18px; font-weight:800; color:var(--text-dark);"><asp:Label ID="lblStaffCount" runat="server" Text="1,250"></asp:Label></span>
                            </div>
                        </div>
                        <asp:Button ID="btnViewDetailedStats" runat="server" Text="View Analytics" CssClass="btn btn-outline" style="width:100%;" />
                    </div>
                </div>

                <div class="card security-bar">
                    <div class="security-items">
                        <div class="security-item">
                            <span class="sec-label">Username</span>
                            <span class="sec-value"><i class="fas fa-user-lock" style="color:var(--text-muted); font-size:14px;"></i><asp:Label ID="lblUsernameValue" runat="server" Text="hrfdyl"></asp:Label></span>
                        </div>
                        <div class="security-item">
                            <span class="sec-label">Authentication</span>
                            <span class="sec-value" style="color:var(--primary-teal); font-weight: 700;"><i class="fas fa-shield-check"></i> PROTECTED</span>
                        </div>
                        <div class="security-item">
                            <span class="sec-label">Primary Device</span>
                            <span class="sec-value"><asp:Label ID="lblLastLoginBrowser" runat="server" Text="Chrome (Windows)"></asp:Label></span>
                        </div>
                    </div>
                    <div class="security-actions">
                        <asp:Button ID="btnChangePassword" runat="server" Text="Update Security PIN" CssClass="btn btn-primary" OnClick="btnChangePassword_Click" />
                        <asp:Button ID="btnManageLoginSessions" runat="server" Text="Manage Devices" CssClass="btn btn-outline" OnClick="btnManageLoginSessions_Click" />
                    </div>
                </div>
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlEditMode" runat="server" Visible="false">
             <div class="card">
                 <div class="card-header"><i class="fas fa-user-edit"></i><h3>Edit Profile Information</h3></div>
                 <div class="edit-grid">
                     <div style="display:flex; flex-direction:column; align-items:center; gap:24px;">
                         <div class="avatar-circle" style="width:140px; height:140px; font-size:48px; border-width: 4px;"><asp:Image ID="imgAvatarLarge" runat="server" /></div>
                         <asp:FileUpload ID="fileUploadProfile" runat="server" style="display:none;" />
                         <button type="button" class="btn btn-outline" onclick="document.getElementById('<%= fileUploadProfile.ClientID %>').click()">
                             <i class="fas fa-camera"></i> Upload New Photo
                         </button>
                     </div>
                     <div class="form-content">
                         <div class="form-row">
                             <div class="form-group"><label>Login Username</label><asp:TextBox ID="txtAdminUsername" runat="server" CssClass="form-input" placeholder="Enter new username"></asp:TextBox></div>
                             <div class="form-group"><label>Display Name</label><asp:TextBox ID="txtAdminDisplayName" runat="server" CssClass="form-input" placeholder="Enter your name"></asp:TextBox></div>
                         </div>
                         <div class="form-row">
                             <div class="form-group"><label>Organization Name</label><asp:TextBox ID="txtFullName" runat="server" CssClass="form-input"></asp:TextBox></div>
                             <div class="form-group"><label>Official Email</label><asp:TextBox ID="txtEmailAddress" runat="server" CssClass="form-input" TextMode="Email"></asp:TextBox></div>
                         </div>
                         <div class="form-row">
                             <div class="form-group"><label>Contact Number</label><asp:TextBox ID="txtMobileNumber" runat="server" CssClass="form-input"></asp:TextBox></div>
                             <div class="form-group"><label>Primary Address</label><asp:TextBox ID="txtAddress" runat="server" CssClass="form-input"></asp:TextBox></div>
                         </div>
                         <div style="display:flex; justify-content:flex-end; gap:16px; margin-top:40px;">
                             <asp:Button ID="btnCancelEdit" runat="server" Text="Discard" CssClass="btn btn-outline" OnClick="btnCancelEdit_Click" />
                             <asp:Button ID="btnSaveChanges" runat="server" Text="Save Profile" CssClass="btn btn-primary" OnClick="btnSaveChanges_Click" />
                         </div>
                     </div>
                 </div>
             </div>
        </asp:Panel>

        <asp:Panel ID="pnlPasswordModal" runat="server" Visible="false" CssClass="modal-overlay">
            <div class="modal-card">
                <div class="card-header no-border" style="margin-bottom:8px; padding-bottom:0; border:none;"><i class="fas fa-key"></i><h3>Security Update</h3></div>
                <h2 style="font-size:24px; font-weight:800; margin-bottom:24px; color:var(--text-dark);">Change Master PIN</h2>
                <div class="form-group"><label>New Security PIN (4 Digits)</label><asp:TextBox ID="txtNewPassword" runat="server" CssClass="form-input" MaxLength="4" placeholder="****"></asp:TextBox></div>
                <div class="form-group" style="margin-bottom:32px;"><label>Confirm Security PIN</label><asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-input" MaxLength="4" placeholder="****"></asp:TextBox></div>
                <div style="display:flex; flex-direction:column; gap:12px; width:100%;">
                    <asp:Button ID="btnUpdatePassword" runat="server" Text="Confirm PIN Update" CssClass="btn btn-primary" style="width:100%;" OnClick="btnUpdatePassword_Click" />
                    <asp:LinkButton ID="lnkCancelModal" runat="server" Text="Cancel and Return" CssClass="btn btn-outline" style="width:100%;" OnClick="lnkCancelModal_Click" />
                </div>
            </div>
        </asp:Panel>
    </div>
</asp:Content>
