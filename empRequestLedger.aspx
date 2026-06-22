<%@ Page Title="My Request Ledger" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false"
    CodeBehind="empRequestLedger.aspx.vb" Inherits="AttendanceHRSoftware.empRequestLedger" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="MainContent" Runat="Server">
        <style>
            .ledger-container {
                padding: 24px;
                max-width: 1400px;
                margin: 0 auto;
            }

            .ledger-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 24px;
            }

            .ledger-title {
                font-size: 1.5rem;
                font-weight: 700;
                color: #1e293b;
            }

            .card-table {
                background: #fff;
                border-radius: 12px;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
                overflow: hidden;
                border: 1px solid #e2e8f0;
            }

            .table-custom {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
            }

            .table-custom th {
                background: #f8fafc;
                padding: 16px;
                font-size: 0.85rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #64748b;
                font-weight: 600;
                border-bottom: 1px solid #e2e8f0;
            }

            .table-custom td {
                padding: 16px;
                font-size: 0.95rem;
                color: #334155;
                border-bottom: 1px solid #e2e8f0;
                vertical-align: middle;
            }

            .table-custom tbody tr:hover {
                background: #f1f5f9;
            }

            .status-badge {
                padding: 4px 12px;
                border-radius: 8px;
                font-size: 0.7rem;
                font-weight: 700;
                text-transform: uppercase;
                display: inline-block;
                line-height: 1.4;
                text-align: center;
                min-width: 120px;
            }

            .status-pending {
                background: #fef3c7;
                color: #92400e;
            }

            .status-approved {
                background: #dcfce7;
                color: #166534;
            }

            .status-rejected {
                background: #fee2e2;
                color: #991b1b;
            }

            .empty-state {
                padding: 48px 24px;
                text-align: center;
                color: #64748b;
            }
            .text-nowrap { white-space: nowrap !important; }

            @media (max-width: 576px) {
                .ledger-container {
                    padding: 15px;
                }
                .ledger-title {
                    font-size: 1.25rem !important;
                }
            }
        </style>

        <div class="ledger-container">
            <div class="ledger-header" style="display:flex; align-items:center; justify-content:flex-start;">
                <a href="empDashboard.aspx" style="text-decoration:none; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-right: 12px; transition:0.2s;" onmouseover="this.style.background='#e2e8f0';" onmouseout="this.style.background='#f1f5f9';"><i class="fas fa-arrow-left"></i></a>
                <h1 class="ledger-title text-center text-sm-start w-100">My Request Ledger</h1>
            </div>

            <div class="card-table">
                <div class="table-responsive" style="overflow-x: auto;">
                    <asp:GridView ID="gvMyRequests" runat="server" AutoGenerateColumns="False" CssClass="table-custom"
                        GridLines="None" EmptyDataText="No requests found." ShowHeaderWhenEmpty="True">

                        <EmptyDataTemplate>
                            <div class="empty-state">
                                <i class="fas fa-history fa-3x mb-3" style="color: #cbd5e1;"></i>
                                <h3>No Requests Yet</h3>
                                <p>You haven't submitted any approval requests.</p>
                            </div>
                        </EmptyDataTemplate>

                        <Columns>
                            <asp:TemplateField HeaderText="S.No">
                                <HeaderStyle CssClass="text-nowrap" />
                                <ItemTemplate>
                                    <%# Container.DataItemIndex + 1 %>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="RequestNo" HeaderText="Request No">
                                <HeaderStyle CssClass="text-nowrap" />
                            </asp:BoundField>
                            <asp:BoundField DataField="RequestDateTime" HeaderText="Date & Time">
                                <HeaderStyle CssClass="text-nowrap" />
                            </asp:BoundField>
                            <asp:BoundField DataField="RequestType" HeaderText="Type">
                                <HeaderStyle CssClass="text-nowrap" />
                            </asp:BoundField>
                            <asp:TemplateField HeaderText="Request Details *">
                                <HeaderStyle CssClass="text-nowrap" />
                                <ItemTemplate>
                                    <div style="font-size: 0.85rem; line-height: 1.5; min-width: 200px;">
                                        <%# FormatDetails(Eval("Details").ToString()) %>
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Status">
                                <HeaderStyle CssClass="text-nowrap" />
                                <ItemTemplate>
                                    <div class='status-badge status-<%# Eval("RawStatus").ToString().ToLower() %>'>
                                        <asp:Literal ID="litStatus" runat="server" Text='<%# Eval("Status") %>'></asp:Literal>
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </asp:Content>