$aspxPath = "d:\git\AttendanceHRSoftware  main\PayrollGeneration.aspx"
$logoPath = "d:\git\AttendanceHRSoftware  main\logo_final_v6.txt"

$content = Get-Content $aspxPath -Raw
$logo = Get-Content $logoPath -Raw
$logo = $logo.Trim()

# Use regex to find the logo src and replace it
# We target precisely the base64 part
$newContent = $content -replace 'src="data:image/png;base64,[^"]+"', ("src=`"data:image/png;base64," + $logo + "`"")

Set-Content -Path $aspxPath -Value $newContent -Encoding utf8
write-host "Updated logo in $aspxPath"
