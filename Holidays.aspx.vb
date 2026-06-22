Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Partial Public Class Holidays
    Inherits System.Web.UI.Page

    ' Persistent data store using JSON
    Private Shared ReadOnly FilePath As String = System.Web.HttpContext.Current.Server.MapPath("~/App_Data/Holidays.json")
    Private Shared _cachedHolidays As List(Of HolidayLedgerRecord)
    Private Shared _lastHolidayFileTime As DateTime = DateTime.MinValue

    Public Shared Function GetSharedHolidays() As List(Of HolidayLedgerRecord)
        Try
            If System.IO.File.Exists(FilePath) Then
                ' Cache check
                Dim currentFileTime = System.IO.File.GetLastWriteTime(FilePath)
                If _cachedHolidays IsNot Nothing AndAlso currentFileTime <= _lastHolidayFileTime Then
                    Return _cachedHolidays
                End If

                Dim json = System.IO.File.ReadAllText(FilePath)
                Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
                Dim list = js.Deserialize(Of List(Of HolidayLedgerRecord))(json)
                
                If list IsNot Nothing Then
                    For Each h In list
                        h.StartDate = h.StartDate.AddHours(4).Date
                        h.EndDate = h.EndDate.AddHours(4).Date
                    Next
                    
                    _cachedHolidays = list
                    _lastHolidayFileTime = currentFileTime
                    Return _cachedHolidays
                End If
            End If
        Catch
        End Try

        ' Fallback to defaults if file doesn't exist
        Return New List(Of HolidayLedgerRecord)()
    End Function

    ''' <summary>Centralized method to check if a specific date is a holiday for a branch.</summary>
    Public Shared Function CheckIsHoliday(targetDate As Date, empBranch As String) As HolidayLedgerRecord
        Dim holidaysList = GetSharedHolidays()
        If holidaysList Is Nothing OrElse holidaysList.Count = 0 Then Return Nothing
        
        Dim cleanEmpBranch = NormalizeBranch(empBranch)
        
        ' 1. Check for All Branches first
        Dim allBranchHoliday = holidaysList.FirstOrDefault(Function(h) targetDate.Date >= h.StartDate.Date AndAlso targetDate.Date <= h.EndDate.Date AndAlso h.BranchName.Equals("All Branches", StringComparison.OrdinalIgnoreCase))
        If allBranchHoliday IsNot Nothing Then Return allBranchHoliday

        ' 2. Check for specific branch matches with normalized comparison
        Return holidaysList.FirstOrDefault(Function(h) 
            If targetDate.Date < h.StartDate.Date OrElse targetDate.Date > h.EndDate.Date Then Return False
            
            Dim hBranch = If(h.BranchName, "")
            If hBranch.Equals("All Branches", StringComparison.OrdinalIgnoreCase) Then Return True
            
            ' Check if branch matches precisely or matches any in a comma-separated list
            Dim hBranches = hBranch.Split(","c)
            For Each b In hBranches
                If NormalizeBranch(b) = cleanEmpBranch Then Return True
            Next
            Return False
        End Function)
    End Function

    ''' <summary>Normalizes branch names for comparison by removing punctuation and spaces.</summary>
    Public Shared Function NormalizeBranch(branch As String) As String
        If String.IsNullOrEmpty(branch) Then Return ""
        ' Remove (), [], -, and spaces to handle variations like "Coimbatore (Head office)" vs "Coimbatore [Head office]"
        Return branch.Replace("(", "").Replace(")", "").Replace("[", "").Replace("]", "").Replace("-", "").Replace(" ", "").ToLower().Trim()
    End Function

    Public Shared Sub SaveHolidays(ByVal list As List(Of HolidayLedgerRecord))
        Try
            ' Ensure dates are at noon before saving to avoid timezone boundary shifts during serialization
            If list IsNot Nothing Then
                For Each h In list
                    h.StartDate = h.StartDate.Date.AddHours(12)
                    h.EndDate = h.EndDate.Date.AddHours(12)
                Next
            End If

            Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
            System.IO.File.WriteAllText(FilePath, js.Serialize(list))
            _lastHolidayFileTime = DateTime.MinValue ' Invalidate cache
        Catch
        End Try
    End Sub

    Private Property CurrentHolidays As List(Of HolidayLedgerRecord)
        Get
            Return GetSharedHolidays()
        End Get
        Set(ByVal value As List(Of HolidayLedgerRecord))
            SaveHolidays(value)
        End Set
    End Property

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs)
        If Not IsPostBack Then
            ' Set default dates in the add holiday modal
            txtFromDate.Text = DateTime.Now.ToString("yyyy-MM-dd")
            txtToDate.Text = DateTime.Now.ToString("yyyy-MM-dd")
            BindHolidays()
        End If
    End Sub

    Protected Sub ddlYearFilter_SelectedIndexChanged(ByVal sender As Object, ByVal e As EventArgs)
        BindHolidays()
    End Sub

    Private Sub BindHolidays()
        Dim selectedYear As Integer = Integer.Parse(ddlYearFilter.SelectedValue)
        BindHolidays(Integer.Parse(ddlYearFilter.SelectedValue))
    End Sub

    Private Sub BindHolidays(Optional year As Integer = 0)
        Dim list = CurrentHolidays
        If year > 0 Then
            list = list.Where(Function(h) h.StartDate.Year = year).ToList()
        End If

        ' Group related holidays for a cleaner display
        Dim groups = list.GroupBy(Function(h) New With {
            Key .Name = h.Name.Trim().ToLower(),
            Key .StartDate = h.StartDate.Date,
            Key .EndDate = h.EndDate.Date
        }).Select(Function(g) New HolidayGroupView With {
            .ID = g.First().ID,
            .Name = g.First().Name,
            .StartDate = g.Key.StartDate,
            .EndDate = g.Key.EndDate,
            .DisplayDate = g.First().DisplayDate,
            .BranchNames = If(g.Any(Function(x) x.BranchName = "All Branches"), "All Branches", String.Join(", ", g.Select(Function(x) x.BranchName).Distinct())),
            .DaysText = g.First().DaysText,
            .IsPaid = g.Any(Function(x) x.IsPaid),
            .HolidayType = If(g.Any(Function(x) x.HolidayType.ToLower().Contains("paid") AndAlso Not x.HolidayType.ToLower().Contains("unpaid")), "Paid Holiday", g.First().HolidayType)
        }).OrderBy(Function(h) h.StartDate).ToList()

        rptHolidays.DataSource = groups
        rptHolidays.DataBind()

        ' Update counts
        lblTotalHolidays.Text = list.Count.ToString()
        lblPaidHolidays.Text = list.Where(Function(h) h.IsPaid).Count().ToString()
    End Sub

    Protected Sub btnSaveHoliday_Click(ByVal sender As Object, ByVal e As EventArgs)
        If String.IsNullOrWhiteSpace(txtHolidayName.Text) OrElse
               String.IsNullOrWhiteSpace(txtFromDate.Text) OrElse
               String.IsNullOrWhiteSpace(txtToDate.Text) Then
            Exit Sub
        End If

        Try
            Dim isEdit As Boolean = Not String.IsNullOrEmpty(hfEditHolidayId.Value)

            Dim selectedType As String = ddlHolidayType.SelectedValue
            Dim isPaid As Boolean = (selectedType = "Paid Holiday")

            Dim branchListString As String = hfSelectedBranches.Value
            Dim selectedBranches As String() = If(String.IsNullOrEmpty(branchListString), {ddlModalBranch.SelectedValue}, branchListString.Split(","c))

            ' Load all current holidays once
            Dim allHolidays = GetSharedHolidays()
            Dim uniqueBranches = selectedBranches.Where(Function(b) Not String.IsNullOrWhiteSpace(b)).Distinct().ToList()
            If uniqueBranches.Contains("All Branches") Then
                uniqueBranches = New List(Of String) From {"All Branches"}
            End If

            If isEdit Then
                ' Identify the old group by starting from the specific record ID being edited
                Dim targetId = hfEditHolidayId.Value
                Dim targetRec = allHolidays.FirstOrDefault(Function(h) h.ID = targetId)

                If targetRec IsNot Nothing Then
                    ' Find all records that were part of this group (matching name and dates of the target)
                    Dim groupToDelete = allHolidays.Where(Function(h) _
                        String.Equals(h.Name, targetRec.Name) AndAlso _
                        h.StartDate.Date = targetRec.StartDate.Date AndAlso _
                        h.EndDate.Date = targetRec.EndDate.Date).ToList()

                    ' Remove all records in this group
                    For Each h In groupToDelete
                        allHolidays.Remove(h)
                    Next
                End If
            End If

            ' Parse new dates robustly from the input (TextMode=Date sends yyyy-MM-dd)
            Dim fromDate As Date, toDate As Date
            If Not Date.TryParseExact(txtFromDate.Text, "yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, fromDate) Then
                ' Fallback to standard parse if exact fails
                fromDate = Date.Parse(txtFromDate.Text)
            End If
            If Not Date.TryParseExact(txtToDate.Text, "yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, toDate) Then
                toDate = Date.Parse(txtToDate.Text)
            End If

            ' Add new records for each unique branch in the selection
            For Each branch In uniqueBranches
                ' Prevent duplicates for the same branch, name, and date
                Dim exists = allHolidays.Any(Function(h) _
                    String.Equals(h.Name.Trim(), txtHolidayName.Text.Trim(), StringComparison.OrdinalIgnoreCase) AndAlso _
                    h.StartDate.Date = fromDate.Date AndAlso _
                    h.EndDate.Date = toDate.Date AndAlso _
                    String.Equals(h.BranchName, branch, StringComparison.OrdinalIgnoreCase))

                If Not exists Then
                    Dim newHoliday As New HolidayLedgerRecord(Guid.NewGuid().ToString(), txtHolidayName.Text.Trim(), fromDate, toDate, isPaid, branch, selectedType)
                    allHolidays.Add(newHoliday)
                End If
            Next

            SaveHolidays(allHolidays)
            BindHolidays()

            ' Clear form fields
            txtHolidayName.Text = String.Empty
            txtFromDate.Text = DateTime.Now.ToString("yyyy-MM-dd")
            txtToDate.Text = DateTime.Now.ToString("yyyy-MM-dd")
            hfEditHolidayId.Value = String.Empty
            ddlModalBranch.SelectedIndex = 0
            ddlHolidayType.SelectedIndex = 0

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "HideModal", "toggleModal(false); alert('Holiday saved successfully!');", True)
        Catch ex As Exception
            Response.Write("<script>alert('Error: " & ex.Message.Replace("'", "\'") & "');</script>")
        End Try
    End Sub

    Public Sub rptHolidays_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptHolidays.ItemCommand
        If e.CommandName = "EditHoliday" Then
            Dim holidayId As String = e.CommandArgument.ToString()
            Dim holiday = CurrentHolidays.FirstOrDefault(Function(h) h.ID = holidayId)

            If holiday IsNot Nothing Then
                hfEditHolidayId.Value = holiday.ID
                hfOldName.Value = holiday.Name
                hfOldFrom.Value = holiday.StartDate.ToString("yyyy-MM-dd")
                hfOldTo.Value = holiday.EndDate.ToString("yyyy-MM-dd")

                txtHolidayName.Text = holiday.Name
                txtFromDate.Text = holiday.StartDate.ToString("yyyy-MM-dd")
                txtToDate.Text = holiday.EndDate.ToString("yyyy-MM-dd")
                ddlHolidayType.SelectedValue = If(String.IsNullOrEmpty(holiday.HolidayType), If(holiday.IsPaid, "Paid Holiday", "Unpaid Holiday"), holiday.HolidayType)

                ' Find ALL branches currently associated with this holiday (same name and dates)
                Dim relatedBranches = CurrentHolidays.Where(Function(h) String.Equals(h.Name, holiday.Name, StringComparison.OrdinalIgnoreCase) AndAlso h.StartDate.Date = holiday.StartDate.Date AndAlso h.EndDate.Date = holiday.EndDate.Date).Select(Function(h) h.BranchName).Distinct().ToList()
                Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
                Dim branchesJson = serializer.Serialize(relatedBranches)

                lblModalHeader.Text = "Edit Holiday"

                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowModal", "setBranchRows(" & branchesJson & "); toggleModal(true);", True)
            End If
        ElseIf e.CommandName = "DeleteHoliday" Then
            Dim holidayId As String = e.CommandArgument.ToString()
            Dim allHolidays = GetSharedHolidays()
            Dim targetRec = allHolidays.FirstOrDefault(Function(h) h.ID = holidayId)

            If targetRec IsNot Nothing Then
                ' Remove all records in the same group (same name and dates)
                allHolidays.RemoveAll(Function(h) _
                    String.Equals(h.Name, targetRec.Name) AndAlso _
                    h.StartDate.Date = targetRec.StartDate.Date AndAlso _
                    h.EndDate.Date = targetRec.EndDate.Date)

                SaveHolidays(allHolidays)
                BindHolidays()
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "DeleteSuccess", "alert('Holiday deleted successfully!');", True)
            End If
        End If
    End Sub

    Public Function GetPaidBadgeClass(ByVal isPaidObj As Object) As String
        If isPaidObj IsNot Nothing AndAlso CBool(isPaidObj) Then
            Return "paid-badge"
        End If
        Return "paid-badge hidden"
    End Function

    Public Function IsHolidayEditable(ByVal endDateObj As Object) As Boolean
        If endDateObj IsNot Nothing AndAlso IsDate(endDateObj) Then
            Dim endDate As Date = CDate(endDateObj)
            Return endDate.Date >= DateTime.Today
        End If
        Return True
    End Function

    Public Class HolidayGroupView
        Public Property ID As String
        Public Property Name As String
        Public Property StartDate As Date
        Public Property EndDate As Date
        Public Property DisplayDate As String
        Public Property BranchNames As String
        Public Property DaysText As String
        Public Property IsPaid As Boolean
        Public Property HolidayType As String
    End Class

    <Serializable()>
    Public Class HolidayLedgerRecord
        Public Property ID As String
        Public Property Name As String
        Public Property StartDate As Date
        Public Property EndDate As Date
        Public Property IsPaid As Boolean
        Public Property BranchName As String
        Public Property HolidayType As String

        Public Sub New()
        End Sub

        Public Sub New(idVal As String, nameVal As String, fromVal As Date, toVal As Date, paidVal As Boolean, branchVal As String, Optional typeVal As String = "Paid Holiday")
            Me.ID = idVal
            Me.Name = nameVal
            Me.StartDate = fromVal
            Me.EndDate = toVal
            Me.IsPaid = paidVal
            Me.BranchName = branchVal
            Me.HolidayType = typeVal
        End Sub

        Public ReadOnly Property DisplayDate As String
            Get
                Return Me.StartDate.ToString("dd-MM-yyyy") & " - " & Me.EndDate.ToString("dd-MM-yyyy")
            End Get
        End Property

        Public ReadOnly Property DaysCount As Integer
            Get
                Dim diff As TimeSpan = Me.EndDate.Subtract(Me.StartDate)
                Return CInt(diff.TotalDays) + 1
            End Get
        End Property

        Public ReadOnly Property DaysText As String
            Get
                Dim days As Integer = DaysCount
                Return If(days = 1, "1 Day", days.ToString() & " Days")
            End Get
        End Property
    End Class
End Class
