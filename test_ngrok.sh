#!/bin/bash

echo "Testing ngrok setup..."

# Kill any existing ngrok
pkill -f ngrok 2>/dev/null

# Start ngrok in background
ngrok http 8080 &
NGROK_PID=$!
echo "Started ngrok with PID: $NGROK_PID"

# Wait for ngrok to start
echo "Waiting for ngrok to start..."
sleep 10

# Check if ngrok is running
if ps -p $NGROK_PID > /dev/null; then
    echo "Ngrok is running"
    
    # Get tunnel info
    echo "Getting tunnel information..."
    TUNNEL_INFO=$(curl -s http://localhost:4040/api/tunnels)
    echo "Tunnel info: $TUNNEL_INFO"
    
    # Extract URL
    PUBLIC_URL=$(echo $TUNNEL_INFO | grep -o '"public_url":"[^"]*' | grep -o 'https://[^"]*' | head -1)
    echo "Public URL: $PUBLIC_URL"
    
    # Test the URL
    if [ -n "$PUBLIC_URL" ]; then
        echo "Testing public URL..."
        curl -I "$PUBLIC_URL" 2>&1 | head -10
    fi
else
    echo "Ngrok failed to start"
fi