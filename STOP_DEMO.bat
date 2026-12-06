@echo off
title Smart Grid Shield - Java Server Shutdown
color 0C

echo ===================================================
echo     SMART GRID SHIELD - STOPPING JAVA SERVER        
echo ===================================================
echo.

set FOUND=0
for /f "tokens=5" %%a in ('netstat -aon ^| findstr LISTENING ^| findstr :8000') do (
    echo [INFO] Terminating Smart Grid Shield server process PID: %%a ...
    taskkill /F /PID %%a >nul 2>&1
    set FOUND=1
)

if "%FOUND%"=="1" (
    echo [SUCCESS] Smart Grid Shield Java server on port 8000 stopped successfully.
) else (
    echo [INFO] No server instance found running on port 8000.
)

echo.
ping -n 3 127.0.0.1 >nul
