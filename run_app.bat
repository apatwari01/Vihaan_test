@echo off
echo ====================================
echo     Hello World App Launcher
echo     (WSL Docker + Windows ngrok)
echo ====================================
echo.

echo [1/2] Starting Docker container via WSL...
wsl -e docker stop hello-world-container 2>nul
wsl -e docker rm hello-world-container 2>nul

echo Building Docker image...
wsl -e docker build -t hello-world-app /home/apatwari/vihaan_test

echo Running container...
wsl -e docker run -d -p 8080:80 --name hello-world-container hello-world-app

echo.
echo Docker container started!
echo Local URL: http://localhost:8080
echo.

echo [2/2] Starting ngrok tunnel...
taskkill /F /IM ngrok.exe 2>nul

REM Check if ngrok exists
where ngrok >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    if exist ngrok.exe (
        echo Using ngrok.exe from current directory
        start /B ngrok.exe http 8080
    ) else (
        echo ERROR: ngrok not found!
        echo Please download ngrok.exe from https://ngrok.com/download
        echo and place it in this directory or add to PATH
        pause
        exit /B 1
    )
) else (
    start /B ngrok http 8080
)

timeout /t 5 /nobreak >nul

echo.
echo ====================================
echo Application is now live!
echo ====================================
echo.
echo Local Access:
echo   http://localhost:8080
echo.
echo Ngrok Dashboard:
echo   http://localhost:4040
echo.
echo To see your public URL, open the ngrok dashboard above
echo.
echo Press Ctrl+C to stop the application
pause >nul