# Running the Application from Windows PowerShell

This guide explains how to run the Hello World application from Windows PowerShell to avoid DNS resolution issues in WSL.

## Prerequisites

1. **Docker Desktop** must be installed and running on Windows
2. **ngrok** must be installed on Windows (download from https://ngrok.com/download)
3. **PowerShell** (comes with Windows)

## Quick Start

1. Open PowerShell as Administrator (Right-click → Run as Administrator)

2. Navigate to this directory:
   ```powershell
   cd \\wsl$\Ubuntu\home\apatwari\vihaan_test
   ```
   Or copy the files to a Windows directory:
   ```powershell
   cp \\wsl$\Ubuntu\home\apatwari\vihaan_test\* C:\temp\vihaan_test\
   cd C:\temp\vihaan_test
   ```

3. Run the all-in-one script:
   ```powershell
   .\run_app.ps1
   ```

## Individual Scripts

If you prefer to run components separately:

### 1. Start Docker Container Only
```powershell
.\run_docker.ps1
```
This will:
- Build the Docker image
- Run the container on port 8080
- Display the local URL

### 2. Start ngrok Tunnel Only
```powershell
.\run_ngrok.ps1
```
This will:
- Start ngrok tunnel for port 8080
- Display the public URL
- Test the connection

## Troubleshooting

### "Execution of scripts is disabled"
If you see this error, enable script execution:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### "Docker daemon is not running"
Make sure Docker Desktop is running. You can start it from the Windows Start menu.

### "ngrok: command not found"
1. Download ngrok from https://ngrok.com/download
2. Extract the zip file
3. Either:
   - Add ngrok.exe to your PATH, or
   - Copy ngrok.exe to the same directory as these scripts

### Port 8080 already in use
Stop any existing containers:
```powershell
docker stop hello-world-container
docker rm hello-world-container
```

## What These Scripts Do

1. **run_docker.ps1**: Manages the Docker container lifecycle
2. **run_ngrok.ps1**: Creates a public tunnel to your local app
3. **run_app.ps1**: Combines both for a one-click solution

## Testing the Application

After running the scripts, you can access your app:
- **Locally**: http://localhost:8080
- **From Internet**: The URL shown by ngrok (e.g., https://abc123.ngrok-free.app)
- **Dashboard**: http://localhost:4040 (to monitor connections)

The PowerShell scripts will automatically test the connection and confirm everything is working!