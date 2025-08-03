# How to Run the Application

## Option 1: From Windows PowerShell (Recommended)

1. **Download ngrok.exe** from https://ngrok.com/download
2. **Place ngrok.exe** in this directory
3. **Open PowerShell** and run:
   ```powershell
   cd \\wsl$\Ubuntu\home\apatwari\vihaan_test
   .\run_app_fixed.ps1
   ```

This script:
- Uses WSL to run Docker
- Uses Windows ngrok (no DNS issues)
- Shows you the public URL
- Copies the URL to your clipboard

## Option 2: From WSL Terminal (Alternative)

1. **Open WSL/Ubuntu terminal**
2. **Navigate to the project**:
   ```bash
   cd /home/apatwari/vihaan_test
   ```
3. **Run the all-in-one script**:
   ```bash
   ./start_all.sh
   ```

## What You'll See

After running either script, you'll get:
- **Local URL**: http://localhost:8080
- **Public URL**: https://[random].ngrok-free.app
- **Ngrok Dashboard**: http://localhost:4040

The public URL can be accessed from anywhere on the internet!

## Troubleshooting

### PowerShell Script Issues
- Make sure ngrok.exe is in the directory
- Run PowerShell as Administrator if needed

### WSL Script Issues
- If you get DNS errors in WSL, use the PowerShell script instead
- Make sure Docker is running: `docker ps`

### Can't Access the App
1. Check Docker container: `docker ps`
2. Check ngrok status: http://localhost:4040
3. Try restarting both scripts

## Quick Test

1. Open your browser
2. Go to the public URL shown by the script
3. You should see the Hello World page!

Note: Ngrok free tier shows a warning page on first visit - click "Visit Site" to continue.