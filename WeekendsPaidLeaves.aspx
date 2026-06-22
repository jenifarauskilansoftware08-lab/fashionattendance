<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="WeekendsPaidLeaves.aspx.vb"
    Inherits="AttendanceHRSoftware.WeekendsPaidLeaves" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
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
            }

            .settings-container {
                background: white;
                border-radius: 24px;
                padding: 32px;
                box-shadow: 0 4px 20px rgba(0, 0, 0, 0.02);
                border: 1px solid #f1f5f9;
                max-width: 1000px;
                margin: 0 auto;
            }

            .section-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 40px;
            }

            .section-title {
                display: flex;
                align-items: center;
                gap: 16px;
            }

            .title-icon {
                width: 44px;
                height: 44px;
                background-color: var(--primary-orange);
                border-radius: 10px;
                display: flex;
                align-items: center;
                justify-content: center;
                color: white;
                font-size: 1.25rem;
            }

            .section-h2 {
                font-size: 1.1rem;
                font-weight: 800;
                color: #334155;
                letter-spacing: 0.05em;
                text-transform: uppercase;
            }

            .btn-close {
                width: 40px;
                height: 40px;
                background-color: #fee2e2;
                color: #ef4444;
                border: none;
                border-radius: 10px;
                display: flex;
                align-items: center;
                justify-content: center;
                cursor: pointer;
                text-decoration: none;
                font-size: 1.1rem;
                transition: all 0.2s;
            }

            .btn-close:hover {
                background-color: #fecaca;
                transform: scale(1.05);
            }

            .rule-section {
                margin-bottom: 32px;
            }

            .rule-label {
                font-size: 0.75rem;
                font-weight: 800;
                color: #475569;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                margin-bottom: 16px;
                display: block;
            }

            .weekly-offs {
                display: grid;
                grid-template-columns: repeat(7, 1fr);
                gap: 12px;
            }

            .day-block {
                background: #f8fafc;
                border: 1.5px solid #f1f5f9;
                padding: 20px 10px;
                border-radius: 12px;
                text-align: center;
                font-size: 0.9rem;
                font-weight: 600;
                color: #1e293b;
                cursor: pointer;
                transition: all 0.2s;
                text-decoration: none;
            }

            .day-block.active {
                background: white;
                border-color: var(--primary-orange);
                color: var(--primary-orange);
                box-shadow: 0 4px 12px rgba(217, 119, 6, 0.05);
            }

            .day-block:hover:not(.active) {
                border-color: var(--border-color);
                background: white;
            }

            .quota-grid {
                display: grid;
                grid-template-columns: repeat(6, 1fr);
                gap: 16px;
            }

            .month-group {
                display: flex;
                flex-direction: column;
                gap: 8px;
                text-align: center;
            }

            .month-label {
                font-size: 0.7rem;
                font-weight: 800;
                color: #64748b;
                text-transform: uppercase;
            }

            .quota-input,
            .rules-input {
                width: 100%;
                padding: 16px 10px;
                border-radius: 12px;
                border: 1.5px solid #f1f5f9;
                background-color: white;
                color: #1e293b;
                font-size: 0.95rem;
                font-weight: 600;
                text-align: center;
                outline: none;
                transition: all 0.2s;
            }

            .quota-input:focus,
            .rules-input:focus {
                border-color: var(--primary-orange);
                background-color: #fff9f5;
            }

            .form-footer {
                margin-top: 40px;
            }

            .btn-save {
                width: 100%;
                background-color: var(--primary-orange);
                color: white;
                border: none;
                padding: 18px;
                border-radius: 12px;
                font-weight: 700;
                font-size: 1rem;
                cursor: pointer;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 10px;
                box-shadow: 0 4px 12px rgba(217, 119, 6, 0.2);
                transition: all 0.2s;
                text-decoration: none;
            }

            .btn-save:hover {
                background-color: #b45309;
                transform: translateY(-2px);
                box-shadow: 0 6px 15px rgba(217, 119, 6, 0.3);
            }

            .rules-grid {
                display: grid;
                grid-template-columns: repeat(7, 1fr);
                gap: 16px;
                align-items: flex-end;
            }

            .btn-mini-add {
                background: #c25e1d;
                /* Solid orange color from user's 2nd image */
                color: white !important;
                border-radius: 10px;
                padding: 8px 16px;
                text-align: center;
                font-weight: 700;
                text-decoration: none;
                transition: all 0.2s;
                height: 40px;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                gap: 6px;
                box-sizing: border-box;
                font-size: 0.8rem;
                margin-bottom: 6px;
                border: none;
                cursor: pointer;
            }

            .btn-mini-add:hover {
                background: #a34e18;
                transform: translateY(-1px);
            }

            /* Rules Table */
            .rules-table-container {
                margin-top: 20px;
                border: 1.5px solid #f1f5f9;
                border-radius: 16px;
                overflow: hidden;
            }

            .rules-table {
                width: 100%;
                border-collapse: collapse;
                font-size: 0.85rem;
            }

            .rules-table th {
                background: #f8fafc;
                padding: 12px 15px;
                text-align: left;
                font-weight: 800;
                color: #64748b;
                text-transform: uppercase;
                border-bottom: 1.5px solid #f1f5f9;
            }

            .rules-table td {
                padding: 12px 15px;
                border-bottom: 1px solid #f8fafc;
                color: #334155;
                font-weight: 600;
            }

            .btn-table-view {
                color: var(--primary-teal);
                cursor: pointer;
                font-size: 0.95rem;
                margin-right: 12px;
                transition: all 0.2s;
            }

            .btn-table-edit {
                color: var(--primary-orange);
                cursor: pointer;
                font-size: 0.95rem;
                transition: all 0.2s;
            }

            .btn-table-view:hover,
            .btn-table-edit:hover {
                transform: scale(1.2);
            }

            /* Modal Styling */
            .modal-overlay {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(15, 23, 42, 0.6);
                backdrop-filter: blur(4px);
                z-index: 1000;
                display: flex;
                align-items: center;
                justify-content: center;
                opacity: 0;
                visibility: hidden;
                transition: all 0.3s ease;
            }

            .modal-overlay.show {
                opacity: 1;
                visibility: visible;
            }

            .modal-content {
                background: white;
                width: 95%;
                max-width: 550px;
                border-radius: 24px;
                padding: 32px;
                box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
                transform: scale(0.9);
                transition: all 0.3s ease;
                box-sizing: border-box;
                overflow: hidden;
            }

            .modal-overlay.show .modal-content {
                transform: scale(1);
            }

            .modal-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 24px;
                box-sizing: border-box;
            }

            .modal-title {
                font-size: 1.25rem;
                font-weight: 800;
                color: var(--text-dark);
            }

            .modal-grid {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 20px;
                margin-bottom: 30px;
                box-sizing: border-box;
            }

            .modal-field {
                display: flex;
                flex-direction: column;
                gap: 8px;
                box-sizing: border-box;
                width: 100%;
            }

            .modal-label {
                font-size: 0.7rem;
                font-weight: 800;
                color: var(--text-muted);
                text-transform: uppercase;
            }

            .modal-value {
                width: 100%;
                box-sizing: border-box;
                font-size: 1rem;
                font-weight: 600;
                color: var(--text-dark);
                padding: 12px 16px;
                background: #f8fafc;
                border-radius: 12px;
                border: 1.5px solid #f1f5f9;
                height: 50px;
                outline: none;
                transition: all 0.2s;
            }

            select.modal-value {
                appearance: auto;
                /* Revert to auto to show arrow, or use custom arrow */
                cursor: pointer;
            }

            .modal-value:focus {
                border-color: var(--primary-orange);
                background: white;
                box-shadow: 0 0 0 4px rgba(217, 119, 6, 0.1);
            }

            .modal-footer {
                display: flex;
                gap: 12px;
                justify-content: flex-end;
            }

            .btn-modal-close {
                padding: 12px 24px;
                background: #f1f5f9;
                color: #475569;
                border-radius: 12px;
                font-weight: 700;
                text-decoration: none;
                transition: all 0.2s;
            }

            .btn-modal-save {
                padding: 12px 24px;
                background: var(--primary-orange);
                color: white !important;
                border-radius: 12px;
                font-weight: 700;
                text-decoration: none;
                transition: all 0.2s;
                border: none;
                box-shadow: 0 4px 12px rgba(217, 119, 6, 0.2);
            }

            .btn-modal-save:hover {
                background: #b45309;
                transform: translateY(-2px);
            }

            .rules-input {
                width: 100%;
                padding: 16px 10px;
                border-radius: 12px;
                border: 1.5px solid #f1f5f9;
                background-color: white;
                color: #1e293b;
                font-size: 0.95rem;
                font-weight: 600;
                text-align: center;
                outline: none;
                transition: all 0.2s;
                appearance: none;
                box-sizing: border-box;
                height: 53px;
            }

            .rules-input:focus {
                border-color: var(--primary-orange);
                background-color: #fff9f5;
            }

            @media (max-width: 1400px) {
                .rules-grid {
                    grid-template-columns: repeat(7, 1fr);
                }
            }

            @media (max-width: 1200px) {
                .rules-grid {
                    grid-template-columns: repeat(3, 1fr);
                }
            }

            @media (max-width: 1024px) {
                .quota-grid {
                    grid-template-columns: repeat(4, 1fr);
                }

                .rules-grid {
                    grid-template-columns: repeat(2, 1fr);
                }
            }

            @media (max-width: 768px) {
                .weekly-offs {
                    grid-template-columns: repeat(4, 1fr);
                }

                .quota-grid {
                    grid-template-columns: repeat(3, 1fr);
                }

                .rules-grid {
                    grid-template-columns: 1fr;
                }
            }
        </style>
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div style="padding: 20px;">
            <div class="settings-container">
                <div class="section-header">
                    <div class="section-title">
                        <div class="title-icon"><i class="fas fa-calendar-alt"></i></div>
                        <asp:Label ID="lblSectionTitle" runat="server" Text="Attendance leave rules"
                            CssClass="section-h2"></asp:Label>
                    </div>
                    <asp:LinkButton ID="btnClose" runat="server" CssClass="btn-close" OnClick="btnClose_Click"><i
                            class="fas fa-times"></i></asp:LinkButton>
                </div>
                <div class="rule-section">
                    <asp:Label ID="lblWeeklyOffsRule" runat="server" Text="COMPANY WEEKLY OFFS" CssClass="rule-label">
                    </asp:Label>
                    <div class="weekly-offs">
                        <asp:LinkButton ID="lnkDaySun" runat="server" Text="Sun" CssClass="day-block active"
                            OnClick="DayLinkButton_Click"></asp:LinkButton>
                        <asp:LinkButton ID="lnkDayMon" runat="server" Text="Mon" CssClass="day-block"
                            OnClick="DayLinkButton_Click"></asp:LinkButton>
                        <asp:LinkButton ID="lnkDayTue" runat="server" Text="Tue" CssClass="day-block"
                            OnClick="DayLinkButton_Click"></asp:LinkButton>
                        <asp:LinkButton ID="lnkDayWed" runat="server" Text="Wed" CssClass="day-block"
                            OnClick="DayLinkButton_Click"></asp:LinkButton>
                        <asp:LinkButton ID="lnkDayThu" runat="server" Text="Thu" CssClass="day-block"
                            OnClick="DayLinkButton_Click"></asp:LinkButton>
                        <asp:LinkButton ID="lnkDayFri" runat="server" Text="Fri" CssClass="day-block"
                            OnClick="DayLinkButton_Click"></asp:LinkButton>
                        <asp:LinkButton ID="lnkDaySat" runat="server" Text="Sat" CssClass="day-block"
                            OnClick="DayLinkButton_Click"></asp:LinkButton>
                    </div>
                </div>
                <div class="rule-section">
                    <asp:Label ID="lblMonthlyQuotaRule" runat="server" Text="MONTHLY PAID LEAVE QUOTA"
                        CssClass="rule-label"></asp:Label>
                    <div class="quota-grid">
                        <div class="month-group">
                            <asp:Label ID="lblMonthJan" runat="server" Text="JAN" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaJan" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMonthFeb" runat="server" Text="FEB" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaFeb" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMonthMar" runat="server" Text="MAR" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaMar" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMonthApr" runat="server" Text="APR" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaApr" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMonthMay" runat="server" Text="MAY" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaMay" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMonthJun" runat="server" Text="JUN" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaJun" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMonthJul" runat="server" Text="JUL" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaJul" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMonthAug" runat="server" Text="AUG" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaAug" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMonthSep" runat="server" Text="SEP" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaSep" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMonthOct" runat="server" Text="OCT" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaOct" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMonthNov" runat="server" Text="NOV" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaNov" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMonthDec" runat="server" Text="DEC" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtQuotaDec" runat="server" Text="1" CssClass="quota-input">
                            </asp:TextBox>
                        </div>
                    </div>
                </div>
                <div class="rule-section" style="margin-top: 40px;">
                    <asp:Label ID="lblLateEntryHeader" runat="server" Text="LATE ENTRY SETTING" CssClass="rule-label">
                    </asp:Label>
                    <div class="rules-grid">
                        <div class="month-group">
                            <asp:Label ID="lblDept" runat="server" Text="DEPARTMENT" CssClass="month-label"></asp:Label>
                            <asp:DropDownList ID="ddlDept" runat="server" CssClass="rules-input" AutoPostBack="true"
                                OnSelectedIndexChanged="ddlDept_SelectedIndexChanged">
                                <asp:ListItem Text="Select Department" Value=""></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblDesignation" runat="server" Text="DESIGNATION" CssClass="month-label">
                            </asp:Label>
                            <asp:DropDownList ID="ddlDesignation" runat="server" CssClass="rules-input">
                                <asp:ListItem Text="Select Designation" Value=""></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblGraceTime" runat="server" Text="Grace Time" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtGraceTime" runat="server" CssClass="rules-input" Placeholder="0">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblEarlyExit" runat="server" Text="EARLY EXIT GRACE (MINUTE)"
                                CssClass="month-label"></asp:Label>
                            <asp:TextBox ID="txtEarlyExitGrace" runat="server" CssClass="rules-input" Placeholder="0">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblMaxLateDays" runat="server" Text="MAX LATE DAYS(PER MONTH)"
                                CssClass="month-label"></asp:Label>
                            <asp:TextBox ID="txtMaxLateDays" runat="server" CssClass="rules-input" Placeholder="0">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblDeductType" runat="server" Text="DEDUCTION TYPE" CssClass="month-label">
                            </asp:Label>
                            <asp:DropDownList ID="ddlLateDeductType" runat="server" CssClass="rules-input">
                                <asp:ListItem Text="Per Minute" Value="Minute"></asp:ListItem>
                                <asp:ListItem Text="Per Hour" Value="Hour"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="month-group">
                            <asp:LinkButton ID="btnAddLateEntry" runat="server" CssClass="btn-mini-add"
                                OnClick="btnAddLateEntry_Click">
                                <i class="fas fa-plus"></i> ADD
                            </asp:LinkButton>
                        </div>
                    </div>

                    <div class="rules-table-container">
                        <table class="rules-table">
                            <thead>
                                <tr>
                                    <th>Dept</th>
                                    <th>Designation</th>
                                    <th>Grace</th>
                                    <th>Early Exit</th>
                                    <th>Max Late</th>
                                    <th>Deduct By</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater ID="rptLateRules" runat="server" OnItemCommand="rptLateRules_ItemCommand">
                                    <ItemTemplate>
                                        <tr>
                                            <td>
                                                <%# Eval("Dept") %>
                                            </td>
                                            <td>
                                                <%# Eval("Designation") %>
                                            </td>
                                            <td>
                                                <%# Eval("GraceTime") %>
                                            </td>
                                            <td>
                                                <%# Eval("EarlyExitGrace") %>
                                            </td>
                                            <td>
                                                <%# Eval("MaxLateDays") %>
                                            </td>
                                            <td>
                                                <%# Eval("DeductType") %>
                                            </td>
                                            <td>
                                                <asp:LinkButton ID="btnView" runat="server" CommandName="View"
                                                    CommandArgument='<%# Container.ItemIndex %>'
                                                    CssClass="btn-table-view">
                                                    <i class="fas fa-eye"></i>
                                                </asp:LinkButton>
                                                <asp:LinkButton ID="btnEdit" runat="server" CommandName="Edit"
                                                    CommandArgument='<%# Container.ItemIndex %>'
                                                    CssClass="btn-table-edit">
                                                    <i class="fas fa-pencil-alt"></i>
                                                </asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="rule-section" style="margin-top: 40px;">
                    <asp:Label ID="lblPermissionHeader" runat="server" Text="PERMISSION SETTING" CssClass="rule-label">
                    </asp:Label>
                    <div class="rules-grid">
                        <div class="month-group">
                            <asp:Label ID="lblPermDept" runat="server" Text="DEPARTMENT" CssClass="month-label">
                            </asp:Label>
                            <asp:DropDownList ID="ddlPermDept" runat="server" CssClass="rules-input" AutoPostBack="true"
                                OnSelectedIndexChanged="ddlPermDept_SelectedIndexChanged">
                                <asp:ListItem Text="Select Department" Value=""></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblPermDesignation" runat="server" Text="DESIGNATION" CssClass="month-label">
                            </asp:Label>
                            <asp:DropDownList ID="ddlPermDesignation" runat="server" CssClass="rules-input">
                                <asp:ListItem Text="Select Designation" Value=""></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblPermGraceTime" runat="server" Text="Grace Time" CssClass="month-label">
                            </asp:Label>
                            <asp:TextBox ID="txtPermGraceTime" runat="server" CssClass="rules-input" Placeholder="0">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblPermEarlyExit" runat="server" Text="EARLY EXIT GRACE (MINUTE)"
                                CssClass="month-label"></asp:Label>
                            <asp:TextBox ID="txtPermEarlyExitGrace" runat="server" CssClass="rules-input"
                                Placeholder="0">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblPermMaxLateDays" runat="server" Text="MAX LATE DAYS(PER MONTH)"
                                CssClass="month-label"></asp:Label>
                            <asp:TextBox ID="txtPermMaxLateDays" runat="server" CssClass="rules-input" Placeholder="0">
                            </asp:TextBox>
                        </div>
                        <div class="month-group">
                            <asp:Label ID="lblPermDeductType" runat="server" Text="DEDUCTION TYPE"
                                CssClass="month-label"></asp:Label>
                            <asp:DropDownList ID="ddlPermDeductType" runat="server" CssClass="rules-input">
                                <asp:ListItem Text="Per Minute" Value="Minute"></asp:ListItem>
                                <asp:ListItem Text="Per Hour" Value="Hour"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="month-group">
                            <asp:LinkButton ID="btnAddPermEntry" runat="server" CssClass="btn-mini-add"
                                OnClick="btnAddPermEntry_Click">
                                <i class="fas fa-plus"></i> ADD
                            </asp:LinkButton>
                        </div>
                    </div>

                    <div class="rules-table-container">
                        <table class="rules-table">
                            <thead>
                                <tr>
                                    <th>Dept</th>
                                    <th>Designation</th>
                                    <th>Grace</th>
                                    <th>Early Exit</th>
                                    <th>Max Late</th>
                                    <th>Deduct By</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater ID="rptPermRules" runat="server" OnItemCommand="rptPermRules_ItemCommand">
                                    <ItemTemplate>
                                        <tr>
                                            <td>
                                                <%# Eval("Dept") %>
                                            </td>
                                            <td>
                                                <%# Eval("Designation") %>
                                            </td>
                                            <td>
                                                <%# Eval("GraceTime") %>
                                            </td>
                                            <td>
                                                <%# Eval("EarlyExitGrace") %>
                                            </td>
                                            <td>
                                                <%# Eval("MaxLateDays") %>
                                            </td>
                                            <td>
                                                <%# Eval("DeductType") %>
                                            </td>
                                            <td>
                                                <asp:LinkButton ID="btnView" runat="server" CommandName="View"
                                                    CommandArgument='<%# Container.ItemIndex %>'
                                                    CssClass="btn-table-view">
                                                    <i class="fas fa-eye"></i>
                                                </asp:LinkButton>
                                                <asp:LinkButton ID="btnEdit" runat="server" CommandName="Edit"
                                                    CommandArgument='<%# Container.ItemIndex %>'
                                                    CssClass="btn-table-edit">
                                                    <i class="fas fa-pencil-alt"></i>
                                                </asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="form-footer">
                    <asp:LinkButton ID="btnSaveSettings" runat="server" CssClass="btn-save"
                        OnClick="btnSaveSettings_Click">
                        <i class="fas fa-save"></i> Save Settings
                    </asp:LinkButton>
                </div>
            </div>
        </div>

        <asp:Panel ID="pnlRuleModalOverlay" runat="server" CssClass="modal-overlay" Visible="false">
            <div class="modal-content">
                <div class="modal-header">
                    <asp:Label ID="lblModalTitle" runat="server" Text="Rule Details" CssClass="modal-title"></asp:Label>
                    <asp:LinkButton ID="btnModalCloseTop" runat="server" OnClick="btnCloseModal_Click"
                        style="color: #64748b; font-size: 1.2rem; text-decoration: none;">
                        <i class="fas fa-times"></i>
                    </asp:LinkButton>
                </div>
                <asp:HiddenField ID="hfActiveRuleIndex" runat="server" />
                <asp:HiddenField ID="hfActiveRuleType" runat="server" />
                <asp:HiddenField ID="hfIsModalOpen" runat="server" Value="false" />
                <asp:HiddenField ID="hfModalMode" runat="server" />

                <div class="modal-grid">
                    <div class="modal-field">
                        <asp:Label ID="lblModalDeptLabel" runat="server" Text="Department" CssClass="modal-label">
                        </asp:Label>
                        <asp:DropDownList ID="ddlModalDept" runat="server" CssClass="modal-value" AutoPostBack="true"
                            OnSelectedIndexChanged="ddlModalDept_SelectedIndexChanged"></asp:DropDownList>
                        <asp:Label ID="lblModalDeptValue" runat="server" CssClass="modal-value" Visible="false">
                        </asp:Label>
                    </div>
                    <div class="modal-field">
                        <asp:Label ID="lblModalDesigLabel" runat="server" Text="Designation" CssClass="modal-label">
                        </asp:Label>
                        <asp:DropDownList ID="ddlModalDesig" runat="server" CssClass="modal-value"></asp:DropDownList>
                        <asp:Label ID="lblModalDesigValue" runat="server" CssClass="modal-value" Visible="false">
                        </asp:Label>
                    </div>
                    <div class="modal-field">
                        <asp:Label ID="lblModalGraceLabel" runat="server" Text="Grace Time" CssClass="modal-label">
                        </asp:Label>
                        <asp:TextBox ID="txtModalGrace" runat="server" CssClass="modal-value"></asp:TextBox>
                        <asp:Label ID="lblModalGraceValue" runat="server" CssClass="modal-value" Visible="false">
                        </asp:Label>
                    </div>
                    <div class="modal-field">
                        <asp:Label ID="lblModalEarlyLabel" runat="server" Text="Early Exit Grace"
                            CssClass="modal-label">
                        </asp:Label>
                        <asp:TextBox ID="txtModalEarly" runat="server" CssClass="modal-value"></asp:TextBox>
                        <asp:Label ID="lblModalEarlyValue" runat="server" CssClass="modal-value" Visible="false">
                        </asp:Label>
                    </div>
                    <div class="modal-field">
                        <asp:Label ID="lblModalMaxLabel" runat="server" Text="Max Late Days" CssClass="modal-label">
                        </asp:Label>
                        <asp:TextBox ID="txtModalMax" runat="server" CssClass="modal-value"></asp:TextBox>
                        <asp:Label ID="lblModalMaxValue" runat="server" CssClass="modal-value" Visible="false">
                        </asp:Label>
                    </div>
                    <div class="modal-field">
                        <asp:Label ID="lblModalDeductLabel" runat="server" Text="Deduction Type" CssClass="modal-label">
                        </asp:Label>
                        <asp:DropDownList ID="ddlModalDeduct" runat="server" CssClass="modal-value">
                            <asp:ListItem Text="Per Minute" Value="Minute"></asp:ListItem>
                            <asp:ListItem Text="Per Hour" Value="Hour"></asp:ListItem>
                        </asp:DropDownList>
                        <asp:Label ID="lblModalDeductValue" runat="server" CssClass="modal-value" Visible="false">
                        </asp:Label>
                    </div>
                </div>

                <div class="modal-footer">
                    <asp:LinkButton ID="btnModalClose" runat="server" Text="Cancel" CssClass="btn-modal-close"
                        OnClick="btnCloseModal_Click"></asp:LinkButton>
                    <asp:LinkButton ID="btnUpdateRule" runat="server" Text="Save Changes" CssClass="btn-modal-save"
                        OnClick="btnUpdateRule_Click"></asp:LinkButton>
                </div>
            </div>
        </asp:Panel>
    </asp:Content>