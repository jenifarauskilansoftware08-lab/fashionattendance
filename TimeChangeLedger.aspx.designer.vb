Option Strict On
Option Explicit On

Partial Public Class TimeChangeLedger

    Protected WithEvents ddlFilterEmployee As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents txtFilterFromDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents txtFilterToDate As Global.System.Web.UI.WebControls.TextBox
    Protected WithEvents btnExport As Global.System.Web.UI.WebControls.LinkButton

    Protected WithEvents litTotalRecords As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litDateRange As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litDateRangeSub As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litPresentChanges As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litAbsentChanges As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents litApprovedCount As Global.System.Web.UI.WebControls.Literal

    Protected WithEvents ledgerTableBody As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents rptTimeChangeEntries As Global.System.Web.UI.WebControls.Repeater

    Protected WithEvents viewModalOverlay As Global.System.Web.UI.WebControls.Panel
    Protected WithEvents litModalAvatar As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents lblModalEmpName As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalEmpId As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalReqNo As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalDate As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalType As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalRequestedOn As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalCurrentTimes As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalNewTimes As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalApprovedBy As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblModalReason As Global.System.Web.UI.WebControls.Label
End Class
