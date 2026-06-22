<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="StatutoryFinanceRules.aspx.vb"
    Inherits="AttendanceHRSoftware.StatutoryFinanceRules" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/StatutoryFinanceRules.css">
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <main>
            <div class="page-header">
                <div class="header-info">
                    <asp:Label ID="PageHeaderLabel" runat="server" Text="Settings" CssClass="header-info-h1">
                    </asp:Label>
                    <asp:Label ID="PageHeaderDescriptionLabel" runat="server"
                        Text="Manage company settings, locations, and rules." CssClass="header-info-p"></asp:Label>
                </div>
            </div>

            <div class="form-container">
                <div class="section-header">
                    <div class="section-title">
                        <div class="title-icon"><i class="fas fa-file-invoice-dollar"></i></div>
                        <asp:Label ID="SectionTitleLabel" runat="server" Text="STATUTORY &amp; FINANCE RULES"
                            CssClass="section-title-h2"></asp:Label>
                    </div>
                    <asp:HyperLink ID="BtnCloseLink" runat="server" NavigateUrl="Settings.aspx" CssClass="btn-close">
                        <i class="fas fa-times"></i>
                    </asp:HyperLink>
                </div>

                <div class="rules-form">
                    <div class="form-group">
                        <asp:Label ID="EsiEmployeeLabel" runat="server" Text="ESI EMPLOYEE %" CssClass="form-label">
                        </asp:Label>
                        <asp:TextBox ID="EsiEmployeeTextBox" runat="server" CssClass="form-input" Text="0.75">
                        </asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="EsiEmployerLabel" runat="server" Text="ESI EMPLOYER %" CssClass="form-label">
                        </asp:Label>
                        <asp:TextBox ID="EsiEmployerTextBox" runat="server" CssClass="form-input" Text="3.25">
                        </asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="PfEmployeeLabel" runat="server" Text="PF EMPLOYEE %" CssClass="form-label">
                        </asp:Label>
                        <asp:TextBox ID="PfEmployeeTextBox" runat="server" CssClass="form-input" Text="12">
                        </asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="PfEmployerLabel" runat="server" Text="PF EMPLOYER %" CssClass="form-label">
                        </asp:Label>
                        <asp:TextBox ID="PfEmployerTextBox" runat="server" CssClass="form-input" Text="12">
                        </asp:TextBox>
                    </div>
                    <div class="form-group full-width">
                        <asp:Label ID="CorporateUanLabel" runat="server" Text="CORPORATE PF UAN" CssClass="form-label">
                        </asp:Label>
                        <asp:TextBox ID="CorporateUanTextBox" runat="server" CssClass="form-input"
                            Text="COMP/UAN/12345"></asp:TextBox>
                    </div>
                </div>

                <div class="form-footer">
                    <asp:LinkButton ID="BtnSaveSettings" runat="server" CssClass="btn-save"
                        OnClick="BtnSaveSettings_Click">
                        <i class="fas fa-save"></i> Save Settings
                    </asp:LinkButton>
                </div>
            </div>
        </main>
    </asp:Content>
