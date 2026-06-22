<%@ Application Language="VB" %>
<%@ Import Namespace="System.Web.Security" %>

<script runat="server">

    Sub Application_PostAcquireRequestState(ByVal sender As Object, ByVal e As EventArgs)
        Dim app As HttpApplication = DirectCast(sender, HttpApplication)
        Dim context As HttpContext = app.Context

        ' 1. Only check for .aspx pages
        Dim path As String = context.Request.AppRelativeCurrentExecutionFilePath.ToLower()
        
        ' 2. Skip check for Login.aspx, ErrorHandler.aspx and non-aspx resources
        If path.EndsWith(".aspx") AndAlso Not path.Contains("login.aspx") AndAlso Not path.Contains("errorhandler.aspx") Then
            ' 3. Check if Session is available and UserId is present
            If context.Session IsNot Nothing Then
                If context.Session("UserId") Is Nothing Then
                    ' Redirect to login with the current page as ReturnUrl
                    Dim returnUrl As String = context.Request.RawUrl
                    context.Response.Redirect("~/Login.aspx?ReturnUrl=" & context.Server.UrlEncode(returnUrl))
                End If
            End If
        End If
    End Sub

    Sub Application_Error(ByVal sender As Object, ByVal e As EventArgs)
        Dim ex As Exception = Server.GetLastError()
        If ex IsNot Nothing Then
            Dim innerMsg As String = ""
            If ex.InnerException IsNot Nothing Then
                innerMsg = ex.InnerException.Message
            End If
            Dim msg As String = If(String.IsNullOrEmpty(innerMsg), ex.Message & " || " & ex.StackTrace, innerMsg & " || " & ex.InnerException.StackTrace)
            ' Log to a safe place — store in session so we can show it
            If Session IsNot Nothing Then
                Session("LastAppError") = msg
                Server.ClearError()
                Response.Redirect("~/ErrorHandler.aspx?msg=" & Server.UrlEncode(msg), False)
            End If
        End If
    End Sub

</script>



