# PowerShell script to fix DNS for ngrok in Windows
# Run this as Administrator

Write-Host "Windows DNS Fix for Ngrok" -ForegroundColor Cyan
Write-Host "========================" -ForegroundColor Cyan
Write-Host ""

# Check if running as Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as Administrator'" -ForegroundColor Yellow
    pause
    exit 1
}

# Get ngrok info from WSL
Write-Host "Getting ngrok tunnel information..." -ForegroundColor Yellow
$ngrokInfo = wsl -e bash -c "curl -s http://localhost:4040/api/tunnels 2>/dev/null"

if (-not $ngrokInfo) {
    Write-Host "Error: Could not get ngrok information. Make sure ngrok is running in WSL." -ForegroundColor Red
    pause
    exit 1
}

$tunnelData = $ngrokInfo | ConvertFrom-Json
$publicUrl = $tunnelData.tunnels[0].public_url
$domain = $publicUrl -replace "https://", "" -replace "http://", ""

Write-Host "Ngrok URL: $publicUrl" -ForegroundColor Green
Write-Host "Domain: $domain" -ForegroundColor Green

# Resolve IP using public DNS
Write-Host ""
Write-Host "Resolving IP address..." -ForegroundColor Yellow
$dnsResult = Resolve-DnsName -Name $domain -Server 8.8.8.8 -Type A -ErrorAction SilentlyContinue

if (-not $dnsResult) {
    Write-Host "Error: Could not resolve domain" -ForegroundColor Red
    pause
    exit 1
}

$ip = $dnsResult[0].IPAddress
Write-Host "IP Address: $ip" -ForegroundColor Green

# Windows hosts file path
$hostsFile = "$env:SystemRoot\System32\drivers\etc\hosts"

# Check if entry already exists
$existingEntry = Get-Content $hostsFile | Select-String $domain

if ($existingEntry) {
    Write-Host ""
    Write-Host "Entry already exists in hosts file. Updating..." -ForegroundColor Yellow
    # Remove old entry
    (Get-Content $hostsFile) | Where-Object {$_ -notmatch $domain} | Set-Content $hostsFile
}

# Add new entry
Write-Host ""
Write-Host "Adding to Windows hosts file..." -ForegroundColor Yellow
Add-Content -Path $hostsFile -Value "$ip`t$domain" -Force

Write-Host "✓ DNS fix applied!" -ForegroundColor Green

# Flush DNS cache
Write-Host ""
Write-Host "Flushing DNS cache..." -ForegroundColor Yellow
ipconfig /flushdns | Out-Null

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "✓ Success! DNS fix has been applied" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "You can now access your app at:" -ForegroundColor Yellow
Write-Host "  $publicUrl" -ForegroundColor Cyan
Write-Host ""
Write-Host "To remove this fix later, run as Administrator:" -ForegroundColor Gray
Write-Host "  (Get-Content $hostsFile) | Where-Object {`$_ -notmatch '$domain'} | Set-Content $hostsFile" -ForegroundColor Gray
Write-Host ""

# Ask if user wants to open browser
$openBrowser = Read-Host "Open in browser now? (Y/N)"
if ($openBrowser -eq 'Y' -or $openBrowser -eq 'y') {
    Start-Process $publicUrl
}

Write-Host ""
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")