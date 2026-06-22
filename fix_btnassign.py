import re
with open('OfficialRegistry.aspx.vb', 'r', encoding='utf-8') as f:
    content = f.read()

new_logic = """    Protected Sub BtnAssignAsset_Click(sender As Object, e As EventArgs) Handles BtnAssignAsset.Click
        If hfEditingAssetType.Value = "create_asset_master" OrElse hfEditingAssetType.Value = "edit_asset_master" Then
            If String.IsNullOrWhiteSpace(SystemTypeDropdown.SelectedValue) OrElse String.IsNullOrWhiteSpace(SystemNumberInput.Text) Then
                ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Asset Type and System Number are required.');", True)
                Return
            End If
            
            Dim typeVal = SystemTypeDropdown.SelectedValue.Replace("'", "''")
            Dim brandVal = SystemBrandDropdown.SelectedValue.Replace("'", "''")
            Dim modelVal = SystemNumberInput.Text.Replace("'", "''")
            Dim snVal = SerialNumberInput.Text.Replace("'", "''")
            Dim purDate = If(String.IsNullOrWhiteSpace(PurchaseDateInput.Text), "NULL", "'" & PurchaseDateInput.Text & "'")
            Dim statusVal = SystemStatusDropdown.SelectedValue.Replace("'", "''")
            
            If hfEditingAssetType.Value = "create_asset_master" Then
                db.idu("INSERT INTO SystemRegistry (HardwareType, Brand, Model, SerialNumber, PurchaseDate, Status) VALUES (" &
                       "'" & typeVal & "', '" & brandVal & "', '" & modelVal & "', '" & snVal & "', " & purDate & ", '" & statusVal & "')")
            Else
                db.idu("UPDATE SystemRegistry SET HardwareType='" & typeVal & "', Brand='" & brandVal & "', Model='" & modelVal & "', SerialNumber='" & snVal & "', PurchaseDate=" & purDate & ", Status='" & statusVal & "' WHERE AutoId = " & hfEditingAssetId.Value)
            End If
            
        ElseIf hfEditingAssetType.Value = "bulk_assign" Then
            If String.IsNullOrWhiteSpace(EmployeeSelect.SelectedValue) Then
                ClientScript.RegisterStartupScript(Me.GetType(), "alert", "alert('Please select an employee.');", True)
                Return
            End If
            
            Dim empName = EmployeeSelect.SelectedItem.Text.Replace("'", "''")
            Dim empId = EmployeeSelect.SelectedValue.Replace("'", "''")
            Dim dtEmp = db.GETDATA("SELECT FullName, Designation, PhotoPath FROM Employees WHERE EmploymentID = '" & empId & "'")
            Dim empFullName = If(dtEmp.Rows.Count > 0, dtEmp.Rows(0)("FullName").ToString().Replace("'", "''"), empName)
            Dim empRole = If(dtEmp.Rows.Count > 0, dtEmp.Rows(0)("Designation").ToString().Replace("'", "''"), "")
            Dim avatar = If(dtEmp.Rows.Count > 0, dtEmp.Rows(0)("PhotoPath").ToString().Replace("'", "''"), "")
            
            Dim assignDate = If(String.IsNullOrWhiteSpace(BulkAssignedDateInput.Text), DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"), BulkAssignedDateInput.Text.Replace("T", " "))
            Dim desc = BulkDescriptionInput.Text.Replace("'", "''")
            
            Dim assetIds = hfEditingAssetId.Value.Split(","c)
            For Each assetId In assetIds
                If Not String.IsNullOrEmpty(assetId) Then
                    db.idu("UPDATE SystemRegistry SET Status = 'Assigned', EmployeeId = '" & empId & "', EmployeeName = '" & empFullName & "', AvatarUrl = '" & avatar & "', UserRole = '" & empRole & "', DateIssued = '" & assignDate & "' WHERE AutoId = " & assetId)
                    db.idu("INSERT INTO AssetAssignmentHistory (AssetID, EmployeeID, AssignedDate, Description, Status) VALUES (" & assetId & ", '" & empId & "', '" & assignDate & "', '" & desc & "', 'Assigned')")
                End If
            Next
            
        ElseIf hfEditingAssetType.Value = "return_asset" Then
            Dim retDate = If(String.IsNullOrWhiteSpace(ReturnDateInput.Text), DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"), ReturnDateInput.Text.Replace("T", " "))
            Dim remarks = ReturnRemarksInput.Text.Replace("'", "''")
            Dim assetId = hfEditingAssetId.Value
            
            Dim dtAsset = db.GETDATA("SELECT EmployeeId FROM SystemRegistry WHERE AutoId = " & assetId)
            Dim empId = If(dtAsset.Rows.Count > 0, dtAsset.Rows(0)("EmployeeId").ToString(), "")
            
            db.idu("UPDATE SystemRegistry SET Status = 'Available', EmployeeId = NULL, EmployeeName = NULL, AvatarUrl = NULL, UserRole = NULL WHERE AutoId = " & assetId)
            db.idu("UPDATE AssetAssignmentHistory SET ReturnedDate = '" & retDate & "', Status = 'Returned', Description = CONCAT(COALESCE(Description,''), ' | Return: ', '" & remarks & "') WHERE AssetID = " & assetId & " AND ReturnedDate IS NULL")
            db.idu("INSERT INTO AssetAssignmentHistory (AssetID, EmployeeID, ReturnedDate, Description, Status) VALUES (" & assetId & ", '" & empId & "', '" & retDate & "', 'Returned: " & remarks & "', 'Returned')")
        End If

        AssignModal.Visible = False
        BindAllRegistries(SearchInput.Text)
    End Sub"""

# Replace the specific method definition using a reliable regex
content = re.sub(
    r'    Protected Sub BtnAssignAsset_Click\(sender As Object, e As EventArgs\) Handles BtnAssignAsset\.Click.*?    End Sub(?=\s*Protected Sub RegistryRepeater_ItemCommand)',
    new_logic,
    content,
    flags=re.DOTALL
)

with open('OfficialRegistry.aspx.vb', 'w', encoding='utf-8') as f:
    f.write(content)
print("Method completely rewritten.")
