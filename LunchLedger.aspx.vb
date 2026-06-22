Imports System
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Collections.Generic
Imports System.Globalization
Partial Public Class LunchLedger
    Inherits System.Web.UI.Page

    ' Declare server controls with WithEvents
    ' Controls are defined in LunchLedger.aspx.designer.vb

    ' Private properties to hold application state
    Private Property CurrentDate As Date
        Get
            If Session("CurrentDate") Is Nothing Then
                Return New Date(DateTime.Now.Year, DateTime.Now.Month, 1) ' Default to current month
            Else
                Return CType(Session("CurrentDate"), Date)
            End If
        End Get
        Set(value As Date)
            Session("CurrentDate") = value
        End Set
    End Property

    ' We don't need LunchData dictionary anymore since we use AttendanceData.

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            ' Initial load logic
            Attendance.InitializeData()
            If Session("CurrentDate") Is Nothing Then
                CurrentDate = Date.Today
            End If
            BindLedgerData()
        End If
    End Sub

    ' Binds the ledger data to the Repeater controls
    Private Sub BindLedgerData()
        periodDisplayLabel.Text = CurrentDate.ToString("MMMM yyyy")

        ' Bind Day Headers
        Dim daysInMonth As Integer = Date.DaysInMonth(CurrentDate.Year, CurrentDate.Month)
        Dim dayHeaders As New List(Of Object)()
        For dayNum As Integer = 1 To 31
            If dayNum <= daysInMonth Then
                Dim dateObj As New Date(CurrentDate.Year, CurrentDate.Month, dayNum)
                dayHeaders.Add(New With {
                    .DayName = dateObj.ToString("ddd", New CultureInfo("en-US")).ToUpper(),
                    .DayNumber = dayNum.ToString(),
                    .CssClass = "" ' Not hidden
                })
            Else
                dayHeaders.Add(New With {
                    .DayName = "",
                    .DayNumber = dayNum.ToString(),
                    .CssClass = "hidden-col" ' Hidden day
                })
            End If
        Next
        dayHeaderRepeater.DataSource = dayHeaders
        dayHeaderRepeater.DataBind()

        employeeRepeater.DataSource = Attendance.Employees
        employeeRepeater.DataBind()
    End Sub

    Protected Sub EmployeeRepeater_ItemDataBound(sender As Object, e As RepeaterItemEventArgs) Handles employeeRepeater.ItemDataBound
        If e.Item.ItemType = ListItemType.Item OrElse e.Item.ItemType = ListItemType.AlternatingItem Then
            Dim currentEmployee = CType(e.Item.DataItem, Employee)
            Dim employeeDayRepeater As Repeater = CType(e.Item.FindControl("employeeDayRepeater"), Repeater)

            Dim daysInMonth As Integer = Date.DaysInMonth(CurrentDate.Year, CurrentDate.Month)
            Dim employeeDayStatus As New List(Of Object)()

            For dayNum As Integer = 1 To 31
                Dim loopDate As Date
                Dim isLunchTaken As Boolean = False
                Dim fullDate As String = "N/A"

                If dayNum <= daysInMonth Then
                    loopDate = New Date(CurrentDate.Year, CurrentDate.Month, dayNum)
                    fullDate = loopDate.ToString("yyyy-MM-dd")

                    ' Check global data
                    Dim rec = Attendance.AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = currentEmployee.Id AndAlso r.AttendanceDate.Date = loopDate.Date)
                    If rec IsNot Nothing AndAlso rec.IsLunchTaken Then
                        isLunchTaken = True
                    End If
                End If

                employeeDayStatus.Add(New With {
                    .DayNumber = dayNum,
                    .FullDate = fullDate,
                    .EmployeeId = currentEmployee.Id,
                    .EmployeeName = currentEmployee.Name,
                    .IsLunchTaken = isLunchTaken,
                    .CssClass = If(dayNum > daysInMonth, "hidden-col", "")
                })
            Next

            employeeDayRepeater.DataSource = employeeDayStatus
            employeeDayRepeater.DataBind()
        End If
    End Sub

    Protected Sub PrevButton_Click(sender As Object, e As EventArgs) Handles prevButton.Click
        CurrentDate = CurrentDate.AddMonths(-1)
        BindLedgerData()
    End Sub

    Protected Sub NextButton_Click(sender As Object, e As EventArgs) Handles nextButton.Click
        CurrentDate = CurrentDate.AddMonths(1)
        BindLedgerData()
    End Sub

    Protected Sub SaveButton_Click(sender As Object, e As EventArgs) Handles saveButton.Click
        Dim employeeId As String = hdnActiveEmpId.Value
        Dim employeeName As String = hdnActiveEmpName.Value
        Dim dateString As String = hdnActiveDateStr.Value
        Dim pillClientId As String = hdnActivePillClientId.Value

        Dim targetDate As Date
        If Date.TryParse(dateString, targetDate) Then
            Dim rec = Attendance.AttendanceData.FirstOrDefault(Function(r) r.EmployeeId = employeeId AndAlso r.AttendanceDate.Date = targetDate.Date)

            If rec IsNot Nothing Then
                rec.IsLunchTaken = Not rec.IsLunchTaken
                If rec.IsLunchTaken Then
                    Dim dtStart As DateTime
                    Dim dtEnd As DateTime
                    If DateTime.TryParse(startTimeTextBox.Text, dtStart) Then
                        rec.LunchStartTime = dtStart.ToString("hh:mm tt")
                    Else
                        rec.LunchStartTime = startTimeTextBox.Text
                    End If

                    If DateTime.TryParse(endTimeTextBox.Text, dtEnd) Then
                        rec.LunchEndTime = dtEnd.ToString("hh:mm tt")
                    Else
                        rec.LunchEndTime = endTimeTextBox.Text
                    End If
                Else
                    rec.LunchStartTime = ""
                    rec.LunchEndTime = ""
                End If
            Else
                Dim dtStart As DateTime
                Dim dtEnd As DateTime
                Dim startStr As String = startTimeTextBox.Text
                Dim endStr As String = endTimeTextBox.Text

                If DateTime.TryParse(startStr, dtStart) Then startStr = dtStart.ToString("hh:mm tt")
                If DateTime.TryParse(endStr, dtEnd) Then endStr = dtEnd.ToString("hh:mm tt")

                Dim newRec As New AttendanceRecord() With {
                    .EmployeeId = employeeId,
                    .AttendanceDate = targetDate.Date,
                    .Status = "present",
                    .IsLunchTaken = True,
                    .LunchStartTime = startStr,
                    .LunchEndTime = endStr
                }
                Attendance.AttendanceData.Add(newRec)
            End If
            
            Attendance.SaveDataToFile()
        End If

        ' Rebind to update the UI with new status
        BindLedgerData()

        ' Close the modal client-side after postback
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "closeModalScript", "closeModal();", True)
    End Sub

    Protected Function GetModalOnClick(employeeId As Object, employeeName As Object, fullDate As Object) As String
        If fullDate IsNot Nothing AndAlso fullDate.ToString() <> "N/A" Then
            Return String.Format("openModal(this.id, '{0}', '{1}', '{2}');", employeeId, employeeName, fullDate)
        End If
        Return ""
    End Function

End Class


