# MindCare Payment Backend – Start Script (PowerShell)
# Kills any process already using port 3000, then launches server.js

$PORT = 3000

$pid3000 = Get-NetTCPConnection -LocalPort $PORT -ErrorAction SilentlyContinue |
           Select-Object -ExpandProperty OwningProcess -First 1

if ($pid3000) {
    Write-Host "⚠  Port $PORT occupied by PID $pid3000 – killing it..." -ForegroundColor Yellow
    Stop-Process -Id $pid3000 -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 500
}

Write-Host "🚀  Starting MindCare payment backend on port $PORT..." -ForegroundColor Cyan
node "$PSScriptRoot\server.js"
