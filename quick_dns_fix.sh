#!/bin/bash

echo "Quick DNS Fix for Ngrok"
echo "======================="

# Get ngrok domain
NGROK_URL=$(curl -s http://localhost:4040/api/tunnels | jq -r '.tunnels[0].public_url' 2>/dev/null)
if [ -z "$NGROK_URL" ]; then
    echo "Error: Could not get ngrok URL. Make sure ngrok is running."
    exit 1
fi

DOMAIN=$(echo $NGROK_URL | sed 's|https://||g' | sed 's|http://||g')
echo "Ngrok domain: $DOMAIN"

# Resolve using Google DNS
echo ""
echo "Resolving IP address..."
IP=$(nslookup $DOMAIN 8.8.8.8 | grep -A1 "Name:" | grep "Address:" | head -1 | awk '{print $2}')

if [ -z "$IP" ]; then
    echo "Error: Could not resolve IP address"
    exit 1
fi

echo "IP address: $IP"

# Add to hosts file
echo ""
echo "Adding to /etc/hosts..."
echo "$IP $DOMAIN" | sudo tee -a /etc/hosts

echo ""
echo "✓ DNS fix applied!"
echo ""
echo "You can now access your app at: $NGROK_URL"
echo ""
echo "To remove this fix later, run:"
echo "  sudo sed -i '/$DOMAIN/d' /etc/hosts"

# Test the connection
echo ""
echo "Testing connection..."
curl -I $NGROK_URL -H "ngrok-skip-browser-warning: true" --max-time 5 2>/dev/null | head -3