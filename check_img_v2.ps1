Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Image]::FromFile('C:\Users\Hxtreme\.gemini\antigravity\brain\7596c207-bc99-4949-b06a-fa3e9806e9e3\media__1776836511034.png')
write-host "Dimensions: $($img.Width) x $($img.Height)"
$img.Dispose()
