Option Strict On
Option Explicit On
Partial Public Class HalfDayLedger

    Protected WithEvents smp As Global.System.Web.UI.ScriptManagerProxy
    Protected WithEvents btnExport As Global.System.Web.UI.WebControls.LinkButton
    Protected WithEvents btnRefresh As Global.System.Web.UI.WebControls.LinkButton
    Protected WithEvents litTotalHalfDays As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litDateRange As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litDateRangeSub As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litPaidHalfDays As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litTotalDeductions As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litAvgDeduction As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents upFilters As Global.System.Web.UI.UpdatePanel
    Protected WithEvents ddlEmployeesFilter As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents txtStartDateFilter As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents txtEndDateFilter As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents btnClearFilters As Global.System.Web.UI.WebControls.LinkButton
    Protected WithEvents txtSearch As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents litShowingRecords As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents upTable As Global.System.Web.UI.UpdatePanel
    Protected WithEvents rptHalfDayLedger As Global.System.Web.UI.WebControls.Repeater

    Protected WithEvents viewModalOverlay As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents litModalAvatar As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents lblModalEmpName As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalEmpId As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalReqNo As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalDate As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalTiming As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalDedStatus As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalDeduction As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalApprovedBy As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalReason As Global.System.Web.UI.WebControls.Label

End Class
