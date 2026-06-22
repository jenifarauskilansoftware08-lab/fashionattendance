Imports System
Imports System.Collections.Generic
Module Program
    Sub Main()
        Try
            Dim dict As New Dictionary(Of String, Object)()
            Dim outVal As Object = Nothing
            Dim key As String = Nothing
            dict.TryGetValue(key, outVal)
        Catch ex As Exception
            Console.WriteLine("Error: " & ex.GetType().Name & " - " & ex.Message)
        End Try
    End Sub
End Module
