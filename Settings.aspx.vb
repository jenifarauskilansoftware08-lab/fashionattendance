Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
    Partial Public Class Settings
        Inherits System.Web.UI.Page

        '' Declare controls from Default.aspx with WithEvents to handle events if needed
        'Protected WithEvents form1 As HtmlForm
        'Protected WithEvents divPageHeader As HtmlGenericControl
        'Protected WithEvents lblPageTitle As Label
        'Protected WithEvents lblPageDescription As Label
        'Protected WithEvents divSettingsGrid As HtmlGenericControl

        '' Profile Card Controls
        'Protected WithEvents divProfileCard As HtmlGenericControl
        'Protected WithEvents divProfileIcon As HtmlGenericControl
        'Protected WithEvents litProfileIcon As Literal
        'Protected WithEvents lblProfileTitle As Label
        'Protected WithEvents lblProfileDescription As Label
        'Protected WithEvents lnkProfileView As HyperLink
        'Protected WithEvents litProfileViewIcon As Literal

        '' Branch Management Card Controls
        'Protected WithEvents divBranchManagementCard As HtmlGenericControl
        'Protected WithEvents divBranchManagementIcon As HtmlGenericControl
        'Protected WithEvents litBranchManagementIcon As Literal
        'Protected WithEvents lblBranchManagementTitle As Label
        'Protected WithEvents lblBranchManagementDescription As Label
        'Protected WithEvents lnkBranchManagementView As HyperLink
        'Protected WithEvents litBranchManagementViewIcon As Literal

        '' Register New Branch Card Controls
        'Protected WithEvents divRegisterNewBranchCard As HtmlGenericControl
        'Protected WithEvents divRegisterNewBranchIcon As HtmlGenericControl
        'Protected WithEvents litRegisterNewBranchIcon As Literal
        'Protected WithEvents lblRegisterNewBranchTitle As Label
        'Protected WithEvents lblRegisterNewBranchDescription As Label
        'Protected WithEvents lnkRegisterNewBranchView As HyperLink
        'Protected WithEvents litRegisterNewBranchViewIcon As Literal

        '' Attendance Hub Customization Card Controls
        'Protected WithEvents divAttendanceHubCard As HtmlGenericControl
        'Protected WithEvents divAttendanceHubIcon As HtmlGenericControl
        'Protected WithEvents litAttendanceHubIcon As Literal
        'Protected WithEvents lblAttendanceHubTitle As Label
        'Protected WithEvents lblAttendanceHubDescription As Label
        'Protected WithEvents lnkAttendanceHubView As HyperLink
        'Protected WithEvents litAttendanceHubViewIcon As Literal

        '' Statutory & Finance Rules Card Controls
        'Protected WithEvents divStatutoryFinanceCard As HtmlGenericControl
        'Protected WithEvents divStatutoryFinanceIcon As HtmlGenericControl
        'Protected WithEvents litStatutoryFinanceIcon As Literal
        'Protected WithEvents lblStatutoryFinanceTitle As Label
        'Protected WithEvents lblStatutoryFinanceDescription As Label
        'Protected WithEvents lnkStatutoryFinanceView As HyperLink
        'Protected WithEvents litStatutoryFinanceViewIcon As Literal

        '' Weekends & Paid Leaves Card Controls
        'Protected WithEvents divWeekendsLeavesCard As HtmlGenericControl
        'Protected WithEvents divWeekendsLeavesIcon As HtmlGenericControl
        'Protected WithEvents litWeekendsLeavesIcon As Literal
        'Protected WithEvents lblWeekendsLeavesTitle As Label
        'Protected WithEvents lblWeekendsLeavesDescription As Label
        'Protected WithEvents lnkWeekendsLeavesView As HyperLink
        'Protected WithEvents litWeekendsLeavesViewIcon As Literal

        '' Data Visibility Card Controls
        'Protected WithEvents divDataVisibilityCard As HtmlGenericControl
        'Protected WithEvents divDataVisibilityIcon As HtmlGenericControl
        'Protected WithEvents litDataVisibilityIcon As Literal
        'Protected WithEvents lblDataVisibilityTitle As Label
        'Protected WithEvents lblDataVisibilityDescription As Label
        'Protected WithEvents lnkDataVisibilityView As HyperLink
        'Protected WithEvents litDataVisibilityViewIcon As Literal

        ''' <summary>
        ''' Handles the Load event of the Page.
        ''' </summary>
        ''' <param name="sender">The source of the event.</param>
        ''' <param name="e">The <see cref="EventArgs"/> instance containing the event data.</param>
        Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
            ' Enforce Admin Access
            Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
            If Not UserHelper.IsAdmin(userId) Then
                If userId <> "" Then
                    Response.Redirect("empDashboard.aspx")
                Else
                    Response.Redirect("Login.aspx")
                End If
                Return
            End If

            ' Code to run only on the initial page load (not postbacks)
            If Not IsPostBack Then
                ' Initialization logic here
            End If
        End Sub

        ' Add event handlers for interactive controls here if they were present.
        ' Example for a button click:
        ' Protected Sub btnExample_Click(sender As Object, e As EventArgs) Handles btnExample.Click
        '     ' TODO: Implement button click logic here
        ' End Sub

    End Class

