# Test ngrok connection from Windows

Write-Host "Testing ngrok connection from Windows..." -ForegroundColor Cyan
Write-Host ""

# Get current ngrok info
$ngrokInfo = wsl -e bash -c "curl -s http://localhost:4040/api/tunnels 2>/dev/null"
$tunnelData = $ngrokInfo | ConvertFrom-Json
$publicUrl = $tunnelData.tunnels[0].public_url
$domain = $publicUrl -replace "https://", "" -replace "http://", ""

Write-Host "Ngrok URL: $publicUrl" -ForegroundColor Green

# Test DNS resolution
Write-Host ""
Write-Host "1. Testing DNS resolution..." -ForegroundColor Yellow
try {
    $ips = Resolve-DnsName -Name $domain -Type A -ErrorAction Stop
    foreach ($ip in $ips) {
        Write-Host "   Resolved to: $($ip.IPAddress)" -ForegroundColor Green
    }
} catch {
    Write-Host "   DNS resolution failed" -ForegroundColor Red
}

# Test connection to each IP
Write-Host ""
Write-Host "2. Testing connection to ngrok IPs..." -ForegroundColor Yellow

$testIPs = @("18.136.148.247", "13.229.3.203", "18.141.129.246", "18.139.9.214", "52.220.121.212")

foreach ($ip in $testIPs) {
    Write-Host "   Testing $ip... " -NoNewline
    $tcpClient = New-Object System.Net.Sockets.TcpClient
    try {
        $connect = $tcpClient.BeginConnect($ip, 443, $null, $null)
        $wait = $connect.AsyncWaitHandle.WaitOne(3000, $false)
        if ($wait) {
            $tcpClient.EndConnect($connect)
            Write-Host "Connected!" -ForegroundColor Green
        } else {
            Write-Host "Timeout" -ForegroundColor Red
        }
    } catch {
        Write-Host "Failed: $_" -ForegroundColor Red
    } finally {
        $tcpClient.Close()
    }
}

# Test local connection
Write-Host ""
Write-Host "3. Testing local app..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080" -UseBasicParsing -TimeoutSec 3
    Write-Host "   Local app is accessible" -ForegroundColor Green
} catch {
    Write-Host "   Local app not accessible" -ForegroundColor Red
}

# Check Windows Firewall
Write-Host ""
Write-Host "4. Checking Windows Firewall..." -ForegroundColor Yellow
$firewallProfiles = Get-NetFirewallProfile
foreach ($profile in $firewallProfiles) {
    if ($profile.Enabled) {
        Write-Host "   $($profile.Name) firewall is: Enabled" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Diagnosis:" -ForegroundColor Cyan
Write-Host "----------" -ForegroundColor Cyan

if ((Get-NetFirewallProfile -Name Public).Enabled) {
    Write-Host "• Windows Firewall might be blocking outbound HTTPS" -ForegroundColor Yellow
    Write-Host "• Corporate firewall/proxy might be blocking ngrok domains" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Solutions:" -ForegroundColor Green
Write-Host "1. Try disabling Windows Firewall temporarily" -ForegroundColor White
Write-Host "2. Check if you need to configure a corporate proxy" -ForegroundColor White
Write-Host "3. Try using a VPN or mobile hotspot" -ForegroundColor White
Write-Host "4. Access from a different network/device" -ForegroundColor White

# Alternative test with curl if available
Write-Host ""
Write-Host "5. Testing with curl (if available)..." -ForegroundColor Yellow
$curlTest = wsl -e bash -c "curl -I https://$domain --max-time 5 2>&1 | head -3"
Write-Host $curlTest

Write-Host ""
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")