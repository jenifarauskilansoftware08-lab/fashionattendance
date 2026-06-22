<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Login.aspx.vb" Inherits="AttendanceHRSoftware.AttendanceHRSoftware.Login" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login | Fashion Dot's Attendance</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --accent: #f43f5e;
            --accent-glow: rgba(244, 63, 94, 0.4);
            --bg-dark: #0f172a;
            --text-main: #1e293b;
            --text-secondary: #64748b;
            --card-glass: rgba(255, 255, 255, 0.12);
            --border-glass: rgba(255, 255, 255, 0.3);
            --input-bg: rgba(255, 255, 255, 0.15);
        }

        * {
            margin: 0; padding: 0; box-sizing: border-box;
            font-family: 'Outfit', sans-serif;
        }

        body {
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #f1f5f9;
            overflow: hidden;
        }

        /* CONTAINED BOARD LAYOUT */
        .login-board {
            width: 95%;
            max-width: 1400px;
            height: 88vh;
            min-height: 720px;
            background: #000;
            border-radius: 40px;
            position: relative;
            overflow: hidden;
            box-shadow: 0 50px 100px -20px rgba(0, 0, 0, 0.1);
            display: flex;
            align-items: center;
            justify-content: center;
            border: 1px solid #e2e8f0;
            z-index: 5;
        }

        form#mainLoginForm {
            width: 100%;
            height: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0;
            padding: 0;
        }

        .board-bg-layer {
            position: absolute;
            inset: 0;
            background: url('luxury_bg.png') center / cover no-repeat;
            filter: brightness(0.95);
            animation: slow-zoom 20s ease-in-out infinite alternate;
            z-index: 0;
        }

        @keyframes slow-zoom {
            from { transform: scale(1); }
            to { transform: scale(1.1); }
        }

        .mesh-gradient-overlay {
            position: absolute;
            inset: 0;
            background: linear-gradient(135deg, rgba(226, 232, 240, 0.2) 0%, rgba(241, 245, 249, 0.1) 100%);
            mix-blend-mode: overlay;
            z-index: 1;
        }

        .animated-blobs {
            position: absolute;
            inset: 0;
            overflow: hidden;
            z-index: 2;
        }

        .blob {
            position: absolute;
            width: 450px;
            height: 450px;
            background: radial-gradient(circle, rgba(244, 63, 94, 0.12) 0%, rgba(99, 102, 241, 0.08) 100%);
            filter: blur(60px);
            border-radius: 50%;
            animation: move-blobs 25s infinite alternate ease-in-out;
        }

        .blob-1 { top: -10%; left: -10%; animation-delay: 0s; }
        .blob-2 { bottom: -10%; right: -10%; animation-delay: -5s; }

        @keyframes move-blobs {
            0% { transform: translate(0, 0) scale(1.1); }
            100% { transform: translate(30px, -30px) scale(0.9); }
        }

        /* LOGIN WRAPPER & CARD */
        .login-wrapper {
            width: 100%;
            max-width: 980px;
            padding: 2rem;
            z-index: 10;
            position: relative;
        }

        .login-card {
            background: var(--card-glass);
            backdrop-filter: blur(4px) saturate(210%) contrast(105%);
            -webkit-backdrop-filter: blur(4px) saturate(210%) contrast(105%);
            border: 1px solid var(--border-glass);
            border-radius: 40px;
            box-shadow: 0 40px 120px -20px rgba(0, 0, 0, 0.2),
                        inset 0 0 0 1px rgba(255, 255, 255, 0.4);
            display: flex;
            overflow: hidden;
            animation: card-entrance 1.2s cubic-bezier(0.16, 1, 0.3, 1) both;
        }

        @keyframes card-entrance {
            from { opacity: 0; transform: scale(0.95) translateY(30px); }
            to { opacity: 1; transform: scale(1) translateY(0); }
        }

        .brand-side {
            flex: 1;
            padding: 4.5rem;
            display: flex;
            flex-direction: column;
            justify-content: center;
            border-right: 1px solid rgba(255, 255, 255, 0.1);
            background: transparent;
        }

        .brand-logo {
            font-size: 3.5rem;
            font-weight: 800;
            color: #fff;
            text-shadow: 0 10px 30px rgba(0,0,0,0.15);
            letter-spacing: -0.05em;
            margin-bottom: 0.5rem;
            animation: brand-pop 1s cubic-bezier(0.34, 1.56, 0.64, 1) 0.5s both;
        }

        .brand-label {
            font-size: 1.4rem;
            font-weight: 700;
            color: var(--accent);
            text-transform: uppercase;
            letter-spacing: 0.25em;
            margin-bottom: 2.5rem;
            text-shadow: 0 5px 15px rgba(244, 63, 94, 0.3);
            animation: fade-up 0.8s ease 0.7s both;
        }

        .brand-sub {
            font-size: 1.15rem;
            color: rgba(255, 255, 255, 0.85);
            font-weight: 500;
            line-height: 1.6;
            text-shadow: 0 2px 10px rgba(0,0,0,0.1);
            animation: fade-up 0.8s ease 0.9s both;
        }

        @keyframes brand-pop { from { transform: scale(0.8); opacity: 0; } to { transform: scale(1); opacity: 1; } }
        @keyframes fade-up { from { transform: translateY(20px); opacity: 0; } to { transform: translateY(0); opacity: 1; } }

        .form-side {
            flex: 1.1;
            padding: 4.5rem;
            display: flex;
            flex-direction: column;
            justify-content: center;
            animation: fade-up 1s ease 0.6s both;
        }

        .form-title {
            font-size: 1.8rem;
            font-weight: 800;
            color: #fff;
            text-shadow: 0 10px 20px rgba(0,0,0,0.1);
            margin-bottom: 2.5rem;
        }

        /* FORM INPUTS */
        .input-box { margin-bottom: 1.8rem; animation: fade-up 0.8s ease 1s both; }
        .input-box label {
            display: block; font-size: 0.85rem; font-weight: 800; color: #fff;
            text-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 0.8rem; text-transform: uppercase; letter-spacing: 0.1em;
        }

        .field-wrap { position: relative; display: flex; align-items: center; }
        .field-wrap i { position: absolute; left: 1.25rem; color: #64748b; font-size: 1.1rem; z-index: 5; }

        .modern-input {
            width: 100%; padding: 1.1rem 1.1rem 1.1rem 3.2rem;
            background: var(--input-bg); border: 2px solid rgba(255,255,255,0.2); border-radius: 20px;
            font-size: 1.05rem; font-weight: 500; color: #fff; transition: all 0.3s;
            backdrop-filter: blur(8px);
        }

        .modern-input::placeholder { color: rgba(255,255,255,0.4); font-size: 0.95rem; font-weight: 400; }

        .modern-input:focus { outline: none; background: rgba(255,255,255,0.25); border-color: var(--accent); transform: translateY(-2px); }
        .modern-input:focus ~ i { color: var(--accent); }
        .field-wrap i { position: absolute; left: 1.25rem; color: rgba(255,255,255,0.7); font-size: 1.1rem; z-index: 5; }

        /* ACTION BUTTONS */
        .btn-luxury {
            width: 100%; padding: 1.2rem; background: var(--accent); color: white;
            border: none; border-radius: 20px; font-size: 1.1rem; font-weight: 700;
            cursor: pointer; transition: all 0.4s; box-shadow: 0 15px 35px -8px var(--accent-glow);
            margin-top: 1rem; animation: fade-up 0.8s ease 1.2s both;
        }

        .btn-luxury:hover { transform: translateY(-4px); box-shadow: 0 20px 45px -5px var(--accent-glow); }

        .form-nav { margin-top: 2rem; text-align: center; }
        .link-subtle { font-size: 0.95rem; color: var(--text-secondary); text-decoration: none; font-weight: 600; }
        .link-subtle:hover { color: var(--accent); }

        @media (max-width: 1200px) {
            .login-board { width: 98%; height: 92vh; }
            .login-wrapper { max-width: 900px; }
        }

        @media (max-width: 991px) { /* Tablet View */
            .login-card { flex-direction: column; max-width: 550px; margin: auto; height: auto; border-radius: 30px; }
            .brand-side { padding: 3rem; text-align: center; border-right: none; border-bottom: 1px solid rgba(255,255,255,0.1); }
            .brand-logo { font-size: 2.8rem; }
            .brand-label { margin-bottom: 1.5rem; font-size: 1.1rem; }
            .form-side { padding: 3rem; }
            .login-board { border-radius: 30px; height: auto; min-height: 100vh; padding: 2rem 0; overflow-y: auto; }
            body { overflow-y: auto; height: auto; }
        }

        @media (max-width: 576px) { /* Mobile View */
            .login-wrapper { padding: 1rem; }
            .login-card { width: 100%; border-radius: 25px; }
            .brand-side { padding: 2.5rem 1.5rem; }
            .brand-logo { font-size: 2.2rem; }
            .form-side { padding: 2.5rem 1.5rem; }
            .form-title { font-size: 1.5rem; margin-bottom: 2rem; }
            .btn-luxury { padding: 1rem; font-size: 1rem; }
            .glass-modal-box { padding: 2.5rem 1.5rem; width: 95%; border-radius: 25px; }
        }

        /* MESSAGE OVERLAYS */
        .alert-toast {
            position: fixed; top: 2rem; right: 2rem; padding: 1.25rem 2rem; border-radius: 20px;
            background: white; box-shadow: 0 20px 40px rgba(0,0,0,0.15); display: none; align-items: center;
            gap: 1rem; z-index: 1000; transition: all 0.5s ease; border-left: 6px solid #ef4444;
        }
        .toast-content h4 { font-weight: 800; color: var(--bg-dark); font-size: 1rem; }
        .toast-content p { color: var(--text-secondary); font-size: 0.85rem; }

        /* MODAL GLASSMORPISM */
        .glass-modal {
            position: fixed; inset: 0; background: rgba(15, 23, 42, 0.4); backdrop-filter: blur(10px);
            z-index: 2000; display: none; align-items: center; justify-content: center;
            opacity: 0; transition: opacity 0.4s ease;
        }
        .glass-modal.active { display: flex; opacity: 1; }

        .glass-modal-box {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px) saturate(180%);
            -webkit-backdrop-filter: blur(25px) saturate(180%);
            width: 92%; max-width: 480px; padding: 3.5rem; border-radius: 35px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 40px 100px rgba(0,0,0,0.4); position: relative;
            transform: scale(0.9); transition: transform 0.4s cubic-bezier(0.34, 1.56, 0.64, 1);
        }
        .glass-modal.active .glass-modal-box { transform: scale(1); }

        .modal-dismiss {
            position: absolute; top: 1.5rem; right: 1.5rem; width: 38px; height: 38px;
            background: rgba(255,255,255,0.1); border-radius: 50%; display: flex; align-items: center; justify-content: center;
            cursor: pointer; color: #fff; transition: all 0.3s;
        }
        .modal-dismiss:hover { background: var(--accent); color: #fff; transform: rotate(90deg); }
    </style>
</head>
<body>
    <form id="mainLoginForm" runat="server">
        <asp:ScriptManager ID="smLuxury" runat="server"></asp:ScriptManager>
        <div class="login-board">
            <!-- ANIMATED BACKGROUND STACK -->
            <div class="board-bg-layer"></div>
            <div class="mesh-gradient-overlay"></div>
            <div class="animated-blobs">
                <div class="blob blob-1"></div>
                <div class="blob blob-2"></div>
            </div>

            <!-- MAIN CONTENT -->
            <div class="login-wrapper">
                <div class="login-card">
                    <!-- Left Branding Side -->
                    <div class="brand-side">
                        <h1 class="brand-logo">Fashion Dot's</h1>
                        <div class="brand-label">Attendance</div>
                        <p class="brand-sub">Modern workforce management with class and precision.</p>
                    </div>

                    <!-- Right Form Side -->
                    <div class="form-side">
                        <h2 class="form-title">Staff Portal</h2>

                        <div class="input-box">
                            <label>Employee ID</label>
                            <div class="field-wrap">
                                <asp:TextBox ID="txtUsername" runat="server" CssClass="modern-input" placeholder="Staff ID" autocomplete="off"></asp:TextBox>
                                <i class="fas fa-id-badge"></i>
                            </div>
                        </div>

                        <div class="input-box">
                            <label>Password</label>
                            <div class="field-wrap">
                                <asp:TextBox ID="txtPassword" runat="server" CssClass="modern-input" TextMode="Password" placeholder="Your Password"></asp:TextBox>
                                <i class="fas fa-lock"></i>
                            </div>
                        </div>

                        <asp:Button ID="btnLogin" runat="server" Text="Log In to System" CssClass="btn-luxury" OnClick="btnLogin_Click" />

                        <div class="form-nav">
                            <a href="javascript:openResetModal()" class="link-subtle">Forgot credentials?</a>
                        </div>

                        <div id="pnlError" runat="server" style="display:none;" clientidmode="Static">
                            <asp:Literal ID="litError" runat="server"></asp:Literal>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <!-- RESET MODAL -->
        <div id="resetRequestModal" class="glass-modal">
            <div class="glass-modal-box">
                <div class="modal-dismiss" onclick="closeResetModal()"><i class="fas fa-times"></i></div>
                <h2 style="font-weight:800; margin-bottom:1rem; color:#fff; text-shadow:0 10px 20px rgba(0,0,0,0.1);">Reset Credentials</h2>
                <p style="color:rgba(255,255,255,0.8); margin-bottom:2.5rem; font-size:0.95rem; font-weight:500;">Verify your staff details to reset your password.</p>
                <asp:UpdatePanel ID="upMainReset" runat="server">
                    <ContentTemplate>
                        <asp:PlaceHolder ID="phResetStage1" runat="server">
                            <div class="input-box">
                                <label>Staff ID</label>
                                <div class="field-wrap">
                                    <asp:TextBox ID="txtForgotUserId" runat="server" CssClass="modern-input" placeholder="Staff ID"></asp:TextBox>
                                    <i class="fas fa-fingerprint"></i>
                                </div>
                            </div>
                            <div class="input-box">
                                <label>Official Registry No</label>
                                <div class="field-wrap">
                                    <asp:TextBox ID="txtForgotOfficialNo" runat="server" CssClass="modern-input" placeholder="Registry No"></asp:TextBox>
                                    <i class="fas fa-phone"></i>
                                </div>
                            </div>
                            <asp:Button ID="btnVerifyIdentity" runat="server" Text="Send OTP via WhatsApp" OnClick="btnVerifyIdentity_Click" style="width:100%; padding:1rem; background:var(--bg-dark); color:white; border:none; border-radius:18px; font-weight:700; cursor:pointer;" />
                        </asp:PlaceHolder>

                        <asp:PlaceHolder ID="phResetStage2" runat="server" Visible="false">
                            <div class="input-box">
                                <label>Enter 6-Digit OTP</label>
                                <div class="field-wrap">
                                    <asp:TextBox ID="txtForgotOTP" runat="server" CssClass="modern-input" placeholder="000000"></asp:TextBox>
                                    <i class="fas fa-key"></i>
                                </div>
                            </div>
                            <asp:Button ID="btnVerifyOTP" runat="server" Text="Verify OTP" OnClick="btnVerifyOTP_Click" style="width:100%; padding:1rem; background:var(--accent); color:white; border:none; border-radius:18px; font-weight:700; cursor:pointer; margin-bottom:1rem;" />
                            <asp:LinkButton ID="btnResendOTP" runat="server" OnClick="btnVerifyIdentity_Click" style="color:#fff; font-size:0.85rem; font-weight:600; text-decoration:none;">Resend OTP</asp:LinkButton>
                        </asp:PlaceHolder>

                        <asp:PlaceHolder ID="phResetStage3" runat="server" Visible="false">
                            <div class="input-box">
                                <label>New Password</label>
                                <div class="field-wrap">
                                    <asp:TextBox ID="txtNewPassword" runat="server" CssClass="modern-input" placeholder="New Password"></asp:TextBox>
                                    <i class="fas fa-lock"></i>
                                </div>
                            </div>
                            <asp:Button ID="btnSetPassword" runat="server" Text="Update Password" OnClick="btnSetPassword_Click" style="width:100%; padding:1rem; background:#10b981; color:white; border:none; border-radius:18px; font-weight:700; cursor:pointer;" />
                        </asp:PlaceHolder>

                        <div id="pnlForgotStatus" runat="server" style="margin-top:1.5rem; padding:1rem; border-radius:15px; display:none; font-size:0.85rem; font-weight:600; text-align:center;">
                            <asp:Literal ID="litForgotStatus" runat="server"></asp:Literal>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
        </div>
    </form>

    <!-- TOAST ALERTS -->
    <div id="toastError" class="alert-toast alert-error">
        <i class="fas fa-exclamation-triangle"></i>
        <div class="toast-content">
            <h4>Access Denied</h4>
            <p id="toastErrorMsg">Invalid credentials provided.</p>
        </div>
    </div>

    <script>
        window.addEventListener('DOMContentLoaded', (event) => {
            const errPnl = document.getElementById('pnlError');
            if (errPnl && errPnl.innerText.trim() !== '') {
                showToastError(errPnl.innerText.trim());
            }
        });

        function showToastError(msg) {
            const toast = document.getElementById('toastError');
            const msgEl = document.getElementById('toastErrorMsg');
            if (msgEl) msgEl.innerText = msg;
            toast.style.display = 'flex';
            setTimeout(() => { 
                toast.style.opacity = '0';
                toast.style.transform = 'translateX(50px)';
                setTimeout(() => { toast.style.display = 'none'; toast.style.opacity = '1'; toast.style.transform = 'translateX(0)'; }, 500); 
            }, 5000);
        }

        function openResetModal() {
            const modal = document.getElementById('resetRequestModal');
            modal.style.display = 'flex';
            setTimeout(() => modal.classList.add('active'), 10);
            document.body.style.overflow = 'hidden';
        }

        function closeResetModal() {
            const modal = document.getElementById('resetRequestModal');
            modal.classList.remove('active');
            setTimeout(() => modal.style.display = 'none', 400);
            document.body.style.overflow = 'auto';
        }
    </script>
</body>
</html>