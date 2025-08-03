#!/bin/bash
# Auto Tunnel Script - Reusable for any project
# Usage: ./auto_tunnel.sh [port]

PORT=${1:-8080}
APP_NAME=${2:-"app"}

echo "🚀 Auto Tunnel Setup for Port $PORT"
echo "=================================="

# Function to cleanup on exit
cleanup() {
    echo -e "\n\n🛑 Stopping tunnel..."
    pkill ngrok
    exit 0
}
trap cleanup INT

# Check if app is running on port
echo "✓ Checking if app is running on port $PORT..."
if curl -s http://localhost:$PORT > /dev/null; then
    echo "✓ App is accessible on localhost:$PORT"
else
    echo "⚠️  No app found on port $PORT"
    echo "   Make sure your app is running first!"
    exit 1
fi

# Start ngrok
echo "✓ Starting ngrok tunnel..."
ngrok http $PORT > /tmp/ngrok.log 2>&1 &
NGROK_PID=$!

# Wait for ngrok to start
echo "✓ Waiting for tunnel to establish..."
sleep 5

# Get tunnel info
if ! curl -s http://localhost:4040 > /dev/null; then
    echo "❌ Ngrok failed to start. Check if it's installed."
    exit 1
fi

URL=$(curl -s http://localhost:4040/api/tunnels | jq -r '.tunnels[0].public_url')
DOMAIN=${URL#https://}

echo "✓ Tunnel established!"
echo ""
echo "📡 Public URL: $URL"
echo ""

# Resolve IP
echo "✓ Resolving IP address..."
IP=$(nslookup $DOMAIN 8.8.8.8 2>/dev/null | awk '/Address: / {print $2}' | tail -1)

if [ -z "$IP" ]; then
    echo "❌ Could not resolve IP. Your DNS might be blocking ngrok."
else
    echo "✓ Resolved to: $IP"
fi

# Generate fixes
echo ""
echo "🔧 To access from Windows:"
echo "=========================="
echo ""
echo "Option 1: Quick PowerShell Fix (Run as Admin):"
echo "----------------------------------------------"
echo "Add-Content -Path \"\$env:SystemRoot\System32\drivers\etc\hosts\" -Value \"$IP\`t$DOMAIN\"; ipconfig /flushdns; Start-Process \"$URL\""
echo ""
echo "Option 2: Manual hosts file:"
echo "----------------------------"
echo "Add to C:\Windows\System32\drivers\etc\hosts:"
echo "$IP    $DOMAIN"
echo ""
echo "📱 Mobile/Other devices: Just use $URL"
echo ""
echo "🔍 Monitor connections at: http://localhost:4040"
echo ""
echo "Press Ctrl+C to stop the tunnel..."

# Keep running
while true; do
    sleep 60
done