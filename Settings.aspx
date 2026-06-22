<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Settings.aspx.vb" Inherits="AttendanceHRSoftware.Settings"
    MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/Settings.css">
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="main-content-wrapper">
            <div id="divPageHeader" runat="server" class="page-header">
                <asp:Label ID="lblPageTitle" runat="server" Text="Settings" CssClass="page-header-h1"></asp:Label>
                <asp:Label ID="lblPageDescription" runat="server" Text="Manage company settings, locations, and rules."
                    CssClass="page-header-p"></asp:Label>
            </div>

            <div id="divSettingsGrid" runat="server" class="settings-grid">
                <div id="divProfileCard" runat="server" class="settings-card">
                    <div id="divProfileIcon" runat="server" class="card-icon">
                        <asp:Literal ID="litProfileIcon" runat="server" Text="<i class='fas fa-user'></i>">
                        </asp:Literal>
                    </div>
                    <asp:Label ID="lblProfileTitle" runat="server" Text="Profile Settings" CssClass="card-title">
                    </asp:Label>
                    <asp:Label ID="lblProfileDescription" runat="server" Text="View and manage your account settings"
                        CssClass="card-desc"></asp:Label>
                    <asp:HyperLink ID="lnkProfileView" runat="server" NavigateUrl="ProfileSettings.aspx" CssClass="btn-view">
                        <asp:Literal ID="litProfileViewIcon" runat="server" Text="<i class='fas fa-eye'></i>">
                        </asp:Literal>
                        View
                    </asp:HyperLink>
                </div>

                <div id="divBranchManagementCard" runat="server" class="settings-card">
                    <div id="divBranchManagementIcon" runat="server" class="card-icon">
                        <asp:Literal ID="litBranchManagementIcon" runat="server" Text="<i class='fas fa-building'></i>">
                        </asp:Literal>
                    </div>
                    <asp:Label ID="lblBranchManagementTitle" runat="server" Text="Branch Management"
                        CssClass="card-title"></asp:Label>
                    <asp:Label ID="lblBranchManagementDescription" runat="server"
                        Text="View and manage all branch locations" CssClass="card-desc"></asp:Label>
                    <asp:HyperLink ID="lnkBranchManagementView" runat="server" NavigateUrl="BranchManagement.aspx"
                        CssClass="btn-view">
                        <asp:Literal ID="litBranchManagementViewIcon" runat="server" Text="<i class='fas fa-eye'></i>">
                        </asp:Literal>
                        View
                    </asp:HyperLink>
                </div>


                <div id="divAttendanceHubCard" runat="server" class="settings-card">
                    <div id="divAttendanceHubIcon" runat="server" class="card-icon">
                        <asp:Literal ID="litAttendanceHubIcon" runat="server" Text="<i class='fas fa-sliders-h'></i>">
                        </asp:Literal>
                    </div>
                    <asp:Label ID="lblAttendanceHubTitle" runat="server" Text="Attendance Hub Customization"
                        CssClass="card-title"></asp:Label>
                    <asp:Label ID="lblAttendanceHubDescription" runat="server"
                        Text="Configure attendance tracking modules" CssClass="card-desc"></asp:Label>
                    <asp:HyperLink ID="lnkAttendanceHubView" runat="server"
                        NavigateUrl="AttendanceHubCustomization.aspx" CssClass="btn-view">
                        <asp:Literal ID="litAttendanceHubViewIcon" runat="server" Text="<i class='fas fa-eye'></i>">
                        </asp:Literal>
                        View
                    </asp:HyperLink>
                </div>

                <div id="divStatutoryFinanceCard" runat="server" class="settings-card">
                    <div id="divStatutoryFinanceIcon" runat="server" class="card-icon">
                        <asp:Literal ID="litStatutoryFinanceIcon" runat="server"
                            Text="<i class='fas fa-file-invoice-dollar'></i>"></asp:Literal>
                    </div>
                    <asp:Label ID="lblStatutoryFinanceTitle" runat="server" Text="Statutory &amp; Finance Rules"
                        CssClass="card-title"></asp:Label>
                    <asp:Label ID="lblStatutoryFinanceDescription" runat="server" Text="ESI, PF, and UAN configuration"
                        CssClass="card-desc"></asp:Label>
                    <asp:HyperLink ID="lnkStatutoryFinanceView" runat="server" NavigateUrl="StatutoryFinanceRules.aspx"
                        CssClass="btn-view">
                        <asp:Literal ID="litStatutoryFinanceViewIcon" runat="server" Text="<i class='fas fa-eye'></i>">
                        </asp:Literal>
                        View
                    </asp:HyperLink>
                </div>

                <div id="divWeekendsLeavesCard" runat="server" class="settings-card">
                    <div id="divWeekendsLeavesIcon" runat="server" class="card-icon">
                        <asp:Literal ID="litWeekendsLeavesIcon" runat="server"
                            Text="<i class='fas fa-calendar-alt'></i>"></asp:Literal>
                    </div>
                    <asp:Label ID="lblWeekendsLeavesTitle" runat="server" Text="Attendance leave rules"
                        CssClass="card-title"></asp:Label>
                    <asp:Label ID="lblWeekendsLeavesDescription" runat="server"
                        Text="Monthly leave quota and weekly offs" CssClass="card-desc"></asp:Label>
                    <asp:HyperLink ID="lnkWeekendsLeavesView" runat="server" NavigateUrl="WeekendsPaidLeaves.aspx"
                        CssClass="btn-view">
                        <asp:Literal ID="litWeekendsLeavesViewIcon" runat="server" Text="<i class='fas fa-eye'></i>">
                        </asp:Literal>
                        View
                    </asp:HyperLink>
                </div>

                <div id="divDataVisibilityCard" runat="server" class="settings-card">
                    <div id="divDataVisibilityIcon" runat="server" class="card-icon">
                        <asp:Literal ID="litDataVisibilityIcon" runat="server" Text="<i class='fas fa-eye'></i>">
                        </asp:Literal>
                    </div>
                    <asp:Label ID="lblDataVisibilityTitle" runat="server" Text="Data Visibility" CssClass="card-title">
                    </asp:Label>
                    <asp:Label ID="lblDataVisibilityDescription" runat="server"
                        Text="Control visibility of company data" CssClass="card-desc"></asp:Label>
                    <asp:HyperLink ID="lnkDataVisibilityView" runat="server" NavigateUrl="DataVisibility.aspx"
                        CssClass="btn-view">
                        <asp:Literal ID="litDataVisibilityViewIcon" runat="server" Text="<i class='fas fa-eye'></i>">
                        </asp:Literal>
                        View
                    </asp:HyperLink>
                </div>

                <div id="divDepartmentCard" runat="server" class="settings-card">
                    <div id="divDepartmentIcon" runat="server" class="card-icon">
                        <asp:Literal ID="litDepartmentIcon" runat="server" Text="<i class='fas fa-sitemap'></i>">
                        </asp:Literal>
                    </div>
                    <asp:Label ID="lblDepartmentTitle" runat="server" Text="Department" CssClass="card-title">
                    </asp:Label>
                    <asp:Label ID="lblDepartmentDescription" runat="server" Text="Manage company departments"
                        CssClass="card-desc"></asp:Label>
                    <asp:HyperLink ID="lnkDepartmentView" runat="server" NavigateUrl="Department.aspx"
                        CssClass="btn-view">
                        <asp:Literal ID="litDepartmentViewIcon" runat="server" Text="<i class='fas fa-eye'></i>">
                        </asp:Literal>
                        View
                    </asp:HyperLink>
                </div>
            </div>
        </div>
    </asp:Content>