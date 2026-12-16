@echo off
rem Double-click to generate and open the physical memory map.
set "OUT=%~dp0memory-map.html"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex ((Get-Content -LiteralPath '%~f0' -Raw) -split '#PS_START')[-1]"
exit /b

#PS_START
# Change to 1MB for shorter numbers
$unit  = 1KB
$label = 'KB'

$rows = Get-CimInstance Win32_DeviceMemoryAddress |
  Sort-Object StartingAddress |
  ForEach-Object {
    [PSCustomObject]@{
      Start = [math]::Round($_.StartingAddress / $unit, 1)
      End   = [math]::Floor($_.EndingAddress / $unit)
      Size  = [math]::Round(($_.EndingAddress - $_.StartingAddress + 1) / $unit, 1)
      Addresses = $_.EndingAddress - $_.StartingAddress + 1
      Reloc     = [math]::Floor($_.StartingAddress / $unit)
    }
  }

$css = @'
body{font-family:Segoe UI,Arial,sans-serif;background:#f4f6fb;margin:0;padding:40px;color:#1f2937}
.card{max-width:820px;margin:auto;background:#fff;border-radius:14px;box-shadow:0 4px 20px rgba(0,0,0,.08);overflow:hidden}
h1{margin:0;padding:24px 28px 6px;font-size:22px}
p{margin:0;padding:0 28px 18px;color:#6b7280;font-size:14px}
table{width:100%;border-collapse:collapse}
th{background:#2563eb;color:#fff;text-align:right;padding:12px 28px;font-size:13px;letter-spacing:.05em;text-transform:uppercase}
td{text-align:right;padding:11px 28px;font-family:Consolas,monospace;font-size:15px}
tr:nth-child(even) td{background:#f3f6ff}
tr:hover td{background:#dbeafe}
'@

$body = ($rows | ForEach-Object {
"<tr><td>$($_.Start)</td><td>$($_.End)</td><td>$($_.Size)</td><td>$($_.Addresses)</td><td>$($_.Reloc)</td></tr>"
}) -join "`n"

$html = @"
<!DOCTYPE html><html><head><meta charset="utf-8"><title>Physical Memory Map</title>
<style>$css</style></head><body>
<div class="card">
<h1>Physical Memory Map</h1>
<p>Each row is a range of real hardware addresses. All numbers are in $label.</p>
<table>
<tr><th>Start</th><th>End</th><th>Size</th><th>Addresses</th><th>Relocation</th></tr>
$body
</table></div></body></html>
"@

$html | Out-File $env:OUT -Encoding utf8
Start-Process $env:OUT
