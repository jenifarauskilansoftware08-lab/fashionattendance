$path = "D:\git\AttendanceHRSoftware  main\MissedApproval.aspx"
$content = Get-Content $path -Raw
$target = '<%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not
                                                        String.IsNullOrEmpty(Eval("PhotoPath").ToString()), "<img src='''
                                                        & Eval("PhotoPath").ToString() & "'' class=''avatar-img'' />" ,
                                                        If(Eval("EmployeeName") IsNot Nothing AndAlso
                                                        Eval("EmployeeName").ToString().Length> 0,
                                                        Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>'

$replacement = '<%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not String.IsNullOrEmpty(Eval("PhotoPath").ToString()), "<img src=''' & Eval("PhotoPath").ToString() & ''' class=''avatar-img'' />", If(Eval("EmployeeName") IsNot Nothing AndAlso Eval("EmployeeName").ToString().Length > 0, Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>'

# We use a very simple replace that doesn't care about the Exact multi-line string if we use regex with (?s)
# But let's try a simpler one: just replace the specific lines by line number if we have to.

$lines = Get-Content $path
$newLines = @()
$skip = 0
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($skip -gt 0) {
        $skip--
        continue
    }
    if ($lines[$i] -like '*<%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not*') {
        $newLines += '                                                    <%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not String.IsNullOrEmpty(Eval("PhotoPath").ToString()), "<img src=''' & Eval("PhotoPath").ToString() & ''' class=''avatar-img'' />", If(Eval("EmployeeName") IsNot Nothing AndAlso Eval("EmployeeName").ToString().Length > 0, Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>'
        $skip = 5
    } else {
        $newLines += $lines[$i]
    }
}

$newLines | Set-Content $path -Encoding UTF8
Write-Output "Fixed MissedApproval.aspx"

# Also fix the PackageTmp one
$path2 = "D:\git\AttendanceHRSoftware  main\obj\Release\Package\PackageTmp\MissedApproval.aspx"
if (Test-Path $path2) {
    $lines = Get-Content $path2
    $newLines = @()
    $skip = 0
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($skip -gt 0) {
            $skip--
            continue
        }
        if ($lines[$i] -like '*<%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not*') {
            $newLines += '                                                    <%# If(Eval("PhotoPath") IsNot Nothing AndAlso Not String.IsNullOrEmpty(Eval("PhotoPath").ToString()), "<img src=''' & Eval("PhotoPath").ToString() & ''' class=''avatar-img'' />", If(Eval("EmployeeName") IsNot Nothing AndAlso Eval("EmployeeName").ToString().Length > 0, Eval("EmployeeName").ToString().Substring(0, 1), "E")) %>'
            $skip = 5
        } else {
            $newLines += $lines[$i]
        }
    }
    $newLines | Set-Content $path2 -Encoding UTF8
    Write-Output "Fixed PackageTmp version"
}
