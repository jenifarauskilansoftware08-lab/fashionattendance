<%@ Page Language="vb" AutoEventWireup="false" %>
<!DOCTYPE html>
<html>
<head>
    <title>Error Handler</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/all.min.css">
    <style>
        body { background-color: #f8fafc; font-family: 'Inter', sans-serif; height: 100vh; display: flex; align-items: center; justify-content: center; }
        .error-card { background: white; padding: 40px; border-radius: 20px; box-shadow: 0 10px 25px rgba(0,0,0,0.05); max-width: 600px; width: 100%; text-align: center; }
        .error-icon { font-size: 4rem; color: #ef4444; margin-bottom: 20px; }
        .error-title { font-size: 1.5rem; font-weight: 700; color: #1e293b; margin-bottom: 10px; }
        .error-msg { color: #64748b; margin-bottom: 30px; word-break: break-all; font-family: monospace; background: #f1f5f9; padding: 15px; border-radius: 10px; }
        .btn-home { background: #00a67d; color: white; border: none; padding: 12px 30px; border-radius: 10px; font-weight: 600; text-decoration: none; transition: 0.3s; }
        .btn-home:hover { background: #008f6b; color: white; transform: translateY(-2px); }
    </style>
</head>
<body>
    <div class="error-card">
        <div class="error-icon"><i class="fas fa-exclamation-triangle"></i></div>
        <h1 class="error-title">Oops! Something went wrong</h1>
        <p class="text-muted">We encountered an unexpected error while processing your request.</p>
        <div class="error-msg">
            <%= Request.QueryString("msg") %>
        </div>
        <a href="Default.aspx" class="btn-home">Go Back to Dashboard</a>
    </div>
</body>
</html>
