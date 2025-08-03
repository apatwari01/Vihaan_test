# Fix DNS for new ngrok domain
# Run this as Administrator in PowerShell

Write-Host "Fixing DNS for new ngrok domain..." -ForegroundColor Yellow

# Add new domain
$domain = "65dc0ace3b79.ngrok-free.app"
$ip = "18.136.148.247"

Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "$ip`t$domain"

# Flush DNS
ipconfig /flushdns | Out-Null

Write-Host "DNS Fixed!" -ForegroundColor Green
Write-Host ""
Write-Host "You can now access:" -ForegroundColor Yellow
Write-Host "https://65dc0ace3b79.ngrok-free.app" -ForegroundColor Cyan

# Open in browser
Start-Process "https://65dc0ace3b79.ngrok-free.app"