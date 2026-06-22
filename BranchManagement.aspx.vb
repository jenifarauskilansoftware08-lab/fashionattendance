    Partial Public Class BranchManagement
        Inherits System.Web.UI.Page

        '' Page Header Controls
        'Protected WithEvents pnlPageHeader As Global.System.Web.UI.WebControls.Panel
        'Protected WithEvents h1SettingsHeader As Global.System.Web.UI.aspxControls.aspxGenericControl ' h1 tag
        'Protected WithEvents pSettingsDescription As Global.System.Web.UI.aspxControls.aspxGenericControl ' p tag
        'Protected WithEvents ddlBranches As Global.System.Web.UI.WebControls.DropDownList

        '' Management Container Controls
        'Protected WithEvents pnlManagementContainer As Global.System.Web.UI.WebControls.Panel
        'Protected WithEvents h2BranchManagementTitle As Global.System.Web.UI.aspxControls.aspxGenericControl ' h2 tag
        'Protected WithEvents hlClose As Global.System.Web.UI.WebControls.HyperLink

        '' Branch List Container
        'Protected WithEvents pnlBranchList As Global.System.Web.UI.WebControls.Panel

        '' Head Office Branch Item Controls
        'Protected WithEvents h3HeadOfficeName As Global.System.Web.UI.aspxControls.aspxGenericControl ' h3 tag
        'Protected WithEvents pHeadOfficeAddress As Global.System.Web.UI.aspxControls.aspxGenericControl ' p tag
        'Protected WithEvents h4HeadOfficeManager As Global.System.Web.UI.aspxControls.aspxGenericControl ' h4 tag
        'Protected WithEvents pHeadOfficeBank As Global.System.Web.UI.aspxControls.aspxGenericControl ' p tag
        'Protected WithEvents lblHeadOfficeRent As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents lblHeadOfficeCurrentCapacity As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents lblHeadOfficeMaxCapacity As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents btnEditHeadOffice As Global.System.Web.UI.WebControls.LinkButton
        'Protected WithEvents btnDeleteHeadOffice As Global.System.Web.UI.WebControls.LinkButton

        '' Downtown Branch Item Controls
        'Protected WithEvents h3DowntownBranchName As Global.System.Web.UI.aspxControls.aspxGenericControl ' h3 tag
        'Protected WithEvents pDowntownBranchAddress As Global.System.Web.UI.aspxControls.aspxGenericControl ' p tag
        'Protected WithEvents h4DowntownBranchManager As Global.System.Web.UI.aspxControls.aspxGenericControl ' h4 tag
        'Protected WithEvents pDowntownBranchBank As Global.System.Web.UI.aspxControls.aspxGenericControl ' p tag
        'Protected WithEvents lblDowntownBranchRent As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents lblDowntownBranchCurrentCapacity As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents lblDowntownBranchMaxCapacity As Global.System.Web.UI.WebControls.Label
        'Protected WithEvents btnEditDowntownBranch As Global.System.Web.UI.WebControls.LinkButton
        'Protected WithEvents btnDeleteDowntownBranch As Global.System.Web.UI.WebControls.LinkButton


        Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
            If Not IsPostBack Then
                LoadBranches()
            End If
        End Sub

        Private Sub LoadBranches()
            Dim db As New SqlCn()
        db.connect()
        db.conn.Open()
        Dim dtBranches As New Data.DataTable()

        Try
            Dim cmdStr As String = "SELECT * FROM BranchInfo"
            Dim cmd As New MySql.Data.MySqlClient.MySqlCommand(cmdStr, db.conn)
            Dim da As New MySql.Data.MySqlClient.MySqlDataAdapter(cmd)
            da.Fill(dtBranches)

            ' Add new column for ShiftsText
            dtBranches.Columns.Add("ShiftsText", GetType(String))

            For Each row As Data.DataRow In dtBranches.Rows
                Dim branchId As Integer = Convert.ToInt32(row("BranchId"))
                Dim shiftsStr As String = GetShiftsForBranch(branchId, db)
                row("ShiftsText") = If(String.IsNullOrEmpty(shiftsStr), "No Shifts", shiftsStr)
            Next

            rptBranches.DataSource = dtBranches
            rptBranches.DataBind()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "err", $"alert('Error loading branches: {ex.Message}');", True)
        Finally
            If db.conn.State = Data.ConnectionState.Open Then
                db.conn.Close()
            End If
        End Try
    End Sub

    Private Function GetShiftsForBranch(branchId As Integer, db As SqlCn) As String
        Dim shifts As New System.Collections.Generic.List(Of String)()
        Dim cmdStr As String = $"SELECT ShiftName, InTime, OutTime FROM BranchShifts WHERE BranchId = {branchId}"
        Dim cmd As New MySql.Data.MySqlClient.MySqlCommand(cmdStr, db.conn)

        Using reader As MySql.Data.MySqlClient.MySqlDataReader = cmd.ExecuteReader()
            While reader.Read()
                Dim shiftName As String = reader("ShiftName").ToString()
                Dim inTime As String = reader("InTime").ToString()
                Dim outTime As String = reader("OutTime").ToString()
                
                Try
                    inTime = DateTime.Parse(inTime).ToString("hh:mm tt")
                    outTime = DateTime.Parse(outTime).ToString("hh:mm tt")
                Catch
                End Try

                shifts.Add($"{shiftName} ({inTime} - {outTime})")
            End While
        End Using

        Return String.Join("<br/>", shifts)
    End Function

    Protected Sub rptBranches_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        Dim branchId As String = e.CommandArgument.ToString()

        If e.CommandName = "EditBranch" Then
            Dim branchName As String = e.CommandArgument.ToString()
            Response.Redirect($"RegisterNewBranch.aspx?editBranch={Server.UrlEncode(branchName)}")
        ElseIf e.CommandName = "DeleteBranch" Then
            Try
                Dim db As New SqlCn()
                db.connect()
                db.conn.Open()
                Dim cmd As New MySql.Data.MySqlClient.MySqlCommand($"DELETE FROM BranchInfo WHERE BranchId={branchId}", db.conn)
                cmd.ExecuteNonQuery()
                db.conn.Close()
                    LoadBranches()
                Catch ex As Exception
                     ScriptManager.RegisterStartupScript(Me, Me.GetType(), "err", $"alert('Error deleting branch: {ex.Message}');", True)
                End Try
            End If
        End Sub

    End Class

