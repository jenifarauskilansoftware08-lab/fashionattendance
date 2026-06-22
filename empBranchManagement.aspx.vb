    Partial Public Class empBranchManagement
        Inherits System.Web.UI.Page

        '' Page Header Controls
        'Protected WithEvents pnlPageHeader As Global.System.Web.UI.WebControls.Panel
        'Protected WithEvents h1SettingsHeader As Global.System.Web.UI.aspxControls.aspxGenericControl ' h1 tag
        'Protected WithEvents pSettingsDescription As Global.System.Web.UI.aspxControls.aspxGenericControl ' p tag
        'Protected WithEvents ddlBranches As Global.System.Web.UI.WebControls.DropDownList

        '' Management Container Controls
        'Protected WithEvents pnlManagementContainer As Global.System.Web.UI.WebControls.Panel
        'Protected WithEvents h2BranchManagementTitle As Global.System.Web.UI.aspxControls.aspxGenericControl ' h2 tag
        'Protected WithEvents hlClose As Global.System.Web.UI.WebControls.HyperLink

        '' Branch List Container
        'Protected WithEvents pnlBranchList As Global.System.Web.UI.WebControls.Panel

        '' Head Office Branch Item Controls
        'Protected WithEvents h3HeadOfficeName As Global.System.Web.UI.aspxControls.aspxGenericControl ' h3 tag
        'Protected WithEvents pHeadOfficeAddress As Global.System.Web.UI.aspxControls.aspxGenericControl ' p tag
        'Protected WithEvents h4HeadOfficeManager As Global.System.Web.UI.aspxControls.aspxGenericControl ' h4 tag
        'Protected WithEvents pHeadOfficeBank As Global.System.Web.UI.aspxControls.aspxGenericControl ' p tag
        'Protected WithEvents lblHeadOfficeRent As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents lblHeadOfficeCurrentCapacity As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents lblHeadOfficeMaxCapacity As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents btnEditHeadOffice As Global.System.Web.UI.WebControls.LinkButton
        'Protected WithEvents btnDeleteHeadOffice As Global.System.Web.UI.WebControls.LinkButton

        '' Downtown Branch Item Controls
        'Protected WithEvents h3DowntownBranchName As Global.System.Web.UI.aspxControls.aspxGenericControl ' h3 tag
        'Protected WithEvents pDowntownBranchAddress As Global.System.Web.UI.aspxControls.aspxGenericControl ' p tag
        'Protected WithEvents h4DowntownBranchManager As Global.System.Web.UI.aspxControls.aspxGenericControl ' h4 tag
        'Protected WithEvents pDowntownBranchBank As Global.System.Web.UI.aspxControls.aspxGenericControl ' p tag
        'Protected WithEvents lblDowntownBranchRent As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents lblDowntownBranchCurrentCapacity As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents lblDowntownBranchMaxCapacity As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents btnEditDowntownBranch As Global.System.Web.UI.WebControls.LinkButton
        'Protected WithEvents btnDeleteDowntownBranch As Global.System.Web.UI.WebControls.LinkButton


        Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
            If Not IsPostBack Then
                ' Initialize controls or load data here
                ' Example: ddlBranches.SelectedValue = "All"
            End If
        End Sub

        ' Event handler for Edit buttons
        Protected Sub btnEdit_Click(ByVal sender As Object, ByVal e As System.EventArgs)
            Dim clickedButton As LinkButton = DirectCast(sender, LinkButton)
            Dim branchName As String = clickedButton.CommandArgument
            ' TODO: Implement logic for editing the branch based on branchName
            ' For example: Response.Redirect("EditBranch.aspx?Branch=" & Server.UrlEncode(branchName))
            System.Diagnostics.Debug.WriteLine($"Edit button clicked for branch: {branchName}")
        End Sub

        ' Event handler for Delete buttons
        Protected Sub btnDelete_Click(ByVal sender As Object, ByVal e As System.EventArgs)
            Dim clickedButton As LinkButton = DirectCast(sender, LinkButton)
            Dim branchName As String = clickedButton.CommandArgument
            ' TODO: Implement logic for deleting the branch based on branchName
            ' For example: ClientScript.RegisterStartupScript(Me.GetType(), "ConfirmDelete", "alert('Are you sure you want to delete " & branchName & "?');", True)
            System.Diagnostics.Debug.WriteLine($"Delete button clicked for branch: {branchName}")
        End Sub

    End Class

