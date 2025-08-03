@echo off
echo ====================================
echo     Starting Ngrok Tunnel
echo ====================================
echo.

REM Check if ngrok exists
where ngrok >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo Found ngrok in PATH
    ngrok http 8080
) else (
    if exist ngrok.exe (
        echo Found ngrok.exe in current directory
        ngrok.exe http 8080
    ) else (
        echo ERROR: ngrok.exe not found!
        echo.
        echo Please download ngrok from:
        echo https://ngrok.com/download
        echo.
        echo Then place ngrok.exe in this directory
        echo.
        pause
    )
)