import re

with open('GlobalModels.vb', 'r', encoding='utf-8') as f:
    content = f.read()

old_func = """    Public Shared Function FormatDateTime12h(val As String) As String
        If String.IsNullOrEmpty(val) OrElse val = "-" Then Return val
        Try
            ' Clean potential 24h+AM/PM strings produced by some logic (e.g. 14:25 PM)
            Dim cleanVal = val.Replace(" AM", "").Replace(" PM", "").Replace(" am", "").Replace(" pm", "").Trim()
            Dim dt As DateTime
            ' Try parsing the cleaned value
            If DateTime.TryParse(cleanVal, dt) OrElse DateTime.TryParse(val, dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If
            Return val
        Catch
            Return val
        End Try
    End Function"""

new_func = """    Public Shared Function FormatDateTime12h(val As String) As String
        If String.IsNullOrEmpty(val) OrElse val = "-" Then Return val
        Try
            Dim dt As DateTime
            Dim formats As String() = {"dd-MM-yyyy hh:mm:ss tt", "dd-MM-yyyy hh:mm tt", "dd-MM-yyyy HH:mm:ss", "dd-MM-yyyy HH:mm", "dd/MM/yyyy hh:mm:ss tt", "dd/MM/yyyy hh:mm tt", "dd/MM/yyyy HH:mm:ss", "dd/MM/yyyy HH:mm"}
            
            If DateTime.TryParseExact(val, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If
            
            Dim cleanVal = val.Replace(" AM", "").Replace(" PM", "").Replace(" am", "").Replace(" pm", "").Trim()
            If DateTime.TryParseExact(cleanVal, formats, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If

            If DateTime.TryParse(val, Globalization.CultureInfo.InvariantCulture, Globalization.DateTimeStyles.None, dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If
            
            If DateTime.TryParse(cleanVal, dt) OrElse DateTime.TryParse(val, dt) Then
                Return dt.ToString("dd-MM-yyyy hh:mm tt")
            End If
            
            Return val
        Catch
            Return val
        End Try
    End Function"""

content = content.replace(old_func, new_func)

with open('GlobalModels.vb', 'w', encoding='utf-8') as f:
    f.write(content)
print("Updated GlobalModels.vb")
