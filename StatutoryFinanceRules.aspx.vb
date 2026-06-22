Imports System
Imports System.Web.UI
Imports System.Web.UI.WebControls
    Partial Public Class StatutoryFinanceRules
        Inherits System.Web.UI.Page

        '' --- Control Declarations for Default.aspx ---
        'Protected WithEvents PageHeaderLabel As Label
        'Protected WithEvents PageHeaderDescriptionLabel As Label
        'Protected WithEvents SectionTitleLabel As Label
        'Protected WithEvents BtnCloseLink As HyperLink
        'Protected WithEvents EsiEmployeeLabel As Label
        'Protected WithEvents EsiEmployeeTextBox As TextBox
        'Protected WithEvents EsiEmployerLabel As Label
        'Protected WithEvents EsiEmployerTextBox As TextBox
        'Protected WithEvents PfEmployeeLabel As Label
        'Protected WithEvents PfEmployeeTextBox As TextBox
        'Protected WithEvents PfEmployerLabel As Label
        'Protected WithEvents PfEmployerTextBox As TextBox
        'Protected WithEvents CorporateUanLabel As Label
        'Protected WithEvents CorporateUanTextBox As TextBox
        'Protected WithEvents BtnSaveSettings As LinkButton ' Using LinkButton to allow inner HTML for icon

        ' --- Page Lifecycle Events ---
        Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
            If Not IsPostBack Then
                ' Initialize data or UI elements on first page load
                Dim rules = StatutoryRulesHelper.Load()
                EsiEmployeeTextBox.Text = rules.EsiEmployeeRate.ToString("0.##")
                EsiEmployerTextBox.Text = rules.EsiEmployerRate.ToString("0.##")
                PfEmployeeTextBox.Text = rules.PfEmployeeRate.ToString("0.##")
                PfEmployerTextBox.Text = rules.PfEmployerRate.ToString("0.##")
                CorporateUanTextBox.Text = rules.CorporateUan
            End If
        End Sub

        ' --- Event Handlers ---
        Protected Sub BtnSaveSettings_Click(ByVal sender As Object, ByVal e As EventArgs) Handles BtnSaveSettings.Click
            ' Retrieve values from textboxes and save
            Dim rules As New StatutoryRules()
            Decimal.TryParse(EsiEmployeeTextBox.Text, rules.EsiEmployeeRate)
            Decimal.TryParse(EsiEmployerTextBox.Text, rules.EsiEmployerRate)
            Decimal.TryParse(PfEmployeeTextBox.Text, rules.PfEmployeeRate)
            Decimal.TryParse(PfEmployerTextBox.Text, rules.PfEmployerRate)
            rules.CorporateUan = CorporateUanTextBox.Text

            StatutoryRulesHelper.Save(rules)
            
            ' Close page/Redirect after save
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "SaveAlert", "alert('Statutory & Finance rules saved successfully!'); window.location='Settings.aspx';", True)
        End Sub

    End Class

