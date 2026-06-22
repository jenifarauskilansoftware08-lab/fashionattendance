<%@ WebHandler Language="VB" Class="TestError" %>
Imports System
Imports System.Web

Public Class TestError : Implements IHttpHandler
    Public Sub ProcessRequest(ByVal context As HttpContext) Implements IHttpHandler.ProcessRequest
        Dim s As String = Nothing
        Dim x As Integer = s.Length
    End Sub
    Public ReadOnly Property IsReusable() As Boolean Implements IHttpHandler.IsReusable
        Get
            Return False
        End Get
    End Property
End Class
