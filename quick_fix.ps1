# Quick DNS fix for new ngrok domain
# Run as Administrator

$domain = "91492d1dace9.ngrok-free.app"
$ip = "18.136.148.247"

Write-Host "Adding $domain to hosts file..." -ForegroundColor Yellow

# Add to hosts file
Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "$ip`t$domain" -Force

# Flush DNS
ipconfig /flushdns | Out-Null

Write-Host "Done! DNS fixed." -ForegroundColor Green
Write-Host ""
Write-Host "You can now access:" -ForegroundColor Yellow
Write-Host "https://91492d1dace9.ngrok-free.app" -ForegroundColor Cyan

Start-Process "https://91492d1dace9.ngrok-free.app"