<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empBranchManagement.aspx.vb"
    Inherits="AttendanceHRSoftware.empBranchManagement" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/BranchManagement.css">
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <asp:Panel ID="pnlPageHeader" runat="server" CssClass="page-header-inner">
            <div class="header-info">
                <h1 runat="server" id="h1SettingsHeader">Settings</h1>
                <p runat="server" id="pSettingsDescription">Manage company settings, locations, and rules.</p>
            </div>
            <div class="branch-select-wrapper">
                <asp:DropDownList ID="ddlBranches" CssClass="branch-select" runat="server">
                    <asp:ListItem Text="All Branches" Value="All"></asp:ListItem>
                    <asp:ListItem Text="Coimbatore" Value="Coimbatore"></asp:ListItem>
                    <asp:ListItem Text="Chennai" Value="Chennai"></asp:ListItem>
                    <asp:ListItem Text="Hyderabad" Value="Hyderabad"></asp:ListItem>
                    <asp:ListItem Text="Bengaluru" Value="Bengaluru"></asp:ListItem>
                    <asp:ListItem Text="Pune" Value="Pune"></asp:ListItem>
                </asp:DropDownList>
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlManagementContainer" runat="server" CssClass="management-container">
            <div class="section-header">
                <div class="section-title">
                    <div class="title-icon">
                        <i class="fas fa-building"></i>
                    </div>
                    <h2 runat="server" id="h2BranchManagementTitle">BRANCH MANAGEMENT</h2>
                </div>
                <asp:HyperLink ID="hlClose" NavigateUrl="empSettings.aspx" CssClass="btn-close" runat="server">
                    <i class="fas fa-times"></i>
                </asp:HyperLink>
            </div>

            <asp:Panel ID="pnlBranchList" runat="server" CssClass="branch-list">
                <div class="list-header">
                    <div class="list-header-item">BRANCH &amp; ADDRESS</div>
                    <div class="list-header-item">MANAGER &amp; BANK</div>
                    <div class="list-header-item">MONTHLY RENT</div>
                    <div class="list-header-item">CAPACITY</div>
                    <div class="list-header-item">ACTIONS</div>
                </div>
                <div class="branch-item">
                    <div class="branch-main-info">
                        <h3 runat="server" id="h3HeadOfficeName">Head Office</h3>
                        <p runat="server" id="pHeadOfficeAddress">123 Main St, New York</p>
                    </div>
                    <div class="branch-manager">
                        <h4 runat="server" id="h4HeadOfficeManager">Mr. Robert Johnson</h4>
                        <p runat="server" id="pHeadOfficeBank">Chase Bank</p>
                    </div>
                    <asp:Label ID="lblHeadOfficeRent" runat="server" Text="&#8377;5,500" CssClass="branch-financials">
                    </asp:Label>
                    <div class="branch-capacity">
                        <asp:Label ID="lblHeadOfficeCurrentCapacity" runat="server" Text="3"></asp:Label>
                        <span> / </span>
                        <asp:Label ID="lblHeadOfficeMaxCapacity" runat="server" Text="50"></asp:Label>
                    </div>
                    <div class="branch-actions">
                        <asp:LinkButton ID="btnEditHeadOffice" runat="server" CssClass="btn-action btn-edit"
                            ToolTip="Edit" OnClick="btnEdit_Click" CommandArgument="HeadOffice">
                            <i class="fas fa-edit"></i>
                        </asp:LinkButton>
                        <asp:LinkButton ID="btnDeleteHeadOffice" runat="server" CssClass="btn-action btn-delete"
                            ToolTip="Delete" OnClick="btnDelete_Click" CommandArgument="HeadOffice">
                            <i class="fas fa-trash-alt"></i>
                        </asp:LinkButton>
                    </div>
                </div>
                <div class="branch-item">
                    <div class="branch-main-info">
                        <h3 runat="server" id="h3DowntownBranchName">Downtown Branch</h3>
                        <p runat="server" id="pDowntownBranchAddress">456 Broadway, New York</p>
                    </div>
                    <div class="branch-manager">
                        <h4 runat="server" id="h4DowntownBranchManager">Ms. Sarah Miller</h4>
                        <p runat="server" id="pDowntownBranchBank">Wells Fargo</p>
                    </div>
                    <asp:Label ID="lblDowntownBranchRent" runat="server" Text="&#8377;4,200"
                        CssClass="branch-financials"></asp:Label>
                    <div class="branch-capacity">
                        <asp:Label ID="lblDowntownBranchCurrentCapacity" runat="server" Text="2"></asp:Label>
                        <span> / </span>
                        <asp:Label ID="lblDowntownBranchMaxCapacity" runat="server" Text="30"></asp:Label>
                    </div>
                    <div class="branch-actions">
                        <asp:LinkButton ID="btnEditDowntownBranch" runat="server" CssClass="btn-action btn-edit"
                            ToolTip="Edit" OnClick="btnEdit_Click" CommandArgument="DowntownBranch">
                            <i class="fas fa-edit"></i>
                        </asp:LinkButton>
                        <asp:LinkButton ID="btnDeleteDowntownBranch" runat="server" CssClass="btn-action btn-delete"
                            ToolTip="Delete" OnClick="btnDelete_Click" CommandArgument="DowntownBranch">
                            <i class="fas fa-trash-alt"></i>
                        </asp:LinkButton>
                    </div>
                </div>
            </asp:Panel>
        </asp:Panel>
    </asp:Content>