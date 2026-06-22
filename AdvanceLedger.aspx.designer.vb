Option Strict On
Option Explicit On

Partial Public Class AdvanceLedger

    Protected WithEvents ddlFilterEmployee As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents txtFilterFromDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents txtFilterToDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents btnExport As Global.System.Web.UI.WebControls.LinkButton

    Protected WithEvents litTotalRecords As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litDateRange As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litDateRangeSub As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litTotalAmount As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litAvgAmount As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litApprovedCount As Global.System.Web.UI.WebControls.Literal

    Protected WithEvents ledgerTableBody As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents rptAdvanceEntries As Global.System.Web.UI.WebControls.Repeater

    Protected WithEvents viewModalOverlay As Global.System.Web.UI.WebControls.Panel
    Protected WithEvents litModalAvatar As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents lblModalEmpName As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalEmpId As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalReqNo As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalAmount As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalRepayPeriod As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalMode As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalReason As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalRequestedOn As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalApprovedBy As Global.System.Web.UI.WebControls.Label
End Class
