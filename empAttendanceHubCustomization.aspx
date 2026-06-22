<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empAttendanceHubCustomization.aspx.vb"
    Inherits="AttendanceHRSoftware.empAttendanceHubCustomization" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/AttendanceHubCustomization.css">
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header-inner">
            <div class="header-info">
                <asp:Label ID="lblSettingsHeader" runat="server" Text="Settings" CssClass="header-info-h1"></asp:Label>
                <asp:Label ID="lblSettingsDescription" runat="server"
                    Text="Manage company settings, locations, and rules." CssClass="header-info-p"></asp:Label>
            </div>
            <div class="branch-select-wrapper">
                <asp:DropDownList ID="ddlBranchSelect" runat="server" CssClass="branch-select" AutoPostBack="true">
                    <asp:ListItem Text="All Branches" Value="All Branches"></asp:ListItem>
                    <asp:ListItem Text="Coimbatore" Value="Coimbatore"></asp:ListItem>
                    <asp:ListItem Text="Chennai" Value="Chennai"></asp:ListItem>
                    <asp:ListItem Text="Hyderabad" Value="Hyderabad"></asp:ListItem>
                    <asp:ListItem Text="Bengaluru" Value="Bengaluru"></asp:ListItem>
                    <asp:ListItem Text="Pune" Value="Pune"></asp:ListItem>
                </asp:DropDownList>
            </div>
        </div>

        <div class="custom-container">
            <div class="section-header">
                <div class="section-title">
                    <div class="title-icon">
                        <asp:Literal ID="litTitleIcon" runat="server" Text="<i class='fas fa-sliders-h'></i>">
                        </asp:Literal>
                    </div>
                    <asp:Label ID="lblSectionTitleText" runat="server" Text="ATTENDANCE HUB CUSTOMIZATION"
                        CssClass="section-title-h2"></asp:Label>
                </div>
                <asp:HyperLink ID="hlClose" runat="server" NavigateUrl="empSettings.aspx" CssClass="btn-close">
                    <asp:Literal ID="litCloseIcon" runat="server" Text="<i class='fas fa-times'></i>"></asp:Literal>
                </asp:HyperLink>
            </div>

            <div class="module-list">
                <div class="module-item">
                    <div class="module-info">
                        <asp:Label ID="lblAttendanceHubTitle" runat="server" Text="Attendance Hub"
                            CssClass="module-item-h3"></asp:Label>
                        <asp:Label ID="lblAttendanceHubDescription" runat="server"
                            Text="Main attendance tracking and overview dashboard." CssClass="module-item-p">
                        </asp:Label>
                    </div>
                    <label class="switch">
                        <input type="checkbox" id="chkAttendanceHub" runat="server" checked="checked" />
                        <span class="slider"></span>
                    </label>
                </div>
                <div class="module-item">
                    <div class="module-info">
                        <asp:Label ID="lblOnDutyLedgerTitle" runat="server" Text="On Duty Ledger"
                            CssClass="module-item-h3"></asp:Label>
                        <asp:Label ID="lblOnDutyLedgerDescription" runat="server"
                            Text="Track employees on duty and their work hours." CssClass="module-item-p"></asp:Label>
                    </div>
                    <label class="switch">
                        <input type="checkbox" id="chkOnDutyLedger" runat="server" checked="checked" />
                        <span class="slider"></span>
                    </label>
                </div>
                <div class="module-item">
                    <div class="module-info">
                        <asp:Label ID="lblLateLedgerTitle" runat="server" Text="Late Ledger" CssClass="module-item-h3">
                        </asp:Label>
                        <asp:Label ID="lblLateLedgerDescription" runat="server"
                            Text="Record and monitor late arrivals to work." CssClass="module-item-p"></asp:Label>
                    </div>
                    <label class="switch">
                        <input type="checkbox" id="chkLateLedger" runat="server" checked="checked" />
                        <span class="slider"></span>
                    </label>
                </div>
                <div class="module-item">
                    <div class="module-info">
                        <asp:Label ID="lblPermissionLedgerTitle" runat="server" Text="Permission Ledger"
                            CssClass="module-item-h3"></asp:Label>
                        <asp:Label ID="lblPermissionLedgerDescription" runat="server"
                            Text="Manage permission requests and approvals." CssClass="module-item-p"></asp:Label>
                    </div>
                    <label class="switch">
                        <input type="checkbox" id="chkPermissionLedger" runat="server" checked="checked" />
                        <span class="slider"></span>
                    </label>
                </div>
                <div class="module-item">
                    <div class="module-info">
                        <asp:Label ID="lblOTLedgerTitle" runat="server" Text="OT Ledger" CssClass="module-item-h3">
                        </asp:Label>
                        <asp:Label ID="lblOTLedgerDescription" runat="server"
                            Text="Track overtime hours and compensation." CssClass="module-item-p"></asp:Label>
                    </div>
                    <label class="switch">
                        <input type="checkbox" id="chkOTLedger" runat="server" checked="checked" />
                        <span class="slider"></span>
                    </label>
                </div>
                <div class="module-item">
                    <div class="module-info">
                        <asp:Label ID="lblLeaveLedgerTitle" runat="server" Text="Leave Ledger"
                            CssClass="module-item-h3"></asp:Label>
                        <asp:Label ID="lblLeaveLedgerDescription" runat="server"
                            Text="Manage leave requests and leave balances." CssClass="module-item-p"></asp:Label>
                    </div>
                    <label class="switch">
                        <input type="checkbox" id="chkLeaveLedger" runat="server" checked="checked" />
                        <span class="slider"></span>
                    </label>
                </div>
                <div class="module-item">
                    <div class="module-info">
                        <asp:Label ID="lblLunchLedgerTitle" runat="server" Text="Lunch Ledger"
                            CssClass="module-item-h3"></asp:Label>
                        <asp:Label ID="lblLunchLedgerDescription" runat="server"
                            Text="Monitor lunch break durations and compliance." CssClass="module-item-p"></asp:Label>
                    </div>
                    <label class="switch">
                        <input type="checkbox" id="chkLunchLedger" runat="server" checked="checked" />
                        <span class="slider"></span>
                    </label>
                </div>
                <div class="module-item">
                    <div class="module-info">
                        <asp:Label ID="lblTimeSheetTitle" runat="server" Text="Time Sheet" CssClass="module-item-h3">
                        </asp:Label>
                        <asp:Label ID="lblTimeSheetDescription" runat="server"
                            Text="Generate detailed time sheet reports." CssClass="module-item-p"></asp:Label>
                    </div>
                    <label class="switch">
                        <input type="checkbox" id="chkTimeSheet" runat="server" checked="checked" />
                        <span class="slider"></span>
                    </label>
                </div>
                <div class="module-item">
                    <div class="module-info">
                        <asp:Label ID="lblMasterReportTitle" runat="server" Text="Master Report"
                            CssClass="module-item-h3"></asp:Label>
                        <asp:Label ID="lblMasterReportDescription" runat="server"
                            Text="Comprehensive attendance and payroll reports." CssClass="module-item-p"></asp:Label>
                    </div>
                    <label class="switch">
                        <input type="checkbox" id="chkMasterReport" runat="server" checked="checked" />
                        <span class="slider"></span>
                    </label>
                </div>
            </div>

            <div class="form-footer">
                <asp:LinkButton ID="btnSaveChanges" runat="server" CssClass="btn-save" OnClick="btnSaveChanges_Click">
                    <asp:Literal ID="litSaveIcon" runat="server" Text="<i class='fas fa-save'></i>"></asp:Literal>
                    Save Changes
                </asp:LinkButton>
            </div>
        </div>
    </asp:Content>