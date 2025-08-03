# PowerShell script to run the app using WSL Ubuntu

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "    Hello World App Launcher" -ForegroundColor Cyan
Write-Host "    (WSL Docker + Windows ngrok)" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan

# Define WSL Ubuntu command
$wslUbuntu = "wsl -d Ubuntu -e bash -c"

# Step 1: Start Docker container via WSL
Write-Host "`n[1/2] Starting Docker container via WSL..." -ForegroundColor Green

# Stop and remove existing container
& wsl -d Ubuntu -e bash -c "/snap/bin/docker stop hello-world-container 2>/dev/null || true"
& wsl -d Ubuntu -e bash -c "/snap/bin/docker rm hello-world-container 2>/dev/null || true"

# Build Docker image
Write-Host "Building Docker image..." -ForegroundColor Yellow
& wsl -d Ubuntu -e bash -c "cd /home/apatwari/vihaan_test && /snap/bin/docker build -t hello-world-app ."

# Run container
Write-Host "Running container..." -ForegroundColor Yellow
& wsl -d Ubuntu -e bash -c "/snap/bin/docker run -d -p 8080:80 --name hello-world-container hello-world-app"

# Verify container is running
Start-Sleep -Seconds 2
$containerStatus = & wsl -d Ubuntu -e bash -c "/snap/bin/docker ps --filter 'name=hello-world-container' --format 'table {{.Status}}'"
if ($containerStatus -match "Up") {
    Write-Host "Docker container started successfully!" -ForegroundColor Green
    Write-Host "  Local URL: http://localhost:8080" -ForegroundColor Gray
} else {
    Write-Host "Failed to start Docker container" -ForegroundColor Red
    Write-Host "Make sure Docker is running in WSL" -ForegroundColor Yellow
    exit 1
}

# Test local connection
Write-Host "`nTesting local connection..." -ForegroundColor Yellow
try {
    $localTest = Invoke-WebRequest -Uri "http://localhost:8080" -UseBasicParsing -TimeoutSec 5
    if ($localTest.StatusCode -eq 200) {
        Write-Host "Local connection successful!" -ForegroundColor Green
    }
} catch {
    Write-Host "Warning: Could not connect locally. Checking container..." -ForegroundColor Yellow
    & wsl -d Ubuntu -e bash -c "/snap/bin/docker logs hello-world-container"
}

# Step 2: Start ngrok
Write-Host "`n[2/2] Starting ngrok tunnel..." -ForegroundColor Green

# Kill existing ngrok processes
Get-Process ngrok -ErrorAction SilentlyContinue | Stop-Process -Force

# Check for ngrok
$ngrokPath = $null
if (Test-Path ".\ngrok.exe") {
    $ngrokPath = ".\ngrok.exe"
    Write-Host "Using ngrok from current directory" -ForegroundColor Gray
} elseif (Get-Command ngrok -ErrorAction SilentlyContinue) {
    $ngrokPath = "ngrok"
    Write-Host "Using ngrok from PATH" -ForegroundColor Gray
} else {
    Write-Host "Error: ngrok not found!" -ForegroundColor Red
    Write-Host "Please download ngrok.exe from https://ngrok.com/download" -ForegroundColor Yellow
    Write-Host "and place it in this directory or add to PATH" -ForegroundColor Yellow
    exit 1
}

# Start ngrok
Start-Process $ngrokPath -ArgumentList "http 8080" -WindowStyle Hidden

# Wait for ngrok to initialize
Write-Host "Waiting for ngrok to initialize..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

# Get public URL
try {
    $response = Invoke-RestMethod -Uri "http://localhost:4040/api/tunnels" -Method Get
    $publicUrl = $response.tunnels[0].public_url
    
    Write-Host "`n====================================" -ForegroundColor Green
    Write-Host "Application is now live!" -ForegroundColor Green
    Write-Host "====================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Local Access:" -ForegroundColor Yellow
    Write-Host "  http://localhost:8080" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Public Access (Internet):" -ForegroundColor Yellow
    Write-Host "  $publicUrl" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Ngrok Dashboard:" -ForegroundColor Yellow
    Write-Host "  http://localhost:4040" -ForegroundColor Cyan
    Write-Host ""
    
    # Copy URL to clipboard
    $publicUrl | Set-Clipboard
    Write-Host "Public URL copied to clipboard!" -ForegroundColor Green
    
} catch {
    Write-Host "Error: Could not get ngrok URL" -ForegroundColor Red
    Write-Host "Opening ngrok dashboard..." -ForegroundColor Yellow
    Start-Process "http://localhost:4040"
}

Write-Host "`n====================================" -ForegroundColor Gray
Write-Host "Press Ctrl+C to stop the application" -ForegroundColor Gray
Write-Host "====================================" -ForegroundColor Gray

# Keep the script running
while ($true) {
    Start-Sleep -Seconds 60
}