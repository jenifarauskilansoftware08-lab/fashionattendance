Option Strict On
Option Explicit On

Partial Public Class empTimeChangeLedger

    Protected WithEvents txtFilterFromDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents txtFilterToDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents btnExport As Global.System.Web.UI.WebControls.LinkButton

    Protected WithEvents litTotalRequests As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litApprovedCount As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litPendingCount As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litRejectedCount As Global.System.Web.UI.WebControls.Literal

    Protected WithEvents rptTimeChangeEntries As Global.System.Web.UI.WebControls.Repeater

End Class
