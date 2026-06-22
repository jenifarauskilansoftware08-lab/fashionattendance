Imports System
Imports System.Web.UI
Imports System.Web.UI.WebControls
    Partial Public Class empAttendanceHubCustomization
        Inherits System.Web.UI.Page



        Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
            If Not IsPostBack Then
                ' Initialize control states or load data on the first page load
                ' Example: ddlBranchSelect.SelectedValue = "Coimbatore"
                ' chkAttendanceHub.Checked = True ' Initial state is set in ASPX markup
            End If
        End Sub

        Protected Sub btnSaveChanges_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnSaveChanges.Click
            ' TODO: Implement logic to save changes
            ' Example: Retrieve checkbox states
            Dim attendanceHubEnabled As Boolean = chkAttendanceHub.Checked
            Dim onDutyLedgerEnabled As Boolean = chkOnDutyLedger.Checked
            ' ... and so on for other checkboxes

            ' You would typically interact with a business layer or database here.
            ' For demonstration, we can just show a message.
            ' ScriptManager.RegisterStartupScript(Me, Me.GetType(), "alert", "alert('Changes saved successfully!');", True)
        End Sub

        Protected Sub ddlBranchSelect_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlBranchSelect.SelectedIndexChanged
            ' TODO: Implement logic when a different branch is selected
            Dim selectedBranch As String = ddlBranchSelect.SelectedValue
            ' You might reload customization settings based on the selected branch
        End Sub
    End Class

