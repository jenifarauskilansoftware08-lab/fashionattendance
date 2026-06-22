<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="empHolidays.aspx.vb" Inherits="AttendanceHRSoftware.empHolidays"
    MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/Holidays.css">
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container">
            <div class="page-header-section">
                <div class="header-content">
                    <asp:Label ID="lblPageHeader" runat="server" Text="Company Holidays" CssClass="header-content-h1">
                    </asp:Label>
                </div>
            </div>

            <div class="list-header">
                <span>Date</span>
                <span>Holiday Name</span>
                <span style="text-align: center;">Days</span>
                <span style="text-align: right;">Type</span>
            </div>

            <div class="holidays-list">
                <asp:Repeater ID="rptHolidays" runat="server">
                    <ItemTemplate>
                        <div class="holiday-card">
                            <div data-label="Date" class="hol-cell">
                                <asp:Label ID="lblHolidayDate" runat="server" CssClass="holiday-date" Text='<%# Eval("DisplayDate") %>'></asp:Label>
                            </div>
                            <div data-label="Holiday Name" class="hol-cell">
                                <asp:Label ID="lblHolidayName" runat="server" CssClass="holiday-name" Text='<%# Eval("Name") %>'></asp:Label>
                            </div>
                            <div data-label="Days" class="hol-cell cell-center">
                                <asp:Label ID="lblHolidayDays" runat="server" CssClass="holiday-days" Text='<%# Eval("DaysText") %>'></asp:Label>
                            </div>
                            <div data-label="Type" class="hol-cell cell-right">
                                <div class="paid-badge" style='<%# GetPaidDisplayStyle(Container.DataItem) %>'>Paid</div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

        <asp:Panel ID="pnlAddHolidayModal" runat="server" CssClass="modal-overlay">
            <div class="modal-card">
                <div class="modal-header">
                    <asp:Label ID="lblModalHeader" runat="server" Text="Add New Holiday"></asp:Label>
                    <asp:LinkButton ID="btnModalClose" runat="server" CssClass="btn-close"
                        OnClientClick="toggleModal(false); return false;">
                        <i class="fas fa-times"></i>
                    </asp:LinkButton>
                </div>
                <div class="modal-body">
                    <div class="form-group">
                        <label class="form-label">Holiday Name</label>
                        <asp:TextBox ID="txtHolidayName" runat="server" CssClass="form-input"
                            placeholder="e.g., Diwali"></asp:TextBox>
                    </div>
                    <div class="date-row">
                        <div class="form-group">
                            <label class="form-label">From Date</label>
                            <div class="date-input-wrapper">
                                <asp:TextBox ID="txtFromDate" runat="server" CssClass="form-input" TextMode="Date">
                                </asp:TextBox>
                                <i class="fas fa-calendar-alt"></i>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="form-label">To Date</label>
                            <div class="date-input-wrapper">
                                <asp:TextBox ID="txtToDate" runat="server" CssClass="form-input" TextMode="Date">
                                </asp:TextBox>
                                <i class="fas fa-calendar-alt"></i>
                            </div>
                        </div>
                    </div>
                    <label class="paid-toggle">
                        <input type="checkbox" id="clientIsPaid"
                            onchange="document.getElementById('<%= hfIsPaid.ClientID %>').value = this.checked.toString();">
                        <div class="custom-checkbox"><i class="fas fa-check"></i></div>
                        <span class="toggle-text">This is a paid holiday</span>
                    </label>
                    <asp:HiddenField ID="hfIsPaid" runat="server" Value="true" />
                </div>
                <div class="modal-footer">
                    <asp:LinkButton ID="btnCancelModal" runat="server" Text="Cancel" CssClass="btn-cancel"
                        OnClientClick="toggleModal(false); return false;"></asp:LinkButton>
                    <asp:LinkButton ID="btnSaveHoliday" runat="server" CssClass="btn-save"
                        OnClick="btnSaveHoliday_Click">
                        <i class="fas fa-check"></i> Save Holiday
                    </asp:LinkButton>
                </div>
            </div>
        </asp:Panel>

        <script type="text/javascript">
            function toggleModal(show) {
                var modal = document.getElementById('<%= pnlAddHolidayModal.ClientID %>');
                if (show) { modal.classList.add('active'); } else { modal.classList.remove('active'); }
            }
            window.onclick = function (event) {
                var modal = document.getElementById('<%= pnlAddHolidayModal.ClientID %>');
                if (event.target == modal) { toggleModal(false); }
            };
            document.addEventListener('DOMContentLoaded', function () {
                var hfIsPaid = document.getElementById('<%= hfIsPaid.ClientID %>');
                var clientIsPaid = document.getElementById('clientIsPaid');
                if (clientIsPaid && hfIsPaid) { clientIsPaid.checked = (hfIsPaid.value === 'true'); }
            });
        </script>
    </asp:Content>