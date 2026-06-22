Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
    Partial Public Class AdvanceLog
        Inherits System.Web.UI.Page

        ' Protected WithEvents declarations for server controls
        'Protected WithEvents addModal As HtmlGenericControl ' For the modal overlay div
        'Protected WithEvents btnAddAdvance As LinkButton ' For "ADD ADVANCE ENTRY" button (LinkButton to support icon)
        'Protected WithEvents ddlEmployee As DropDownList
        'Protected WithEvents txtDate As TextBox
        'Protected WithEvents txtAmount As TextBox
        'Protected WithEvents ddlPaymentMode As DropDownList
        'Protected WithEvents ddlDeductionStyle As DropDownList
        'Protected WithEvents txtReason As TextBox
        'Protected WithEvents btnCancel As Button
        'Protected WithEvents btnSave As Button

        Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
            If Not IsPostBack Then
                ' Initial page setup on first load
                ' Example: Populate dropdowns, load initial data
                ' ddlEmployee.Items.Add(New ListItem("Select Employee", ""))
            End If
        End Sub

        ' Event handler for the "Save Entry" button in the modal
        Protected Sub btnSave_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnSave.Click
            ' TODO: Implement logic to save the advance entry data to the database or other storage.

            ' Example of getting form values:
            Dim employee As String = ddlEmployee.SelectedValue
            Dim dateVal As String = txtDate.Text
            Dim amount As Decimal = 0
            If Decimal.TryParse(txtAmount.Text, amount) Then
                ' Amount is valid
            Else
                ' Handle invalid amount input (e.g., display a validation message)
                ' This example just proceeds, but real-world validation is needed.
            End If
            Dim paymentMode As String = ddlPaymentMode.SelectedValue
            Dim deductionStyle As String = ddlDeductionStyle.SelectedValue
            Dim reason As String = txtReason.Text

            ' For demonstration, we register a startup script to close the modal and show an alert client-side.
            Dim script As String = "closeModal(); alert('Advance entry saved successfully! (Server-side processing)');"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "SaveSuccessScript", script, True)

            ' Clear form fields (optional, depending on desired behavior after save)
            ClearFormFields()
        End Sub

        ' Helper method to clear form fields in the modal
        Private Sub ClearFormFields()
            ddlEmployee.SelectedIndex = 0 ' Select the first item or a specific default
            txtDate.Text = DateTime.Now.ToString("yyyy-MM-dd") ' Reset to current date or empty
            txtAmount.Text = ""
            ddlPaymentMode.SelectedIndex = 0
            ddlDeductionStyle.SelectedIndex = 0
            txtReason.Text = ""
        End Sub

        ' The btnAddAdvance and btnCancel buttons have OnClientClick handlers for modal interaction, 
        ' so no server-side click handlers are explicitly required unless additional server logic is needed.

    End Class



