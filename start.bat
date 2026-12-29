@echo off
cd /d "%~dp0"
echo Starting local server (no npm needed)...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve.ps1"
pause