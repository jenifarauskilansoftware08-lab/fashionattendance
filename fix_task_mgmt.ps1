$path = 'd:\git\AttendanceHRSoftware  main\TaskManagement.aspx'
$content = Get-Content $path
$newContent = @()
$skip = $false
$foundCount = 0

for ($i = 0; $i -lt $content.Count; $i++) {
    $line = $content[$i]
    
    if ($line.Trim() -eq '<div class="emp-avatar">') {
        $foundCount++
        # We only want to replace the one inside the GridView (the second one usually, or let's just do all of them)
        $newContent += '                                                <div class="emp-avatar"><%# If(Not String.IsNullOrEmpty(Convert.ToString(Eval("PhotoPath"))), "<img src=''" & Eval("PhotoPath").ToString() & "'' class=''avatar-img'' />", If(Not String.IsNullOrEmpty(Convert.ToString(Eval("EmployeeName"))), Eval("EmployeeName").ToString().Substring(0, 1), "E")) %></div>'
        # Skip next 6 lines which are the multi-line If and closing div
        $i += 6
        continue
    }
    
    $newContent += $line
}

$newContent | Set-Content $path -Encoding UTF8
Write-Host "Replaced $foundCount occurrences."
