@echo off
setlocal
title EpicMap Windows Setup
echo Extract the ENTIRE Windows ZIP before running this installer.
echo Choose your Lich folder, not the Ruby4Lich5 runtime folder.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
set "setup_result=%errorlevel%"
if not "%setup_result%"=="0" echo EpicMap setup failed. Copy the error and log location above when asking for help.
echo.
pause
exit /b %setup_result%
