# Quick Reference: Local to Internet in 5 Minutes

## The Problem We Solved
- **Goal**: Make local Docker app accessible from internet
- **Challenge**: Corporate DNS blocking ngrok domains
- **Solution**: Bypass DNS using hosts file

## Quick Commands

### 1. Start Your App (WSL)
```bash
docker run -d -p 8080:80 your-app
```

### 2. Create Public Tunnel (WSL)
```bash
ngrok http 8080
```

### 3. Fix DNS for Windows (PowerShell Admin)
```powershell
# One-liner to fix DNS
$d="your-id.ngrok-free.app"; $ip=(Resolve-DnsName $d -Server 8.8.8.8).IPAddress; Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "$ip`t$d"; ipconfig /flushdns
```

## Pattern for Any Future Project

### Option 1: Manual Steps
1. Start your local service on any port
2. Run `ngrok http <port>`
3. Copy the URL from ngrok
4. Resolve IP: `nslookup <domain> 8.8.8.8`
5. Add to Windows hosts: `<ip> <domain>`
6. Access the URL

### Option 2: Automated Script
```bash
#!/bin/bash
# tunnel.sh - Run in WSL

PORT=${1:-8080}
ngrok http $PORT > /dev/null 2>&1 &
sleep 5

URL=$(curl -s localhost:4040/api/tunnels | jq -r '.tunnels[0].public_url')
DOMAIN=${URL#https://}
IP=$(nslookup $DOMAIN 8.8.8.8 | awk '/Address: / {print $2}' | tail -1)

echo "===== Copy this to Windows PowerShell (Admin) ====="
echo "Add-Content -Path \"\$env:SystemRoot\System32\drivers\etc\hosts\" -Value \"$IP\`t$DOMAIN\"; ipconfig /flushdns"
echo "==================================================="
echo ""
echo "Then access: $URL"
```

## Common Issues & Fixes

| Issue | Fix |
|-------|-----|
| DNS not resolving | Use public DNS (8.8.8.8) instead of corporate |
| Connection timeout | Add to hosts file in Windows |
| "Site can't be reached" | Run PowerShell as Admin |
| Ngrok stops working | Restart ngrok, get new URL, update hosts |

## Why This Works
1. **Ngrok** creates a public URL that tunnels to your local port
2. **Corporate DNS** blocks resolution of ngrok domains
3. **Hosts file** bypasses DNS by mapping domain directly to IP
4. **Windows and WSL** need separate DNS fixes

## Clean Up
```powershell
# Remove from Windows hosts
(Get-Content "$env:SystemRoot\System32\drivers\etc\hosts") | Where-Object {$_ -notmatch "ngrok-free.app"} | Set-Content "$env:SystemRoot\System32\drivers\etc\hosts"
```

## Alternative Tools
- **Cloudflare Tunnel**: More stable, requires account
- **localtunnel**: `npx localtunnel --port 8080`
- **serveo**: `ssh -R 80:localhost:8080 serveo.net`
- **PageKite**: Paid but reliable

## Pro Tips
1. Save frequently used IPs in hosts file permanently
2. Use ngrok config file for persistent settings
3. Consider paid ngrok for stable URLs
4. For production, use proper cloud hosting

Remember: This pattern works for ANY local service - web apps, APIs, game servers, etc.!