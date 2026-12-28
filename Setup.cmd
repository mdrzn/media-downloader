@echo off
setlocal
title Media Downloader - Setup
echo.
echo   Media Downloader per Windows x64
echo.
echo   1   Download video e audio con yt-dlp e FFmpeg
echo   2   Download e sottotitoli con Cohere 2B
echo   3   Download e sottotitoli con Whisper large-v3-turbo
echo   4   Download e tutti e due i motori di trascrizione
echo   0   Esci
echo.
echo   Le opzioni 2-4 richiedono diversi GB e sono pensate per GPU NVIDIA.
echo   Consulta il README per i requisiti e le licenze dei modelli.
echo.
choice /C 12340 /N /M "  Scegli un'opzione [1-4, 0 per uscire] "
if errorlevel 5 exit /b 0
set "SELECTED=%ERRORLEVEL%"
set "MODE=Basic"
if "%SELECTED%"=="2" set "MODE=Cohere"
if "%SELECTED%"=="3" set "MODE=Whisper"
if "%SELECTED%"=="4" set "MODE=All"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup.ps1" -Mode "%MODE%"
if errorlevel 1 (
    echo Installazione incompleta. Verifica gli errori qui sopra e riprova.
    pause
    exit /b 1
)
echo Ora puoi aprire MediaDownloaderBlood.exe
pause
