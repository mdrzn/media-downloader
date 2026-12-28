@echo off
setlocal
title Media Downloader - Setup
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup.ps1" -Mode Menu
set "RESULT=%ERRORLEVEL%"
pause
exit /b %RESULT%
