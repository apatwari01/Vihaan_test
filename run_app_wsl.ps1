# PowerShell script to run the app using WSL for Docker and Windows for ngrok

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "    Hello World App Launcher" -ForegroundColor Cyan
Write-Host "    (WSL Docker + Windows ngrok)" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan

# Step 1: Start Docker container via WSL
Write-Host "`n[1/2] Starting Docker container via WSL..." -ForegroundColor Green

# Stop and remove existing container
wsl -e docker stop hello-world-container 2>$null | Out-Null
wsl -e docker rm hello-world-container 2>$null | Out-Null

# Build Docker image
Write-Host "Building Docker image..." -ForegroundColor Yellow
wsl -e docker build -t hello-world-app /home/apatwari/vihaan_test | Out-Null

# Run container
wsl -e docker run -d -p 8080:80 --name hello-world-container hello-world-app | Out-Null

# Verify container is running
$containerRunning = wsl -e docker ps --filter "name=hello-world-container" -q
if ($containerRunning) {
    Write-Host "Docker container started successfully!" -ForegroundColor Green
    Write-Host "  Local URL: http://localhost:8080" -ForegroundColor Gray
} else {
    Write-Host "Failed to start Docker container" -ForegroundColor Red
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
    Write-Host "Warning: Could not connect locally. Make sure Docker Desktop is running with WSL2 integration." -ForegroundColor Yellow
}

# Step 2: Start ngrok (Windows native)
Write-Host "`n[2/2] Starting ngrok tunnel..." -ForegroundColor Green

# Kill existing ngrok
Get-Process ngrok -ErrorAction SilentlyContinue | Stop-Process -Force

# Check if ngrok exists in current directory or PATH
$ngrokPath = "ngrok"
if (Test-Path ".\ngrok.exe") {
    $ngrokPath = ".\ngrok.exe"
    Write-Host "Using ngrok from current directory" -ForegroundColor Gray
}

# Start ngrok
try {
    $ngrok = Start-Process $ngrokPath -ArgumentList "http 8080" -PassThru -WindowStyle Hidden
    Write-Host "ngrok process started" -ForegroundColor Gray
} catch {
    Write-Host "Error: ngrok not found!" -ForegroundColor Red
    Write-Host "Please either:" -ForegroundColor Yellow
    Write-Host "  1. Download ngrok.exe to this directory from https://ngrok.com/download" -ForegroundColor Yellow
    Write-Host "  2. Or install ngrok and add it to your PATH" -ForegroundColor Yellow
    exit 1
}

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
    
    # Test the public URL
    Write-Host "Testing public URL..." -ForegroundColor Gray
    try {
        $headers = @{
            "ngrok-skip-browser-warning" = "true"
            "User-Agent" = "Mozilla/5.0"
        }
        $testResponse = Invoke-WebRequest -Uri $publicUrl -Headers $headers -UseBasicParsing -TimeoutSec 10
        if ($testResponse.StatusCode -eq 200) {
            Write-Host "Public URL is accessible!" -ForegroundColor Green
        }
    } catch {
        Write-Host "Note: First-time visitors will see ngrok warning page" -ForegroundColor Yellow
        Write-Host "  They need to click 'Visit Site' to access your app" -ForegroundColor Yellow
    }
    
} catch {
    Write-Host "Error: Could not get ngrok URL" -ForegroundColor Red
    Write-Host "Check ngrok dashboard at: http://localhost:4040" -ForegroundColor Yellow
}

Write-Host "`n====================================" -ForegroundColor Gray
Write-Host "Press Ctrl+C to stop the application" -ForegroundColor Gray
Write-Host "====================================" -ForegroundColor Gray

# Keep the script running
while ($true) {
    Start-Sleep -Seconds 60
}