# Setup Instructions for Any PC

## Prerequisites
1. **Docker** installed (Docker Desktop for Windows/Mac, Docker Engine for Linux)
2. **ngrok** installed ([download here](https://ngrok.com/download))
3. **Admin/sudo access** for hosts file modification

## Step-by-Step Instructions

### 1. Prepare Your Application

#### Option A: Using the Hello World App from this project
```bash
# Clone or copy these files:
# - Dockerfile
# - index.html

# Build the Docker image
docker build -t hello-world-app .

# Run the container
docker run -d -p 8080:80 --name hello-world-container hello-world-app
```

#### Option B: Using any existing app
```bash
# Examples:
docker run -d -p 8080:80 nginx                    # Nginx
docker run -d -p 8080:3000 node-app               # Node.js app
python -m http.server 8080                        # Python simple server
php -S localhost:8080                             # PHP server
```

### 2. Install and Setup ngrok

#### Windows
```powershell
# Download from https://ngrok.com/download
# Extract ngrok.exe to a folder (e.g., C:\tools\ngrok)
# Add to PATH or use full path

# Optional: Add auth token (for longer sessions)
ngrok config add-authtoken YOUR_AUTH_TOKEN
```

#### macOS
```bash
# Using Homebrew
brew install ngrok

# Or download from website
# Extract and move to /usr/local/bin
```

#### Linux/WSL
```bash
# Download and extract
wget https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.tgz
tar xvzf ngrok-v3-stable-linux-amd64.tgz
sudo mv ngrok /usr/local/bin/

# Or use snap
sudo snap install ngrok
```

### 3. Create the Tunnel

```bash
# Start ngrok on your app's port
ngrok http 8080

# You'll see output like:
# Forwarding  https://abc123.ngrok-free.app -> http://localhost:8080
```

### 4. Fix DNS Issues (If Needed)

#### Windows Instructions

**Quick Test First:**
1. Try accessing the ngrok URL in your browser
2. If it works, you're done! If not, continue...

**PowerShell Fix (Run as Administrator):**
```powershell
# Get the ngrok domain from the terminal
$domain = "abc123.ngrok-free.app"  # Replace with your domain

# Resolve IP using public DNS
$ip = (Resolve-DnsName $domain -Server 8.8.8.8).IPAddress

# Add to hosts file
Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "$ip`t$domain"

# Flush DNS cache
ipconfig /flushdns

# Test the URL
Start-Process "https://$domain"
```

**Manual Fix:**
1. Open Notepad as Administrator
2. File → Open → `C:\Windows\System32\drivers\etc\hosts`
3. Add line: `18.136.148.247    abc123.ngrok-free.app`
4. Save file
5. Open CMD as Admin: `ipconfig /flushdns`

#### macOS Instructions

```bash
# Test if DNS works
nslookup your-domain.ngrok-free.app

# If not, resolve with public DNS
nslookup your-domain.ngrok-free.app 8.8.8.8

# Add to hosts file
sudo echo "RESOLVED_IP your-domain.ngrok-free.app" >> /etc/hosts

# Flush DNS
sudo dscacheutil -flushcache
```

#### Linux Instructions

```bash
# Test DNS
nslookup your-domain.ngrok-free.app

# If blocked, resolve with public DNS
IP=$(nslookup your-domain.ngrok-free.app 8.8.8.8 | grep Address | tail -1 | awk '{print $2}')

# Add to hosts
echo "$IP your-domain.ngrok-free.app" | sudo tee -a /etc/hosts

# No DNS flush needed on most Linux distros
```

### 5. Automated Script for Any OS

Save this as `tunnel.sh` (Linux/Mac) or `tunnel.ps1` (Windows):

#### Linux/Mac Version (tunnel.sh)
```bash
#!/bin/bash
PORT=${1:-8080}

# Check if app is running
if ! curl -s http://localhost:$PORT > /dev/null; then
    echo "No app running on port $PORT"
    exit 1
fi

# Start ngrok
ngrok http $PORT &
sleep 5

# Get URL and IP
URL=$(curl -s localhost:4040/api/tunnels | grep -o '"public_url":"[^"]*' | cut -d'"' -f4)
DOMAIN=${URL#https://}
IP=$(nslookup $DOMAIN 8.8.8.8 | grep Address | tail -1 | awk '{print $2}')

echo "Public URL: $URL"
echo "If DNS fails, add to /etc/hosts: $IP $DOMAIN"
```

#### Windows Version (tunnel.ps1)
```powershell
param($port = 8080)

# Check if app is running
try {
    Invoke-WebRequest "http://localhost:$port" -UseBasicParsing | Out-Null
} catch {
    Write-Host "No app running on port $port" -ForegroundColor Red
    exit
}

# Start ngrok
Start-Process ngrok -ArgumentList "http $port" -WindowStyle Minimized
Start-Sleep -Seconds 5

# Get URL
$tunnel = Invoke-RestMethod http://localhost:4040/api/tunnels
$url = $tunnel.tunnels[0].public_url
$domain = $url -replace "https://",""

Write-Host "Public URL: $url" -ForegroundColor Green

# Auto-fix DNS if running as admin
if (([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    $ip = (Resolve-DnsName $domain -Server 8.8.8.8).IPAddress
    Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "$ip`t$domain"
    ipconfig /flushdns | Out-Null
    Write-Host "DNS fixed! Opening browser..." -ForegroundColor Green
    Start-Process $url
} else {
    Write-Host "Run as Admin to auto-fix DNS" -ForegroundColor Yellow
}
```

## Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| "Cannot resolve host" | Corporate DNS blocking - use hosts file fix |
| "Connection refused" | Check if your app is running on the correct port |
| "502 Bad Gateway" | Your local app crashed - restart it |
| "Tunnel expired" | Free ngrok tunnels expire - restart ngrok |
| "Too many connections" | Free tier limit - wait or upgrade ngrok |

## Quick Commands Reference

### Start Various Apps
```bash
# Static files
python -m http.server 8080          # Python
npx http-server -p 8080             # Node.js
php -S localhost:8080               # PHP

# Docker examples
docker run -d -p 8080:80 nginx
docker run -d -p 8080:8080 jenkins/jenkins
docker run -d -p 8080:3000 your-app

# Direct apps
node server.js                      # Node.js app
python app.py                       # Python Flask/Django
./gradlew bootRun                   # Spring Boot
```

### Test Connectivity
```bash
# Local test
curl http://localhost:8080

# Public test (after ngrok)
curl https://your-domain.ngrok-free.app
```

### Cleanup
```bash
# Stop ngrok
pkill ngrok                         # Linux/Mac
taskkill /F /IM ngrok.exe          # Windows

# Remove from hosts file
# Windows: Remove line from C:\Windows\System32\drivers\etc\hosts
# Linux/Mac: sudo sed -i '/ngrok-free.app/d' /etc/hosts
```

## Alternative Tunneling Services

If ngrok doesn't work in your environment:

1. **Cloudflare Tunnel** (requires account)
   ```bash
   cloudflared tunnel --url http://localhost:8080
   ```

2. **localtunnel** (npm based)
   ```bash
   npx localtunnel --port 8080
   ```

3. **serveo** (SSH based)
   ```bash
   ssh -R 80:localhost:8080 serveo.net
   ```

4. **bore** (Rust based)
   ```bash
   bore local 8080 --to bore.pub
   ```

## Tips for Success

1. **Always test locally first**: Make sure `http://localhost:PORT` works
2. **Keep terminal open**: Closing terminal stops the tunnel
3. **Note the URL**: Ngrok URLs change each time
4. **Corporate networks**: May need VPN or mobile hotspot
5. **Production use**: Consider paid tunneling or proper hosting

## One-Liner for Quick Setup

### Bash (Linux/Mac)
```bash
docker run -d -p 8080:80 nginx && ngrok http 8080
```

### PowerShell (Windows)
```powershell
docker run -d -p 8080:80 nginx; Start-Process ngrok -ArgumentList "http 8080"
```

That's it! Your local app is now accessible from anywhere on the internet. 🚀