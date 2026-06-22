$logo = Get-Content 'd:\git\AttendanceHRSoftware  main\logo_final.txt' -Raw
$logo = $logo.Trim()
$aspxPath = 'd:\git\AttendanceHRSoftware  main\PayrollGeneration.aspx'
$aspx = Get-Content $aspxPath -Raw
$pattern = '(?s)<div class="header-left">.*?</div>'
$replacement = @"
                            <div class="header-left">
                                <img src="data:image/png;base64,$logo" alt="Fashion Dot Logo" class="payslip-logo">
                                <div class="company-info">
                                    <h1 class="company-name">Fashion Dot</h1>
                                    <p class="company-tagline">A Complete Solution for Tailoring</p>
                                    <p class="company-address">Head Office, Chennai, India</p>
                                </div>
                            </div>
"@
$aspx = [System.Text.RegularExpressions.Regex]::Replace($aspx, $pattern, $replacement)
$aspx | Out-File $aspxPath -Encoding utf8
