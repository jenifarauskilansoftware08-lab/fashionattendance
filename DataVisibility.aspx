<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="DataVisibility.aspx.vb"
    Inherits="AttendanceHRSoftware.DataVisibility" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/DataVisibility.css">
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="main-wrapper">
            <div class="page-header-inner">
                <div class="header-info">
                    <asp:Label ID="PageHeaderTitleLabel" runat="server" Text="Settings" CssClass="header-title">
                    </asp:Label>
                    <asp:Label ID="PageHeaderDescriptionLabel" runat="server"
                        Text="Manage company settings, locations, and rules." CssClass="header-description"></asp:Label>
                </div>
            </div>

            <div class="content-container">
                <div class="section-header">
                    <div class="section-title">
                        <div class="title-icon">
                            <i class="fas fa-eye"></i>
                        </div>
                        <asp:Label ID="SectionTitleLabel" runat="server" Text="DATA VISIBILITY"
                            CssClass="section-title-text"></asp:Label>
                    </div>
                    <asp:HyperLink ID="CloseSettingsLink" runat="server" NavigateUrl="Settings.aspx"
                        CssClass="btn-close">
                        <i class="fas fa-times"></i>
                    </asp:HyperLink>
                </div>

                <div class="visibility-list">
                    <div class="visibility-item">
                        <div class="item-info">
                            <asp:Label ID="ItemTitleShowRelievedStaffLabel" runat="server" Text="Show Relieved Staff"
                                CssClass="item-title"></asp:Label>
                            <asp:Label ID="ItemDescriptionShowRelievedStaffLabel" runat="server"
                                Text="If enabled, records of relieved staff will appear in ledgers and reports."
                                CssClass="item-description"></asp:Label>
                        </div>
                        <label class="switch">
                            <asp:CheckBox ID="ShowRelievedStaffCheckBox" runat="server" CssClass="visually-hidden" />
                            <span class="slider"></span>
                        </label>
                    </div>
                </div>

                <div class="form-footer">
                    <asp:LinkButton ID="SaveSettingsButton" runat="server" CssClass="btn-save"
                        OnClick="SaveSettingsButton_Click">
                        <i class="fas fa-save"></i> Save Settings
                    </asp:LinkButton>
                </div>
            </div>
        </div>
    </asp:Content>
