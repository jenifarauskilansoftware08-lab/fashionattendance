<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="BranchManagement.aspx.vb"
    Inherits="AttendanceHRSoftware.BranchManagement" MasterPageFile="~/Site.Master" %>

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
                <div style="display: flex; gap: 12px; align-items: center;">
                    <asp:HyperLink ID="hlRegisterNewBranch" runat="server" NavigateUrl="RegisterNewBranch.aspx"
                        CssClass="add-btn"
                        style="background-color: var(--primary-orange); color: white; padding: 10px 20px; border-radius: 10px; text-decoration: none; font-weight: 700; font-size: 0.9rem; display: flex; align-items: center; gap: 8px;">
                        <i class="fas fa-plus"></i> Register New Branch
                    </asp:HyperLink>
                    <asp:HyperLink ID="hlClose" NavigateUrl="Settings.aspx" CssClass="btn-close" runat="server">
                        <i class="fas fa-times"></i>
                    </asp:HyperLink>
                </div>
            </div>

            <asp:Panel ID="pnlBranchList" runat="server" CssClass="branch-list">
                <table class="management-table">
                    <thead>
                        <tr>
                            <th>BRANCH &amp; ADDRESS</th>
                            <th>TAX DETAILS</th>
                            <th>MANAGER &amp; BANK</th>
                            <th>SHIFT</th>
                            <th style="text-align: right;">ACTIONS</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptBranches" runat="server" OnItemCommand="rptBranches_ItemCommand">
                            <ItemTemplate>
                                <tr class="branch-row">
                                    <td class="branch-info-cell">
                                        <div class="branch-main-info">
                                            <h3>
                                                <%# Eval("BranchName") %>
                                            </h3>
                                            <p>
                                                <%# Eval("AddressLine") %>, <%# Eval("City") %>, <%# Eval("State") %> -
                                                            <%# Eval("Pincode") %>
                                            </p>
                                        </div>
                                    </td>
                                    <td class="branch-tax-cell">
                                        <div class="branch-tax">
                                            <h4>GST NO</h4>
                                            <p>
                                                <%# If(IsDBNull(Eval("GstNo")) OrElse
                                                    String.IsNullOrEmpty(Eval("GstNo").ToString()), "N/A" ,
                                                    Eval("GstNo")) %>
                                            </p>
                                            <h4>PAN NO</h4>
                                            <p>
                                                <%# If(IsDBNull(Eval("PanNo")) OrElse
                                                    String.IsNullOrEmpty(Eval("PanNo").ToString()), "N/A" ,
                                                    Eval("PanNo")) %>
                                            </p>
                                        </div>
                                    </td>
                                    <td class="branch-manager-cell">
                                        <div class="branch-manager">
                                            <h4>Branch Manager</h4>
                                            <p style="color: var(--primary-orange);">
                                                <%# If(IsDBNull(Eval("BranchManager")) OrElse
                                                    String.IsNullOrEmpty(Eval("BranchManager").ToString()), "N/A" ,
                                                    Eval("BranchManager")) %>
                                            </p>
                                            <div
                                                style="margin-top: 8px; border-top: 1px solid rgba(255,255,255,0.1); padding-top: 8px;">
                                                <h4
                                                    style="font-size: 0.75rem; color: var(--text-muted); text-transform: uppercase;">
                                                    Bank Details</h4>
                                                <p style="font-size: 0.85rem; color: #fff;">
                                                    <%# If(IsDBNull(Eval("BankName")) OrElse
                                                        String.IsNullOrEmpty(Eval("BankName").ToString()), "N/A" ,
                                                        Eval("BankName")) %>
                                                </p>
                                            </div>
                                        </div>
                                    </td>
                                    <td class="branch-shift-cell">
                                        <div class="branch-shift">
                                            <span class="branch-shift-text">
                                                <%# Eval("ShiftsText") %>
                                            </span>
                                        </div>
                                    </td>
                                    <td class="branch-actions-cell" style="text-align: right;">
                                        <div class="branch-actions">
                                            <asp:LinkButton ID="btnEditBranch" runat="server"
                                                CssClass="btn-action btn-edit" ToolTip="Edit" CommandName="EditBranch"
                                                CommandArgument='<%# Eval("BranchName") %>'>
                                                <i class="fas fa-edit"></i>
                                            </asp:LinkButton>
                                            <asp:LinkButton ID="btnDeleteBranch" runat="server"
                                                CssClass="btn-action btn-delete" ToolTip="Delete"
                                                CommandName="DeleteBranch" CommandArgument='<%# Eval("BranchId") %>'>
                                                <i class="fas fa-trash-alt"></i>
                                            </asp:LinkButton>
                                        </div>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </asp:Panel>
        </asp:Panel>
    </asp:Content>