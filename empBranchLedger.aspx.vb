Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Text
    Partial Public Class empBranchLedger
        Inherits System.Web.UI.Page

        '' Declare server controls as Protected WithEvents
        'Protected WithEvents form1 As HtmlForm
        'Protected WithEvents ExportCSVLinkButton As LinkButton
        'Protected WithEvents PrintPageLinkButton As LinkButton

        Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
            If Not IsPostBack Then
                ' Initial page setup, if any. For this static page, no specific data loading is required.
            End If
        End Sub

        Protected Sub ExportCSVLinkButton_Click(ByVal sender As Object, ByVal e As EventArgs) Handles ExportCSVLinkButton.Click
            ' TODO: Implement server-side CSV export logic.
            ' This example manually constructs the CSV content based on the static HTML data.
            ' In a real-world scenario, you would retrieve this data from a database or a service.

            Dim csvContent As New StringBuilder()

            ' CSV Header
            csvContent.AppendLine("Branch Name,Location,Branch Owner,Phone Number,Payment Method,Monthly Rent")

            ' Data rows (hardcoded to match the static content in Default.aspx)
            csvContent.AppendLine("""Head Office""" & "," & """New York, NY""" & "," & """Guna G""" & "," & """+1 (555) 123-4567""" & "," & """Bank Transfer""" & "," & """5000""")
            csvContent.AppendLine("""Downtown Branch""" & "," & """Manhattan, NY""" & "," & """John Doe""" & "," & """+1 (555) 987-6543""" & "," & """Bank Transfer""" & "," & """4200""")
            csvContent.AppendLine("""Westside Branch""" & "," & """Jersey City, NJ""" & "," & """Jane Smith""" & "," & """+1 (555) 456-7890""" & "," & """Cash""" & "," & """3500""")

            ' Set response headers to trigger a CSV download
            Response.Clear()
            Response.Buffer = True
            Response.AddHeader("content-disposition", "attachment;filename=branch_ledger_export.csv")
            Response.Charset = ""
            Response.ContentType = "application/text" ' Or "text/csv" depending on client interpretation
            Response.Output.Write(csvContent.ToString())
            Response.Flush()
            Response.End()
        End Sub

        ' The PrintPageLinkButton uses OnClientClick="window.print(); return false;" for client-side printing.
        ' Therefore, a server-side Click event handler is not required for this button.

    End Class



