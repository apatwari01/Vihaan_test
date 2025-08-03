#!/bin/bash

# Start ngrok and capture the output
ngrok http 8080 > ngrok_output.log 2>&1 &
NGROK_PID=$!

# Wait for ngrok to fully start
sleep 5

# Check if ngrok is running
if ps -p $NGROK_PID > /dev/null; then
    echo "Ngrok started with PID: $NGROK_PID"
    
    # Get the public URL
    PUBLIC_URL=$(curl -s http://localhost:4040/api/tunnels | grep -o '"public_url":"[^"]*' | grep -o 'https://[^"]*' | head -1)
    
    if [ -n "$PUBLIC_URL" ]; then
        echo "Your app is accessible at: $PUBLIC_URL"
        echo "Ngrok dashboard: http://localhost:4040"
        echo ""
        echo "To stop ngrok: kill $NGROK_PID"
    else
        echo "Failed to get public URL. Check ngrok_output.log for errors."
    fi
else
    echo "Failed to start ngrok. Check ngrok_output.log for errors."
fi