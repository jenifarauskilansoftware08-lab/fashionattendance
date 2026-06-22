$logo = Get-Content 'd:\git\AttendanceHRSoftware  main\logo_final.txt' -Raw
$logo = $logo.Trim()
$aspxPath = 'd:\git\AttendanceHRSoftware  main\PayrollGeneration.aspx'
$aspx = Get-Content $aspxPath -Raw
$pattern = '(?s)<img src="data:image/png;base64,.*?" alt="Logo" class="payslip-logo">'
$replacement = "<img src='data:image/jpeg;base64,$logo' alt='Logo' class='payslip-logo'>"
$aspx = [System.Text.RegularExpressions.Regex]::Replace($aspx, $pattern, $replacement)
$aspx | Out-File $aspxPath -Encoding utf8
