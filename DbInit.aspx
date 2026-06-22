<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="DbInit.aspx.vb" Inherits="AttendanceHRSoftware.DbInit" %>
    <!DOCTYPE html>
    <html>

    <head runat="server">
        <title>Database Initialization</title>
    </head>

    <body>
        <form id="form1" runat="server">
            <div>
                <h1>Database Initialization</h1>
                <asp:Button ID="BtnInit" runat="server" Text="Create Tables and Seed Data" OnClick="BtnInit_Click" />
                <br /><br />
                <asp:Literal ID="LitStatus" runat="server"></asp:Literal>
            </div>
        </form>
    </body>

    </html>
