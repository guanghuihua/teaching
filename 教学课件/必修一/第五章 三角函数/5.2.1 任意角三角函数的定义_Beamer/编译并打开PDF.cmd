@echo off
setlocal
call "%~dp0build.cmd"
if errorlevel 1 (
    if /i not "%~1"=="--no-open" pause
    exit /b 1
)
if /i "%~1"=="--no-open" exit /b 0
start "" "%~dp0build\main.pdf"
