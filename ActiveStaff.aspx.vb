Imports System.Web.UI.WebControls
Imports MySql.Data.MySqlClient
Imports System.Data
Imports System.Collections.Generic
Imports System.IO
Imports System.Net
Imports System.Text

Partial Public Class ActiveStaff
    Inherits System.Web.UI.Page

    Private _isViewOpened As Boolean = False
    Private _isBranchOpened As Boolean = False

    Protected WithEvents hfFaceDescriptor As Global.System.Web.UI.WebControls.HiddenField

    Protected Function GetStatusDisplayName(ByVal isActive As Object) As String
        Try
            Return If(Convert.ToBoolean(isActive), "Active", "Inactive")
        Catch
            Return "N/A"
        End Try
    End Function

    Protected Function GetStatusClass(ByVal isActive As Object) As String
        Try
            Return If(Convert.ToBoolean(isActive), "active", "inactive")
        Catch
            Return "inactive"
        End Try
    End Function

    Protected Function GetRelievedDateDisplay(ByVal isActive As Object, ByVal relievedDate As Object, ByVal joinDate As Object) As String
        Try
            If Not Convert.ToBoolean(isActive) Then
                Dim displayDate As String = ""
                If Not IsDBNull(relievedDate) Then
                    displayDate = Convert.ToDateTime(relievedDate).ToString("dd/MM/yyyy")
                ElseIf Not IsDBNull(joinDate) Then
                    displayDate = Convert.ToDateTime(joinDate).ToString("dd/MM/yyyy")
                End If

                If Not String.IsNullOrEmpty(displayDate) Then
                    Return "<div style='font-size: 0.75rem; color: #94a3b8; font-weight: 700; margin-top: 4px;'>" & displayDate & "</div>"
                End If
            End If
        Catch
        End Try
        Return ""
    End Function

    Protected WithEvents lblStatTitle7 As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblStatValue7 As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblStatSub7 As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblStatFooter7 As Global.System.Web.UI.WebControls.Label

    Protected WithEvents branchStaffModal As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents lblBranchModalTitle As Global.System.Web.UI.WebControls.Label
    Protected WithEvents lblBranchModalDesc As Global.System.Web.UI.WebControls.Label
    Protected WithEvents rptBranchStaff As Global.System.Web.UI.WebControls.Repeater
    Protected WithEvents btnCloseBranchModal As Global.System.Web.UI.WebControls.Button
    Protected WithEvents btnTriggerNew As Global.System.Web.UI.WebControls.Button
    Protected WithEvents btnTriggerRelieved As Global.System.Web.UI.WebControls.Button
    Protected WithEvents hfPopupBranch As Global.System.Web.UI.WebControls.HiddenField

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("UserId") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        ' Prevent native browser validation from blocking the multi-step modal
        If Me.Form IsNot Nothing Then Me.Form.Attributes.Add("novalidate", "novalidate")

        If Not IsPostBack Then

            ' Show error stored from a crashed postback redirect
            If Session("SaveStaffError") IsNot Nothing Then
                Dim savedErr As String = Session("SaveStaffError").ToString().Replace("'", "")
                Session.Remove("SaveStaffError")
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "prevError", "hideLoader(); alert('Error saving staff: " & savedErr & "');", True)
            End If

            ' Show success message if redirected after successful save
            If Request.QueryString("saved") = "1" Then
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "saveOk", "hideLoader(); alert('Staff registered successfully!');", True)
            End If

            ' Migration: Ensure necessary columns exist
            Try
                Dim dbMigrate As New SqlCn()
                Try
                    dbMigrate.idu("ALTER TABLE Employees ADD COLUMN FirstName VARCHAR(100)")
                Catch
                End Try
                Try
                    dbMigrate.idu("ALTER TABLE Employees ADD COLUMN LastName VARCHAR(100)")
                Catch
                End Try
                Try
                    dbMigrate.idu("ALTER TABLE Employees ADD COLUMN RelievedDate DATE")
                Catch
                End Try
                Try
                    dbMigrate.idu("ALTER TABLE Employees ADD COLUMN FaceDescriptor TEXT")
                Catch
                End Try
            Catch ex As Exception
                ' Migration errors are non-critical, ignore silently
            End Try

            ' Handle View from external pages (like Inactive Staff Registry)
            If Not String.IsNullOrEmpty(Request.QueryString("viewId")) Then
                Dim vId As String = Request.QueryString("viewId")
                LoadEmployeeDetails(vId, True)
                viewEmployeeModal.Attributes("class") = "modal-overlay"
                _isViewOpened = True
            End If

            LoadBranchAndShifts()
            UpdateStatCards()
            BindEmployeeTable()
            AutoFillSerialAndDate()
        Else
            ' Rebind if ViewState is disabled (ensures buttons work)
            BindEmployeeTable()
        End If

    End Sub


    Private Sub UpdateStatCards()
        Try
            Dim db As New SqlCn()
            db.connect()

            ' 1. Total Active, Total Relieved, and New (Joined this month)
            Dim dtOverall As DataTable = db.GETDATA("SELECT " &
                                                 "SUM(CASE WHEN IsActive = 1 THEN 1 ELSE 0 END) as ActiveCount, " &
                                                 "SUM(CASE WHEN IsActive = 0 THEN 1 ELSE 0 END) as TotalRelieved, " &
                                                 "SUM(CASE WHEN MONTH(DateOfJoining) = MONTH(CURRENT_DATE()) AND YEAR(DateOfJoining) = YEAR(CURRENT_DATE()) THEN 1 ELSE 0 END) as NewJoined " &
                                                 "FROM Employees")

            If dtOverall IsNot Nothing AndAlso dtOverall.Rows.Count > 0 Then
                Dim row = dtOverall.Rows(0)
                lblStatValue1.Text = If(IsDBNull(row("ActiveCount")), "0", row("ActiveCount").ToString())
                
                Dim nC As Integer = If(IsDBNull(row("NewJoined")), 0, Convert.ToInt32(row("NewJoined")))
                Dim rC As Integer = If(IsDBNull(row("TotalRelieved")), 0, Convert.ToInt32(row("TotalRelieved")))
                lblStatFooter1.Text = String.Format("<span onclick='event.stopPropagation(); openNewStaffPopup(""All"");' style='cursor:pointer;font-weight:700;color:#0284c7;'><i class='fas fa-user-plus'></i> NEW: {0}</span> <span style='color: #cbd5e1; margin: 0 4px;'>|</span> <span onclick='event.stopPropagation(); openRelievedStaffPopup(""All"");' style='cursor:pointer;font-weight:700;color:#ef4444;'><i class='fas fa-user-minus'></i> RELIEVED: {1}</span>", nC, rC)
            End If

            ' 2. Specific Branch Stats
            ' Query for Active, Relieved (Total), and New (Monthly) per branch
            ' Coimbatore: CBE, Hyderabad: HYD, Chennai: MAA, Bengaluru: BLR
            Dim sqlBranch As String = "SELECT " &
                "SUM(CASE WHEN (Branch LIKE '%Head office%' OR Branch LIKE '%Coimbatore%') AND IsActive = 1 THEN 1 ELSE 0 END) as CBE_Active, " &
                "SUM(CASE WHEN (Branch LIKE '%Head office%' OR Branch LIKE '%Coimbatore%') AND IsActive = 0 THEN 1 ELSE 0 END) as CBE_Relieved, " &
                "SUM(CASE WHEN (Branch LIKE '%Head office%' OR Branch LIKE '%Coimbatore%') AND MONTH(DateOfJoining) = MONTH(CURRENT_DATE()) AND YEAR(DateOfJoining) = YEAR(CURRENT_DATE()) THEN 1 ELSE 0 END) as CBE_New, " &
                "SUM(CASE WHEN (Branch LIKE '%Hyderabad%') AND IsActive = 1 THEN 1 ELSE 0 END) as HYD_Active, " &
                "SUM(CASE WHEN (Branch LIKE '%Hyderabad%') AND IsActive = 0 THEN 1 ELSE 0 END) as HYD_Relieved, " &
                "SUM(CASE WHEN (Branch LIKE '%Hyderabad%') AND MONTH(DateOfJoining) = MONTH(CURRENT_DATE()) AND YEAR(DateOfJoining) = YEAR(CURRENT_DATE()) THEN 1 ELSE 0 END) as HYD_New, " &
                "SUM(CASE WHEN (Branch LIKE '%Chennai%') AND IsActive = 1 THEN 1 ELSE 0 END) as MAA_Active, " &
                "SUM(CASE WHEN (Branch LIKE '%Chennai%') AND IsActive = 0 THEN 1 ELSE 0 END) as MAA_Relieved, " &
                "SUM(CASE WHEN (Branch LIKE '%Chennai%') AND MONTH(DateOfJoining) = MONTH(CURRENT_DATE()) AND YEAR(DateOfJoining) = YEAR(CURRENT_DATE()) THEN 1 ELSE 0 END) as MAA_New, " &
                "SUM(CASE WHEN (Branch LIKE '%Bengaluru%' OR Branch LIKE '%Kuvenum%') AND IsActive = 1 THEN 1 ELSE 0 END) as BLR_Active, " &
                "SUM(CASE WHEN (Branch LIKE '%Bengaluru%' OR Branch LIKE '%Kuvenum%') AND IsActive = 0 THEN 1 ELSE 0 END) as BLR_Relieved, " &
                "SUM(CASE WHEN (Branch LIKE '%Bengaluru%' OR Branch LIKE '%Kuvenum%') AND MONTH(DateOfJoining) = MONTH(CURRENT_DATE()) AND YEAR(DateOfJoining) = YEAR(CURRENT_DATE()) THEN 1 ELSE 0 END) as BLR_New, " &
                "SUM(CASE WHEN (Branch LIKE '%Pune%') AND IsActive = 1 THEN 1 ELSE 0 END) as PNE_Active, " &
                "SUM(CASE WHEN (Branch LIKE '%Pune%') AND IsActive = 0 THEN 1 ELSE 0 END) as PNE_Relieved, " &
                "SUM(CASE WHEN (Branch LIKE '%Pune%') AND MONTH(DateOfJoining) = MONTH(CURRENT_DATE()) AND YEAR(DateOfJoining) = YEAR(CURRENT_DATE()) THEN 1 ELSE 0 END) as PNE_New " &
                "FROM Employees"

            Dim dtBranchStats As DataTable = db.GETDATA(sqlBranch)
            If dtBranchStats IsNot Nothing AndAlso dtBranchStats.Rows.Count > 0 Then
                Dim row = dtBranchStats.Rows(0)

                ' Head Office (Coimbatore)
                lblStatValue3.Text = If(IsDBNull(row("CBE_Active")), "0", row("CBE_Active").ToString())
                lblStatFooter3.Text = String.Format("<span onclick='event.stopPropagation(); openNewStaffPopup(""Coimbatore"");' style='cursor:pointer;font-weight:700;color:#0284c7;'><i class='fas fa-user-plus'></i> NEW: {0}</span> <span style='color: #cbd5e1; margin: 0 4px;'>|</span> <span onclick='event.stopPropagation(); openRelievedStaffPopup(""Coimbatore"");' style='cursor:pointer;font-weight:700;color:#ef4444;'><i class='fas fa-user-minus'></i> RELIEVED: {1}</span>", If(IsDBNull(row("CBE_New")), 0, row("CBE_New")), If(IsDBNull(row("CBE_Relieved")), 0, row("CBE_Relieved")))

                ' Hyderabad
                lblStatValue4.Text = If(IsDBNull(row("HYD_Active")), "0", row("HYD_Active").ToString())
                lblStatFooter4.Text = String.Format("<span onclick='event.stopPropagation(); openNewStaffPopup(""Hyderabad"");' style='cursor:pointer;font-weight:700;color:#0284c7;'><i class='fas fa-user-plus'></i> NEW: {0}</span> <span style='color: #cbd5e1; margin: 0 4px;'>|</span> <span onclick='event.stopPropagation(); openRelievedStaffPopup(""Hyderabad"");' style='cursor:pointer;font-weight:700;color:#ef4444;'><i class='fas fa-user-minus'></i> RELIEVED: {1}</span>", If(IsDBNull(row("HYD_New")), 0, row("HYD_New")), If(IsDBNull(row("HYD_Relieved")), 0, row("HYD_Relieved")))

                ' Chennai
                lblStatValue5.Text = If(IsDBNull(row("MAA_Active")), "0", row("MAA_Active").ToString())
                lblStatFooter5.Text = String.Format("<span onclick='event.stopPropagation(); openNewStaffPopup(""Chennai"");' style='cursor:pointer;font-weight:700;color:#0284c7;'><i class='fas fa-user-plus'></i> NEW: {0}</span> <span style='color: #cbd5e1; margin: 0 4px;'>|</span> <span onclick='event.stopPropagation(); openRelievedStaffPopup(""Chennai"");' style='cursor:pointer;font-weight:700;color:#ef4444;'><i class='fas fa-user-minus'></i> RELIEVED: {1}</span>", If(IsDBNull(row("MAA_New")), 0, row("MAA_New")), If(IsDBNull(row("MAA_Relieved")), 0, row("MAA_Relieved")))

                ' Bengaluru
                lblStatValue6.Text = If(IsDBNull(row("BLR_Active")), "0", row("BLR_Active").ToString())
                lblStatFooter6.Text = String.Format("<span onclick='event.stopPropagation(); openNewStaffPopup(""Bengaluru"");' style='cursor:pointer;font-weight:700;color:#0284c7;'><i class='fas fa-user-plus'></i> NEW: {0}</span> <span style='color: #cbd5e1; margin: 0 4px;'>|</span> <span onclick='event.stopPropagation(); openRelievedStaffPopup(""Bengaluru"");' style='cursor:pointer;font-weight:700;color:#ef4444;'><i class='fas fa-user-minus'></i> RELIEVED: {1}</span>", If(IsDBNull(row("BLR_New")), 0, row("BLR_New")), If(IsDBNull(row("BLR_Relieved")), 0, row("BLR_Relieved")))

                ' Pune
                lblStatValue7.Text = If(IsDBNull(row("PNE_Active")), "0", row("PNE_Active").ToString())
                lblStatFooter7.Text = String.Format("<span onclick='event.stopPropagation(); openNewStaffPopup(""Pune"");' style='cursor:pointer;font-weight:700;color:#0284c7;'><i class='fas fa-user-plus'></i> NEW: {0}</span> <span style='color: #cbd5e1; margin: 0 4px;'>|</span> <span onclick='event.stopPropagation(); openRelievedStaffPopup(""Pune"");' style='cursor:pointer;font-weight:700;color:#ef4444;'><i class='fas fa-user-minus'></i> RELIEVED: {1}</span>", If(IsDBNull(row("PNE_New")), 0, row("PNE_New")), If(IsDBNull(row("PNE_Relieved")), 0, row("PNE_Relieved")))
            End If



        Catch ex As Exception
            ' Silent fail — cards will keep their ASPX default values
        End Try
    End Sub

    Protected Sub StatCard_Command(ByVal sender As Object, ByVal e As CommandEventArgs)
        Try
            Dim branchArg As String = e.CommandArgument.ToString()
            Dim db As New SqlCn()
            db.connect()

            Dim sql As String = "SELECT * FROM Employees WHERE IsActive = 1"
            lblBranchModalDesc.Text = "Personnel currently active in this branch"

            If branchArg = "Coimbatore" Then
                lblBranchModalTitle.Text = "Active Staff - Head Office (Coimbatore)"
                sql &= " AND (Branch LIKE '%Coimbatore%' OR Branch LIKE '%Head office%')"
            ElseIf branchArg = "Hyderabad" Then
                lblBranchModalTitle.Text = "Active Staff - HYDERABAD"
                sql &= " AND Branch LIKE '%Hyderabad%'"
            ElseIf branchArg = "Chennai" Then
                lblBranchModalTitle.Text = "Active Staff - CHENNAI"
                sql &= " AND Branch LIKE '%Chennai%'"
            ElseIf branchArg = "Bengaluru" Then
                lblBranchModalTitle.Text = "Active Staff - BENGALURU"
                sql &= " AND (Branch LIKE '%Bengaluru%' OR Branch LIKE '%Kuvenum%')"
            ElseIf branchArg = "Pune" Then
                lblBranchModalTitle.Text = "Active Staff - PUNE"
                sql &= " AND Branch LIKE '%Pune%'"
            Else
                lblBranchModalTitle.Text = "Live Active Staff (All Branches)"
            End If

            sql &= " ORDER BY Id DESC"

            Dim dt As DataTable = db.GETDATA(sql)
            If dt IsNot Nothing Then
                rptBranchStaff.DataSource = dt
                rptBranchStaff.DataBind()
            End If

            branchStaffModal.Attributes("class") = "modal-overlay"
            _isBranchOpened = True
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "openBranchModal", "document.getElementById('branchStaffModal').classList.remove('hidden');", True)
            upModal.Update()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "errBranchModal", "alert('Error loading branch staff: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub

    Protected Sub btnCloseBranchModal_Click(ByVal sender As Object, ByVal e As EventArgs)
        branchStaffModal.Attributes("class") = "modal-overlay hidden"
        upModal.Update()
    End Sub

    Protected Sub btnTriggerNew_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnTriggerNew.Click
        Try
            Dim branchArg As String = hfPopupBranch.Value
            Dim db As New SqlCn()
            db.connect()

            Dim sql As String = "SELECT * FROM Employees WHERE IsActive = 1 AND MONTH(DateOfJoining) = MONTH(CURRENT_DATE()) AND YEAR(DateOfJoining) = YEAR(CURRENT_DATE())"
            lblBranchModalDesc.Text = "Newly registered staff members during this month"

            If branchArg = "Coimbatore" Then
                lblBranchModalTitle.Text = "Newly Joined Staff - Head Office (Coimbatore)"
                sql &= " AND (Branch LIKE '%Coimbatore%' OR Branch LIKE '%Head office%')"
            ElseIf branchArg = "Hyderabad" Then
                lblBranchModalTitle.Text = "Newly Joined Staff - HYDERABAD"
                sql &= " AND Branch LIKE '%Hyderabad%'"
            ElseIf branchArg = "Chennai" Then
                lblBranchModalTitle.Text = "Newly Joined Staff - CHENNAI"
                sql &= " AND Branch LIKE '%Chennai%'"
            ElseIf branchArg = "Bengaluru" Then
                lblBranchModalTitle.Text = "Newly Joined Staff - BENGALURU"
                sql &= " AND (Branch LIKE '%Bengaluru%' OR Branch LIKE '%Kuvenum%')"
            ElseIf branchArg = "Pune" Then
                lblBranchModalTitle.Text = "Newly Joined Staff - PUNE"
                sql &= " AND Branch LIKE '%Pune%'"
            Else
                lblBranchModalTitle.Text = "Newly Joined Staff (All Branches)"
            End If

            sql &= " ORDER BY Id DESC"

            Dim dt As DataTable = db.GETDATA(sql)
            If dt IsNot Nothing Then
                rptBranchStaff.DataSource = dt
                rptBranchStaff.DataBind()
            End If

            branchStaffModal.Attributes("class") = "modal-overlay"
            _isBranchOpened = True
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "openBranchModal", "document.getElementById('branchStaffModal').classList.remove('hidden');", True)
            upModal.Update()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "errBranchModal", "alert('Error loading newly joined staff: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub

    Protected Sub btnTriggerRelieved_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnTriggerRelieved.Click
        Try
            Dim branchArg As String = hfPopupBranch.Value
            Dim db As New SqlCn()
            db.connect()

            Dim sql As String = "SELECT * FROM Employees WHERE IsActive = 0"
            lblBranchModalDesc.Text = "Staff members who have been relieved/deactivated"

            If branchArg = "Coimbatore" Then
                lblBranchModalTitle.Text = "Relieved Staff - Head Office (Coimbatore)"
                sql &= " AND (Branch LIKE '%Coimbatore%' OR Branch LIKE '%Head office%')"
            ElseIf branchArg = "Hyderabad" Then
                lblBranchModalTitle.Text = "Relieved Staff - HYDERABAD"
                sql &= " AND Branch LIKE '%Hyderabad%'"
            ElseIf branchArg = "Chennai" Then
                lblBranchModalTitle.Text = "Relieved Staff - CHENNAI"
                sql &= " AND Branch LIKE '%Chennai%'"
            ElseIf branchArg = "Bengaluru" Then
                lblBranchModalTitle.Text = "Relieved Staff - BENGALURU"
                sql &= " AND (Branch LIKE '%Bengaluru%' OR Branch LIKE '%Kuvenum%')"
            ElseIf branchArg = "Pune" Then
                lblBranchModalTitle.Text = "Relieved Staff - PUNE"
                sql &= " AND Branch LIKE '%Pune%'"
            Else
                lblBranchModalTitle.Text = "Relieved Staff (All Branches)"
            End If

            sql &= " ORDER BY Id DESC"

            Dim dt As DataTable = db.GETDATA(sql)
            If dt IsNot Nothing Then
                rptBranchStaff.DataSource = dt
                rptBranchStaff.DataBind()
            End If

            branchStaffModal.Attributes("class") = "modal-overlay"
            _isBranchOpened = True
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "openBranchModal", "document.getElementById('branchStaffModal').classList.remove('hidden');", True)
            upModal.Update()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "errBranchModal", "alert('Error loading relieved staff: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub


    Private Sub AutoFillSerialAndDate()
        Try
            ' Set Created Date to today
            txtCreatedDate.Text = DateTime.Now.ToString("yyyy-MM-dd")
            ' Set Serial No = next available (MAX Id + 1)
            Dim db As New SqlCn()
            db.connect()
            Dim dt As DataTable = db.GETDATA("SELECT COALESCE(MAX(Id), 0) + 1 AS NextSerial FROM Employees")
            If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                txtSerialNo.Text = dt.Rows(0)("NextSerial").ToString()
            End If
        Catch ex As Exception
            ' Silent fail — fields will just stay empty
        End Try
    End Sub

    Private Sub BindEmployeeTable()
        Try
            Dim db As New SqlCn()
            db.connect()

            ' Prioritize query string directly: if ?branch= is explicitly in the URL, use it.
            ' This ensures "All Branches" (empty branch param) works even if session is stale.
            Dim branchFilter As String
            Dim qsBranch As String = Request.QueryString("branch")
            If qsBranch IsNot Nothing Then
                ' branch param explicitly in URL: use it (may be empty = All Branches)
                branchFilter = If(String.IsNullOrEmpty(qsBranch.Trim()), "All Branches", qsBranch.Trim())
            Else
                ' No query string at all: use session/cookie via BranchHelper
                branchFilter = BranchHelper.GetBranch(Request)
            End If

            Dim branchWhere As String = ""
            If Not String.IsNullOrEmpty(branchFilter) AndAlso Not String.Equals(branchFilter, "All Branches", StringComparison.OrdinalIgnoreCase) Then
                Dim safeBranch = branchFilter.Replace("'", "''")
                If safeBranch.IndexOf("Coimbatore", StringComparison.OrdinalIgnoreCase) >= 0 OrElse safeBranch.IndexOf("Head office", StringComparison.OrdinalIgnoreCase) >= 0 Then
                    branchWhere = "(Branch LIKE '%Coimbatore%' OR Branch LIKE '%Head office%')"
                ElseIf safeBranch.IndexOf("Bengaluru", StringComparison.OrdinalIgnoreCase) >= 0 OrElse safeBranch.IndexOf("Kuvenum", StringComparison.OrdinalIgnoreCase) >= 0 Then
                    branchWhere = "(Branch LIKE '%Bengaluru%' OR Branch LIKE '%Kuvenum%')"
                Else
                    branchWhere = $"(Branch LIKE '%{safeBranch}%')"
                End If
            End If

            Dim searchTerm As String = txtSearchTable.Text.Trim().Replace("'", "''")
            Dim sql As String = "SELECT * FROM Employees WHERE IsActive = 1"

            If Not String.IsNullOrEmpty(branchWhere) Then
                sql &= " AND " & branchWhere
            End If

            If Not String.IsNullOrEmpty(searchTerm) Then
                sql &= $" AND (FullName LIKE '%{searchTerm}%' OR FirstName LIKE '%{searchTerm}%' OR LastName LIKE '%{searchTerm}%' OR EmploymentID LIKE '%{searchTerm}%' OR OfficialNumber LIKE '%{searchTerm}%')"
            End If

            Dim dojText As String = If(txtFilterDoj IsNot Nothing, txtFilterDoj.Text.Trim(), "")
            If Not String.IsNullOrEmpty(dojText) Then
                If dojText.Contains(" to ") Then
                    Dim parts() As String = dojText.Split(New String() {" to "}, StringSplitOptions.RemoveEmptyEntries)
                    If parts.Length = 2 Then
                        Dim dtFrom As DateTime
                        Dim dtTo As DateTime
                        If DateTime.TryParseExact(parts(0).Trim(), "yyyy-MM-dd", Nothing, Globalization.DateTimeStyles.None, dtFrom) AndAlso
                           DateTime.TryParseExact(parts(1).Trim(), "yyyy-MM-dd", Nothing, Globalization.DateTimeStyles.None, dtTo) Then
                            sql &= $" AND DateOfJoining >= '{dtFrom:yyyy-MM-dd}' AND DateOfJoining <= '{dtTo:yyyy-MM-dd}'"
                        End If
                    End If
                Else
                    Dim dtSingle As DateTime
                    If DateTime.TryParseExact(dojText, "yyyy-MM-dd", Nothing, Globalization.DateTimeStyles.None, dtSingle) Then
                        sql &= $" AND DateOfJoining = '{dtSingle:yyyy-MM-dd}'"
                    End If
                End If
            End If

            Dim dobText As String = If(txtFilterDob IsNot Nothing, txtFilterDob.Text.Trim(), "")
            If Not String.IsNullOrEmpty(dobText) Then
                If dobText.Contains(" to ") Then
                    Dim parts() As String = dobText.Split(New String() {" to "}, StringSplitOptions.RemoveEmptyEntries)
                    If parts.Length = 2 Then
                        Dim dtFrom As DateTime
                        Dim dtTo As DateTime
                        If DateTime.TryParseExact(parts(0).Trim(), "yyyy-MM-dd", Nothing, Globalization.DateTimeStyles.None, dtFrom) AndAlso
                           DateTime.TryParseExact(parts(1).Trim(), "yyyy-MM-dd", Nothing, Globalization.DateTimeStyles.None, dtTo) Then
                            sql &= $" AND DateOfBirth >= '{dtFrom:yyyy-MM-dd}' AND DateOfBirth <= '{dtTo:yyyy-MM-dd}'"
                        End If
                    End If
                Else
                    Dim dtSingle As DateTime
                    If DateTime.TryParseExact(dobText, "yyyy-MM-dd", Nothing, Globalization.DateTimeStyles.None, dtSingle) Then
                        sql &= $" AND DateOfBirth = '{dtSingle:yyyy-MM-dd}'"
                    End If
                End If
            End If

            sql &= " ORDER BY Id DESC"

            Dim dt As DataTable = db.GETDATA(sql)

            If dt IsNot Nothing Then
                rptStaffList.DataSource = dt
                rptStaffList.DataBind()
            End If
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "errBind", "alert('Error binding table: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub

    Protected Sub txtSearchTable_TextChanged(sender As Object, e As EventArgs)
        BindEmployeeTable()
        upModal.Update()
    End Sub




    Private Sub LoadBranchAndShifts()
        Try
            Dim db As New SqlCn()
            db.connect()
            ddlModalBranch.Items.Clear()
            ddlModalBranch.Items.Add(New ListItem("Select...", ""))
            Dim dtBranches As DataTable = db.GETDATA("SELECT DISTINCT BranchName FROM BranchInfo ORDER BY BranchName")
            If dtBranches IsNot Nothing Then
                For Each row As DataRow In dtBranches.Rows
                    Dim branchName As String = row("BranchName").ToString()
                    ddlModalBranch.Items.Add(New ListItem(branchName, branchName))
                Next
            End If
            ddlDepartment.Items.Clear()
            ddlDepartment.Items.Add(New ListItem("Select...", ""))
            Dim dtDepts As DataTable = db.GETDATA("SELECT DISTINCT DepartmentName FROM DepartmentInfo ORDER BY DepartmentName")
            If dtDepts IsNot Nothing Then
                For Each row As DataRow In dtDepts.Rows
                    Dim deptName As String = row("DepartmentName").ToString()
                    ddlDepartment.Items.Add(New ListItem(deptName, deptName))
                Next
            End If
            ddlShift.Items.Clear()
            ddlShift.Items.Add(New ListItem("Select...", ""))
            ddlModalDesignation.Items.Clear()
            ddlModalDesignation.Items.Add(New ListItem("Select...", ""))
        Catch ex As Exception
            Page.ClientScript.RegisterStartupScript(Me.GetType(), "errFetch", "console.error('Error: " + ex.Message + "');", True)
        End Try
    End Sub

    Protected Sub ddlModalBranch_SelectedIndexChanged(ByVal sender As Object, ByVal e As EventArgs) Handles ddlModalBranch.SelectedIndexChanged
        PopulateShiftsByBranch(ddlModalBranch.SelectedValue)
        hfIsModalOpen.Value = "1"
        upStep2Fields.Update()
    End Sub

    Private Sub PopulateShiftsByBranch(ByVal branchName As String)
        ddlShift.Items.Clear()
        ddlShift.Items.Add(New ListItem("Select...", ""))
        If Not String.IsNullOrEmpty(branchName) Then
            Try
                Dim db As New SqlCn()
                db.connect()
                Dim safeB As String = branchName.Replace("'", "''")
                ' Join with BranchInfo to filter shifts by BranchName correctly
                Dim query As String = "SELECT s.ShiftName, s.InTime, s.OutTime " &
                                     "FROM BranchShifts s " &
                                     "JOIN BranchInfo b ON s.BranchId = b.BranchId " &
                                     "WHERE b.BranchName = '" + safeB + "' " &
                                     "ORDER BY s.ShiftName"

                Dim dtShifts As DataTable = db.GETDATA(query)
                If dtShifts IsNot Nothing Then
                    For Each row As DataRow In dtShifts.Rows
                        Dim shiftName As String = row("ShiftName").ToString()
                        Dim inTime As String = row("InTime").ToString()
                        Dim outTime As String = row("OutTime").ToString()

                        Try
                            ' Try to format if they are valid time strings
                            Dim dtIn As DateTime
                            Dim dtOut As DateTime
                            If DateTime.TryParse(inTime, dtIn) AndAlso DateTime.TryParse(outTime, dtOut) Then
                                inTime = dtIn.ToString("hh:mm tt")
                                outTime = dtOut.ToString("hh:mm tt")
                            End If
                        Catch
                        End Try

                        Dim displayValue As String = shiftName & " (" & inTime & " - " & outTime & ")"
                        ddlShift.Items.Add(New ListItem(displayValue, displayValue))
                    Next
                End If

            Catch ex As Exception
                ' Silent log to console info
                Page.ClientScript.RegisterStartupScript(Me.GetType(), "errShift", "console.error('Error fetching shifts: " + ex.Message.Replace("'", "") + "');", True)
            End Try
        End If
    End Sub

    Protected Sub ddlDepartment_SelectedIndexChanged(ByVal sender As Object, ByVal e As EventArgs) Handles ddlDepartment.SelectedIndexChanged
        PopulateDesignationsByDepartment(ddlDepartment.SelectedValue)
        hfIsModalOpen.Value = "1"
        upStep2Fields.Update()
    End Sub

    Private Sub PopulateDesignationsByDepartment(ByVal deptName As String)
        ddlModalDesignation.Items.Clear()
        ddlModalDesignation.Items.Add(New ListItem("Select...", ""))
        If Not String.IsNullOrEmpty(deptName) Then
            Try
                Dim db As New SqlCn()
                db.connect()
                Dim safeD As String = deptName.Replace("'", "''")
                Dim dtDesig As DataTable = db.GETDATA("SELECT DISTINCT Designation FROM DepartmentInfo WHERE DepartmentName = '" + safeD + "' ORDER BY Designation")
                If dtDesig IsNot Nothing Then
                    For Each row As DataRow In dtDesig.Rows
                        ddlModalDesignation.Items.Add(New ListItem(row("Designation").ToString(), row("Designation").ToString()))
                    Next
                End If
            Catch ex As Exception
            End Try
        End If
    End Sub

    ' Event Handlers for Buttons (stubs)
    Protected Sub btnAddStaff_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnAddStaff.Click
        ' Clear previous data if any
        hfSelectedEmployeeId.Value = ""
        hfCapturedPhoto.Value = ""
        hfCurrentStep.Value = "1"

        hfIsModalOpen.Value = "1"

        ' Clear the documents list for new entry
        EmployeeDocsList = New List(Of EmployeeDoc)()
        BindDocs()

        ' Auto-fill for new entry
        AutoFillSerialAndDate()

        ' Enable Employment ID and Create ID fields for new entry
        txtEmploymentID.ReadOnly = False
        txtCreateID.ReadOnly = False
        txtEmploymentID.Attributes.Remove("readonly")
        txtCreateID.Attributes.Remove("readonly")
        txtEmploymentID.Style.Remove("background-color")
        txtEmploymentID.Style.Remove("cursor")
        txtCreateID.Style.Remove("background-color")
        txtCreateID.Style.Remove("cursor")
        txtEmploymentID.Text = ""
        txtCreateID.Text = ""
        chkFetchFromEmpID.Disabled = False
        chkFetchFromEmpID.Checked = False

        ' Register JS to reset the UI fields and open the modal
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "openAddStaffModal", "document.getElementById('addStaffModal').classList.remove('hidden'); resetStaffForm();", True)
        Try
            System.IO.File.AppendAllText("d:\atten\AttendanceHRSoftware  main\debug_log.txt", "btnAddStaff_Click - view class: " & viewEmployeeModal.Attributes("class") & vbCrLf)
        Catch
        End Try
        upModal.Update()
    End Sub


    Protected Sub btnCloseAddStaffModal_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnCloseAddStaffModal.Click
        ' Logic to close modal is handled client-side by JS
    End Sub


    Protected Sub btnCancelModal_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnCancelModal.Click
        ' Logic to close modal is handled client-side by JS
    End Sub

    Protected Sub btnPrevStep_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnPrevStep.Click
        ' Navigation is handled client-side by JS
    End Sub

    Protected Sub btnSaveStaff_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnSaveStaff.Click
        Try
            Dim db As New SqlCn()
            Dim query As String = ""
            Dim params As New List(Of MySqlParameter)()

            ' Check if we are updating or inserting
            Dim empId As String = hfSelectedEmployeeId.Value
            Dim isNewEntry As Boolean = String.IsNullOrEmpty(empId)

            ' --- Handle Photo Upload (Manual OR Captured) ---
            Dim photoRelativePath As String = ""
            Dim hfCapturedData As String = ""
            If hfCapturedPhoto IsNot Nothing Then hfCapturedData = hfCapturedPhoto.Value

            If Not String.IsNullOrEmpty(hfCapturedData) AndAlso hfCapturedData.Contains(",") Then
                Try
                    Dim base64Data As String = hfCapturedData.Split(","c)(1)
                    Dim imageBytes As Byte() = Convert.FromBase64String(base64Data)
                    Dim uploadFolder As String = Server.MapPath("~/EmployeePhotos/")
                    If Not Directory.Exists(uploadFolder) Then Directory.CreateDirectory(uploadFolder)
                    Dim uniqueFileName As String = "cap_" & DateTime.Now.ToString("yyyyMMddHHmmssfff") & ".png"
                    File.WriteAllBytes(Path.Combine(uploadFolder, uniqueFileName), imageBytes)
                    photoRelativePath = "EmployeePhotos/" & uniqueFileName
                Catch
                End Try

            ElseIf fuStaffProfilePhoto.HasFile Then
                Dim allowedExtensions As String() = {".jpg", ".jpeg", ".png", ".gif", ".webp"}
                Dim fileExt As String = Path.GetExtension(fuStaffProfilePhoto.FileName).ToLower()
                If allowedExtensions.Contains(fileExt) AndAlso fuStaffProfilePhoto.PostedFile.ContentLength <= 5 * 1024 * 1024 Then
                    Dim uploadFolder As String = Server.MapPath("~/EmployeePhotos/")
                    If Not Directory.Exists(uploadFolder) Then Directory.CreateDirectory(uploadFolder)
                    Dim uniqueFileName As String = "emp_" & DateTime.Now.ToString("yyyyMMddHHmmssfff") & fileExt
                    fuStaffProfilePhoto.SaveAs(Path.Combine(uploadFolder, uniqueFileName))
                    photoRelativePath = "EmployeePhotos/" & uniqueFileName

                End If
            ElseIf Not String.IsNullOrEmpty(empId) Then
                Try
                    Dim dtExisting As DataTable = db.GETDATA("SELECT PhotoPath FROM Employees WHERE Id = " & empId)
                    If dtExisting IsNot Nothing AndAlso dtExisting.Rows.Count > 0 Then
                        photoRelativePath = dtExisting.Rows(0)("PhotoPath").ToString()
                    End If
                Catch
                End Try
            End If

            If String.IsNullOrEmpty(empId) Then
                query = "INSERT INTO Employees (SerialNo, CreatedDate, FullName, FirstName, LastName, OfficialNumber, PersonalNumber, PersonalEmail, Gender, DateOfJoining, MaritalStatus, DateOfBirth, TemporaryAddress, PermanentAddress, ReferenceID, PrimaryEmergencyName, PrimaryEmergencyPhone, SecondaryEmergencyName, SecondaryEmergencyPhone, SecondaryEmergencyPhone2, SecondaryRelationship, PhotoPath, FaceDescriptor, Designation, Department, Branch, Shift, EmployeeType, ProbationMonths, InterviewedBy, AppointmentDetails, EmploymentID, Rights, CreateID, PIN, IsActive, RelievedDate, BaseSalary, PerDay, PerHour, IsESIEligible, IsPFEligible, AccountHolderName, AccountType, BankName, AccountNumber, IFSCCode, PANNumber) " &
                        "VALUES (@SerialNo, @CreatedDate, @FullName, @FirstName, @LastName, @OfficialNumber, @PersonalNumber, @PersonalEmail, @Gender, @DateOfJoining, @MaritalStatus, @DateOfBirth, @TemporaryAddress, @PermanentAddress, @ReferenceID, @PrimaryEmergencyName, @PrimaryEmergencyPhone, @SecondaryEmergencyName, @SecondaryEmergencyPhone, @SecondaryEmergencyPhone2, @SecondaryRelationship, @PhotoPath, @FaceDescriptor, @Designation, @Department, @Branch, @Shift, @EmployeeType, @ProbationMonths, @InterviewedBy, @AppointmentDetails, @EmploymentID, @Rights, @CreateID, @PIN, @IsActive, @RelievedDate, @BaseSalary, @PerDay, @PerHour, @IsESIEligible, @IsPFEligible, @AccountHolderName, @AccountType, @BankName, @AccountNumber, @IFSCCode, @PANNumber)"
            Else
                query = "UPDATE Employees SET FullName=@FullName, FirstName=@FirstName, LastName=@LastName, OfficialNumber=@OfficialNumber, PersonalNumber=@PersonalNumber, PersonalEmail=@PersonalEmail, Gender=@Gender, DateOfJoining=@DateOfJoining, MaritalStatus=@MaritalStatus, DateOfBirth=@DateOfBirth, TemporaryAddress=@TemporaryAddress, PermanentAddress=@PermanentAddress, ReferenceID=@ReferenceID, PrimaryEmergencyName=@PrimaryEmergencyName, PrimaryEmergencyPhone=@PrimaryEmergencyPhone, SecondaryEmergencyName=@SecondaryEmergencyName, SecondaryEmergencyPhone=@SecondaryEmergencyPhone, SecondaryEmergencyPhone2=@SecondaryEmergencyPhone2, SecondaryRelationship=@SecondaryRelationship, PhotoPath=@PhotoPath, FaceDescriptor=@FaceDescriptor, Designation=@Designation, Department=@Department, Branch=@Branch, Shift=@Shift, EmployeeType=@EmployeeType, ProbationMonths=@ProbationMonths, InterviewedBy=@InterviewedBy, AppointmentDetails=@AppointmentDetails, EmploymentID=@EmploymentID, Rights=@Rights, CreateID=@CreateID, PIN=@PIN, IsActive=@IsActive, RelievedDate=@RelievedDate, BaseSalary=@BaseSalary, PerDay=@PerDay, PerHour=@PerHour, IsESIEligible=@IsESIEligible, IsPFEligible=@IsPFEligible, AccountHolderName=@AccountHolderName, AccountType=@AccountType, BankName=@BankName, AccountNumber=@AccountNumber, IFSCCode=@IFSCCode, PANNumber=@PANNumber WHERE Id=@Id"
                params.Add(New MySqlParameter("@Id", empId))
            End If

            params.Add(New MySqlParameter("@SerialNo", If(String.IsNullOrEmpty(txtSerialNo.Text), DBNull.Value, CObj(txtSerialNo.Text))))
            params.Add(New MySqlParameter("@CreatedDate", If(String.IsNullOrEmpty(txtCreatedDate.Text), DBNull.Value, CObj(txtCreatedDate.Text))))
            params.Add(New MySqlParameter("@FullName", txtModalFirstName.Text.Trim() & " " & txtModalLastName.Text.Trim()))
            params.Add(New MySqlParameter("@FirstName", txtModalFirstName.Text.Trim()))
            params.Add(New MySqlParameter("@LastName", txtModalLastName.Text.Trim()))
            params.Add(New MySqlParameter("@OfficialNumber", txtOfficialNumber.Text))
            params.Add(New MySqlParameter("@PersonalNumber", txtPersonalNumber.Text))
            params.Add(New MySqlParameter("@PersonalEmail", txtPersonalGmail.Text))
            params.Add(New MySqlParameter("@Gender", ddlGender.SelectedValue))
            params.Add(New MySqlParameter("@DateOfJoining", ParseModalDate(txtModalDoj.Text)))
            params.Add(New MySqlParameter("@MaritalStatus", ddlMaritalStatus.SelectedValue))
            params.Add(New MySqlParameter("@DateOfBirth", ParseModalDate(txtDateOfBirth.Text)))
            params.Add(New MySqlParameter("@TemporaryAddress", txtModalTemporaryAddress.Text))
            params.Add(New MySqlParameter("@PermanentAddress", txtModalPermanentAddress.Text))
            params.Add(New MySqlParameter("@ReferenceID", ""))
            params.Add(New MySqlParameter("@PrimaryEmergencyName", txtSecondaryEmergencyName.Text))
            params.Add(New MySqlParameter("@PrimaryEmergencyPhone", txtSecondaryEmergencyPhone.Text))
            params.Add(New MySqlParameter("@SecondaryEmergencyName", ""))
            params.Add(New MySqlParameter("@SecondaryEmergencyPhone", ""))
            params.Add(New MySqlParameter("@SecondaryEmergencyPhone2", txtSecondaryPhone2.Text))
            params.Add(New MySqlParameter("@SecondaryRelationship", ddlSecondaryRelationship.SelectedValue))
            params.Add(New MySqlParameter("@PhotoPath", photoRelativePath))
            params.Add(New MySqlParameter("@FaceDescriptor", hfFaceDescriptor.Value))
            params.Add(New MySqlParameter("@Designation", ddlModalDesignation.SelectedValue))
            params.Add(New MySqlParameter("@Department", ddlDepartment.SelectedValue))
            params.Add(New MySqlParameter("@Branch", ddlModalBranch.SelectedValue))
            params.Add(New MySqlParameter("@Shift", ddlShift.SelectedValue))
            params.Add(New MySqlParameter("@EmployeeType", ddlEmployeeType.SelectedValue))
            params.Add(New MySqlParameter("@ProbationMonths", If(String.IsNullOrEmpty(txtProbationMonths.Text), 0, txtProbationMonths.Text)))
            params.Add(New MySqlParameter("@InterviewedBy", txtInterviewedBy.Text))
            params.Add(New MySqlParameter("@AppointmentDetails", txtAppointmentDetails.Text))
            params.Add(New MySqlParameter("@EmploymentID", txtEmploymentID.Text))
            params.Add(New MySqlParameter("@Rights", ddlRights.SelectedValue))
            params.Add(New MySqlParameter("@CreateID", txtCreateID.Text))
            params.Add(New MySqlParameter("@PIN", txtSetPin.Text))
            params.Add(New MySqlParameter("@IsActive", chkIsStaffActive.Checked))
            params.Add(New MySqlParameter("@RelievedDate", ParseModalDate(txtRelievedDate.Text)))
            params.Add(New MySqlParameter("@BaseSalary", If(String.IsNullOrEmpty(txtBaseSalary.Text), 0, txtBaseSalary.Text)))
            params.Add(New MySqlParameter("@PerDay", If(String.IsNullOrEmpty(txtPerDay.Text), 0, txtPerDay.Text)))
            params.Add(New MySqlParameter("@PerHour", If(String.IsNullOrEmpty(txtPerHour.Text), 0, txtPerHour.Text)))
            params.Add(New MySqlParameter("@IsESIEligible", chkESIEligible.Checked))
            params.Add(New MySqlParameter("@IsPFEligible", chkPFEligible.Checked))
            params.Add(New MySqlParameter("@AccountHolderName", txtAccountHolderName.Text))
            params.Add(New MySqlParameter("@AccountType", ddlAccountType.SelectedValue))
            params.Add(New MySqlParameter("@BankName", txtBankName.Text))
            params.Add(New MySqlParameter("@AccountNumber", txtAccountNumber.Text))
            params.Add(New MySqlParameter("@IFSCCode", txtIFSCCode.Text))
            params.Add(New MySqlParameter("@PANNumber", txtPANNumber.Text))

            db.idup(query, params)

            ' --- Handle Multiple Document Uploads ---
            Dim lastId As String = empId
            If String.IsNullOrEmpty(lastId) Then
                Try
                    Dim dtId As DataTable = db.GETDATA("SELECT MAX(Id) as LastId FROM Employees")
                    If dtId IsNot Nothing AndAlso dtId.Rows.Count > 0 Then
                        lastId = If(IsDBNull(dtId.Rows(0)("LastId")), "", dtId.Rows(0)("LastId").ToString())
                    End If
                Catch : End Try
            End If

            If Not String.IsNullOrEmpty(lastId) AndAlso rptDocuments IsNot Nothing Then
                Try
                    SyncDocsFromRepeater()
                    Dim docFolder As String = Server.MapPath("~/EmployeeDocuments/")
                    If Not Directory.Exists(docFolder) Then Directory.CreateDirectory(docFolder)
                    db.idu("CREATE TABLE IF NOT EXISTS EmployeeDocuments (Id INT AUTO_INCREMENT PRIMARY KEY, EmployeeId INT, DocName VARCHAR(255), FilePath VARCHAR(500), UploadedOn DATETIME DEFAULT CURRENT_TIMESTAMP)")
                    For Each item As RepeaterItem In rptDocuments.Items
                        Dim fuDoc As FileUpload = DirectCast(item.FindControl("fuDoc"), FileUpload)
                        Dim txtName As TextBox = DirectCast(item.FindControl("txtDocName"), TextBox)
                        Dim hfId As HiddenField = DirectCast(item.FindControl("hfDocId"), HiddenField)
                        Dim hfPath As HiddenField = DirectCast(item.FindControl("hfFilePath"), HiddenField)
                        If txtName IsNot Nothing AndAlso hfId IsNot Nothing AndAlso hfPath IsNot Nothing AndAlso fuDoc IsNot Nothing Then
                            Dim docId As String = hfId.Value
                            Dim finalPath As String = hfPath.Value
                            If fuDoc.HasFile Then
                                Dim fileName As String = "doc_" & lastId & "_" & DateTime.Now.ToString("yyyyMMddHHmmssfff") & "_" & Path.GetFileName(fuDoc.FileName)
                                fuDoc.SaveAs(Path.Combine(docFolder, fileName))
                                finalPath = "EmployeeDocuments/" & fileName
                            End If

                            If Not String.IsNullOrEmpty(txtName.Text) OrElse Not String.IsNullOrEmpty(finalPath) Then
                                Dim dParams As New List(Of MySqlParameter)()
                                If String.IsNullOrEmpty(docId) OrElse docId = "0" Then
                                    dParams.Add(New MySqlParameter("@Eid", lastId))
                                    dParams.Add(New MySqlParameter("@Name", txtName.Text))
                                    dParams.Add(New MySqlParameter("@Path", finalPath))
                                    db.idup("INSERT INTO EmployeeDocuments (EmployeeId, DocName, FilePath) VALUES (@Eid, @Name, @Path)", dParams)
                                Else
                                    dParams.Add(New MySqlParameter("@Name", txtName.Text))
                                    dParams.Add(New MySqlParameter("@Path", finalPath))
                                    dParams.Add(New MySqlParameter("@Id", docId))
                                    db.idup("UPDATE EmployeeDocuments SET DocName=@Name, FilePath=@Path WHERE Id=@Id", dParams)
                                End If
                            End If
                        End If
                    Next
                Catch : End Try
            End If
            EmployeeDocsList = New List(Of EmployeeDoc)()

            ' --- Send WhatsApp Notifications for New Creation ---
            If isNewEntry Then
                Dim adminNumbers As String() = {"8220004296"}
                Dim msgText As String = txtModalFirstName.Text & " " & txtModalLastName.Text & " " & txtEmploymentID.Text & " Employee ID has been created."
                ' Run in background to avoid blocking the UI

                System.Threading.ThreadPool.QueueUserWorkItem(Sub(state)
                                                                  For Each num In adminNumbers
                                                                      SendWhatsAppMessage(num, msgText)
                                                                  Next
                                                              End Sub)
            End If


            BindEmployeeTable()
            UpdateStatCards()
            hfSelectedEmployeeId.Value = ""
            hfIsModalOpen.Value = "0"
            ' Redirect to same page after success — prevents double-submit on refresh
            Response.Redirect(Request.Url.AbsolutePath & "?saved=1", False)
            Context.ApplicationInstance.CompleteRequest()

        Catch ex As Exception
            ' Log error and show alert instead of silent redirect to reveal the issue
            Dim errorMsg As String = ex.Message.Replace("'", "").Replace(vbCrLf, " ")
            If ex.InnerException IsNot Nothing Then errorMsg &= " | Inner: " & ex.InnerException.Message.Replace("'", "")

            Session("SaveStaffError") = errorMsg
            Dim jsErr As String = "console.group('Server Save Failure'); console.error('" & errorMsg & "'); console.groupEnd(); hideLoader(); alert('Registration Failed: " & errorMsg & "');"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "saveErr", jsErr, True)


        End Try

    End Sub

    Protected Sub rptStaffList_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptStaffList.ItemCommand
        Dim id As String = e.CommandArgument.ToString()
        ' Explicitly ensure view modal is hidden when switching to edit or another view
        viewEmployeeModal.Attributes("class") = "modal-overlay hidden"

        If e.CommandName = "View" Then
            LoadEmployeeDetails(id, True)
            viewEmployeeModal.Attributes("class") = "modal-overlay"
            _isViewOpened = True
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "openViewModal", "document.getElementById('viewEmployeeModal').classList.remove('hidden');", True)
            upModal.Update()
        ElseIf e.CommandName = "Edit" Then
            OpenEmployeeEditModal(id)
        ElseIf e.CommandName = "DeleteStaff" Then
            Try
                Dim db As New SqlCn()
                db.connect()

                ' Delete the staff record completely from the Employees table
                Dim safeId As String = id.Replace("'", "''")
                db.idu("DELETE FROM Employees WHERE Id = " & safeId)

                ' Rebind tables & stats
                BindEmployeeTable()
                UpdateStatCards()

                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "delSuccess", "alert('Staff deleted successfully!');", True)
            Catch ex As Exception
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "delError", "alert('Error deleting staff: " & ex.Message.Replace("'", "") & "');", True)
            End Try
        End If
    End Sub

    Protected Sub rptBranchStaff_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs)
        If e.CommandName <> "Edit" Then Return

        Dim id As String = e.CommandArgument.ToString()
        branchStaffModal.Attributes("class") = "modal-overlay hidden"
        OpenEmployeeEditModal(id)
    End Sub

    Private Sub OpenEmployeeEditModal(ByVal id As String)
        LoadEmployeeDetails(id, False)
        hfSelectedEmployeeId.Value = id
        hfCurrentStep.Value = "1"
        hfIsModalOpen.Value = "1"
        viewEmployeeModal.Attributes("class") = "modal-overlay hidden"
        addStaffModal.Attributes("class") = "modal-overlay"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "openModal", "document.getElementById('branchStaffModal').classList.add('hidden'); document.getElementById('addStaffModal').classList.remove('hidden');", True)
        upModal.Update()
    End Sub

    Private Sub LoadEmployeeDetails(ByVal id As String, ByVal forView As Boolean)
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dt As DataTable = db.GETDATA("SELECT * FROM Employees WHERE Id = " & id)

            If dt IsNot Nothing AndAlso dt.Rows.Count > 0 Then
                Dim row As DataRow = dt.Rows(0)

                If forView Then
                    ' Fill View Modal
                    Dim fullName As String = row("FullName").ToString()
                    If Not IsDBNull(row("FirstName")) AndAlso Not String.IsNullOrEmpty(row("FirstName").ToString()) Then
                        fullName = row("FirstName").ToString() & " " & row("LastName").ToString()
                        lblViewFirstName.Text = row("FirstName").ToString()
                        lblViewLastName.Text = row("LastName").ToString()
                    Else
                        lblViewFirstName.Text = row("FullName").ToString()
                        lblViewLastName.Text = ""
                    End If
                    lblViewEmpNameHeader.Text = fullName
                    lblViewOfficialPhone.Text = row("OfficialNumber").ToString()
                    lblViewPhone.Text = row("PersonalNumber").ToString()
                    lblViewEmail.Text = row("PersonalEmail").ToString()
                    lblViewDOB.Text = If(IsDBNull(row("DateOfBirth")), "N/A", Convert.ToDateTime(row("DateOfBirth")).ToString("dd MMM yyyy"))
                    lblViewGender.Text = row("Gender").ToString()
                    lblViewMaritalStatus.Text = row("MaritalStatus").ToString()
                    lblViewReferenceID.Text = row("ReferenceID").ToString()
                    lblViewPrimaryEmergencyName.Text = row("PrimaryEmergencyName").ToString()
                    lblViewPrimaryEmergencyPhone.Text = row("PrimaryEmergencyPhone").ToString()
                    lblViewSecondaryEmergencyName.Text = row("SecondaryEmergencyName").ToString()
                    lblViewSecondaryPhone.Text = row("SecondaryEmergencyPhone").ToString()
                    lblViewSecondaryPhone2.Text = row("SecondaryEmergencyPhone2").ToString()
                    lblViewSecondaryRelationship.Text = row("SecondaryRelationship").ToString()
                    lblViewAddress.Text = row("PermanentAddress").ToString()
                    lblViewTempAddress.Text = row("TemporaryAddress").ToString()

                    ' Employee Photo in View modal
                    Dim savedPhoto As String = row("PhotoPath").ToString()
                    If Not String.IsNullOrEmpty(savedPhoto) Then
                        imgViewEmployeePhoto.ImageUrl = "~/" & savedPhoto
                        imgViewEmployeePhoto.Visible = True
                        viewPhotoPlaceholder.Visible = False
                    Else
                        imgViewEmployeePhoto.Visible = False
                        viewPhotoPlaceholder.Visible = True
                    End If
                    lblViewEmpPhotoName.Text = fullName
                    lblViewEmpPhotoDept.Text = row("Designation").ToString()

                    lblViewEmpID.Text = row("EmploymentID").ToString()
                    lblViewDesignation.Text = row("Designation").ToString()
                    lblViewDept.Text = row("Department").ToString()
                    lblViewBranch.Text = row("Branch").ToString()
                    lblViewDOJ.Text = If(IsDBNull(row("DateOfJoining")), "N/A", Convert.ToDateTime(row("DateOfJoining")).ToString("dd MMM yyyy"))

                    Dim isActive As Boolean = Convert.ToBoolean(row("IsActive"))
                    lblViewStatus.Text = If(isActive, "ACTIVE", "INACTIVE")
                    lblViewStatus.Style("color") = If(isActive, "#22c55e", "#ef4444")

                    If Not isActive Then
                        viewRelievedDateContainer.Visible = True
                        If Not IsDBNull(row("RelievedDate")) Then
                            lblViewRelievedDate.Text = Convert.ToDateTime(row("RelievedDate")).ToString("dd MMM yyyy")
                        Else
                            lblViewRelievedDate.Text = Convert.ToDateTime(row("DateOfJoining")).ToString("dd MMM yyyy") & " (DOJ Fallback)"
                        End If
                    Else
                        viewRelievedDateContainer.Visible = False
                    End If

                    lblViewEmpType.Text = row("EmployeeType").ToString()
                    lblViewProbation.Text = row("ProbationMonths").ToString() & " Months"
                    lblViewInterviewer.Text = row("InterviewedBy").ToString()
                    lblViewAppointment.Text = row("AppointmentDetails").ToString()
                    lblViewRights.Text = row("Rights").ToString()
                    lblViewIDPIN.Text = row("EmploymentID").ToString() & " / " & row("PIN").ToString()
                    lblViewCreateID.Text = row("CreateID").ToString()

                    lblViewSalary.Text = "₹ " & row("BaseSalary").ToString()
                    lblViewPerDay.Text = "₹ " & row("PerDay").ToString()
                    lblViewPerHour.Text = "₹ " & row("PerHour").ToString()
                    lblViewESI.Text = If(Convert.ToBoolean(row("IsESIEligible")), "Eligible", "Not Eligible")
                    lblViewPF.Text = If(Convert.ToBoolean(row("IsPFEligible")), "Eligible", "Not Eligible")
                    lblViewAccHolder.Text = row("AccountHolderName").ToString()
                    lblViewAccType.Text = row("AccountType").ToString()
                    lblViewAccNo.Text = row("AccountNumber").ToString()
                    lblViewBank.Text = row("BankName").ToString()
                    lblViewIFSC.Text = row("IFSCCode").ToString()
                    lblViewPAN.Text = row("PANNumber").ToString()
                Else
                    ' Fill Edit Modal Fields
                    If Not IsDBNull(row("FirstName")) AndAlso Not String.IsNullOrEmpty(row("FirstName").ToString()) Then
                        txtModalFirstName.Text = row("FirstName").ToString()
                        txtModalLastName.Text = row("LastName").ToString()
                    Else
                        ' Fallback for old data: put whole name in FirstName
                        txtModalFirstName.Text = row("FullName").ToString()
                        txtModalLastName.Text = ""
                    End If
                    txtOfficialNumber.Text = row("OfficialNumber").ToString()
                    txtPersonalNumber.Text = row("PersonalNumber").ToString()
                    txtPersonalGmail.Text = row("PersonalEmail").ToString()
                    ddlGender.SelectedValue = row("Gender").ToString()
                    txtModalDoj.Text = If(IsDBNull(row("DateOfJoining")), "", Convert.ToDateTime(row("DateOfJoining")).ToString("yyyy-MM-dd"))
                    ddlMaritalStatus.SelectedValue = row("MaritalStatus").ToString()
                    txtDateOfBirth.Text = If(IsDBNull(row("DateOfBirth")), "", Convert.ToDateTime(row("DateOfBirth")).ToString("yyyy-MM-dd"))
                    txtModalTemporaryAddress.Text = row("TemporaryAddress").ToString()
                    txtModalPermanentAddress.Text = row("PermanentAddress").ToString()

                    ' Map DB Primary to UI Secondary (since we renamed it for user)
                    txtSecondaryEmergencyName.Text = row("PrimaryEmergencyName").ToString()
                    txtSecondaryEmergencyPhone.Text = row("PrimaryEmergencyPhone").ToString()
                    txtSecondaryPhone2.Text = row("SecondaryEmergencyPhone2").ToString()
                    ddlSecondaryRelationship.SelectedValue = row("SecondaryRelationship").ToString()

                    ' Show existing photo preview in edit modal
                    Dim existingPhoto As String = row("PhotoPath").ToString()
                    If Not String.IsNullOrEmpty(existingPhoto) Then
                        imgModalPhotoPreview.ImageUrl = "~/" & existingPhoto
                        imgModalPhotoPreview.CssClass = "photo-preview-img"
                        Dim jsShowPhoto As String = "(function(){ var prev=document.getElementById('imgModalPhotoPreview'); var ph=document.getElementById('photo_placeholder'); var dl=document.getElementById('lblDragPhoto'); var sl=document.getElementById('lblPhotoSub'); if(prev){prev.classList.remove('hidden');} if(ph){ph.classList.add('hidden');} if(dl){dl.classList.add('hidden');} if(sl){sl.classList.add('hidden');} })();"
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "showExistingPhoto", jsShowPhoto, True)
                    End If

                    ' Populate and Set Dropdowns
                    ddlDepartment.SelectedValue = row("Department").ToString()
                    PopulateDesignationsByDepartment(ddlDepartment.SelectedValue)
                    ddlModalDesignation.SelectedValue = row("Designation").ToString()

                    ddlModalBranch.SelectedValue = row("Branch").ToString()
                    PopulateShiftsByBranch(ddlModalBranch.SelectedValue)
                    ddlShift.SelectedValue = row("Shift").ToString()

                    ddlEmployeeType.SelectedValue = row("EmployeeType").ToString()
                    txtProbationMonths.Text = row("ProbationMonths").ToString()
                    txtInterviewedBy.Text = row("InterviewedBy").ToString()
                    txtAppointmentDetails.Text = row("AppointmentDetails").ToString()
                    txtEmploymentID.Text = row("EmploymentID").ToString()
                    txtCreateID.Text = row("CreateID").ToString()
                    
                    Dim isUnfrozen As Boolean = (DateTime.Now.Date <= New DateTime(2026, 5, 23))

                    If isUnfrozen Then
                        txtEmploymentID.ReadOnly = False
                        txtEmploymentID.Attributes.Remove("readonly")
                        txtEmploymentID.Style.Remove("background-color")
                        txtEmploymentID.Style.Remove("cursor")
                        
                        txtCreateID.ReadOnly = False
                        txtCreateID.Attributes.Remove("readonly")
                        txtCreateID.Style.Remove("background-color")
                        txtCreateID.Style.Remove("cursor")
                        
                        chkFetchFromEmpID.Disabled = False
                    Else
                        txtEmploymentID.ReadOnly = False
                        txtEmploymentID.Attributes("readonly") = "readonly"
                        txtEmploymentID.Style("background-color") = "#f1f5f9"
                        txtEmploymentID.Style("cursor") = "not-allowed"
                        
                        txtCreateID.ReadOnly = False
                        txtCreateID.Attributes("readonly") = "readonly"
                        txtCreateID.Style("background-color") = "#f1f5f9"
                        txtCreateID.Style("cursor") = "not-allowed"
                        
                        chkFetchFromEmpID.Disabled = True
                    End If

                    ddlRights.SelectedValue = row("Rights").ToString()
                    chkFetchFromEmpID.Checked = False
                    txtSetPin.Text = row("PIN").ToString()

                    Dim bSalary As Decimal = 0
                    Decimal.TryParse(row("BaseSalary").ToString(), bSalary)
                    txtBaseSalary.Text = bSalary.ToString("0.00")
                    txtPerDay.Text = (bSalary / 30D).ToString("0.00")
                    txtPerHour.Text = (bSalary / (30D * 8D)).ToString("0.00")
                    chkESIEligible.Checked = Convert.ToBoolean(row("IsESIEligible"))
                    chkPFEligible.Checked = Convert.ToBoolean(row("IsPFEligible"))
                    txtAccountHolderName.Text = row("AccountHolderName").ToString()
                    ddlAccountType.SelectedValue = row("AccountType").ToString()
                    txtBankName.Text = row("BankName").ToString()
                    txtAccountNumber.Text = row("AccountNumber").ToString()
                    txtIFSCCode.Text = row("IFSCCode").ToString()
                    txtPANNumber.Text = row("PANNumber").ToString()

                    ' Active Status
                    chkIsStaffActive.Checked = Convert.ToBoolean(row("IsActive"))
                    txtRelievedDate.Text = If(IsDBNull(row("RelievedDate")), "", Convert.ToDateTime(row("RelievedDate")).ToString("yyyy-MM-dd"))

                    Dim jsUpdateToggle As String = "setTimeout(function(){ toggleActiveStatus(document.getElementById('" & chkIsStaffActive.ClientID & "')); }, 200);"
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "updateActiveToggle", jsUpdateToggle, True)

                    ' Map face descriptor so it's not lost on update
                    hfFaceDescriptor.Value = row("FaceDescriptor").ToString()

                    ' Load Documents
                    LoadEmployeeDocuments(id)
                End If
            End If
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "errLoad", "alert('Error loading details: " & ex.Message.Replace("'", "") & "');", True)
        End Try

    End Sub

    Protected Sub btnRequestOtp_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnRequestOtp.Click
        ' TODO: Handle requesting OTP
    End Sub

    Protected Sub btnExitCancel_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnExitCancel.Click
        ' Logic to close modal is handled client-side by JS
    End Sub

    Protected Sub btnExitPrev_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnExitPrev.Click
        ' Navigation is handled client-side by JS
    End Sub

    Protected Sub btnExitContinue_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnExitContinue.Click
        ' TODO: Handle continue/complete logic for exit modal steps
    End Sub



    Private Property EmployeeDocsList As List(Of EmployeeDoc)
        Get
            If ViewState("EmployeeDocsList") Is Nothing Then
                ViewState("EmployeeDocsList") = New List(Of EmployeeDoc)()
            End If
            Return DirectCast(ViewState("EmployeeDocsList"), List(Of EmployeeDoc))
        End Get
        Set(ByVal value As List(Of EmployeeDoc))
            ViewState("EmployeeDocsList") = value
        End Set
    End Property

    Protected Sub btnAddDocument_Click(ByVal sender As Object, ByVal e As EventArgs)
        SyncDocsFromRepeater()
        EmployeeDocsList.Add(New EmployeeDoc() With {.Id = 0, .DocName = "", .FilePath = ""})
        BindDocs()
        hfIsModalOpen.Value = "1"
        hfCurrentStep.Value = "3"
    End Sub

    Protected Sub btnRemoveDoc_Click(ByVal sender As Object, ByVal e As EventArgs)
        Dim btn As LinkButton = DirectCast(sender, LinkButton)
        Dim index As Integer = Convert.ToInt32(btn.CommandArgument)
        SyncDocsFromRepeater()
        If index >= 0 AndAlso index < EmployeeDocsList.Count Then
            EmployeeDocsList.RemoveAt(index)
        End If
        BindDocs()
        hfIsModalOpen.Value = "1"
        hfCurrentStep.Value = "3"
    End Sub

    Private Sub SyncDocsFromRepeater()
        If rptDocuments Is Nothing Then Return
        For Each item As RepeaterItem In rptDocuments.Items
            Dim txtName As TextBox = DirectCast(item.FindControl("txtDocName"), TextBox)
            Dim hfId As HiddenField = DirectCast(item.FindControl("hfDocId"), HiddenField)
            Dim hfPath As HiddenField = DirectCast(item.FindControl("hfFilePath"), HiddenField)
            Dim index As Integer = item.ItemIndex

            If txtName IsNot Nothing AndAlso hfPath IsNot Nothing AndAlso index < EmployeeDocsList.Count Then
                EmployeeDocsList(index).DocName = txtName.Text
                EmployeeDocsList(index).FilePath = hfPath.Value
            End If
        Next
    End Sub

    Private Sub BindDocs()
        rptDocuments.DataSource = EmployeeDocsList
        rptDocuments.DataBind()
        upDocuments.Update()
    End Sub

    Private Sub LoadEmployeeDocuments(ByVal empId As String)
        Dim db As New SqlCn()
        db.connect()
        Dim dt As DataTable = db.GETDATA("SELECT Id, EmployeeId, DocName, FilePath FROM EmployeeDocuments WHERE EmployeeId = " & empId)
        EmployeeDocsList = New List(Of EmployeeDoc)()
        If dt IsNot Nothing Then
            For Each row As DataRow In dt.Rows
                EmployeeDocsList.Add(New EmployeeDoc() With {
                    .Id = Convert.ToInt32(row("Id")),
                    .DocName = row("DocName").ToString(),
                    .FilePath = row("FilePath").ToString()
                })
            Next
        End If
        BindDocs()
    End Sub

    Private Sub SendWhatsAppMessage(ByVal phoneNumber As String, ByVal message As String)
        Try
            ' === Green API - FREE WhatsApp Messaging ===
            ' Setup steps (one-time only):
            '   1. Go to https://console.green-api.com and create a FREE account
            '   2. Create an Instance → scan the QR code with any WhatsApp phone (your sender number)
            '   3. Copy the Instance ID and API Token below
            Dim instanceId As String = "ENTER_INSTANCE_ID"   ' e.g., 1101234567
            Dim apiToken As String = "ENTER_API_TOKEN"      ' e.g., abc123xyz...

            Dim url As String = "https://api.green-api.com/waInstance" & instanceId & "/sendMessage/" & apiToken


            ' WhatsApp chat ID format: countrycode+number@c.us
            Dim safeMessage As String = message.Replace("""", "'").Replace(Chr(10), " ").Replace(Chr(13), " ")
            Dim body As String = "{""chatId"":""+91" & phoneNumber & "@c.us"",""message"":""" & safeMessage & """}"

            Dim request As System.Net.HttpWebRequest = DirectCast(System.Net.WebRequest.Create(url), System.Net.HttpWebRequest)
            request.Method = "POST"
            request.ContentType = "application/json"
            request.Timeout = 15000 ' 15 seconds

            Dim byteData As Byte() = System.Text.Encoding.UTF8.GetBytes(body)
            request.ContentLength = byteData.Length
            Using stream As System.IO.Stream = request.GetRequestStream()
                stream.Write(byteData, 0, byteData.Length)
            End Using

            Using response As System.Net.HttpWebResponse = DirectCast(request.GetResponse(), System.Net.HttpWebResponse)
                ' Message sent successfully
            End Using

        Catch ex As Exception
            ' Fail silently — do not block the save process
            System.Diagnostics.Debug.WriteLine("WhatsApp notification failed: " & ex.Message)
        End Try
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

    Private Function ParseModalDate(ByVal dateStr As String) As Object
        If String.IsNullOrEmpty(dateStr) Then Return DBNull.Value
        Dim d As DateTime
        Dim formats As String() = {"dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "MM-dd-yyyy", "MM/dd/yyyy"}
        If DateTime.TryParseExact(dateStr.Trim(), formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, d) Then
            Return d.ToString("yyyy-MM-dd")
        End If
        If DateTime.TryParse(dateStr, d) Then
            Return d.ToString("yyyy-MM-dd")
        End If
        Return DBNull.Value
    End Function

    Protected Overrides Sub OnPreRender(ByVal e As EventArgs)
        MyBase.OnPreRender(e)

        If Not _isViewOpened Then
            viewEmployeeModal.Attributes("class") = "modal-overlay hidden"
        Else
            viewEmployeeModal.Attributes("class") = "modal-overlay"
        End If

        If Not _isBranchOpened Then
            branchStaffModal.Attributes("class") = "modal-overlay hidden"
        Else
            branchStaffModal.Attributes("class") = "modal-overlay"
        End If
    End Sub

End Class

