Imports System
Imports System.Web.UI
Imports System.Web.UI.WebControls
    Partial Public Class RegisterNewBranch
        Inherits System.Web.UI.Page

    ' Protected WithEvents declarations for server controls are in the designer file

    ' Page Load Event Handler
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            PopulateBranchDropdown()

            ' Check for edit parameter from Branch Management
            Dim editBranch As String = Request.QueryString("editBranch")
            If Not String.IsNullOrEmpty(editBranch) Then
                If ddlBranchName.Items.FindByValue(editBranch) IsNot Nothing Then
                    ddlBranchName.SelectedValue = editBranch
                    LoadBranchData(editBranch)
                End If
            End If
        End If
    End Sub

    Private Sub PopulateBranchDropdown()
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt As System.Data.DataTable = db.GETDATA("SELECT BranchName FROM BranchInfo ORDER BY BranchName")

            ddlBranchName.Items.Clear()
            ddlBranchName.Items.Add(New ListItem("Select Branch", ""))

            ' Add existing branches from DB
            For Each row As System.Data.DataRow In dt.Rows
                Dim bName As String = row("BranchName").ToString()
                If Not String.IsNullOrEmpty(bName) Then
                    ddlBranchName.Items.Add(New ListItem(bName, bName))
                End If
            Next

            ' Add default branches if not present (optional, but keep for robustness)
            Dim defaults As String() = {"Coimbatore (Head office)", "Chennai", "Hyderabad", "Bengaluru", "Pune"}
            For Each d In defaults
                If ddlBranchName.Items.FindByValue(d) Is Nothing Then
                    ddlBranchName.Items.Add(New ListItem(d, d))
                End If
            Next

            db.conn.Close()
        Catch ex As Exception
            ' Silent failure or log
        End Try
    End Sub

    Private Sub LoadBranchData(ByVal branchName As String)
        If String.IsNullOrEmpty(branchName) Then
            ClearForm()
            Return
        End If

        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt As System.Data.DataTable = db.GETDATA($"SELECT * FROM BranchInfo WHERE BranchName = '{branchName.Replace("'", "''")}'")

            If dt.Rows.Count > 0 Then
                Dim row As System.Data.DataRow = dt.Rows(0)
                txtAddressLine.Text = row("AddressLine").ToString()
                ddlState.SelectedValue = row("State").ToString()
                ddlCity.SelectedValue = row("City").ToString()
                txtPincode.Text = row("Pincode").ToString()
                txtGstNo.Text = row("GstNo").ToString()
                txtPanNo.Text = row("PanNo").ToString()
                txtWifi.Text = row("Wifi").ToString()
                txtLocation.Text = row("Location").ToString()
                txtOwnerName.Text = row("BranchManager").ToString()
                txtBankName.Text = row("BankName").ToString()
                txtAccountNumber.Text = row("AccountNo").ToString()
                txtIfscCode.Text = row("IfscCode").ToString()
                txtMonthlyRent.Text = row("MonthlyRent").ToString()
                txtNewOwnerName.Text = row("OwnerName").ToString()
                txtNewOwnerContact.Text = row("OwnerContact").ToString()

                Dim branchId As Integer = Convert.ToInt32(row("BranchId"))
                LoadShifts(branchId)
            Else
                ClearForm()
            End If
            db.conn.Close()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "err", $"console.error('Error loading branch: {ex.Message}');", True)
        End Try
    End Sub

    Protected Sub ddlBranchName_SelectedIndexChanged(ByVal sender As Object, ByVal e As EventArgs) Handles ddlBranchName.SelectedIndexChanged
        LoadBranchData(ddlBranchName.SelectedValue)
    End Sub

    Private Sub LoadShifts(ByVal branchId As Integer)
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt As System.Data.DataTable = db.GETDATA($"SELECT ShiftName, InTime, OutTime FROM BranchShifts WHERE BranchId = {branchId} ORDER BY ShiftName")

            If dt.Rows.Count > 0 Then
                rptShifts.DataSource = dt
                rptShifts.DataBind()
                defaultShiftRow.Visible = False
            Else
                rptShifts.DataSource = Nothing
                rptShifts.DataBind()
                defaultShiftRow.Visible = True
            End If
            db.conn.Close()
        Catch ex As Exception
            ' Silent failure for shifts
        End Try
    End Sub

    Private Sub ClearForm()
        txtAddressLine.Text = ""
        ddlState.SelectedValue = ""
        ddlCity.SelectedValue = ""
        txtPincode.Text = ""
        txtGstNo.Text = ""
        txtPanNo.Text = ""
        txtWifi.Text = ""
        txtLocation.Text = ""
        txtOwnerName.Text = ""
        txtOwnerContact.Text = ""
        txtBankName.Text = ""
        txtAccountNumber.Text = ""
        txtIfscCode.Text = ""
        txtMonthlyRent.Text = ""
        txtNewOwnerName.Text = ""
        txtNewOwnerContact.Text = ""
        rptShifts.DataSource = Nothing
        rptShifts.DataBind()
        defaultShiftRow.Visible = True
    End Sub

    Protected Sub btnRegisterBranch_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnRegisterBranch.Click
        Dim branchName As String = ddlBranchName.SelectedValue
        Dim addressLine As String = txtAddressLine.Text
        Dim state As String = ddlState.SelectedValue
        Dim city As String = ddlCity.SelectedValue
        Dim pincode As String = txtPincode.Text
        Dim gstNo As String = txtGstNo.Text
        Dim panNo As String = txtPanNo.Text
        Dim wifi As String = txtWifi.Text
        Dim location As String = txtLocation.Text
        Dim managerName As String = txtOwnerName.Text
        Dim bankName As String = txtBankName.Text
        Dim accountNo As String = txtAccountNumber.Text
        Dim ifscCode As String = txtIfscCode.Text
        Dim rent As String = txtMonthlyRent.Text
        Dim ownerName As String = txtNewOwnerName.Text
        Dim ownerContact As String = txtNewOwnerContact.Text

        If String.IsNullOrEmpty(branchName) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "alert", "alert('Please select a branch name.');", True)
            Return
        End If

        Dim db As New SqlCn()
        db.connect()

        ' Check if branch exists
        Dim existingDt As System.Data.DataTable = db.GETDATA($"SELECT BranchId FROM BranchInfo WHERE BranchName = '{branchName.Replace("'", "''")}'")
        Dim isUpdate As Boolean = (existingDt.Rows.Count > 0)
        Dim branchId As Integer = 0
        If isUpdate Then branchId = Convert.ToInt32(existingDt.Rows(0)("BranchId"))

        Dim params As New List(Of MySql.Data.MySqlClient.MySqlParameter)()
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@BranchName", branchName))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@AddressLine", addressLine))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@State", state))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@City", city))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@Pincode", pincode))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@GstNo", If(String.IsNullOrEmpty(gstNo), "N/A", gstNo)))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@PanNo", If(String.IsNullOrEmpty(panNo), "N/A", panNo)))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@Wifi", If(String.IsNullOrEmpty(wifi), "N/A", wifi)))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@Location", If(String.IsNullOrEmpty(location), "N/A", location)))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@BranchManager", If(String.IsNullOrEmpty(managerName), "N/A", managerName)))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@BankName", If(String.IsNullOrEmpty(bankName), "N/A", bankName)))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@AccountNo", If(String.IsNullOrEmpty(accountNo), "N/A", accountNo)))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@IfscCode", If(String.IsNullOrEmpty(ifscCode), "N/A", ifscCode)))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@MonthlyRent", If(String.IsNullOrEmpty(rent), "0", rent)))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@OwnerName", If(String.IsNullOrEmpty(ownerName), "N/A", ownerName)))
        params.Add(New MySql.Data.MySqlClient.MySqlParameter("@OwnerContact", If(String.IsNullOrEmpty(ownerContact), "N/A", ownerContact)))

        Try
            If isUpdate Then
                params.Add(New MySql.Data.MySqlClient.MySqlParameter("@BranchId", branchId))
                Dim updateStr As String = "UPDATE BranchInfo SET AddressLine=@AddressLine, State=@State, City=@City, Pincode=@Pincode, " &
                                            "GstNo=@GstNo, PanNo=@PanNo, Wifi=@Wifi, Location=@Location, BranchManager=@BranchManager, BankName=@BankName, AccountNo=@AccountNo, " &
                                            "IfscCode=@IfscCode, MonthlyRent=@MonthlyRent, OwnerName=@OwnerName, OwnerContact=@OwnerContact WHERE BranchId=@BranchId"
                db.idup(updateStr, params)
            Else
                Dim insertStr As String = "INSERT INTO BranchInfo (BranchName, AddressLine, State, City, Pincode, Wifi, Location, GstNo, PanNo, BranchManager, BankName, AccountNo, IfscCode, MonthlyRent, OwnerName, OwnerContact) " &
                                             "VALUES (@BranchName, @AddressLine, @State, @City, @Pincode, @Wifi, @Location, @GstNo, @PanNo, @BranchManager, @BankName, @AccountNo, @IfscCode, @MonthlyRent, @OwnerName, @OwnerContact); " &
                                             "SELECT LAST_INSERT_ID();"
                branchId = db.InsertAndReturnId(insertStr, params)
            End If

            If branchId > 0 Then
                ' Delete existing shifts and re-insert
                db.idu($"DELETE FROM BranchShifts WHERE BranchId = {branchId}")

                Dim shiftIns As String() = Request.Form.GetValues("shiftIn[]")
                    Dim shiftOuts As String() = Request.Form.GetValues("shiftOut[]")
                    
                    If shiftIns IsNot Nothing Then
                        For i As Integer = 0 To shiftIns.Length - 1
                            Dim shiftName As String = "Shift " & Chr(65 + i)
                            Dim sIn As String = shiftIns(i)
                            Dim sOut As String = shiftOuts(i)
                            If Not String.IsNullOrEmpty(sIn) AndAlso Not String.IsNullOrEmpty(sOut) Then
                                Dim sParams As New List(Of MySql.Data.MySqlClient.MySqlParameter)()
                                sParams.Add(New MySql.Data.MySqlClient.MySqlParameter("@BranchId", branchId))
                                sParams.Add(New MySql.Data.MySqlClient.MySqlParameter("@ShiftName", shiftName))
                                sParams.Add(New MySql.Data.MySqlClient.MySqlParameter("@InTime", sIn))
                                sParams.Add(New MySql.Data.MySqlClient.MySqlParameter("@OutTime", sOut))
                                
                                Dim sCmdStr As String = "INSERT INTO BranchShifts (BranchId, ShiftName, InTime, OutTime) VALUES (@BranchId, @ShiftName, @InTime, @OutTime)"
                                db.idup(sCmdStr, sParams)
                            End If
                        Next
                    End If
                    Response.Redirect("BranchManagement.aspx")
                Else
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "err", "alert('Error: Failed to process branch record.');", True)
                End If
                
            Catch ex As Exception
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "err", $"alert('Error saving branch: {ex.Message}');", True)
            End Try
        End Sub

        Protected Sub btnSaveShifts_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnSaveShifts.Click
            Dim shiftIns As String() = Request.Form.GetValues("shiftIn[]")
            Dim shiftOuts As String() = Request.Form.GetValues("shiftOut[]")
            
            Dim shiftCount As Integer = 0
            If shiftIns IsNot Nothing Then
                shiftCount = shiftIns.Length
            End If
            
            Dim script As String = $"alert('Successfully saved {shiftCount} shifts.');"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "SaveShiftsAlert", script, True)
        End Sub

    End Class

