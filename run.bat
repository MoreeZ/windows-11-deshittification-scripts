@echo off
REM windows-11-deshittification-scripts / run.bat
REM Single launcher menu - pick which script to run.
setlocal
title windows-11-deshittification-scripts

:menu
cls
echo.
echo   windows-11-deshittification-scripts
echo   ====================================================
echo.
echo   What do you want to do?
echo.
echo     [1] Apply tweaks         registry tweaks (38 items)
echo     [2] Undo tweaks          revert applied tweaks
echo     [3] Replace default apps browser / video / image
echo.
echo     [Q] Quit
echo.
set /p "choice=  > "

if /i "%choice%"=="1" call "%~dp0bin\apply.bat"        & goto menu
if /i "%choice%"=="2" call "%~dp0bin\undo.bat"         & goto menu
if /i "%choice%"=="3" call "%~dp0bin\replace-apps.bat" & goto menu
if /i "%choice%"=="q"    exit /b 0
if /i "%choice%"=="quit" exit /b 0

echo.
echo   ! invalid choice - try again
timeout /t 2 /nobreak >nul
goto menu
