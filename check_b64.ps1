$b = [Convert]::ToBase64String([IO.File]::ReadAllBytes('C:\Users\Hxtreme\.gemini\antigravity\brain\7596c207-bc99-4949-b06a-fa3e9806e9e3\media__1776836511034.png'))
write-host "Length: $($b.Length)"
write-host "Start: $($b.Substring(0, 500))"
write-host "End: $($b.Substring($b.Length - 500))"
