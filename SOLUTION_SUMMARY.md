# Solution Summary: Hosting Locally & Accessing Over Internet

## Overview
Successfully hosted a Docker container locally and made it accessible over the internet using ngrok, despite corporate DNS restrictions.

## Architecture
```
[Docker Container] → [Port 8080] → [Ngrok Tunnel] → [Public Internet]
     (WSL)             (Local)        (Bridge)         (HTTPS URL)
```

## Step-by-Step Solution

### 1. Local Setup (WSL/Linux)
```bash
# Build and run Docker container
docker build -t hello-world-app .
docker run -d -p 8080:80 --name hello-world-container hello-world-app

# Verify local access
curl http://localhost:8080
```

### 2. Create Public Tunnel
```bash
# Start ngrok (creates public URL)
ngrok http 8080

# Get public URL
curl -s http://localhost:4040/api/tunnels | jq -r '.tunnels[0].public_url'
```

### 3. Fix DNS Issues (Corporate Network)

#### Problem Identified:
- Corporate DNS server (10.255.255.254) blocks ngrok domains
- Windows and WSL have separate DNS resolution

#### Solution Pattern:
1. **Resolve domain using public DNS**
   ```bash
   nslookup <domain> 8.8.8.8
   ```

2. **Add to hosts file to bypass corporate DNS**
   - WSL: `/etc/hosts`
   - Windows: `C:\Windows\System32\drivers\etc\hosts`

3. **Windows Fix (PowerShell as Admin)**
   ```powershell
   # Get IP and domain
   $domain = "your-subdomain.ngrok-free.app"
   $ip = "resolved-ip-address"
   
   # Add to hosts
   Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "$ip`t$domain"
   
   # Flush DNS
   ipconfig /flushdns
   ```

## Reusable Pattern for Future

### 1. Quick Start Script
```bash
#!/bin/bash
# start_tunnel.sh

# Start your app (adjust as needed)
docker start your-container || docker run -d -p 8080:80 your-app

# Start ngrok
ngrok http 8080 > ngrok.log 2>&1 &
sleep 5

# Get URL
URL=$(curl -s http://localhost:4040/api/tunnels | jq -r '.tunnels[0].public_url')
DOMAIN=$(echo $URL | sed 's|https://||')

# Resolve IP
IP=$(nslookup $DOMAIN 8.8.8.8 | grep -A1 "Name:" | grep "Address:" | head -1 | awk '{print $2}')

echo "Public URL: $URL"
echo "Add to Windows hosts: $IP $DOMAIN"
```

### 2. Windows DNS Fix Template
```powershell
# fix_dns.ps1 - Run as Administrator
param($domain, $ip)

if (-not $domain -or -not $ip) {
    $domain = Read-Host "Enter ngrok domain"
    $ip = Read-Host "Enter IP address"
}

Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "$ip`t$domain"
ipconfig /flushdns
Start-Process "https://$domain"
```

## Key Learnings

### DNS Resolution Issues
1. **Corporate DNS servers often block external tunneling services**
2. **WSL and Windows have separate DNS resolution**
3. **Solution: Use public DNS (8.8.8.8) to resolve, then add to hosts file**

### Network Connectivity
1. **Test pattern:**
   - Check local app access
   - Verify tunnel service is running
   - Test DNS resolution
   - Test TCP connectivity to resolved IPs
   - Add hosts entry if DNS fails

### Troubleshooting Checklist
- [ ] Local app accessible on localhost?
- [ ] Ngrok process running?
- [ ] Can resolve domain with public DNS?
- [ ] Can connect to resolved IPs?
- [ ] Hosts file updated in both WSL and Windows?
- [ ] DNS cache flushed?
- [ ] Firewall/proxy blocking connections?

## Alternative Solutions
1. **Use VPN** to bypass corporate restrictions
2. **Use mobile hotspot** for different network
3. **Deploy to cloud** (AWS, Azure, etc.)
4. **Use different tunneling service** (Cloudflare Tunnel, localtunnel, etc.)

## Security Notes
- Ngrok free tier shows warning page
- URLs change on restart
- Consider authentication for production use
- Clean up hosts file entries when done

## Complete Working Example
```bash
# 1. In WSL terminal
docker run -d -p 8080:80 --name myapp nginx
ngrok http 8080

# 2. In another terminal
URL=$(curl -s localhost:4040/api/tunnels | jq -r '.tunnels[0].public_url')
DOMAIN=${URL#https://}
IP=$(nslookup $DOMAIN 8.8.8.8 | grep -A1 Name | grep Address | head -1 | awk '{print $2}')
echo "Run in Windows (Admin): Add-Content -Path \$env:SystemRoot\System32\drivers\etc\hosts -Value '$IP`t$DOMAIN'"

# 3. In Windows PowerShell (Admin)
# Paste the command from step 2
ipconfig /flushdns
# Now browse to the URL
```

This pattern works for any local service you want to expose to the internet!