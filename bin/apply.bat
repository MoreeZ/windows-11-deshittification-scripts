@echo off
REM windows-11-deshittification-scripts / apply.bat
REM Double-click launcher for apply.ps1.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\scripts\apply.ps1"
if errorlevel 1 (
    echo.
    echo Script exited with an error. See logs\ folder for details.
    pause
)
