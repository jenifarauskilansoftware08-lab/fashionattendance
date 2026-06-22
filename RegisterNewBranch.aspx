<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="RegisterNewBranch.aspx.vb"
    Inherits="AttendanceHRSoftware.RegisterNewBranch" MasterPageFile="~/Site.Master" %>

    <asp:Content ContentPlaceHolderID="head" runat="server">
        <link rel="stylesheet" href="Content/RegisterNewBranch.css?v=1.1">
    </asp:Content>

    <asp:Content ContentPlaceHolderID="MainContent" runat="server">
        <div class="container">
            <div class="page-header-section">
                <div class="header-info">
                    <asp:Label ID="lblSettingsHeader" runat="server" Text="Settings" CssClass="header-info-h1">
                    </asp:Label>
                    <asp:Label ID="lblSettingsDescription" runat="server"
                        Text="Manage company settings, locations, and rules." CssClass="header-info-p"></asp:Label>
                </div>
                <div class="branch-select-wrapper">
                    <asp:DropDownList ID="ddlBranchSelect" runat="server" CssClass="branch-select">
                        <asp:ListItem Text="All Branches" Value="All"></asp:ListItem>
                        <asp:ListItem Text="Coimbatore (Head office)" Value="Coimbatore"></asp:ListItem>
                        <asp:ListItem Text="Chennai" Value="Chennai"></asp:ListItem>
                        <asp:ListItem Text="Hyderabad" Value="Hyderabad"></asp:ListItem>
                        <asp:ListItem Text="Bengaluru" Value="Bengaluru"></asp:ListItem>
                        <asp:ListItem Text="Pune" Value="Pune"></asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>

            <div class="form-container">
                <div class="section-header">
                    <div class="section-title">
                        <div class="title-icon"><i class="fas fa-plus-circle"></i></div>
                        <asp:Label ID="lblRegisterBranchTitle" runat="server" Text="REGISTER NEW BRANCH LOCATION"
                            CssClass="section-title-h2"></asp:Label>
                    </div>
                    <asp:HyperLink ID="hlClose" runat="server" NavigateUrl="Settings.aspx" CssClass="btn-close">
                        <i class="fas fa-times"></i>
                    </asp:HyperLink>
                </div>

                <div class="registration-form">
                    <div class="form-group">
                        <asp:Label ID="lblBranchName" runat="server" Text="BRANCH NAME" CssClass="form-label">
                        </asp:Label>
                        <div class="branch-select-wrapper" style="width: 100%;">
                            <asp:DropDownList ID="ddlBranchName" runat="server" CssClass="branch-select"
                                style="width: 100%;" AutoPostBack="true"
                                OnSelectedIndexChanged="ddlBranchName_SelectedIndexChanged">
                                <asp:ListItem Text="Select Branch" Value=""></asp:ListItem>
                                <asp:ListItem Text="Coimbatore (Head office)" Value="Coimbatore (Head office)">
                                </asp:ListItem>
                                <asp:ListItem Text="Chennai" Value="Chennai"></asp:ListItem>
                                <asp:ListItem Text="Hyderabad" Value="Hyderabad"></asp:ListItem>
                                <asp:ListItem Text="Bengaluru" Value="Bengaluru"></asp:ListItem>
                                <asp:ListItem Text="Pune" Value="Pune"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>
                    <div class="form-group" id="dynamicShiftsGroup">
                        <asp:Label ID="lblShiftTitle" runat="server" Text="SHIFTS" CssClass="form-label"></asp:Label>
                        <div id="shiftsList" class="shifts-container">
                            <asp:Repeater ID="rptShifts" runat="server">
                                <ItemTemplate>
                                    <div class="shift-row">
                                        <span class="shift-name">Shift <%# Container.ItemIndex + 1 %></span>
                                        <span class="shift-label">IN</span>
                                        <input type="time" name="shiftIn[]" class="time-input" required
                                            value='<%# Eval("InTime") %>' />
                                        <span class="shift-label">OUT</span>
                                        <input type="time" name="shiftOut[]" class="time-input" required
                                            value='<%# Eval("OutTime") %>' />
                                        <span class="time-separator">|</span>
                                        <button type="button" class="btn-remove-shift" onclick="removeShift(this)"><i
                                                class="fas fa-trash-alt"></i> Remove</button>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                            <div class="shift-row" id="defaultShiftRow" runat="server">
                                <span class="shift-name">Shift A</span>
                                <span class="shift-label">IN</span>
                                <input type="time" name="shiftIn[]" class="time-input" />
                                <span class="shift-label">OUT</span>
                                <input type="time" name="shiftOut[]" class="time-input" />
                            </div>
                        </div>
                        <div
                            style="display: flex; justify-content: space-between; align-items: center; margin-top: 10px;">
                            <button type="button" class="btn-add-shift" onclick="addNewShiftFromExternal()"><i
                                    class="fas fa-plus"></i> Add Shift</button>
                            <asp:LinkButton ID="btnSaveShifts" runat="server" CssClass="btn-save-shifts"
                                OnClientClick="alert('Shifts saved! Complete the form and register the branch to finalize.'); return false;">
                                <i class="fas fa-save"></i> Save
                            </asp:LinkButton>
                        </div>
                    </div>
                    <div class="form-group full-width" style="display:flex; gap:20px; margin-top:10px;">
                        <div style="flex:1;">
                            <asp:Label ID="lblGstNo" runat="server" Text="GST NO" CssClass="form-label-normal">
                            </asp:Label>
                            <asp:TextBox ID="txtGstNo" runat="server" CssClass="form-input"
                                placeholder="Enter GST Number"></asp:TextBox>
                        </div>
                        <div style="flex:1;">
                            <asp:Label ID="lblPanNo" runat="server" Text="PAN NO" CssClass="form-label-normal">
                            </asp:Label>
                            <asp:TextBox ID="txtPanNo" runat="server" CssClass="form-input"
                                placeholder="Enter PAN Number"></asp:TextBox>
                        </div>
                    </div>

                    <div class="form-group full-width">
                        <div class="section-divider">
                            <span>FULL PROPERTY ADDRESS</span>
                        </div>
                    </div>

                    <div class="form-group full-width">
                        <asp:Label ID="lblAddressLine" runat="server" Text="Address Line" CssClass="form-label-normal">
                        </asp:Label>
                        <asp:TextBox ID="txtAddressLine" runat="server" CssClass="form-input"
                            placeholder="Enter complete address"></asp:TextBox>
                    </div>

                    <div class="form-group">
                        <asp:Label ID="lblState" runat="server" Text="State" CssClass="form-label-normal"></asp:Label>
                        <div class="branch-select-wrapper" style="width: 100%;">
                            <asp:DropDownList ID="ddlState" runat="server" CssClass="branch-select"
                                style="width: 100%;">
                                <asp:ListItem Text="Select State" Value=""></asp:ListItem>
                                <asp:ListItem Text="Tamil Nadu" Value="Tamil Nadu"></asp:ListItem>
                                <asp:ListItem Text="Karnataka" Value="Karnataka"></asp:ListItem>
                                <asp:ListItem Text="Telangana" Value="Telangana"></asp:ListItem>
                                <asp:ListItem Text="Kerala" Value="Kerala"></asp:ListItem>
                                <asp:ListItem Text="Maharashtra" Value="Maharashtra"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="form-group">
                        <asp:Label ID="lblCity" runat="server" Text="City" CssClass="form-label-normal"></asp:Label>
                        <div class="branch-select-wrapper" style="width: 100%;">
                            <asp:DropDownList ID="ddlCity" runat="server" CssClass="branch-select" style="width: 100%;"
                                onchange="updatePincode(this)">
                                <asp:ListItem Text="Select City" Value=""></asp:ListItem>
                                <asp:ListItem Text="Coimbatore" Value="Coimbatore"></asp:ListItem>
                                <asp:ListItem Text="Chennai" Value="Chennai"></asp:ListItem>
                                <asp:ListItem Text="Bengaluru" Value="Bengaluru"></asp:ListItem>
                                <asp:ListItem Text="Hyderabad" Value="Hyderabad"></asp:ListItem>
                                <asp:ListItem Text="Pune" Value="Pune"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="form-group full-width">
                        <asp:Label ID="lblPincode" runat="server" Text="Pincode" CssClass="form-label-normal">
                        </asp:Label>
                        <asp:TextBox ID="txtPincode" runat="server" CssClass="form-input" placeholder="Enter Pincode">
                        </asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblWifi" runat="server" Text="WIFI NAME / PASSWORD" CssClass="form-label-normal">
                        </asp:Label>
                        <asp:TextBox ID="txtWifi" runat="server" CssClass="form-input" placeholder="Enter wifi details">
                        </asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblLocation" runat="server" Text="LOCATION (MAP LINK)"
                            CssClass="form-label-normal"></asp:Label>
                        <asp:TextBox ID="txtLocation" runat="server" CssClass="form-input" placeholder="Enter map link">
                        </asp:TextBox>
                    </div>
                    <div class="form-group full-width">
                        <div class="section-divider">
                            <span>MANAGER & BANK DETAILS</span>
                        </div>
                    </div>

                    <div class="form-group">
                        <asp:Label ID="lblOwnerName" runat="server" Text="BRANCH MANAGER NAME"
                            CssClass="form-label-normal"></asp:Label>
                        <asp:TextBox ID="txtOwnerName" runat="server" CssClass="form-input"
                            placeholder="Enter manager name"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblOwnerContact" runat="server" Text="MANAGER CONTACT"
                            CssClass="form-label-normal">
                        </asp:Label>
                        <asp:TextBox ID="txtOwnerContact" runat="server" CssClass="form-input"
                            placeholder="Phone number" TextMode="Phone"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblNewOwnerName" runat="server" Text="OWNER NAME" CssClass="form-label-normal">
                        </asp:Label>
                        <asp:TextBox ID="txtNewOwnerName" runat="server" CssClass="form-input"
                            placeholder="Enter owner name"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblNewOwnerContact" runat="server" Text="OWNER CONTACT"
                            CssClass="form-label-normal"></asp:Label>
                        <asp:TextBox ID="txtNewOwnerContact" runat="server" CssClass="form-input"
                            placeholder="Owner phone number" TextMode="Phone"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblBankName" runat="server" Text="BANK NAME" CssClass="form-label-normal">
                        </asp:Label>
                        <asp:TextBox ID="txtBankName" runat="server" CssClass="form-input" placeholder="Bank name">
                        </asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblAccountNumber" runat="server" Text="ACCOUNT NUMBER"
                            CssClass="form-label-normal">
                        </asp:Label>
                        <asp:TextBox ID="txtAccountNumber" runat="server" CssClass="form-input"
                            placeholder="Account number"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblIfscCode" runat="server" Text="IFSC CODE" CssClass="form-label-normal">
                        </asp:Label>
                        <asp:TextBox ID="txtIfscCode" runat="server" CssClass="form-input" placeholder="IFSC code">
                        </asp:TextBox>
                    </div>
                    <div class="form-group">
                        <asp:Label ID="lblMonthlyRent" runat="server" Text="MONTHLY RENT (?)"
                            CssClass="form-label-normal">
                        </asp:Label>
                        <asp:TextBox ID="txtMonthlyRent" runat="server" CssClass="form-input" placeholder="0">
                        </asp:TextBox>
                    </div>

                    <div class="form-footer">
                        <asp:LinkButton ID="btnRegisterBranch" runat="server" CssClass="btn-submit"
                            OnClick="btnRegisterBranch_Click">
                            <i class="fas fa-plus-circle"></i> Register Branch
                        </asp:LinkButton>
                    </div>
                </div>
            </div>
            <script>
                function updateShiftLabels() {
                    var shiftRows = document.querySelectorAll('.shift-row');
                    shiftRows.forEach(function (row, index) {
                        var shiftNameSpan = row.querySelector('.shift-name');
                        if (shiftNameSpan) {
                            shiftNameSpan.textContent = 'Shift ' + String.fromCharCode(65 + index); // Converts 0->A, 1->B, 2->C...
                        }
                    });
                }

                function updatePincode(selectElement) {
                    var city = selectElement.value;
                    var txtPincode = document.getElementById('<%= txtPincode.ClientID %>');
                    var ddlState = document.getElementById('<%= ddlState.ClientID %>');

                    if (txtPincode) {
                        if (city === "Coimbatore") {
                            txtPincode.value = "641001";
                            if (ddlState) ddlState.value = "Tamil Nadu";
                        } else if (city === "Chennai") {
                            txtPincode.value = "600001";
                            if (ddlState) ddlState.value = "Tamil Nadu";
                        } else if (city === "Bengaluru") {
                            txtPincode.value = "560001";
                            if (ddlState) ddlState.value = "Karnataka";
                        } else if (city === "Hyderabad") {
                            txtPincode.value = "500001";
                            if (ddlState) ddlState.value = "Telangana";
                        } else if (city === "Pune") {
                            txtPincode.value = "411001";
                            if (ddlState) ddlState.value = "Maharashtra";
                        } else {
                            txtPincode.value = "";
                            if (ddlState) ddlState.value = "";
                        }
                    }
                }

                function addNewShiftFromExternal() {
                    var newRow = document.createElement("div");
                    newRow.className = "shift-row";
                    newRow.innerHTML = `
                    <span class="shift-name">Shift</span>
                    <span class="shift-label">IN</span>
                    <input type="time" name="shiftIn[]" class="time-input" required />
                    <span class="shift-label">OUT</span>
                    <input type="time" name="shiftOut[]" class="time-input" required />
                    <span class="time-separator">|</span>
                    <button type="button" class="btn-remove-shift" onclick="removeShift(this)"><i class="fas fa-trash-alt"></i> Remove</button>
                `;
                    document.getElementById("shiftsList").appendChild(newRow);
                    updateShiftLabels();
                }

                function removeShift(btn) {
                    btn.closest(".shift-row").remove();
                    updateShiftLabels();
                }

                function addNewShift(btn) {
                    addNewShiftFromExternal();
                }
            </script>
    </asp:Content>