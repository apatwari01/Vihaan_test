# Simple ngrok test for Windows PowerShell
# Your Docker container is already running on port 8080

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "    Ngrok Tunnel Setup" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan

# Check if app is running locally
Write-Host "`nChecking local app..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080" -UseBasicParsing -TimeoutSec 3
    if ($response.StatusCode -eq 200) {
        Write-Host "✓ Local app is running on port 8080" -ForegroundColor Green
    }
} catch {
    Write-Host "✗ Cannot connect to localhost:8080" -ForegroundColor Red
    Write-Host "Make sure your Docker container is running" -ForegroundColor Yellow
    exit 1
}

# Kill existing ngrok
Write-Host "`nStopping any existing ngrok processes..." -ForegroundColor Yellow
Get-Process ngrok -ErrorAction SilentlyContinue | Stop-Process -Force

# Look for ngrok
$ngrokPath = $null
$currentDir = Get-Location

# Check multiple locations
$possiblePaths = @(
    "$currentDir\ngrok.exe",
    "$env:USERPROFILE\Downloads\ngrok.exe",
    "$env:USERPROFILE\Desktop\ngrok.exe",
    "C:\ngrok\ngrok.exe",
    "C:\tools\ngrok.exe"
)

foreach ($path in $possiblePaths) {
    if (Test-Path $path) {
        $ngrokPath = $path
        Write-Host "Found ngrok at: $path" -ForegroundColor Green
        break
    }
}

if (-not $ngrokPath) {
    # Try to find in PATH
    $ngrokInPath = Get-Command ngrok -ErrorAction SilentlyContinue
    if ($ngrokInPath) {
        $ngrokPath = "ngrok"
        Write-Host "Found ngrok in PATH" -ForegroundColor Green
    }
}

if (-not $ngrokPath) {
    Write-Host "`n✗ ngrok.exe not found!" -ForegroundColor Red
    Write-Host "`nPlease:" -ForegroundColor Yellow
    Write-Host "1. Download ngrok from: https://ngrok.com/download" -ForegroundColor Cyan
    Write-Host "2. Extract the zip file" -ForegroundColor Cyan
    Write-Host "3. Place ngrok.exe in one of these locations:" -ForegroundColor Cyan
    foreach ($path in $possiblePaths) {
        Write-Host "   - $path" -ForegroundColor Gray
    }
    exit 1
}

# Start ngrok
Write-Host "`nStarting ngrok tunnel..." -ForegroundColor Yellow
Start-Process $ngrokPath -ArgumentList "http 8080" -WindowStyle Minimized

# Wait for ngrok
Write-Host "Waiting for ngrok to initialize..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

# Get public URL
try {
    $tunnels = Invoke-RestMethod -Uri "http://localhost:4040/api/tunnels" -Method Get
    $publicUrl = $tunnels.tunnels[0].public_url
    
    Write-Host "`n====================================" -ForegroundColor Green
    Write-Host "✓ SUCCESS! Your app is live on the internet!" -ForegroundColor Green
    Write-Host "====================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Public URL:" -ForegroundColor Yellow
    Write-Host "  $publicUrl" -ForegroundColor Cyan -NoNewline
    Write-Host " (copied to clipboard)" -ForegroundColor Gray
    
    # Copy to clipboard
    $publicUrl | Set-Clipboard
    
    Write-Host ""
    Write-Host "Local URL:" -ForegroundColor Yellow
    Write-Host "  http://localhost:8080" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Ngrok Dashboard:" -ForegroundColor Yellow
    Write-Host "  http://localhost:4040" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Share the public URL with anyone to access your app!" -ForegroundColor Green
    Write-Host ""
    
    # Ask if user wants to open the URL
    $openBrowser = Read-Host "Open public URL in browser? (Y/N)"
    if ($openBrowser -eq 'Y' -or $openBrowser -eq 'y') {
        Start-Process $publicUrl
    }
    
} catch {
    Write-Host "`n✗ Could not get ngrok URL" -ForegroundColor Red
    Write-Host "Opening ngrok dashboard..." -ForegroundColor Yellow
    Start-Process "http://localhost:4040"
    Write-Host "`nPlease check the dashboard for your public URL" -ForegroundColor Yellow
}

Write-Host "`nPress any key to stop ngrok and exit..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# Cleanup
Get-Process ngrok -ErrorAction SilentlyContinue | Stop-Process -Force
Write-Host "`nNgrok stopped. Goodbye!" -ForegroundColor Cyan