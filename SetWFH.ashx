<%@ WebHandler Language="VB" Class="SetWFH" %>

Imports System
Imports System.Web
Imports System.Web.SessionState
Imports System.IO
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.Script.Serialization

''' <summary>
''' Saves/removes WFH permission for an employee immediately when the admin
''' checks/unchecks the WFH checkbox in Attendance.aspx.
''' Implements IRequiresSessionState so ASP.NET session is available.
''' </summary>
Public Class SetWFH
    Implements IHttpHandler, IRequiresSessionState

    Public Sub ProcessRequest(context As HttpContext) Implements IHttpHandler.ProcessRequest
        context.Response.ContentType = "application/json"
        context.Response.Cache.SetCacheability(HttpCacheability.NoCache)
        context.Response.Cache.SetNoStore()

        Try
            Dim empId As String = (If(context.Request("empId"), "")).Trim()
            Dim isWFH As Boolean = (context.Request("wfh") = "1")

            If String.IsNullOrEmpty(empId) Then
                context.Response.Write("{""ok"":false,""error"":""Missing empId""}")
                Return
            End If

            Dim path As String = System.IO.Path.Combine(
                context.Server.MapPath("~/App_Data"),
                "WFHPermissions.json")

            Dim js As New JavaScriptSerializer()
            Dim list As New List(Of String)()

            If File.Exists(path) Then
                Dim raw As String = File.ReadAllText(path).Trim()
                If raw.StartsWith("[") Then
                    Try
                        Dim parsed = js.Deserialize(Of List(Of String))(raw)
                        If parsed IsNot Nothing Then 
                            list = parsed.Where(Function(x) Not String.IsNullOrWhiteSpace(x)).Select(Function(x) x.Trim()).Distinct(StringComparer.OrdinalIgnoreCase).ToList()
                        End If
                    Catch
                        list = New List(Of String)()
                    End Try
                End If
            End If

            ' Use case-insensitive removal to be safe
            If isWFH Then
                If Not list.Any(Function(x) x.Equals(empId, StringComparison.OrdinalIgnoreCase)) Then list.Add(empId)
            Else
                list.RemoveAll(Function(x) x.Equals(empId, StringComparison.OrdinalIgnoreCase))
            End If

            Dim dir = System.IO.Path.GetDirectoryName(path)
            If Not Directory.Exists(dir) Then Directory.CreateDirectory(dir)
            File.WriteAllText(path, js.Serialize(list))
            context.Response.Write("{""ok"":true,""empId"":""" & empId & """,""wfh"":" & isWFH.ToString().ToLower() & ",""total"":" & list.Count & "}")

        Catch ex As Exception
            context.Response.Write("{""ok"":false,""error"":""" & ex.Message.Replace("""", "'") & """}")
        End Try
    End Sub

    Public ReadOnly Property IsReusable() As Boolean Implements IHttpHandler.IsReusable
        Get
            Return False
        End Get
    End Property

End Class
