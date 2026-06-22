Imports System
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Collections.Generic
Imports System.Web.Script.Serialization
Imports System.IO
Imports System.Net
Imports System.Text
Imports System.Linq
Imports System.Configuration

Partial Public Class EmpWorkEntryReport
    Inherits System.Web.UI.Page

    ' =============================
    ' GLOBAL STORAGE
    ' =============================
    Public Shared Property WorkEntries As New List(Of EmpWorkReportData)
    Private Const DATA_FILE As String = "WorkEntries.json"


    ' =============================
    ' PAGE LOAD
    ' =============================
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Request.QueryString("action") = "speech" Then
            System.Net.ServicePointManager.SecurityProtocol = System.Net.SecurityProtocolType.Tls12 Or System.Net.SecurityProtocolType.Tls11
            HandleSpeech()
            Return
        ElseIf Request.QueryString("action") = "summarize" Then
            HandleSummarize()
            Return
        End If

        LoadDataFromFile()

        If Not IsPostBack Then

            Dim empName = If(Session("UserName"), "uva")
            Dim empId = If(Session("UserId"), "diwa@123")
            Dim branch = If(Session("Branch"), "Chennai")
            Dim dept = If(Session("Designation"), "Staff")

            txtEmpName.Text = empName
            txtEmpNo.Text = empId
            txtBranch.Text = branch
            txtDepartment.Text = dept

            txtRequestNo.Text = GetNextRequestNo()
            txtCNo.Text = GetNextSNo(empId)

            BindGrid()
        End If
    End Sub

    Private Sub HandleSpeech()
        Response.Clear()
        Response.ContentType = "application/json"

        Try
            If Request.Files.Count = 0 Then
                Response.Write("{""text"":""No file received""}")
                Response.End()
            End If

            Dim file = Request.Files(0)
            Dim bytes As Byte()
            Using ms As New MemoryStream()
                file.InputStream.CopyTo(ms)
                bytes = ms.ToArray()
            End Using

            Dim lang = Request.Form("language")
            If String.IsNullOrEmpty(lang) Then lang = "Auto Detect"

            Dim summary = ProcessWithGemini(bytes, lang)

            Dim js As New JavaScriptSerializer()
            Response.Write(js.Serialize(New With {.text = summary}))

        Catch ex As Exception
            Dim js As New JavaScriptSerializer()
            Response.Write(js.Serialize(New With {.text = "Error: " & ex.Message}))
        End Try

        Response.End()
    End Sub

    Private Sub HandleSummarize()
        Try
            Response.ContentType = "application/json"
            Dim transcript = Request.Form("transcript")
            Dim lang = Request.Form("language")
            
            If String.IsNullOrEmpty(transcript) Then
                Response.Write("{""text"":""""}")
                Response.End()
            End If

            Dim summary = ProcessWithGemini(transcript, lang)

            Dim js As New JavaScriptSerializer()
            Response.Write(js.Serialize(New With {.text = summary}))

        Catch ex As Exception
            Dim js As New JavaScriptSerializer()
            Response.Write(js.Serialize(New With {.text = "Error: " & ex.Message}))
        End Try

        Response.End()
    End Sub

    Private Function ProcessWithGemini(transcript As String, sourceLang As String) As String
        Dim lastErr As String = ""
        ' Prioritize most stable versions and models
        Dim versions As String() = {"v1beta"}
        Dim models As String() = {"gemini-3.1-flash-lite", "gemini-flash-lite-latest", "gemini-2.5-flash", "gemini-flash-latest", "gemini-3.5-flash"}
        
        Dim apiKey As String = ConfigurationManager.AppSettings("GeminiApiKey")
        If apiKey Is Nothing OrElse apiKey.Trim() = "" Then Return transcript
        apiKey = apiKey.Trim()

        ' Ensure TLS 1.2
        System.Net.ServicePointManager.SecurityProtocol = System.Net.SecurityProtocolType.Tls12 Or System.Net.SecurityProtocolType.Tls11

        For Each ver In versions
            For Each modelName In models
                Try
                    Dim url = String.Format("https://generativelanguage.googleapis.com/{0}/models/{1}:generateContent?key={2}", ver, modelName, apiKey)
                    Dim request = CType(System.Net.WebRequest.Create(url), System.Net.HttpWebRequest)
                    request.Method = "POST"
                    request.ContentType = "application/json"
                    request.Timeout = 15000 ' Faster timeout for retries
                    request.UserAgent = "Mozilla/5.0"

                    Dim prompt = "Review the following work details spoken by an employee in " & If(String.IsNullOrEmpty(sourceLang), "their native language", sourceLang) & ". " & vbCrLf &
                                 "Tasks: " & transcript & vbCrLf & vbCrLf &
                                 "CRITICAL INSTRUCTIONS:" & vbCrLf &
                                 "1. Output ONLY a clear, professional summary in English." & vbCrLf &
                                 "2. Format it as a single concise paragraph (max 3 sentences)." & vbCrLf &
                                 "3. Must be in English even if input is Tamil or other." & vbCrLf &
                                 "4. Do NOT include phrases like 'The employee mentioned' or 'The summary is'." & vbCrLf &
                                 "5. If the input is a greeting, single word, or very short phrase, simply translate it directly to English. Do NOT write disclaimers or conversational replies (e.g. do NOT say 'No specific tasks were provided')."

                    Dim payloadObj As New Dictionary(Of String, Object) From {
                        {"contents", New Object() {
                            New Dictionary(Of String, Object) From {
                                {"parts", New Object() {
                                    New Dictionary(Of String, Object) From {{"text", prompt}}
                                }}
                            }
                        }},
                        {"generationConfig", New Dictionary(Of String, Object) From {
                            {"temperature", 0.4},
                            {"topP", 0.8},
                            {"maxOutputTokens", 400}
                        }}
                    }
                    
                    Dim serializer As New JavaScriptSerializer()
                    serializer.MaxJsonLength = Integer.MaxValue
                    Dim payload = serializer.Serialize(payloadObj)
                    Dim bytesArr = System.Text.Encoding.UTF8.GetBytes(payload)
                    Using s = request.GetRequestStream(): s.Write(bytesArr, 0, bytesArr.Length): End Using

                    Using response = CType(request.GetResponse(), System.Net.HttpWebResponse)
                        Using reader As New System.IO.StreamReader(response.GetResponseStream())
                            Dim result = reader.ReadToEnd()
                            If String.IsNullOrEmpty(result) Then Continue For
                            
                            Dim resDict = serializer.Deserialize(Of Dictionary(Of String, Object))(result)
                            If Not resDict.ContainsKey("candidates") Then Continue For
                            Dim candidates = TryCast(resDict("candidates"), System.Collections.ArrayList)
                            If candidates IsNot Nothing AndAlso candidates.Count > 0 Then
                                Dim candDict = TryCast(candidates(0), Dictionary(Of String, Object))
                                If candDict IsNot Nothing AndAlso candDict.ContainsKey("content") Then
                                    Dim content = TryCast(candDict("content"), Dictionary(Of String, Object))
                                    If content IsNot Nothing AndAlso content.ContainsKey("parts") Then
                                        Dim parts = TryCast(content("parts"), System.Collections.ArrayList)
                                        If parts IsNot Nothing AndAlso parts.Count > 0 Then
                                            Dim firstPart = TryCast(parts(0), Dictionary(Of String, Object))
                                            If firstPart IsNot Nothing AndAlso firstPart.ContainsKey("text") Then
                                                Return firstPart("text").ToString().Trim()
                                            End If
                                        End If
                                    End If
                                End If
                            End If
                        End Using
                    End Using
                Catch ex As Exception
                    lastErr = ex.Message
                    ' If it's a 404, try the next combination
                    If ex.Message.Contains("404") Then Continue For
                    ' If it's another error, we might want to know
                End Try
            Next
        Next
        Return "Translation failed: " & lastErr & " (Key: " & apiKey.Substring(0, 4) & "...)"
    End Function

    Private Function ProcessWithGemini(audioBytes As Byte(), lang As String) As String
        Dim lastErr As String = ""
        Dim versions As String() = {"v1beta"}
        Dim models As String() = {"gemini-3.1-flash-lite", "gemini-flash-lite-latest", "gemini-2.5-flash", "gemini-flash-latest", "gemini-3.5-flash"}
        
        Dim apiKey As String = ConfigurationManager.AppSettings("GeminiApiKey")
        If apiKey Is Nothing OrElse apiKey.Trim() = "" Then
            Return "API Key Error: GeminiApiKey not found in Web.config"
        End If
        apiKey = apiKey.Trim()

        ' Ensure TLS 1.2
        System.Net.ServicePointManager.SecurityProtocol = System.Net.SecurityProtocolType.Tls12 Or System.Net.SecurityProtocolType.Tls11

        For Each ver In versions
            For Each modelName In models
                Try
                    ' Real audio request
                    Dim url = String.Format("https://generativelanguage.googleapis.com/{0}/models/{1}:generateContent?key={2}", ver, modelName, apiKey)
                    Dim request = CType(System.Net.WebRequest.Create(url), System.Net.HttpWebRequest)
                    request.Method = "POST"
                    request.ContentType = "application/json"
                    request.Timeout = 45000
                    request.UserAgent = "Mozilla/5.0"

                    Dim base64Audio = Convert.ToBase64String(audioBytes)
                    
                    Dim payload As New Dictionary(Of String, Object) From {
                        {"contents", New Object() {
                            New Dictionary(Of String, Object) From {
                                {"parts", New Object() {
                                    New Dictionary(Of String, Object) From {{"text", "Summarize this audio report into a concise professional English paragraph. Focus on tasks accomplished. Output ONLY English summary."}},
                                    New Dictionary(Of String, Object) From {
                                        {"inline_data", New Dictionary(Of String, Object) From {
                                            {"mime_type", "audio/webm"},
                                            {"data", base64Audio}
                                        }}
                                    }
                                }}
                            }
                        }},
                        {"generationConfig", New Dictionary(Of String, Object) From {
                            {"temperature", 0.4},
                            {"maxOutputTokens", 500}
                        }}
                    }

                    Dim js As New System.Web.Script.Serialization.JavaScriptSerializer()
                    js.MaxJsonLength = Integer.MaxValue
                    Dim jsonPayload = js.Serialize(payload)
                    Dim jsonBytes = System.Text.Encoding.UTF8.GetBytes(jsonPayload)
                    Using stream = request.GetRequestStream()
                        stream.Write(jsonBytes, 0, jsonBytes.Length)
                    End Using

                    Using response = CType(request.GetResponse(), System.Net.HttpWebResponse)
                        Using reader As New System.IO.StreamReader(response.GetResponseStream())
                            Dim result = reader.ReadToEnd()
                            Dim resDict = js.Deserialize(Of Dictionary(Of String, Object))(result)
                            
                            If resDict.ContainsKey("candidates") Then
                                 Dim candidates = TryCast(resDict("candidates"), System.Collections.ArrayList)
                                 If candidates IsNot Nothing AndAlso candidates.Count > 0 Then
                                     Dim firstCandidate = TryCast(candidates(0), Dictionary(Of String, Object))
                                     If firstCandidate IsNot Nothing AndAlso firstCandidate.ContainsKey("content") Then
                                         Dim content = TryCast(firstCandidate("content"), Dictionary(Of String, Object))
                                         If content IsNot Nothing AndAlso content.ContainsKey("parts") Then
                                             Dim parts = TryCast(content("parts"), System.Collections.ArrayList)
                                             If parts IsNot Nothing AndAlso parts.Count > 0 Then
                                                 Dim firstPart = TryCast(parts(0), Dictionary(Of String, Object))
                                                 If firstPart IsNot Nothing AndAlso firstPart.ContainsKey("text") Then
                                                     Return firstPart("text").ToString().Trim()
                                                 End If
                                             End If
                                         End If
                                     End If
                                 End If
                            End If
                            Return "AI Response parsing error or empty response"
                        End Using
                    End Using
                Catch ex As Exception
                    lastErr = ex.Message
                    If ex.Message.Contains("404") Then Continue For
                End Try
            Next
        Next
        
        Return "Translation failed: " & lastErr & " (Key: " & apiKey.Substring(0, 4) & "...)"
    End Function

    ' =============================
    ' AUTO GENERATION
    ' =============================
    Private Function GetNextRequestNo() As String
        If WorkEntries.Count = 0 Then Return "1001"
        Return (WorkEntries.Max(Function(x) Convert.ToInt32(x.RequestNo)) + 1).ToString()
    End Function

    Private Function GetNextSNo(empId As String) As String
        Dim userEntries = WorkEntries.Where(Function(x) x.EmployeeNo = empId).ToList()
        If userEntries.Count = 0 Then Return "1"
        Return (userEntries.Max(Function(x) Convert.ToInt32(x.SNo)) + 1).ToString()
    End Function

    ' =============================
    ' GRID
    ' =============================
    Private Sub BindGrid()
        Dim empId = If(Session("UserId"), "diwa@123")

        gvWorkReports.DataSource =
            WorkEntries.Where(Function(x) x.EmployeeNo = empId).
            OrderByDescending(Function(x) x.CreatedAt).ToList()

        gvWorkReports.DataBind()
    End Sub

    ' =============================
    ' SAVE REPORT
    ' =============================
    Protected Sub btnSubmitReport_Click(sender As Object, e As EventArgs)
        Try
            Dim summaryText = hfSummary.Value
            If Not String.IsNullOrEmpty(summaryText) Then
                Try
                    Dim bytes = Convert.FromBase64String(summaryText)
                    summaryText = Encoding.UTF8.GetString(bytes)
                Catch ex As Exception
                    ' Keep raw value if not valid Base64
                End Try
            End If

            If String.IsNullOrEmpty(summaryText) Then
                summaryText = "No summary provided"
            End If

            Dim entry As New EmpWorkReportData With {
                .Id = Guid.NewGuid().ToString(),
                .RequestNo = txtRequestNo.Text,
                .EntryDate = txtDate.Text,
                .EntryTime = txtTime.Text,
                .SNo = txtCNo.Text,
                .Branch = txtBranch.Text,
                .Department = txtDepartment.Text,
                .EmployeeNo = txtEmpNo.Text,
                .EmployeeName = txtEmpName.Text,
                .VoiceBase64 = hfVoiceBase64.Value,
                .Summary = summaryText,
                .Status = "Submitted",
                .CreatedAt = DateTime.Now
            }

            WorkEntries.Add(entry)
            SaveDataToFile()

            Response.Redirect(Request.RawUrl)
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "SubmitErr", $"alert('Save failed: {ex.Message.Replace("'", "\'")}');", True)
        End Try
    End Sub

    ' =============================
    ' DELETE
    ' =============================
    Protected Sub gvWorkReports_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles gvWorkReports.RowCommand

        If e.CommandName = "DeleteReport" Then

            Dim id = e.CommandArgument.ToString()
            Dim report = WorkEntries.FirstOrDefault(Function(x) x.Id = id)

            If report IsNot Nothing Then
                If (DateTime.Now - report.CreatedAt).TotalDays <= 2 Then
                    WorkEntries.Remove(report)
                    SaveDataToFile()
                    BindGrid()
                Else
                    ClientScript.RegisterStartupScript(Me.GetType(), "err", "alert('Cannot delete after 2 days');", True)
                End If
            End If
        End If
    End Sub

    ' =============================
    ' FILE STORAGE
    ' =============================
    Private Shared Sub LoadDataFromFile()
        Try
            Dim path = HttpContext.Current.Server.MapPath("~/App_Data/" & DATA_FILE)
            If File.Exists(path) Then
                Dim json = File.ReadAllText(path)
                Dim js As New JavaScriptSerializer()
                WorkEntries = js.Deserialize(Of List(Of EmpWorkReportData))(json)
            End If
        Catch
            WorkEntries = New List(Of EmpWorkReportData)
        End Try
    End Sub

    Private Shared Sub SaveDataToFile()
        Dim path = HttpContext.Current.Server.MapPath("~/App_Data/" & DATA_FILE)
        Dim js As New JavaScriptSerializer()
        File.WriteAllText(path, js.Serialize(WorkEntries))
    End Sub

    ' =============================
    ' HELPER METHODS FOR GRID
    ' =============================
    Public Function FormatDate(dt As Object) As String
        If dt Is Nothing OrElse IsDBNull(dt) OrElse dt.ToString() = "" Then Return "-"
        Try
            Dim d As DateTime
            If DateTime.TryParse(dt.ToString(), d) Then
                Return d.ToString("dd MMM yyyy")
            End If
            Return dt.ToString()
        Catch
            Return dt.ToString()
        End Try
    End Function

    Public Function FormatTime(tm As Object) As String
        If tm Is Nothing OrElse IsDBNull(tm) OrElse tm.ToString() = "" Then Return "-"
        Try
            Dim val As String = tm.ToString()
            Dim d As DateTime
            If DateTime.TryParse(val, d) Then
                Return d.ToString("hh:mm tt")
            End If
            
            ' Fallback for 24h strings like "15:51"
            Dim parts = val.Split(":"c)
            If parts.Length >= 2 Then
                Dim h As Integer, m As Integer
                If Integer.TryParse(parts(0), h) AndAlso Integer.TryParse(parts(1).Substring(0, 2), m) Then
                    Dim ampm = If(h >= 12, "PM", "AM")
                    h = If(h Mod 12 = 0, 12, h Mod 12)
                    Return h.ToString("D2") & ":" & m.ToString("D2") & " " & ampm
                End If
            End If
        Catch
        End Try
        Return tm.ToString()
    End Function

    Public Function GetStatusClass(status As Object) As String
        Dim s = If(status, "Pending").ToString().ToLower()
        Select Case s
            Case "pending", "submitted", "query raised" : Return "badge-status-query"
            Case "approved", "processed" : Return "badge-status-query"
            Case Else : Return "badge-status-pending"
        End Select
    End Function

    Public Function GetStatusText(status As Object) As String
        If status Is Nothing OrElse IsDBNull(status) Then Return "Submitted"
        Dim s = status.ToString()
        If s = "Pending" Then Return "Submitted"
        Return s
    End Function

    Public Function GetDeleteVisibility(createdAt As Object) As String
        Try
            If createdAt Is Nothing OrElse IsDBNull(createdAt) Then Return ""
            Dim dt = Convert.ToDateTime(createdAt)
            If (DateTime.Now - dt).TotalDays <= 2 Then Return ""
            Return "d-none"
        Catch
            Return ""
        End Try
    End Function


End Class