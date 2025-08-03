#!/bin/bash

echo "===================================="
echo "    Hello World App Launcher"
echo "===================================="

# Function to cleanup on exit
cleanup() {
    echo -e "\n\nStopping services..."
    docker stop hello-world-container 2>/dev/null
    docker rm hello-world-container 2>/dev/null
    pkill ngrok
    exit 0
}

# Set trap for cleanup on Ctrl+C
trap cleanup INT

# Step 1: Start Docker container
echo -e "\n[1/2] Starting Docker container..."

# Stop and remove existing container
docker stop hello-world-container 2>/dev/null
docker rm hello-world-container 2>/dev/null

# Build Docker image
echo "Building Docker image..."
docker build -t hello-world-app .

# Run container
docker run -d -p 8080:80 --name hello-world-container hello-world-app

# Check if container is running
if docker ps | grep -q hello-world-container; then
    echo "✓ Docker container started successfully!"
    echo "  Local URL: http://localhost:8080"
else
    echo "✗ Failed to start Docker container"
    exit 1
fi

# Step 2: Start ngrok
echo -e "\n[2/2] Starting ngrok tunnel..."

# Kill existing ngrok
pkill ngrok 2>/dev/null

# Start ngrok in background
ngrok http 8080 > /dev/null 2>&1 &
NGROK_PID=$!

# Wait for ngrok to start
echo "Waiting for ngrok to initialize..."
sleep 5

# Get public URL
PUBLIC_URL=$(curl -s http://localhost:4040/api/tunnels | grep -o '"public_url":"[^"]*' | grep -o 'https://[^"]*' | head -1)

if [ -n "$PUBLIC_URL" ]; then
    echo -e "\n===================================="
    echo "✓ Application is now live!"
    echo "===================================="
    echo ""
    echo "Local Access:"
    echo "  http://localhost:8080"
    echo ""
    echo "Public Access (Internet):"
    echo "  $PUBLIC_URL"
    echo ""
    echo "Ngrok Dashboard:"
    echo "  http://localhost:4040"
    echo ""
    echo "Press Ctrl+C to stop the application"
else
    echo "✗ Failed to get ngrok URL"
    echo "Check ngrok dashboard at: http://localhost:4040"
fi

# Keep the script running
while true; do
    sleep 60
done