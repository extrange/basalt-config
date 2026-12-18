$ErrorActionPreference = 'SilentlyContinue'
# Ask the server to unload the model first: this sends QUIT to the engine,
# which writes its live and parked conversations to the disk tier before exiting.
$unloaded = $false
for ($attempt = 0; $attempt -lt 6 -and -not $unloaded; $attempt++) {
    try {
        $r = Invoke-RestMethod -Method Post -Uri 'http://127.0.0.1:8080/v1/unload' -ContentType 'application/json' -Body '{}' -TimeoutSec 300
        Write-Output ("graceful unload: " + $r.status)
        $unloaded = $true
    } catch {
        if ($attempt -eq 5) { Write-Output ("graceful unload failed: " + $_.Exception.Message) }
        else { Start-Sleep -Milliseconds 500 }
    }
}
# Stop the launcher, Python server and engine process tree.
Get-CimInstance Win32_Process | Where-Object {
  $_.CommandLine -like '*Basalt-Ada*' -or $_.CommandLine -like '*serve.server*' -or $_.CommandLine -like '*serve-basalt.ps1*'
} | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Get-Process basalt -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3
$c = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue
if ($c) { 'port 8080 still listening' } else { 'basalt stopped; port 8080 free' }
nvidia-smi --query-gpu=memory.used,utilization.gpu --format=csv,noheader
