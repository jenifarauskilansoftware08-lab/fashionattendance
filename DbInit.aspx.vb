Imports MySql.Data.MySqlClient

Public Class DbInit
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        Dim uid = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
        If Not UserHelper.IsAdmin(uid) Then
            Response.Redirect("Login.aspx")
            Return
        End If
    End Sub

    Protected Sub BtnInit_Click(sender As Object, e As EventArgs)
        Try
            Dim db As New SqlCn()
            
            ' 1. Create Tables
            Dim sqlCreate As String = "
                CREATE TABLE IF NOT EXISTS MobileRegistry (
                    AssetId INT AUTO_INCREMENT PRIMARY KEY,
                    RecordId VARCHAR(50),
                    EmployeeName VARCHAR(100),
                    EmployeeId VARCHAR(50),
                    AvatarUrl VARCHAR(255),
                    UserRole VARCHAR(100),
                    HandsetInfo VARCHAR(255),
                    DateIssued DATE,
                    SearchString TEXT
                );

                CREATE TABLE IF NOT EXISTS SystemRegistry (
                    AssetId INT AUTO_INCREMENT PRIMARY KEY,
                    EmployeeName VARCHAR(100),
                    EmployeeId VARCHAR(50),
                    AvatarUrl VARCHAR(255),
                    UserRole VARCHAR(100),
                    Brand VARCHAR(100),
                    Model VARCHAR(100),
                    HardwareType VARCHAR(50),
                    Addons TEXT,
                    DateIssued DATE,
                    SearchString TEXT
                );

                CREATE TABLE IF NOT EXISTS InventoryRegistry (
                    InventoryId INT AUTO_INCREMENT PRIMARY KEY,
                    AssetNumber VARCHAR(50),
                    Status VARCHAR(50),
                    CurrentUser VARCHAR(100),
                    UserRole VARCHAR(100),
                    HistoryEmployee VARCHAR(100),
                    HistoryAssignedDate DATE,
                    HistorySurrenderedDate DATE,
                    HistoryStatus VARCHAR(50),
                    SearchString TEXT
                );
            "
            
            db.idu(sqlCreate)
            
            ' 2. Seed Data (if empty)
            Dim count As Integer = Convert.ToInt32(db.scalar("SELECT COUNT(*) FROM MobileRegistry"))
            If count = 0 Then
                ' Seed Mobile
                db.idu("INSERT INTO MobileRegistry (RecordId, EmployeeName, EmployeeId, AvatarUrl, UserRole, HandsetInfo, DateIssued, SearchString) VALUES 
                    ('FYL-003', 'Jane Smith', 'EMP-3', 'https://ui-avatars.com/api/?name=Jane+Smith&background=random', 'UI/UX DESIGNER', 'Google Pixel 6', '2022-07-11', 'Jane Smith EMP-3 FYL-003 Google Pixel 6'),
                    ('FYL-005', 'Mary Johnson', 'EMP-5', 'https://ui-avatars.com/api/?name=Mary+Johnson&background=random', 'PROJECT MANAGER', 'iPhone 12 Pro', '2019-08-19', 'Mary Johnson EMP-5 FYL-005 iPhone 12 Pro')")
                
                ' Seed Systems
                db.idu("INSERT INTO SystemRegistry (EmployeeName, EmployeeId, AvatarUrl, UserRole, Brand, Model, HardwareType, Addons, DateIssued, SearchString) VALUES 
                    ('HRFDYL', 'HRFDYL', 'https://ui-avatars.com/api/?name=HRFDYL&background=random', 'HRFDYL', 'Dell', 'Optiplex 7090', 'SYSTEM', 'None', '2021-11-10', 'HRFDYL HRFDYL Dell Optiplex 7090 SYSTEM'),
                    ('Jane Smith', 'EMP-3', 'https://ui-avatars.com/api/?name=Jane+Smith&background=random', 'UI/UX DESIGNER', 'Microsoft', 'Surface Laptop 4', 'LAPTOP', 'None', '2022-07-15', 'Jane Smith EMP-3 Microsoft Surface Laptop 4 LAPTOP')")
                
                ' Seed Inventory
                db.idu("INSERT INTO InventoryRegistry (AssetNumber, Status, CurrentUser, UserRole, SearchString) VALUES 
                    ('FYL-001', 'AVAILABLE', 'Unassigned', '---', 'FYL-001 AVAILABLE Unassigned ---'),
                    ('FYL-002', 'AVAILABLE', 'Unassigned', '---', 'FYL-002 AVAILABLE Unassigned ---'),
                    ('FYL-003', 'ASSIGNED', 'Jane Smith', 'UI/UX DESIGNER', 'FYL-003 ASSIGNED Jane Smith UI/UX DESIGNER')")
            End If

            LitStatus.Text = "<span style='color:green;'>Tables created and seeded successfully!</span>"
        Catch ex As Exception
            LitStatus.Text = "<span style='color:red;'>Error: " & ex.Message & "</span>"
        End Try
    End Sub
End Class
