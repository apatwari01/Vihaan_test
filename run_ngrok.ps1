# PowerShell script to run ngrok

Write-Host "Starting ngrok tunnel..." -ForegroundColor Green

# Kill any existing ngrok processes
Get-Process ngrok -ErrorAction SilentlyContinue | Stop-Process -Force

# Start ngrok in the background
Write-Host "Starting ngrok on port 8080..." -ForegroundColor Yellow
$ngrok = Start-Process ngrok -ArgumentList "http 8080" -PassThru -WindowStyle Hidden

# Wait for ngrok to start
Start-Sleep -Seconds 5

# Get the public URL using ngrok API
try {
    $response = Invoke-RestMethod -Uri "http://localhost:4040/api/tunnels" -Method Get
    $publicUrl = $response.tunnels[0].public_url
    
    Write-Host "`nNgrok tunnel established!" -ForegroundColor Green
    Write-Host "Public URL: $publicUrl" -ForegroundColor Cyan
    Write-Host "Ngrok Dashboard: http://localhost:4040" -ForegroundColor Yellow
    Write-Host "`nYour app is now accessible from the internet!" -ForegroundColor Green
    
    # Test the URL
    Write-Host "`nTesting public URL..." -ForegroundColor Yellow
    try {
        $testResponse = Invoke-WebRequest -Uri $publicUrl -UseBasicParsing -TimeoutSec 10
        if ($testResponse.StatusCode -eq 200) {
            Write-Host "Public URL is working!" -ForegroundColor Green
        }
    } catch {
        Write-Host "Note: Ngrok free tier may show a warning page on first visit." -ForegroundColor Yellow
        Write-Host "Visitors need to click 'Visit Site' to proceed to your app." -ForegroundColor Yellow
    }
    
} catch {
    Write-Host "Error: Could not get ngrok URL. Please check if ngrok is running." -ForegroundColor Red
    Write-Host "You can check the ngrok dashboard at: http://localhost:4040" -ForegroundColor Yellow
}

Write-Host "`nPress Ctrl+C to stop ngrok" -ForegroundColor Gray