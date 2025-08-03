# PowerShell script to run the Docker container

Write-Host "Starting Docker container..." -ForegroundColor Green

# Stop and remove existing container if it exists
docker stop hello-world-container 2>$null
docker rm hello-world-container 2>$null

# Build the Docker image
Write-Host "Building Docker image..." -ForegroundColor Yellow
docker build -t hello-world-app .

# Run the container
Write-Host "Running Docker container on port 8080..." -ForegroundColor Yellow
docker run -d -p 8080:80 --name hello-world-container hello-world-app

# Check if container is running
$container = docker ps --filter "name=hello-world-container" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
Write-Host "`nContainer Status:" -ForegroundColor Green
Write-Host $container

Write-Host "`nDocker container is running! Access locally at: http://localhost:8080" -ForegroundColor Green