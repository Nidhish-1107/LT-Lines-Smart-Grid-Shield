@echo off
title Smart Grid Shield - SIH 2026 Java Launcher
color 0A

echo ===================================================
echo     SMART GRID SHIELD - JAVA DEMO LAUNCHER         
echo ===================================================
echo.

:: Navigate to project root directory
cd /d "%~dp0"

:: Check if server is already running on port 8000
netstat -o -n -a | findstr LISTENING | findstr ":8000" >nul
if %errorlevel%==0 (
    echo [INFO] Smart Grid Shield Java Server is ALREADY running on port 8000.
    echo [INFO] Skipping duplicate server startup.
    echo Opening browser at http://localhost:8000/login.html...
    ping -n 2 127.0.0.1 >nul
    start http://localhost:8000/login.html
    exit /b
)

:: Compile Java sources if bin directory or class files are missing
if not exist "bin\com\smartgridshield\Server.class" (
    echo [1/3] Compiling Java backend classes...
    if not exist "bin" mkdir bin
    javac -cp "lib/*" -d bin src/com/smartgridshield/*.java
)

echo [2/3] Starting Smart Grid Shield Java Server (Port 8000)...
start "Smart Grid Shield Java Server" cmd /k java -cp "bin;lib/*" com.smartgridshield.Server

echo [3/3] Waiting 3 seconds for Java server initialization...
ping -n 4 127.0.0.1 >nul

echo [SUCCESS] Java Server running at http://localhost:8000
echo Opening Utility Control Center at http://localhost:8000/login.html...
start http://localhost:8000/login.html

echo.
echo ===================================================
echo     Smart Grid Shield Java App READY for SIH Demo!
echo ===================================================
echo.
