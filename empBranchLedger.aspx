<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empBranchLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.empBranchLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/BranchLedger.css">
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container">
            <div class="page-header-section">
                <div class="header-content" style="display:flex; align-items:center;">
                    <a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background='#e2e8f0';" onmouseout="this.style.background='#f1f5f9';"><i class="fas fa-arrow-left"></i></a>
                    <h1>Branch Overview</h1>
                </div>
                <div class="header-actions">
                    <asp:LinkButton ID="ExportCSVLinkButton" runat="server" CssClass="btn-outline"
                        OnClick="ExportCSVLinkButton_Click">
                        <i class="fas fa-file-export"></i> Export CSV
                    </asp:LinkButton>
                    <asp:LinkButton ID="PrintPageLinkButton" runat="server" CssClass="btn-outline"
                        OnClientClick="window.print(); return false;">
                        <i class="fas fa-print"></i> Print
                    </asp:LinkButton>
                </div>
            </div>

            <div class="list-header">
                <span>Branch Name</span>
                <span>Location</span>
                <span>Branch Owner</span>
                <span>Phone Number</span>
                <span>Payment Method</span>
                <span style="text-align: right;">Monthly Rent</span>
            </div>

            <div class="entries-list">
                <div class="branch-row-container">
                    <div class="branch-card">
                        <div class="branch-name">Head Office</div>
                        <div class="location-val">New York, NY</div>
                        <div class="owner-name">Guna G</div>
                        <div class="phone-val">+1 (555) 123-4567</div>
                        <div class="payment-method-wrapper">
                            <span class="payment-pill pill-bank">Bank Transfer</span>
                            <button type="button" class="toggle-details-btn"
                                onclick="toggleDetails(this, 'bankDetails1')">
                                <i class="fas fa-chevron-down"></i>
                            </button>
                        </div>
                        <div class="rent-val">&#8377;5,000</div>
                    </div>
                    <div id="bankDetails1" class="details-box">
                        <div class="detail-header">
                            <i class="fas fa-credit-card"></i>
                            <span>Payment Method</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Bank</span>
                            <span class="detail-value">Chase Bank</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">IFSC</span>
                            <span class="detail-value">CHAS000123</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Account Number</span>
                            <span class="detail-value highlight">998877665544</span>
                        </div>
                    </div>
                </div>
                <div class="branch-row-container">
                    <div class="branch-card">
                        <div class="branch-name">Downtown Branch</div>
                        <div class="location-val">Manhattan, NY</div>
                        <div class="owner-name">John Doe</div>
                        <div class="phone-val">+1 (555) 987-6543</div>
                        <div class="payment-method-wrapper">
                            <span class="payment-pill pill-bank">Bank Transfer</span>
                            <button type="button" class="toggle-details-btn"
                                onclick="toggleDetails(this, 'bankDetails2')">
                                <i class="fas fa-chevron-down"></i>
                            </button>
                        </div>
                        <div class="rent-val">&#8377;4,200</div>
                    </div>
                    <div id="bankDetails2" class="details-box">
                        <div class="detail-header">
                            <i class="fas fa-credit-card"></i>
                            <span>Payment Method</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Bank</span>
                            <span class="detail-value">Wells Fargo</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">IFSC</span>
                            <span class="detail-value">WFUR000456</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Account Number</span>
                            <span class="detail-value highlight">112233445566</span>
                        </div>
                    </div>
                </div>
                <div class="branch-row-container">
                    <div class="branch-card">
                        <div class="branch-name">Westside Branch</div>
                        <div class="location-val">Jersey City, NJ</div>
                        <div class="owner-name">Jane Smith</div>
                        <div class="phone-val">+1 (555) 456-7890</div>
                        <div class="payment-method-wrapper">
                            <span class="payment-pill pill-cash">Cash</span>
                            <button type="button" class="toggle-details-btn"
                                onclick="toggleDetails(this, 'cashDetails1')">
                                <i class="fas fa-chevron-down"></i>
                            </button>
                        </div>
                        <div class="rent-val">&#8377;3,500</div>
                    </div>
                    <div id="cashDetails1" class="details-box">
                        <div class="detail-header">
                            <i class="fas fa-money-bill-wave"></i>
                            <span>Payment Method</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Type</span>
                            <span class="detail-value">Cash Payment</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Receipt No</span>
                            <span class="detail-value">RCP-2026-003</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Payer</span>
                            <span class="detail-value highlight">Finance Dept</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script>
            function toggleDetails(btn, id) {
                var detailsBox = document.getElementById(id);
                if (!detailsBox) return;
                var isActive = detailsBox.classList.contains('active');
                if (isActive) { detailsBox.classList.remove('active'); btn.classList.remove('active'); }
                else { detailsBox.classList.add('active'); btn.classList.add('active'); }
            }
        </script>
    </asp:Content>