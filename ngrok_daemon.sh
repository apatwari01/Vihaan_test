#!/bin/bash

# Kill any existing ngrok processes
pkill -f "ngrok http" 2>/dev/null

# Start ngrok as a daemon
nohup ngrok http 8080 >/dev/null 2>&1 &
NGROK_PID=$!

echo "Starting ngrok with PID: $NGROK_PID"

# Wait for ngrok to fully start
for i in {1..20}; do
    sleep 1
    if curl -s http://localhost:4040/api/tunnels > /dev/null 2>&1; then
        echo "Ngrok started successfully!"
        break
    fi
    echo -n "."
done
echo ""

# Get the public URL
PUBLIC_URL=$(curl -s http://localhost:4040/api/tunnels | grep -o '"public_url":"[^"]*' | grep -o 'https://[^"]*' | head -1)

if [ -n "$PUBLIC_URL" ]; then
    echo "================================================"
    echo "Your app is now accessible at: $PUBLIC_URL"
    echo "Local app: http://localhost:8080"
    echo "Ngrok dashboard: http://localhost:4040"
    echo "================================================"
    echo ""
    echo "To stop ngrok: kill $NGROK_PID"
else
    echo "Failed to get public URL"
    echo "Check if ngrok is running: ps aux | grep ngrok"
fi