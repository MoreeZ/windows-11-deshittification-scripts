@echo off
REM windows-11-deshittification-scripts / replace-apps.bat
REM Double-click launcher for replace-apps.ps1.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\scripts\replace-apps.ps1"
if errorlevel 1 (
    echo.
    echo Script exited with an error. See logs\ folder for details.
    pause
)
