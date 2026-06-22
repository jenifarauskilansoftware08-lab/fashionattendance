Imports System.Data
Imports System.Web.UI.WebControls

Partial Public Class WeekendsPaidLeaves
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            LoadDepartments()
            InitializeRuleTables()
            LoadAttendanceSettings() ' Load persisted data from DB
        Else
            ' Re-show modal if it was open (needed for AutoPostBack on ddlModalDept)
            If hfIsModalOpen.Value = "true" Then
                pnlRuleModalOverlay.Visible = True
                pnlRuleModalOverlay.CssClass = "modal-overlay show"
            End If
        End If
    End Sub

    Private Sub InitializeRuleTables()
        ' Late Entry Table
        Dim dtLate As New DataTable()
        dtLate.Columns.Add("Dept")
        dtLate.Columns.Add("Designation")
        dtLate.Columns.Add("GraceTime")
        dtLate.Columns.Add("EarlyExitGrace")
        dtLate.Columns.Add("MaxLateDays")
        dtLate.Columns.Add("DeductType")
        ViewState("LateRules") = dtLate

        ' Permission Table
        Dim dtPerm As New DataTable()
        dtPerm.Columns.Add("Dept")
        dtPerm.Columns.Add("Designation")
        dtPerm.Columns.Add("GraceTime")
        dtPerm.Columns.Add("EarlyExitGrace")
        dtPerm.Columns.Add("MaxLateDays")
        dtPerm.Columns.Add("DeductType")
        ViewState("PermRules") = dtPerm
    End Sub

    Private Sub LoadAttendanceSettings()
        Try
            Dim db As New SqlCn()
            db.connect()

            ' 1. Load Global Settings (Weekly Offs & Quotas)
            Dim dtSettings As DataTable = db.GETDATA("SELECT * FROM AttendanceSettings WHERE Id = 1")
            If dtSettings IsNot Nothing AndAlso dtSettings.Rows.Count > 0 Then
                Dim row As DataRow = dtSettings.Rows(0)
                Dim offs As String = row("WeeklyOffs").ToString()

                ' Update Day active classes
                lnkDaySun.CssClass = "day-block" & If(offs.Contains("Sun"), " active", "")
                lnkDayMon.CssClass = "day-block" & If(offs.Contains("Mon"), " active", "")
                lnkDayTue.CssClass = "day-block" & If(offs.Contains("Tue"), " active", "")
                lnkDayWed.CssClass = "day-block" & If(offs.Contains("Wed"), " active", "")
                lnkDayThu.CssClass = "day-block" & If(offs.Contains("Thu"), " active", "")
                lnkDayFri.CssClass = "day-block" & If(offs.Contains("Fri"), " active", "")
                lnkDaySat.CssClass = "day-block" & If(offs.Contains("Sat"), " active", "")

                ' Update Quotas
                txtQuotaJan.Text = row("JanQuota").ToString()
                txtQuotaFeb.Text = row("FebQuota").ToString()
                txtQuotaMar.Text = row("MarQuota").ToString()
                txtQuotaApr.Text = row("AprQuota").ToString()
                txtQuotaMay.Text = row("MayQuota").ToString()
                txtQuotaJun.Text = row("JunQuota").ToString()
                txtQuotaJul.Text = row("JulQuota").ToString()
                txtQuotaAug.Text = row("AugQuota").ToString()
                txtQuotaSep.Text = row("SepQuota").ToString()
                txtQuotaOct.Text = row("OctQuota").ToString()
                txtQuotaNov.Text = row("NovQuota").ToString()
                txtQuotaDec.Text = row("DecQuota").ToString()
            End If

            ' 2. Load Detail Rules
            Dim dtLate As DataTable = db.GETDATA("SELECT Department as Dept, Designation, GraceTime, EarlyExitGrace, MaxLateDays, DeductType FROM AttendanceDetailRules WHERE RuleType = 'LATE'")
            If dtLate IsNot Nothing AndAlso dtLate.Rows.Count > 0 Then
                ViewState("LateRules") = dtLate
                rptLateRules.DataSource = dtLate
                rptLateRules.DataBind()
            End If

            Dim dtPerm As DataTable = db.GETDATA("SELECT Department as Dept, Designation, GraceTime, EarlyExitGrace, MaxLateDays, DeductType FROM AttendanceDetailRules WHERE RuleType = 'PERM'")
            If dtPerm IsNot Nothing AndAlso dtPerm.Rows.Count > 0 Then
                ViewState("PermRules") = dtPerm
                rptPermRules.DataSource = dtPerm
                rptPermRules.DataBind()
            End If
        Catch ex As Exception
        End Try
    End Sub

    Protected Sub btnAddLateEntry_Click(sender As Object, e As EventArgs)
        If ddlDept.SelectedValue = "" Then Return

        Dim dt As DataTable = CType(ViewState("LateRules"), DataTable)
        dt.Rows.Add(ddlDept.SelectedValue, ddlDesignation.SelectedValue, txtGraceTime.Text, txtEarlyExitGrace.Text, txtMaxLateDays.Text, ddlLateDeductType.SelectedItem.Text)
        ViewState("LateRules") = dt
        rptLateRules.DataSource = dt
        rptLateRules.DataBind()

        ' Clear fields after ADD
        ddlDept.SelectedIndex = 0
        ddlDesignation.Items.Clear()
        ddlDesignation.Items.Add(New ListItem("Select Designation", ""))
        txtGraceTime.Text = "0"
        txtEarlyExitGrace.Text = "0"
        txtMaxLateDays.Text = "0"
        ddlLateDeductType.SelectedIndex = 0
    End Sub

    Protected Sub rptLateRules_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        Dim index As Integer = CInt(e.CommandArgument)
        ShowRuleModal("LATE", index, e.CommandName)
    End Sub

    Protected Sub btnAddPermEntry_Click(sender As Object, e As EventArgs)
        If ddlPermDept.SelectedValue = "" Then Return

        Dim dt As DataTable = CType(ViewState("PermRules"), DataTable)
        dt.Rows.Add(ddlPermDept.SelectedValue, ddlPermDesignation.SelectedValue, txtPermGraceTime.Text, txtPermEarlyExitGrace.Text, txtPermMaxLateDays.Text, ddlPermDeductType.SelectedItem.Text)
        ViewState("PermRules") = dt
        rptPermRules.DataSource = dt
        rptPermRules.DataBind()

        ' Clear fields after ADD
        ddlPermDept.SelectedIndex = 0
        ddlPermDesignation.Items.Clear()
        ddlPermDesignation.Items.Add(New ListItem("Select Designation", ""))
        txtPermGraceTime.Text = "0"
        txtPermEarlyExitGrace.Text = "0"
        txtPermMaxLateDays.Text = "0"
        ddlPermDeductType.SelectedIndex = 0
    End Sub

    Protected Sub rptPermRules_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        Dim index As Integer = CInt(e.CommandArgument)
        ShowRuleModal("PERM", index, e.CommandName)
    End Sub

    Private Sub ShowRuleModal(ByVal ruleType As String, ByVal index As Integer, ByVal mode As String)
        hfActiveRuleType.Value = ruleType
        hfActiveRuleIndex.Value = index.ToString()
        hfModalMode.Value = mode
        hfIsModalOpen.Value = "true"
        lblModalTitle.Text = If(mode = "View", "View Rule Details", "Edit Rule Details")

        Dim dt As DataTable = CType(If(ruleType = "LATE", ViewState("LateRules"), ViewState("PermRules")), DataTable)
        Dim row As DataRow = dt.Rows(index)

        ' Set Visibility based on mode
        Dim isEdit As Boolean = (mode = "Edit")
        ddlModalDept.Visible = isEdit
        lblModalDeptValue.Visible = Not isEdit
        ddlModalDesig.Visible = isEdit
        lblModalDesigValue.Visible = Not isEdit
        txtModalGrace.Visible = isEdit
        lblModalGraceValue.Visible = Not isEdit
        txtModalEarly.Visible = isEdit
        lblModalEarlyValue.Visible = Not isEdit
        txtModalMax.Visible = isEdit
        lblModalMaxValue.Visible = Not isEdit
        ddlModalDeduct.Visible = isEdit
        lblModalDeductValue.Visible = Not isEdit
        btnUpdateRule.Visible = isEdit

        ' Populate Values
        If isEdit Then
            Try
                ddlModalDept.SelectedValue = row("Dept").ToString()
                PopulateDesignations(ddlModalDept.SelectedValue, ddlModalDesig)
                ddlModalDesig.SelectedValue = row("Designation").ToString()
            Catch
            End Try
            txtModalGrace.Text = row("GraceTime").ToString()
            txtModalEarly.Text = row("EarlyExitGrace").ToString()
            txtModalMax.Text = row("MaxLateDays").ToString()
            Try
                Dim dType As String = row("DeductType").ToString()
                ddlModalDeduct.SelectedValue = If(dType.Contains("Minute"), "Minute", "Hour")
            Catch
            End Try
        Else
            lblModalDeptValue.Text = row("Dept").ToString()
            lblModalDesigValue.Text = row("Designation").ToString()
            lblModalGraceValue.Text = row("GraceTime").ToString()
            lblModalEarlyValue.Text = row("EarlyExitGrace").ToString()
            lblModalMaxValue.Text = row("MaxLateDays").ToString()
            lblModalDeductValue.Text = row("DeductType").ToString()
        End If

        pnlRuleModalOverlay.Visible = True
        pnlRuleModalOverlay.CssClass = "modal-overlay show"
    End Sub

    Protected Sub btnCloseModal_Click(sender As Object, e As EventArgs)
        hfIsModalOpen.Value = "false"
        pnlRuleModalOverlay.Visible = False
        pnlRuleModalOverlay.CssClass = "modal-overlay"
    End Sub

    Protected Sub btnUpdateRule_Click(sender As Object, e As EventArgs)
        Dim ruleType As String = hfActiveRuleType.Value
        Dim index As Integer = CInt(hfActiveRuleIndex.Value)

        Dim dt As DataTable = CType(If(ruleType = "LATE", ViewState("LateRules"), ViewState("PermRules")), DataTable)
        Dim row As DataRow = dt.Rows(index)

        row("Dept") = ddlModalDept.SelectedValue
        row("Designation") = ddlModalDesig.SelectedValue
        row("GraceTime") = txtModalGrace.Text
        row("EarlyExitGrace") = txtModalEarly.Text
        row("MaxLateDays") = txtModalMax.Text
        row("DeductType") = ddlModalDeduct.SelectedItem.Text

        If ruleType = "LATE" Then
            ViewState("LateRules") = dt
            rptLateRules.DataSource = dt
            rptLateRules.DataBind()
        Else
            ViewState("PermRules") = dt
            rptPermRules.DataSource = dt
            rptPermRules.DataBind()
        End If

        btnCloseModal_Click(Nothing, Nothing)
    End Sub

    Protected Sub ddlModalDept_SelectedIndexChanged(sender As Object, e As EventArgs)
        PopulateDesignations(ddlModalDept.SelectedValue, ddlModalDesig)
    End Sub

    Private Sub LoadDepartments()
        Try
            Dim db As New SqlCn()
            db.connect()
            Dim dtDepts As DataTable = db.GETDATA("SELECT DISTINCT DepartmentName FROM DepartmentInfo ORDER BY DepartmentName")

            ddlDept.Items.Clear()
            ddlDept.Items.Add(New ListItem("Select Department", ""))
            ddlPermDept.Items.Clear()
            ddlPermDept.Items.Add(New ListItem("Select Department", ""))
            ddlModalDept.Items.Clear()
            ddlModalDept.Items.Add(New ListItem("Select Department", ""))

            If dtDepts IsNot Nothing Then
                For Each row As DataRow In dtDepts.Rows
                    Dim deptName As String = row("DepartmentName").ToString()
                    ddlDept.Items.Add(New ListItem(deptName, deptName))
                    ddlPermDept.Items.Add(New ListItem(deptName, deptName))
                    ddlModalDept.Items.Add(New ListItem(deptName, deptName))
                Next
            End If
        Catch ex As Exception
        End Try
    End Sub

    Protected Sub ddlDept_SelectedIndexChanged(ByVal sender As Object, ByVal e As EventArgs)
        PopulateDesignations(ddlDept.SelectedValue, ddlDesignation)
    End Sub

    Protected Sub ddlPermDept_SelectedIndexChanged(ByVal sender As Object, ByVal e As EventArgs)
        PopulateDesignations(ddlPermDept.SelectedValue, ddlPermDesignation)
    End Sub

    Private Sub PopulateDesignations(ByVal deptName As String, ByVal ddlToPopulate As DropDownList)
        ddlToPopulate.Items.Clear()
        ddlToPopulate.Items.Add(New ListItem("Select Designation", ""))
        If Not String.IsNullOrEmpty(deptName) Then
            Try
                Dim db As New SqlCn()
                db.connect()
                Dim safeD As String = deptName.Replace("'", "''")
                Dim dtDesig As DataTable = db.GETDATA("SELECT DISTINCT Designation FROM DepartmentInfo WHERE DepartmentName = '" + safeD + "' ORDER BY Designation")
                If dtDesig IsNot Nothing Then
                    For Each row As DataRow In dtDesig.Rows
                        ddlToPopulate.Items.Add(New ListItem(row("Designation").ToString(), row("Designation").ToString()))
                    Next
                End If
            Catch ex As Exception
            End Try
        End If
    End Sub

    ' Handles the click event for all weekly day link buttons.
    Protected Sub DayLinkButton_Click(ByVal sender As Object, ByVal e As EventArgs) Handles lnkDaySun.Click, lnkDayMon.Click, lnkDayTue.Click, lnkDayWed.Click, lnkDayThu.Click, lnkDayFri.Click, lnkDaySat.Click
        Dim clickedDay As LinkButton = DirectCast(sender, LinkButton)
        If clickedDay.CssClass.Contains("active") Then
            clickedDay.CssClass = clickedDay.CssClass.Replace(" active", "")
        Else
            clickedDay.CssClass = clickedDay.CssClass & " active"
        End If
    End Sub

    Protected Sub btnClose_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnClose.Click
        Response.Redirect("Settings.aspx")
    End Sub

    Protected Sub btnSaveSettings_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnSaveSettings.Click
        Try
            Dim db As New SqlCn()
            db.connect()

            ' 1. Save Global Settings
            Dim days As New System.Collections.Generic.List(Of String)()
            If lnkDaySun.CssClass.Contains("active") Then days.Add("Sun")
            If lnkDayMon.CssClass.Contains("active") Then days.Add("Mon")
            If lnkDayTue.CssClass.Contains("active") Then days.Add("Tue")
            If lnkDayWed.CssClass.Contains("active") Then days.Add("Wed")
            If lnkDayThu.CssClass.Contains("active") Then days.Add("Thu")
            If lnkDayFri.CssClass.Contains("active") Then days.Add("Fri")
            If lnkDaySat.CssClass.Contains("active") Then days.Add("Sat")
            Dim offsStr As String = String.Join(",", days)

            Dim qSettings As String = String.Format("UPDATE AttendanceSettings SET WeeklyOffs='{0}', JanQuota={1}, FebQuota={2}, MarQuota={3}, AprQuota={4}, MayQuota={5}, JunQuota={6}, JulQuota={7}, AugQuota={8}, SepQuota={9}, OctQuota={10}, NovQuota={11}, DecQuota={12} WHERE Id=1",
                offsStr, Val(txtQuotaJan.Text), Val(txtQuotaFeb.Text), Val(txtQuotaMar.Text), Val(txtQuotaApr.Text), Val(txtQuotaMay.Text), Val(txtQuotaJun.Text), Val(txtQuotaJul.Text), Val(txtQuotaAug.Text), Val(txtQuotaSep.Text), Val(txtQuotaOct.Text), Val(txtQuotaNov.Text), Val(txtQuotaDec.Text))
            db.idu(qSettings)

            ' 2. Save Detail Rules (Clear and Re-insert)
            db.idu("DELETE FROM AttendanceDetailRules")

            ' Late Rules
            Dim dtLate As DataTable = CType(ViewState("LateRules"), DataTable)
            For Each row As DataRow In dtLate.Rows
                Dim q As String = String.Format("INSERT INTO AttendanceDetailRules (RuleType, Department, Designation, GraceTime, EarlyExitGrace, MaxLateDays, DeductType) VALUES ('LATE', '{0}', '{1}', '{2}', '{3}', '{4}', '{5}')",
                    row("Dept").ToString().Replace("'", "''"), row("Designation").ToString().Replace("'", "''"), row("GraceTime").ToString().Replace("'", "''"), row("EarlyExitGrace").ToString().Replace("'", "''"), row("MaxLateDays").ToString().Replace("'", "''"), row("DeductType").ToString().Replace("'", "''"))
                db.idu(q)
            Next

            ' Perm Rules
            Dim dtPerm As DataTable = CType(ViewState("PermRules"), DataTable)
            For Each row As DataRow In dtPerm.Rows
                Dim q As String = String.Format("INSERT INTO AttendanceDetailRules (RuleType, Department, Designation, GraceTime, EarlyExitGrace, MaxLateDays, DeductType) VALUES ('PERM', '{0}', '{1}', '{2}', '{3}', '{4}', '{5}')",
                    row("Dept").ToString().Replace("'", "''"), row("Designation").ToString().Replace("'", "''"), row("GraceTime").ToString().Replace("'", "''"), row("EarlyExitGrace").ToString().Replace("'", "''"), row("MaxLateDays").ToString().Replace("'", "''"), row("DeductType").ToString().Replace("'", "''"))
                db.idu(q)
            Next

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "success", "alert('Settings Saved Successfully!');", True)
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "err", "alert('Error saving: " & ex.Message.Replace("'", "") & "');", True)
        End Try
    End Sub
End Class
