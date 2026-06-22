<%@ WebHandler Language="VB" Class="SetQuery" %>

Imports System
Imports System.Web
Imports System.Web.SessionState

Public Class SetQuery
    Implements IHttpHandler, IRequiresSessionState

    Public Sub ProcessRequest(context As HttpContext) Implements IHttpHandler.ProcessRequest
        context.Response.ContentType = "application/json"

        Try
            Dim reqNo As String = (If(context.Request("reqNo"), "")).Trim()
            Dim reason As String = (If(context.Request("reason"), "")).Trim()

            If String.IsNullOrEmpty(reqNo) Then
                context.Response.Write("{""ok"":false,""error"":""Missing reqNo""}")
                Return
            End If

            AttendanceHRSoftware.empAttendance.InitializeData()
            Dim updated As Boolean = False
            Dim queryWithTime As String = reason & "|||" & DateTime.Now.ToString("dd-MM-yyyy hh:mm tt")
            
            Dim req1 = AttendanceHRSoftware.empAttendance.EmpRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo)
            If req1 IsNot Nothing Then
                req1.QueryReason = queryWithTime
                updated = True
            End If
            
            Dim req2 = AttendanceHRSoftware.empAttendance.MissedLogRequests.FirstOrDefault(Function(r) r.RequestNo = reqNo)
            If req2 IsNot Nothing Then
                req2.QueryReason = queryWithTime
                updated = True
            End If

            If updated Then
                AttendanceHRSoftware.empAttendance.SaveRequestsToFile()
                context.Response.Write("{""ok"":true}")
            Else
                context.Response.Write("{""ok"":false,""error"":""Request not found""}")
            End If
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
