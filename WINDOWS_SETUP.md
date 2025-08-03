# Windows Setup Instructions

Since Docker is installed in WSL, we'll use a hybrid approach: WSL for Docker and Windows for ngrok.

## Prerequisites

1. **WSL2** with Docker installed (which you already have)
2. **ngrok for Windows** - Download from https://ngrok.com/download

## Quick Setup

### Option 1: Using PowerShell Script

1. Download ngrok.exe from https://ngrok.com/download
2. Place ngrok.exe in this directory (\\wsl$\Ubuntu\home\apatwari\vihaan_test)
3. Open PowerShell and navigate to this directory:
   ```powershell
   cd \\wsl$\Ubuntu\home\apatwari\vihaan_test
   ```
4. Run:
   ```powershell
   .\run_app_wsl.ps1
   ```

### Option 2: Using Batch File (Simpler)

1. Download ngrok.exe and place it in this directory
2. Double-click `run_app.bat` from Windows Explorer
   Or from Command Prompt:
   ```cmd
   cd \\wsl$\Ubuntu\home\apatwari\vihaan_test
   run_app.bat
   ```

## What These Scripts Do

1. Use WSL to run Docker commands (build and run container)
2. Use Windows native ngrok to create the tunnel
3. Test both local and public URLs
4. Display all necessary information

## Troubleshooting

### "wsl: command not found"
Make sure WSL2 is installed and configured properly.

### "ngrok not found"
1. Download ngrok.exe from https://ngrok.com/download
2. Either:
   - Place ngrok.exe in the same directory as these scripts
   - Or add ngrok.exe location to your Windows PATH

### Can't access localhost:8080
1. Make sure Docker Desktop is running
2. Check that WSL2 integration is enabled in Docker Desktop settings
3. Try restarting Docker Desktop

## Testing

After running the scripts:
1. Open http://localhost:8080 in your browser (should show Hello World page)
2. Open http://localhost:4040 to see ngrok dashboard
3. Copy the public URL from ngrok dashboard and test it

The public URL will work from any device on the internet!