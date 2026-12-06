@echo off
title Smart Grid Shield - Push to GitHub
color 0A

echo ===================================================
echo     SMART GRID SHIELD - GITHUB PUBLISHER           
echo ===================================================
echo.

cd /d "%~dp0"

:: Ensure Git is in PATH
set "PATH=%LOCALAPPDATA%\Programs\Git\cmd;%PATH%"

echo Current Git status:
git status
echo.
echo Pushing branch 'main' to origin...
echo Remote: https://github.com/sudhanramana-cmyk/LT-Lines-Smart-Grid-Shield.git
echo.
echo If a browser window opens, click 'Authorize' to complete secure GitHub sign-in.
echo.

git push -u origin main

if %errorlevel%==0 (
    echo.
    echo ===================================================
    echo [SUCCESS] Project successfully published to GitHub!
    echo URL: https://github.com/sudhanramana-cmyk/LT-Lines-Smart-Grid-Shield
    echo ===================================================
) else (
    echo.
    echo [ERROR] Push did not complete. Please check the message above.
)

echo.
pause
