Imports System
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports MySql.Data.MySqlClient

Partial Public Class RelievedStaffDatabase
    Inherits System.Web.UI.Page

    ' Local proxy class for JSON deserialization to avoid cross-page type dependencies
    Public Class AttendanceRecordProxy
        Public Property EmployeeId As String
        Public Property AttendanceDate As Date
        Public Property Status As String
    End Class

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        If Not IsPostBack Then
            UpdateStats()
            BindInactiveStaffTable()
        End If
    End Sub

    Private Sub UpdateStats()
        Try
            Dim db As New SqlCn()
            db.connect()

            ' Total Inactive Count
            Dim dtTotal As DataTable = db.GETDATA("SELECT COUNT(*) FROM Employees WHERE IsActive = 0")
            If dtTotal IsNot Nothing AndAlso dtTotal.Rows.Count > 0 Then
                lblTotalRelievedValue.Text = dtTotal.Rows(0)(0).ToString()
            End If

            ' This Month Inactive Count
            lblThisMonthExitsValue.Text = "0"

        Catch ex As Exception
            ' Silent fail
        End Try
    End Sub

    Private Sub BindInactiveStaffTable()
        Try
            Dim db As New SqlCn()
            db.connect()

            Dim searchTerm As String = txtSearchInput.Text.Trim().Replace("'", "''")
            Dim sql As String = "SELECT * FROM Employees WHERE IsActive = 0"

            If Not String.IsNullOrEmpty(searchTerm) Then
                sql &= $" AND (FullName LIKE '%{searchTerm}%' OR EmploymentID LIKE '%{searchTerm}%' OR OfficialNumber LIKE '%{searchTerm}%' OR Branch LIKE '%{searchTerm}%' OR Department LIKE '%{searchTerm}%')"
            End If

            sql &= " ORDER BY Id DESC"

            Dim dt As DataTable = db.GETDATA(sql)
            rptInactiveStaff.DataSource = dt
            rptInactiveStaff.DataBind()
        Catch ex As Exception
            ' Handle error
        End Try
    End Sub

    Protected Sub txtSearchInput_TextChanged(sender As Object, e As EventArgs)
        BindInactiveStaffTable()
    End Sub

    Public Function CalculateServicePeriod(dojObj As Object, Optional relievedDateObj As Object = Nothing) As String
        If dojObj Is Nothing OrElse IsDBNull(dojObj) Then Return "N/A"

        Try
            Dim doj As DateTime = Convert.ToDateTime(dojObj)
            Dim endDate As DateTime = DateTime.Now

            If relievedDateObj IsNot Nothing AndAlso Not IsDBNull(relievedDateObj) Then
                endDate = Convert.ToDateTime(relievedDateObj)
            End If

            Dim years As Integer = endDate.Year - doj.Year
            Dim months As Integer = endDate.Month - doj.Month

            If months < 0 Then
                years -= 1
                months += 12
            End If

            Dim result As String = ""
            If years > 0 Then result &= years & " yr "
            If months > 0 Then result &= months & " mo"
            If String.IsNullOrEmpty(result) Then result = "Recently joined"

            Return result
        Catch
            Return "N/A"
        End Try
    End Function

    Protected Sub rptInactiveStaff_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptInactiveStaff.ItemCommand
        Dim id As String = e.CommandArgument.ToString()
        Select Case e.CommandName
            Case "View"
                Try
                    Dim db As New SqlCn()
                    db.connect()
                    Dim dt As DataTable = db.GETDATA("SELECT * FROM Employees WHERE Id = " & id)
                    If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                        Dim row As DataRow = dt.Rows(0)
                        lblViewEmpID.Text = row("EmploymentID").ToString()
                        lblViewName.Text = row("FullName").ToString()
                        lblViewOfficialNo.Text = row("OfficialNumber").ToString()
                        lblViewBranch.Text = row("Branch").ToString()
                        lblViewDept.Text = row("Department").ToString()
                        lblViewDesig.Text = row("Designation").ToString()
                        Dim relievedDate As Object = row("RelievedDate")
                        If Not IsDBNull(relievedDate) Then
                            lblViewInactiveDate.Text = Convert.ToDateTime(relievedDate).ToString("dd/MM/yyyy")
                        Else
                            lblViewInactiveDate.Text = "Not Recorded"
                        End If
                        lblViewServicePeriod.Text = CalculateServicePeriod(row("DateOfJoining"), relievedDate)
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "PopModal", "openStaffModal();", True)
                    End If
                Catch ex As Exception
                End Try
            Case "InitiateExit"
                Try
                    Dim db As New SqlCn()
                    db.connect()
                    Dim dt As DataTable = db.GETDATA("SELECT CreateID, EmploymentID, FullName, RelievedDate, DateOfJoining, BaseSalary, OfficialNumber FROM Employees WHERE Id = " & id)
                    If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                        Dim row As DataRow = dt.Rows(0)
                        hfSelectedEmpId.Value = id
                        lblExitName.Text = row("FullName").ToString()
                        
                        ' Dynamic Mobile ID from Official Number
                        lblMobileOfficialNo.Text = If(IsDBNull(row("OfficialNumber")), "---", row("OfficialNumber").ToString())

                        ' Use the same ID logic as Attendance.aspx to ensure we match the records
                        Dim attLookupId As String = If(IsDBNull(row("CreateID")), row("EmploymentID").ToString(), row("CreateID").ToString())
                        If String.IsNullOrEmpty(attLookupId) Then attLookupId = row("EmploymentID").ToString()
                        
                        ' Date of Relieving - Auto Fetch
                        Dim rDate As Object = row("RelievedDate")
                        If Not IsDBNull(rDate) Then
                            txtRelievingDate.Text = Convert.ToDateTime(rDate).ToString("yyyy-MM-dd")
                        Else
                            txtRelievingDate.Text = DateTime.Now.ToString("yyyy-MM-dd")
                        End If

                        ' Base Salary
                        Dim salary As Object = row("BaseSalary")
                        If Not IsDBNull(salary) AndAlso IsNumeric(salary) Then
                            lblBaseSalary.Text = Convert.ToDecimal(salary).ToString("N2")
                        Else
                            lblBaseSalary.Text = "N/A"
                        End If

                        ' Joined Date Full (dd MMMM yyyy)   
                        Dim jDate As Object = row("DateOfJoining")
                        If Not IsDBNull(jDate) Then
                            lblJoinDate.Text = Convert.ToDateTime(jDate).ToString("dd MMMM yyyy")
                        Else
                            lblJoinDate.Text = "Not Recorded"
                        End If

                        ' Populate Recipients Dropdown with All Active Staff
                        ddlMobileRecipient.Items.Clear()
                        ddlMobileRecipient.Items.Add(New ListItem("Select Recipient...", ""))
                        Dim dtStaff As DataTable = db.GETDATA("SELECT FullName FROM Employees WHERE IsActive = 1 ORDER BY FullName ASC")
                        If dtStaff IsNot Nothing Then
                            For Each sRow As DataRow In dtStaff.Rows
                                ddlMobileRecipient.Items.Add(New ListItem(sRow("FullName").ToString(), sRow("FullName").ToString()))
                            Next
                        End If

                        ' Calculate Total Months for Experience Letter Eligibility
                        If Not IsDBNull(jDate) Then
                            Dim startDt As DateTime = Convert.ToDateTime(jDate)
                            Dim endDt As DateTime = DateTime.Now
                            Dim rd As Object = row("RelievedDate")
                            If Not IsDBNull(rd) Then endDt = Convert.ToDateTime(rd)

                            ' Use same logic as CalculateServicePeriod
                            Dim years As Integer = endDt.Year - startDt.Year
                            Dim months As Integer = endDt.Month - startDt.Month
                            If months < 0 Then
                                years -= 1
                                months += 12
                            End If

                            ' Store total raw months for eligibility check (1 year = 12 months)
                            Dim totalRawMonths As Integer = (years * 12) + months
                            hfTenureTotalMonths.Value = totalRawMonths.ToString()

                            ' Build Display String
                            Dim tenureDisplay As String = ""
                            If years > 0 Then tenureDisplay &= years & " yr "
                            If months > 0 Then tenureDisplay &= months & " mo"
                            If String.IsNullOrEmpty(tenureDisplay) Then tenureDisplay = "0 mo"

                            If totalRawMonths >= 12 Then
                                lblTenureMonths.Text = String.Format("Tenure: {0} (Eligible)", tenureDisplay)
                                lblTenureMonths.Style("color") = "#10b981"
                            Else
                                lblTenureMonths.Text = String.Format("Tenure: {0} (Not Eligible)", tenureDisplay)
                                lblTenureMonths.Style("color") = "#ef4444"
                            End If
                        Else
                            hfTenureTotalMonths.Value = "0"
                            lblTenureMonths.Text = "Tenure: N/A"
                        End If

                        ' --- NEW: Calculate Worked Days for the Relieving Month (Using JSON Storage) ---
                        Dim rDay As DateTime = DateTime.Now
                        If Not IsDBNull(rDate) Then rDay = Convert.ToDateTime(rDate) Else rDay = DateTime.Now

                        Dim workDaysCount As Integer = 0
                        Try
                            Dim attendanceList As New List(Of AttendanceRecordProxy)()
                            Dim filePath As String = Server.MapPath("~/App_Data/AttendanceData.json")
                            If System.IO.File.Exists(filePath) Then
                                Dim json As String = System.IO.File.ReadAllText(filePath)
                                Dim serializer As New System.Web.Script.Serialization.JavaScriptSerializer()
                                serializer.MaxJsonLength = 2147483647
                                attendanceList = serializer.Deserialize(Of List(Of AttendanceRecordProxy))(json)
                            End If

                            ' Filter for this specific employee (using CreateID/EmploymentID) and the month/year of relieving
                            workDaysCount = attendanceList.Where(Function(r)
Return Not String.IsNullOrEmpty(r.EmployeeId) AndAlso
                                       r.EmployeeId.Trim().Equals(attLookupId.Trim(), StringComparison.OrdinalIgnoreCase) AndAlso
                                       r.AttendanceDate.Month = rDay.Month AndAlso
                                       r.AttendanceDate.Year = rDay.Year AndAlso
                                       (Not String.IsNullOrEmpty(r.Status) AndAlso
                                        (r.Status.ToLower() = "present" OrElse r.Status.ToLower() = "onduty"))
                                                                 End Function).Count()
                        Catch
                            workDaysCount = 0
                        End Try

                        txtWorkedDays.Text = workDaysCount.ToString()

                        ' Calculate Recommended Amount (BaseSalary / 30 * WorkDays)
                        Dim bSalary As Decimal = 0
                        If Not IsDBNull(salary) AndAlso IsNumeric(salary) Then bSalary = Convert.ToDecimal(salary)

                        Dim dailyRate As Decimal = bSalary / 30
                        Dim recommendedAmount As Decimal = dailyRate * workDaysCount

                        txtWorkedDaysAmount.Text = recommendedAmount.ToString("N2")
                        txtOtherAmount.Text = "0.00"
                        txtExpectedPay.Text = "0.00"
                        txtTotalPayable.Text = recommendedAmount.ToString("N2")
                        chkSalaryEligible.Checked = False

                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "PopExit", "openExitModal(); toggleSalaryBreakdown();", True)
                    End If
                Catch ex As Exception
                End Try
        End Select
    End Sub

    Protected Sub btnSaveExit_Click(sender As Object, e As EventArgs) Handles btnSaveExit.Click
        Try
            Dim empId As String = hfSelectedEmpId.Value
            Dim folderPath As String = Server.MapPath("~/EmployeeDocuments/ExperienceLetters")

            ' Ensure directory exists
            If Not System.IO.Directory.Exists(folderPath) Then
                System.IO.Directory.CreateDirectory(folderPath)
            End If

            Dim expUploaded As Boolean = False
            Dim relUploaded As Boolean = False

            ' 1. Handle Experience Letter (if eligible and checked)
            If chkExpLetter.Checked AndAlso fuExpLetter.HasFile Then
                Dim expPath As String = Server.MapPath("~/EmployeeDocuments/ExperienceLetters")
                If Not System.IO.Directory.Exists(expPath) Then System.IO.Directory.CreateDirectory(expPath)

                Dim ext As String = System.IO.Path.GetExtension(fuExpLetter.FileName).ToLower()
                If ext = ".pdf" Then
                    Dim fn As String = String.Format("ExpLetter_{0}_{1}.pdf", empId, DateTime.Now.ToString("yyyyMMddHHmmss"))
                    fuExpLetter.SaveAs(System.IO.Path.Combine(expPath, fn))
                    expUploaded = True
                End If
            End If

            ' 2. Handle Relieving Document (Always available)
            If fuRelievingDoc.HasFile Then
                Dim relPath As String = Server.MapPath("~/EmployeeDocuments/RelievingOrders")
                If Not System.IO.Directory.Exists(relPath) Then System.IO.Directory.CreateDirectory(relPath)

                Dim ext As String = System.IO.Path.GetExtension(fuRelievingDoc.FileName).ToLower()
                If ext = ".pdf" Then
                    Dim fn As String = String.Format("Relieving_{0}_{1}.pdf", empId, DateTime.Now.ToString("yyyyMMddHHmmss"))
                    fuRelievingDoc.SaveAs(System.IO.Path.Combine(relPath, fn))
                    relUploaded = True
                Else
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "FormatError", "Swal.fire('Format Error', 'Documents must be in PDF format.', 'error');", True)
                    Return
                End If
            End If

            Dim successMsg As String = "Exit Protocol completed successfully for " & lblExitName.Text
            If expUploaded Or relUploaded Then
                successMsg &= " and documents have been securely uploaded."
            End If

            ' Trigger a success toast/alert and close the modal
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "SaveSuccess", "Swal.fire('Protocol Completed', '" & successMsg & "', 'success'); closeExitModal();", True)
            BindInactiveStaffTable()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "SaveError", "Swal.fire('Execution Error', '" & ex.Message.Replace("'", "\'") & "', 'error');", True)
        End Try
    End Sub
End Class



