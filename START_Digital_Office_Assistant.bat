@echo off
setlocal
title Digital Office Assistant
set "APPDIR=%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%APPDIR%Digital_Office_Assistant.ps1"
if errorlevel 1 (
  echo.
  echo The assistant closed with an error. Please share the message above.
  pause
)
endlocal
