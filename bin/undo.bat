@echo off
REM windows-11-deshittification-scripts / undo.bat
REM Double-click launcher for undo.ps1.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\scripts\undo.ps1"
if errorlevel 1 (
    echo.
    echo Script exited with an error. See logs\ folder for details.
    pause
)
