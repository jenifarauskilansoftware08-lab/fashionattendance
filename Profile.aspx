<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Profile.aspx.vb" Inherits="AttendanceHRSoftware.Profile"
    MasterPageFile="~/Site.Master" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
        <link href="Content/Profile.css?v=3" rel="stylesheet" type="text/css" />
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
        <style>
            .file-upload-input {
                display: none;
            }
        </style>
    </asp:Content>

    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
        <div class="profile-container">

            <div class="profile-card">

                <div class="profile-header">
                    <h2>Profile</h2>
                </div>
                <div class="profile-body">

                    <!-- Left Box: Photo Upload -->
                    <div class="photo-upload-section">
                        <div class="upload-circle">
                            <div id="photo_placeholder" runat="server" clientidmode="Static"
                                class="camera-icon-wrapper">
                                <i class="fa-solid fa-camera"></i>
                            </div>
                            <asp:Image ID="imgLogoPreview" runat="server" ClientIDMode="Static" CssClass="hidden"
                                style="width: 100%; height: 100%; object-fit: cover; border-radius: 50%;" />
                        </div>

                        <asp:LinkButton ID="btnUploadPhoto" runat="server" CssClass="btn-upload"
                            OnClientClick="document.getElementById('fuLogo').click(); return false;">
                            <i class="fa-solid fa-camera"></i> Upload Photo
                        </asp:LinkButton>
                        <asp:FileUpload ID="fuLogo" runat="server" ClientIDMode="Static" CssClass="hidden"
                            accept="image/png, image/jpeg" onchange="previewLogo(this);" />

                        <p class="upload-instructions">Drag & drop or click to upload</p>
                        <p class="upload-limit">Max size 2MB · JPG or PNG</p>
                    </div>

                    <!-- Right Box: Company Details -->
                    <div class="company-details-section">
                        <h3>Company Details</h3>

                        <div class="form-group">
                            <label>Company Name<span class="required">*</span></label>
                            <asp:TextBox ID="txtCompanyName" runat="server" CssClass="form-control"
                                placeholder="Enter company name"></asp:TextBox>
                        </div>

                        <div class="form-group">
                            <label>Address<span class="required">*</span></label>
                            <asp:TextBox ID="txtAddressLine1" runat="server" CssClass="form-control"
                                placeholder="Enter address"></asp:TextBox>
                            <asp:TextBox ID="txtAddressLine2" runat="server" CssClass="form-control mt-2"
                                placeholder="Enter city, state, zip"></asp:TextBox>
                        </div>

                        <div class="form-group">
                            <label>Phone Number<span class="required">*</span></label>
                            <asp:TextBox ID="txtPhoneNumber" runat="server" CssClass="form-control"
                                placeholder="Enter phone number"></asp:TextBox>
                        </div>

                        <div class="form-group">
                            <label>Mail ID<span class="required">*</span></label>
                            <asp:TextBox ID="txtEmailID" runat="server" CssClass="form-control"
                                placeholder="Enter email address" TextMode="Email"></asp:TextBox>
                        </div>

                        <div class="row">
                            <div class="col-6">
                                <div class="form-group">
                                    <label>GST NO</label>
                                    <asp:TextBox ID="txtGstNo" runat="server" CssClass="form-control"
                                        placeholder="Enter GST number"></asp:TextBox>
                                </div>
                            </div>
                            <div class="col-6">
                                <div class="form-group">
                                    <label>CIN</label>
                                    <asp:TextBox ID="txtCinNo" runat="server" CssClass="form-control"
                                        placeholder="Enter CIN"></asp:TextBox>
                                </div>
                            </div>
                        </div>

                        <div class="form-actions">
                            <asp:Button ID="btnSaveProfile" runat="server" Text="Save" CssClass="btn-save"
                                OnClick="btnSaveProfile_Click" />
                            <asp:Button ID="btnCancelProfile" runat="server" Text="Cancel" CssClass="btn-cancel"
                                OnClientClick="window.location.href='Settings.aspx'; return false;" />
                        </div>
                    </div>

                </div>
            </div>
        </div>

        <script>
            function previewLogo(input) {
                if (input.files && input.files[0]) {
                    var reader = new FileReader();
                    reader.onload = function (e) {
                        var preview = document.getElementById('imgLogoPreview');
                        var placeholder = document.getElementById('photo_placeholder');
                        if (preview) {
                            preview.src = e.target.result;
                            preview.classList.remove('hidden');
                        }
                        if (placeholder) {
                            placeholder.classList.add('hidden');
                        }
                    }
                    reader.readAsDataURL(input.files[0]);
                }
            }
        </script>
    </asp:Content>