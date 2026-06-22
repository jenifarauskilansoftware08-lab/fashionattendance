<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empLunchLedger.aspx.vb"
    Inherits="AttendanceHRSoftware.empLunchLedger" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/LunchLedger.css">
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container-fluid py-4">
            <div class="page-header-section">
                <div class="header-title" style="display:flex; align-items:center;">
                    <a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background='#e2e8f0';" onmouseout="this.style.background='#f1f5f9';"><i class="fas fa-arrow-left"></i></a>
                    <h1>Lunch Ledger</h1>
                </div>
                <div class="nav-controls">
                    <asp:LinkButton ID="prevButton" runat="server" CssClass="nav-btn" OnClick="PrevButton_Click"
                        EnableViewState="false">
                        <i class="fas fa-chevron-left"></i>
                    </asp:LinkButton>
                    <asp:Label ID="periodDisplayLabel" runat="server" CssClass="period-display" EnableViewState="false">
                    </asp:Label>
                    <asp:LinkButton ID="nextButton" runat="server" CssClass="nav-btn" OnClick="NextButton_Click"
                        EnableViewState="false">
                        <i class="fas fa-chevron-right"></i>
                    </asp:LinkButton>
                </div>
            </div>

            <div class="ledger-container">
                <div class="table-wrapper">
                    <table id="ledgerTable">
                        <thead>
                            <tr>
                                <th class="employee-header">EMPLOYEE</th>
                                <asp:Repeater ID="dayHeaderRepeater" runat="server">
                                    <ItemTemplate>
                                        <th class="day-col <%# Eval(" CssClass") %>" data-day="<%# Eval("DayNumber") %>
                                                ">
                                                <span>
                                                    <%# Eval("DayName") %>
                                                </span><span>
                                                    <%# Eval("DayNumber") %>
                                                </span>
                                        </th>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="employeeRepeater" runat="server"
                                OnItemDataBound="EmployeeRepeater_ItemDataBound">
                                <ItemTemplate>
                                    <tr data-emp="<%# Eval(" Name") %>">
                                        <td>
                                            <div class="employee-profile">
                                                <div class="avatar-box <%# Eval(" AvatarCssClass") %>"><%#
                                                        Eval("AvatarInitials") %>
                                                </div>
                                                <div class="employee-info">
                                                    <span class="employee-name">
                                                        <%# Eval("Name") %>
                                                    </span>
                                                    <span class="employee-role">
                                                        <%# Eval("Role") %>
                                                    </span>
                                                </div>
                                            </div>
                                        </td>
                                        <asp:Repeater ID="employeeDayRepeater" runat="server">
                                            <ItemTemplate>
                                                <td class="<%# Eval(" CssClass") %>">
                                                    <div class="status-cell-container">
                                                        <asp:Panel ID="statusPillPanel" runat="server"
                                                            CssClass='<%# "status-pill " & If(Convert.ToBoolean(Eval("IsLunchTaken")), "taken", "") %>'
                                                            onclick='<%# GetModalOnClick(Eval("EmployeeName"), Eval("FullDate")) %>'>
                                                        </asp:Panel>
                                                    </div>
                                                </td>
                                            </ItemTemplate>
                                        </asp:Repeater>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <asp:HiddenField ID="hdnActiveEmpName" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="hdnActiveDateStr" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="hdnActivePillClientId" runat="server" ClientIDMode="Static" />

        <asp:Panel ID="lunchModalPanel" runat="server" CssClass="modal-overlay">
            <div class="modal-content">
                <div class="modal-header">
                    <h3>Record Lunch Status</h3>
                    <asp:Label ID="modalSubtitleLabel" runat="server" Text="For [Employee Name] on [Date]"></asp:Label>
                </div>
                <span class="section-label">Time</span>
                <div class="time-inputs">
                    <div class="input-group">
                        <label for="startTimeTextBox">Start Time</label>
                        <div class="time-field">
                            <asp:TextBox ID="startTimeTextBox" runat="server" TextMode="Time"
                                CssClass="time-field-input" ClientIDMode="Static" Text="12:00"></asp:TextBox>
                        </div>
                    </div>
                    <div class="input-group">
                        <label for="endTimeTextBox">End Time</label>
                        <div class="time-field">
                            <asp:TextBox ID="endTimeTextBox" runat="server" TextMode="Time" CssClass="time-field-input"
                                ClientIDMode="Static" Text="13:00"></asp:TextBox>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <asp:Button ID="cancelButton" runat="server" Text="Cancel" CssClass="btn-cancel"
                        OnClientClick="closeModal(); return false;"></asp:Button>
                    <asp:Button ID="saveButton" runat="server" Text="Save" CssClass="btn-save"
                        OnClick="SaveButton_Click"></asp:Button>
                </div>
            </div>
        </asp:Panel>

        <script type="text/javascript">
            function openModal(pillClientId, empName, dateStr) {
                document.getElementById('hdnActiveEmpName').value = empName;
                document.getElementById('hdnActiveDateStr').value = dateStr;
                document.getElementById('hdnActivePillClientId').value = pillClientId;
                document.getElementById('<%= modalSubtitleLabel.ClientID %>').textContent = 'For ' + empName + ' on ' + dateStr;
                document.getElementById('<%= lunchModalPanel.ClientID %>').classList.add('active');
            }
            function closeModal() {
                document.getElementById('<%= lunchModalPanel.ClientID %>').classList.remove('active');
            }
            document.addEventListener('DOMContentLoaded', function () {
                var panel = document.getElementById('<%= lunchModalPanel.ClientID %>');
                if (panel) {
                    panel.addEventListener('click', function (e) {
                        if (e.target === panel) closeModal();
                    });
                }
            });
        </script>
    </asp:Content>