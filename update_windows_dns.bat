@echo off
echo Adding new ngrok domain to Windows hosts file...
echo.
echo This script must be run as Administrator!
echo.

REM Add new entry
echo 18.136.148.247 91492d1dace9.ngrok-free.app >> %WINDIR%\System32\drivers\etc\hosts

REM Flush DNS
ipconfig /flushdns

echo.
echo Done! You can now access:
echo https://91492d1dace9.ngrok-free.app
echo.
pause