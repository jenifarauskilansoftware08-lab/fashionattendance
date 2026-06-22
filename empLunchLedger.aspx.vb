Imports System
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Collections.Generic
Imports System.Globalization
    Partial Public Class empLunchLedger
        Inherits System.Web.UI.Page

        ' Declare server controls with WithEvents
        ' Controls are defined in empLunchLedger.aspx.designer.vb

        ' Private properties to hold application state
        Private Property CurrentDate As Date
            Get
                If Session("CurrentDate") Is Nothing Then
                    Return New Date(2026, 2, 1) ' Default to February 2026
                Else
                    Return CType(Session("CurrentDate"), Date)
                End If
            End Get
            Set(value As Date)
                Session("CurrentDate") = value
            End Set
        End Property

        ' Store lunch data as a dictionary: Key = "EmployeeName-YYYY-MM-DD", Value = IsTaken
        Private Property LunchData As Dictionary(Of String, Boolean)
            Get
                If Session("LunchData") Is Nothing Then
                    Return New Dictionary(Of String, Boolean)()
                Else
                    Return CType(Session("LunchData"), Dictionary(Of String, Boolean))
                End If
            End Get
            Set(value As Dictionary(Of String, Boolean))
                Session("LunchData") = value
            End Set
        End Property

        Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
            If Not IsPostBack Then
                ' Initial load logic
                If Session("CurrentDate") Is Nothing Then
                    CurrentDate = New Date(2026, 2, 1) ' Set initial date only once
                End If
                If Session("LunchData") Is Nothing Then
                    LunchData = New Dictionary(Of String, Boolean)() ' Initialize lunch data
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

            ' Filter Employee Data based on logged in user
            Dim userId As String = If(Session("UserId") IsNot Nothing, Session("UserId").ToString(), "")
            Dim allEmployees As New List(Of Employee) From {
                New Employee("Sophia Chen", "Senior Frontend Lead", "SC", "avatar-box-blue"),
                New Employee("Marcus Miller", "Product Designer", "MM", "avatar-box-orange"),
                New Employee("Elena Rodriguez", "HR Specialist", "ER", "avatar-box-purple"),
                New Employee("James Wilson", "Cloud Architect", "JW", "avatar-box-green"),
                New Employee("Amelia Taylor", "Marketing Lead", "AT", "avatar-box-red"),
                New Employee("HRFDYL", "HRFDYL", "HF", "avatar-box-grey")
            }
            
            ' Find the logged-in employee by ID (or name in this mock)
            ' Using current UserId as the name for now as IDs aren't in this mock list
            Dim employees = allEmployees.Where(Function(e) e.Name.Equals(userId, StringComparison.OrdinalIgnoreCase)).ToList()
            If employees.Count = 0 Then
                ' If not found, create a placeholder for the current user
                employees.Add(New Employee(userId, "Employee", "U", "avatar-box-grey"))
            End If

            employeeRepeater.DataSource = employees
            employeeRepeater.DataBind()
        End Sub

        Protected Sub EmployeeRepeater_ItemDataBound(sender As Object, e As RepeaterItemEventArgs) Handles employeeRepeater.ItemDataBound
            If e.Item.ItemType = ListItemType.Item OrElse e.Item.ItemType = ListItemType.AlternatingItem Then
                Dim currentEmployee As Employee = CType(e.Item.DataItem, Employee)
                Dim employeeDayRepeater As Repeater = CType(e.Item.FindControl("employeeDayRepeater"), Repeater)

                Dim daysInMonth As Integer = Date.DaysInMonth(CurrentDate.Year, CurrentDate.Month)
                Dim employeeDayStatus As New List(Of Object)()

                For dayNum As Integer = 1 To 31
                    Dim fullDate As String = String.Format("{0}-{1:D2}-{2:D2}", CurrentDate.Year, CurrentDate.Month, dayNum)
                    Dim isLunchTaken As Boolean = False
                    If LunchData.ContainsKey(currentEmployee.Name & "-" & fullDate) Then
                        isLunchTaken = LunchData(currentEmployee.Name & "-" & fullDate)
                    End If

                    employeeDayStatus.Add(New With {
                        .DayNumber = dayNum,
                        .FullDate = fullDate,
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
            Dim employeeName As String = hdnActiveEmpName.Value
            Dim dateString As String = hdnActiveDateStr.Value
            Dim pillClientId As String = hdnActivePillClientId.Value

            ' Dummy save logic: toggle status for now
            Dim key As String = employeeName & "-" & dateString
            If LunchData.ContainsKey(key) Then
                LunchData(key) = Not LunchData(key) ' Toggle status
            Else
                LunchData.Add(key, True) ' Mark as taken
            End If

            ' Rebind to update the UI with new status
            BindLedgerData()

            ' Close the modal client-side after postback
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "closeModalScript", "closeModal();", True)
        End Sub

        Protected Function GetModalOnClick(employeeName As Object, fullDate As Object) As String
            Return String.Format("openModal(this.id, '{0}', '{1}');", employeeName, fullDate)
        End Function

        ' Helper class for employee data
        <Serializable()>
        Private Class Employee
            Public Property Name As String
            Public Property Role As String
            Public Property AvatarInitials As String
            Public Property AvatarCssClass As String

            Public Sub New(name As String, role As String, initials As String, cssClass As String)
                Me.Name = name
                Me.Role = role
                Me.AvatarInitials = initials
                Me.AvatarCssClass = cssClass
            End Sub
        End Class

    End Class


