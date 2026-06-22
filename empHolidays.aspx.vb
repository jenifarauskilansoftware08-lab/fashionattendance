Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Partial Public Class empHolidays
    Inherits System.Web.UI.Page

    ' Local storage for holidays (using a shared global list from Holidays.aspx for synchronization)
    Private Property CurrentHolidays As List(Of Holidays.HolidayLedgerRecord)
        Get
            Return Holidays.GetSharedHolidays()
        End Get
        Set(ByVal value As List(Of Holidays.HolidayLedgerRecord))
            Holidays.SaveHolidays(value)
        End Set
    End Property

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            BindHolidays()
            ' Set default dates in the add holiday modal
            txtFromDate.Text = DateTime.Now.ToString("yyyy-MM-dd")
            txtToDate.Text = DateTime.Now.ToString("yyyy-MM-dd")
        End If
    End Sub

    Private Sub BindHolidays()
        rptHolidays.DataSource = CurrentHolidays.OrderBy(Function(h) h.StartDate)
        rptHolidays.DataBind()
    End Sub

    Protected Sub btnSaveHoliday_Click(ByVal sender As Object, ByVal e As EventArgs)
        If String.IsNullOrWhiteSpace(txtHolidayName.Text) OrElse
           String.IsNullOrWhiteSpace(txtFromDate.Text) OrElse
           String.IsNullOrWhiteSpace(txtToDate.Text) Then
            Exit Sub
        End If

        Try
            Dim holidayId As String = Guid.NewGuid().ToString()
            Dim branchName As String = BranchHelper.GetBranch(Request)
            Dim newHoliday As New Holidays.HolidayLedgerRecord(holidayId, txtHolidayName.Text, Date.Parse(txtFromDate.Text), Date.Parse(txtToDate.Text), Boolean.Parse(hfIsPaid.Value), branchName)

            Dim allHolidays = CurrentHolidays
            allHolidays.Add(newHoliday)
            Holidays.SaveHolidays(allHolidays)
            BindHolidays()

            ' Clear form fields
            txtHolidayName.Text = String.Empty
            txtFromDate.Text = DateTime.Now.ToString("yyyy-MM-dd")
            txtToDate.Text = DateTime.Now.ToString("yyyy-MM-dd")
            hfIsPaid.Value = "true"

            ' Close the modal
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "HideAddHolidayModal", "toggleModal(false);", True)
        Catch ex As Exception
            Response.Write("<script>alert('Error saving holiday: " & ex.Message.Replace("'", "\'") & "');</script>")
        End Try
    End Sub

    Protected Function GetPaidDisplayStyle(ByVal dataItem As Object) As String
        Dim holiday = TryCast(dataItem, Holidays.HolidayLedgerRecord)
        If holiday IsNot Nothing AndAlso holiday.IsPaid Then
            Return "display: block;"
        Else
            Return "display: none;"
        End If
    End Function

End Class


