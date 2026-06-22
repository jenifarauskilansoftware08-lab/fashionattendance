<%@ WebHandler Language="VB" Class="SetBranch" %>

Imports System
Imports System.Web

Public Class SetBranch
    Implements IHttpHandler, IRequiresSessionState

    Public Sub ProcessRequest(context As HttpContext) Implements IHttpHandler.ProcessRequest
        Dim branch As String = context.Request.QueryString("branch")
        If branch IsNot Nothing Then
            If Not String.IsNullOrEmpty(branch) AndAlso branch <> "null" Then
                context.Session("AdminBranch") = branch.Trim()
            Else
                context.Session("AdminBranch") = "All Branches"
            End If
        End If
        context.Response.ContentType = "text/plain"
        context.Response.Write("OK")
    End Sub

    Public ReadOnly Property IsReusable As Boolean Implements IHttpHandler.IsReusable
        Get
            Return False
        End Get
    End Property
End Class
