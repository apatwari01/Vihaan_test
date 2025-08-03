# Quick Start Guide - 5 Minutes to Internet Access

## For Windows Users

### 1. Install Requirements
- **Docker Desktop**: https://www.docker.com/products/docker-desktop/
- **ngrok**: https://ngrok.com/download (download and extract ngrok.exe)

### 2. Start Your App
```powershell
# Option 1: Use our Hello World app
docker run -d -p 8080:80 nginx

# Option 2: Your own app
docker run -d -p 8080:YOUR_APP_PORT your-app-name
```

### 3. Create Tunnel
```powershell
# In a new terminal/PowerShell window
ngrok http 8080
```

### 4. Fix DNS (if needed)
If the URL doesn't work, run PowerShell as Administrator:
```powershell
# Replace with your ngrok domain
$d="YOUR-ID.ngrok-free.app"
$ip=(Resolve-DnsName $d -Server 8.8.8.8).IPAddress
Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "$ip`t$d"
ipconfig /flushdns
```

## For Mac Users

### 1. Install Requirements
```bash
# Install Docker
# Download from https://www.docker.com/products/docker-desktop/

# Install ngrok
brew install ngrok
# OR download from https://ngrok.com/download
```

### 2. Start Your App
```bash
# Option 1: Quick test
docker run -d -p 8080:80 nginx

# Option 2: Your app
docker run -d -p 8080:YOUR_PORT your-app
```

### 3. Create Tunnel
```bash
ngrok http 8080
```

### 4. Access Your App
Copy the https URL from ngrok output and open in browser!

## For Linux Users

### 1. Install Requirements
```bash
# Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# ngrok
sudo snap install ngrok
# OR
wget https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.tgz
tar xvzf ngrok-v3-stable-linux-amd64.tgz
sudo mv ngrok /usr/local/bin/
```

### 2. Start Your App
```bash
# Quick test
docker run -d -p 8080:80 nginx

# Your app
docker run -d -p 8080:YOUR_PORT your-app
```

### 3. Create Tunnel
```bash
ngrok http 8080
```

## All-in-One Commands

### Windows (PowerShell)
```powershell
# Start nginx and create tunnel
docker run -d -p 8080:80 --name test-app nginx
Start-Process ngrok -ArgumentList "http 8080"
```

### Mac/Linux (Terminal)
```bash
# Start nginx and create tunnel
docker run -d -p 8080:80 --name test-app nginx && ngrok http 8080
```

## Troubleshooting

### Can't access the URL?
1. **Corporate network?** → Try mobile hotspot
2. **DNS error?** → Use the DNS fix in step 4
3. **Connection timeout?** → Check firewall settings

### Quick DNS Fix (Any OS)
Add ngrok IP to hosts file:
- Windows: `C:\Windows\System32\drivers\etc\hosts`
- Mac/Linux: `/etc/hosts`

Format: `IP_ADDRESS    your-id.ngrok-free.app`

## Test Your Setup

1. Local test: http://localhost:8080
2. Public test: https://your-id.ngrok-free.app

## Done! 🎉
Your local app is now accessible from anywhere on the internet!

## Clean Up
```bash
# Stop everything
docker stop test-app
docker rm test-app
# Press Ctrl+C in ngrok terminal
```

## Next Steps
- Get free ngrok account for longer sessions: https://ngrok.com
- Try other apps: MongoDB, PostgreSQL, game servers, APIs
- For production: Use proper cloud hosting

## One-Minute Demo

```bash
# Copy-paste this entire block:
docker run -d -p 8080:80 --name demo nginx && \
echo "Starting demo..." && \
sleep 3 && \
echo "Local app: http://localhost:8080" && \
echo "Now run: ngrok http 8080" && \
echo "Then share the ngrok URL with anyone!"
```

That's it! You've made your local app accessible to the world! 🌍