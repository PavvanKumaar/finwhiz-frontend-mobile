# Kills any stale process still bound to the web dev port, then launches flutter run for Chrome.
# Usage: .\run-web.ps1  (optionally: .\run-web.ps1 -Port 5173)
param(
    [int]$Port = 5173
)

Set-Location $PSScriptRoot

$conns = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
if ($conns) {
    $pids = $conns | Select-Object -ExpandProperty OwningProcess -Unique
    foreach ($p in $pids) {
        Write-Host "Killing stale process on port $Port (PID $p)..."
        Stop-Process -Id $p -Force -ErrorAction SilentlyContinue
    }
    Start-Sleep -Milliseconds 500
}

flutter run -d chrome --web-port=$Port
